// import 'package:flutter/material.dart';
// import 'package:flutter_animate/flutter_animate.dart';
// import '../../services/auth_service.dart';
// import 'login_screen.dart';
//
// class ForgotPasswordScreen extends StatefulWidget {
//   const ForgotPasswordScreen({super.key});
//
//   @override
//   State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
// }
//
// class _ForgotPasswordScreenState extends State<ForgotPasswordScreen>
//     with SingleTickerProviderStateMixin {
//   static const Color primaryColor = Color(0xFF003762);
//   static const Color primaryDarkColor = Color(0xFF002540);
//
//   final _formKey = GlobalKey<FormState>();
//   final _resetFormKey = GlobalKey<FormState>();
//   final _emailController = TextEditingController();
//   final _otpController = TextEditingController();
//   final _newPasswordController = TextEditingController();
//   final _confirmPasswordController = TextEditingController();
//   final _authService = AuthService();
//
//   bool _isLoading = false;
//   bool _otpSent = false;
//   bool _passwordReset = false;
//   bool _obscureNewPassword = true;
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
//     _emailController.dispose();
//     _otpController.dispose();
//     _newPasswordController.dispose();
//     _confirmPasswordController.dispose();
//     _shakeController.dispose();
//     super.dispose();
//   }
//
//   Future<void> _handleForgotPassword() async {
//     if (!_formKey.currentState!.validate()) {
//       _shakeController.forward().then((_) => _shakeController.reset());
//       return;
//     }
//
//     setState(() => _isLoading = true);
//
//     final result = await _authService.forgotPassword(_emailController.text.trim());
//
//     setState(() => _isLoading = false);
//
//     if (result['success']) {
//       setState(() => _otpSent = true);
//       _showSuccessSnackbar('OTP has been sent to your email');
//     } else {
//       _showErrorSnackbar(result['message']);
//     }
//   }
//
//   Future<void> _handleResetPassword() async {
//     if (!_resetFormKey.currentState!.validate()) {
//       _shakeController.forward().then((_) => _shakeController.reset());
//       return;
//     }
//
//     if (_newPasswordController.text != _confirmPasswordController.text) {
//       _showErrorSnackbar('Passwords do not match');
//       return;
//     }
//
//     setState(() => _isLoading = true);
//
//     final result = await _authService.resetPassword(
//       _emailController.text.trim(),
//       _otpController.text.trim(),
//       _newPasswordController.text.trim(),
//     );
//
//     setState(() => _isLoading = false);
//
//     if (result['success']) {
//       setState(() => _passwordReset = true);
//       _showSuccessSnackbar('Password reset successfully');
//
//       // Navigate to login after 2 seconds
//       Future.delayed(const Duration(seconds: 2), () {
//         if (mounted) {
//           Navigator.pushAndRemoveUntil(
//             context,
//             MaterialPageRoute(builder: (context) => const LoginScreen()),
//             (route) => false,
//           );
//         }
//       });
//     } else {
//       _showErrorSnackbar(result['message']);
//     }
//   }
//
//   void _showErrorSnackbar(String message) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Row(
//           children: [
//             const Icon(Icons.error_outline, color: Colors.white),
//             SizedBox(width: MediaQuery.of(context).size.width * 0.03),
//             Expanded(child: Text(message)),
//           ],
//         ),
//         backgroundColor: Colors.red[600],
//         behavior: SnackBarBehavior.floating,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//         margin: EdgeInsets.all(MediaQuery.of(context).size.width * 0.04),
//       ),
//     );
//   }
//
//   void _showSuccessSnackbar(String message) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Row(
//           children: [
//             const Icon(Icons.check_circle_outline, color: Colors.white),
//             SizedBox(width: MediaQuery.of(context).size.width * 0.03),
//             Expanded(child: Text(message)),
//           ],
//         ),
//         backgroundColor: Colors.green[600],
//         behavior: SnackBarBehavior.floating,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//         margin: EdgeInsets.all(MediaQuery.of(context).size.width * 0.04),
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
//                   SizedBox(height: size.height * 0.02),
//
//                   // Back Button
//                   Align(
//                     alignment: Alignment.centerLeft,
//                     child: IconButton(
//                       onPressed: () => Navigator.pop(context),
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
//                   SizedBox(height: size.height * 0.03),
//
//                   // Icon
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
//                       child: Icon(
//                         _passwordReset
//                             ? Icons.check_circle_outline
//                             : _otpSent
//                             ? Icons.lock_outline
//                             : Icons.lock_reset_outlined,
//                         size: size.width * 0.12,
//                         color: primaryColor,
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
//                     _passwordReset
//                         ? 'Password Reset!'
//                         : _otpSent
//                         ? 'Enter OTP'
//                         : 'Forgot Password?',
//                     style: TextStyle(
//                       fontSize: size.width * 0.065,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.white,
//                     ),
//                     textAlign: TextAlign.center,
//                   )
//                       .animate()
//                       .fadeIn(duration: 600.ms, delay: 200.ms)
//                       .slideY(begin: 0.3, end: 0),
//
//                   SizedBox(height: size.height * 0.015),
//
//                   Text(
//                     _passwordReset
//                         ? 'Your password has been changed successfully. You can now login.'
//                         : _otpSent
//                         ? 'OTP has been sent to ${_emailController.text}. Please enter OTP and new password.'
//                         : 'Don\'t worry! Enter your email and we will send you an OTP',
//                     textAlign: TextAlign.center,
//                     style: TextStyle(
//                       fontSize: size.width * 0.035,
//                       color: Colors.white.withOpacity(0.9),
//                     ),
//                   )
//                       .animate()
//                       .fadeIn(duration: 600.ms, delay: 300.ms),
//
//                   SizedBox(height: size.height * 0.04),
//
//                   // Email Form
//                   if (!_otpSent && !_passwordReset)
//                     AnimatedBuilder(
//                       animation: _shakeController,
//                       builder: (context, child) {
//                         final offset = _shakeController.value < 0.5
//                             ? _shakeController.value * 20
//                             : (1 - _shakeController.value) * 20;
//                         return Transform.translate(
//                           offset: Offset(
//                             offset *
//                                 ((_shakeController.value * 10).toInt().isEven
//                                     ? 1
//                                     : -1),
//                             0,
//                           ),
//                           child: child,
//                         );
//                       },
//                       child: Container(
//                         padding: EdgeInsets.all(size.width * 0.06),
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.circular(size.width * 0.06),
//                           boxShadow: [
//                             BoxShadow(
//                               color: Colors.black.withOpacity(0.15),
//                               blurRadius: size.width * 0.075,
//                               offset: Offset(0, size.height * 0.012),
//                             ),
//                           ],
//                         ),
//                         child: Form(
//                           key: _formKey,
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.stretch,
//                             children: [
//                               Text(
//                                 'Enter Email',
//                                 style: TextStyle(
//                                   fontSize: size.width * 0.048,
//                                   fontWeight: FontWeight.bold,
//                                   color: primaryColor,
//                                 ),
//                                 textAlign: TextAlign.center,
//                               ),
//
//                               SizedBox(height: size.height * 0.025),
//
//                               // Email Field
//                               TextFormField(
//                                 controller: _emailController,
//                                 keyboardType: TextInputType.emailAddress,
//                                 decoration: InputDecoration(
//                                   labelText: 'Email',
//                                   hintText: 'Your registered email',
//                                   prefixIcon: Icon(
//                                     Icons.email_outlined,
//                                     color: primaryColor,
//                                     size: size.width * 0.06,
//                                   ),
//                                   border: OutlineInputBorder(
//                                     borderRadius: BorderRadius.circular(size.width * 0.04),
//                                   ),
//                                   enabledBorder: OutlineInputBorder(
//                                     borderRadius: BorderRadius.circular(size.width * 0.04),
//                                     borderSide: BorderSide(color: Colors.grey.shade300),
//                                   ),
//                                   focusedBorder: OutlineInputBorder(
//                                     borderRadius: BorderRadius.circular(size.width * 0.04),
//                                     borderSide: BorderSide(color: primaryColor, width: 2),
//                                   ),
//                                   filled: true,
//                                   fillColor: Colors.grey.shade50,
//                                   contentPadding: EdgeInsets.symmetric(
//                                     horizontal: size.width * 0.04,
//                                     vertical: size.height * 0.02,
//                                   ),
//                                 ),
//                                 style: TextStyle(fontSize: size.width * 0.04),
//                                 validator: (value) {
//                                   if (value == null || value.isEmpty) {
//                                     return 'Please enter your email';
//                                   }
//                                   if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
//                                       .hasMatch(value)) {
//                                     return 'Please enter a valid email';
//                                   }
//                                   return null;
//                                 },
//                               ),
//
//                               SizedBox(height: size.height * 0.03),
//
//                               // Submit Button
//                               SizedBox(
//                                 height: size.height * 0.07,
//                                 child: ElevatedButton(
//                                   onPressed: _isLoading ? null : _handleForgotPassword,
//                                   style: ElevatedButton.styleFrom(
//                                     backgroundColor: primaryColor,
//                                     foregroundColor: Colors.white,
//                                     shape: RoundedRectangleBorder(
//                                       borderRadius: BorderRadius.circular(size.width * 0.04),
//                                     ),
//                                     elevation: 4,
//                                     shadowColor: primaryColor.withOpacity(0.5),
//                                   ),
//                                   child: _isLoading
//                                       ? SizedBox(
//                                     width: size.width * 0.06,
//                                     height: size.width * 0.06,
//                                     child: const CircularProgressIndicator(
//                                       color: Colors.white,
//                                       strokeWidth: 2.5,
//                                     ),
//                                   )
//                                       : Text(
//                                     'Send OTP',
//                                     style: TextStyle(
//                                       fontSize: size.width * 0.042,
//                                       fontWeight: FontWeight.bold,
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     )
//                         .animate()
//                         .fadeIn(duration: 600.ms, delay: 400.ms)
//                         .slideY(begin: 0.2, end: 0)
//                   // OTP and Password Reset Form
//                   else if (_otpSent && !_passwordReset)
//                     AnimatedBuilder(
//                       animation: _shakeController,
//                       builder: (context, child) {
//                         final offset = _shakeController.value < 0.5
//                             ? _shakeController.value * 20
//                             : (1 - _shakeController.value) * 20;
//                         return Transform.translate(
//                           offset: Offset(
//                             offset *
//                                 ((_shakeController.value * 10).toInt().isEven
//                                     ? 1
//                                     : -1),
//                             0,
//                           ),
//                           child: child,
//                         );
//                       },
//                       child: Container(
//                         padding: EdgeInsets.all(size.width * 0.06),
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.circular(size.width * 0.06),
//                           boxShadow: [
//                             BoxShadow(
//                               color: Colors.black.withOpacity(0.15),
//                               blurRadius: size.width * 0.075,
//                               offset: Offset(0, size.height * 0.012),
//                             ),
//                           ],
//                         ),
//                         child: Form(
//                           key: _resetFormKey,
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.stretch,
//                             children: [
//                               Text(
//                                 'OTP and New Password',
//                                 style: TextStyle(
//                                   fontSize: size.width * 0.048,
//                                   fontWeight: FontWeight.bold,
//                                   color: primaryColor,
//                                 ),
//                                 textAlign: TextAlign.center,
//                               ),
//
//                               SizedBox(height: size.height * 0.025),
//
//                               // OTP Field
//                               TextFormField(
//                                 controller: _otpController,
//                                 keyboardType: TextInputType.number,
//                                 maxLength: 6,
//                                 decoration: InputDecoration(
//                                   labelText: 'OTP',
//                                   hintText: 'Enter 6-digit OTP',
//                                   prefixIcon: Icon(
//                                     Icons.pin_outlined,
//                                     color: primaryColor,
//                                     size: size.width * 0.06,
//                                   ),
//                                   border: OutlineInputBorder(
//                                     borderRadius: BorderRadius.circular(size.width * 0.04),
//                                   ),
//                                   enabledBorder: OutlineInputBorder(
//                                     borderRadius: BorderRadius.circular(size.width * 0.04),
//                                     borderSide: BorderSide(color: Colors.grey.shade300),
//                                   ),
//                                   focusedBorder: OutlineInputBorder(
//                                     borderRadius: BorderRadius.circular(size.width * 0.04),
//                                     borderSide: BorderSide(color: primaryColor, width: 2),
//                                   ),
//                                   filled: true,
//                                   fillColor: Colors.grey.shade50,
//                                   contentPadding: EdgeInsets.symmetric(
//                                     horizontal: size.width * 0.04,
//                                     vertical: size.height * 0.02,
//                                   ),
//                                 ),
//                                 style: TextStyle(fontSize: size.width * 0.04),
//                                 validator: (value) {
//                                   if (value == null || value.isEmpty) {
//                                     return 'Please enter OTP';
//                                   }
//                                   if (value.length != 6) {
//                                     return 'Please enter 6-digit OTP';
//                                   }
//                                   return null;
//                                 },
//                               ),
//
//                               SizedBox(height: size.height * 0.02),
//
//                               // New Password Field
//                               TextFormField(
//                                 controller: _newPasswordController,
//                                 obscureText: _obscureNewPassword,
//                                 decoration: InputDecoration(
//                                   labelText: 'New Password',
//                                   hintText: 'Enter new password',
//                                   prefixIcon: Icon(
//                                     Icons.lock_outline,
//                                     color: primaryColor,
//                                     size: size.width * 0.06,
//                                   ),
//                                   suffixIcon: IconButton(
//                                     icon: Icon(
//                                       _obscureNewPassword
//                                           ? Icons.visibility_outlined
//                                           : Icons.visibility_off_outlined,
//                                       color: Colors.grey,
//                                       size: size.width * 0.05,
//                                     ),
//                                     onPressed: () {
//                                       setState(() {
//                                         _obscureNewPassword = !_obscureNewPassword;
//                                       });
//                                     },
//                                   ),
//                                   border: OutlineInputBorder(
//                                     borderRadius: BorderRadius.circular(size.width * 0.04),
//                                   ),
//                                   enabledBorder: OutlineInputBorder(
//                                     borderRadius: BorderRadius.circular(size.width * 0.04),
//                                     borderSide: BorderSide(color: Colors.grey.shade300),
//                                   ),
//                                   focusedBorder: OutlineInputBorder(
//                                     borderRadius: BorderRadius.circular(size.width * 0.04),
//                                     borderSide: BorderSide(color: primaryColor, width: 2),
//                                   ),
//                                   filled: true,
//                                   fillColor: Colors.grey.shade50,
//                                   contentPadding: EdgeInsets.symmetric(
//                                     horizontal: size.width * 0.04,
//                                     vertical: size.height * 0.02,
//                                   ),
//                                 ),
//                                 style: TextStyle(fontSize: size.width * 0.04),
//                                 validator: (value) {
//                                   if (value == null || value.isEmpty) {
//                                     return 'Please enter your password';
//                                   }
//                                   if (value.length < 6) {
//                                     return 'Password must be at least 6 characters';
//                                   }
//                                   return null;
//                                 },
//                               ),
//
//                               SizedBox(height: size.height * 0.02),
//
//                               // Confirm Password Field
//                               TextFormField(
//                                 controller: _confirmPasswordController,
//                                 obscureText: _obscureConfirmPassword,
//                                 decoration: InputDecoration(
//                                   labelText: 'Confirm Password',
//                                   hintText: 'Re-enter your password',
//                                   prefixIcon: Icon(
//                                     Icons.lock_outline,
//                                     color: primaryColor,
//                                     size: size.width * 0.06,
//                                   ),
//                                   suffixIcon: IconButton(
//                                     icon: Icon(
//                                       _obscureConfirmPassword
//                                           ? Icons.visibility_outlined
//                                           : Icons.visibility_off_outlined,
//                                       color: Colors.grey,
//                                       size: size.width * 0.05,
//                                     ),
//                                     onPressed: () {
//                                       setState(() {
//                                         _obscureConfirmPassword = !_obscureConfirmPassword;
//                                       });
//                                     },
//                                   ),
//                                   border: OutlineInputBorder(
//                                     borderRadius: BorderRadius.circular(size.width * 0.04),
//                                   ),
//                                   enabledBorder: OutlineInputBorder(
//                                     borderRadius: BorderRadius.circular(size.width * 0.04),
//                                     borderSide: BorderSide(color: Colors.grey.shade300),
//                                   ),
//                                   focusedBorder: OutlineInputBorder(
//                                     borderRadius: BorderRadius.circular(size.width * 0.04),
//                                     borderSide: BorderSide(color: primaryColor, width: 2),
//                                   ),
//                                   filled: true,
//                                   fillColor: Colors.grey.shade50,
//                                   contentPadding: EdgeInsets.symmetric(
//                                     horizontal: size.width * 0.04,
//                                     vertical: size.height * 0.02,
//                                   ),
//                                 ),
//                                 style: TextStyle(fontSize: size.width * 0.04),
//                                 validator: (value) {
//                                   if (value == null || value.isEmpty) {
//                                     return 'Please confirm your password';
//                                   }
//                                   if (value != _newPasswordController.text) {
//                                     return 'Passwords do not match';
//                                   }
//                                   return null;
//                                 },
//                               ),
//
//                               SizedBox(height: size.height * 0.03),
//
//                               // Reset Password Button
//                               SizedBox(
//                                 height: size.height * 0.07,
//                                 child: ElevatedButton(
//                                   onPressed: _isLoading ? null : _handleResetPassword,
//                                   style: ElevatedButton.styleFrom(
//                                     backgroundColor: primaryColor,
//                                     foregroundColor: Colors.white,
//                                     shape: RoundedRectangleBorder(
//                                       borderRadius: BorderRadius.circular(size.width * 0.04),
//                                     ),
//                                     elevation: 4,
//                                     shadowColor: primaryColor.withOpacity(0.5),
//                                   ),
//                                   child: _isLoading
//                                       ? SizedBox(
//                                     width: size.width * 0.06,
//                                     height: size.width * 0.06,
//                                     child: const CircularProgressIndicator(
//                                       color: Colors.white,
//                                       strokeWidth: 2.5,
//                                     ),
//                                   )
//                                       : Text(
//                                     'Reset Password',
//                                     style: TextStyle(
//                                       fontSize: size.width * 0.042,
//                                       fontWeight: FontWeight.bold,
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     )
//                         .animate()
//                         .fadeIn(duration: 600.ms)
//                         .slideY(begin: 0.2, end: 0)
//                   // Success Message
//                   else
//                     Container(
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
//                       child: Column(
//                         children: [
//                           Icon(
//                             Icons.check_circle,
//                             size: size.width * 0.2,
//                             color: Colors.green[500],
//                           ),
//                           SizedBox(height: size.height * 0.02),
//                           Text(
//                             'Password Reset Successfully!',
//                             style: TextStyle(
//                               fontSize: size.width * 0.045,
//                               fontWeight: FontWeight.bold,
//                               color: primaryColor,
//                             ),
//                             textAlign: TextAlign.center,
//                           ),
//                           SizedBox(height: size.height * 0.015),
//                           Text(
//                             'You will be redirected to login screen...',
//                             style: TextStyle(
//                               fontSize: size.width * 0.035,
//                               color: Colors.grey[600],
//                             ),
//                             textAlign: TextAlign.center,
//                           ),
//                         ],
//                       ),
//                     )
//                         .animate()
//                         .fadeIn(duration: 600.ms)
//                         .scale(begin: const Offset(0.9, 0.9)),
//
//                   SizedBox(height: size.height * 0.04),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
