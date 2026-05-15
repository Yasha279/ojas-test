import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:test_equcation_adda/screen/profile/profile_screen.dart';
import '../model/home_model.dart';
import '../services/home_service.dart';
import '../widgets/shimmer_widget.dart';
import 'course/course_detail_screen.dart';
import 'course/all_courses_screen.dart';
import 'notification/notifications_screen.dart';
import 'quiz/review_screen.dart';
import 'quiz/all_attempts_screen.dart';
import 'purchases/my_purchases_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color primaryColor = Color(0xFF003762);
  static const Color primaryDarkColor = Color(0xFF002540);
  
  final HomeService _homeService = HomeService();
  final TextEditingController _searchController = TextEditingController();
  final PageController _bannerController = PageController();
  final PageController _pageController = PageController(initialPage: 0);

  HomeData? _homeData;
  bool _isLoading = true;
  String? _errorMessage;
  int _currentBannerIndex = 0;
  int _currentNavIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadHomeData();
    _startBannerAutoScroll();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _bannerController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _startBannerAutoScroll() {
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted && _homeData != null && _homeData!.banners.isNotEmpty) {
        final nextIndex = (_currentBannerIndex + 1) % _homeData!.banners.length;
        _bannerController.animateToPage(
          nextIndex,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
        _startBannerAutoScroll();
      }
    });
  }

  Future<void> _loadHomeData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await _homeService.getHomeData();

    if (mounted) {
      setState(() {
        _isLoading = false;
        if (result['success']) {
          _homeData = HomeData.fromJson(result['data']);
        } else {
          _errorMessage = result['message'];
        }
      });
    }
  }

  void _navigateToCourse(Course course) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CourseDetailScreen(
          courseId: course.id,
          courseTitle: course.title,
        ),
      ),
    );
  }

  void _onNavItemTapped(int index) {
    setState(() {
      _currentNavIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: _isLoading
            ? const HomeShimmer()
            : _errorMessage != null
            ? _buildErrorWidget()
            : _buildPageView(size),
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildPageView(Size size) {
    return PageView(
      controller: _pageController,
      onPageChanged: (index) {
        setState(() {
          _currentNavIndex = index;
        });
      },
      children: [
        // Home Page
        _buildHomeContent(size),
        // My Purchases Page
        const MyPurchasesScreen(),
        // Notifications Page
        const NotificationsScreen(),
      ],
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            _errorMessage ?? 'Something went wrong',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _loadHomeData,
            icon: const Icon(Icons.refresh),
            label: const Text('Try Again'),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHomeContent(Size size) {
    return RefreshIndicator(
      onRefresh: _loadHomeData,
      color: primaryColor,
      child: CustomScrollView(
        slivers: [
          // Header with app icon and profile
          SliverToBoxAdapter(child: _buildHeader(size)),

          // Search Box
          if (_homeData?.searchEnabled ?? false)
            SliverToBoxAdapter(child: _buildSearchBox(size)),

          // Banners Carousel
          if (_homeData?.banners.isNotEmpty ?? false)
            SliverToBoxAdapter(child: _buildBannerCarousel(size)),

          // Dynamic Home Categories (from admin panel)
          if (_homeData?.categories.isNotEmpty ?? false)
            for (final category in _homeData!.categories)
              if (category.courses.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: _buildSectionTitle(
                    category.name,
                    'See All',
                    () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AllCoursesScreen(
                            courses: category.courses,
                            title: category.name,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                SliverToBoxAdapter(child: _buildCategorySection(category.courses, size)),
              ],

          // Recent Attempts
          if (_homeData?.recentAttempts.isNotEmpty ?? false) ...[
            SliverToBoxAdapter(
              child: _buildSectionTitle(
                'Recent Attempts',
                'See All',
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AllAttemptsScreen(
                        attempts: _homeData!.recentAttempts,
                        title: 'Recent Attempts',
                      ),
                    ),
                  );
                },
              ),
            ),
            SliverToBoxAdapter(child: _buildRecentAttempts(size)),
          ],

          // Bottom padding
          SliverToBoxAdapter(
            child: SizedBox(height: MediaQuery.of(context).size.height * 0.12),
          ),
        ],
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
        gradient: LinearGradient(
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // App Logo and Name
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(size.width * 0.015),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(size.width * 0.03),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: size.width * 0.025,
                      offset: Offset(0, size.height * 0.005),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(size.width * 0.025),
                  child: Image.asset(
                    'assets/images/Logo.png',
                    width: size.width * 0.12,
                    height: size.width * 0.12,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(
                        Icons.school_rounded,
                        color: primaryColor,
                        size: size.width * 0.07,
                      );
                    },
                  ),
                ),
              ),
              SizedBox(width: size.width * 0.03),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'OJAS TEST',
                    style: TextStyle(
                      fontSize: size.width * 0.055,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1,
                    ),
                  ),
                  Text(
                    'વધુ પ્રેક્ટિસ, વધુ ગુણ !',
                    style: TextStyle(
                      fontSize: size.width * 0.032,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Profile Icon
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ProfileScreen(),
                ),
              );
            },
            child: Container(
              padding: EdgeInsets.all(size.width * 0.03),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(size.width * 0.035),
                border: Border.all(
                  color: Colors.white.withOpacity(0.3),
                  width: 1.5,
                ),
              ),
              child: Icon(
                Icons.person_rounded,
                color: Colors.white,
                size: size.width * 0.065,
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: -0.2, end: 0);
  }

  Widget _buildSearchBox(Size size) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        size.width * 0.05,
        size.height * 0.025,
        size.width * 0.05,
        0,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(size.width * 0.04),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withOpacity(0.1),
              blurRadius: size.width * 0.05,
              offset: Offset(0, size.height * 0.01),
            ),
          ],
        ),
        child: TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'Search Test Series...',
            hintStyle: TextStyle(
              color: Colors.grey[400],
              fontSize: 15,
            ),
            prefixIcon: Icon(
              Icons.search_rounded,
              color: Colors.grey[400],
              size: 24,
            ),
            suffixIcon: Container(
              margin: EdgeInsets.all(size.width * 0.02),
              padding: EdgeInsets.all(size.width * 0.02),
              decoration: BoxDecoration(
                color: primaryColor,
                borderRadius: BorderRadius.circular(size.width * 0.025),
              ),
              child: Icon(
                Icons.tune_rounded,
                color: Colors.white,
                size: size.width * 0.05,
              ),
            ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          ),
        ),
      ),
    ).animate().fadeIn(duration: 500.ms, delay: 100.ms).slideX(begin: -0.1, end: 0);
  }

  Widget _buildBannerCarousel(Size size) {
    return Padding(
      padding: EdgeInsets.fromLTRB(0, size.height * 0.025, 0, 0),
      child: Column(
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: size.height * 0.15,
              maxHeight: size.height * 0.25,
            ),
            child: SizedBox(
              height: size.height * 0.2,
              child: PageView.builder(
              controller: _bannerController,
              onPageChanged: (index) {
                setState(() {
                  _currentBannerIndex = index;
                });
              },
              itemCount: _homeData?.banners.length ?? 0,
              itemBuilder: (context, index) {
                final banner = _homeData!.banners[index];
                return Container(
                  margin: EdgeInsets.symmetric(horizontal: size.width * 0.05),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(size.width * 0.05),
                    boxShadow: [
                      BoxShadow(
                        color: primaryColor.withOpacity(0.3),
                        blurRadius: size.width * 0.05,
                        offset: Offset(0, size.height * 0.012),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(size.width * 0.05),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(
                          banner.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    primaryColor,
                                    primaryDarkColor.withOpacity(0.8),
                                  ],
                                ),
                              ),
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.local_offer_rounded,
                                      color: Colors.white,
                                      size: 40,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      banner.title,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                        // Gradient overlay
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [
                                  Colors.black.withOpacity(0.7),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                            child: Text(
                              banner.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            ),
          ),
          SizedBox(height: size.height * 0.015),
          // Dot indicators
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              _homeData?.banners.length ?? 0,
                  (index) => AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: EdgeInsets.symmetric(horizontal: size.width * 0.01),
                width: _currentBannerIndex == index ? size.width * 0.06 : size.width * 0.02,
                height: size.height * 0.01,
                decoration: BoxDecoration(
                  color: _currentBannerIndex == index
                      ? primaryColor
                      : const Color(0xFFE0E0E0),
                  borderRadius: BorderRadius.circular(size.width * 0.01),
                ),
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms, delay: 200.ms).scale(begin: const Offset(0.95, 0.95));
  }

  Widget _buildSectionTitle(String title, String actionText, VoidCallback? onActionTap) {
    final size = MediaQuery.of(context).size;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        size.width * 0.05,
        size.height * 0.03,
        size.width * 0.05,
        size.height * 0.015,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: size.width * 0.05,
              fontWeight: FontWeight.bold,
              color: primaryColor,
            ),
          ),
          TextButton(
            onPressed: onActionTap,
            child: Text(
              actionText,
              style: TextStyle(
                color: primaryColor,
                fontWeight: FontWeight.w600,
                fontSize: size.width * 0.04,
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms, delay: 300.ms);
  }

  Widget _buildFeaturedCourses(Size size) {
    final courses = _homeData?.featuredCourses ?? [];
    final displayCount = courses.length > 3 ? 3 : courses.length;
    
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: size.height * 0.25,
        maxHeight: size.height * 0.32,
      ),
      child: SizedBox(
        height: size.height * 0.23,
        child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: size.width * 0.05),
        itemCount: displayCount,
        itemBuilder: (context, index) {
          final course = courses[index];
          return _buildCourseCard(course, size, index)
              .animate()
              .fadeIn(duration: 400.ms, delay: Duration(milliseconds: 350 + (index * 100)))
              .slideX(begin: 0.2, end: 0);
        },
      ),
      ),
    );
  }

  Widget _buildMostPurchasedCourses(Size size) {
    final courses = _homeData?.mostPurchasedCourses ?? [];
    final displayCount = courses.length > 3 ? 3 : courses.length;
    
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: size.height * 0.25,
        maxHeight: size.height * 0.32,
      ),
      child: SizedBox(
        height: size.height * 0.23,
        child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: size.width * 0.05),
        itemCount: displayCount,
        itemBuilder: (context, index) {
          final course = courses[index];
          return _buildCourseCard(course, size, index, showPurchaseCount: true)
              .animate()
              .fadeIn(duration: 400.ms, delay: Duration(milliseconds: 400 + (index * 100)))
              .slideX(begin: 0.2, end: 0);
        },
      ),
      ),
    );
  }

  /// Renders a horizontal scrollable list of course cards for a dynamic home category.
  /// Same design as featured/mostPurchased sections.
  Widget _buildCategorySection(List<Course> courses, Size size) {
    final displayCount = courses.length > 5 ? 5 : courses.length;

    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: size.height * 0.25,
        maxHeight: size.height * 0.32,
      ),
      child: SizedBox(
        height: size.height * 0.23,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: size.width * 0.05),
          itemCount: displayCount,
          itemBuilder: (context, index) {
            final course = courses[index];
            return _buildCourseCard(course, size, index)
                .animate()
                .fadeIn(duration: 400.ms, delay: Duration(milliseconds: 400 + (index * 100)))
                .slideX(begin: 0.2, end: 0);
          },
        ),
      ),
    );
  }


  Widget _buildCourseCard(Course course, Size size, int index, {bool showPurchaseCount = false}) {
    return GestureDetector(
      onTap: () => _navigateToCourse(course),
      child: Container(
        width: size.width * 0.42,
        constraints: BoxConstraints(
          minWidth: 150,
          maxWidth: 200,
        ),
        margin: EdgeInsets.only(right: size.width * 0.04),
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
            Container(
              height: size.height * 0.12,
              constraints: BoxConstraints(
                minHeight: 80,
                maxHeight: 120,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    primaryColor.withOpacity(0.8 + (index * 0.05)),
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
                            child: Icon(Icons.menu_book_rounded, color: Colors.white.withOpacity(0.9), size: 40),
                          );
                        },
                      ),
                    )
                  else
                    Center(
                      child: Icon(Icons.menu_book_rounded, color: Colors.white.withOpacity(0.9), size: 40),
                    ),
                  if (course.discount > 0)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${course.discount}% OFF',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Course Details
            Expanded(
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
                    ),
                    if (course.totalTests > 0) ...[
                      SizedBox(height: size.height * 0.008),
                      Row(
                        children: [
                          Icon(
                            Icons.quiz_rounded,
                            size: size.width * 0.035,
                            color: Colors.grey[600],
                          ),
                          SizedBox(width: size.width * 0.015),
                          Text(
                            '${course.totalTests} Test${course.totalTests != 1 ? 's' : ''}',
                            style: TextStyle(
                              fontSize: size.width * 0.03,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentAttempts(Size size) {
    final attempts = _homeData?.recentAttempts ?? [];
    final displayCount = attempts.length > 4 ? 4 : attempts.length;
    
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: size.width * 0.05),
      child: Column(
        children: List.generate(
          displayCount,
              (index) {
            final attempt = attempts[index];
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
                margin: EdgeInsets.only(bottom: size.height * 0.015),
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
                    Container(
                      width: size.width * 0.125,
                      height: size.width * 0.125,
                      constraints: BoxConstraints(
                        minWidth: 45,
                        maxWidth: 60,
                        minHeight: 45,
                        maxHeight: 60,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: percentage >= 70
                              ? [Colors.green, Colors.green.shade700]
                              : percentage >= 40
                              ? [Colors.orange, Colors.orange.shade700]
                              : [Colors.red, Colors.red.shade700],
                        ),
                        borderRadius: BorderRadius.circular(size.width * 0.035),
                      ),
                      child: Center(
                        child: Text(
                          '$percentage%',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: size.width * 0.035,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: size.width * 0.035),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            attempt.testTitle,
                            style: TextStyle(
                              fontSize: size.width * 0.037,
                              fontWeight: FontWeight.w600,
                              color: primaryColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: size.height * 0.002),
                          Text(
                            attempt.courseTitle,
                            style: TextStyle(
                              fontSize: size.width * 0.03,
                              color: Colors.grey[600],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: size.height * 0.007),
                          Row(
                            children: [
                              _buildStatChip('✓ ${attempt.correct}', Colors.green, size),
                              SizedBox(width: size.width * 0.015),
                              _buildStatChip('✗ ${attempt.wrong}', Colors.red, size),
                              SizedBox(width: size.width * 0.015),
                              _buildStatChip('○ ${attempt.skipped}', Colors.grey, size),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      size: size.width * 0.05,
                      color: Colors.grey[400],
                    ),
                  ],
                ),
              ),
            ).animate()
                .fadeIn(duration: 400.ms, delay: Duration(milliseconds: 450 + (index * 100)))
                .slideX(begin: 0.1, end: 0);
          },
        ),
      ),
    );
  }

  Widget _buildStatChip(String text, Color color, Size size) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: size.width * 0.015,
        vertical: size.height * 0.002,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(size.width * 0.015),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: size.width * 0.025,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _buildBottomNavBar() {
    final size = MediaQuery.of(context).size;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: size.width * 0.05,
            offset: Offset(0, -size.height * 0.006),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: size.width * 0.05,
            vertical: size.height * 0.015,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(0, Icons.home_rounded, 'Home'),
              _buildNavItem(1, Icons.shopping_bag_rounded, 'My Purchases'),
              _buildNavItem(2, Icons.notifications_rounded, 'Notifications'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _currentNavIndex == index;
    return GestureDetector(
      onTap: () => _onNavItemTapped(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(
          horizontal: isSelected ? MediaQuery.of(context).size.width * 0.05 : MediaQuery.of(context).size.width * 0.03,
          vertical: MediaQuery.of(context).size.height * 0.012,
        ),
        decoration: BoxDecoration(
          color: isSelected ? primaryColor.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(MediaQuery.of(context).size.width * 0.035),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? primaryColor : Colors.grey[400],
              size: MediaQuery.of(context).size.width * 0.06,
            ),
            if (isSelected) ...[
              SizedBox(width: MediaQuery.of(context).size.width * 0.02),
              Text(
                label,
                style: TextStyle(
                  color: primaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: MediaQuery.of(context).size.width * 0.032,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
