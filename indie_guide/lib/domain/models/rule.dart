/// A single production rule from the knowledge base.
///
/// Anatomy: IF (conditions) THEN (actions) — with a priority for conflict
/// resolution and a plain-language justification shown to the user.
class Rule {
  final String id;
  final String module;
  final int priority;
  final Map<String, String> conditions; // fact_key → required_value
  final Map<String, String> actions; // fact_key → produced_value
  final String why;

  const Rule({
    required this.id,
    required this.module,
    required this.priority,
    required this.conditions,
    required this.actions,
    required this.why,
  });

  factory Rule.fromJson(Map<String, dynamic> json) {
    return Rule(
      id: json['id'] as String,
      module: json['module'] as String,
      priority: json['priority'] as int,
      conditions: (json['if'] as Map<String, dynamic>)
          .map((k, v) => MapEntry(k, v.toString())),
      actions: (json['then'] as Map<String, dynamic>)
          .map((k, v) => MapEntry(k, v.toString())),
      why: json['why'] as String,
    );
  }

  /// Whether every condition in this rule is satisfied by the given facts.
  bool isSatisfiedBy(Map<String, String> facts) {
    if (conditions.isEmpty) return false; // empty-condition rules don't auto-fire
    return conditions.entries.every(
      (entry) => facts[entry.key] == entry.value,
    );
  }
}
