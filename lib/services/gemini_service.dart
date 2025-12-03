import 'package:dio/dio.dart';
import '../config/api_config.dart';

class GeminiService {
  final Dio _dio = Dio();

  Future<String> sendMessage(String userMessage) async {
    try {
      final response = await _dio.post(
        ApiConfig.geminiApiUrl,
        options: Options(
          headers: {
            'x-goog-api-key': ApiConfig.geminiApiKey,
            'Content-Type': 'application/json',
          },
        ),
        data: {
          'contents': [
            {
              'parts': [
                {'text': '$userMessage , less than 100 words'},
              ],
            },
          ],
        },
      );

      if (response.statusCode == 200) {
        final candidates = response.data['candidates'];
        if (candidates != null && candidates.isNotEmpty) {
          final content = candidates[0]['content'];
          if (content != null &&
              content['parts'] != null &&
              content['parts'].isNotEmpty) {
            return content['parts'][0]['text'] ?? 'No response from AI';
          }
        }
        return 'No response from AI';
      } else {
        return 'Error: ${response.statusCode}';
      }
    } catch (e) {
      if (e is DioException) {
        if (e.response != null) {
          return 'Error: ${e.response!.statusCode} - ${e.response!.data}';
        } else {
          return 'Error: ${e.message}';
        }
      }
      return 'Error: ${e.toString()}';
    }
  }
}
