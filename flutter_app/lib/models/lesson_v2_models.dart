import 'codetree_models.dart';

/// schemaVersion 2 微课单元模型（对应 content/schemas/lesson-v2.schema.json）。
class PredictOption {
  const PredictOption({
    required this.label,
    required this.isCorrect,
    required this.feedback,
  });

  final String label;
  final bool isCorrect;
  final String feedback;

  factory PredictOption.fromJson(Map<String, dynamic> json) => PredictOption(
        label: json['label']?.toString() ?? '',
        isCorrect: json['isCorrect'] == true,
        feedback: json['feedback']?.toString() ?? '',
      );

  Map<String, dynamic> toJson() => {
        'label': label,
        'isCorrect': isCorrect,
        'feedback': feedback,
      };
}

class PredictQuestion {
  const PredictQuestion({
    required this.language,
    required this.code,
    required this.options,
  });

  final String language;
  final String code;
  final List<PredictOption> options;

  factory PredictQuestion.fromJson(Map<String, dynamic> json) =>
      PredictQuestion(
        language: json['language']?.toString() ?? 'python',
        code: json['code']?.toString() ?? '',
        options: (json['options'] is List ? json['options'] as List : const [])
            .whereType<Map<String, dynamic>>()
            .map(PredictOption.fromJson)
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'language': language,
        'code': code,
        'options': [for (final o in options) o.toJson()],
      };
}

class DrillTask {
  const DrillTask({
    required this.prompt,
    required this.starterCode,
    required this.expectedOutput,
    required this.hints,
    this.language = 'python',
    this.validationMode = 'exact',
    this.solutionCode,
  });

  final String prompt;
  final String starterCode;
  final String expectedOutput;
  final List<String> hints;
  final String language;
  final String validationMode;
  final String? solutionCode;

  factory DrillTask.fromJson(Map<String, dynamic> json) {
    final rawMode = json['validationMode']?.toString() ?? 'exact';
    final mode = (rawMode == 'contains' || rawMode == 'regex')
        ? rawMode
        : 'exact';
    final sol = json['solutionCode']?.toString();
    return DrillTask(
      prompt: json['prompt']?.toString() ?? '',
      starterCode: json['starterCode']?.toString() ?? '',
      expectedOutput: json['expectedOutput']?.toString() ?? '',
      hints: (json['hints'] is List ? json['hints'] as List : const [])
          .map((e) => e.toString())
          .where((s) => s.isNotEmpty)
          .toList(),
      language: json['language']?.toString().trim().isNotEmpty == true
          ? json['language'].toString().trim()
          : 'python',
      validationMode: mode,
      solutionCode: (sol != null && sol.isNotEmpty) ? sol : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'language': language,
        'prompt': prompt,
        'starterCode': starterCode,
        'expectedOutput': expectedOutput,
        'validationMode': validationMode,
        'hints': hints,
        if (solutionCode != null) 'solutionCode': solutionCode,
      };
}

class LessonReview {
  const LessonReview({required this.question, required this.answer});

  final String question;
  final String answer;

  factory LessonReview.fromJson(Map<String, dynamic> json) => LessonReview(
        question: json['question']?.toString() ?? '',
        answer: json['answer']?.toString() ?? '',
      );

  Map<String, dynamic> toJson() => {
        'question': question,
        'answer': answer,
      };
}

class LessonV2 {
  const LessonV2({
    required this.id,
    required this.title,
    required this.difficulty,
    required this.prereq,
    required this.terms,
    required this.hook,
    required this.predict,
    required this.pitfall,
    required this.drill,
    required this.review,
  });

  final String id;
  final String title;
  final String difficulty;
  final List<String> prereq;
  final List<String> terms;
  final String hook;
  final PredictQuestion predict;
  final String pitfall;
  final DrillTask drill;
  final LessonReview review;

  /// 将微课中的动手微练转换为工作台可直接载入的 CodeExample。
  CodeExample toDrillExample() => CodeExample(
        id: 'drill.$id',
        titleZh: '微练 · $title',
        explanationZh: drill.prompt,
        code: drill.starterCode,
        expectedOutput: drill.expectedOutput,
        isDrill: true,
      );

  factory LessonV2.fromJson(Map<String, dynamic> json) => LessonV2(
        id: json['id']?.toString() ?? '',
        title: json['title']?.toString() ?? '',
        difficulty: json['difficulty']?.toString() ?? 'beginner',
        prereq: (json['prereq'] is List ? json['prereq'] as List : const [])
            .map((e) => e.toString())
            .toList(),
        terms: (json['terms'] is List ? json['terms'] as List : const [])
            .map((e) => e.toString())
            .toList(),
        hook: json['hook']?.toString() ?? '',
        predict: PredictQuestion.fromJson(
          json['predict'] is Map<String, dynamic> ? json['predict'] as Map<String, dynamic> : const {},
        ),
        pitfall: json['pitfall']?.toString() ?? '',
        drill: DrillTask.fromJson(
          json['drill'] is Map<String, dynamic> ? json['drill'] as Map<String, dynamic> : const {},
        ),
        review: LessonReview.fromJson(
          json['review'] is Map<String, dynamic> ? json['review'] as Map<String, dynamic> : const {},
        ),
      );

  Map<String, dynamic> toJson() => {
        'schemaVersion': 2,
        'id': id,
        'title': title,
        'difficulty': difficulty,
        'prereq': prereq,
        'terms': terms,
        'hook': hook,
        'predict': predict.toJson(),
        'pitfall': pitfall,
        'drill': drill.toJson(),
        'review': review.toJson(),
      };
}
