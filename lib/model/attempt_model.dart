
class QuizOption {
  final String optionId;
  final String key;
  final String text;

  QuizOption({
    required this.optionId,
    required this.key,
    required this.text,
  });

  factory QuizOption.fromJson(Map<String, dynamic> json) {
    return QuizOption(
      optionId: json['optionId'] ?? json['_id'] ?? '',
      key: json['key'] ?? '',
      text: json['text'] ?? '',
    );
  }
}

class QuizQuestion {
  final String questionId;
  final String text;
  final List<QuizOption> options;
  final int order;
  final String? questionImage;
  final bool isImageShow;

  QuizQuestion({
    required this.questionId,
    required this.text,
    required this.options,
    required this.order,
    this.questionImage,
    this.isImageShow = false,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    return QuizQuestion(
      questionId: json['questionId'] ?? json['_id'] ?? '',
      text: json['text'] ?? '',
      options: (json['options'] as List<dynamic>?)
          ?.map((e) => QuizOption.fromJson(e))
          .toList() ??
          [],
      order: json['order'] ?? 0,
      questionImage: json['questionImage'],
      isImageShow: json['isImageShow'] ?? false,
    );
  }
}

class AttemptTest {
  final String testId;
  final String title;
  final String description;
  final int durationMinutes;

  AttemptTest({
    required this.testId,
    required this.title,
    required this.description,
    required this.durationMinutes,
  });

  factory AttemptTest.fromJson(Map<String, dynamic> json) {
    return AttemptTest(
      testId: json['testId'] ?? json['_id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      durationMinutes: json['durationMinutes'] ?? json['duration'] ?? 60,
    );
  }
}

class AttemptData {
  final String attemptId;
  final AttemptTest test;
  final String startedAt;
  final String expiresAt;
  final int totalQuestions;
  final List<QuizQuestion> questions;

  AttemptData({
    required this.attemptId,
    required this.test,
    required this.startedAt,
    required this.expiresAt,
    required this.totalQuestions,
    required this.questions,
  });

  factory AttemptData.fromJson(Map<String, dynamic> json) {
    return AttemptData(
      attemptId: json['attemptId'] ?? '',
      test: AttemptTest.fromJson(json['test'] ?? {}),
      startedAt: json['startedAt'] ?? '',
      expiresAt: json['expiresAt'] ?? '',
      totalQuestions: json['totalQuestions'] ?? 0,
      questions: (json['questions'] as List<dynamic>?)
          ?.map((e) => QuizQuestion.fromJson(e))
          .toList() ??
          [],
    );
  }

  DateTime get expiresAtDateTime {
    try {
      return DateTime.parse(expiresAt);
    } catch (e) {
      return DateTime.now().add(const Duration(hours: 1));
    }
  }
}

class AnswerPayload {
  final String questionId;
  final String? selectedOptionId;
  final bool markedReview;

  AnswerPayload({
    required this.questionId,
    this.selectedOptionId,
    this.markedReview = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'questionId': questionId,
      'selectedOptionId': selectedOptionId,
      'markedReview': markedReview,
    };
  }
}

class QuestionMatrix {
  final String question;
  final String? selectedOption;
  final String correctOption;
  final String status; // "correct" | "wrong" | "skipped"
  final double marksObtained;

  QuestionMatrix({
    required this.question,
    this.selectedOption,
    required this.correctOption,
    required this.status,
    required this.marksObtained,
  });

  factory QuestionMatrix.fromJson(Map<String, dynamic> json) {
    return QuestionMatrix(
      question: json['question'] ?? '',
      selectedOption: json['selectedOption'],
      correctOption: json['correctOption'] ?? '',
      status: json['status'] ?? 'skipped',
      marksObtained: (json['marksObtained'] ?? 0).toDouble(),
    );
  }
}

class SubmitResult {
  final String attemptId;
  final String testId;
  final double score;
  final double maxMarks;
  final int correct;
  final int wrong;
  final int skipped;
  final int totalQuestions;
  final List<QuestionMatrix> matrix;

  SubmitResult({
    required this.attemptId,
    required this.testId,
    required this.score,
    required this.maxMarks,
    required this.correct,
    required this.wrong,
    required this.skipped,
    required this.totalQuestions,
    required this.matrix,
  });

  factory SubmitResult.fromJson(Map<String, dynamic> json) {
    return SubmitResult(
      attemptId: json['attemptId'] ?? '',
      testId: json['testId'] ?? '',
      score: (json['score'] ?? 0).toDouble(),
      maxMarks: (json['maxMarks'] ?? 0).toDouble(),
      correct: json['correct'] ?? 0,
      wrong: json['wrong'] ?? 0,
      skipped: json['skipped'] ?? 0,
      totalQuestions: json['totalQuestions'] ?? 0,
      matrix: (json['matrix'] as List<dynamic>?)
          ?.map((e) => QuestionMatrix.fromJson(e))
          .toList() ??
          [],
    );
  }

  /// Percentage based on marks: (score / maxMarks) * 100
  /// Falls back to question-count-based if maxMarks is not available.
  double get percentage {
    if (maxMarks > 0) {
      final pct = (score / maxMarks) * 100;
      return pct.clamp(0.0, 100.0);
    }
    if (totalQuestions > 0) {
      return (correct / totalQuestions) * 100;
    }
    return 0;
  }
}

class ReviewQuestion {
  final String questionId;
  final String text;
  final List<QuizOption> options;
  final String correctOptionId;
  final String? selectedOptionId;
  final String? explanation;
  final String status;
  final double marksObtained;
  final String? questionImage;
  final bool isImageShow;

  ReviewQuestion({
    required this.questionId,
    required this.text,
    required this.options,
    required this.correctOptionId,
    this.selectedOptionId,
    this.explanation,
    required this.status,
    required this.marksObtained,
    this.questionImage,
    this.isImageShow = false,
  });

  factory ReviewQuestion.fromJson(Map<String, dynamic> json) {
    // Debug: Check if image fields are present in API response
    if (json['questionImage'] != null || json['isImageShow'] != null) {
      print('ReviewQuestion - questionImage: ${json['questionImage']}, isImageShow: ${json['isImageShow']}');
    }
    
    return ReviewQuestion(
      questionId: json['questionId'] ?? '',
      text: json['text'] ?? '',
      options: (json['options'] as List<dynamic>?)
          ?.map((e) => QuizOption.fromJson(e))
          .toList() ??
          [],
      correctOptionId: json['correctOptionId'] ?? '',
      selectedOptionId: json['selectedOptionId'],
      explanation: json['explanation'],
      status: json['status'] ?? 'skipped',
      marksObtained: (json['marksObtained'] ?? 0).toDouble(),
      questionImage: json['questionImage'],
      isImageShow: json['isImageShow'] ?? false,
    );
  }
}

class ReviewSummary {
  final double score;
  final int correct;
  final int wrong;
  final int skipped;
  final int totalQuestions;

  ReviewSummary({
    required this.score,
    required this.correct,
    required this.wrong,
    required this.skipped,
    required this.totalQuestions,
  });

  factory ReviewSummary.fromJson(Map<String, dynamic> json) {
    return ReviewSummary(
      score: (json['score'] ?? 0).toDouble(),
      correct: json['correct'] ?? 0,
      wrong: json['wrong'] ?? 0,
      skipped: json['skipped'] ?? 0,
      totalQuestions: json['totalQuestions'] ?? 0,
    );
  }
}

class ReviewData {
  final String attemptId;
  final AttemptTest test;
  final ReviewSummary summary;
  final List<ReviewQuestion> review;

  ReviewData({
    required this.attemptId,
    required this.test,
    required this.summary,
    required this.review,
  });

  factory ReviewData.fromJson(Map<String, dynamic> json) {
    return ReviewData(
      attemptId: json['attemptId'] ?? '',
      test: AttemptTest.fromJson(json['test'] ?? {}),
      summary: ReviewSummary.fromJson(json['summary'] ?? {}),
      review: (json['review'] as List<dynamic>?)
          ?.map((e) => ReviewQuestion.fromJson(e))
          .toList() ??
          [],
    );
  }
}
