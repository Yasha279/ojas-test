import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constant/api_constants.dart';
import '../main.dart';

class UserService {
  static String? get _token => prefs.getString(ApiConstants.tokenKey);

  static Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $_token',
  };

  // Get user purchases
  static Future<List<dynamic>> getPurchases() async {
    try {
      final response = await http.get(
        Uri.parse(ApiConstants.userPurchasesEndpoint),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // API returns { purchases: [...] }
        if (data is Map && data['purchases'] != null) {
          return data['purchases'] as List<dynamic>;
        }
        return data is List ? data : [];
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // Get notifications
  static Future<List<dynamic>> getNotifications() async {
    try {
      final response = await http.get(
        Uri.parse(ApiConstants.notificationsEndpoint),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['notifications'] ?? [];
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // Mark notification as read
  static Future<bool> markNotificationRead(String id) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.markNotificationReadEndpoint(id)),
        headers: _headers,
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // Mark all notifications as read
  static Future<bool> markAllNotificationsRead() async {
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.markAllNotificationsReadEndpoint),
        headers: _headers,
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // Get profile
  static Future<Map<String, dynamic>?> getProfile() async {
    try {
      final response = await http.get(
        Uri.parse(ApiConstants.profileEndpoint),
        headers: _headers,
      );
      print(response);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print(data);
        return data['profile'];
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Update profile
  static Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    try {
      final response = await http.put(
        Uri.parse(ApiConstants.profileEndpoint),
        headers: _headers,
        body: jsonEncode(data),
      );

      final responseData = jsonDecode(response.body);
      
      // Check for success - handle different response formats
      if (response.statusCode == 200) {
        // Check if response has 'ok' field and it's true
        if (responseData['ok'] == true || responseData['success'] == true) {
          return {
            'success': true,
            'user': responseData['user'] ?? responseData['profile'] ?? responseData,
          };
        }
        // If status is 200 but no explicit success flag, check if user/profile data exists
        if (responseData['user'] != null || responseData['profile'] != null) {
          return {
            'success': true,
            'user': responseData['user'] ?? responseData['profile'] ?? responseData,
          };
        }
      }
      
      return {'success': false, 'message': responseData['message'] ?? 'અપડેટ નિષ્ફળ થયું'};
    } catch (e) {
      return {'success': false, 'message': 'સર્વર સાથે જોડાણ થયું નહીં'};
    }
  }

  // Get tickets
  static Future<List<dynamic>> getTickets() async {
    try {
      final response = await http.get(
        Uri.parse(ApiConstants.ticketsEndpoint),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['tickets'] ?? [];
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // Create ticket
  static Future<Map<String, dynamic>> createTicket(Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.ticketsEndpoint),
        headers: _headers,
        body: jsonEncode(data),
      );

      final responseData = jsonDecode(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        return {'success': true, 'ticketId': responseData['ticketId']};
      }
      return {'success': false, 'message': responseData['message'] ?? 'ટિકિટ બનાવવામાં નિષ્ફળ'};
    } catch (e) {
      return {'success': false, 'message': 'સર્વર સાથે જોડાણ થયું નહીં'};
    }
  }

  // Get ticket detail with messages
  static Future<Map<String, dynamic>?> getTicketDetail(String id) async {
    try {
      final response = await http.get(
        Uri.parse(ApiConstants.ticketDetailEndpoint(id)),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Send message in ticket
  static Future<Map<String, dynamic>> sendTicketMessage(String ticketId, String message) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.ticketMessagesEndpoint(ticketId)),
        headers: _headers,
        body: jsonEncode({'message': message}),
      );

      final responseData = jsonDecode(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        return {'success': true, 'messageId': responseData['messageId']};
      }
      return {'success': false, 'message': responseData['message'] ?? 'સંદેશ મોકલવામાં નિષ્ફળ'};
    } catch (e) {
      return {'success': false, 'message': 'સર્વર સાથે જોડાણ થયું નહીં'};
    }
  }
}
