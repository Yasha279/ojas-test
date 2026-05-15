import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constant/api_constants.dart';
import '../model/course_model.dart';
import '../main.dart';

class CourseService {
  // Get auth token
  String? _getToken() {
    return prefs.getString(ApiConstants.tokenKey);
  }

  // Get headers with auth
  Map<String, String> _getAuthHeaders() {
    final token = _getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // Get Course Detail
  Future<Map<String, dynamic>> getCourseDetail(String courseId) async {
    try {
      final response = await http.get(
        Uri.parse(ApiConstants.courseDetailEndpoint(courseId)),
        headers: _getAuthHeaders(),
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': CourseDetail.fromJson(data),
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'કોર્સ વિગતો લોડ કરવામાં નિષ્ફળ',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'નેટવર્ક એરર: $e',
      };
    }
  }

  // Check Course Access
  Future<Map<String, dynamic>> checkCourseAccess(String courseId) async {
    try {
      final response = await http.get(
        Uri.parse(ApiConstants.courseAccessEndpoint(courseId)),
        headers: _getAuthHeaders(),
      );

      final data = json.decode(response.body);
      print(data);
      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': CourseAccess.fromJson(data),
        };
      } else if (response.statusCode == 401) {
        return {
          'success': false,
          'message': 'unauthorized',
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'એક્સેસ ચેક કરવામાં નિષ્ફળ',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'નેટવર્ક એરર: $e',
      };
    }
  }

  // Get Course Tests
  Future<Map<String, dynamic>> getCourseTests(String courseId) async {
    try {
      final response = await http.get(
        Uri.parse(ApiConstants.courseTestsEndpoint(courseId)),
        headers: _getAuthHeaders(),
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': CourseTests.fromJson(data),
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'ટેસ્ટ્સ લોડ કરવામાં નિષ્ફળ',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'નેટવર્ક એરર: $e',
      };
    }
  }

  // Validate Coupon
  Future<Map<String, dynamic>> validateCoupon(String code, String courseId, double amount) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.validateCouponEndpoint),
        headers: _getAuthHeaders(),
        body: json.encode({
          'code': code,
          'courseId': courseId,
          'amount': amount,
        }),
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['ok'] == true) {
        return {
          'success': true,
          'data': CouponValidation.fromJson(data),
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'કૂપન અમાન્ય છે',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'નેટવર્ક એરર: $e',
      };
    }
  }

  // Create Order for Razorpay
  Future<Map<String, dynamic>> createOrder(String courseId, String optionId, String? coupon) async {
    try {
      final body = {
        'courseId': courseId,
        'optionId': optionId,
      };
      if (coupon != null && coupon.isNotEmpty) {
        body['coupon'] = coupon;
      }

      final response = await http.post(
        Uri.parse(ApiConstants.createOrderEndpoint),
        headers: _getAuthHeaders(),
        body: json.encode(body),
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': OrderPayload.fromJson(data),
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'ઓર્ડર બનાવવામાં નિષ્ફળ',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'નેટવર્ક એરર: $e',
      };
    }
  }

  // Start Test Attempt
  Future<Map<String, dynamic>> startAttempt(String testId) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.startAttemptEndpoint),
        headers: _getAuthHeaders(),
        body: json.encode({
          'testId': testId,
        }),
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': data,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'ટેસ્ટ શરૂ કરવામાં નિષ્ફળ',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'નેટવર્ક એરર: $e',
      };
    }
  }

  // Verify Payment after Razorpay success
  Future<Map<String, dynamic>> verifyPayment({
    required String razorpayPaymentId,
    required String razorpayOrderId,
    required String razorpaySignature,
    required String courseId,
    required String optionId,
    String? coupon,
  }) async {
    try {
      final body = {
        'razorpay_payment_id': razorpayPaymentId,
        'razorpay_order_id': razorpayOrderId,
        'razorpay_signature': razorpaySignature,
        'courseId': courseId,
        'optionId': optionId,
      };
      if (coupon != null && coupon.isNotEmpty) {
        body['coupon'] = coupon;
      }

      final response = await http.post(
        Uri.parse(ApiConstants.verifyPaymentEndpoint),
        headers: _getAuthHeaders(),
        body: json.encode(body),
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['ok'] == true) {
        return {
          'success': true,
          'data': data,
          'purchaseId': data['purchaseId'],
          'courseId': data['courseId'],
          'startAt': data['startAt'],
          'endAt': data['endAt'],
          'alreadyActive': data['alreadyActive'] ?? false,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'ચુકવણી વેરિફિકેશન નિષ્ફળ',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'નેટવર્ક એરર: $e',
      };
    }
  }
}
