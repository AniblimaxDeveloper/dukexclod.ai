import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';

class StorageService {
  static Future<void> saveData(List<ChatSession> chats, SettingsState settings) async {
    final prefs = await SharedPreferences.getInstance();
    // Sort: Pinned chats first
    chats.sort((a, b) {
      if (a.isPinned && !b.isPinned) return -1;
      if (!a.isPinned && b.isPinned) return 1;
      return 0;
    });
    await prefs.setString('chats', jsonEncode(chats.map((c) => c.toJson()).toList()));
    await prefs.setString('settings', jsonEncode({
      'mood': settings.mood, 'fog': settings.fog, 'stream': settings.stream,
      'tools': settings.tools, 'accentColor': settings.accentColor,
      'model': settings.model, 'temperature': settings.temperature,
      'systemPrompt': settings.systemPrompt, 'language': settings.language,
      'autoPlayTTS': settings.autoPlayTTS, 'typingSpeed': settings.typingSpeed,
      'pinCode': settings.pinCode,
    }));
  }

  static Future<Map<String, dynamic>?> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final chatsStr = prefs.getString('chats');
    final setStr = prefs.getString('settings');
    if (chatsStr != null && setStr != null) {
      return {
        'chats': (jsonDecode(chatsStr) as List).map((c) => ChatSession.fromJson(c)).toList(),
        'settings': jsonDecode(setStr),
      };
    }
    return null;
  }

  static Future<void> clearData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
