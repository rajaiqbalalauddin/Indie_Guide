import '../services/knowledge_service.dart';
import '../../domain/models/rule.dart';
import '../../domain/models/question.dart';

/// Repository that transforms raw JSON into domain models.
/// Single source of truth for knowledge base data.
class KnowledgeRepository {
  final KnowledgeService _service;

  List<Rule>? _cachedRules;
  List<Question>? _cachedQuestions;
  Map<String, List<String>>? _cachedFactsSchema;

  KnowledgeRepository({required KnowledgeService service})
      : _service = service;

  Future<void> _ensureLoaded() async {
    if (_cachedRules != null && _cachedQuestions != null) return;

    final data = await _service.loadKnowledgeBase();

    _cachedRules = (data['rules'] as List<dynamic>)
        .map((r) => Rule.fromJson(r as Map<String, dynamic>))
        .toList();

    _cachedQuestions = (data['questions'] as List<dynamic>)
        .map((q) => Question.fromJson(q as Map<String, dynamic>))
        .toList();

    _cachedFactsSchema = (data['facts_schema'] as Map<String, dynamic>)
        .map((k, v) => MapEntry(
              k,
              (v as List<dynamic>).map((e) => e.toString()).toList(),
            ));
  }

  Future<List<Rule>> getRules() async {
    await _ensureLoaded();
    return _cachedRules!;
  }

  Future<List<Question>> getQuestions() async {
    await _ensureLoaded();
    return _cachedQuestions!;
  }

  Future<Map<String, List<String>>> getFactsSchema() async {
    await _ensureLoaded();
    return _cachedFactsSchema!;
  }

  Future<void> addRule(Rule rule) async {
    await _ensureLoaded();
    _cachedRules!.add(rule);
  }
}
