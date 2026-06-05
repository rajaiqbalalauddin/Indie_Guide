import 'package:flutter_test/flutter_test.dart';
import 'package:indie_guide/domain/models/rule.dart';
import 'package:indie_guide/domain/use_cases/inference_engine.dart';
import 'package:indie_guide/domain/models/recommendation.dart';

void main() {
  group('InferenceEngine', () {
    final rules = [
      Rule(
        id: 'R-TEST-01',
        module: 'engine_setup',
        priority: 2,
        conditions: {'experience': 'beginner'},
        actions: {'recommended_engine': 'Unity', 'zone': 'green'},
        why: 'Test rule',
      ),
      Rule(
        id: 'R-TEST-02',
        module: 'scope_planning',
        priority: 1,
        conditions: {'mvp_defined': 'no'},
        actions: {'scope_warning': 'Define MVP', 'zone': 'red'},
        why: 'Scope test',
      ),
    ];

    test('fires matching rules in priority order', () {
      final engine = InferenceEngine(rules: rules);
      final results = engine.evaluate({
        'experience': 'beginner',
        'mvp_defined': 'no',
      });

      expect(results, hasLength(2));
      // Red zone (scope) should be first in output
      expect(results.first.zone, Zone.red);
      expect(results.first.ruleId, 'R-TEST-02');
    });

    test('returns empty when no rules match', () {
      final engine = InferenceEngine(rules: rules);
      final results = engine.evaluate({
        'experience': 'intermediate',
        'mvp_defined': 'yes',
      });

      expect(results, isEmpty);
    });
  });
}
