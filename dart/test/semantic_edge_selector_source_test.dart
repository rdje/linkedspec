import 'dart:convert';

import 'package:linkedspec_dart/linkedspec_dart.dart';
import 'package:test/test.dart';

const _block = '{ return(match_text()) }';
const _targets = '''

ChildLong::
 /c/
 /d/

Other::
 /e/
 /f/

Child::
 /a/
 /b/

Étage::
 /a/
 /b/
''';

void main() {
  const child = 'Child:OR\n /x/\n second=/y/\n';
  const reordered = 'Child:OR\n second=/y/\n /x/\n';
  for (final (label, source, input, target, slot, excerpt, selected) in [
    (
      'bare named',
      'Top::|\n Child[second] { return(7) }\n$child',
      'y',
      'Child',
      1,
      'second=/y/',
      ['regex:rule:Child:1'],
    ),
    (
      'named',
      'Top::|\n -> Child[second] { return(7) }\n$child',
      'y',
      'Child',
      1,
      'second=/y/',
      ['regex:rule:Child:1'],
    ),
    (
      'reordered',
      'Top::|\n -> Child[second] { return(7) }\n$reordered',
      'y',
      'Child',
      0,
      'second=/y/',
      ['regex:rule:Child:0'],
    ),
    (
      'numeric control',
      'Top::|\n -> Child[0] { return(7) }\n$reordered',
      'y',
      'Child',
      0,
      'second=/y/',
      ['regex:rule:Child:0'],
    ),
    (
      'grouped',
      'Top::|\n -> ChildLong | Child[second] { return(7) }\n'
          'ChildLong:OR\n /a/\n second=/b/\n$child',
      'y',
      'Child',
      1,
      'second=/y/',
      ['regex:rule:ChildLong:1', 'regex:rule:Child:1'],
    ),
    (
      'self anchor',
      'Top::|\n second=/y/ -> Top[second] { return(7) }\n',
      'y',
      'Top',
      0,
      'second=/y/ -> Top[second] { return(7) }',
      ['regex:rule:Top:0'],
    ),
    (
      'regex decoy',
      'Top::|\n /-> Child/ -> Child[second] { return(7) }\n$child',
      '-> Child',
      'Child',
      1,
      'second=/y/',
      ['regex:rule:Child:1'],
    ),
  ]) {
    test('Dart resolves semantic named selectors: $label', () {
      final parsed = parseSpec(source);
      validateSpec(parsed);
      final compiled = compileSpec(parsed);
      final events = <RuntimeSemanticObservationEvent>[];
      final result = LinkedSpecRuntimeEngine(
        compiled,
      ).parse(input, semanticObservationSink: events.add);
      expect(result.value, 7);
      expect(events.first.targetRule, target);
      expect(events.first.regexIndex, slot);

      final index = SemanticIndex.fromSource(
        source,
        options: const SemanticIndexOptions(
          logicalName: 'named-selectors.spec',
          sourceDetailCeiling: SemanticSourceDetail.text,
        ),
      );
      final edges = index.query(
        SemanticQuery(
          operation: SemanticQueryOperation.list,
          recordKinds: const ['edge'],
          source: const SemanticQuerySource(detail: SemanticSourceDetail.text),
        ),
      );
      expect(edges.ok, isTrue);
      expect(
        edges.records.map((edge) => edge.facts['source_form']),
        everyElement('indexed'),
      );
      final relations = index.query(
        SemanticQuery(
          operation: SemanticQueryOperation.relations,
          subjects: edges.records.map((edge) => edge.id).toList(),
          relationKinds: const ['selects_regex'],
          budget: const SemanticQueryBudget(maxDepth: 1),
        ),
      );
      expect(relations.ok, isTrue);
      expect(relations.relations.map((relation) => relation.toId), selected);
      final event = index
          .withExecutionObservation(events)
          .query(
            SemanticQuery(
              operation: SemanticQueryOperation.get,
              subjects: const ['event:execution:0:0'],
              source: const SemanticQuerySource(
                detail: SemanticSourceDetail.text,
              ),
            ),
          );
      expect(event.records.single.source!.excerpt, excerpt);
    });
  }

  for (final (selector, input, rawIndex, publishedId, excerpt) in [
    ('1', 'y', 1, 'regex:rule:Child:0', '/y/'),
    ('third', 'z', 2, 'regex:rule:Child:1', 'third=/z/'),
    ('0', 'x', 0, null, null),
  ]) {
    test('Dart correlates filtered matcher positions: $selector', () {
      final source =
          '''
Top::|
 -> Child[$selector] { return(7) }
Child:OR
 /x/ -> Other[0] { return(5) }
 /y/
 third=/z/
Other:OR
 /a/
''';
      final parsed = parseSpec(source);
      validateSpec(parsed);
      final compiled = compileSpec(parsed);
      final child = compiled.rulesByLabel['Child']!;
      expect(child.regexPatterns, ['x', 'y', 'z']);
      expect(child.regexSlots.map((slot) => slot.regexIndex), [0, 1, 2]);
      expect(child.regexSlots.map((slot) => slot.line), [4, 5, 6]);
      final events = <RuntimeSemanticObservationEvent>[];
      final result = LinkedSpecRuntimeEngine(
        compiled,
      ).parse(input, semanticObservationSink: events.add);
      expect(result.value, 7);
      expect(events, hasLength(2));
      expect(events.first.targetRule, 'Child');
      expect(events.first.regexIndex, rawIndex);

      final index = SemanticIndex.fromSource(
        source,
        options: const SemanticIndexOptions(
          logicalName: 'filtered-selectors.spec',
          sourceDetailCeiling: SemanticSourceDetail.text,
        ),
      );
      final slots = index
          .query(
            SemanticQuery(
              operation: SemanticQueryOperation.list,
              recordKinds: const ['regex_slot'],
              source: const SemanticQuerySource(
                detail: SemanticSourceDetail.text,
              ),
            ),
          )
          .records
          .where((slot) => slot.ownerId == 'rule:Child');
      expect(slots.map((slot) => slot.id), [
        'regex:rule:Child:0',
        'regex:rule:Child:1',
      ]);
      expect(slots.map((slot) => slot.source!.excerpt), ['/y/', 'third=/z/']);
      final staticRelations = index.query(
        SemanticQuery(
          operation: SemanticQueryOperation.relations,
          subjects: const ['edge:rule:Top:0'],
          relationKinds: const ['dispatches_to', 'selects_regex'],
          budget: const SemanticQueryBudget(maxDepth: 1),
        ),
      );
      expect(staticRelations.ok, isTrue);
      expect(staticRelations.relations.map((relation) => relation.toId), [
        'rule:Child',
        if (publishedId != null) publishedId,
      ]);

      final invalidObservation = throwsA(
        isA<SemanticIndexError>().having(
          (error) => error.code,
          'code',
          'semantic_index_invalid_observation',
        ),
      );
      if (publishedId == null) {
        expect(
          () => index.withExecutionObservation(events),
          invalidObservation,
        );
        return;
      }
      final observed = index.withExecutionObservation(events);
      final event = observed.query(
        SemanticQuery(
          operation: SemanticQueryOperation.get,
          subjects: const ['event:execution:0:0'],
          source: const SemanticQuerySource(detail: SemanticSourceDetail.text),
        ),
      );
      expect(event.records.single.source!.excerpt, excerpt);
      final observedRelations = observed.query(
        SemanticQuery(
          operation: SemanticQueryOperation.relations,
          subjects: const ['execution:0'],
          relationKinds: const ['observed_as'],
          budget: const SemanticQueryBudget(maxDepth: 1),
        ),
      );
      expect(
        observedRelations.relations.map((relation) => relation.evidenceIds),
        [
          [publishedId],
          ['rule:Top'],
        ],
      );
      final forged = RuntimeSemanticObservationEvent.regexSlotSelected(
        ruleLabel: events.first.ruleLabel,
        targetRule: 'Child',
        regexIndex: rawIndex - 1,
        position: events.first.position,
      );
      expect(
        () => index.withExecutionObservation([forged, events.last]),
        invalidObservation,
      );
    });
  }

  for (final (
        label,
        child,
        selector,
        input,
        rawIndex,
        publicIndex,
        excerpts,
        newline,
      )
      in [
        ('header', 'Child:OR /a/ /b/', '1', 'b', 1, 1, ['/a/', '/b/'], '\n'),
        (
          'duplicate body',
          'Child:OR\n /x/ /x/',
          '1',
          'x',
          1,
          1,
          ['/x/', '/x/'],
          '\n',
        ),
        (
          'Unicode CRLF',
          'Child:OR /é/ second = /β/',
          'second',
          'β',
          1,
          1,
          ['/é/', 'second = /β/'],
          '\r\n',
        ),
        (
          'default inline',
          'Child: second   = /β/ /b/',
          'second',
          'β',
          0,
          0,
          ['second   = /β/', '/b/'],
          '\n',
        ),
        (
          'lifecycle decoy',
          'Child:OR /a/ I { set(decoy, "/b/") } /b/',
          '1',
          'b',
          1,
          1,
          ['/a/', '/b/'],
          '\n',
        ),
        (
          'filtered anchor',
          'Child:OR /a/ /x/ -> Other[0] { return(5) } /b/',
          '2',
          'b',
          2,
          1,
          ['/a/', '/b/'],
          '\n',
        ),
        (
          'named after action',
          'Child:OR /a/ /x/ -> Other[0] { return(5) } second = /β/',
          'second',
          'β',
          2,
          1,
          ['/a/', 'second = /β/'],
          '\n',
        ),
        (
          'named after explicit lifecycle',
          'Child:OR /a/ I { set(decoy, 5) } second = /β/',
          'second',
          'β',
          1,
          1,
          ['/a/', 'second = /β/'],
          '\n',
        ),
        (
          'named after bare lifecycle',
          'Child:OR /a/ { set(decoy, 5) } second = /β/',
          'second',
          'β',
          1,
          1,
          ['/a/', 'second = /β/'],
          '\n',
        ),
        (
          'lifecycle name as a named slot',
          'Child:OR /a/ I = /β/',
          'I',
          'β',
          1,
          1,
          ['/a/', 'I = /β/'],
          '\n',
        ),
        (
          'multiline decoy',
          'fn ignored(value) { return("雪🙂") }\n\nChild:OR\n I {\n  set(decoy, "/b/")\n } /a//b/',
          '1',
          'b',
          1,
          1,
          ['/a/', '/b/'],
          '\n',
        ),
        (
          'Unicode function mask on the same line',
          'fn ignored(value) { return("雪🙂") } Child:OR /a/ /b/',
          '1',
          'b',
          1,
          1,
          ['/a/', '/b/'],
          '\n',
        ),
      ]) {
    test('Dart projects exact grouped matcher sources: $label', () {
      final source =
          'Top::|\n -> Child[$selector] { return(7) }\n$child\nOther:OR /q/\n'
              .replaceAll('\n', newline);
      final parsed = parseSpecWithStagedUserFunctionDefinitions(source);
      validateSpec(parsed);
      final compiled = compileSpec(parsed);
      final events = <RuntimeSemanticObservationEvent>[];
      final run = LinkedSpecRuntimeEngine(
        compiled,
      ).parse(input, semanticObservationSink: events.add);
      expect(run.value, 7);
      expect(events.first.targetRule, 'Child');
      expect(events.first.regexIndex, rawIndex);

      const options = SemanticIndexOptions(
        logicalName: 'grouped-matchers.spec',
        sourceDetailCeiling: SemanticSourceDetail.text,
      );
      for (final index in [
        SemanticIndex.fromSource(source, options: options),
        SemanticIndex.fromUtf8(utf8.encode(source), options: options),
      ]) {
        final slots = index
            .query(
              SemanticQuery(
                operation: SemanticQueryOperation.list,
                recordKinds: const ['regex_slot'],
                source: const SemanticQuerySource(
                  detail: SemanticSourceDetail.text,
                ),
              ),
            )
            .records
            .where((slot) => slot.ownerId == 'rule:Child')
            .toList();
        expect(slots.map((slot) => slot.id), [
          'regex:rule:Child:0',
          'regex:rule:Child:1',
        ]);
        final starts = [
          source.indexOf(excerpts.first),
          source.lastIndexOf(excerpts.last),
        ];
        for (final (order, slot) in slots.indexed) {
          final excerpt = excerpts[order];
          final startByte = utf8
              .encode(source.substring(0, starts[order]))
              .length;
          final endByte = startByte + utf8.encode(excerpt).length;
          expect(slot.source!.excerpt, excerpt);
          expect(
            slot.source!.span,
            index.sourceSpanForBytes(startByte, endByte),
          );
        }
        final selection = index
            .query(
              SemanticQuery(
                operation: SemanticQueryOperation.relations,
                subjects: const ['edge:rule:Top:0'],
                relationKinds: const ['selects_regex'],
                budget: const SemanticQueryBudget(maxDepth: 1),
              ),
            )
            .relations
            .single;
        expect(selection.toId, slots[publicIndex].id);
        final event = index
            .withExecutionObservation(events)
            .query(
              SemanticQuery(
                operation: SemanticQueryOperation.get,
                subjects: const ['event:execution:0:0'],
                source: const SemanticQuerySource(
                  detail: SemanticSourceDetail.text,
                ),
              ),
            )
            .records
            .single;
        expect(event.source!.excerpt, excerpts[publicIndex]);
        expect(event.source!.span, slots[publicIndex].source!.span);
      }
    });
  }

  test('Dart retains the invalid named slot diagnostic', () {
    final parsed = parseSpec('Top::|\n bad name = /x/\n');
    expect(
      () => validateSpec(parsed),
      throwsA(
        isA<SpecValidationException>().having(
          (error) => error.diagnostic?.code,
          'code',
          'regex_slot_name_invalid',
        ),
      ),
    );
  });

  // The original eight intake sources, followed by independent lexical twins.
  final cases =
      <({String member, String input, List<String> targets, List<int?> slots})>[
        (
          member: '-> ChildLong | Child[1]',
          input: 'b',
          targets: ['ChildLong', 'Child'],
          slots: [1, 1],
        ),
        (
          member: '-> Other | Child[1]',
          input: 'b',
          targets: ['Other', 'Child'],
          slots: [1, 1],
        ),
        (
          member: '-> ChildLong[1] $_block\n -> Child[1]',
          input: 'b',
          targets: ['ChildLong', 'Child'],
          slots: [1, 1],
        ),
        (member: '/x/ -> Child[1]', input: 'x', targets: ['Child'], slots: [1]),
        (
          member: '/-> Child/ -> Child[1]',
          input: '-> Child',
          targets: ['Child'],
          slots: [1],
        ),
        (
          member: '/-> Child[0]/ -> Child[1]',
          input: '-> Child0',
          targets: ['Child'],
          slots: [1],
        ),
        (
          member: '/-> Child[1]/ -> Child[1]',
          input: '-> Child1',
          targets: ['Child'],
          slots: [1],
        ),
        (
          member: '/-> Child/ -> Child',
          input: '-> Child',
          targets: ['Child'],
          slots: [null],
        ),
        (
          member: '/-> Child[1]/ -> Child[0]',
          input: '-> Child1',
          targets: ['Child'],
          slots: [0],
        ),
        (
          member: '/-> Child[1]/ -> Child',
          input: '-> Child1',
          targets: ['Child'],
          slots: [null],
        ),
        (
          member: r'/\/-> Child[0]/ -> Child[1]',
          input: '/-> Child0',
          targets: ['Child'],
          slots: [1],
        ),
        (
          member: r'/[\/]-> Child[0]/ -> Child[1]',
          input: '/-> Child0',
          targets: ['Child'],
          slots: [1],
        ),
        (
          member: '/[{}]-> Child[0]/ -> Child[1]',
          input: '{-> Child0',
          targets: ['Child'],
          slots: [1],
        ),
        (
          member: '/"-> Child[0]"/ -> Child[1]',
          input: '"-> Child0"',
          targets: ['Child'],
          slots: [1],
        ),
        (
          member: '/-> ChildLong[0]/ -> Child[1]',
          input: '-> ChildLong0',
          targets: ['Child'],
          slots: [1],
        ),
        (
          member: '/-> Child[0]-> Child[1]/ -> Child[1]',
          input: '-> Child0-> Child1',
          targets: ['Child'],
          slots: [1],
        ),
        (
          member: '/é🙂-> Étage[0]/ -> Étage[1]',
          input: 'é🙂-> Étage0',
          targets: ['Étage'],
          slots: [1],
        ),
        (
          member: '/-> Child[0]/ -> Child | Child[1]',
          input: '-> Child0',
          targets: ['Child', 'Child'],
          slots: [1, 1],
        ),
        (
          member: '-> Child | Other',
          input: 'a',
          targets: ['Child', 'Other'],
          slots: [null, null],
        ),
        (
          member:
              '/x/ -> Child[1] { note = "-> Other[0]"; return(match_text()) }\n /y/ -> Child[0]',
          input: 'y',
          targets: ['Child', 'Child'],
          slots: [1, 0],
        ),
      ];

  for (final (position, entry) in cases.indexed) {
    test('authored edge selector $position: ${entry.member}', () {
      final source = 'Top::\n ${entry.member} $_block\n$_targets';
      final parsed = parseSpec(source);
      final compiled = compileSpec(parsed);
      final expectedSlots = [for (final slot in entry.slots) slot ?? 0];
      final expectedForms = [
        for (final slot in entry.slots) slot == null ? 'direct' : 'indexed',
      ];
      final authored = parsed.rules.first.body
          .map((element) => element.kind)
          .whereType<ActionEdgeBodyElementKind>()
          .expand((element) => element.targets)
          .toList();
      expect(authored.map((target) => target.label), entry.targets);
      expect(authored.map((target) => target.index), expectedSlots);
      expect(authored.map((target) => target.selectorKind), [
        for (final form in expectedForms)
          form == 'indexed' ? 'numeric' : 'unindexed',
      ]);
      final edges = compiled.rulesByLabel['Top']!.actionEdges;
      expect(edges.map((edge) => edge.targets.single.label), entry.targets);
      expect(edges.map((edge) => edge.childRegexIndex), expectedSlots);
      expect(edges.every((edge) => edge.code != null), isTrue);
      expect(
        LinkedSpecRuntimeEngine(compiled).parse(entry.input).value,
        entry.input,
      );

      final index = SemanticIndex.fromSource(
        source,
        options: const SemanticIndexOptions(
          logicalName: 'edge-selectors.spec',
          sourceDetailCeiling: SemanticSourceDetail.text,
        ),
      );
      final response = index
          .query(
            SemanticQuery(
              operation: SemanticQueryOperation.list,
              recordKinds: const ['edge'],
              source: const SemanticQuerySource(
                detail: SemanticSourceDetail.text,
              ),
            ),
          )
          .toJson();
      expect(response['ok'], isTrue);
      expect(response['diagnostics'], isEmpty);
      final records = (response['records']! as List<Object?>)
          .cast<Map<String, Object?>>()
          .toList();
      expect(records.map((record) => record['id']), [
        for (var i = 0; i < entry.targets.length; i++) 'edge:rule:Top:$i',
      ]);
      expect(
        records.map(
          (record) => (record['facts']! as Map<String, Object?>)['source_form'],
        ),
        expectedForms,
      );
      expect(
        records.map((record) {
          final facts = record['facts']! as Map<String, Object?>;
          expect(facts['has_block'], isTrue);
          return (facts['target_shape']! as Map<String, Object?>)['kind'];
        }),
        [
          for (final form in expectedForms)
            form == 'indexed' ? 'regex_slot' : 'rule',
        ],
      );
      final members = source
          .split('\n\n')
          .first
          .split('\n')
          .skip(1)
          .where((line) => line.trim().isNotEmpty)
          .map((line) => line.trim())
          .toList();
      for (var i = 0; i < records.length; i++) {
        final member = members.length == 1 ? members.single : members[i];
        _expectSource(source, records[i], member, source.indexOf(member));
      }
    });
  }

  test(
    'multiline quoted decoys preserve CRLF and scalar source coordinates',
    () {
      const member =
          '/é🙂-> Étage[0]/ -> Étage[1] {\r\n'
          ' note = "-> Étage[0] [1]"\r\n'
          ' return(match_text())\r\n }';
      final source = 'Top::\r\n $member\r\n$_targets';
      final index = SemanticIndex.fromSource(
        source,
        options: const SemanticIndexOptions(
          logicalName: 'edge-selectors.spec',
          sourceDetailCeiling: SemanticSourceDetail.text,
        ),
      );
      final response = index
          .query(
            SemanticQuery(
              operation: SemanticQueryOperation.list,
              recordKinds: const ['edge'],
              source: const SemanticQuerySource(
                detail: SemanticSourceDetail.text,
              ),
            ),
          )
          .toJson();
      final edge =
          (response['records']! as List<Object?>).single
              as Map<String, Object?>;
      expect(
        (edge['facts']! as Map<String, Object?>)['source_form'],
        'indexed',
      );
      _expectSource(source, edge, member, source.indexOf(member));
    },
  );
}

void _expectSource(
  String source,
  Map<String, Object?> record,
  String excerpt,
  int start,
) {
  final ref = record['source']! as Map<String, Object?>;
  final span = ref['span']! as Map<String, Object?>;
  expect(ref['logical_name'], 'edge-selectors.spec');
  expect(ref['excerpt'], excerpt);
  for (final (key, offset) in [
    ('start', start),
    ('end', start + excerpt.length),
  ]) {
    final prefix = source.substring(0, offset);
    expect(span['${key}_byte'], utf8.encode(prefix).length);
    expect(span['${key}_line'], '\n'.allMatches(prefix).length + 1);
    expect(
      span['${key}_column'],
      prefix.substring(prefix.lastIndexOf('\n') + 1).runes.length + 1,
    );
  }
  expect(
    utf8.decode(
      utf8
          .encode(source)
          .sublist(span['start_byte']! as int, span['end_byte']! as int),
    ),
    excerpt,
  );
}
