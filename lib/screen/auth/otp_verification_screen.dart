import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../services/auth_service.dart';
import '../home_screen.dart';
import 'email_entry_screen.dart';

class OtpVerificationScreen extends StatefulWidget {
  final String userId;
  final String email;

  const OtpVerificationScreen({
    super.key,
    required this.userId,
    required this.email,
  });

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen>
    with SingleTickerProviderStateMixin {
  static const Color primaryColor = Color(0xFF003762);
  static const Color primaryDarkColor = Color(0xFF002540);
  
  final _otpController = TextEditingController();
  final _authService = AuthService();

  bool _isLoading = false;
  late AnimationController _shakeController;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
  }

  @override
  void dispose() {
    _otpController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  Future<void> _handleVerifyOtp() async {
    final otp = _otpController.text.trim();
    if (otp.length != 6) {
      _shakeController.forward().then((_) => _shakeController.reset());
      _showErrorSnackbar('Please enter 6-digit OTP');
      return;
    }

    setState(() => _isLoading = true);

    final result = await _authService.verifyOtp(widget.email, otp);

    setState(() => _isLoading = false);

    if (result['success']) {
      if (mounted) {
        _showSuccessSnackbar('Verification successful!');
        await Future.delayed(const Duration(milliseconds: 500));
        Navigator.pushAndRemoveUntil(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
            const HomeScreen(),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
              return FadeTransition(
                opacity: animation,
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.9, end: 1.0).animate(
                    CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutCubic,
                    ),
                  ),
                  child: child,
                ),
              );
            },
            transitionDuration: const Duration(milliseconds: 600),
          ),
              (route) => false,
        );
      }
    } else {
      // Check if this is the max device limit error
      if (result['currentDevice'] != null) {
        _showAnotherDeviceDialog(result['message'], result['currentDevice']);
      } else {
        _showErrorSnackbar(result['message']);
      }
    }
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red[600],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showSuccessSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.green[600],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showAnotherDeviceDialog(String message, Map<String, dynamic> currentDevice) {
    final size = MediaQuery.of(context).size;
    
    // Format login date
    String formatLoginDate(String? dateString) {
      if (dateString == null) return 'Unknown';
      try {
        final date = DateTime.parse(dateString);
        return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
      } catch (e) {
        return dateString;
      }
    }

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(size.width * 0.04),
        ),
        title: Row(
          children: [
            Container(
              padding: EdgeInsets.all(size.width * 0.025),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(size.width * 0.025),
              ),
              child: Icon(
                Icons.warning_amber_rounded,
                color: Colors.orange[700],
                size: size.width * 0.06,
              ),
            ),
            SizedBox(width: size.width * 0.03),
            Expanded(
              child: Text(
                'Maximum Device Limit',
                style: TextStyle(
                  fontSize: size.width * 0.045,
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
              Text(
                message,
                style: TextStyle(
                  fontSize: size.width * 0.038,
                  color: Colors.grey[700],
                ),
              ),
              SizedBox(height: size.height * 0.025),
              Container(
                padding: EdgeInsets.all(size.width * 0.04),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(size.width * 0.03),
                  border: Border.all(
                    color: primaryColor.withOpacity(0.2),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Current Active Device:',
                      style: TextStyle(
                        fontSize: size.width * 0.035,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                    SizedBox(height: size.height * 0.015),
                    _buildDeviceInfoRow(
                      Icons.computer_rounded,
                      'Device Type',
                      currentDevice['deviceType']?.toString() ?? 'Unknown',
                      size,
                    ),
                    SizedBox(height: size.height * 0.01),
                    _buildDeviceInfoRow(
                      Icons.language_rounded,
                      'Browser',
                      currentDevice['browser']?.toString() ?? 'Unknown',
                      size,
                    ),
                    SizedBox(height: size.height * 0.01),
                    _buildDeviceInfoRow(
                      Icons.router_rounded,
                      'IP Address',
                      currentDevice['ipAddress']?.toString() ?? 'Unknown',
                      size,
                    ),
                    SizedBox(height: size.height * 0.01),
                    _buildDeviceInfoRow(
                      Icons.access_time_rounded,
                      'Last Login',
                      formatLoginDate(currentDevice['loginAt']?.toString()),
                      size,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'OK',
              style: TextStyle(
                fontSize: size.width * 0.038,
                color: primaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeviceInfoRow(IconData icon, String label, String value, Size size) {
    return Row(
      children: [
        Icon(
          icon,
          size: size.width * 0.045,
          color: primaryColor,
        ),
        SizedBox(width: size.width * 0.025),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: size.width * 0.033,
              color: Colors.grey[600],
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: size.width * 0.033,
            fontWeight: FontWeight.w600,
            color: primaryColor,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) {
          // Handle system back button
          if (Navigator.canPop(context)) {
            Navigator.pop(context);
          } else {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const EmailEntryScreen(),
              ),
            );
          }
        }
      },
      child: Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              primaryColor,
              primaryDarkColor,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  SizedBox(height: size.height * 0.04),

                  // Back Button
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      onPressed: () {
                        if (Navigator.canPop(context)) {
                          Navigator.pop(context);
                        } else {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const EmailEntryScreen(),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.arrow_back_ios,
                          color: Colors.white),
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 400.ms),

                  SizedBox(height: size.height * 0.04),

                  // Icon
                  Container(
                    width: size.width * 0.28,
                    height: size.width * 0.28,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Icon(
                        Icons.mark_email_read_outlined,
                        size: size.width * 0.12,
                        color: primaryColor,
                      ),
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 600.ms)
                      .scale(begin: const Offset(0.5, 0.5)),

                  const SizedBox(height: 28),

                  Text(
                    'OTP Verification',
                    style: TextStyle(
                      fontSize: size.width * 0.07,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 600.ms, delay: 200.ms)
                      .slideY(begin: 0.3, end: 0),

                  const SizedBox(height: 12),

                  Text(
                    'We have sent a 6-digit OTP to ${widget.email}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: size.width * 0.038,
                      color: Colors.white.withOpacity(0.85),
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 600.ms, delay: 300.ms),

                  SizedBox(height: size.height * 0.05),

                  // OTP Input Field - Single input for easy copy-paste
                  AnimatedBuilder(
                    animation: _shakeController,
                    builder: (context, child) {
                      final offset = _shakeController.value < 0.5
                          ? _shakeController.value * 20
                          : (1 - _shakeController.value) * 20;
                      return Transform.translate(
                        offset: Offset(
                          offset *
                              ((_shakeController.value * 10).toInt().isEven
                                  ? 1
                                  : -1),
                          0,
                        ),
                        child: child,
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 30,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Text(
                            'Enter OTP',
                            style: TextStyle(
                              fontSize: size.width * 0.05,
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                            ),
                          ),

                          const SizedBox(height: 24),

                          // Single OTP Input Field
                          TextFormField(
                            controller: _otpController,
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            maxLength: 6,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            style: TextStyle(
                              fontSize: size.width * 0.07,
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                              letterSpacing: size.width * 0.02,
                            ),
                            decoration: InputDecoration(
                              counterText: '',
                              hintText: '000000',
                              hintStyle: TextStyle(
                                fontSize: size.width * 0.07,
                                color: Colors.grey[300],
                                letterSpacing: size.width * 0.02,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(
                                  color: Colors.grey.shade300,
                                  width: 2,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(
                                  color: _otpController.text.isEmpty
                                      ? Colors.grey.shade300
                                      : primaryColor,
                                  width: 2.5,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(
                                  color: primaryColor,
                                  width: 3,
                                ),
                              ),
                              filled: true,
                              fillColor: _otpController.text.isEmpty
                                  ? Colors.grey.shade50
                                  : primaryColor.withOpacity(0.05),
                              contentPadding: EdgeInsets.symmetric(
                                vertical: size.height * 0.02,
                                horizontal: size.width * 0.04,
                              ),
                            ),
                            onChanged: (value) {
                              setState(() {
                                // Rebuild to update border color
                              });
                            },
                            onFieldSubmitted: (value) {
                              if (value.length == 6) {
                                _handleVerifyOtp();
                              }
                            },
                          ),

                          const SizedBox(height: 28),

                          // Verify Button
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _handleVerifyOtp,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryColor,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                elevation: 4,
                                shadowColor:
                                primaryColor.withOpacity(0.5),
                              ),
                              child: _isLoading
                                  ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.5,
                                ),
                              )
                                  : Text(
                                'Verify',
                                style: TextStyle(
                                  fontSize: size.width * 0.045,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),

                          // Resend OTP
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Did not receive OTP? ',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: size.width * 0.035,
                                ),
                              ),
                              TextButton(
                                onPressed: _isLoading ? null : () async {
                                  setState(() => _isLoading = true);
                                  final result = await _authService.sendOtp(widget.email);
                                  setState(() => _isLoading = false);
                                  if (result['success']) {
                                    _showSuccessSnackbar('New OTP has been sent');
                                  } else {
                                    _showErrorSnackbar(result['message']);
                                  }
                                },
                                child: Text(
                                  'Resend',
                                  style: TextStyle(
                                    color: primaryColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: size.width * 0.038,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 600.ms, delay: 400.ms)
                      .slideY(begin: 0.2, end: 0),

                  SizedBox(height: size.height * 0.05),
                ],
              ),
            ),
          ),
        ),
      ),
      ),
    );
  }
}
