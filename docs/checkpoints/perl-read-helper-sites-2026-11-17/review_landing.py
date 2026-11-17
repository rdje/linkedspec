"""Recover actual producer epochs through an exact, native-equivalent landing bridge."""
import argparse
import copy
import difflib
import gzip
import json
from pathlib import Path
import stat
import review as original
import review_qualified as qualified

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
TARGETS = {str(BASE / n) for n in ('lexer.pl', 'lexer-qualified.pl', 'location-helper.diff')}


def bridge_contract(before, after):
    assert set(before) == set(after) == TARGETS, 'normalization population'
    for name in TARGETS:
        body, mode = before[name]
        landed, landed_mode = after[name]
        assert mode == landed_mode, 'normalization mode'
        if name.endswith('.pl'):
            assert body.endswith(b'\n\n') and landed == body[:-1] and not landed.endswith(b'\n\n'), 'one EOF-only normalization'
    old = before[str(BASE / 'lexer.pl')][0].decode()
    new = before[str(BASE / 'lexer-qualified.pl')][0].decode()
    delta = ''.join(difflib.unified_diff(old.splitlines(keepends=True), new.splitlines(keepends=True),
        fromfile='original/lexer.pl', tofile='qualified/lexer.pl', n=0)).encode()
    assert after[str(BASE / 'location-helper.diff')][0] == delta, 'equivalent zero-context diff'


def report(current=False):
    raw_archive = original.archive
    before = raw_archive('landing-before')
    after = raw_archive('landing-after')
    old = {name: before[name] for name in TARGETS}
    new = {name: after[name] for name in TARGETS}
    bridge_contract(old, new)
    for name, pair in after.items():
        assert (Path(name).read_bytes(), stat.S_IMODE(Path(name).stat().st_mode)) == pair, 'landing identity'
    for name, pair in before.items():
        if name.endswith('.py'):
            assert (Path(name).read_bytes(), stat.S_IMODE(Path(name).stat().st_mode)) == pair, 'landing producer'
    red = json.loads((BASE / 'whitespace-red-command.json').read_bytes())
    assert red == dict(argv=['git','diff','--cached','--check'], cwd='.', exit=2)
    assert b'new blank line at EOF' in gzip.decompress((BASE / 'whitespace-red-stdout.gz').read_bytes())
    assert b'trailing whitespace' in gzip.decompress((BASE / 'whitespace-red-stdout.gz').read_bytes())
    assert not gzip.decompress((BASE / 'whitespace-red-stderr.gz').read_bytes())
    for label, script, original_label in (('landing-original','lexer.pl','location-original'),('landing-qualified','lexer-qualified.pl','specimens')):
        data = gzip.decompress((BASE / (original_label+'-stdin.gz')).read_bytes())
        argv = ['bash','tools/project_data_run.sh','env','PERL5LIB=','PERL5OPT=','perl',str(BASE/script)]
        out, err = original.channels(label, argv, data)
        assert not err and out == gzip.decompress((BASE / (original_label+'-stdout.gz')).read_bytes()), 'native landing equivalence'
    controls = []
    for label, mutate in (
        ('normalization population', lambda rows: rows.pop(str(BASE/'lexer.pl'))),
        ('one EOF-only normalization', lambda rows: rows.update({str(BASE/'lexer.pl'):(rows[str(BASE/'lexer.pl')][0]+b'x',rows[str(BASE/'lexer.pl')][1])})),
        ('equivalent zero-context diff', lambda rows: rows.update({str(BASE/'location-helper.diff'):(b'wrong\n',rows[str(BASE/'location-helper.diff')][1])})),
    ):
        damaged = copy.deepcopy(new)
        mutate(damaged)
        try:
            bridge_contract(old, damaged)
        except AssertionError as error:
            assert str(error) == label
            controls.append(label)
        else:
            raise AssertionError('landing control survived '+label)
    observed = []
    def current_comparison_archive(label):
        rows = raw_archive(label)
        for name in TARGETS & rows.keys():
            # raw_archive has already validated the historical member bytes and
            # mode. Only the later live-file comparison receives its exact landing form.
            assert rows[name] == old[name], 'historical producer image'
            observed.append((label,name))
            rows[name] = new[name]
        return rows
    original.archive = current_comparison_archive
    try:
        result = qualified.report(current)
    finally:
        original.archive = raw_archive
    assert {name for label,name in observed} == TARGETS
    result.update(landing_normalization='Two exact EOF-LF removals and equivalent zero-context diff; actual original producer bytes stay archived. Native controlled outputs identical.',
        landing_controls=controls)
    return result


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--current',action='store_true')
    args = parser.parse_args()
    print(json.dumps(report(args.current),sort_keys=True))
