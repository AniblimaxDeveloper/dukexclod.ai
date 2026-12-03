class ChatMessage {
  final String role;
  String text;
  bool isLive;
  bool hasTool;
  String toolLabel;
  bool isDone;
  int tokens;

  ChatMessage({
    required this.role,
    required this.text,
    this.isLive = false,
    this.hasTool = false,
    this.toolLabel = '',
    this.isDone = false,
    this.tokens = 0,
  });

  Map<String, dynamic> toJson() => {
    'role': role, 'text': text, 'isLive': isLive, 'hasTool': hasTool,
    'toolLabel': toolLabel, 'isDone': isDone, 'tokens': tokens
  };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
    role: json['role'], text: json['text'], isLive: json['isLive'],
    hasTool: json['hasTool'], toolLabel: json['toolLabel'],
    isDone: json['isDone'], tokens: json['tokens'] ?? 0,
  );
}

class ChatSession {
  String title;
  List<ChatMessage> messages;
  ChatSession({required this.title, required this.messages});

  Map<String, dynamic> toJson() => {
    'title': title,
    'messages': messages.map((m) => m.toJson()).toList(),
  };

  factory ChatSession.fromJson(Map<String, dynamic> json) => ChatSession(
    title: json['title'],
    messages: (json['messages'] as List).map((m) => ChatMessage.fromJson(m)).toList(),
  );
}

class SettingsState {
  String mood = 'pekat';
  bool fog = true;
  bool stream = true;
  bool tools = true;
  String accentColor = 'merah'; // merah, biru, hijau, ungu
  String model = 'Dexcloud 6.5 Ultra Max';
  double temperature = 0.7;
  String systemPrompt = 'Kamu adalah Dukexclod, AI canggih yang profesional.';
}
