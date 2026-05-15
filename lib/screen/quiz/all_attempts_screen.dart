import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../model/home_model.dart';
import 'review_screen.dart';

class AllAttemptsScreen extends StatefulWidget {
  final List<RecentAttempt> attempts;
  final String title;

  const AllAttemptsScreen({
    super.key,
    required this.attempts,
    required this.title,
  });

  @override
  State<AllAttemptsScreen> createState() => _AllAttemptsScreenState();
}

class _AllAttemptsScreenState extends State<AllAttemptsScreen> {
  static const Color primaryColor = Color(0xFF003762);
  static const Color primaryDarkColor = Color(0xFF002540);
  
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(size),
            
            // Attempts List
            Expanded(
              child: widget.attempts.isEmpty
                  ? _buildEmptyState()
                  : _buildAttemptsList(size),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(Size size) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        size.width * 0.05,
        size.height * 0.02,
        size.width * 0.05,
        size.height * 0.025,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primaryColor, primaryDarkColor],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(size.width * 0.075),
          bottomRight: Radius.circular(size.width * 0.075),
        ),
      ),
      child: Row(
        children: [
          // Back Button
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: EdgeInsets.all(size.width * 0.025),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(size.width * 0.03),
                border: Border.all(
                  color: Colors.white.withOpacity(0.3),
                  width: 1.5,
                ),
              ),
              child: Icon(
                Icons.arrow_back_rounded,
                color: Colors.white,
                size: size.width * 0.06,
              ),
            ),
          ),
          SizedBox(width: size.width * 0.04),
          // Title
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.title,
                  style: TextStyle(
                    fontSize: size.width * 0.06,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1,
                  ),
                ),
                SizedBox(height: size.height * 0.005),
                Text(
                  '${widget.attempts.length} Attempt${widget.attempts.length != 1 ? 's' : ''} Found',
                  style: TextStyle(
                    fontSize: size.width * 0.035,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: -0.2, end: 0);
  }

  Widget _buildEmptyState() {
    final size = MediaQuery.of(context).size;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.quiz_outlined,
            size: size.width * 0.2,
            color: Colors.grey[400],
          ),
          SizedBox(height: size.height * 0.02),
          Text(
            'No Attempts Found',
            style: TextStyle(
              fontSize: size.width * 0.045,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: size.height * 0.01),
          Text(
            'Please try again later',
            style: TextStyle(
              fontSize: size.width * 0.035,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttemptsList(Size size) {
    return RefreshIndicator(
      onRefresh: () async {
        // Refresh functionality can be added here if needed
        await Future.delayed(const Duration(seconds: 1));
      },
      color: primaryColor,
      child: ListView.builder(
        padding: EdgeInsets.all(size.width * 0.05),
        itemCount: widget.attempts.length,
        itemBuilder: (context, index) {
          final attempt = widget.attempts[index];
          return _buildAttemptCard(attempt, size, index)
              .animate()
              .fadeIn(
                duration: 400.ms,
                delay: Duration(milliseconds: 50 * (index % 4)),
              )
              .slideY(begin: 0.1, end: 0);
        },
      ),
    );
  }

  Widget _buildAttemptCard(RecentAttempt attempt, Size size, int index) {
    final percentage = attempt.percentage.round();
    
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ReviewScreen(
              attemptId: attempt.attemptId,
              testTitle: attempt.testTitle,
            ),
          ),
        );
      },
      child: Container(
        margin: EdgeInsets.only(bottom: size.height * 0.02),
        padding: EdgeInsets.all(size.width * 0.04),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(size.width * 0.04),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withOpacity(0.08),
              blurRadius: size.width * 0.037,
              offset: Offset(0, size.height * 0.006),
            ),
          ],
        ),
        child: Row(
          children: [
            // Percentage Circle
            Container(
              width: size.width * 0.15,
              height: size.width * 0.15,
              constraints: BoxConstraints(
                minWidth: 55,
                maxWidth: 70,
                minHeight: 55,
                maxHeight: 70,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: percentage >= 70
                      ? [Colors.green, Colors.green.shade700]
                      : percentage >= 40
                      ? [Colors.orange, Colors.orange.shade700]
                      : [Colors.red, Colors.red.shade700],
                ),
                borderRadius: BorderRadius.circular(size.width * 0.04),
                boxShadow: [
                  BoxShadow(
                    color: (percentage >= 70
                        ? Colors.green
                        : percentage >= 40
                        ? Colors.orange
                        : Colors.red).withOpacity(0.3),
                    blurRadius: size.width * 0.025,
                    offset: Offset(0, size.height * 0.005),
                  ),
                ],
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$percentage%',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: size.width * 0.04,
                      ),
                    ),
                    Text(
                      '${attempt.score.toInt()}',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: size.width * 0.025,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(width: size.width * 0.04),
            // Attempt Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    attempt.testTitle,
                    style: TextStyle(
                      fontSize: size.width * 0.04,
                      fontWeight: FontWeight.w600,
                      color: primaryColor,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: size.height * 0.005),
                  Text(
                    attempt.courseTitle,
                    style: TextStyle(
                      fontSize: size.width * 0.032,
                      color: Colors.grey[600],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: size.height * 0.01),
                  // Stats Row
                  Row(
                    children: [
                      _buildStatChip('✓ ${attempt.correct}', Colors.green, size),
                      SizedBox(width: size.width * 0.02),
                      _buildStatChip('✗ ${attempt.wrong}', Colors.red, size),
                      SizedBox(width: size.width * 0.02),
                      _buildStatChip('○ ${attempt.skipped}', Colors.grey, size),
                    ],
                  ),
                  SizedBox(height: size.height * 0.007),
                  // Date
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        size: size.width * 0.03,
                        color: Colors.grey[500],
                      ),
                      SizedBox(width: size.width * 0.01),
                      Text(
                        attempt.formattedDate,
                        style: TextStyle(
                          fontSize: size.width * 0.03,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Arrow Icon
            Icon(
              Icons.chevron_right_rounded,
              size: size.width * 0.06,
              color: Colors.grey[400],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatChip(String text, Color color, Size size) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: size.width * 0.02,
        vertical: size.height * 0.005,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(size.width * 0.02),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: size.width * 0.027,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

