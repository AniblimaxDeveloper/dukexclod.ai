class ChatMessage {
  final String role; // 'user' atau 'ai'
  String text;
  bool isLive; // Untuk efek mengetik
  bool hasTool;
  String toolLabel;
  bool isDone;

  ChatMessage({
    required this.role,
    required this.text,
    this.isLive = false,
    this.hasTool = false,
    this.toolLabel = '',
    this.isDone = false,
  });
}

class ChatSession {
  String title;
  List<ChatMessage> messages;
  ChatSession({required this.title, required this.messages});
}

class SettingsState {
  String mood = 'pekat'; // redup, pekat, abiss
  bool fog = true;
  bool stream = true;
  bool tools = true;
}
