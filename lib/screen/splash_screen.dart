import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/auth_service.dart';
import 'home_screen.dart';
import 'auth/email_entry_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  static const Color primaryColor = Color(0xFF003762);
  static const Color primaryDarkColor = Color(0xFF002540);
  
  late AnimationController _pulseController;
  late AnimationController _rotateController;
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _rotateController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    _checkLoginAndNavigate();
  }

  Future<void> _checkLoginAndNavigate() async {
    await Future.delayed(const Duration(seconds: 4));

    if (!mounted) return;

    // Now isLoggedIn() is synchronous - no await needed
    final isLoggedIn = _authService.isLoggedIn();

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
        isLoggedIn ? const HomeScreen() : const EmailEntryScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.1),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              )),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 800),
      ),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _rotateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [primaryColor, primaryDarkColor],
          ),
        ),
        child: Stack(
          children: [
            // Animated background circles
            ...List.generate(5, (index) {
              return Positioned(
                left: (index * size.width * 0.2) - size.width * 0.1,
                top: (index * size.height * 0.15) + size.height * 0.06,
                child: AnimatedBuilder(
                  animation: _rotateController,
                  builder: (context, child) {
                    return Transform.rotate(
                      angle: _rotateController.value * 2 * 3.14159,
                      child: Container(
                        width: size.width * 0.375 + (index * size.width * 0.075),
                        height: size.width * 0.375 + (index * size.width * 0.075),
                        constraints: BoxConstraints(
                          minWidth: 100,
                          maxWidth: 250,
                          minHeight: 100,
                          maxHeight: 250,
                        ),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withOpacity(0.1),
                            width: 2,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            }),

            // Main content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo container with pulse animation
                  AnimatedBuilder(
                    animation: _pulseController,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: 1.0 + (_pulseController.value * 0.1),
                        child: Container(
                          width: size.width * 0.4,
                          height: size.width * 0.4,
                          constraints: BoxConstraints(
                            minWidth: 120,
                            maxWidth: 200,
                            minHeight: 120,
                            maxHeight: 200,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: size.width * 0.075,
                                spreadRadius: size.width * 0.012,
                              ),
                              BoxShadow(
                                color: primaryColor.withOpacity(0.5),
                                blurRadius: size.width * 0.15,
                                spreadRadius: size.width * 0.025,
                              ),
                            ],
                          ),
                          child: Center(
                            child: ClipOval(
                              child: Image.asset(
                                'assets/images/Logo.png',
                                width: size.width * 0.3,
                                height: size.width * 0.3,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    width: size.width * 0.35,
                                    height: size.width * 0.35,
                                    constraints: BoxConstraints(
                                      minWidth: 100,
                                      maxWidth: 180,
                                      minHeight: 100,
                                      maxHeight: 180,
                                    ),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.school_rounded,
                                          size: size.width * 0.12,
                                          color: primaryColor,
                                        ),
                                        SizedBox(height: size.height * 0.01),
                                        Text(
                                          'OT',
                                          style: TextStyle(
                                            fontSize: size.width * 0.06,
                                            fontWeight: FontWeight.bold,
                                            color: primaryColor,
                                            letterSpacing: 2,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  SizedBox(height: size.height * 0.05),

                  // App name with animation
                  Text(
                    'OJAS TEST',
                    style: TextStyle(
                      fontSize: size.width * 0.08,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: size.width * 0.01,
                      shadows: [
                        Shadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: size.width * 0.025,
                          offset: Offset(0, size.height * 0.005),
                        ),
                      ],
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 800.ms, delay: 500.ms)
                      .slideY(begin: 0.3, end: 0, curve: Curves.easeOutBack),

                  SizedBox(height: size.height * 0.02),

                  // Gujarati tagline
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: size.width * 0.1),
                    child: Text(
                      'ગુજરાતની તમામ પરીક્ષાઓ માટે ટેસ્ટ Series',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: size.width * 0.042,
                        color: Colors.white.withOpacity(0.9),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 800.ms, delay: 1000.ms)
                      .slideY(begin: 0.3, end: 0),

                  SizedBox(height: size.height * 0.075),

                  // Loading indicator
                  SizedBox(
                    width: size.width * 0.5,
                    child: Column(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(size.width * 0.025),
                          child: LinearProgressIndicator(
                            backgroundColor: Colors.white.withOpacity(0.2),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                            minHeight: size.height * 0.007,
                          ),
                        ),
                        SizedBox(height: size.height * 0.02),
                        Text(
                          'લોડ થઈ રહ્યું છે...',
                          style: TextStyle(
                            fontSize: size.width * 0.035,
                            color: Colors.white.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 600.ms, delay: 1800.ms),
                ],
              ),
            ),

            // Bottom branding
            Positioned(
              bottom: size.height * 0.05,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  Text(
                    'Powered by',
                    style: TextStyle(
                      fontSize: size.width * 0.03,
                      color: Colors.white.withOpacity(0.5),
                    ),
                  ),
                  SizedBox(height: size.height * 0.005),
                  Text(
                    'OJAS TEST',
                    style: TextStyle(
                      fontSize: size.width * 0.04,
                      color: Colors.white.withOpacity(0.8),
                      fontWeight: FontWeight.w600,
                      letterSpacing: size.width * 0.005,
                    ),
                  ),
                ],
              )
                  .animate()
                  .fadeIn(duration: 800.ms, delay: 2200.ms),
            ),
          ],
        ),
      ),
    );
  }
}
