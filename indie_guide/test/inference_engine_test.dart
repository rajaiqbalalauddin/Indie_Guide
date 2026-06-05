import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:indie_guide/domain/models/rule.dart';
import 'package:indie_guide/domain/models/question.dart';
import 'package:indie_guide/domain/models/recommendation.dart';
import 'package:indie_guide/domain/use_cases/inference_engine.dart';

void main() {
  late List<Rule> allRules;
  late List<Question> allQuestions;

  setUpAll(() {
    final file = File('assets/knowledge_base.json');
    final data = json.decode(file.readAsStringSync()) as Map<String, dynamic>;

    allRules = (data['rules'] as List<dynamic>)
        .map((r) => Rule.fromJson(r as Map<String, dynamic>))
        .toList();

    allQuestions = (data['questions'] as List<dynamic>)
        .map((q) => Question.fromJson(q as Map<String, dynamic>))
        .toList();
  });

  group('Knowledge Base Integrity', () {
    test('knowledge base loads without errors', () {
      expect(allRules, isNotEmpty);
      expect(allQuestions, isNotEmpty);
    });

    test('all rules have required fields', () {
      for (final rule in allRules) {
        expect(rule.id, isNotEmpty, reason: 'Rule must have an ID');
        expect(rule.module, isNotEmpty, reason: '${rule.id} must have a module');
        expect(rule.why, isNotEmpty, reason: '${rule.id} must have a why');
        expect(rule.priority, greaterThan(0),
            reason: '${rule.id} must have priority > 0');
        expect(rule.conditions, isNotEmpty,
            reason: '${rule.id} must have conditions (empty conditions never fire)');
        expect(rule.actions, isNotEmpty,
            reason: '${rule.id} must have actions');
        expect(rule.actions.containsKey('zone'), isTrue,
            reason: '${rule.id} must have a zone action');
      }
    });

    test('all rule IDs are unique', () {
      final ids = allRules.map((r) => r.id).toList();
      expect(ids.toSet().length, ids.length,
          reason: 'Duplicate rule IDs found');
    });

    test('all questions have required fields', () {
      for (final q in allQuestions) {
        expect(q.id, isNotEmpty, reason: 'Question must have an ID');
        expect(q.question, isNotEmpty, reason: '${q.id} must have question text');
        expect(q.category, isNotEmpty, reason: '${q.id} must have a category');
        expect(q.choices, isNotEmpty, reason: '${q.id} must have choices');
      }
    });

    test('all question IDs are unique', () {
      final ids = allQuestions.map((q) => q.id).toList();
      expect(ids.toSet().length, ids.length,
          reason: 'Duplicate question IDs found');
    });

    test('all choice IDs within a question are unique', () {
      for (final q in allQuestions) {
        final choiceIds = q.choices.map((c) => c.id).toList();
        expect(choiceIds.toSet().length, choiceIds.length,
            reason: 'Duplicate choice IDs in question ${q.id}');
      }
    });

    test('rule conditions reference valid fact keys from schema', () {
      final file = File('assets/knowledge_base.json');
      final data = json.decode(file.readAsStringSync()) as Map<String, dynamic>;
      final schema =
          (data['facts_schema'] as Map<String, dynamic>).keys.toSet();

      for (final rule in allRules) {
        for (final key in rule.conditions.keys) {
          expect(schema.contains(key), isTrue,
              reason:
                  'Rule ${rule.id} condition "$key" not in facts_schema');
        }
      }
    });

    test('rule condition values are valid for their schema keys', () {
      final file = File('assets/knowledge_base.json');
      final data = json.decode(file.readAsStringSync()) as Map<String, dynamic>;
      final schema = (data['facts_schema'] as Map<String, dynamic>)
          .map((k, v) => MapEntry(k, (v as List).cast<String>().toSet()));

      for (final rule in allRules) {
        for (final entry in rule.conditions.entries) {
          expect(schema[entry.key]!.contains(entry.value), isTrue,
              reason:
                  'Rule ${rule.id} condition ${entry.key}="${entry.value}" not valid. '
                  'Valid values: ${schema[entry.key]}');
        }
      }
    });

    test('question choice values match facts_schema', () {
      final file = File('assets/knowledge_base.json');
      final data = json.decode(file.readAsStringSync()) as Map<String, dynamic>;
      final schema = (data['facts_schema'] as Map<String, dynamic>)
          .map((k, v) => MapEntry(k, (v as List).cast<String>().toSet()));

      for (final q in allQuestions) {
        if (!schema.containsKey(q.id)) continue; // non-schema questions
        final validValues = schema[q.id]!;
        for (final choice in q.choices) {
          expect(validValues.contains(choice.value), isTrue,
              reason:
                  'Question ${q.id} choice "${choice.label}" has value '
                  '"${choice.value}" which is not in schema. '
                  'Valid: $validValues');
        }
      }
    });
  });

  group('Inference Engine - Core Logic', () {
    test('fires rules in priority order', () {
      final engine = InferenceEngine(rules: allRules);
      final results = engine.evaluate({
        'genre': 'rpg',
        'experience': 'beginner',
        'team_size': 'solo',
        'target_platform': 'pc',
        'budget': 'limited',
        'mvp_defined': 'no',
        'art_style': 'pixel_art',
        'timeline': 'short',
      });

      expect(results, isNotEmpty);
      // Red items should come first in output
      for (int i = 0; i < results.length - 1; i++) {
        final curr = _zoneOrder(results[i].zone);
        final next = _zoneOrder(results[i + 1].zone);
        expect(curr, lessThanOrEqualTo(next),
            reason: 'Results should be sorted by zone severity');
      }
    });

    test('no rule fires twice', () {
      final engine = InferenceEngine(rules: allRules);
      final results = engine.evaluate({
        'genre': 'rpg',
        'experience': 'beginner',
        'team_size': 'solo',
        'target_platform': 'low_end_mobile',
        'budget': 'limited',
        'mvp_defined': 'no',
        'art_style': 'pixel_art',
        'timeline': 'short',
      });

      final ruleIds = results.map((r) => r.ruleId).toList();
      expect(ruleIds.toSet().length, ruleIds.length,
          reason: 'A rule fired more than once: $ruleIds');
    });

    test('empty facts yield no recommendations', () {
      final engine = InferenceEngine(rules: allRules);
      final results = engine.evaluate({});
      expect(results, isEmpty);
    });

    test('returns empty list when no rules match', () {
      final engine = InferenceEngine(rules: allRules);
      final results = engine.evaluate({'nonexistent_fact': 'foo'});
      expect(results, isEmpty);
    });
  });

  group('Inference Engine - All Question Combinations', () {
    // Test every genre with typical profiles
    final genres = ['rpg', 'shooter', 'action', '2d_platformer', 'sandbox', 'puzzle'];
    final experiences = ['beginner', 'intermediate'];
    final teams = ['solo', 'small_team'];
    final platforms = ['low_end_mobile', 'pc', 'console'];
    final budgets = ['limited', 'moderate', 'sufficient'];
    final mvps = ['yes', 'no'];
    final artStyles = ['pixel_art', 'hand_drawn', '3d_stylized', 'realistic'];
    final timelines = ['short', 'medium', 'long'];

    // Test a representative sample of all combinations
    for (final genre in genres) {
      for (final exp in experiences) {
        for (final team in teams) {
          test('$genre / $exp / $team produces valid results', () {
            final engine = InferenceEngine(rules: allRules);
            final results = engine.evaluate({
              'genre': genre,
              'experience': exp,
              'team_size': team,
              'target_platform': 'pc',
              'budget': 'limited',
              'mvp_defined': 'yes',
              'art_style': 'pixel_art',
              'timeline': 'medium',
            });

            expect(results, isNotEmpty,
                reason: '$genre/$exp/$team should produce at least one recommendation');

            for (final rec in results) {
              expect(rec.ruleId, isNotEmpty);
              expect(rec.module, isNotEmpty);
              expect(rec.why, isNotEmpty);
              expect(rec.summary, isNotEmpty);
              expect(rec.moduleLabel, isNot(equals(rec.module)),
                  reason: '${rec.ruleId} should have a friendly moduleLabel');
            }
          });
        }
      }
    }

    // Test platform variations
    for (final platform in platforms) {
      test('platform=$platform produces valid results', () {
        final engine = InferenceEngine(rules: allRules);
        final results = engine.evaluate({
          'genre': 'action',
          'experience': 'beginner',
          'team_size': 'solo',
          'target_platform': platform,
          'budget': 'limited',
          'mvp_defined': 'yes',
          'art_style': 'pixel_art',
          'timeline': 'medium',
        });

        expect(results, isNotEmpty);
      });
    }

    // Test MVP = no triggers scope warning
    test('mvp_defined=no triggers critical scope warning', () {
      final engine = InferenceEngine(rules: allRules);
      final results = engine.evaluate({
        'genre': 'action',
        'experience': 'beginner',
        'team_size': 'solo',
        'target_platform': 'pc',
        'budget': 'limited',
        'mvp_defined': 'no',
        'art_style': 'pixel_art',
        'timeline': 'medium',
      });

      final scopeRed = results.where(
        (r) => r.zone == Zone.red && r.module == 'scope_planning',
      );
      expect(scopeRed, isNotEmpty,
          reason: 'No MVP should trigger a red scope warning');
    });

    // Test budget variations
    for (final budget in budgets) {
      test('budget=$budget produces valid results', () {
        final engine = InferenceEngine(rules: allRules);
        final results = engine.evaluate({
          'genre': 'rpg',
          'experience': 'beginner',
          'team_size': 'solo',
          'target_platform': 'pc',
          'budget': budget,
          'mvp_defined': 'yes',
          'art_style': 'pixel_art',
          'timeline': 'medium',
        });

        expect(results, isNotEmpty);
      });
    }

    // Test art style variations
    for (final art in artStyles) {
      test('art_style=$art produces valid results', () {
        final engine = InferenceEngine(rules: allRules);
        final results = engine.evaluate({
          'genre': 'action',
          'experience': 'intermediate',
          'team_size': 'small_team',
          'target_platform': 'pc',
          'budget': 'moderate',
          'mvp_defined': 'yes',
          'art_style': art,
          'timeline': 'long',
        });

        expect(results, isNotEmpty);
      });
    }

    // Test timeline variations
    for (final time in timelines) {
      test('timeline=$time produces valid results', () {
        final engine = InferenceEngine(rules: allRules);
        final results = engine.evaluate({
          'genre': 'platformer',
          'experience': 'beginner',
          'team_size': 'solo',
          'target_platform': 'pc',
          'budget': 'limited',
          'mvp_defined': 'yes',
          'art_style': 'pixel_art',
          'timeline': time,
        });

        expect(results, isNotEmpty);
      });
    }
  });

  group('Inference Engine - Edge Cases', () {
    test('realistic art + mobile triggers performance warning', () {
      final engine = InferenceEngine(rules: allRules);
      final results = engine.evaluate({
        'genre': 'action',
        'experience': 'intermediate',
        'team_size': 'small_team',
        'target_platform': 'low_end_mobile',
        'budget': 'sufficient',
        'mvp_defined': 'yes',
        'art_style': 'realistic',
        'timeline': 'long',
      });

      final perfWarning = results.where(
        (r) => r.zone == Zone.red && r.module == 'performance_troubleshooting',
      );
      expect(perfWarning, isNotEmpty,
          reason: 'Realistic + mobile should trigger red performance warning');
    });

    test('short timeline + RPG triggers timeline warning', () {
      final engine = InferenceEngine(rules: allRules);
      final results = engine.evaluate({
        'genre': 'rpg',
        'experience': 'beginner',
        'team_size': 'solo',
        'target_platform': 'pc',
        'budget': 'limited',
        'mvp_defined': 'no',
        'art_style': 'pixel_art',
        'timeline': 'short',
      });

      final timeWarning = results.where(
        (r) => r.zone == Zone.red && r.module == 'timeline_planning',
      );
      expect(timeWarning, isNotEmpty,
          reason: 'Short timeline + RPG should trigger red timeline warning');
    });

    test('realistic art + limited budget triggers asset warning', () {
      final engine = InferenceEngine(rules: allRules);
      final results = engine.evaluate({
        'genre': 'shooter',
        'experience': 'intermediate',
        'team_size': 'solo',
        'target_platform': 'pc',
        'budget': 'limited',
        'mvp_defined': 'yes',
        'art_style': 'realistic',
        'timeline': 'long',
      });

      final artWarning = results.where(
        (r) => r.zone == Zone.red && r.module == 'asset_visual',
      );
      expect(artWarning, isNotEmpty,
          reason: 'Realistic art + limited budget should trigger red asset warning');
    });

    test('hand-drawn + solo triggers caution', () {
      final engine = InferenceEngine(rules: allRules);
      final results = engine.evaluate({
        'genre': 'rpg',
        'experience': 'intermediate',
        'team_size': 'solo',
        'target_platform': 'pc',
        'budget': 'moderate',
        'mvp_defined': 'yes',
        'art_style': 'hand_drawn',
        'timeline': 'long',
      });

      final artCaution = results.where(
        (r) => r.zone == Zone.yellow && r.module == 'asset_visual',
      );
      expect(artCaution, isNotEmpty,
          reason: 'Hand-drawn + solo should trigger yellow asset warning');
    });

    test('worst case scenario: beginner + solo + no MVP + short + realistic + mobile', () {
      final engine = InferenceEngine(rules: allRules);
      final results = engine.evaluate({
        'genre': 'rpg',
        'experience': 'beginner',
        'team_size': 'solo',
        'target_platform': 'low_end_mobile',
        'budget': 'limited',
        'mvp_defined': 'no',
        'art_style': 'realistic',
        'timeline': 'short',
      });

      final redCount = results.where((r) => r.zone == Zone.red).length;
      expect(redCount, greaterThanOrEqualTo(3),
          reason: 'Worst case should have at least 3 red warnings');
      expect(results.length, greaterThanOrEqualTo(8),
          reason: 'Worst case should produce many recommendations');
    });

    test('best case scenario: intermediate + team + MVP + long + pixel + pc', () {
      final engine = InferenceEngine(rules: allRules);
      final results = engine.evaluate({
        'genre': '2d_platformer',
        'experience': 'intermediate',
        'team_size': 'small_team',
        'target_platform': 'pc',
        'budget': 'sufficient',
        'mvp_defined': 'yes',
        'art_style': 'pixel_art',
        'timeline': 'long',
      });

      final redCount = results.where((r) => r.zone == Zone.red).length;
      expect(redCount, 0,
          reason: 'Best case scenario should have no red warnings');
    });
  });

  group('Recommendation Model', () {
    test('moduleLabel returns friendly names for all modules', () {
      final modules = [
        'scope_planning',
        'engine_setup',
        'performance_troubleshooting',
        'mechanics_narrative',
        'asset_visual',
        'timeline_planning',
        'budget_resources',
      ];

      for (final module in modules) {
        final rec = Recommendation(
          ruleId: 'test',
          module: module,
          actions: {'test': 'value'},
          why: 'test',
          zone: Zone.green,
        );
        expect(rec.moduleLabel, isNot(equals(module)),
            reason: '$module should have a friendly label');
      }
    });

    test('summary prefers longer descriptive fields', () {
      final rec = Recommendation(
        ruleId: 'test',
        module: 'test',
        actions: {
          'short_key': 'Unity',
          'long_advice': 'This is a much longer descriptive piece of advice for the user',
        },
        why: 'test',
        zone: Zone.green,
      );

      expect(rec.summary.length, greaterThan(20));
    });
  });

  group('Rule Model', () {
    test('isSatisfiedBy returns false for empty conditions', () {
      final rule = Rule(
        id: 'test',
        module: 'test',
        priority: 1,
        conditions: {},
        actions: {'zone': 'green'},
        why: 'test',
      );
      expect(rule.isSatisfiedBy({'anything': 'value'}), isFalse);
    });

    test('isSatisfiedBy returns true when all conditions match', () {
      final rule = Rule(
        id: 'test',
        module: 'test',
        priority: 1,
        conditions: {'a': '1', 'b': '2'},
        actions: {'zone': 'green'},
        why: 'test',
      );
      expect(rule.isSatisfiedBy({'a': '1', 'b': '2', 'c': '3'}), isTrue);
    });

    test('isSatisfiedBy returns false when partial match', () {
      final rule = Rule(
        id: 'test',
        module: 'test',
        priority: 1,
        conditions: {'a': '1', 'b': '2'},
        actions: {'zone': 'green'},
        why: 'test',
      );
      expect(rule.isSatisfiedBy({'a': '1', 'b': 'wrong'}), isFalse);
    });

    test('fromJson parses correctly', () {
      final rule = Rule.fromJson({
        'id': 'R-TEST',
        'module': 'test_module',
        'priority': 3,
        'if': {'key': 'value'},
        'then': {'action': 'result', 'zone': 'yellow'},
        'why': 'because',
      });

      expect(rule.id, 'R-TEST');
      expect(rule.module, 'test_module');
      expect(rule.priority, 3);
      expect(rule.conditions, {'key': 'value'});
      expect(rule.actions, {'action': 'result', 'zone': 'yellow'});
      expect(rule.why, 'because');
    });
  });

  group('Question Model', () {
    test('fromJson parses correctly', () {
      final q = Question.fromJson({
        'id': 'test_q',
        'question': 'Test question?',
        'category': 'Test',
        'choices': [
          {'id': 'c1', 'value': 'v1', 'label': 'Choice 1', 'desc': 'Desc 1'},
        ],
      });

      expect(q.id, 'test_q');
      expect(q.question, 'Test question?');
      expect(q.choices.length, 1);
      expect(q.choices.first.value, 'v1');
    });
  });
}

int _zoneOrder(Zone zone) {
  switch (zone) {
    case Zone.red:
      return 0;
    case Zone.yellow:
      return 1;
    case Zone.green:
      return 2;
  }
}
