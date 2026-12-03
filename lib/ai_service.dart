import 'dart:convert';
import 'package:http/http.dart' as http;

class AIService {
  static const String _openAIKey = String.fromEnvironment('OPENAI_KEY');

  static Future<String> sendMessage(String prompt, String mode) async {
    if (_openAIKey.isEmpty) {
      // Simulasi jika API Key belum dimasukkan
      await Future.delayed(Duration(milliseconds: mode == 'mendalam' ? 2000 : 1000));
      return "Saya mendeteksi mode $mode. Karena API Key belum dimasukkan, ini adalah jawaban simulasi. Untuk jawaban asli, masukkan API Key Anda di ai_service.dart.";
    }

    try {
      final url = Uri.parse('https://api.openai.com/v1/chat/completions');
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_openAIKey',
        },
        body: jsonEncode({
          'model': 'gpt-4o',
          'messages': [{'role': 'user', 'content': prompt}],
          'max_tokens': 4096,
        }),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'];
      } else {
        return 'API Error: ${response.statusCode}';
      }
    } catch (e) {
      return 'Koneksi Error: $e';
    }
  }
}
