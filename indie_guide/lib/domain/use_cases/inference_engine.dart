import '../models/rule.dart';
import '../models/recommendation.dart';

/// Forward-chaining inference engine.
///
/// Takes user-provided facts and evaluates them against the knowledge base
/// rules. Fires matching rules in priority order (conflict resolution) and
/// returns a list of [Recommendation]s with traffic-light severity.
class InferenceEngine {
  final List<Rule> rules;

  const InferenceEngine({required this.rules});

  /// Run forward chaining on the provided [userFacts].
  ///
  /// 1. Match — find all rules whose conditions are satisfied.
  /// 2. Resolve — sort by priority (lower number = fires first).
  /// 3. Fire — collect recommendations, add derived facts to working memory.
  /// 4. Repeat until no new rules fire.
  List<Recommendation> evaluate(Map<String, String> userFacts) {
    final workingMemory = Map<String, String>.from(userFacts);
    final firedRuleIds = <String>{};
    final recommendations = <Recommendation>[];

    // Keep iterating as long as there are unfired rules that match
    while (true) {
      // Match: find satisfied, unfired rules
      final candidates = rules
          .where((r) =>
              !firedRuleIds.contains(r.id) && r.isSatisfiedBy(workingMemory))
          .toList();

      if (candidates.isEmpty) break;

      // Resolve: sort by priority (ascending — 1 fires before 4)
      candidates.sort((a, b) => a.priority.compareTo(b.priority));

      // Fire the highest-priority rule
      final rule = candidates.first;
      firedRuleIds.add(rule.id);

      // Parse zone from actions
      final zoneStr = rule.actions['zone'] ?? 'green';
      final zone = _parseZone(zoneStr);

      recommendations.add(Recommendation(
        ruleId: rule.id,
        module: rule.module,
        actions: Map.from(rule.actions)..remove('zone'),
        why: rule.why,
        zone: zone,
      ));

      // Write derived facts back to working memory
      for (final entry in rule.actions.entries) {
        if (entry.key != 'zone' && !workingMemory.containsKey(entry.key)) {
          workingMemory[entry.key] = entry.value;
        }
      }
    }

    // Sort final results: red first, then yellow, then green
    recommendations.sort((a, b) {
      const zoneOrder = {Zone.red: 0, Zone.yellow: 1, Zone.green: 2};
      return zoneOrder[a.zone]!.compareTo(zoneOrder[b.zone]!);
    });

    return recommendations;
  }

  Zone _parseZone(String value) {
    switch (value.toLowerCase()) {
      case 'red':
        return Zone.red;
      case 'yellow':
        return Zone.yellow;
      default:
        return Zone.green;
    }
  }
}
