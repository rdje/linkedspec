import '../compiler/compiled_spec.dart';

final class MatchedActionEdge {
  const MatchedActionEdge({required this.edge, required this.target});

  final CompiledActionEdge edge;
  final DependencyRef target;
}

/// A required AND matcher and its occurrence-specific action, when present.
final class AndRegexStep {
  const AndRegexStep(this.regexIndex, {this.action});

  final int regexIndex;
  final MatchedActionEdge? action;

  CompiledRegexSlotIdentity? get identity {
    final selected = action;
    return selected == null
        ? null
        : CompiledRegexSlotIdentity(
            targetRule: selected.target.label,
            regexIndex: selected.edge.childRegexIndex,
          );
  }
}

List<AndRegexStep> andRequiredRegexSteps(CompiledRule rule) {
  final edges = rule.actionEdges;
  final edgeOnly =
      edges.isNotEmpty &&
      edges.every((edge) => !edge.hasParentRegex && edge.targets.length == 1);
  if (edgeOnly) {
    var increasingLocal = true;
    var previous = -1;
    for (final edge in edges) {
      final index = edge.childRegexIndex;
      if (edge.targets.single.label != rule.label ||
          index <= previous ||
          index < 0 ||
          index >= rule.regexPatterns.length) {
        increasingLocal = false;
        break;
      }
      previous = index;
    }
    if (!increasingLocal) {
      // Each authored dependency owns an action occurrence, even when two
      // dependencies select the same authored regex slot.
      return List.unmodifiable([
        for (final edge in edges)
          AndRegexStep(
            edge.regexIndex,
            action: MatchedActionEdge(edge: edge, target: edge.targets.single),
          ),
      ]);
    }
  }
  // Sparse increasing local references and anchored, mixed, or action-free
  // rules retain their complete structural catalog, including delimiters.
  return List.unmodifiable([
    for (var index = 0; index < rule.regexPatterns.length; index += 1)
      AndRegexStep(index),
  ]);
}
