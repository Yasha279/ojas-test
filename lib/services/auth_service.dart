import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constant/api_constants.dart';
import '../main.dart';

class AuthService {
  // Singleton pattern
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  // Send OTP API call
  Future<Map<String, dynamic>> sendOtp(String email) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.sendOtpEndpoint),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
        }),
      );

      print(response.body);

      final data = jsonDecode(response.body);
      print(data);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'userId': data['userId'] ?? '',
          'email': data['email'] ?? email,
          'isNewUser': data['isNewUser'] ?? false,
          'message': data['message'] ?? 'OTP sent to your email',
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to send OTP',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Server connection failed'};
    }
  }

  // Register API call
  // Future<Map<String, dynamic>> register(
  //     String username, String email, String password) async {
  //   try {
  //     final response = await http.post(
  //       Uri.parse(ApiConstants.registerEndpoint),
  //       headers: {'Content-Type': 'application/json'},
  //       body: jsonEncode({
  //         'username': username,
  //         'email': email,
  //         'password': password,
  //       }),
  //     );
  //
  //     final data = jsonDecode(response.body);
  //
  //     if (response.statusCode == 200 || response.statusCode == 201) {
  //       return {
  //         'success': true,
  //         'data': data,
  //         'userId': data['userId'] ?? data['user']?['_id'] ?? data['_id']
  //       };
  //     } else {
  //       return {
  //         'success': false,
  //         'message': data['message'] ?? 'નોંધણી નિષ્ફળ થઈ'
  //       };
  //     }
  //   } catch (e) {
  //     return {'success': false, 'message': 'સર્વર સાથે જોડાણ થયું નહીં'};
  //   }
  // }

  // Verify OTP API call
  Future<Map<String, dynamic>> verifyOtp(String email, String otp) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.verifyOtpEndpoint),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'otp': otp,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        // Store user data after successful verification
        await _saveUserData(data);
        return {
          'success': true,
          'data': data,
          'deviceInfo': data['deviceInfo'],
          'message': data['message'],
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'OTP verification failed',
          'currentDevice': data['currentDevice'], // For max device limit error
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Server connection failed'};
    }
  }

  // Forgot Password API call
  // Future<Map<String, dynamic>> forgotPassword(String email) async {
  //   try {
  //     final response = await http.post(
  //       Uri.parse(ApiConstants.forgotPasswordEndpoint),
  //       headers: {'Content-Type': 'application/json'},
  //       body: jsonEncode({'email': email}),
  //     );
  //
  //     final data = jsonDecode(response.body);
  //
  //     if (response.statusCode == 200) {
  //       return {'success': true, 'data': data};
  //     } else {
  //       return {
  //         'success': false,
  //         'message': data['message'] ?? 'વિનંતી નિષ્ફળ થઈ'
  //       };
  //     }
  //   } catch (e) {
  //     return {'success': false, 'message': 'સર્વર સાથે જોડાણ થયું નહીં'};
  //   }
  // }

  // Reset Password API call
  // Future<Map<String, dynamic>> resetPassword(String email, String otp, String newPassword) async {
  //   try {
  //     final response = await http.post(
  //       Uri.parse(ApiConstants.resetPasswordEndpoint),
  //       headers: {'Content-Type': 'application/json'},
  //       body: jsonEncode({
  //         'email': email,
  //         'otp': otp,
  //         'newPassword': newPassword,
  //       }),
  //     );
  //
  //     final data = jsonDecode(response.body);
  //
  //     if (response.statusCode == 200) {
  //       return {'success': true, 'data': data};
  //     } else {
  //       return {
  //         'success': false,
  //         'message': data['message'] ?? 'પાસવર્ડ રીસેટ નિષ્ફળ થયું'
  //       };
  //     }
  //   } catch (e) {
  //     return {'success': false, 'message': 'સર્વર સાથે જોડાણ થયું નહીં'};
  //   }
  // }

  // Save user data to SharedPreferences
  Future<void> _saveUserData(Map<String, dynamic> data) async {
    final userId = data['userId'] ?? data['user']?['_id'] ?? data['_id'] ?? '';
    final token = data['token'] ?? '';
    final email = data['email'] ?? data['user']?['email'] ?? '';

    await prefs.setString(ApiConstants.userIdKey, userId);
    await prefs.setString(ApiConstants.tokenKey, token);
    await prefs.setString(ApiConstants.userEmailKey, email);
    await prefs.setBool(ApiConstants.isLoggedInKey, true);
  }

  // Check if user is logged in
  bool isLoggedIn() {
    return prefs.getBool(ApiConstants.isLoggedInKey) ?? false;
  }

  // Get stored token
  String? getToken() {
    return prefs.getString(ApiConstants.tokenKey);
  }

  // Get stored user ID
  String? getUserId() {
    return prefs.getString(ApiConstants.userIdKey);
  }

  // Logout - call API and clear all stored data
  Future<void> logout() async {
    try {
      final token = getToken();
      if (token != null && token.isNotEmpty) {
        // Call logout API with token in header
        await http.post(
          Uri.parse(ApiConstants.logoutEndpoint),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        );


        // Continue to clear local data even if API call fails
      }
    } catch (e) {
      // Continue to clear local data even if API call fails
      print('Logout API call failed: $e');
    } finally {
      // Always clear local data
      await prefs.clear();
    }
  }
}
