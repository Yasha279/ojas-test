import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constant/api_constants.dart';
import '../services/auth_service.dart';

class HomeService {
  // Singleton pattern
  static final HomeService _instance = HomeService._internal();
  factory HomeService() => _instance;
  HomeService._internal();

  final AuthService _authService = AuthService();

  // Fetch home data with Bearer token
  Future<Map<String, dynamic>> getHomeData() async {
    try {
      final token = _authService.getToken();

      final response = await http.get(
        Uri.parse(ApiConstants.homeEndpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);
      print(data);

      if (response.statusCode == 200) {
        return {'success': true, 'data': data};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'ડેટા લોડ કરવામાં નિષ્ફળ'
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'સર્વર સાથે જોડાણ થયું નહીં'};
    }
  }
}
