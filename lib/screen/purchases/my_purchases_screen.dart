import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../services/user_service.dart';
import '../course/course_detail_screen.dart';

class MyPurchasesScreen extends StatefulWidget {
  const MyPurchasesScreen({super.key});

  @override
  State<MyPurchasesScreen> createState() => _MyPurchasesScreenState();
}

class _MyPurchasesScreenState extends State<MyPurchasesScreen> {
  static const Color primaryColor = Color(0xFF003762);

  List<dynamic> _purchases = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPurchases();
  }

  Future<void> _loadPurchases() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final purchases = await UserService.getPurchases();
      setState(() {
        _purchases = purchases;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load data';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'My Purchases',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? _buildShimmer()
          : _error != null
          ? _buildError()
          : _buildPurchasesList(),
    );
  }

  Widget _buildShimmer() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 5,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          height: 140,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Container(
                width: 100,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    bottomLeft: Radius.circular(16),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(height: 20, width: 150, color: Colors.grey[300]),
                      const SizedBox(height: 8),
                      Container(height: 14, width: 100, color: Colors.grey[200]),
                      const Spacer(),
                      Container(height: 24, width: 80, color: Colors.grey[200]),
                    ],
                  ),
                ),
              ),
            ],
          ),
        )
            .animate(onPlay: (c) => c.repeat())
            .shimmer(duration: 1200.ms, color: Colors.grey[100]);
      },
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
          const SizedBox(height: 16),
          Text(
            _error!,
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _loadPurchases,
            icon: const Icon(Icons.refresh),
            label: const Text('Try Again'),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_bag_outlined, size: 80, color: Colors.grey[300])
              .animate()
              .fadeIn()
              .scale(),
          const SizedBox(height: 16),
          Text(
            'No Purchases',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'You haven\'t purchased any course yet',
            style: TextStyle(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildPurchasesList() {
    // Filter to show only active purchases
    final activePurchases = _purchases.where((purchase) {
      if (purchase is Map) {
        final status = purchase['status']?.toString() ?? 'pending';
        return status == 'active';
      }
      return false;
    }).toList();

    if (activePurchases.isEmpty) {
      return _buildEmpty();
    }

    return RefreshIndicator(
      onRefresh: _loadPurchases,
      color: primaryColor,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: activePurchases.length,
        itemBuilder: (context, index) {
          final purchase = activePurchases[index];
          if (purchase is Map) {
            return _buildPurchaseCard(Map<String, dynamic>.from(purchase), index);
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildPurchaseCard(Map<String, dynamic> purchase, int index) {
    // API returns flat structure: courseId, courseTitle directly in purchase
    final courseId = purchase['courseId']?.toString() ?? '';
    final courseTitle = purchase['courseTitle']?.toString() ?? 'Course';
    final status = purchase['status']?.toString() ?? 'pending';
    final isActive = status == 'active';
    final months = purchase['months'] ?? 0;
    final amount = purchase['amount'] ?? 0;
    final currency = purchase['currency'] ?? 'INR';
    final couponCode = purchase['couponCode'];
    final validityLeftDays = purchase['validityLeftDays'];

    final startAt = purchase['startAt'] != null ? DateTime.tryParse(purchase['startAt'].toString()) : null;
    final endAt = purchase['endAt'] != null ? DateTime.tryParse(purchase['endAt'].toString()) : null;
    
    // Calculate remaining days consistently (normalize to start of day)
    int? calculatedRemainingDays;
    if (endAt != null) {
      final now = DateTime.now();
      final endDate = DateTime(endAt.year, endAt.month, endAt.day);
      final nowDate = DateTime(now.year, now.month, now.day);
      calculatedRemainingDays = endDate.difference(nowDate).inDays;
    }
    // Use calculated value if available, otherwise fall back to API value
    final remainingDays = calculatedRemainingDays ?? validityLeftDays;

    return GestureDetector(
      onTap: () {
        if (courseId.isNotEmpty) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CourseDetailScreen(
                courseId: courseId,
                courseTitle: courseTitle,
              ),
            ),
          );
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(MediaQuery.of(context).size.width * 0.04),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: MediaQuery.of(context).size.width * 0.15,
                    height: MediaQuery.of(context).size.width * 0.15,
                    constraints: BoxConstraints(
                      minWidth: 50,
                      maxWidth: 60,
                      minHeight: 50,
                      maxHeight: 60,
                    ),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(
                        MediaQuery.of(context).size.width * 0.03,
                      ),
                    ),
                    child: Icon(
                      Icons.menu_book_rounded,
                      color: primaryColor,
                      size: MediaQuery.of(context).size.width * 0.07,
                    ),
                  ),
                  SizedBox(width: MediaQuery.of(context).size.width * 0.04),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          courseTitle,
                          style: TextStyle(
                            fontSize: MediaQuery.of(context).size.width * 0.04,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF1a1a2e),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: MediaQuery.of(context).size.height * 0.005),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                '$months Month${months != 1 ? 's' : ''} • $currency $amount',
                                style: TextStyle(
                                  fontSize: MediaQuery.of(context).size.width * 0.032,
                                  color: Colors.grey[600],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (couponCode != null) ...[
                              SizedBox(width: MediaQuery.of(context).size.width * 0.015),
                              Flexible(
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: MediaQuery.of(context).size.width * 0.015,
                                    vertical: MediaQuery.of(context).size.height * 0.003,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.green.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(
                                      MediaQuery.of(context).size.width * 0.01,
                                    ),
                                  ),
                                  child: Text(
                                    couponCode.toString(),
                                    style: TextStyle(
                                      fontSize: MediaQuery.of(context).size.width * 0.022,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green[700],
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: MediaQuery.of(context).size.width * 0.02),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: MediaQuery.of(context).size.width * 0.025,
                      vertical: MediaQuery.of(context).size.height * 0.008,
                    ),
                    decoration: BoxDecoration(
                      color: isActive ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(
                        MediaQuery.of(context).size.width * 0.05,
                      ),
                    ),
                    child: Text(
                      isActive ? 'Active' : 'Pending',
                      style: TextStyle(
                        fontSize: MediaQuery.of(context).size.width * 0.028,
                        fontWeight: FontWeight.bold,
                        color: isActive ? Colors.green[700] : Colors.orange[700],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (isActive && startAt != null && endAt != null)
              Container(
                padding: EdgeInsets.fromLTRB(
                  MediaQuery.of(context).size.width * 0.04,
                  0,
                  MediaQuery.of(context).size.width * 0.04,
                  MediaQuery.of(context).size.height * 0.02,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: _buildDateInfo(
                        'Start',
                        '${startAt.day}/${startAt.month}/${startAt.year}',
                        Icons.play_circle_outline,
                        Colors.blue,
                        MediaQuery.of(context).size,
                      ),
                    ),
                    Container(
                      height: MediaQuery.of(context).size.height * 0.04,
                      width: 1,
                      color: Colors.grey[200],
                      margin: EdgeInsets.symmetric(horizontal: MediaQuery.of(context).size.width * 0.01),
                    ),
                    Flexible(
                      child: _buildDateInfo(
                        'End',
                        '${endAt.day}/${endAt.month}/${endAt.year}',
                        Icons.event_outlined,
                        Colors.red,
                        MediaQuery.of(context).size,
                      ),
                    ),
                    Container(
                      height: MediaQuery.of(context).size.height * 0.04,
                      width: 1,
                      color: Colors.grey[200],
                      margin: EdgeInsets.symmetric(horizontal: MediaQuery.of(context).size.width * 0.01),
                    ),
                    Flexible(
                      child: _buildDateInfo(
                        'Remaining',
                        '${remainingDays ?? 0} Day${(remainingDays ?? 0) != 1 ? 's' : ''}',
                        Icons.timer_outlined,
                        (remainingDays ?? 0) > 30 ? Colors.green : Colors.orange,
                        MediaQuery.of(context).size,
                      ),
                    ),
                  ],
                ),
              ),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.arrow_forward_ios, size: 14, color: primaryColor),
                  const SizedBox(width: 8),
                  Text(
                    'View Course',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: primaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 400.ms, delay: Duration(milliseconds: index * 100))
        .slideX(begin: 0.1, end: 0);
  }

  Widget _buildDateInfo(String label, String value, IconData icon, Color color, Size size) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: size.width * 0.045, color: color),
        SizedBox(height: size.height * 0.005),
        Text(
          label,
          style: TextStyle(
            fontSize: size.width * 0.025,
            color: Colors.grey[500],
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: size.width * 0.03,
            fontWeight: FontWeight.bold,
            color: color,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
