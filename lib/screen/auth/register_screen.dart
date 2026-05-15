// import 'package:flutter/material.dart';
// import 'package:flutter_animate/flutter_animate.dart';
// import '../../services/auth_service.dart';
// import 'otp_verification_screen.dart';
// import 'login_screen.dart';
//
// class RegisterScreen extends StatefulWidget {
//   const RegisterScreen({super.key});
//
//   @override
//   State<RegisterScreen> createState() => _RegisterScreenState();
// }
//
// class _RegisterScreenState extends State<RegisterScreen>
//     with SingleTickerProviderStateMixin {
//   static const Color primaryColor = Color(0xFF003762);
//   static const Color primaryDarkColor = Color(0xFF002540);
//
//   final _formKey = GlobalKey<FormState>();
//   final _usernameController = TextEditingController();
//   final _emailController = TextEditingController();
//   final _passwordController = TextEditingController();
//   final _confirmPasswordController = TextEditingController();
//   final _authService = AuthService();
//
//   bool _isLoading = false;
//   bool _obscurePassword = true;
//   bool _obscureConfirmPassword = true;
//   late AnimationController _shakeController;
//
//   @override
//   void initState() {
//     super.initState();
//     _shakeController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 500),
//     );
//   }
//
//   @override
//   void dispose() {
//     _usernameController.dispose();
//     _emailController.dispose();
//     _passwordController.dispose();
//     _confirmPasswordController.dispose();
//     _shakeController.dispose();
//     super.dispose();
//   }
//
//   Future<void> _handleRegister() async {
//     if (!_formKey.currentState!.validate()) {
//       _shakeController.forward().then((_) => _shakeController.reset());
//       return;
//     }
//
//     setState(() => _isLoading = true);
//
//     final result = await _authService.register(
//       _usernameController.text.trim(),
//       _emailController.text.trim(),
//       _passwordController.text,
//     );
//
//     setState(() => _isLoading = false);
//
//     if (result['success']) {
//       if (mounted) {
//         Navigator.pushReplacement(
//           context,
//           PageRouteBuilder(
//             pageBuilder: (context, animation, secondaryAnimation) =>
//                 OtpVerificationScreen(
//                   userId: result['userId'] ?? result['data']['userId'] ?? '',
//                   email: _emailController.text.trim(),
//                 ),
//             transitionsBuilder:
//                 (context, animation, secondaryAnimation, child) {
//               return FadeTransition(
//                 opacity: animation,
//                 child: SlideTransition(
//                   position: Tween<Offset>(
//                     begin: const Offset(1, 0),
//                     end: Offset.zero,
//                   ).animate(CurvedAnimation(
//                     parent: animation,
//                     curve: Curves.easeOutCubic,
//                   )),
//                   child: child,
//                 ),
//               );
//             },
//             transitionDuration: const Duration(milliseconds: 500),
//           ),
//         );
//       }
//     } else {
//       _showErrorSnackbar(result['message']);
//     }
//   }
//
//   void _showErrorSnackbar(String message) {
//     final size = MediaQuery.of(context).size;
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Row(
//           children: [
//             const Icon(Icons.error_outline, color: Colors.white),
//             SizedBox(width: size.width * 0.03),
//             Expanded(child: Text(message)),
//           ],
//         ),
//         backgroundColor: Colors.red[600],
//         behavior: SnackBarBehavior.floating,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(size.width * 0.03)),
//         margin: EdgeInsets.all(size.width * 0.04),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final size = MediaQuery.of(context).size;
//
//     return Scaffold(
//       body: Container(
//         width: double.infinity,
//         height: double.infinity,
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//             colors: [primaryColor, primaryDarkColor],
//           ),
//         ),
//         child: SafeArea(
//           child: SingleChildScrollView(
//             physics: const BouncingScrollPhysics(),
//             child: Padding(
//               padding: EdgeInsets.symmetric(horizontal: size.width * 0.06),
//               child: Column(
//                 children: [
//                   SizedBox(height: size.height * 0.06),
//
//                   // Logo and Title
//                   Container(
//                     width: size.width * 0.22,
//                     height: size.width * 0.22,
//                     constraints: BoxConstraints(
//                       minWidth: 70,
//                       maxWidth: 100,
//                       minHeight: 70,
//                       maxHeight: 100,
//                     ),
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       shape: BoxShape.circle,
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.black.withOpacity(0.2),
//                           blurRadius: size.width * 0.05,
//                           spreadRadius: size.width * 0.012,
//                         ),
//                       ],
//                     ),
//                     child: Center(
//                       child: ClipOval(
//                         child: Image.asset(
//                           'assets/images/Logo.png',
//                           width: size.width * 0.2,
//                           height: size.width * 0.2,
//                           fit: BoxFit.cover,
//                           errorBuilder: (context, error, stackTrace) {
//                             return Icon(
//                               Icons.person_add_outlined,
//                               size: size.width * 0.1,
//                               color: primaryColor,
//                             );
//                           },
//                         ),
//                       ),
//                     ),
//                   )
//                       .animate()
//                       .fadeIn(duration: 600.ms)
//                       .scale(begin: const Offset(0.5, 0.5)),
//
//                   SizedBox(height: size.height * 0.025),
//
//                   Text(
//                     'Create New Account',
//                     style: TextStyle(
//                       fontSize: size.width * 0.06,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.white,
//                     ),
//                   )
//                       .animate()
//                       .fadeIn(duration: 600.ms, delay: 200.ms)
//                       .slideY(begin: 0.3, end: 0),
//
//                   SizedBox(height: size.height * 0.01),
//
//                   Text(
//                     'Enter your details',
//                     style: TextStyle(
//                       fontSize: size.width * 0.035,
//                       color: Colors.white.withOpacity(0.8),
//                     ),
//                   )
//                       .animate()
//                       .fadeIn(duration: 600.ms, delay: 300.ms),
//
//                   SizedBox(height: size.height * 0.03),
//
//                   // Register Form Card
//                   AnimatedBuilder(
//                     animation: _shakeController,
//                     builder: (context, child) {
//                       final offset = _shakeController.value < 0.5
//                           ? _shakeController.value * 20
//                           : (1 - _shakeController.value) * 20;
//                       return Transform.translate(
//                         offset: Offset(
//                           offset *
//                               ((_shakeController.value * 10).toInt().isEven
//                                   ? 1
//                                   : -1),
//                           0,
//                         ),
//                         child: child,
//                       );
//                     },
//                     child: Container(
//                       padding: EdgeInsets.all(size.width * 0.06),
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.circular(size.width * 0.06),
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.black.withOpacity(0.15),
//                             blurRadius: size.width * 0.075,
//                             offset: Offset(0, size.height * 0.012),
//                           ),
//                         ],
//                       ),
//                       child: Form(
//                         key: _formKey,
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.stretch,
//                           children: [
//                             Text(
//                               'Sign Up',
//                               style: TextStyle(
//                                 fontSize: size.width * 0.055,
//                                 fontWeight: FontWeight.bold,
//                                 color: primaryColor,
//                               ),
//                               textAlign: TextAlign.center,
//                             ),
//
//                             SizedBox(height: size.height * 0.025),
//
//                             // Username Field
//                             TextFormField(
//                               controller: _usernameController,
//                               decoration: InputDecoration(
//                                 labelText: 'Username',
//                                 hintText: 'Enter your name',
//                                 prefixIcon: Icon(
//                                   Icons.person_outline,
//                                   color: primaryColor,
//                                   size: size.width * 0.06,
//                                 ),
//                                 border: OutlineInputBorder(
//                                   borderRadius: BorderRadius.circular(size.width * 0.04),
//                                 ),
//                                 enabledBorder: OutlineInputBorder(
//                                   borderRadius: BorderRadius.circular(size.width * 0.04),
//                                   borderSide: BorderSide(
//                                       color: Colors.grey.shade300),
//                                 ),
//                                 focusedBorder: OutlineInputBorder(
//                                   borderRadius: BorderRadius.circular(size.width * 0.04),
//                                   borderSide: BorderSide(
//                                       color: primaryColor, width: 2),
//                                 ),
//                                 filled: true,
//                                 fillColor: Colors.grey.shade50,
//                                 contentPadding: EdgeInsets.symmetric(
//                                   horizontal: size.width * 0.04,
//                                   vertical: size.height * 0.02,
//                                 ),
//                               ),
//                               style: TextStyle(fontSize: size.width * 0.04),
//                               validator: (value) {
//                                 if (value == null || value.isEmpty) {
//                                   return 'Please enter your name';
//                                 }
//                                 if (value.length < 3) {
//                                   return 'Name must be at least 3 characters';
//                                 }
//                                 return null;
//                               },
//                             ),
//
//                             SizedBox(height: size.height * 0.02),
//
//                             // Email Field
//                             TextFormField(
//                               controller: _emailController,
//                               keyboardType: TextInputType.emailAddress,
//                               decoration: InputDecoration(
//                                 labelText: 'Email',
//                                 hintText: 'Enter your email',
//                                 prefixIcon: Icon(
//                                   Icons.email_outlined,
//                                   color: primaryColor,
//                                   size: size.width * 0.06,
//                                 ),
//                                 border: OutlineInputBorder(
//                                   borderRadius: BorderRadius.circular(size.width * 0.04),
//                                 ),
//                                 enabledBorder: OutlineInputBorder(
//                                   borderRadius: BorderRadius.circular(size.width * 0.04),
//                                   borderSide: BorderSide(
//                                       color: Colors.grey.shade300),
//                                 ),
//                                 focusedBorder: OutlineInputBorder(
//                                   borderRadius: BorderRadius.circular(size.width * 0.04),
//                                   borderSide: BorderSide(
//                                       color: primaryColor, width: 2),
//                                 ),
//                                 filled: true,
//                                 fillColor: Colors.grey.shade50,
//                                 contentPadding: EdgeInsets.symmetric(
//                                   horizontal: size.width * 0.04,
//                                   vertical: size.height * 0.02,
//                                 ),
//                               ),
//                               style: TextStyle(fontSize: size.width * 0.04),
//                               validator: (value) {
//                                 if (value == null || value.isEmpty) {
//                                   return 'Please enter your email';
//                                 }
//                                 if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
//                                     .hasMatch(value)) {
//                                   return 'Please enter a valid email';
//                                 }
//                                 return null;
//                               },
//                             ),
//
//                             SizedBox(height: size.height * 0.02),
//
//                             // Password Field
//                             TextFormField(
//                               controller: _passwordController,
//                               obscureText: _obscurePassword,
//                               decoration: InputDecoration(
//                                 labelText: 'Password',
//                                 hintText: 'Create a password',
//                                 prefixIcon: Icon(
//                                   Icons.lock_outline,
//                                   color: primaryColor,
//                                   size: size.width * 0.06,
//                                 ),
//                                 suffixIcon: IconButton(
//                                   icon: Icon(
//                                     _obscurePassword
//                                         ? Icons.visibility_off_outlined
//                                         : Icons.visibility_outlined,
//                                     color: Colors.grey,
//                                     size: size.width * 0.05,
//                                   ),
//                                   onPressed: () {
//                                     setState(() {
//                                       _obscurePassword = !_obscurePassword;
//                                     });
//                                   },
//                                 ),
//                                 border: OutlineInputBorder(
//                                   borderRadius: BorderRadius.circular(size.width * 0.04),
//                                 ),
//                                 enabledBorder: OutlineInputBorder(
//                                   borderRadius: BorderRadius.circular(size.width * 0.04),
//                                   borderSide: BorderSide(
//                                       color: Colors.grey.shade300),
//                                 ),
//                                 focusedBorder: OutlineInputBorder(
//                                   borderRadius: BorderRadius.circular(size.width * 0.04),
//                                   borderSide: BorderSide(
//                                       color: primaryColor, width: 2),
//                                 ),
//                                 filled: true,
//                                 fillColor: Colors.grey.shade50,
//                                 contentPadding: EdgeInsets.symmetric(
//                                   horizontal: size.width * 0.04,
//                                   vertical: size.height * 0.02,
//                                 ),
//                               ),
//                               style: TextStyle(fontSize: size.width * 0.04),
//                               validator: (value) {
//                                 if (value == null || value.isEmpty) {
//                                   return 'Please enter your password';
//                                 }
//                                 if (value.length < 6) {
//                                   return 'Password must be at least 6 characters';
//                                 }
//                                 return null;
//                               },
//                             ),
//
//                             SizedBox(height: size.height * 0.02),
//
//                             // Confirm Password Field
//                             TextFormField(
//                               controller: _confirmPasswordController,
//                               obscureText: _obscureConfirmPassword,
//                               decoration: InputDecoration(
//                                 labelText: 'Confirm Password',
//                                 hintText: 'Re-enter your password',
//                                 prefixIcon: Icon(
//                                   Icons.lock_outline,
//                                   color: primaryColor,
//                                   size: size.width * 0.06,
//                                 ),
//                                 suffixIcon: IconButton(
//                                   icon: Icon(
//                                     _obscureConfirmPassword
//                                         ? Icons.visibility_off_outlined
//                                         : Icons.visibility_outlined,
//                                     color: Colors.grey,
//                                     size: size.width * 0.05,
//                                   ),
//                                   onPressed: () {
//                                     setState(() {
//                                       _obscureConfirmPassword =
//                                       !_obscureConfirmPassword;
//                                     });
//                                   },
//                                 ),
//                                 border: OutlineInputBorder(
//                                   borderRadius: BorderRadius.circular(size.width * 0.04),
//                                 ),
//                                 enabledBorder: OutlineInputBorder(
//                                   borderRadius: BorderRadius.circular(size.width * 0.04),
//                                   borderSide: BorderSide(
//                                       color: Colors.grey.shade300),
//                                 ),
//                                 focusedBorder: OutlineInputBorder(
//                                   borderRadius: BorderRadius.circular(size.width * 0.04),
//                                   borderSide: BorderSide(
//                                       color: primaryColor, width: 2),
//                                 ),
//                                 filled: true,
//                                 fillColor: Colors.grey.shade50,
//                                 contentPadding: EdgeInsets.symmetric(
//                                   horizontal: size.width * 0.04,
//                                   vertical: size.height * 0.02,
//                                 ),
//                               ),
//                               style: TextStyle(fontSize: size.width * 0.04),
//                               validator: (value) {
//                                 if (value == null || value.isEmpty) {
//                                   return 'Please confirm your password';
//                                 }
//                                 if (value != _passwordController.text) {
//                                   return 'Passwords do not match';
//                                 }
//                                 return null;
//                               },
//                             ),
//
//                             SizedBox(height: size.height * 0.03),
//
//                             // Register Button
//                             SizedBox(
//                               height: size.height * 0.07,
//                               child: ElevatedButton(
//                                 onPressed: _isLoading ? null : _handleRegister,
//                                 style: ElevatedButton.styleFrom(
//                                   backgroundColor: primaryColor,
//                                   foregroundColor: Colors.white,
//                                   shape: RoundedRectangleBorder(
//                                     borderRadius: BorderRadius.circular(size.width * 0.04),
//                                   ),
//                                   elevation: 4,
//                                   shadowColor: primaryColor.withOpacity(0.5),
//                                 ),
//                                 child: _isLoading
//                                     ? SizedBox(
//                                   width: size.width * 0.06,
//                                   height: size.width * 0.06,
//                                   child: const CircularProgressIndicator(
//                                     color: Colors.white,
//                                     strokeWidth: 2.5,
//                                   ),
//                                 )
//                                     : Text(
//                                   'Sign Up',
//                                   style: TextStyle(
//                                     fontSize: size.width * 0.042,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   )
//                       .animate()
//                       .fadeIn(duration: 600.ms, delay: 400.ms)
//                       .slideY(begin: 0.2, end: 0),
//
//                   SizedBox(height: size.height * 0.025),
//
//                   // Sign In Link
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Text(
//                         'Already have an account? ',
//                         style: TextStyle(
//                           color: Colors.white.withOpacity(0.8),
//                           fontSize: size.width * 0.038,
//                         ),
//                       ),
//                       TextButton(
//                         onPressed: () {
//                           Navigator.pushReplacement(
//                             context,
//                             MaterialPageRoute(
//                               builder: (context) => const LoginScreen(),
//                             ),
//                           );
//                         },
//                         child: Text(
//                           'Sign in',
//                           style: TextStyle(
//                             color: Colors.amber[300],
//                             fontWeight: FontWeight.bold,
//                             fontSize: size.width * 0.04,
//                           ),
//                         ),
//                       ),
//                     ],
//                   )
//                       .animate()
//                       .fadeIn(duration: 600.ms, delay: 600.ms),
//
//                   SizedBox(height: size.height * 0.03),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
