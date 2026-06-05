/// The severity zone for a recommendation (traffic-light system).
enum Zone { red, yellow, green }

/// A single recommendation produced by the inference engine.
class Recommendation {
  final String ruleId;
  final String module;
  final Map<String, String> actions;
  final String why;
  final Zone zone;

  const Recommendation({
    required this.ruleId,
    required this.module,
    required this.actions,
    required this.why,
    required this.zone,
  });

  /// Friendly module name for display.
  String get moduleLabel {
    switch (module) {
      case 'scope_planning':
        return 'Scope & Planning';
      case 'engine_setup':
        return 'Engine & Setup';
      case 'performance_troubleshooting':
        return 'Performance';
      case 'mechanics_narrative':
        return 'Mechanics & Narrative';
      case 'asset_visual':
        return 'Assets & Visuals';
      case 'timeline_planning':
        return 'Timeline & Milestones';
      case 'budget_resources':
        return 'Budget & Resources';
      default:
        return module;
    }
  }

  /// The main advice text, derived from the most descriptive action value.
  String get summary {
    // Prefer longer descriptive fields over short enum values
    final descriptive = actions.entries
        .where((e) => e.value.length > 20)
        .toList();
    if (descriptive.isNotEmpty) {
      return descriptive.map((e) => e.value).join(' ');
    }
    return actions.values.join(', ');
  }
}
