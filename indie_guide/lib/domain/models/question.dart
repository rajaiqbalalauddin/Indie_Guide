/// A single question in the wizard, with selectable choices.
class Choice {
  final String id;
  final String value; // fact value sent to the inference engine
  final String label;
  final String desc;
  final String? icon; // icon name string from JSON

  const Choice({
    required this.id,
    required this.value,
    required this.label,
    required this.desc,
    this.icon,
  });

  factory Choice.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String;
    return Choice(
      id: id,
      value: (json['value'] as String?) ?? id,
      label: json['label'] as String,
      desc: json['desc'] as String,
      icon: json['icon'] as String?,
    );
  }
}

class Question {
  final String id;
  final String question;
  final String category;
  final List<Choice> choices;

  const Question({
    required this.id,
    required this.question,
    required this.category,
    required this.choices,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'] as String,
      question: json['question'] as String,
      category: json['category'] as String,
      choices: (json['choices'] as List<dynamic>)
          .map((c) => Choice.fromJson(c as Map<String, dynamic>))
          .toList(),
    );
  }
}
