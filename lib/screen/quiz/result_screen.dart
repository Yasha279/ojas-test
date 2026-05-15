import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../model/attempt_model.dart';
import '../../services/attempt_service.dart';
import 'review_screen.dart';

class ResultScreen extends StatefulWidget {
  final SubmitResult result;

  const ResultScreen({super.key, required this.result});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> with TickerProviderStateMixin {
  static const Color primaryColor = Color(0xFF003762);
  static const Color primaryDarkColor = Color(0xFF002540);
  
  late AnimationController _scoreAnimationController;
  late Animation<double> _scoreAnimation;

  // Review data used for accurate Question Overview status
  List<ReviewQuestion>? _reviewQuestions;

  @override
  void initState() {
    super.initState();
    _scoreAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _scoreAnimation = Tween<double>(
      begin: 0,
      end: widget.result.percentage,
    ).animate(CurvedAnimation(
      parent: _scoreAnimationController,
      curve: Curves.easeOutCubic,
    ));
    _scoreAnimationController.forward();
    _fetchReviewForMatrix();
  }

  Future<void> _fetchReviewForMatrix() async {
    try {
      final result = await AttemptService.getReview(widget.result.attemptId);
      if (mounted && result['success'] == true && result['data'] != null) {
        final reviewData = result['data'] as ReviewData;
        setState(() {
          _reviewQuestions = reviewData.review;
        });
      }
    } catch (e) {
      debugPrint('Failed to load review for matrix: $e');
    }
  }

  @override
  void dispose() {
    _scoreAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FF),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(size.width * 0.05),
          child: Column(
            children: [
              _buildHeader(),
              SizedBox(height: size.height * 0.037),
              _buildScoreCard(),
              SizedBox(height: size.height * 0.03),
              _buildStatsGrid(),
              SizedBox(height: size.height * 0.03),
              _buildQuestionOverview(),
              SizedBox(height: size.height * 0.037),
              _buildActionButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final size = MediaQuery.of(context).size;
    final percentage = widget.result.percentage;
    String emoji;
    String message;

    if (percentage >= 80) {
      emoji = '🎉';
      message = 'Excellent Performance!';
    } else if (percentage >= 60) {
      emoji = '👍';
      message = 'Good Performance!';
    } else if (percentage >= 40) {
      emoji = '💪';
      message = 'Nice Try!';
    } else {
      emoji = '📚';
      message = 'Practice More!';
    }

    return Column(
      children: [
        Text(
          emoji,
          style: TextStyle(fontSize: size.width * 0.15),
        ).animate().scale(delay: 300.ms, duration: 500.ms),
        SizedBox(height: size.height * 0.015),
        Text(
          message,
          style: TextStyle(
            fontSize: size.width * 0.065,
            fontWeight: FontWeight.bold,
            color: primaryColor,
          ),
        ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.2),
        SizedBox(height: size.height * 0.01),
        Text(
          'Your test is complete!',
          style: TextStyle(
            fontSize: size.width * 0.04,
            color: Colors.grey[600],
          ),
        ).animate().fadeIn(delay: 700.ms),
      ],
    );
  }

  Widget _buildScoreCard() {
    final size = MediaQuery.of(context).size;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(size.width * 0.07),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primaryColor, primaryDarkColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size.width * 0.06),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.4),
            blurRadius: size.width * 0.05,
            offset: Offset(0, size.height * 0.012),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'Your Score',
            style: TextStyle(
              color: Colors.white70,
              fontSize: size.width * 0.04,
            ),
          ),
          SizedBox(height: size.height * 0.02),
          AnimatedBuilder(
            animation: _scoreAnimation,
            builder: (context, child) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: 140,
                      maxWidth: 180,
                      minHeight: 140,
                      maxHeight: 180,
                    ),
                    child: SizedBox(
                      width: size.width * 0.4,
                      height: size.width * 0.4,
                      child: CircularProgressIndicator(
                        value: _scoreAnimation.value / 100,
                        strokeWidth: size.width * 0.03,
                        backgroundColor: Colors.white24,
                        valueColor: const AlwaysStoppedAnimation(Colors.white),
                      ),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${widget.result.score.toString().replaceAll(RegExp(r'\.0$'), '')}/${widget.result.totalQuestions}',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: size.width * 0.09,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Marks Obtained',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: size.width * 0.03,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    ).animate().fadeIn(delay: 400.ms).scale(begin: const Offset(0.8, 0.8));
  }

  Widget _buildStatsGrid() {
    final size = MediaQuery.of(context).size;
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Correct',
            widget.result.correct.toString(),
            Colors.green,
            Icons.check_circle,
            size,
          ),
        ),
        SizedBox(width: size.width * 0.03),
        Expanded(
          child: _buildStatCard(
            'Wrong',
            widget.result.wrong.toString(),
            Colors.red,
            Icons.cancel,
            size,
          ),
        ),
        SizedBox(width: size.width * 0.03),
        Expanded(
          child: _buildStatCard(
            'Skipped',
            widget.result.skipped.toString(),
            Colors.orange,
            Icons.remove_circle,
            size,
          ),
        ),
      ],
    ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.2);
  }

  Widget _buildStatCard(String label, String value, Color color, IconData icon, Size size) {
    return Container(
      padding: EdgeInsets.all(size.width * 0.04),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size.width * 0.04),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: size.width * 0.025,
            offset: Offset(0, size.height * 0.005),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: size.width * 0.07,
          ),
          SizedBox(height: size.height * 0.01),
          Text(
            value,
            style: TextStyle(
              fontSize: size.width * 0.06,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          SizedBox(height: size.height * 0.005),
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: size.width * 0.032,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionOverview() {
    final size = MediaQuery.of(context).size;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(size.width * 0.05),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size.width * 0.05),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: size.width * 0.025,
            offset: Offset(0, size.height * 0.005),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Question Overview',
            style: TextStyle(
              fontSize: size.width * 0.04,
              fontWeight: FontWeight.bold,
              color: primaryColor,
            ),
          ),
          SizedBox(height: size.height * 0.02),
          // Show shimmer-style placeholders while review data loads
          if (_reviewQuestions == null)
            Wrap(
              spacing: size.width * 0.02,
              runSpacing: size.height * 0.01,
              children: List.generate(widget.result.totalQuestions, (index) {
                return Container(
                  width: size.width * 0.09,
                  height: size.width * 0.09,
                  constraints: const BoxConstraints(
                    minWidth: 30,
                    maxWidth: 45,
                    minHeight: 30,
                    maxHeight: 45,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(size.width * 0.02),
                  ),
                );
              }),
            )
          else
          Wrap(
            spacing: size.width * 0.02,
            runSpacing: size.height * 0.01,
            children: _reviewQuestions!.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;

              Color bgColor;
              if (item.status == 'correct') {
                bgColor = Colors.green;
              } else if (item.status == 'wrong') {
                bgColor = Colors.red;
              } else {
                bgColor = Colors.grey[400]!;
              }

              return Container(
                width: size.width * 0.09,
                height: size.width * 0.09,
                constraints: const BoxConstraints(
                  minWidth: 30,
                  maxWidth: 45,
                  minHeight: 30,
                  maxHeight: 45,
                ),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(size.width * 0.02),
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: size.width * 0.032,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 800.ms);
  }

  Widget _buildActionButtons() {
    final size = MediaQuery.of(context).size;
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _navigateToReview,
            icon: Icon(
              Icons.rate_review_outlined,
              size: size.width * 0.05,
            ),
            label: Text(
              'View Answers',
              style: TextStyle(fontSize: size.width * 0.04),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(vertical: size.height * 0.02),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(size.width * 0.035),
              ),
            ),
          ),
        ),
        SizedBox(height: size.height * 0.012),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
            icon: Icon(
              Icons.home_outlined,
              size: size.width * 0.05,
            ),
            label: Text(
              'Go to Home',
              style: TextStyle(fontSize: size.width * 0.04),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: primaryColor,
              side: BorderSide(color: primaryColor),
              padding: EdgeInsets.symmetric(vertical: size.height * 0.02),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(size.width * 0.035),
              ),
            ),
          ),
        ),
        SizedBox(height: size.height * 0.011),
      ],
    ).animate().fadeIn(delay: 1000.ms).slideY(begin: 0.2);
  }

  void _navigateToReview() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation(primaryColor),
        ),
      ),
    );

    final result = await AttemptService.getReview(widget.result.attemptId);

    if (mounted) {
      Navigator.pop(context); // Close loading dialog

      if (result['success']) {
        final reviewData = result['data'] as ReviewData;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ReviewScreen(
              attemptId: widget.result.attemptId,
              testTitle: reviewData.test.title,
              reviewData: reviewData,
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message']),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}
