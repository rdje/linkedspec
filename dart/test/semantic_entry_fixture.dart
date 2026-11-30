import 'dart:convert';
import 'dart:io';

final _schema =
    (jsonDecode(
              File(
                '../capability_conformance/semantic_introspection_contract.json',
              ).readAsStringSync(),
            )
            as Map<String, Object?>)['schema']!
        as Map<String, Object?>;

Map<String, Object?> _copy(Map<String, Object?> value) =>
    jsonDecode(jsonEncode(value)) as Map<String, Object?>;

List<Map<String, Object?>> _rows(Map<String, Object?> owner, String key) =>
    (owner[key]! as List<Object?>).cast<Map<String, Object?>>();

Map<String, Object?> _facts(Map<String, Object?> record) =>
    record['facts']! as Map<String, Object?>;

/// Extend a detached expected snapshot with the authored graph entry example.
void addExpectedEntryExplanation(
  Map<String, Object?> snapshot,
  Map<String, Object?> model,
) {
  final graph = _rows(
    model,
    'snapshots',
  ).singleWhere((row) => row['id'] == 'graph');
  final records = _rows(snapshot, 'records');
  final spec = _facts(records.singleWhere((row) => row['id'] == 'spec:0'));
  if (spec['entry_selection_basis'] != 'first_marker') {
    throw StateError('Expected a first-marker fixture.');
  }
  final entryId = spec['entry_rule_id'];
  final entry = records.singleWhere((row) => row['id'] == entryId);
  const decisionId = 'decision:entry:spec:0';
  for (final row in _rows(graph, 'records')) {
    if (row['id'] != decisionId && row['owner_id'] != decisionId) continue;
    final item = _copy(row)..['source'] = entry['source'];
    final facts = _facts(item);
    if (item['id'] == decisionId) {
      facts['outcome'] = entryId;
    } else if (facts['rule_code'] == 'entry_first_marker') {
      facts['summary'] =
          'The first authored entry marker selects ${entry['name']}.';
      facts['input_ids'] = [entryId];
      (facts['output_fact']! as Map<String, Object?>)['value'] = entryId;
    }
    records.add(item);
  }
  final recordKinds = _schema['record_kinds']! as List<Object?>;
  records.sort((left, right) {
    final kind = recordKinds
        .indexOf(left['kind'])
        .compareTo(recordKinds.indexOf(right['kind']));
    if (kind != 0) return kind;
    final order = (left['order']! as int).compareTo(right['order']! as int);
    if (order != 0) return order;
    return (left['id']! as String).compareTo(right['id']! as String);
  });
  final ranks = {for (final (index, row) in records.indexed) row['id']: index};
  final relations = _rows(snapshot, 'relations');
  for (final row in _rows(graph, 'relations')) {
    if (row['from_id'] == decisionId) {
      relations.add(
        _copy(row)
          ..['source'] = entry['source']
          ..['evidence_ids'] = [entryId],
      );
    }
  }
  final relationKinds = _schema['relation_kinds']! as List<Object?>;
  relations.sort((left, right) {
    final source = ranks[left['from_id']]!.compareTo(ranks[right['from_id']]!);
    if (source != 0) return source;
    final kind = relationKinds
        .indexOf(left['kind'])
        .compareTo(relationKinds.indexOf(right['kind']));
    if (kind != 0) return kind;
    final target = ranks[left['to_id']]!.compareTo(ranks[right['to_id']]!);
    if (target != 0) return target;
    return (left['id']! as String).compareTo(right['id']! as String);
  });
}
