import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../model/home_model.dart';
import '../course/course_detail_screen.dart';

class AllCoursesScreen extends StatefulWidget {
  final List<Course> courses;
  final String title;

  const AllCoursesScreen({
    super.key,
    required this.courses,
    required this.title,
  });

  @override
  State<AllCoursesScreen> createState() => _AllCoursesScreenState();
}

class _AllCoursesScreenState extends State<AllCoursesScreen> {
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
            
            // Courses Grid
            Expanded(
              child: widget.courses.isEmpty
                  ? _buildEmptyState()
                  : _buildCoursesGrid(size),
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
                  '${widget.courses.length} Course${widget.courses.length != 1 ? 's' : ''} Found',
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
            Icons.school_outlined,
            size: size.width * 0.2,
            color: Colors.grey[400],
          ),
          SizedBox(height: size.height * 0.02),
          Text(
            'No Courses Found',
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

  Widget _buildCoursesGrid(Size size) {
    return RefreshIndicator(
      onRefresh: () async {
        // Refresh functionality can be added here if needed
        await Future.delayed(const Duration(seconds: 1));
      },
      color: primaryColor,
      child: GridView.builder(
        padding: EdgeInsets.all(size.width * 0.05),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.75,
          crossAxisSpacing: size.width * 0.04,
          mainAxisSpacing: size.width * 0.04,
        ),
        itemCount: widget.courses.length,
        itemBuilder: (context, index) {
          final course = widget.courses[index];
          return _buildCourseCard(course, size, index)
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

  Widget _buildCourseCard(Course course, Size size, int index) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CourseDetailScreen(
              courseId: course.id,
              courseTitle: course.title,
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(size.width * 0.05),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withOpacity(0.1),
              blurRadius: size.width * 0.05,
              offset: Offset(0, size.height * 0.01),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Course Image/Thumbnail
            Expanded(
              flex: 3,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      primaryColor.withOpacity(0.8 + (index % 3 * 0.05)),
                      primaryDarkColor.withOpacity(0.9),
                    ],
                  ),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(size.width * 0.05),
                    topRight: Radius.circular(size.width * 0.05),
                  ),
                ),
                child: Stack(
                  children: [
                    if (course.thumbnailUrl != null)
                      ClipRRect(
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(size.width * 0.05),
                          topRight: Radius.circular(size.width * 0.05),
                        ),
                        child: Image.network(
                          course.thumbnailUrl!,
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Center(
                              child: Icon(
                                Icons.menu_book_rounded,
                                color: Colors.white.withOpacity(0.9),
                                size: size.width * 0.1,
                              ),
                            );
                          },
                        ),
                      )
                    else
                      Center(
                        child: Icon(
                          Icons.menu_book_rounded,
                          color: Colors.white.withOpacity(0.9),
                          size: size.width * 0.1,
                        ),
                      ),
                    if (course.discount > 0)
                      Positioned(
                        top: size.height * 0.01,
                        right: size.width * 0.02,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: size.width * 0.02,
                            vertical: size.height * 0.005,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(size.width * 0.02),
                          ),
                          child: Text(
                            '${course.discount}% OFF',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: size.width * 0.025,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Course Details
            Expanded(
              flex: 2,
              child: Padding(
                padding: EdgeInsets.all(size.width * 0.03),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course.title,
                      style: TextStyle(
                        fontSize: size.width * 0.035,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        if (course.priceBase > course.priceOffer) ...[
                          Text(
                            '₹${course.priceBase.toInt()}',
                            style: TextStyle(
                              fontSize: size.width * 0.03,
                              color: Colors.grey[400],
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                          SizedBox(width: size.width * 0.015),
                        ],
                        Text(
                          '₹${course.priceOffer.toInt()}',
                          style: TextStyle(
                            fontSize: size.width * 0.04,
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

