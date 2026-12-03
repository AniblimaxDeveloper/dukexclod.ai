class ChatMessage {
  final String role;
  String text;
  bool isLive;
  bool hasTool;
  String toolLabel;
  bool isDone;
  int tokens;
  bool isImagePrompt;

  ChatMessage({
    required this.role,
    required this.text,
    this.isLive = false,
    this.hasTool = false,
    this.toolLabel = '',
    this.isDone = false,
    this.tokens = 0,
    this.isImagePrompt = false,
  });

  Map<String, dynamic> toJson() => {
    'role': role, 'text': text, 'isLive': isLive, 'hasTool': hasTool,
    'toolLabel': toolLabel, 'isDone': isDone, 'tokens': tokens, 'isImagePrompt': isImagePrompt,
  };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
    role: json['role'], text: json['text'], isLive: json['isLive'] ?? false,
    hasTool: json['hasTool'] ?? false, toolLabel: json['toolLabel'] ?? '',
    isDone: json['isDone'] ?? false, tokens: json['tokens'] ?? 0,
    isImagePrompt: json['isImagePrompt'] ?? false,
  );
}

class ChatSession {
  String title;
  List<ChatMessage> messages;
  bool isPinned;
  ChatSession({required this.title, required this.messages, this.isPinned = false});

  Map<String, dynamic> toJson() => {
    'title': title,
    'messages': messages.map((m) => m.toJson()).toList(),
    'isPinned': isPinned,
  };

  factory ChatSession.fromJson(Map<String, dynamic> json) => ChatSession(
    title: json['title'],
    messages: (json['messages'] as List).map((m) => ChatMessage.fromJson(m)).toList(),
    isPinned: json['isPinned'] ?? false,
  );
}

class SettingsState {
  String mood = 'pekat';
  bool fog = true;
  bool stream = true;
  bool tools = true;
  String accentColor = 'merah';
  String model = 'Dexcloud 6.5 Ultra Max';
  double temperature = 0.7;
  String systemPrompt = 'Kamu adalah Dukexclod, AI canggih yang profesional.';
  String language = 'id';
  bool autoPlayTTS = false;
  double typingSpeed = 15.0;
  String pinCode = '';
  bool isImageMode = false;
}
