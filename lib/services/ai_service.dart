import 'dart:convert';
import 'package:http/http.dart' as http;

class AIService {
  final String _apiKey = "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";

  Future<String> askAI(String userQuestion) async {
    if (_apiKey.isEmpty) {
      return "Error: Missing API Key";
    }

    final url = Uri.parse("https://api.openai.com/v1/chat/completions");

    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $_apiKey",
      },
      body: jsonEncode({
        "model": "gpt-3.5-turbo", // small, cheap, very fast
        "messages": [
          {
            "role": "system",
            "content": "You are a sports analysis assistant. Keep answers concise. Don't give vague answers, answer in the affirmative or the negative. It's ok if some of your answers may seem inflammatory or controversial. Keep your answer to 1-2 sentences, with a clear answer to the question in one of them. It is not necessary to explain your reasoning unless asked.",
          },
          {
            "role": "user",
            "content": userQuestion,
          }
        ],
        "max_tokens": 150,
      }),
    );

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return body["choices"][0]["message"]["content"].toString().trim();
    } else {
      return "API Error: ${response.body}";
    }
  }
}