part of 'semantic_index.dart';

// FUTURE-PARITY-BACKLOG.10.5.5.2 — immutable observed runtime projection.

const _semanticExecutionId = 'execution:0';

_SemanticStaticProjection _buildSemanticRuntimeProjection(
  _SemanticStaticProjection staticProjection,
  List<RuntimeSemanticObservationEvent> observation,
) {
  if (observation.isEmpty) {
    throw _invalidSemanticObservation(
      'Execution observation must contain at least one event',
    );
  }
  if (staticProjection.snapshot.state != SemanticSnapshotState.compiled ||
      staticProjection.snapshot.hasExecution) {
    throw _invalidSemanticObservation(
      'Execution observations require a compiled static semantic snapshot',
    );
  }
  for (final event in observation) {
    _validateSemanticObservationEvent(event);
  }

  final resultEvents = observation
      .where(
        (event) =>
            event.eventKind == RuntimeSemanticObservationEventKind.ruleResult,
      )
      .toList();
  if (resultEvents.length != 1 ||
      observation.last.eventKind !=
          RuntimeSemanticObservationEventKind.ruleResult) {
    throw _invalidSemanticObservation(
      'Completed execution observation must contain exactly one final rule result',
    );
  }
  final resultEvent = resultEvents.single;
  if (resultEvent.status != 'succeeded') {
    throw _invalidSemanticObservation(
      'Final rule-result observation must report succeeded status',
    );
  }
  final inputIdentity = resultEvent.inputIdentity;
  if (inputIdentity == null || !_isSemanticInputIdentity(inputIdentity)) {
    throw _invalidSemanticObservation(
      'Final rule-result observation must carry a stable input identity',
    );
  }

  final recordById = <String, Map<String, Object?>>{
    for (final record in staticProjection.records)
      record['id']! as String: record,
  };
  final ruleByName = <String, Map<String, Object?>>{
    for (final record in staticProjection.records)
      if (record['kind'] == 'rule' && record['name'] is String)
        record['name']! as String: record,
  };
  final edgesBySelection = <(String, String), List<Map<String, Object?>>>{};
  for (final selection in staticProjection.actionEdgeSlotIds.entries) {
    final edge = recordById[selection.key]!;
    final ownerId = edge['owner_id']! as String;
    (edgesBySelection[(ownerId, selection.value)] ??= []).add(edge);
  }

  final resultRule = ruleByName[resultEvent.ruleLabel];
  if (resultRule == null) {
    throw _invalidSemanticObservation(
      "Observed result rule '${resultEvent.ruleLabel}' does not exist in the semantic index",
    );
  }
  final spec = recordById[_semanticSpecId];
  if (spec == null) {
    throw _invalidSemanticObservation(
      'Static semantic projection has no spec record',
    );
  }
  final specFacts = spec['facts']! as Map<String, Object?>;
  if (specFacts['entry_rule_id'] != resultRule['id']) {
    throw _invalidSemanticObservation(
      'Observed final result does not belong to the selected entry rule',
    );
  }
  final resultRuleId = resultRule['id']! as String;
  final ruleFacts = resultRule['facts']! as Map<String, Object?>;
  final entryRecords = staticProjection.records.where(
    (record) => record['owner_id'] == resultRuleId,
  );
  final resultShapes = [
    _requiredSemanticObservationShape(
      resultRule,
      'Final result rule has no value shape',
    ),
  ];
  var hasExit = false;
  for (final record in entryRecords.where(
    (item) => item['kind'] == 'lifecycle',
  )) {
    final facts = record['facts']! as Map<String, Object?>;
    hasExit = hasExit || facts['marker'] == 'E';
    resultShapes.add(
      _requiredSemanticObservationShape(record, 'Lifecycle has no value shape'),
    );
  }
  final repetition = ruleFacts['is_repetition'] == true;
  final actionMayPreemptExit = hasExit && !repetition;
  if (actionMayPreemptExit) {
    // Blind edges can return even though they emit no slot selection.
    for (final record in entryRecords.where((item) => item['kind'] == 'edge')) {
      final facts = record['facts']! as Map<String, Object?>;
      if (facts['ownership'] == 'blind') {
        resultShapes.add(
          _requiredSemanticObservationShape(
            record,
            'Blind edge has no value shape',
          ),
        );
      }
    }
  }
  final orderedEvents =
      staticProjection.orderedEventsPerGroup[resultEvent.ruleLabel] ?? 0;
  final eventsPerGroup = orderedEvents == 0 ? 1 : orderedEvents;
  final ownership = ruleFacts['edge_ownership'];
  var minimumGroups = 0;
  if (ownership != 'blind' && ownership != 'mixed') {
    if (repetition) {
      minimumGroups = ruleFacts['rep_min'] as int? ?? 0;
    } else if (orderedEvents > 0 || (!hasExit && ownership == 'action')) {
      minimumGroups = 1;
    }
  }

  final records = [
    for (final record in staticProjection.records) _detachedFields(record),
  ];
  final relations = [
    for (final relation in staticProjection.relations)
      _detachedFields(relation),
  ];
  var entrySlotEvents = 0;
  late final Map<String, Object?> resultShape;
  for (final (order, event) in observation.indexed) {
    final String name;
    final String? source;
    final Map<String, Object?> valueShape;
    final String evidenceId;
    switch (event.eventKind) {
      case RuntimeSemanticObservationEventKind.regexSlotSelected:
        final rule = ruleByName[event.ruleLabel];
        if (rule == null) {
          throw _invalidSemanticObservation(
            "Observed selecting rule '${event.ruleLabel}' does not exist in the semantic index",
          );
        }
        final targetRule = event.targetRule!;
        final regexIndex = event.regexIndex!;
        final slotId =
            staticProjection.compiledRegexSlotIds[(targetRule, regexIndex)];
        if (slotId == null) {
          throw _invalidSemanticObservation(
            "Observed regex slot '$targetRule[$regexIndex]' does not exist in the semantic index",
          );
        }
        final ruleId = rule['id']! as String;
        final edges = edgesBySelection[(ruleId, slotId)];
        final structural =
            targetRule == event.ruleLabel &&
            staticProjection.structuralSlotIds.contains(slotId);
        if (edges == null && !structural) {
          throw _invalidSemanticObservation(
            "Observed selecting rule '${event.ruleLabel}' does not select regex slot '$targetRule[$regexIndex]'",
          );
        }
        name = 'slot selected';
        source = recordById[slotId]!['source'] as String?;
        valueShape = structural
            ? _semanticValueShape('unknown')
            : _semanticCommonShape(
                edges!.map(
                  (edge) => _requiredSemanticObservationShape(
                    edge,
                    'Observed selection edge has no value shape',
                  ),
                ),
              );
        if (ruleId == resultRuleId) {
          entrySlotEvents += 1;
          if (actionMayPreemptExit && edges != null) {
            resultShapes.add(valueShape);
          }
        }
        evidenceId = slotId;
      case RuntimeSemanticObservationEventKind.ruleResult:
        if (order + 1 != observation.length) {
          throw _invalidSemanticObservation(
            'Rule-result event must be the final observation event',
          );
        }
        resultShape = entrySlotEvents ~/ eventsPerGroup >= minimumGroups
            ? _semanticCommonShape(resultShapes)
            : _semanticValueShape('unknown');
        name = 'rule result';
        source = resultRule['source'] as String?;
        valueShape = resultShape;
        evidenceId = resultRuleId;
    }
    final eventId = 'event:$_semanticExecutionId:$order';
    records.add(
      _semanticRecord(
        id: eventId,
        kind: 'event',
        name: name,
        ownerId: _semanticExecutionId,
        order: order,
        source: source,
        facts: {
          'event_kind': event.eventKind.wireName,
          'position': event.position,
          'value_shape': _detachedFields(valueShape),
        },
      ),
    );
    relations.add(
      _semanticRelation(
        kind: 'observed_as',
        fromId: _semanticExecutionId,
        toId: eventId,
        order: order,
        source: source,
        evidenceIds: [evidenceId],
      ),
    );
  }

  records.add(
    _semanticRecord(
      id: _semanticExecutionId,
      kind: 'execution',
      name: 'caller observation',
      ownerId: _semanticSpecId,
      order: 0,
      source: null,
      facts: {
        'input_identity': inputIdentity,
        'status': 'succeeded',
        'result_shape': _detachedFields(resultShape),
      },
    ),
  );
  _canonicalizeSemanticProjection(records, relations);
  return _SemanticStaticProjection(
    snapshot: SemanticSnapshot(
      id: staticProjection.snapshot.id,
      state: staticProjection.snapshot.state,
      hasExecution: true,
      sourceDetailCeiling: staticProjection.snapshot.sourceDetailCeiling,
      contentDigestAvailable: staticProjection.snapshot.contentDigestAvailable,
    ),
    sourceRefs: _detachedFields(staticProjection.sourceRefs),
    records: records,
    relations: relations,
    compiledRegexSlotIds: staticProjection.compiledRegexSlotIds,
    actionEdgeSlotIds: staticProjection.actionEdgeSlotIds,
    structuralSlotIds: staticProjection.structuralSlotIds,
    orderedEventsPerGroup: staticProjection.orderedEventsPerGroup,
  );
}

void _validateSemanticObservationEvent(RuntimeSemanticObservationEvent event) {
  if (event.contractId != linkedSpecSemanticExecutionObservationContract) {
    throw _invalidSemanticObservation(
      'Execution observation event contract is unsupported',
    );
  }
  if (event.ruleLabel.isEmpty) {
    throw _invalidSemanticObservation(
      'Execution observation rule label is missing',
    );
  }
  if (event.position < 0) {
    throw _invalidSemanticObservation(
      'Execution observation position must be nonnegative',
    );
  }
  switch (event.eventKind) {
    case RuntimeSemanticObservationEventKind.regexSlotSelected:
      if (event.targetRule == null || event.targetRule!.isEmpty) {
        throw _invalidSemanticObservation(
          'Regex-slot observation target rule is missing',
        );
      }
      if (event.regexIndex == null) {
        throw _invalidSemanticObservation(
          'Regex-slot observation index is missing',
        );
      }
      if (event.regexIndex! < 0) {
        throw _invalidSemanticObservation(
          'Regex-slot observation index must be nonnegative',
        );
      }
      if (event.inputIdentity != null || event.status != null) {
        throw _invalidSemanticObservation(
          'Regex-slot observation cannot carry result identity or status',
        );
      }
    case RuntimeSemanticObservationEventKind.ruleResult:
      if (event.targetRule != null || event.regexIndex != null) {
        throw _invalidSemanticObservation(
          'Rule-result observation cannot carry regex-slot identity',
        );
      }
  }
}

Map<String, Object?> _requiredSemanticObservationShape(
  Map<String, Object?> record,
  String message,
) {
  final facts = record['facts']! as Map<String, Object?>;
  final shape = facts['value_shape'];
  if (shape is! Map<String, Object?>) {
    throw _invalidSemanticObservation(message);
  }
  return shape;
}

bool _isSemanticInputIdentity(String value) =>
    RegExp(r'^input:sha256:[0-9a-f]{64}$').hasMatch(value);

SemanticIndexError _invalidSemanticObservation(String message) =>
    SemanticIndexError(
      stage: 'execution_observation',
      code: 'semantic_index_invalid_observation',
      message: message,
    );
