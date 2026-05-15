import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../model/attempt_model.dart';
import '../../services/attempt_service.dart';

class ReviewScreen extends StatefulWidget {
  final String attemptId;
  final String testTitle;
  final ReviewData? reviewData;

  const ReviewScreen({
    super.key,
    required this.attemptId,
    required this.testTitle,
    this.reviewData,
  });

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  static const Color primaryColor = Color(0xFF003762);

  late AttemptService attemptService;
  bool _isLoading = true;
  String? _error;
  ReviewData? _reviewData;
  late ScrollController _scrollController;
  bool _showBackToTop = false;

  static const MethodChannel _channel = MethodChannel('screenshot_prevention');

  @override
  void initState() {
    super.initState();
    attemptService = AttemptService();
    _scrollController = ScrollController();
    _scrollController.addListener(() {
      if (_scrollController.offset > 300 && !_showBackToTop) {
        setState(() => _showBackToTop = true);
      } else if (_scrollController.offset <= 300 && _showBackToTop) {
        setState(() => _showBackToTop = false);
      }
    });

    _enableScreenshotPrevention();

    if (widget.reviewData != null) {
      _reviewData = widget.reviewData;
      _isLoading = false;
    } else {
      _fetchReviewData();
    }
  }

  Future<void> _enableScreenshotPrevention() async {
    try {
      await _channel.invokeMethod('enable');
    } catch (e) {
      debugPrint('Failed to enable screenshot prevention: $e');
    }
  }

  Future<void> _disableScreenshotPrevention() async {
    try {
      await _channel.invokeMethod('disable');
    } catch (e) {
      debugPrint('Failed to disable screenshot prevention: $e');
    }
  }

  Future<void> _fetchReviewData() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final result = await AttemptService.getReview(widget.attemptId);

      if (!mounted) return;

      if (result['success'] == true && result['data'] != null) {
        setState(() {
          _reviewData = result['data'] as ReviewData;
          _isLoading = false;
          _error = null;
        });
      } else {
        setState(() {
          _error = result['message'] ?? 'Failed to load review';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _disableScreenshotPrevention();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        titleSpacing: 0,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back_ios,
            color: primaryColor,
            size: MediaQuery.of(context).size.width * 0.06,
          ),
        ),
        title: Text(
          widget.testTitle.isNotEmpty ? widget.testTitle : 'View Answers',
          style: TextStyle(
            color: primaryColor,
            fontWeight: FontWeight.bold,
            fontSize: MediaQuery.of(context).size.width * 0.045,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? _buildLoadingState()
          : _error != null
          ? _buildErrorState()
          : _reviewData == null || _reviewData!.review.isEmpty
          ? _buildEmptyState()
          : Column(
              children: [
                _buildSummaryBar(),
                Expanded(child: _buildQuestionsList()),
              ],
            ),
      floatingActionButton: _showBackToTop
          ? FloatingActionButton(
              onPressed: _scrollToTop,
              backgroundColor: primaryColor,
              child: const Icon(Icons.arrow_upward, color: Colors.white),
            ).animate().scale()
          : null,
    );
  }

  Widget _buildLoadingState() {
    return const Center(child: CircularProgressIndicator(color: primaryColor));
  }

  Widget _buildErrorState() {
    final size = MediaQuery.of(context).size;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(size.width * 0.08),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: size.width * 0.2,
              color: Colors.red[300],
            ),
            SizedBox(height: size.height * 0.02),
            Text(
              'Something went wrong',
              style: TextStyle(
                fontSize: size.width * 0.045,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),
            SizedBox(height: size.height * 0.01),
            Text(
              _error ?? 'Failed to load data',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: size.width * 0.035,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: size.height * 0.03),
            ElevatedButton.icon(
              onPressed: _fetchReviewData,
              icon: Icon(Icons.refresh, size: size.width * 0.05),
              label: Text(
                'Try Again',
                style: TextStyle(fontSize: size.width * 0.038),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(
                  horizontal: size.width * 0.06,
                  vertical: size.height * 0.015,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final size = MediaQuery.of(context).size;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: size.width * 0.2,
            color: Colors.grey[300],
          ),
          SizedBox(height: size.height * 0.02),
          Text(
            'No questions available',
            style: TextStyle(
              fontSize: size.width * 0.04,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryBar() {
    final size = MediaQuery.of(context).size;
    final summary = _reviewData!.summary;

    return Container(
      padding: EdgeInsets.all(size.width * 0.04),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: size.width * 0.02,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildSummaryItem('Score', '${summary.score}', primaryColor, size),
          _buildSummaryItem(
            'Correct',
            '${summary.correct}',
            Colors.green,
            size,
          ),
          _buildSummaryItem('Wrong', '${summary.wrong}', Colors.red, size),
          _buildSummaryItem(
            'Skipped',
            '${summary.skipped}',
            Colors.orange,
            size,
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: -0.1);
  }

  Widget _buildSummaryItem(String label, String value, Color color, Size size) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: size.width * 0.05,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: size.width * 0.03,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionsList() {
    final size = MediaQuery.of(context).size;
    final questions = _reviewData!.review;

    return ListView.builder(
      controller: _scrollController,
      padding: EdgeInsets.all(size.width * 0.05),
      itemCount: questions.length + 1, // +1 for the home button at the bottom
      itemBuilder: (context, index) {
        if (index == questions.length) {
          return _buildHomeButton();
        }
        return _buildQuestionItem(questions[index], index);
      },
    );
  }

  Widget _buildQuestionItem(ReviewQuestion question, int index) {
    final size = MediaQuery.of(context).size;

    return Padding(
      padding: EdgeInsets.only(bottom: size.height * 0.06),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Question Text
          Text(
            '${index + 1}. ${question.text}',
            style: TextStyle(
              fontSize: size.width * 0.045,
              fontWeight: FontWeight.bold,
              color: primaryColor,
              height: 1.5,
            ),
          ),

          // 2. Question Image (if any)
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

          // 3. Options
          ...question.options.map((option) {
            final isCorrect = option.optionId == question.correctOptionId;
            final isSelected = option.optionId == question.selectedOptionId;

            IconData iconData = Icons.radio_button_unchecked;
            Color iconColor = Colors.grey[500]!;
            Color textColor = Colors.black87;
            FontWeight fontWeight = FontWeight.normal;

            bool isSkipped = question.selectedOptionId == null || question.selectedOptionId!.isEmpty;
            if (isCorrect) {
              if (isSelected) {
                iconData = Icons.check_circle;
                iconColor = Colors.green;
              } else {
                iconData = Icons.radio_button_unchecked;
                iconColor = Colors.green;
              }
              textColor = Colors.green[700]!;
              fontWeight = FontWeight.bold;
            } else if (isSelected && !isCorrect) {
              iconData = Icons.cancel;
              iconColor = Colors.red;
              textColor = Colors.red[700]!;
              fontWeight = FontWeight.bold;
            }

            return Padding(
              padding: EdgeInsets.only(
                bottom: size.height * 0.015,
                left: size.width * 0.01,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(iconData, color: iconColor, size: size.width * 0.055),
                  SizedBox(width: size.width * 0.03),
                  Expanded(
                    child: Text(
                      '${option.text}',
                      style: TextStyle(
                        fontSize: size.width * 0.04,
                        color: textColor,
                        fontWeight: fontWeight,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),

          // 4. Explanation (if any)
          if (question.explanation != null &&
              question.explanation!.isNotEmpty) ...[
            SizedBox(height: size.height * 0.02),
            Text(
              'Explanation:\n${question.explanation}',
              style: TextStyle(
                fontSize: size.width * 0.038,
                color: Colors.grey[800],
                fontWeight: FontWeight.w500,
                height: 1.5,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHomeButton() {
    final size = MediaQuery.of(context).size;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: size.height * 0.02),
      child: Center(
        child: SizedBox(
          width: size.width * 0.7,
          child: ElevatedButton.icon(
            onPressed: () =>
                Navigator.of(context).popUntil((route) => route.isFirst),
            icon: Icon(Icons.home_outlined, size: size.width * 0.05),
            label: Text(
              'Go to Home',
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
}
