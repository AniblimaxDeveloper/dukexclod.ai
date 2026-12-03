import 'dart:convert';
import 'package:http/http.dart' as http;

class AIService {
  // Ganti dengan API key Anda (simpan di environment variable untuk produksi)
  static const String _openAIKey = String.fromEnvironment('OPENAI_KEY');
  static const String _geminiKey = String.fromEnvironment('GEMINI_KEY');
  static const String _deepSeekKey = String.fromEnvironment('DEEPSEEK_KEY');

  // "Dexcloud 6.5 Ultra Max" adalah routing logic: pilih model terbaik yang tersedia
  static String _selectModel() {
    // Logika sederhana: jika ada key OpenAI, gunakan GPT-4o; jika tidak, Gemini; dst.
    if (_openAIKey.isNotEmpty) return 'gpt-4o';
    if (_geminiKey.isNotEmpty) return 'gemini-1.5-pro';
    if (_deepSeekKey.isNotEmpty) return 'deepseek-chat';
    throw Exception('Tidak ada API key yang dikonfigurasi.');
  }

  static Future<String> sendMessage(String prompt) async {
    final model = _selectModel();
    if (model.startsWith('gpt')) {
      return _callOpenAI(prompt, model);
    } else if (model.startsWith('gemini')) {
      return _callGemini(prompt, model);
    } else {
      return _callDeepSeek(prompt, model);
    }
  }

  static Future<String> _callOpenAI(String prompt, String model) async {
    final url = Uri.parse('https://api.openai.com/v1/chat/completions');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_openAIKey',
      },
      body: jsonEncode({
        'model': model,
        'messages': [{'role': 'user', 'content': prompt}],
        'max_tokens': 4096, // Batas realistis, bukan unlimited
      }),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['choices'][0]['message']['content'];
    } else {
      throw Exception('OpenAI Error: ${response.statusCode}');
    }
  }

  static Future<String> _callGemini(String prompt, String model) async {
    final url = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=$_geminiKey');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'contents': [{'parts': [{'text': prompt}]}],
      }),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['candidates'][0]['content']['parts'][0]['text'];
    } else {
      throw Exception('Gemini Error: ${response.statusCode}');
    }
  }

  static Future<String> _callDeepSeek(String prompt, String model) async {
    final url = Uri.parse('https://api.deepseek.com/v1/chat/completions');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_deepSeekKey',
      },
      body: jsonEncode({
        'model': model,
        'messages': [{'role': 'user', 'content': prompt}],
        'max_tokens': 4096,
      }),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['choices'][0]['message']['content'];
    } else {
      throw Exception('DeepSeek Error: ${response.statusCode}');
    }
  }
}
