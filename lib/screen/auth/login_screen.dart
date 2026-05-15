// import 'package:flutter/material.dart';
// import 'package:flutter_animate/flutter_animate.dart';
// import '../../services/auth_service.dart';
// import '../home_screen.dart';
// import 'register_screen.dart';
// import 'forgot_password_screen.dart';
//
// class LoginScreen extends StatefulWidget {
//   const LoginScreen({super.key});
//
//   @override
//   State<LoginScreen> createState() => _LoginScreenState();
// }
//
// class _LoginScreenState extends State<LoginScreen>
//     with SingleTickerProviderStateMixin {
//   static const Color primaryColor = Color(0xFF003762);
//   static const Color primaryDarkColor = Color(0xFF002540);
//
//   final _formKey = GlobalKey<FormState>();
//   final _emailController = TextEditingController();
//   final _passwordController = TextEditingController();
//   final _authService = AuthService();
//
//   bool _isLoading = false;
//   bool _obscurePassword = true;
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
//     _emailController.dispose();
//     _passwordController.dispose();
//     _shakeController.dispose();
//     super.dispose();
//   }
//
//   Future<void> _handleLogin() async {
//     if (!_formKey.currentState!.validate()) {
//       _shakeController.forward().then((_) => _shakeController.reset());
//       return;
//     }
//
//     setState(() => _isLoading = true);
//
//     final result = await _authService.login(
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
//             const HomeScreen(),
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
//       // Check if this is the "another device" error
//       if (result['currentDevice'] != null) {
//         _showAnotherDeviceDialog(result['message'], result['currentDevice']);
//       } else {
//         _showErrorSnackbar(result['message']);
//       }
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
//   void _showAnotherDeviceDialog(String message, Map<String, dynamic> currentDevice) {
//     final size = MediaQuery.of(context).size;
//
//     // Format login date
//     String formatLoginDate(String? dateString) {
//       if (dateString == null) return 'Unknown';
//       try {
//         final date = DateTime.parse(dateString);
//         return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
//       } catch (e) {
//         return dateString;
//       }
//     }
//
//     showDialog(
//       context: context,
//       barrierDismissible: true,
//       builder: (context) => AlertDialog(
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(size.width * 0.04),
//         ),
//         title: Row(
//           children: [
//             Container(
//               padding: EdgeInsets.all(size.width * 0.025),
//               decoration: BoxDecoration(
//                 color: Colors.orange.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(size.width * 0.025),
//               ),
//               child: Icon(
//                 Icons.warning_amber_rounded,
//                 color: Colors.orange[700],
//                 size: size.width * 0.06,
//               ),
//             ),
//             SizedBox(width: size.width * 0.03),
//             Expanded(
//               child: Text(
//                 'Another Device Active',
//                 style: TextStyle(
//                   fontSize: size.width * 0.045,
//                   fontWeight: FontWeight.bold,
//                   color: primaryColor,
//                 ),
//               ),
//             ),
//           ],
//         ),
//         content: SingleChildScrollView(
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 message,
//                 style: TextStyle(
//                   fontSize: size.width * 0.038,
//                   color: Colors.grey[700],
//                 ),
//               ),
//               SizedBox(height: size.height * 0.025),
//               Container(
//                 padding: EdgeInsets.all(size.width * 0.04),
//                 decoration: BoxDecoration(
//                   color: primaryColor.withOpacity(0.05),
//                   borderRadius: BorderRadius.circular(size.width * 0.03),
//                   border: Border.all(
//                     color: primaryColor.withOpacity(0.2),
//                   ),
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'Current Active Device:',
//                       style: TextStyle(
//                         fontSize: size.width * 0.035,
//                         fontWeight: FontWeight.bold,
//                         color: primaryColor,
//                       ),
//                     ),
//                     SizedBox(height: size.height * 0.015),
//                     _buildDeviceInfoRow(
//                       Icons.computer_rounded,
//                       'Device Type',
//                       currentDevice['deviceType']?.toString() ?? 'Unknown',
//                       size,
//                     ),
//                     SizedBox(height: size.height * 0.01),
//                     _buildDeviceInfoRow(
//                       Icons.language_rounded,
//                       'Browser',
//                       currentDevice['browser']?.toString() ?? 'Unknown',
//                       size,
//                     ),
//                     SizedBox(height: size.height * 0.01),
//                     _buildDeviceInfoRow(
//                       Icons.router_rounded,
//                       'IP Address',
//                       currentDevice['ipAddress']?.toString() ?? 'Unknown',
//                       size,
//                     ),
//                     SizedBox(height: size.height * 0.01),
//                     _buildDeviceInfoRow(
//                       Icons.access_time_rounded,
//                       'Last Login',
//                       formatLoginDate(currentDevice['loginAt']?.toString()),
//                       size,
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: Text(
//               'OK',
//               style: TextStyle(
//                 fontSize: size.width * 0.038,
//                 color: primaryColor,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildDeviceInfoRow(IconData icon, String label, String value, Size size) {
//     return Row(
//       children: [
//         Icon(
//           icon,
//           size: size.width * 0.045,
//           color: primaryColor,
//         ),
//         SizedBox(width: size.width * 0.025),
//         Expanded(
//           child: Text(
//             label,
//             style: TextStyle(
//               fontSize: size.width * 0.033,
//               color: Colors.grey[600],
//             ),
//           ),
//         ),
//         Text(
//           value,
//           style: TextStyle(
//             fontSize: size.width * 0.033,
//             fontWeight: FontWeight.w600,
//             color: primaryColor,
//           ),
//         ),
//       ],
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
//                   SizedBox(height: size.height * 0.04),
//
//                   // Back Button
//                   Align(
//                     alignment: Alignment.centerLeft,
//                     child: IconButton(
//                       onPressed: () {
//                         Navigator.pushReplacement(
//                           context,
//                           MaterialPageRoute(
//                             builder: (context) => const RegisterScreen(),
//                           ),
//                         );
//                       },
//                       icon: Icon(
//                         Icons.arrow_back_ios,
//                         color: Colors.white,
//                         size: size.width * 0.06,
//                       ),
//                     ),
//                   )
//                       .animate()
//                       .fadeIn(duration: 400.ms),
//
//                   SizedBox(height: size.height * 0.02),
//
//                   // Logo and Title
//                   Container(
//                     width: size.width * 0.25,
//                     height: size.width * 0.25,
//                     constraints: BoxConstraints(
//                       minWidth: 80,
//                       maxWidth: 120,
//                       minHeight: 80,
//                       maxHeight: 120,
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
//                           width: size.width * 0.22,
//                           height: size.width * 0.22,
//                           fit: BoxFit.cover,
//                           errorBuilder: (context, error, stackTrace) {
//                             return Icon(
//                               Icons.school_rounded,
//                               size: size.width * 0.12,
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
//                   SizedBox(height: size.height * 0.03),
//
//                   Text(
//                     'OJAS TEST',
//                     style: TextStyle(
//                       fontSize: size.width * 0.08,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.white,
//                       letterSpacing: size.width * 0.007,
//                     ),
//                   )
//                       .animate()
//                       .fadeIn(duration: 600.ms, delay: 200.ms)
//                       .slideY(begin: 0.3, end: 0),
//
//                   SizedBox(height: size.height * 0.01),
//
//                   Text(
//                     'Login to your account',
//                     style: TextStyle(
//                       fontSize: size.width * 0.04,
//                       color: Colors.white.withOpacity(0.8),
//                     ),
//                   )
//                       .animate()
//                       .fadeIn(duration: 600.ms, delay: 400.ms),
//
//                   SizedBox(height: size.height * 0.05),
//
//                   // Login Form Card
//                   AnimatedBuilder(
//                     animation: _shakeController,
//                     builder: (context, child) {
//                       final offset = _shakeController.value < 0.5
//                           ? _shakeController.value * 20
//                           : (1 - _shakeController.value) * 20;
//                       return Transform.translate(
//                         offset: Offset(
//                           offset * ((_shakeController.value * 10).toInt().isEven ? 1 : -1),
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
//                               'Login',
//                               style: TextStyle(
//                                 fontSize: size.width * 0.06,
//                                 fontWeight: FontWeight.bold,
//                                 color: primaryColor,
//                               ),
//                               textAlign: TextAlign.center,
//                             ),
//
//                             SizedBox(height: size.height * 0.03),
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
//                                 hintText: 'Enter your password',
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
//                             SizedBox(height: size.height * 0.015),
//
//                             // Forgot Password
//                             Align(
//                               alignment: Alignment.centerRight,
//                               child: TextButton(
//                                 onPressed: () {
//                                   Navigator.push(
//                                     context,
//                                     MaterialPageRoute(
//                                       builder: (context) =>
//                                       const ForgotPasswordScreen(),
//                                     ),
//                                   );
//                                 },
//                                 child: Text(
//                                   'Forgot Password?',
//                                   style: TextStyle(
//                                     color: primaryColor,
//                                     fontWeight: FontWeight.w600,
//                                     fontSize: size.width * 0.035,
//                                   ),
//                                 ),
//                               ),
//                             ),
//
//                             SizedBox(height: size.height * 0.025),
//
//                             // Login Button
//                             SizedBox(
//                               height: size.height * 0.07,
//                               child: ElevatedButton(
//                                 onPressed: _isLoading ? null : _handleLogin,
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
//                                   'Login',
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
//                       .fadeIn(duration: 600.ms, delay: 600.ms)
//                       .slideY(begin: 0.2, end: 0),
//
//                   SizedBox(height: size.height * 0.03),
//
//                   // Register Link
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Text(
//                         'Don\'t have an account? ',
//                         style: TextStyle(
//                           color: Colors.white.withOpacity(0.8),
//                           fontSize: size.width * 0.038,
//                         ),
//                       ),
//                       TextButton(
//                         onPressed: () {
//                           Navigator.push(
//                             context,
//                             PageRouteBuilder(
//                               pageBuilder:
//                                   (context, animation, secondaryAnimation) =>
//                               const RegisterScreen(),
//                               transitionsBuilder: (context, animation,
//                                   secondaryAnimation, child) {
//                                 return SlideTransition(
//                                   position: Tween<Offset>(
//                                     begin: const Offset(1, 0),
//                                     end: Offset.zero,
//                                   ).animate(CurvedAnimation(
//                                     parent: animation,
//                                     curve: Curves.easeOutCubic,
//                                   )),
//                                   child: child,
//                                 );
//                               },
//                               transitionDuration:
//                               const Duration(milliseconds: 400),
//                             ),
//                           );
//                         },
//                         child: Text(
//                           'Sign Up',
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
//                       .fadeIn(duration: 600.ms, delay: 800.ms),
//
//                   SizedBox(height: size.height * 0.05),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
