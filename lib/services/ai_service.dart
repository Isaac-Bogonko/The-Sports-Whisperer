import 'dart:convert';
import 'package:http/http.dart' as http;

class AIService {
  final String apiKey = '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';

  Future<String> generateQuestion(String prompt) async {
    final url = Uri.parse('https://api.openai.com/v1/completions');

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: jsonEncode({
        'model': 'text-davinci-003', // or gpt-3.5-turbo if using Chat API
        'prompt': prompt,
        'max_tokens': 50,
        'temperature': 0.7,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['choices'][0]['text'].toString().trim();
    } else {
      throw Exception('Failed to fetch AI response: ${response.body}');
    }
  }
}
