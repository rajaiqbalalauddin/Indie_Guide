import 'package:flutter/foundation.dart';
import '../../../../data/repositories/knowledge_repository.dart';
import '../../../../domain/models/question.dart';

/// ViewModel for the multi-step selection wizard.
///
/// Manages the current step, user answers, and validation.
class SelectionViewModel extends ChangeNotifier {
  final KnowledgeRepository _repository;

  List<Question> _questions = [];
  int _currentStep = 0;
  final Map<String, String> _selectedIds = {}; // question_id → unique choice id (for UI highlight)
  final Map<String, String> _factValues = {}; // question_id → fact value (for inference engine)
  final Map<String, String> _customAnswers = {}; // question_id → custom text
  String? _selectedChoiceId;
  String _customText = '';
  bool _hasError = false;
  bool _isLoading = true;

  SelectionViewModel({required KnowledgeRepository repository})
      : _repository = repository;

  // ── Getters ──
  List<Question> get questions => _questions;
  int get currentStep => _currentStep;
  int get totalSteps => _questions.length;
  Question? get currentQuestion =>
      _questions.isNotEmpty ? _questions[_currentStep] : null;
  String? get selectedChoiceId => _selectedChoiceId;
  String get customText => _customText;
  bool get hasError => _hasError;
  bool get isLoading => _isLoading;
  bool get isLastStep => _currentStep == _questions.length - 1;
  Map<String, String> get answers => Map.unmodifiable(_factValues);

  /// Load questions from the knowledge base and reset wizard state.
  Future<void> loadQuestions() async {
    _currentStep = 0;
    _selectedIds.clear();
    _factValues.clear();
    _customAnswers.clear();
    _selectedChoiceId = null;
    _customText = '';
    _hasError = false;
    _isLoading = true;
    // Don't notify here — this is often called during build.
    // The await below yields to the event loop, making the
    // subsequent notifyListeners safe.

    _questions = await _repository.getQuestions();
    _isLoading = false;
    notifyListeners();
  }

  /// Select a predefined choice card.
  void selectChoice(String choiceId) {
    if (_selectedChoiceId == choiceId) {
      _selectedChoiceId = null;
    } else {
      _selectedChoiceId = choiceId;
      _customText = '';
    }
    _hasError = false;
    notifyListeners();
  }

  /// Update custom text input.
  void updateCustomText(String text) {
    _customText = text;
    if (text.isNotEmpty) {
      _selectedChoiceId = null;
    }
    _hasError = false;
    notifyListeners();
  }

  /// Submit the current step's answer and advance.
  /// Returns true if we should navigate to loading screen (last step done).
  bool submitCurrentStep() {
    final answer = _selectedChoiceId ?? _customText.trim();
    if (answer.isEmpty) {
      _hasError = true;
      notifyListeners();
      return false;
    }

    final question = currentQuestion!;
    _selectedIds[question.id] = _selectedChoiceId ?? '';

    // Map unique choice id → fact value for the inference engine
    if (_selectedChoiceId != null) {
      final choice = question.choices.firstWhere((c) => c.id == _selectedChoiceId);
      _factValues[question.id] = choice.value;
    } else {
      _factValues[question.id] = _customText.trim();
      _customAnswers[question.id] = _customText.trim();
    }

    if (isLastStep) {
      return true; // ready for inference
    }

    // Advance to next step
    _currentStep++;
    _selectedChoiceId = null;
    _customText = '';
    _hasError = false;
    notifyListeners();
    return false;
  }

  /// Go back one step.
  void goBack() {
    if (_currentStep > 0) {
      _currentStep--;
      final questionId = currentQuestion!.id;
      _selectedChoiceId = _selectedIds[questionId];
      _customText = _customAnswers[questionId] ?? '';
      _hasError = false;
      notifyListeners();
    }
  }

  /// Build the fact map for the inference engine.
  Map<String, String> buildFacts() {
    return Map.from(_factValues);
  }
}
