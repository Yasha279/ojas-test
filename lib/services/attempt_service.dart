import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constant/api_constants.dart';
import '../main.dart';
import '../model/attempt_model.dart';

class AttemptService {
  String? get _token => prefs.getString(ApiConstants.tokenKey);
  static String? get _token1 => prefs.getString(ApiConstants.tokenKey);

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $_token',
  };

  static Map<String, String> get _headerss => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $_token1',
  };

  // Start a test attempt
  Future<Map<String, dynamic>> startAttempt(String testId) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.startAttemptEndpoint),
        headers: _headers,
        body: jsonEncode({'testId': testId}),
      );

      print(response.body);

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'data': AttemptData.fromJson(data)};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'ટેસ્ટ શરૂ કરવામાં નિષ્ફળ',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'નેટવર્ક ભૂલ: $e'};
    }
  }

  // Save answers (autosave)
  Future<Map<String, dynamic>> saveAnswers(
    String attemptId,
    List<AnswerPayload> answers,
  ) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.saveAnswersEndpoint(attemptId)),
        headers: _headers,
        body: jsonEncode({'answers': answers.map((a) => a.toJson()).toList()}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['ok'] == true) {
        return {'success': true};
      } else {
        final errorMsg = data['message']?.toString().toLowerCase() ?? '';
        return {
          'success': false,
          'message': data['message'] ?? 'જવાબ સાચવવામાં નિષ્ફળ',
          'timedOut':
              errorMsg.contains('time') ||
              errorMsg.contains('over') ||
              errorMsg.contains('already'),
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'નેટવર્ક ભૂલ: $e'};
    }
  }

  // Submit test
  Future<Map<String, dynamic>> submitAttempt(String attemptId) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.submitAttemptEndpoint(attemptId)),
        headers: _headers,
        body: jsonEncode({}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'data': SubmitResult.fromJson(data)};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'ટેસ્ટ સબમિટ કરવામાં નિષ્ફળ',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'નેટવર્ક ભૂલ: $e'};
    }
  }

  // Get review data
  static Future<Map<String, dynamic>> getReview(String attemptId) async {
    try {
      final response = await http.get(
        Uri.parse(ApiConstants.reviewAttemptEndpoint(attemptId)),
        headers: _headerss,
      );

      final data = jsonDecode(response.body);
      print("review data is :");
      print(data);

      if (response.statusCode == 200) {
        // assuming API returns JSON for single review like:
        // { ... }  // directly ReviewData json
        return {'success': true, 'data': ReviewData.fromJson(data)};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'રિવ્યૂ લોડ કરવામાં નિષ્ફળ',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'નેટવર્ક ભૂલ: $e'};
    }
  }
}
