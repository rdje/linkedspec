"""Prepare a source-only operand/declaration extension of the accepted lexer."""
import difflib
import gzip
import hashlib
import json
from pathlib import Path
import stat
import subprocess
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
PRIOR = Path('docs/checkpoints/perl-read-helper-sites-2026-11-17')
HEAD = '7f7f263e0efa3002e266f27fe70e709c298c263e'
assert subprocess.check_output(['git', 'rev-parse', 'HEAD'], text=True).strip() == HEAD
assert not (BASE / 'prepare-before.tar.gz').exists(), 'one-shot lexer preparation'
paths = [Path(__file__).relative_to(Path.cwd()), PRIOR / 'lexer-qualified.pl', PRIOR / 'qualified-corpus-stdin.gz',
         PRIOR / 'qualified-corpus-stdout.gz', Path('tools/run_python_project_data.sh'), Path('tools/project_data_run.sh'),
         Path('tools/project_data_env.sh'), Path('docs/tasks/TYPE-REFERENCE-BOOK.overview.md'), Path('MEMORY.md')]
identities = {}
with tarfile.open(BASE / 'prepare-before.tar.gz', 'x:gz') as archive:
    for path in paths:
        body = path.read_bytes()
        identities[str(path)] = dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(), mode=stat.S_IMODE(path.stat().st_mode))
        archive.add(path, arcname=str(path), recursive=False)
(BASE / 'prepare-before-identities.json').write_text(json.dumps(identities, indent=2, sort_keys=True) + '\n')
original = (PRIOR / 'lexer-qualified.pl').read_text()
helpers = r'''
sub path_snapshot_node {
    my ($node) = @_;
    my $block = $node->isa('PPI::Structure::Block');
    my $row = {class => ref($node), location => source_position($node),
        content => $block ? undef : $node->content};
    if ($node->isa('PPI::Token::Quote')) {
        my $value = $node->string;
        $row->{literal_ascii} = $value if defined($value) && $value =~ /\A[A-Za-z0-9_.\/-]*\z/;
    }
    $row->{children} = [map { path_snapshot_node($_) } $node->schildren]
        if !$block && $node->can('schildren');
    return $row;
}

sub path_peer {
    my ($node) = @_;
    return undef unless ref($node);
    return {class => ref($node), location => source_position($node)};
}

sub path_container {
    my ($statement) = @_;
    my $parent = $statement->parent;
    return {class => ref($parent), location => $parent->isa('PPI::Document') ? undef : source_position($parent)};
}

'''
marker = 'sub parts {\n'
assert original.count(marker) == 1
extended = original.replace(marker, helpers + marker, 1)
old = '    return {role => $role, mode => $mode, handle => $arguments[0]->content, operand => $operand};'
new = '''    return {role => $role, mode => $mode, handle => $arguments[0]->content, operand => $operand,
        path_operand_parts => [map { path_snapshot_node($_) } @operand],
        path_statement_location => source_position($statement), path_container => path_container($statement),
        path_previous_peer => path_peer($statement->sprevious_sibling)};'''
assert extended.count(old) == 1
extended = extended.replace(old, new, 1)
marker = '    push @documents, {path => $input->{path}, source_sha256 => $input->{sha256},\n'
declarations = '''    my @path_declarations = map { {class => ref($_), location => source_position($_),
        content => $_->content, parts => [map { path_snapshot_node($_) } $_->schildren],
        source_region => region($_, $source, $offsets), context => context($_),
        container => path_container($_), previous_peer => path_peer($_->sprevious_sibling)} }
        @{$document->find('PPI::Statement::Variable') || []};
'''
assert extended.count(marker) == 1
extended = extended.replace(marker, declarations + marker, 1)
old = '        unknown_tokens => \\@unknown, sites => \\@sites, subroutines => \\@subroutines,'
new = old + '\n        path_declarations => \\@path_declarations,'
assert extended.count(old) == 1
extended = extended.replace(old, new, 1)
target = BASE / 'lexer.pl'
assert not target.exists()
target.write_text(extended)
(BASE / 'lexer-extension.diff').write_text(''.join(difflib.unified_diff(original.splitlines(True), extended.splitlines(True),
    fromfile=str(PRIOR / 'lexer-qualified.pl'), tofile=str(target), n=0)))
request = gzip.decompress((PRIOR / 'qualified-corpus-stdin.gz').read_bytes())
decoded = json.loads(request)
assert decoded['ppi_version'] == '1.270' and len(decoded['documents']) == 159
assert len({row['path'] for row in decoded['documents']}) == 159
refs = {}
for row in decoded['documents']:
    path = Path(row['path'])
    body = path.read_bytes()
    assert not path.is_symlink() and path.stat().st_dev == Path.cwd().stat().st_dev
    assert body == row['source'].encode() and hashlib.sha256(body).hexdigest() == row['sha256']
    metadata, name = subprocess.check_output(['git', 'ls-tree', '-z', HEAD, '--', str(path)])[:-1].split(b'\t')
    mode, kind, blob = metadata.split()
    assert name.decode() == str(path) and kind == b'blob'
    assert subprocess.check_output(['git', 'cat-file', 'blob', blob.decode()]) == body
    assert stat.S_IMODE(path.stat().st_mode) == int(mode, 8) & 0o777
    refs[str(path)] = dict(revision=HEAD, blob=blob.decode(), bytes=len(body), sha256=row['sha256'], mode=int(mode, 8) & 0o777)
(BASE / 'source-inputs.json').write_text(json.dumps(refs, indent=2, sort_keys=True) + '\n')
(BASE / 'source-request.gz').write_bytes(gzip.compress(request, mtime=0))
(BASE / 'preparation.json').write_text(json.dumps(dict(result='PASS', source_commit=HEAD, sources=159,
    scope='Structure only; no expression interpretation, path resolution or inspected program/helper execution yet.'), indent=2) + '\n')
print('Prepared retained159-source operand/declaration extension; native validation remains.')
