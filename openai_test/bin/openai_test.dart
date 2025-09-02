import 'dart:convert';
import 'package:http/http.dart' as http;

Future<void> main() async {
  const question = "What kis your name ?";
  const apiKey =
      "AIzaSyD64bBYWqhcPsrQpMjzXEtt8tsEVSpukX4"; // from Google AI Studio
  final url = Uri.parse(
    "https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=$apiKey",
  );

  final response = await http.post(
    url,
    headers: {"Content-Type": "application/json"},
    body: jsonEncode({
      "contents": [
        {
          "parts": [
            {"text": question},
          ],
        },
      ],
    }),
  );

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    print(question);
    print("🤖 Bot: ${data['candidates'][0]['content']['parts'][0]['text']}");
  } else {
    print("❌ Error: ${response.body}");
  }
}
