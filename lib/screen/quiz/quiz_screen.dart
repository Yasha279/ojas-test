import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../model/attempt_model.dart';
import '../../services/attempt_service.dart';
import 'result_screen.dart';

class QuizScreen extends StatefulWidget {
  final AttemptData attemptData;

  const QuizScreen({super.key, required this.attemptData});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> with TickerProviderStateMixin {
  static const Color primaryColor = Color(0xFF003762);
  static const Color primaryDarkColor = Color(0xFF002540);

  final AttemptService _attemptService = AttemptService();

  int _currentQuestionIndex = 0;
  final Map<String, String?> _selectedAnswers = {};
  final Set<String> _markedForReview = {};

  Timer? _timer;
  Timer? _autoSaveTimer;
  Duration _remainingTime = Duration.zero;
  bool _isSubmitting = false;
  bool _showQuestionPalette = false;

  late ScrollController _scrollController;
  late AnimationController _timerAnimationController;
  bool _showBackToTop = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(() {
      if (_scrollController.offset > 300 && !_showBackToTop) {
        setState(() => _showBackToTop = true);
      } else if (_scrollController.offset <= 300 && _showBackToTop) {
        setState(() => _showBackToTop = false);
      }
    });

    _timerAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);

    _initializeTimer();
    _startAutoSave();
    _enableScreenshotPrevention();
  }

  static const MethodChannel _channel = MethodChannel('screenshot_prevention');

  Future<void> _enableScreenshotPrevention() async {
    try {
      await _channel.invokeMethod('enable');
    } catch (e) {
      // Silently handle errors to not affect existing functionality
      debugPrint('Failed to enable screenshot prevention: $e');
    }
  }

  Future<void> _disableScreenshotPrevention() async {
    try {
      await _channel.invokeMethod('disable');
    } catch (e) {
      // Silently handle errors to not affect existing functionality
      debugPrint('Failed to disable screenshot prevention: $e');
    }
  }

  void _initializeTimer() {
    final expiresAt = widget.attemptData.expiresAtDateTime;
    final now = DateTime.now();
    var diff = expiresAt.difference(now);

    final maxDuration = Duration(
      minutes: widget.attemptData.test.durationMinutes,
    );
    if (diff > maxDuration) {
      diff = maxDuration;
    }
    _remainingTime = diff;

    if (_remainingTime.isNegative) {
      _remainingTime = Duration.zero;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _autoSubmit();
      });
      return;
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _remainingTime = _remainingTime - const Duration(seconds: 1);
      });

      if (_remainingTime.inSeconds <= 2) {
        timer.cancel();
        _autoSubmit();
      }
    });
  }

  void _startAutoSave() {
    _autoSaveTimer = Timer.periodic(const Duration(seconds: 15), (timer) {
      _saveAnswers();
    });
  }

  Future<void> _saveAnswers() async {
    try {
      final answers = widget.attemptData.questions.map((q) {
        return AnswerPayload(
          questionId: q.questionId,
          selectedOptionId: _selectedAnswers[q.questionId],
          markedReview: _markedForReview.contains(q.questionId),
        );
      }).toList();

      final result = await _attemptService.saveAnswers(
        widget.attemptData.attemptId,
        answers,
      );

      if (result['timedOut'] == true) {
        _autoSubmit();
      }
    } catch (e) {
      debugPrint("Auto save error: $e");
    }
  }

  void _autoSubmit() {
    if (!mounted) return;
    _timer?.cancel();
    _autoSaveTimer?.cancel();
    _showSnackBar(
      'Time\'s up! Test is being submitted automatically...',
      isError: false,
    );
    _submitTest();
  }

  void _navigateToResult(SubmitResult submitResult) {
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => ResultScreen(result: submitResult)),
      (route) => route.isFirst,
    );
  }

  Future<void> _submitTest() async {
    if (_isSubmitting) return;

    if (mounted) {
      setState(() => _isSubmitting = true);
    }

    try {
      // Save answers one last time
      await _saveAnswers();
      // Wait briefly to ensure backend has processed the save before evaluating submission
      await Future.delayed(const Duration(milliseconds: 800));
    } catch (e) {
      debugPrint("Save before submit error: $e");
    }

    try {
      final result = await _attemptService.submitAttempt(
        widget.attemptData.attemptId,
      );

      if (mounted) {
        if (result['success']) {
          _navigateToResult(result['data'] as SubmitResult);
        } else {
          // Fallback: If the server timed out and auto-submitted, submitAttempt fails.
          // Try fetching the review data instead.
          final reviewResult = await AttemptService.getReview(
            widget.attemptData.attemptId,
          );
          if (mounted && reviewResult['success']) {
            final reviewData = reviewResult['data'] as ReviewData;
            final submitResult = SubmitResult(
              attemptId: reviewData.attemptId,
              testId: reviewData.test.testId,
              score: reviewData.summary.score,
              maxMarks: 0.0, // Fallback max marks
              correct: reviewData.summary.correct,
              wrong: reviewData.summary.wrong,
              skipped: reviewData.summary.skipped,
              totalQuestions: reviewData.summary.totalQuestions,
              matrix: reviewData.review
                  .map(
                    (q) => QuestionMatrix(
                      question: q.text,
                      selectedOption: q.selectedOptionId,
                      correctOption: q.correctOptionId,
                      status: q.status,
                      marksObtained: q.marksObtained,
                    ),
                  )
                  .toList(),
            );
            _navigateToResult(submitResult);
          } else {
            // Ultimate fallback to prevent freeze if backend completely rejected the attempt.
            int skippedCount = 0;
            int answeredCount = 0;

            final fallbackMatrix = widget.attemptData.questions.map((q) {
              final selectedId = _selectedAnswers[q.questionId];
              final isAnswered = selectedId != null && selectedId.isNotEmpty;
              if (isAnswered) {
                answeredCount++;
              } else {
                skippedCount++;
              }
              return QuestionMatrix(
                question: q.text,
                selectedOption: selectedId,
                correctOption: '',
                status: isAnswered ? 'answered' : 'skipped',
                marksObtained: 0,
              );
            }).toList();

            final submitResult = SubmitResult(
              attemptId: widget.attemptData.attemptId,
              testId: widget.attemptData.test.testId,
              score: 0,
              maxMarks: 0,
              correct: 0,
              wrong:
                  answeredCount, // Treating answered as wrong since not evaluated
              skipped: skippedCount,
              totalQuestions: widget.attemptData.totalQuestions,
              matrix: fallbackMatrix,
            );

            _navigateToResult(submitResult);
          }
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        _showSnackBar('An error occurred submitting test');
      }
    }
  }

  void _showSnackBar(String message, {bool isError = true}) {
    if (!mounted) return;
    final size = MediaQuery.of(context).size;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(size.width * 0.025),
        ),
        margin: EdgeInsets.all(size.width * 0.04),
      ),
    );
  }

  void _selectAnswer(String questionId, String optionId) {
    setState(() {
      if (_selectedAnswers[questionId] == optionId) {
        _selectedAnswers.remove(questionId);
      } else {
        _selectedAnswers[questionId] = optionId;
      }
    });
  }

  void _toggleReview(String questionId) {
    setState(() {
      if (_markedForReview.contains(questionId)) {
        _markedForReview.remove(questionId);
      } else {
        _markedForReview.add(questionId);
      }
    });
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  void _showSubmitConfirmation() {
    final unanswered = widget.attemptData.questions
        .where((q) => !_selectedAnswers.containsKey(q.questionId))
        .length;
    final reviewCount = _markedForReview.length;

    showDialog(
      context: context,
      builder: (context) {
        final size = MediaQuery.of(context).size;
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(size.width * 0.05),
          ),
          title: Text(
            'Submit Test?',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: primaryColor,
              fontSize: size.width * 0.05,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStatRow(
                'Total Questions',
                widget.attemptData.totalQuestions.toString(),
                Colors.blue,
              ),
              _buildStatRow(
                'Answered',
                _selectedAnswers.length.toString(),
                Colors.green,
              ),
              _buildStatRow('Remaining', unanswered.toString(), Colors.orange),
              _buildStatRow(
                'For Review',
                reviewCount.toString(),
                Colors.purple,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _submitTest();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(size.width * 0.03),
                ),
              ),
              child: Text(
                'Submit',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: size.width * 0.04,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatRow(String label, String value, Color color) {
    final size = MediaQuery.of(context).size;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: size.height * 0.007),
      child: Row(
        children: [
          Container(
            width: size.width * 0.025,
            height: size.width * 0.025,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(size.width * 0.007),
            ),
          ),
          SizedBox(width: size.width * 0.025),
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: size.width * 0.035,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
              fontSize: size.width * 0.04,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _autoSaveTimer?.cancel();
    _scrollController.dispose();
    _timerAnimationController.dispose();
    _disableScreenshotPrevention();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        _showExitConfirmation();
        return false;
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  _buildHeader(),
                  Expanded(child: _buildQuestionsList()),
                ],
              ),
              if (_isSubmitting) _buildLoadingOverlay(),
            ],
          ),
        ),
        floatingActionButton: _showBackToTop && !_isSubmitting
            ? FloatingActionButton(
                onPressed: _scrollToTop,
                backgroundColor: primaryColor,
                child: const Icon(Icons.arrow_upward, color: Colors.white),
              ).animate().scale()
            : null,
      ),
    );
  }

  void _showExitConfirmation() {
    showDialog(
      context: context,
      builder: (context) {
        final size = MediaQuery.of(context).size;
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(size.width * 0.05),
          ),
          title: Text(
            'Leave Test?',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: primaryColor,
              fontSize: size.width * 0.05,
            ),
          ),
          content: Text(
            'If you leave now, your progress will be saved but the test will not be submitted.',
            style: TextStyle(fontSize: size.width * 0.038),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Continue'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: Text(
                'Leave',
                style: TextStyle(fontSize: size.width * 0.04),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHeader() {
    final size = MediaQuery.of(context).size;
    final minutes = _remainingTime.inMinutes;
    final seconds = _remainingTime.inSeconds % 60;
    final isLowTime = _remainingTime.inMinutes < 5;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: size.width * 0.04,
        vertical: size.height * 0.015,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: size.width * 0.025,
            offset: Offset(0, size.height * 0.002),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: _showExitConfirmation,
            icon: Icon(
              Icons.close,
              color: primaryColor,
              size: size.width * 0.06,
            ),
          ),
          Expanded(
            child: Text(
              widget.attemptData.test.title,
              style: TextStyle(
                fontSize: size.width * 0.04,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          AnimatedBuilder(
            animation: _timerAnimationController,
            builder: (context, child) {
              return Container(
                padding: EdgeInsets.symmetric(
                  horizontal: size.width * 0.035,
                  vertical: size.height * 0.01,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isLowTime
                        ? [
                            Colors.red.withOpacity(
                              0.8 + _timerAnimationController.value * 0.2,
                            ),
                            Colors.red,
                          ]
                        : [primaryColor, primaryDarkColor],
                  ),
                  borderRadius: BorderRadius.circular(size.width * 0.05),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.timer,
                      color: Colors.white,
                      size: size.width * 0.045,
                    ),
                    SizedBox(width: size.width * 0.015),
                    Text(
                      '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: size.width * 0.037,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: -0.2);
  }

  Widget _buildQuestionsList() {
    final size = MediaQuery.of(context).size;
    final questions = widget.attemptData.questions;

    return ListView.builder(
      controller: _scrollController,
      padding: EdgeInsets.all(size.width * 0.05),
      itemCount: questions.length + 1, // +1 for the submit button at the bottom
      itemBuilder: (context, index) {
        if (index == questions.length) {
          return _buildSubmitButton();
        }
        return _buildQuestionItem(questions[index], index);
      },
    );
  }

  Widget _buildQuestionItem(QuizQuestion question, int index) {
    final size = MediaQuery.of(context).size;
    final selectedOption = _selectedAnswers[question.questionId];

    return Padding(
      padding: EdgeInsets.only(bottom: size.height * 0.06),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Question Text
          Text(
            '${index + 1}. ${question.text}',
            style: TextStyle(
              fontSize: size.width * 0.045,
              fontWeight: FontWeight.bold,
              color: primaryColor,
              height: 1.5,
            ),
          ),

          // Question Image
          if (question.isImageShow &&
              question.questionImage != null &&
              question.questionImage!.isNotEmpty) ...[
            SizedBox(height: size.height * 0.02),
            ClipRRect(
              borderRadius: BorderRadius.circular(size.width * 0.02),
              child: Image.network(
                question.questionImage!,
                width: double.infinity,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    padding: EdgeInsets.all(size.width * 0.04),
                    color: Colors.grey[100],
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.broken_image, color: Colors.grey[400]),
                          Text(
                            'Failed to load image',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: size.width * 0.03,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],

          SizedBox(height: size.height * 0.025),

          // Options
          ...question.options.map((option) {
            final isSelected = selectedOption == option.optionId;

            return GestureDetector(
              onTap: () => _selectAnswer(question.questionId, option.optionId),
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: size.height * 0.015,
                  left: size.width * 0.01,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      isSelected
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      color: isSelected ? primaryColor : Colors.grey[500]!,
                      size: size.width * 0.055,
                    ),
                    SizedBox(width: size.width * 0.03),
                    Expanded(
                      child: Text(
                        '${option.text}',
                        style: TextStyle(
                          fontSize: size.width * 0.04,
                          color: primaryColor,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    final size = MediaQuery.of(context).size;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: size.height * 0.02),
      child: Center(
        child: SizedBox(
          width: size.width * 0.7,
          child: ElevatedButton.icon(
            onPressed: () => _showSubmitConfirmation(),
            icon: Icon(Icons.check_circle_outline, size: size.width * 0.05),
            label: Text(
              'Submit Test',
              style: TextStyle(
                fontSize: size.width * 0.042,
                fontWeight: FontWeight.bold,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(vertical: size.height * 0.018),
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(size.width * 0.08),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingOverlay() {
    final size = MediaQuery.of(context).size;
    return Container(
      color: Colors.black.withOpacity(0.5),
      child: Center(
        child: Container(
          padding: EdgeInsets.all(size.width * 0.08),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(size.width * 0.05),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation(primaryColor),
              ),
              SizedBox(height: size.height * 0.025),
              Text(
                'Submitting test...',
                style: TextStyle(
                  fontSize: size.width * 0.04,
                  fontWeight: FontWeight.w600,
                  color: primaryColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
