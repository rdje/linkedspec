"""Create distinct gap-aware companions; preserve the original refused epoch."""
import json
from pathlib import Path

BASE = Path(__file__).resolve().parent


def replace(source, old, new):
    assert source.count(old) == 1, old
    return source.replace(old, new, 1)


source = (BASE / 'anchors.pl').read_text()
source = replace(source, 'die "source roundtrip refused\\n" unless join(\'\', map { $_->content } @tokens) eq $source;', 'die "source serialization refused\\n" unless $document->serialize eq $source;')
source = replace(source, 'die "source span refused\\n" unless substr($source, $start, $end-$start) eq $node->content;', 'die "token source span refused\\n" if $node->isa(\'PPI::Token\') && substr($source, $start, $end-$start) ne $node->content;')
source = replace(source, 'push @nodes, {class => ref($node), parent => $parent, start => $start, end => $end, location => $location};', '''$start = 0, $end = length($source), $location = [1,1,1] if $node->isa('PPI::Document');
        push @nodes, {class => ref($node), parent => $parent, start => $start, end => $end, location => $location,
            ppi_content_sha256 => sha256_hex(encode_utf8($node->content))};''')
source = replace(source, 'my @token_ids = map { $register->($_) } @tokens;', '''my @token_ids = map { $register->($_) } @tokens;
    my (@gaps, $at);
    $at = 0;
    for my $id (@token_ids) {
        my $row = $nodes[$id];
        die "overlapping source tokens\\n" unless $row->{start} >= $at;
        push @gaps, {start => $at, end => $row->{start}, kind => 'opaque source outside token content',
            sha256 => sha256_hex(encode_utf8(substr($source, $at, $row->{start}-$at)))} if $row->{start} > $at;
        $at = $row->{end};
    }
    push @gaps, {start => $at, end => length($source), kind => 'opaque source outside token content',
        sha256 => sha256_hex(encode_utf8(substr($source, $at)))} if $at < length($source);''')
source = replace(source, 'tokens => \\@token_ids};', 'tokens => \\@token_ids, gaps => \\@gaps};')
(BASE / 'anchors_qualified.pl').write_text(source)

source = (BASE / 'model.py').read_text()
source = replace(source, "and text(source, nodes[i]) == original['content']", "and nodes[i]['ppi_content_sha256'] == hashlib.sha256(original['content'].encode()).hexdigest()")
source = replace(source, 'variable_statement_nodes=declarations, opaque_tokens=opaque,', "variable_statement_nodes=declarations, opaque_tokens=opaque, opaque_source_gaps=doc['gaps'],")
(BASE / 'model_qualified.py').write_text(source)

source = (BASE / 'oracle.py').read_text()
source = replace(source, 'at = 0\n        seen = set()', 'at = 0\n        gaps = []\n        seen = set()')
source = replace(source, "assert node['class'].startswith('PPI::Token') and node['start'] == at, 'complete ordered token partition'\n            at = node['end']", """assert node['class'].startswith('PPI::Token') and node['start'] >= at, 'ordered disjoint token spans'
            if node['start'] > at:
                gaps.append(dict(start=at, end=node['start'], kind='opaque source outside token content', sha256=hashlib.sha256(source[at:node['start']].encode()).hexdigest()))
            assert hashlib.sha256(source[node['start']:node['end']].encode()).hexdigest() == node['ppi_content_sha256'], 'exact token source content'
            at = node['end']""")
source = replace(source, "assert at == len(source), 'complete token source coverage'", """if at < len(source):
            gaps.append(dict(start=at, end=len(source), kind='opaque source outside token content', sha256=hashlib.sha256(source[at:].encode()).hexdigest()))
        assert document['gaps'] == gaps, 'complete opaque source gaps'""")
source += '''

def validate_heredoc(native, specimens):
    document = native['documents'][-1]
    source = specimens[-1]['source']
    assert document['path'] == 'specimen:heredoc'
    assert len(document['gaps']) == 1, 'authored heredoc gap'
    gap = document['gaps'][0]
    assert source[gap['start']:gap['end']] == "die 'INSPECTED_APPLICATION_EXECUTED';\\nPAYLOAD\\n", 'authored heredoc payload and terminator'
    assert any(row['class'] == 'PPI::Token::HereDoc' for row in document['nodes']), 'authored heredoc declaration'
'''
(BASE / 'oracle_qualified.py').write_text(source)

specimens = json.loads((BASE / 'specimens.json').read_bytes())
specimens.append(dict(id='heredoc', source="my $root = <<'PAYLOAD';\ndie 'INSPECTED_APPLICATION_EXECUTED';\nPAYLOAD\nopen my $fh, '<', $root;\n", symbol_counts={'$root': 2}, words=['my', 'open'], opaque=True))
(BASE / 'specimens_qualified.json').write_text(json.dumps(specimens, indent=2) + '\n')

source = (BASE / 'capture.py').read_text()
source = source.replace('before.tar.gz', 'qualified-before.tar.gz').replace('before-identities.json', 'qualified-before-identities.json')
source = source.replace("'capture.py', 'anchors.pl', 'model.py', 'oracle.py', 'review.py', 'specimens.json'", "'capture_qualified.py', 'anchors_qualified.pl', 'model_qualified.py', 'oracle_qualified.py', 'review_qualified.py', 'specimens_qualified.json', 'qualify.py', 'diagnose.pl'")
source = source.replace('import model\nimport oracle', 'import model_qualified as model\nimport oracle_qualified as oracle')
source = source.replace("'anchors.pl'", "'anchors_qualified.pl'").replace("'specimens.json'", "'specimens_qualified.json'")
source = replace(source, "oracle.validate_specimens(specimens, specimen_native)", "oracle.validate_specimens(specimens, specimen_native)\noracle.validate_heredoc(specimen_native, specimens)")
source = replace(source, "packed('analysis.json.gz'", "packed('qualified-analysis.json.gz'")
source = replace(source, "(BASE / (label + '-", "(BASE / ('qualified-' + label + '-") if False else source
# Prefix every child artifact, preserving the first refused corpus channels.
source = replace(source, 'def run(label, supplied):\n', "def run(label, supplied):\n    label = 'qualified-' + label\n")
(BASE / 'capture_qualified.py').write_text(source)

source = (BASE / 'review.py').read_text()
source = source.replace('import model\nimport oracle', 'import model_qualified as model\nimport oracle_qualified as oracle')
source = source.replace('before.tar.gz', 'qualified-before.tar.gz').replace('before-identities.json', 'qualified-before-identities.json')
source = source.replace("'anchors.pl'", "'anchors_qualified.pl'").replace("'specimens.json'", "'specimens_qualified.json'").replace("'analysis.json.gz'", "'qualified-analysis.json.gz'")
source = replace(source, 'def native(label):\n', "def native(label):\n    label = 'qualified-' + label\n")
source = replace(source, 'oracle.validate_specimens(specimens, specimen_native)', 'oracle.validate_specimens(specimens, specimen_native)\n    oracle.validate_heredoc(specimen_native, specimens)')
source = replace(source, "('condition loss', lambda data:", "('opaque source gap omission', lambda data: next(row for row in data['documents'] if row['opaque_source_gaps'])['opaque_source_gaps'].pop()),\n        ('condition loss', lambda data:")
source = replace(source, "return dict(result='PASS', sources=159", "return dict(result='PASS', opaque_source_gaps=sum(len(row['gaps']) for row in observed['documents']), sources=159")
(BASE / 'review_qualified.py').write_text(source)
print('Created distinct gap-aware companions; original failed sources/channels remain exact.')
