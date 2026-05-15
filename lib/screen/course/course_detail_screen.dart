import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../../constant/api_constants.dart';
import '../../model/attempt_model.dart';
import '../../model/course_model.dart';
import '../quiz/quiz_screen.dart';
import '../../services/attempt_service.dart';
import '../../services/course_service.dart';
import '../../widgets/course_shimmer.dart';
import '../../main.dart';

class CourseDetailScreen extends StatefulWidget {
  final String courseId;
  final String courseTitle;
  final String? courseImage;

  const CourseDetailScreen({
    super.key,
    required this.courseId,
    required this.courseTitle,
    this.courseImage,
  });

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  static const Color primaryColor = Color(0xFF003762);
  static const Color primaryDarkColor = Color(0xFF002540);
  
  final CourseService _courseService = CourseService();
  late Razorpay _razorpay;

  CourseDetail? _courseDetail;
  CourseAccess? _courseAccess;
  CourseTests? _courseTests;
  bool _isLoading = true;
  String? _errorMessage;

  String _selectedFilter = 'all'; // 'all' or tab title
  List<Test> _filteredTests = [];

  // Payment state
  SubscriptionOption? _selectedOption;
  String? _appliedCouponCode;
  double _finalAmount = 0;
  double _discountAmount = 0;
  bool _isProcessingPayment = false;

  String? _selectedOptionId;
  String? _currentOrderId;

  @override
  void initState() {
    super.initState();
    _initRazorpay();
    _loadCourseData();
  }

  void _initRazorpay() {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  void _filterTests() {
    if (_courseTests == null) return;

    setState(() {
      _filteredTests = _courseTests!.tests.where((test) {
        // Tab filter - match tab.title with test.category
        if (_selectedFilter == 'all') {
          return true;
        } else {
          // Match selected tab title with test category
          return test.category == _selectedFilter;
        }
      }).toList();
    });
  }

  void _setFilter(String filter) {
    setState(() {
      _selectedFilter = filter;
    });
    _filterTests();
  }

  Future<void> _loadCourseData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    // Load course detail, access, and tests in parallel
    final results = await Future.wait([
      _courseService.getCourseDetail(widget.courseId),
      _courseService.checkCourseAccess(widget.courseId),
      _courseService.getCourseTests(widget.courseId),
    ]);

    if (mounted) {
      setState(() {
        _isLoading = false;

        // Course Detail
        if (results[0]['success']) {
          _courseDetail = results[0]['data'];
        }

        // Course Access
        if (results[1]['success']) {
          _courseAccess = results[1]['data'];
          if (_courseAccess != null && _courseAccess!.subscriptionOptions.isNotEmpty) {
            // Prefer 12-month option if available, otherwise use first option
            final twelveMonthOption = _courseAccess!.subscriptionOptions.firstWhere(
              (option) => option.months == 12,
              orElse: () => _courseAccess!.subscriptionOptions.first,
            );
            _selectedOption = twelveMonthOption;
            _finalAmount = _selectedOption!.price;
          }
        } else if (results[1]['message'] == 'unauthorized') {
          // Handle unauthorized - maybe redirect to login
        }

        // Course Tests
        if (results[2]['success']) {
          _courseTests = results[2]['data'];
          _filteredTests = _courseTests?.tests ?? [];
          _filterTests(); // Apply initial filter
        }

        if (!results[0]['success'] && !results[1]['success'] && !results[2]['success']) {
          _errorMessage = 'Failed to load course data';
        }
      });
    }
  }

  // Razorpay handlers
  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    setState(() {
      _isProcessingPayment = true;
    });

    _showSnackBar('Payment successful! Verifying...', isError: false);

    // Call verify payment endpoint
    final result = await _courseService.verifyPayment(
      razorpayPaymentId: response.paymentId ?? '',
      razorpayOrderId: response.orderId ?? _currentOrderId ?? '',
      razorpaySignature: response.signature ?? '',
      courseId: widget.courseId,
      optionId: _selectedOptionId ?? '',
      coupon: _appliedCouponCode,
    );

    if (result['success'] == true) {
      final bool alreadyActive = result['alreadyActive'] ?? false;

      if (alreadyActive) {
        _showSnackBar('You already have access to this course!', isError: false);
      } else {
        _showSnackBar('Payment verified! Course unlocked successfully!', isError: false);
      }

      // Close subscription bottom sheet if open
      if (mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst || route.settings.name == 'CourseDetailScreen');
      }

      // Refresh access after successful verification
      await _refreshAccess();
    } else {
      _showSnackBar(result['message'] ?? 'Verification failed', isError: true);
    }

    setState(() {
      _isProcessingPayment = false;
    });
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    setState(() {
      _isProcessingPayment = false;
    });
    String errorMessage = 'Payment failed';
    if (response.code == 2) {
      errorMessage = 'Payment cancelled';
    } else if (response.message != null && response.message!.isNotEmpty) {
      errorMessage = 'Payment failed: ${response.message}';
    }
    _showSnackBar(errorMessage);
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    _showSnackBar('External wallet: ${response.walletName}', isError: false);
  }

  Future<void> _refreshAccess() async {
    final result = await _courseService.checkCourseAccess(widget.courseId);
    if (mounted && result['success']) {
      setState(() {
        _courseAccess = result['data'];
      });

      // Also refresh tests to update hasAccess
      final testsResult = await _courseService.getCourseTests(widget.courseId);
      if (mounted && testsResult['success']) {
        setState(() {
          _courseTests = testsResult['data'];
        });
        _filterTests(); // Re-apply filters
      }

      if (_courseAccess?.hasAccess == true && _courseAccess?.activePurchase != null) {
        final endDate = _courseAccess!.activePurchase!.formattedEndDate;
        _showSnackBar('Course is active until $endDate', isError: false);
      }
    }
  }

  void _showSnackBar(String message, {bool isError = true}) {
    final size = MediaQuery.of(context).size;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(size.width * 0.025)),
        margin: EdgeInsets.all(size.width * 0.04),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FF),
      body: _isLoading
          ? const CourseDetailShimmer()
          : _errorMessage != null
          ? _buildErrorWidget()
          : CustomScrollView(
        slivers: [
          _buildSliverAppBar(size),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_courseAccess?.hasAccess == true && _courseAccess?.activePurchase != null)
                  _buildActiveSubscriptionCard(),

                SizedBox(height: size.height * 0.02),
                _buildCustomTextAndFilter(size),
                _buildTestsSection(size),
                SizedBox(height: size.height * 0.12),
              ],
            ),
          ),
        ],
      ),
      // Bottom action button (only if no access)
      bottomNavigationBar: _courseAccess != null && !_courseAccess!.hasAccess
          ? _buildBottomButton(size)
          : null,
    );
  }

  Widget _buildActiveSubscriptionCard() {
    final size = MediaQuery.of(context).size;
    final purchase = _courseAccess!.activePurchase!;
    final remainingDays = purchase.remainingDays;

    return Container(
      margin: EdgeInsets.fromLTRB(
        size.width * 0.05,
        size.height * 0.02,
        size.width * 0.05,
        size.height * 0.01,
      ),
      padding: EdgeInsets.all(size.width * 0.04),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [primaryColor, primaryDarkColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size.width * 0.04),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.3),
            blurRadius: size.width * 0.037,
            offset: Offset(0, size.height * 0.01),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(size.width * 0.025),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(size.width * 0.03),
                ),
                child: Icon(
                  Icons.verified_rounded,
                  color: Colors.white,
                  size: size.width * 0.06,
                ),
              ),
              SizedBox(width: size.width * 0.03),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Active Subscription',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: size.width * 0.045,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'You have access to this course',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: size.width * 0.03,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: size.width * 0.03,
                  vertical: size.height * 0.007,
                ),
                decoration: BoxDecoration(
                  color: remainingDays > 7
                      ? Colors.green.withOpacity(0.3)
                      : Colors.orange.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(size.width * 0.05),
                ),
                child: Text(
                  '$remainingDays days left',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: size.width * 0.03,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: size.height * 0.02),
          Container(
            padding: EdgeInsets.all(size.width * 0.03),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(size.width * 0.03),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Start Date',
                        style: TextStyle(
                          color: Colors.white60,
                          fontSize: size.width * 0.027,
                        ),
                      ),
                      SizedBox(height: size.height * 0.005),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today_rounded,
                            color: Colors.white,
                            size: size.width * 0.035,
                          ),
                          SizedBox(width: size.width * 0.015),
                          Text(
                            purchase.formattedStartDate,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: size.width * 0.035,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 1,
                  height: size.height * 0.05,
                  color: Colors.white24,
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(left: size.width * 0.03),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'End Date',
                          style: TextStyle(
                            color: Colors.white60,
                            fontSize: size.width * 0.027,
                          ),
                        ),
                        SizedBox(height: size.height * 0.005),
                        Row(
                          children: [
                            Icon(
                              Icons.event_rounded,
                              color: Colors.white,
                              size: size.width * 0.035,
                            ),
                            SizedBox(width: size.width * 0.015),
                            Text(
                              purchase.formattedEndDate,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: size.width * 0.035,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: -0.2, end: 0);
  }

  Widget _buildErrorWidget() {
    final size = MediaQuery.of(context).size;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: size.width * 0.2,
            color: Colors.grey[400],
          ),
          SizedBox(height: size.height * 0.02),
          Text(
            _errorMessage ?? 'Something went wrong',
            style: TextStyle(
              fontSize: size.width * 0.04,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: size.height * 0.03),
          ElevatedButton.icon(
            onPressed: _loadCourseData,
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
    );
  }

  Widget _buildCourseInfo() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _courseDetail?.title ?? widget.courseTitle,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2C1F63),
            ),
          ),
          const SizedBox(height: 8),
          if (_courseDetail?.description.isNotEmpty ?? false)
            Text(
              _courseDetail!.description,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                height: 1.5,
              ),
            ),
          const SizedBox(height: 20),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms, delay: 100.ms);
  }

  Widget _buildCustomTextAndFilter(Size size) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: size.width * 0.05),
      child: Column(
        children: [
          // Custom Text
          if (_courseTests?.customText != null && _courseTests!.customText!.isNotEmpty)
            Container(
              width: double.infinity,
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
              child: Text(
                _courseTests!.customText!,
                style: TextStyle(
                  color: primaryColor,
                  fontSize: size.width * 0.04,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ).animate().fadeIn(duration: 400.ms, delay: 200.ms),

          if (_courseTests?.customText != null && _courseTests!.customText!.isNotEmpty)
            SizedBox(height: size.height * 0.02),

          // Filter Chips - All + Dynamic tabs (sorted by order, show only title)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Builder(
              builder: (context) {
                List<CourseTab> sortedTabs = [];
                if (_courseTests?.tabsForCourse != null) {
                  sortedTabs = List<CourseTab>.from(_courseTests!.tabsForCourse);
                  sortedTabs.sort((a, b) => a.order.compareTo(b.order));
                }
                
                return Row(
                  children: [
                    _buildFilterChip('all', 'All', Icons.list_alt_rounded, size),
                    ...sortedTabs.map((tab) => Padding(
                      padding: EdgeInsets.only(left: size.width * 0.025),
                      child: _buildFilterChip(tab.title, tab.title, Icons.label_outline_rounded, size),
                    )),
                  ],
                );
              },
            ),
          ).animate().fadeIn(duration: 400.ms, delay: 300.ms),

          SizedBox(height: size.height * 0.025),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String filter, String label, IconData icon, Size size) {
    final isSelected = _selectedFilter == filter;

    return GestureDetector(
      onTap: () => _setFilter(filter),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(
          horizontal: size.width * 0.04,
          vertical: size.height * 0.012,
        ),
        decoration: BoxDecoration(
          color: isSelected ? primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(size.width * 0.03),
          border: Border.all(
            color: isSelected ? primaryColor : Colors.grey[200]!,
          ),
          boxShadow: isSelected
              ? [
            BoxShadow(
              color: primaryColor.withOpacity(0.3),
              blurRadius: size.width * 0.025,
              offset: Offset(0, size.height * 0.005),
            ),
          ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: size.width * 0.045,
              color: isSelected ? Colors.white : Colors.grey[600],
            ),
            SizedBox(width: size.width * 0.015),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.grey[700],
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                fontSize: size.width * 0.032,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTestsSection(Size size) {
    if (_courseTests == null || _courseTests!.tests.isEmpty) {
      return _buildEmptyTestsState();
    }

    if (_filteredTests.isEmpty) {
      return _buildNoResultsState();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.quiz_rounded,
                color: primaryColor,
                size: size.width * 0.06,
              ),
              SizedBox(width: size.width * 0.02),
              Text(
                'Test Papers',
                style: TextStyle(
                  fontSize: size.width * 0.05,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
              ),
              const Spacer(),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: size.width * 0.025,
                  vertical: size.height * 0.005,
                ),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(size.width * 0.03),
                ),
                child: Text(
                  '${_filteredTests.length} Test${_filteredTests.length != 1 ? 's' : ''}',
                  style: TextStyle(
                    color: primaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: size.width * 0.03,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: size.height * 0.02),

          // Test cards - Use filtered tests
          ...List.generate(_filteredTests.length, (index) {
            final test = _filteredTests[index];
            return _buildTestCard(test, index).animate()
                .fadeIn(duration: 400.ms, delay: Duration(milliseconds: 100 + (index * 50)))
                .slideX(begin: 0.1, end: 0);
          }),
        ],
      ),
    );
  }

  Widget _buildEmptyTestsState() {
    final size = MediaQuery.of(context).size;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: size.width * 0.05),
      child: Container(
        padding: EdgeInsets.all(size.width * 0.1),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(size.width * 0.05),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withOpacity(0.08),
              blurRadius: size.width * 0.037,
              offset: Offset(0, size.height * 0.006),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(size.width * 0.05),
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.quiz_outlined,
                size: size.width * 0.15,
                color: primaryColor,
              ),
            ),
            SizedBox(height: size.height * 0.03),
            Text(
              'No Test Papers Available',
              style: TextStyle(
                fontSize: size.width * 0.045,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),
            SizedBox(height: size.height * 0.01),
            Text(
              'No test papers have been added to this course yet.\nPlease check back later.',
              style: TextStyle(
                fontSize: size.width * 0.035,
                color: Colors.grey[600],
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: size.height * 0.03),
            ElevatedButton.icon(
              onPressed: _loadCourseData,
              icon: Icon(
                Icons.refresh_rounded,
                size: size.width * 0.05,
              ),
              label: Text(
                'Refresh',
                style: TextStyle(fontSize: size.width * 0.038),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(
                  horizontal: size.width * 0.06,
                  vertical: size.height * 0.015,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(size.width * 0.03),
                ),
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 500.ms).scale(begin: const Offset(0.95, 0.95));
  }

  Widget _buildNoResultsState() {
    final size = MediaQuery.of(context).size;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: size.width * 0.05),
      child: Container(
        padding: EdgeInsets.all(size.width * 0.075),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(size.width * 0.05),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withOpacity(0.08),
              blurRadius: size.width * 0.037,
              offset: Offset(0, size.height * 0.006),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(
              Icons.search_off_rounded,
              size: size.width * 0.15,
              color: Colors.grey[400],
            ),
            SizedBox(height: size.height * 0.02),
            Text(
              'No Results Found',
              style: TextStyle(
                fontSize: size.width * 0.04,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),
            SizedBox(height: size.height * 0.01),
            Text(
              _selectedFilter == 'all'
                  ? 'No test papers available'
                  : 'No test papers found for this category',
              style: TextStyle(
                fontSize: size.width * 0.032,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: size.height * 0.02),
            TextButton(
              onPressed: () {
                _setFilter('all');
              },
              child: Text(
                'Clear Filters',
                style: TextStyle(
                  color: primaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: size.width * 0.038,
                ),
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildTestCard(Test test, int index) {
    final size = MediaQuery.of(context).size;
    final bool canAccess = test.hasAccess || test.isFree;

    return GestureDetector(
      onTap: () {
        if (canAccess) {
          _startTest(test);
        } else {
          _showSubscriptionBottomSheet();
        }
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
            // Test number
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
                  colors: canAccess
                      ? [primaryColor, primaryDarkColor]
                      : [Colors.grey[400]!, Colors.grey[500]!],
                ),
                borderRadius: BorderRadius.circular(size.width * 0.035),
              ),
              child: Center(
                child: Text(
                  '${index + 1}',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: size.width * 0.045,
                  ),
                ),
              ),
            ),
            SizedBox(width: size.width * 0.035),

            // Test info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          test.title,
                          style: TextStyle(
                            fontSize: size.width * 0.04,
                            fontWeight: FontWeight.w600,
                            color: primaryColor,
                          ),
                        ),
                      ),
                      if (test.isFree)
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: size.width * 0.02,
                            vertical: size.height * 0.004,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(size.width * 0.02),
                          ),
                          child: Text(
                            'Free',
                            style: TextStyle(
                              color: Colors.green,
                              fontSize: size.width * 0.027,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        )
                      else
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: size.width * 0.02,
                            vertical: size.height * 0.004,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(size.width * 0.02),
                          ),
                          child: Text(
                            'Paid',
                            style: TextStyle(
                              color: Colors.orange,
                              fontSize: size.width * 0.027,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: size.height * 0.007),
                  Row(
                    children: [
                      if (test.totalQuestions > 0) ...[
                        Icon(
                          Icons.help_outline,
                          size: size.width * 0.035,
                          color: Colors.grey[500],
                        ),
                        SizedBox(width: size.width * 0.01),
                        Text(
                          '${test.totalQuestions} Question${test.totalQuestions != 1 ? 's' : ''}',
                          style: TextStyle(
                            fontSize: size.width * 0.03,
                            color: Colors.grey[500],
                          ),
                        ),
                        SizedBox(width: size.width * 0.03),
                      ],
                      if (test.duration > 0) ...[
                        Icon(
                          Icons.timer_outlined,
                          size: size.width * 0.035,
                          color: Colors.grey[500],
                        ),
                        SizedBox(width: size.width * 0.01),
                        Text(
                          '${test.duration} Minute${test.duration != 1 ? 's' : ''}',
                          style: TextStyle(
                            fontSize: size.width * 0.03,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),

            // Lock/Play icon
            Container(
              padding: EdgeInsets.all(size.width * 0.025),
              decoration: BoxDecoration(
                color: canAccess
                    ? primaryColor.withOpacity(0.1)
                    : Colors.grey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(size.width * 0.03),
              ),
              child: Icon(
                canAccess ? Icons.play_arrow_rounded : Icons.lock_rounded,
                color: canAccess ? primaryColor : Colors.grey,
                size: size.width * 0.06,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomButton(Size size) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        size.width * 0.05,
        size.height * 0.02,
        size.width * 0.05,
        MediaQuery.of(context).padding.bottom + size.height * 0.02,
      ),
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
      child: ElevatedButton(
        onPressed: _showSubscriptionBottomSheet,
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(vertical: size.height * 0.02),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(size.width * 0.04),
          ),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.lock_open_rounded,
              size: size.width * 0.055,
            ),
            SizedBox(width: size.width * 0.025),
            Text(
              'Unlock Test Series',
              style: TextStyle(
                fontSize: size.width * 0.045,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.2, end: 0);
  }

  void _showSubscriptionBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _SubscriptionBottomSheet(
        courseId: widget.courseId,
        courseTitle: _courseDetail?.title ?? widget.courseTitle,
        subscriptionOptions: _courseAccess?.subscriptionOptions ?? [],
        availableCoupons: _courseAccess?.availableCoupons ?? [],
        onPurchase: _processPurchase,
      ),
    );
  }

  Future<void> _processPurchase(SubscriptionOption option, String? couponCode, double finalAmount) async {
    setState(() {
      _isProcessingPayment = true;
      _selectedOption = option;
      _appliedCouponCode = couponCode;
      _finalAmount = finalAmount;
    });

    final result = await _courseService.createOrder(
      widget.courseId,
      option.id,
      couponCode,
    );

    if (!mounted) return;

    if (result['success']) {
      final orderPayload = result['data'] as OrderPayload;

      if (orderPayload.activated) {
        // Coupon covered full price, already activated
        setState(() {
          _isProcessingPayment = false;
        });
        _showSnackBar('Course unlocked successfully!', isError: false);
        await _refreshAccess();
      } else {
        // Open Razorpay
        _openRazorpay(orderPayload, option.id, couponCode);
      }
    } else {
      setState(() {
        _isProcessingPayment = false;
      });
      _showSnackBar(result['message']);
    }
  }

  void _openRazorpay(OrderPayload order, String optionId, String? couponCode) {
    // Store for verify call
    _selectedOptionId = optionId;
    _appliedCouponCode = couponCode;
    _currentOrderId = order.orderId;

    var options = {
      'key': ApiConstants.razorpayKey,
      'amount': order.amount * 100, // Amount in paise
      'order_id': order.orderId,
      'name': 'OJAS TEST',
      'description': _courseDetail?.title ?? 'Course Subscription',
      'prefill': {
        'email': prefs.getString(ApiConstants.userEmailKey) ?? '',
        'contact': prefs.getString('user_phone') ?? '',
      },
      'theme': {
        'color': '#6366F1',
      },
      'modal': {
        'confirm_close': true,
        'animation': true,
      },
      'retry': {
        'enabled': true,
        'max_count': 3,
      },
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      setState(() {
        _isProcessingPayment = false;
      });
      _showSnackBar('Error opening payment: $e', isError: true);
    }
  }

  void _startTest(Test test) async {
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        final size = MediaQuery.of(context).size;
        return Center(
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
                  'Loading test...',
                  style: TextStyle(
                    fontSize: size.width * 0.04,
                    fontWeight: FontWeight.w600,
                    color: primaryColor,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    final attemptService = AttemptService();
    final result = await attemptService.startAttempt(test.testId);

    if (mounted) {
      Navigator.pop(context); // Close loading dialog

      if (result['success']) {
        final attemptData = result['data'] as AttemptData;
        // Show test details dialog
        _showTestDetailsDialog(attemptData);
      } else {
        _showSnackBar(result['message']);
      }
    }
  }

  void _showTestDetailsDialog(AttemptData attemptData) {
    final size = MediaQuery.of(context).size;
    final test = attemptData.test;
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(size.width * 0.05),
          ),
          title: Row(
            children: [
              Container(
                padding: EdgeInsets.all(size.width * 0.03),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [primaryColor, primaryDarkColor],
                  ),
                  borderRadius: BorderRadius.circular(size.width * 0.03),
                ),
                child: Icon(
                  Icons.quiz_rounded,
                  color: Colors.white,
                  size: size.width * 0.06,
                ),
              ),
              SizedBox(width: size.width * 0.03),
              Expanded(
                child: Text(
                  'Test Details',
                  style: TextStyle(
                    fontSize: size.width * 0.05,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Test Title
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(size.width * 0.04),
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(size.width * 0.03),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        test.title,
                        style: TextStyle(
                          fontSize: size.width * 0.045,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                      if (test.description.isNotEmpty) ...[
                        SizedBox(height: size.height * 0.01),
                        Text(
                          test.description,
                          style: TextStyle(
                            fontSize: size.width * 0.035,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                SizedBox(height: size.height * 0.02),
                
                // Test Information
                _buildTestInfoRow(
                  Icons.help_outline,
                  'Total Questions',
                  '${attemptData.totalQuestions}',
                  size,
                ),
                SizedBox(height: size.height * 0.015),
                _buildTestInfoRow(
                  Icons.timer_outlined,
                  'Duration',
                  '${test.durationMinutes} Minutes',
                  size,
                ),
                SizedBox(height: size.height * 0.015),
                _buildTestInfoRow(
                  Icons.access_time,
                  'Time Limit',
                  '${test.durationMinutes} Minutes',
                  size,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: TextStyle(
                  fontSize: size.width * 0.038,
                  color: Colors.grey[600],
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => QuizScreen(attemptData: attemptData),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(size.width * 0.03),
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: size.width * 0.06,
                  vertical: size.height * 0.012,
                ),
              ),
              child: Text(
                'Start Test',
                style: TextStyle(
                  fontSize: size.width * 0.038,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTestInfoRow(IconData icon, String label, String value, Size size) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(size.width * 0.025),
          decoration: BoxDecoration(
            color: primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(size.width * 0.025),
          ),
          child: Icon(
            icon,
            color: primaryColor,
            size: size.width * 0.045,
          ),
        ),
        SizedBox(width: size.width * 0.03),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: size.width * 0.037,
              color: Colors.grey[600],
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: size.width * 0.037,
            fontWeight: FontWeight.bold,
            color: primaryColor,
          ),
        ),
      ],
    );
  }

  Widget _buildSliverAppBar(Size size) {
    return SliverAppBar(
      backgroundColor: const Color(0xFFF8F9FF),
      elevation: 0,
      pinned: true,
      expandedHeight: size.height * 0.28,
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.parallax,
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Course Banner Image
            if (_courseDetail?.bannerUrl != null)
              Image.network(
                _courseDetail!.bannerUrl!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => _buildBannerPlaceholder(),
              )
            else
              _buildBannerPlaceholder(),

            // Gradient overlay for better text readability
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.0),
                    Colors.black.withOpacity(0.5),
                  ],
                ),
              ),
            ),

            // Course Title and Details
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _courseDetail?.title ?? widget.courseTitle,
                    style: TextStyle(
                      fontSize: size.width * 0.06,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  if (_courseDetail?.description.isNotEmpty ?? false)
                    Text(
                      _courseDetail!.description,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white.withOpacity(0.8),
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),

            // Access badge
            if (_courseAccess != null)
              Positioned(
                top: MediaQuery.of(context).padding.top + size.height * 0.015,
                right: size.width * 0.03,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: size.width * 0.03,
                    vertical: size.height * 0.007,
                  ),
                  decoration: BoxDecoration(
                    color: _courseAccess!.hasAccess ? Colors.green : Colors.orange,
                    borderRadius: BorderRadius.circular(size.width * 0.05),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _courseAccess!.hasAccess ? Icons.lock_open : Icons.lock,
                        color: Colors.white,
                        size: size.width * 0.04,
                      ),
                      SizedBox(width: size.width * 0.01),
                      Text(
                        _courseAccess!.hasAccess ? 'Unlock' : 'Lock',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: size.width * 0.03,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBannerPlaceholder() {
    final size = MediaQuery.of(context).size;
    return Container(
      color: primaryColor,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.school_rounded,
              color: Colors.white,
              size: size.width * 0.15,
            ),
            SizedBox(height: size.height * 0.01),
            Text(
              _courseDetail?.title ?? widget.courseTitle,
              style: TextStyle(
                color: Colors.white,
                fontSize: size.width * 0.045,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// Subscription Bottom Sheet Widget (unchanged)
class _SubscriptionBottomSheet extends StatefulWidget {
  final String courseId;
  final String courseTitle;
  final List<SubscriptionOption> subscriptionOptions;
  final List<Coupon> availableCoupons;
  final Function(SubscriptionOption, String?, double) onPurchase;

  const _SubscriptionBottomSheet({
    required this.courseId,
    required this.courseTitle,
    required this.subscriptionOptions,
    required this.availableCoupons,
    required this.onPurchase,
  });

  @override
  State<_SubscriptionBottomSheet> createState() => _SubscriptionBottomSheetState();
}

class _SubscriptionBottomSheetState extends State<_SubscriptionBottomSheet> {
  static const Color primaryColor = Color(0xFF003762);
  static const Color primaryDarkColor = Color(0xFF002540);
  
  final CourseService _courseService = CourseService();
  final TextEditingController _couponController = TextEditingController();

  SubscriptionOption? _selectedOption;
  String? _appliedCouponCode;
  double _discountAmount = 0;
  double _finalAmount = 0;
  bool _isValidatingCoupon = false;
  String? _couponError;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    if (widget.subscriptionOptions.isNotEmpty) {
      // Prefer 12-month option if available, otherwise use first option
      final twelveMonthOption = widget.subscriptionOptions.firstWhere(
        (option) => option.months == 12,
        orElse: () => widget.subscriptionOptions.first,
      );
      _selectedOption = twelveMonthOption;
      _finalAmount = _selectedOption!.price;
    }
  }

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  void _selectOption(SubscriptionOption option) {
    setState(() {
      _selectedOption = option;
      _appliedCouponCode = null;
      _discountAmount = 0;
      _finalAmount = option.price;
      _couponController.clear();
      _couponError = null;
    });
  }

  void _applyCoupon(String code) async {
    if (_selectedOption == null || code.isEmpty) return;

    setState(() {
      _isValidatingCoupon = true;
      _couponError = null;
    });

    final result = await _courseService.validateCoupon(
      code,
      widget.courseId,
      _selectedOption!.price,
    );

    if (mounted) {
      setState(() {
        _isValidatingCoupon = false;
        if (result['success']) {
          final validation = result['data'] as CouponValidation;
          _appliedCouponCode = code;
          _discountAmount = validation.discountAmount;
          _finalAmount = validation.finalAmount;
        } else {
          _couponError = result['message'];
          _appliedCouponCode = null;
          _discountAmount = 0;
          _finalAmount = _selectedOption!.price;
        }
      });
    }
  }

  void _removeCoupon() {
    setState(() {
      _appliedCouponCode = null;
      _discountAmount = 0;
      _finalAmount = _selectedOption!.price;
      _couponController.clear();
      _couponError = null;
    });
  }

  void _processPurchase() {
    if (_selectedOption == null || _isProcessing) return;

    setState(() {
      _isProcessing = true;
    });

    Navigator.pop(context);
    widget.onPurchase(_selectedOption!, _appliedCouponCode, _finalAmount);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Container(
      constraints: BoxConstraints(maxHeight: size.height * 0.85),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            margin: EdgeInsets.only(top: size.height * 0.015),
            width: size.width * 0.1,
            height: size.height * 0.005,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(size.width * 0.005),
            ),
          ),

          // Header
          Padding(
            padding: EdgeInsets.all(size.width * 0.05),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(size.width * 0.03),
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(size.width * 0.035),
                  ),
                  child: Icon(
                    Icons.card_membership_rounded,
                    color: primaryColor,
                    size: size.width * 0.07,
                  ),
                ),
                SizedBox(width: size.width * 0.035),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Choose Subscription Plan',
                        style: TextStyle(
                          fontSize: size.width * 0.045,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                      SizedBox(height: size.height * 0.005),
                      Text(
                        widget.courseTitle,
                        style: TextStyle(
                          fontSize: size.width * 0.032,
                          color: Colors.grey[600],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: EdgeInsets.all(size.width * 0.02),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(size.width * 0.025),
                    ),
                    child: Icon(
                      Icons.close,
                      size: size.width * 0.05,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: size.width * 0.05),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Subscription Options
                  ...widget.subscriptionOptions.map((option) => _buildOptionCard(option)),

                  const SizedBox(height: 24),

                  // Coupon Section - Only show when coupons are available
                  if (widget.availableCoupons.isNotEmpty) ...[
                    Text(
                      'Coupon Code',
                      style: TextStyle(
                        fontSize: size.width * 0.04,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                    SizedBox(height: size.height * 0.015),

                    // Coupon Input
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(size.width * 0.035),
                        border: Border.all(
                          color: _couponError != null ? Colors.red : Colors.grey[200]!,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _couponController,
                              enabled: _appliedCouponCode == null,
                              decoration: InputDecoration(
                                hintText: 'Enter coupon code',
                                hintStyle: TextStyle(
                                  color: Colors.grey[400],
                                  fontSize: size.width * 0.035,
                                ),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: size.width * 0.04,
                                  vertical: size.height * 0.017,
                                ),
                              ),
                              textCapitalization: TextCapitalization.characters,
                            ),
                          ),
                          if (_appliedCouponCode != null)
                            GestureDetector(
                              onTap: _removeCoupon,
                              child: Container(
                                margin: EdgeInsets.only(right: size.width * 0.02),
                                padding: EdgeInsets.all(size.width * 0.02),
                                decoration: BoxDecoration(
                                  color: Colors.red.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(size.width * 0.02),
                                ),
                                child: Icon(
                                  Icons.close,
                                  size: size.width * 0.045,
                                  color: Colors.red,
                                ),
                              ),
                            )
                          else
                            GestureDetector(
                              onTap: () => _applyCoupon(_couponController.text),
                              child: Container(
                                margin: EdgeInsets.only(right: size.width * 0.02),
                                padding: EdgeInsets.symmetric(
                                  horizontal: size.width * 0.04,
                                  vertical: size.height * 0.012,
                                ),
                                decoration: BoxDecoration(
                                  color: primaryColor,
                                  borderRadius: BorderRadius.circular(size.width * 0.025),
                                ),
                                child: _isValidatingCoupon
                                    ? SizedBox(
                                  width: size.width * 0.045,
                                  height: size.width * 0.045,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                                    : Text(
                                  'Apply',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: size.width * 0.032,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    if (_couponError != null)
                      Padding(
                        padding: EdgeInsets.only(top: size.height * 0.01),
                        child: Text(
                          _couponError!,
                          style: TextStyle(
                            color: Colors.red,
                            fontSize: size.width * 0.03,
                          ),
                        ),
                      ),
                  ],

                  // Applied coupon success
                  if (_appliedCouponCode != null)
                    Container(
                      margin: EdgeInsets.only(top: size.height * 0.015),
                      padding: EdgeInsets.all(size.width * 0.03),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(size.width * 0.03),
                        border: Border.all(color: Colors.green.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle,
                            color: Colors.green,
                            size: size.width * 0.05,
                          ),
                          SizedBox(width: size.width * 0.025),
                          Expanded(
                            child: Text(
                              'Coupon "$_appliedCouponCode" applied! ₹${_discountAmount.toInt()} discount',
                              style: TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.w600,
                                fontSize: size.width * 0.032,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // AvailableCoupons
                  if (widget.availableCoupons.isNotEmpty && _appliedCouponCode == null) ...[
                    SizedBox(height: size.height * 0.025),
                    Text(
                      'Available Coupons',
                      style: TextStyle(
                        fontSize: size.width * 0.035,
                        fontWeight: FontWeight.w600,
                        color: primaryColor,
                      ),
                    ),
                    SizedBox(height: size.height * 0.012),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: widget.availableCoupons.map((coupon) => _buildCouponChip(coupon)).toList(),
                      ),
                    ),
                  ],

                  SizedBox(height: size.height * 0.03),

                  // Price Summary
                  if (_selectedOption != null) _buildPriceSummary(size),

                  SizedBox(height: size.height * 0.03),
                ],
              ),
            ),
          ),

          // Purchase Button
          Container(
            padding: EdgeInsets.fromLTRB(
              size.width * 0.05,
              size.height * 0.02,
              size.width * 0.05,
              MediaQuery.of(context).padding.bottom + size.height * 0.02,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed: _selectedOption != null ? _processPurchase : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.grey[300],
                padding: EdgeInsets.symmetric(vertical: size.height * 0.02),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(size.width * 0.04),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.payment_rounded,
                    size: size.width * 0.055,
                  ),
                  SizedBox(width: size.width * 0.025),
                  Text(
                    _finalAmount > 0
                        ? 'Pay ₹${_finalAmount.toInt()}'
                        : 'Activate Free',
                    style: TextStyle(
                      fontSize: size.width * 0.042,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionCard(SubscriptionOption option) {
    final size = MediaQuery.of(context).size;
    final isSelected = _selectedOption?.id == option.id;

    return GestureDetector(
      onTap: () => _selectOption(option),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: EdgeInsets.only(bottom: size.height * 0.015),
        padding: EdgeInsets.all(size.width * 0.04),
        decoration: BoxDecoration(
          color: isSelected ? primaryColor.withOpacity(0.05) : Colors.white,
          borderRadius: BorderRadius.circular(size.width * 0.04),
          border: Border.all(
            color: isSelected ? primaryColor : Colors.grey[200]!,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
            BoxShadow(
              color: primaryColor.withOpacity(0.15),
              blurRadius: size.width * 0.037,
              offset: Offset(0, size.height * 0.006),
            ),
          ]
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: size.width * 0.06,
              height: size.width * 0.06,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? primaryColor : Colors.grey[400]!,
                  width: 2,
                ),
                color: isSelected ? primaryColor : Colors.transparent,
              ),
              child: isSelected
                  ? Icon(
                      Icons.check,
                      size: size.width * 0.04,
                      color: Colors.white,
                    )
                  : null,
            ),
            SizedBox(width: size.width * 0.035),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${option.months} Month${option.months != 1 ? 's' : ''}',
                    style: TextStyle(
                      fontSize: size.width * 0.042,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? primaryColor : primaryColor,
                    ),
                  ),
                  SizedBox(height: size.height * 0.005),
                  Text(
                    'Unlimited Access',
                    style: TextStyle(
                      fontSize: size.width * 0.03,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),
            Text(
              option.priceDisplay,
              style: TextStyle(
                fontSize: size.width * 0.05,
                fontWeight: FontWeight.bold,
                color: isSelected ? primaryColor : primaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCouponChip(Coupon coupon) {
    final size = MediaQuery.of(context).size;
    return GestureDetector(
      onTap: () {
        _couponController.text = coupon.code;
        _applyCoupon(coupon.code);
      },
      child: Container(
        margin: EdgeInsets.only(right: size.width * 0.025),
        padding: EdgeInsets.symmetric(
          horizontal: size.width * 0.035,
          vertical: size.height * 0.012,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              primaryColor.withOpacity(0.1),
              primaryDarkColor.withOpacity(0.1),
            ],
          ),
          borderRadius: BorderRadius.circular(size.width * 0.025),
          border: Border.all(
            color: primaryColor.withOpacity(0.3),
            style: BorderStyle.solid,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.local_offer_rounded,
              size: size.width * 0.04,
              color: primaryColor,
            ),
            SizedBox(width: size.width * 0.015),
            Text(
              coupon.code,
              style: TextStyle(
                color: primaryColor,
                fontWeight: FontWeight.bold,
                fontSize: size.width * 0.032,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceSummary(Size size) {
    return Container(
      padding: EdgeInsets.all(size.width * 0.04),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(size.width * 0.035),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Plan Price',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: size.width * 0.035,
                ),
              ),
              Text(
                '₹${_selectedOption!.price.toInt()}',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: size.width * 0.035,
                ),
              ),
            ],
          ),
          if (_discountAmount > 0) ...[
            SizedBox(height: size.height * 0.01),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Discount',
                  style: TextStyle(
                    color: Colors.green[600],
                    fontSize: size.width * 0.035,
                  ),
                ),
                Text(
                  '-₹${_discountAmount.toInt()}',
                  style: TextStyle(
                    color: Colors.green[600],
                    fontWeight: FontWeight.w600,
                    fontSize: size.width * 0.035,
                  ),
                ),
              ],
            ),
          ],
          Divider(height: size.height * 0.03),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Payment',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: size.width * 0.04,
                  color: primaryColor,
                ),
              ),
              Text(
                '₹${_finalAmount.toInt()}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: size.width * 0.05,
                  color: primaryColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
