"""Replay authored private-factory inputs; never depend on stored observations.

Requires the named historical Git source objects. Missing history is an error,
not permission to substitute the current implementation. All replay files are
temporary, ignored and on the repository volume. System Perl is reused read-only.
"""

import argparse
import difflib
import gzip
import hashlib
import io
import json
import os
from pathlib import Path, PurePosixPath
import re
import subprocess
import tarfile
import tempfile


ROOT = Path(__file__).resolve().parents[1]
# Authored dependency declarations: original source revision, unchanged instrument
# identity, and obsolete local output (read only by the migration check).
RECIPES = {
    'flow_required': (
        '81b356cef997ea2bb65a8fb120c77506fed9241e',
        't/actionir_flow_required_native.pl',
        'fdb3f5b40c4c333b8904d10f1b5af7fd8f6d6eaa1977da21317b91ed0a859c73',
        'docs/checkpoints/PERL-PRIVATE-FACTORY-CAPTURE.4.0-before-native-data.json.gz'),
    'control_foundation': (
        'aa88233432976a019b41d05578f8e6a5f6e3c082',
        't/actionir_control_foundation_native.pl',
        '75a1e74a51e76f6c86fc6b5bb87a641f6f8b9ddbb148c8581ffb91ded51327ab',
        'docs/checkpoints/PERL-PRIVATE-FACTORY-CAPTURE.5.0/before-native-data.json.gz'),
    'control_expansion': (
        '9f9b47973f0d0be2ee5e048dd71a28f91e8016ed',
        't/actionir_control_expansion_native.pl',
        'dde5d16129f5ecef8170173abac2c7287046e5352cb2e128c8c7f8f016e57e06',
        'docs/checkpoints/PERL-PRIVATE-FACTORY-CAPTURE.5.1.0/before-native-data.json.gz'),
    'control_attached': (
        'a4a9e5c503460a8bd7db06e57b827dd053724d00',
        't/actionir_control_attached_native_fixed.pl',
        '2f863d14cae94281c8523314fa9272dc0b04b07a22c24dad31888896bb15645d',
        'docs/checkpoints/PERL-PRIVATE-FACTORY-CAPTURE.5.1.1/before-fixed-native-data.json.gz'),
    'control_single': (
        'c7570b71642e1889ab03ee07c29273dabdf16989',
        't/actionir_control_single_native.pl',
        'b1f55e88b31fa61c0bce69ec0b5b4122a943cd84b1cd41d013cf15734a7ce8d3',
        'docs/checkpoints/PERL-PRIVATE-FACTORY-CAPTURE.5.1.2/before-native-data.json.gz'),
    'control_ifwhile': (
        'a60764c11ae9bc59242b0220b7ef843a4e579b80',
        't/actionir_control_ifwhile_native_complete.pl',
        'bf3a89b53a36813b90c9e9a31cd5394d9731ce778a282ebcefcc225551156617',
        'docs/checkpoints/PERL-PRIVATE-FACTORY-CAPTURE.5.2/before-complete-native-data.json.gz'),
    'control_switch': (
        '09000223f2dac822b2c0d75c69dce587f2b5b2c0',
        't/actionir_control_switch_native.pl',
        'cdad1347c1cde16136841cad63bbb1d1cfd7338ba44264782c4c419be22cc9e8',
        'docs/checkpoints/PERL-PRIVATE-FACTORY-CAPTURE.5.3/before-native-data.json.gz'),
    'control_output': (
        '4a8e92aefba8a5ce8e83f6ff529685fe6f79c9cd',
        't/actionir_control_output_native_complete.pl',
        '29884bda2d0c4a9b58bea6bfffbd8fa81aeb9287747b5f2e3e73df23e102cac3',
        'docs/checkpoints/PERL-PRIVATE-FACTORY-CAPTURE.5.4/before-complete-native-data.json.gz'),
    'control_kind': (
        'dadce45ac8f0a4bc6d65a3497ac99fc735e9187c',
        't/actionir_control_kind_native_complete.pl',
        '28ec9030dbbb7403a898fd14bfd73224aa53b950eacc5730b15de527ca794843',
        'docs/checkpoints/PERL-PRIVATE-FACTORY-CAPTURE.5.5/before-complete-native-data.json.gz'),
    'control_calls': (
        '2b35b77ea0e08d178ccb054a8f8310dbe0abb9c1',
        't/actionir_control_calls_native_complete.pl',
        '45aab9b8751423ed5b846844e1e26c03227fca065a58006e24b9425b60db417b',
        'docs/checkpoints/PERL-PRIVATE-FACTORY-CAPTURE.5.6/before-complete-native-data.json.gz'),
}
SOURCES = ('perl/LinkedSpec/ActionIR/FlowExpr.pm',
           'perl/LinkedSpec/ActionIR/ControlFlow.pm')
# The factory migration wrapped these two callback sites on their existing
# physical line. Map only these reviewed, exact statement pairs in the same
# named routine; an unrecognized edit remains an unmapped-coordinate failure.
CALLBACK_COORDINATES = (
    (b'_lower_print_each_statement',
     b' if (defined($array_symbol) && length($array_symbol)\n',
     b' my $kind_callback = _bind_optional_emission_dependency($bare_symbol_kind, sub { $bare_symbol_kind->(@_) }); if (defined($array_symbol) && length($array_symbol)\n'),
    (b'_lower_flow_branch_single_statement',
     b'  my $lowered = $rule->{apply}->($trimmed, $candidate_ctx);\n',
     b'  my $apply_callback = $rule->{apply}; my $lowered = _bind_optional_emission_dependency($apply_callback, sub { $apply_callback->(@_) })->($trimmed, $candidate_ctx);\n'),
)


def sha(raw):
    return hashlib.sha256(raw).hexdigest()


def routines(lines):
    starts = [(index, match[1]) for index, line in enumerate(lines)
              if (match := re.match(rb'^sub\s+([A-Za-z_]\w*)\b', line))]
    names = [name for _, name in starts]
    if len(names) != len(set(names)):
        raise ValueError('duplicate named routine in coordinate authority')
    result = {b'(module preamble)': (0, starts[0][0] if starts else len(lines))}
    result.update({name: (start, starts[index + 1][0] if index + 1 < len(starts) else len(lines))
                   for index, (start, name) in enumerate(starts)})
    return result


def coordinates(before, current, path):
    left, right = before.splitlines(keepends=True), current.splitlines(keepends=True)
    old, new = routines(left), routines(right)
    result = {}
    for name in old.keys() & new.keys():
        a, b = old[name], new[name]
        matches = difflib.SequenceMatcher(None, left[a[0]:a[1]], right[b[0]:b[1]],
                                         autojunk=False).get_matching_blocks()
        for match in matches:
            for offset in range(match.size):
                line = b[0] + match.b + offset + 1
                if line in result:
                    raise ValueError('duplicate current source coordinate')
                result[line] = a[0] + match.a + offset + 1
    if path == SOURCES[1]:
        for name, original, wrapped in CALLBACK_COORDINATES:
            if name not in old or name not in new:
                continue
            a, b = old[name], new[name]
            old_lines, new_lines = left[a[0]:a[1]], right[b[0]:b[1]]
            if old_lines.count(original) == 1 and new_lines.count(wrapped) == 1:
                line = b[0] + new_lines.index(wrapped) + 1
                if line in result:
                    raise ValueError('reviewed callback coordinate overlaps an unchanged line')
                result[line] = a[0] + old_lines.index(original) + 1
    return {'before_sha256': sha(before), 'current_sha256': sha(current),
            'lines': result}


def replay(recipe, perl):
    revision, instrument, identity, _ = RECIPES[recipe]
    raw_instrument = (ROOT / instrument).read_bytes()
    if sha(raw_instrument) != identity:
        raise ValueError('historical instrument identity differs: ' + instrument)
    env = dict(os.environ, GIT_OPTIONAL_LOCKS='0', GIT_NO_LAZY_FETCH='1',
               PERL5LIB='', PERL5OPT='')
    env.pop('LINKEDSPEC_TRACE_LEVEL', None)
    source = subprocess.run(['git', 'archive', '--format=tar', revision, '--', 'perl'],
                            cwd=ROOT, env=env, capture_output=True)
    if source.returncode:
        raise RuntimeError('historical source objects unavailable: ' + revision +
                           '; obtain the declared repository history before running this fixture')
    parent = ROOT / '.linkedspec-data/scratch'
    if parent.is_symlink() or not parent.resolve().is_relative_to(ROOT):
        raise ValueError('factory history scratch must stay inside the repository')
    parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix='factory-history-', dir=parent) as name:
        work = Path(name)
        if work.stat().st_dev != ROOT.stat().st_dev:
            raise ValueError('factory history workspace crossed the repository volume')
        with tarfile.open(fileobj=io.BytesIO(source.stdout), mode='r:') as archive:
            for member in archive.getmembers():
                path = PurePosixPath(member.name)
                if path.is_absolute() or '..' in path.parts or path.parts[0] != 'perl':
                    raise ValueError('invalid historical source path: ' + member.name)
                target = work / member.name
                if member.isdir():
                    target.mkdir(parents=True, exist_ok=True)
                elif member.isfile():
                    target.parent.mkdir(parents=True, exist_ok=True)
                    target.write_bytes(archive.extractfile(member).read())
                    target.chmod(member.mode & 0o777)
                else:
                    raise ValueError('historical source is not a regular file: ' + member.name)
        target = work / instrument
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_bytes(raw_instrument)
        captured = [None] * 4
        for mode, index in (('warm', 1), ('cold', 3)):
            command = [perl, '-Iperl', instrument, *(['cold'] if mode == 'cold' else [])]
            process = subprocess.run(command, cwd=work, env=env, capture_output=True)
            if process.returncode or process.stderr:
                raise RuntimeError(f'{recipe}/{mode} historical instrument failed: '
                                   f'exit={process.returncode}; {process.stderr.decode(errors="replace")}')
            captured[index] = {'observation': json.loads(process.stdout)}
        locations = {path: coordinates((work / path).read_bytes(), (ROOT / path).read_bytes(), path)
                     for path in SOURCES}
    return {'revision': revision, 'captured': captured, 'coordinates': locations}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('recipe', choices=RECIPES)
    parser.add_argument('--perl', default='perl')
    parser.add_argument('--check-retained', action='store_true',
                        help='one-time comparison with existing ignored migration data')
    parser.add_argument('--self-test', action='store_true')
    args = parser.parse_args()
    if args.self_test:
        before = b'sub owner {\n die "exact";\n}\n'
        current = b'# new preamble\n' + before
        assert coordinates(before, current, SOURCES[0])['lines'][3] == 2
        changed = current.replace(b'"exact"', b'"changed"')
        assert 3 not in coordinates(before, changed, SOURCES[0])['lines']
        other = current.replace(b'sub owner', b'sub different_owner')
        assert 3 not in coordinates(before, other, SOURCES[0])['lines']
        for name, original, wrapped in CALLBACK_COORDINATES:
            prefix = b'sub ' + name + b' {\n'
            old = prefix + original + b'}\n'
            new = b'# shifted\n' + prefix + wrapped + b'}\n'
            assert coordinates(old, new, SOURCES[1])['lines'][3] == 2
            corrupt = new.replace(b'_bind_optional_emission_dependency', b'wrong_wrapper')
            assert 3 not in coordinates(old, corrupt, SOURCES[1])['lines']
        print('factory history: coordinate shift, changed-statement/routine and two exact callback controls PASS')
        return
    result = replay(args.recipe, args.perl)
    if args.check_retained:
        old = json.loads(gzip.decompress((ROOT / RECIPES[args.recipe][3]).read_bytes()))
        for index in (1, 3):
            if result['captured'][index]['observation'] != old[index]['observation']:
                raise AssertionError(f'{args.recipe}: regenerated complete observation differs at index {index}')
        print(args.recipe + ': historical warm/cold complete observations match retained data')
    else:
        print(json.dumps(result, sort_keys=True, separators=(',', ':')))


if __name__ == '__main__':
    main()
