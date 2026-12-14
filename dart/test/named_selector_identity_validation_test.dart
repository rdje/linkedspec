import 'dart:convert';

import 'package:linkedspec_dart/linkedspec_dart.dart';
import 'package:test/test.dart';

const _first =
    'Top::\n -> Child[head] { return(match_text()) }\n\n'
    'Child::\n /a/\n head=/b/\n';
const _second =
    'Top::\n -> Child[head] { return(match_text()) }\n\n'
    'Child::\n head=/b/\n /a/\n';
const _allNamed =
    'Top::\n -> Child[head] { return(match_text()) }\n\n'
    'Child::\n tail=/a/\n head=/b/\n';
const _unicode =
    'Top::\n -> Child[é] { return(match_text()) }\n\n'
    'Child::\n /a/\n é=/b/\n e\u0301=/c/\n';
const _unicodeDigits =
    'Top::\n -> Child[١] { return(match_text()) }\n\n'
    'Child::\n /a/\n ١=/b/\n';

void main() {
  group('bare selectors', () {
    for (final (source, index) in [
      (
        'Top::|\n Child[head] { return(match_text()) }#=/z/\nChild:OR\n /a/\n head=/b/\n',
        1,
      ),
      (
        'Top::|\n Child [head] { return(match_text()) }\nChild:OR\n head=/b/\n /a/\n',
        0,
      ),
    ]) {
      test('preserve named slot $index through reconstruction', () {
        final parsed = parseSpec(source);
        final kind =
            parsed.rules.first.body.first.kind as BareEdgeBodyElementKind;
        expect(kind.targets.single.toJson(), {
          'label': 'Child',
          'selector_kind': 'named',
          'authored_selector': 'head',
        });
        for (final spec in [parsed, _roundTrip(parsed)]) {
          for (final validate in [true, false]) {
            _expectCompiled(
              compileSpec(spec, validateSource: validate),
              const EdgeTarget(
                label: 'Child',
                selectorKind: 'named',
                authoredSelector: 'head',
              ),
              index,
              'head',
              'b',
            );
          }
        }
      });
    }

    test('malformed explicit selector cannot default to zero', () {
      final spec = parseSpec('Top::|\n -> Child[!]\nChild:OR\n /a/\n');
      expect(
        () => compileSpec(spec, validateSource: false),
        throwsA(
          isA<SpecValidationException>().having(
            (error) => error.diagnostic?.code,
            'invalid selector',
            'regex_slot_selector_invalid',
          ),
        ),
      );
    });

    test('retain invalid selectors and AND ownership errors', () {
      for (final (mode, selector, code) in [
        ('|', '[missing]', 'regex_slot_unknown_name'),
        ('|', '[!]', 'regex_slot_selector_invalid'),
        ('AND', '[head]', 'bare_edge_index_requires_action'),
        ('AND', '[!]', 'bare_edge_index_requires_action'),
      ]) {
        final spec = parseSpec(
          'Top::$mode\n Child$selector\nChild:OR\n /a/\n head=/b/\n',
        );
        for (final validate in [true, false]) {
          expect(
            () => compileSpec(spec, validateSource: validate),
            throwsA(
              isA<SpecValidationException>().having(
                (error) => error.diagnostic?.code,
                'code for $mode $selector',
                code,
              ),
            ),
          );
        }
      }
    });
  });

  final rejected = <({String name, String source, Object? authored})>[
    (name: 'null anonymous first', source: _first, authored: null),
    (name: 'null anonymous second', source: _second, authored: null),
    (name: 'null all named', source: _allNamed, authored: null),
    (name: 'number', source: _first, authored: 0),
    (name: 'empty', source: _first, authored: ''),
    (name: 'list', source: _first, authored: <Object?>[]),
    (name: 'map', source: _first, authored: <String, Object?>{}),
    (name: 'boolean', source: _first, authored: true),
    (name: 'whitespace', source: _first, authored: ' head '),
    (name: 'ASCII digits', source: _first, authored: '1'),
    (name: 'case mismatch', source: _first, authored: 'HEAD'),
    (name: 'unknown Unicode name', source: _unicode, authored: 'É'),
  ];
  for (final row in rejected) {
    for (final reconstructed in [false, true]) {
      test('${row.name}; JSON=$reconstructed rejects named resolution', () {
        final native = _withTarget(
          row.source,
          EdgeTarget(
            label: 'Child',
            selectorKind: 'named',
            authoredSelector: row.authored,
          ),
        );
        final spec = reconstructed ? _roundTrip(native) : native;
        final before = jsonEncode(spec.toJson());
        final expected = {
          'code': 'regex_slot_unknown_name',
          'stage': 'resolve_selector',
          'message':
              "rule 'Top' references unknown regex slot '${row.authored}' in rule 'Child'",
          'fields': {
            'authored_selector': row.authored,
            'line': 2,
            'rule_label': 'Top',
            'source_id': 'named-selector.spec',
            'target_rule': 'Child',
          },
        };
        void rejects(void Function() operation) => expect(
          operation,
          throwsA(
            isA<SpecValidationException>().having(
              (error) => error.diagnostic?.toJson(),
              'portable diagnostic',
              expected,
            ),
          ),
        );
        rejects(() => validateSpec(spec));
        rejects(() => compileSpec(spec));
        // Skipping general source validation cannot invent a resolved name.
        rejects(() => compileSpec(spec, validateSource: false));
        expect(jsonEncode(spec.toJson()), before);
      });
    }
  }

  final accepted =
      <
        ({
          String name,
          String source,
          EdgeTarget target,
          int index,
          String? slot,
          String match,
        })
      >[
        (
          name: 'named head',
          source: _first,
          target: const EdgeTarget(
            label: 'Child',
            selectorKind: 'named',
            authoredSelector: 'head',
          ),
          index: 1,
          slot: 'head',
          match: 'b',
        ),
        (
          name: 'numeric one',
          source: _first,
          target: const EdgeTarget(
            label: 'Child',
            selectorKind: 'numeric',
            authoredSelector: 1,
            index: 1,
          ),
          index: 1,
          slot: 'head',
          match: 'b',
        ),
        (
          name: 'unindexed',
          source: _first,
          target: const EdgeTarget(label: 'Child'),
          index: 0,
          slot: null,
          match: 'a',
        ),
        (
          name: 'numeric null provenance',
          source: _first,
          target: const EdgeTarget(
            label: 'Child',
            selectorKind: 'numeric',
            index: 1,
          ),
          index: 1,
          slot: 'head',
          match: 'b',
        ),
        (
          name: 'unindexed text provenance',
          source: _first,
          target: const EdgeTarget(label: 'Child', authoredSelector: 'head'),
          index: 0,
          slot: null,
          match: 'a',
        ),
        (
          name: 'legacy nonzero index',
          source: _first,
          target: const EdgeTarget(label: 'Child', index: 1),
          index: 1,
          slot: 'head',
          match: 'b',
        ),
        (
          name: 'named stale index',
          source: _first,
          target: const EdgeTarget(
            label: 'Child',
            selectorKind: 'named',
            authoredSelector: 'head',
            index: 999,
          ),
          index: 1,
          slot: 'head',
          match: 'b',
        ),
        (
          name: 'numeric opaque provenance',
          source: _first,
          target: const EdgeTarget(
            label: 'Child',
            selectorKind: 'numeric',
            authoredSelector: 0,
            index: 1,
          ),
          index: 1,
          slot: 'head',
          match: 'b',
        ),
        (
          name: 'named reordered',
          source: _second,
          target: const EdgeTarget(
            label: 'Child',
            selectorKind: 'named',
            authoredSelector: 'head',
          ),
          index: 0,
          slot: 'head',
          match: 'b',
        ),
        (
          name: 'Unicode composed',
          source: _unicode,
          target: const EdgeTarget(
            label: 'Child',
            selectorKind: 'named',
            authoredSelector: 'é',
          ),
          index: 1,
          slot: 'é',
          match: 'b',
        ),
        (
          name: 'Unicode decomposed',
          source: _unicode,
          target: const EdgeTarget(
            label: 'Child',
            selectorKind: 'named',
            authoredSelector: 'e\u0301',
          ),
          index: 2,
          slot: 'e\u0301',
          match: 'c',
        ),
        (
          name: 'Unicode digits',
          source: _unicodeDigits,
          target: const EdgeTarget(
            label: 'Child',
            selectorKind: 'named',
            authoredSelector: '١',
          ),
          index: 1,
          slot: '١',
          match: 'b',
        ),
      ];
  for (final row in accepted) {
    for (final reconstructed in [false, true]) {
      test('${row.name}; JSON=$reconstructed preserves target identity', () {
        final native = _withTarget(row.source, row.target);
        final spec = reconstructed ? _roundTrip(native) : native;
        final before = jsonEncode(spec.toJson());
        validateSpec(spec);
        for (final validateSource in [true, false]) {
          _expectCompiled(
            compileSpec(spec, validateSource: validateSource),
            row.target,
            row.index,
            row.slot,
            row.match,
          );
        }
        expect(jsonEncode(spec.toJson()), before);
      });
    }
  }

  for (final kind in ['numeric', 'unindexed']) {
    test('historical omitted selector fields preserve $kind index', () {
      final target = EdgeTarget(label: 'Child', index: 1, selectorKind: kind);
      final spec = _roundTrip(
        _withTarget(_first, target),
        omit: [if (kind == 'unindexed') 'selector_kind', 'authored_selector'],
      );
      validateSpec(spec);
      for (final checked in [true, false]) {
        _expectCompiled(
          compileSpec(spec, validateSource: checked),
          target,
          1,
          'head',
          'b',
        );
      }
    });
  }
}

SpecFile _withTarget(String source, EdgeTarget target) {
  final parsed = parseSpec(source);
  var changed = 0;
  BodyElement replace(BodyElement element) {
    if (element.kind case ActionEdgeBodyElementKind(
      :final code,
      :final fluentChain,
    )) {
      changed++;
      return BodyElement(
        kind: ActionEdgeBodyElementKind(
          targets: [target],
          code: code,
          fluentChain: fluentChain,
        ),
        source: element.source,
        line: element.line,
      );
    }
    return element;
  }

  final result = SpecFile(
    sourceId: 'named-selector.spec',
    functions: parsed.functions,
    rules: [
      for (final rule in parsed.rules)
        Rule(
          header: rule.header,
          body: [for (final element in rule.body) replace(element)],
        ),
    ],
  );
  expect(changed, 1);
  return result;
}

SpecFile _roundTrip(SpecFile spec, {List<String> omit = const []}) {
  final json = jsonDecode(jsonEncode(spec.toJson())) as Map<String, dynamic>;
  var changed = 0;
  void visit(Object? value) {
    if (value is Map) {
      if (value['label'] == 'Child' && value.containsKey('selector_kind')) {
        for (final key in omit) {
          value.remove(key);
        }
        changed++;
      } else {
        for (final child in value.values) {
          visit(child);
        }
      }
    } else if (value is List) {
      for (final child in value) {
        visit(child);
      }
    }
  }

  visit(json);
  expect(changed, 1);
  return SpecFile.fromJson(json);
}

void _expectCompiled(
  CompiledSpec compiled,
  EdgeTarget authored,
  int index,
  String? slot,
  String match,
) {
  validateCompiledRegexSlotIdentities(compiled);
  final rule = compiled.rulesByLabel['Top']!;
  final edge = rule.actionEdges.single;
  expect(edge.childRegexIndex, index);
  expect(edge.targets.single.index, index);
  expect(edge.targets.single.label, 'Child');
  expect(edge.targetSlotId, slot);
  expect((rule.toDescriptorRuleJson()['meta']! as Map)['resolved_slot_edges'], [
    {
      'selector_kind': authored.selectorKind,
      'authored_selector': authored.authoredSelector,
      'target_rule': 'Child',
      'regex_index': index,
      'target_slot_id': slot,
    },
  ]);
  final engine = LinkedSpecRuntimeEngine(compiled);
  for (final input in ['a', 'b', 'c']) {
    expect(engine.parse(input).value, input == match ? match : null);
  }
}
