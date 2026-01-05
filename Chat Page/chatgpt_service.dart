import 'dart:convert';
import 'package:http/http.dart' as http;

class ChatGPTService {
  final String apiKey = "YOUR_API_KEY_HERE";

  Future<String> sendMessage(String message) async {
    final url = Uri.parse("http://10.51.186.84:3000/chat");


    try {
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $apiKey",
        },
        body: jsonEncode({
          "model": "gpt-3.5-turbo",
          "messages": [
            {"role": "user", "content": message}
          ],
          "max_tokens": 200,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final reply = data['choices']?[0]?['message']?['content'];
        if (reply != null) {
          return reply.trim();
        } else {
          return "لم يتم الحصول على رد من ChatGPT";
        }
      } else {
        return "خطأ: ${response.statusCode} - ${response.body}";
      }
    } catch (e) {
      return "حدث خطأ: $e";
    }
  }
}
