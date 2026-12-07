//! Immutable runtime projection derived from one completed typed observation.

use super::static_projection::{
    SemanticRecord, SemanticStaticProjection, canonicalize, common_shape, record, relation,
    value_shape,
};
use super::{SemanticIndexError, SemanticSnapshotState};
use crate::{
    RUNTIME_SEMANTIC_OBSERVATION_CONTRACT, RuntimeSemanticObservationEvent,
    RuntimeSemanticObservationEventKind,
};
use serde_json::{Value, json};
use std::collections::BTreeMap;

const SPEC_ID: &str = "spec:0";
const EXECUTION_ID: &str = "execution:0";

pub(super) fn build(
    static_projection: &SemanticStaticProjection,
    observation: &[RuntimeSemanticObservationEvent],
) -> Result<SemanticStaticProjection, SemanticIndexError> {
    if observation.is_empty() {
        return Err(invalid(
            "Execution observation must contain at least one event",
        ));
    }
    if static_projection.snapshot.state != SemanticSnapshotState::Compiled
        || static_projection.snapshot.has_execution
    {
        return Err(invalid(
            "Execution observations require a compiled static semantic snapshot",
        ));
    }
    for event in observation {
        validate_event(event)?;
    }

    let result_events = observation
        .iter()
        .filter(|event| event.event_kind == RuntimeSemanticObservationEventKind::RuleResult)
        .collect::<Vec<_>>();
    if result_events.len() != 1
        || observation.last().map(|event| event.event_kind)
            != Some(RuntimeSemanticObservationEventKind::RuleResult)
    {
        return Err(invalid(
            "Completed execution observation must contain exactly one final rule result",
        ));
    }
    let result_event = result_events[0];
    if result_event.status.as_deref() != Some("succeeded") {
        return Err(invalid(
            "Final rule-result observation must report succeeded status",
        ));
    }
    let Some(input_identity) = result_event.input_identity.as_deref() else {
        return Err(invalid(
            "Final rule-result observation must carry a stable input identity",
        ));
    };
    if !is_input_identity(input_identity) {
        return Err(invalid(
            "Final rule-result observation must carry a stable input identity",
        ));
    }

    let record_by_id = static_projection
        .records
        .iter()
        .map(|item| (item.id.clone(), item.clone()))
        .collect::<BTreeMap<_, _>>();
    let rule_by_name = static_projection
        .records
        .iter()
        .filter(|item| item.kind == "rule")
        .filter_map(|item| item.name.as_ref().map(|name| (name.clone(), item.clone())))
        .collect::<BTreeMap<_, _>>();
    let mut edges_by_selection: BTreeMap<_, Vec<_>> = BTreeMap::new();
    let indexed_selections = static_projection
        .relations
        .iter()
        .filter(|item| item.kind == "selects_regex")
        .map(|item| (&item.from_id, &item.to_id));
    for (edge_id, slot_id) in indexed_selections.chain(&static_projection.direct_edge_slot_ids) {
        let Some(edge) = record_by_id.get(edge_id) else {
            continue;
        };
        if edge.kind != "edge" {
            continue;
        }
        let Some(owner_id) = edge.owner_id.as_ref() else {
            continue;
        };
        edges_by_selection
            .entry((owner_id.clone(), slot_id.clone()))
            .or_default()
            .push(edge);
    }

    let Some(result_rule) = rule_by_name.get(&result_event.rule_label) else {
        return Err(invalid(format!(
            "Observed result rule '{}' does not exist in the semantic index",
            result_event.rule_label
        )));
    };
    let Some(spec) = record_by_id.get(SPEC_ID) else {
        return Err(invalid("Static semantic projection has no spec record"));
    };
    if spec.facts.get("entry_rule_id").and_then(Value::as_str) != Some(result_rule.id.as_str()) {
        return Err(invalid(
            "Observed final result does not belong to the selected entry rule",
        ));
    }
    let entry_records = static_projection
        .records
        .iter()
        .filter(|item| item.owner_id.as_deref() == Some(result_rule.id.as_str()));
    let mut result_shapes = vec![required_shape(
        result_rule,
        "Final result rule has no value shape",
    )?];
    let mut has_exit = false;
    for lifecycle in entry_records
        .clone()
        .filter(|item| item.kind == "lifecycle")
    {
        has_exit |= lifecycle.facts["marker"] == "E";
        result_shapes.push(required_shape(lifecycle, "Lifecycle has no value shape")?);
    }
    let repetition = result_rule.facts["is_repetition"] == true;
    let action_may_preempt_exit = has_exit && !repetition;
    if action_may_preempt_exit {
        // Blind actions can return without a slot-selection event.
        for edge in
            entry_records.filter(|item| item.kind == "edge" && item.facts["ownership"] == "blind")
        {
            result_shapes.push(required_shape(edge, "Blind edge has no value shape")?);
        }
    }
    let ordered_step_count = static_projection
        .ordered_step_counts
        .get(&result_rule.id)
        .copied()
        .unwrap_or_default();
    let slots_per_iteration = ordered_step_count.max(1);
    let minimum_iterations = if matches!(
        result_rule.facts["edge_ownership"].as_str(),
        Some("blind" | "mixed")
    ) {
        0
    } else if repetition {
        result_rule.facts["rep_min"].as_u64().unwrap_or_default()
    } else if ordered_step_count > 0
        || (!has_exit && result_rule.facts["edge_ownership"] == "action")
    {
        1
    } else {
        0
    };

    let mut projection = static_projection.clone();
    projection.snapshot.has_execution = true;
    let mut entry_slots = 0;
    let mut result_shape = value_shape("unknown");
    for (order, event) in observation.iter().enumerate() {
        let (name, source, value_shape, evidence_id) = match event.event_kind {
            RuntimeSemanticObservationEventKind::RegexSlotSelected => {
                let Some(rule) = rule_by_name.get(&event.rule_label) else {
                    return Err(invalid(format!(
                        "Observed selecting rule '{}' does not exist in the semantic index",
                        event.rule_label
                    )));
                };
                let target_rule = event
                    .target_rule
                    .as_ref()
                    .expect("slot event schema was validated");
                let regex_index = event.regex_index.expect("slot event schema was validated");
                let Some(slot) = static_projection
                    .compiled_regex_slot_ids
                    .get(target_rule)
                    .and_then(|slots| slots.get(&regex_index))
                    .and_then(|slot_id| record_by_id.get(slot_id))
                else {
                    return Err(invalid(format!(
                        "Observed regex slot '{target_rule}[{regex_index}]' does not exist in the semantic index"
                    )));
                };
                let edges = edges_by_selection.get(&(rule.id.clone(), slot.id.clone()));
                let structural = slot.owner_id.as_deref() == Some(rule.id.as_str())
                    && static_projection.structural_slot_ids.contains(&slot.id);
                if edges.is_none() && !structural {
                    return Err(invalid(format!(
                        "Observed selecting rule '{}' does not select regex slot '{target_rule}[{regex_index}]'",
                        event.rule_label
                    )));
                }
                let mut shapes = edges
                    .into_iter()
                    .flatten()
                    .map(|edge| required_shape(edge, "Observed selection edge has no value shape"))
                    .collect::<Result<Vec<_>, _>>()?;
                if structural {
                    shapes.push(value_shape("unknown"));
                }
                let slot_shape = common_shape(shapes.into_iter());
                if rule.id == result_rule.id {
                    entry_slots += 1;
                    if action_may_preempt_exit && edges.is_some() {
                        result_shapes.push(slot_shape.clone());
                    }
                }
                (
                    "slot selected",
                    slot.source.clone(),
                    slot_shape,
                    slot.id.clone(),
                )
            }
            RuntimeSemanticObservationEventKind::RuleResult => {
                if order + 1 != observation.len() {
                    return Err(invalid(
                        "Rule-result event must be the final observation event",
                    ));
                }
                if (entry_slots / slots_per_iteration) as u64 >= minimum_iterations {
                    result_shape = common_shape(result_shapes.drain(..));
                }
                (
                    "rule result",
                    result_rule.source.clone(),
                    result_shape.clone(),
                    result_rule.id.clone(),
                )
            }
        };
        let event_id = format!("event:{EXECUTION_ID}:{order}");
        projection.records.push(record(
            &event_id,
            "event",
            Some(name.to_string()),
            Some(EXECUTION_ID.to_string()),
            order,
            source.clone(),
            json!({
                "event_kind": event.event_kind,
                "position": event.position,
                "value_shape": value_shape,
            }),
        ));
        projection.relations.push(relation(
            "observed_as",
            EXECUTION_ID,
            &event_id,
            order,
            source,
            vec![evidence_id],
        ));
    }

    projection.records.push(record(
        EXECUTION_ID,
        "execution",
        Some("caller observation".to_string()),
        Some(SPEC_ID.to_string()),
        0,
        None,
        json!({
            "input_identity": input_identity,
            "status": "succeeded",
            "result_shape": result_shape,
        }),
    ));
    canonicalize(&mut projection);
    Ok(projection)
}

fn validate_event(event: &RuntimeSemanticObservationEvent) -> Result<(), SemanticIndexError> {
    if event.contract_id != RUNTIME_SEMANTIC_OBSERVATION_CONTRACT {
        return Err(invalid(
            "Execution observation event contract is unsupported",
        ));
    }
    if event.rule_label.is_empty() {
        return Err(invalid("Execution observation rule label is missing"));
    }
    match event.event_kind {
        RuntimeSemanticObservationEventKind::RegexSlotSelected => {
            if event.target_rule.as_deref().is_none_or(str::is_empty) {
                return Err(invalid("Regex-slot observation target rule is missing"));
            }
            if event.regex_index.is_none() {
                return Err(invalid("Regex-slot observation index is missing"));
            }
            if event.input_identity.is_some() || event.status.is_some() {
                return Err(invalid(
                    "Regex-slot observation cannot carry result identity or status",
                ));
            }
        }
        RuntimeSemanticObservationEventKind::RuleResult => {
            if event.target_rule.is_some() || event.regex_index.is_some() {
                return Err(invalid(
                    "Rule-result observation cannot carry regex-slot identity",
                ));
            }
        }
    }
    Ok(())
}

fn required_shape(record: &SemanticRecord, message: &str) -> Result<Value, SemanticIndexError> {
    record
        .facts
        .get("value_shape")
        .filter(|shape| shape.is_object())
        .cloned()
        .ok_or_else(|| invalid(message))
}

fn is_input_identity(value: &str) -> bool {
    value.strip_prefix("input:sha256:").is_some_and(|digest| {
        digest.len() == 64
            && digest
                .bytes()
                .all(|byte| byte.is_ascii_digit() || (b'a'..=b'f').contains(&byte))
    })
}

fn invalid(message: impl Into<String>) -> SemanticIndexError {
    SemanticIndexError::new(
        "execution_observation",
        "semantic_index_invalid_observation",
        message,
    )
}
