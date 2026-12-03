import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:share_plus/share_plus.dart';
import 'package:vibration/vibration.dart';
import 'theme.dart';
import 'models.dart';
import 'ai_service.dart';
import 'services.dart';
import 'splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DukexclodApp());
}

class DukexclodApp extends StatefulWidget {
  const DukexclodApp({super.key});
  @override
  State<DukexclodApp> createState() => _DukexclodAppState();
}

class _DukexclodAppState extends State<DukexclodApp> {
  SettingsState settings = SettingsState();
  List<ChatSession> chats = [];
  bool _isLoading = true;
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await StorageService.loadData();
    if (data != null) {
      setState(() {
        chats = data['chats'];
        final s = data['settings'];
        settings.mood = s['mood']; settings.fog = s['fog'];
        settings.stream = s['stream']; settings.tools = s['tools'];
        settings.accentColor = s['accentColor'] ?? 'merah';
        settings.model = s['model'] ?? 'Dexcloud 6.5 Ultra Max';
        settings.temperature = s['temperature'] ?? 0.7;
        settings.systemPrompt = s['systemPrompt'] ?? 'Kamu adalah Dukexclod.';
      });
    } else {
      chats = [ChatSession(title: 'Obrolan Baru', messages: [])];
    }
    setState(() => _isLoading = false);
  }

  void _save() => StorageService.saveData(chats, settings);

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(backgroundColor: Colors.black, body: Center(child: CircularProgressIndicator(color: kBlood)));
    
    return MaterialApp(
      title: 'Dukexclod',
      theme: getDarkTheme(),
      debugShowCheckedModeBanner: false,
      home: _showSplash
          ? SplashScreen(onEnter: () => setState(() => _showSplash = false))
          : MainLayout(
              settings: settings, chats: chats,
              onSettingsChanged: (s) { setState(() => settings = s); _save(); },
              onChatsChanged: () { setState(() {}); _save(); },
            ),
    );
  }
}

class MainLayout extends StatefulWidget {
  final SettingsState settings;
  final List<ChatSession> chats;
  final Function(SettingsState) onSettingsChanged;
  final VoidCallback onChatsChanged;

  const MainLayout({super.key, required this.settings, required this.chats, required this.onSettingsChanged, required this.onChatsChanged});
  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int currentChatIndex = 0;
  bool isSidebarOpen = false;
  String currentView = 'chat';
  Color get accent => getAccent(widget.settings.accentColor);

  void _newChat() {
    setState(() {
      widget.chats.insert(0, ChatSession(title: 'Obrolan Baru', messages: []));
      currentChatIndex = 0; currentView = 'chat';
      if (MediaQuery.of(context).size.width < 860) isSidebarOpen = false;
      widget.onChatsChanged();
    });
  }

  @override
  Widget build(BuildContext context) {
    bool isMobile = MediaQuery.of(context).size.width < 860;
    return Scaffold(
      body: Stack(
        children: [
          _buildBackground(),
          Row(
            children: [
              if (!isMobile) SizedBox(width: 262, child: _buildSidebar()),
              Expanded(
                child: currentView == 'chat'
                    ? ChatView(
                        chat: widget.chats[currentChatIndex],
                        settings: widget.settings,
                        onUpdate: widget.onChatsChanged,
                        isMobile: isMobile,
                        onMenuTap: () => setState(() => isSidebarOpen = true),
                        onOpenSettings: () => _showSettings(context),
                        accent: accent,
                        onRegenerate: () {},
                      )
                    : AgentsView(isMobile: isMobile, onMenuTap: () => setState(() => isSidebarOpen = true)),
              ),
            ],
          ),
          if (isMobile && isSidebarOpen) ...[
            GestureDetector(onTap: () => setState(() => isSidebarOpen = false), child: Container(color: Colors.black54)),
            Positioned(left: 0, top: 0, bottom: 0, child: SizedBox(width: 272, child: _buildSidebar())),
          ],
        ],
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      decoration: const BoxDecoration(color: kPanel, border: Border(right: BorderSide(color: kLine))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: const EdgeInsets.all(18.0), child: Row(children: [
            Icon(Icons.change_history, color: accent, size: 24), const SizedBox(width: 10),
            Text('Dukexclod', style: GoogleFonts.cinzel(fontWeight: FontWeight.bold, fontSize: 18, letterSpacing: 2, color: kBone)),
          ])),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 14.0), child: SizedBox(width: double.infinity, child: ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF140404), side: BorderSide(color: accent), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            onPressed: _newChat, child: Text('Obrolan baru', style: GoogleFonts.courierPrime(color: kBone)),
          ))),
          const SizedBox(height: 20),
          ListTile(leading: Icon(Icons.chat_bubble_outline, color: currentView == 'chat' ? accent : kAsh, size: 20), title: Text('Obrolan', style: GoogleFonts.courierPrime(color: currentView == 'chat' ? kBone : kAsh, fontSize: 14)), onTap: () => setState(() { currentView = 'chat'; isSidebarOpen = false; })),
          ListTile(leading: Icon(Icons.smart_toy_outlined, color: currentView == 'agents' ? accent : kAsh, size: 20), title: Text('Agen', style: GoogleFonts.courierPrime(color: currentView == 'agents' ? kBone : kAsh, fontSize: 14)), onTap: () => setState(() { currentView = 'agents'; isSidebarOpen = false; })),
          ListTile(leading: const Icon(Icons.settings_outlined, color: kAsh, size: 20), title: Text('Pengaturan', style: GoogleFonts.courierPrime(color: kAsh, fontSize: 14)), onTap: () { setState(() => isSidebarOpen = false); _showSettings(context); }),
          Padding(padding: const EdgeInsets.only(left: 18, top: 16, bottom: 8), child: Text('Riwayat', style: GoogleFonts.courierPrime(color: kMute, fontSize: 12))),
          Expanded(child: ListView.builder(
            itemCount: widget.chats.length,
            itemBuilder: (context, i) {
              bool active = i == currentChatIndex && currentView == 'chat';
              return ListTile(
                title: Text(widget.chats[i].title, maxLines: 1, overflow: TextOverflow.ellipsis, style: GoogleFonts.courierPrime(color: active ? kBone : kAsh, fontSize: 14)),
                tileColor: active ? const Color(0xFF150707) : Colors.transparent,
                shape: Border(left: BorderSide(color: accent, width: 2)),
                onTap: () => setState(() { currentChatIndex = i; currentView = 'chat'; isSidebarOpen = false; }),
              );
            },
          )),
          // FITUR 8: EXPORT CHAT
          ListTile(
            leading: Icon(Icons.share, color: kAsh, size: 20),
            title: Text('Ekspor Obrolan', style: GoogleFonts.courierPrime(color: kAsh, fontSize: 14)),
            onTap: () {
              final chat = widget.chats[currentChatIndex];
              String text = chat.messages.map((m) => '${m.role == 'u' ? 'Anda' : 'AI'}: ${m.text}').join('\n\n');
              Share.share(text, subject: chat.title);
            },
          ),
          const Divider(color: kLine),
          Padding(padding: const EdgeInsets.all(16.0), child: Row(children: [
            CircleAvatar(backgroundColor: const Color(0xFF140707), child: Text('A', style: GoogleFonts.cinzel(color: kBone))),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Anda', style: GoogleFonts.courierPrime(color: kBone, fontSize: 14)),
              Row(children: [Icon(Icons.circle, color: accent, size: 8), const SizedBox(width: 6), Text('Terhubung', style: GoogleFonts.courierPrime(color: kAsh, fontSize: 12))]),
            ])
          ])),
        ],
      ),
    );
  }

  void _showSettings(BuildContext context) {
    showDialog(context: context, builder: (context) => SettingsDialog(
      settings: widget.settings, onChanged: (s) { widget.onSettingsChanged(s); setState(() {}); },
      onClear: () async { await StorageService.clearData(); SystemNavigator.pop(); },
    ));
  }

  Widget _buildBackground() {
    double fogOpacity = widget.settings.mood == 'redup' ? 0.1 : widget.settings.mood == 'abiss' ? 0.55 : 0.28;
    return Positioned.fill(child: Container(decoration: BoxDecoration(gradient: RadialGradient(center: const Alignment(0.75, -0.5), radius: 1.2, colors: [accent.withOpacity(widget.settings.fog ? fogOpacity : 0), Colors.black]))));
  }
}

class ChatView extends StatefulWidget {
  final ChatSession chat;
  final SettingsState settings;
  final VoidCallback onUpdate;
  final bool isMobile;
  final VoidCallback onMenuTap;
  final VoidCallback onOpenSettings;
  final Color accent;
  final VoidCallback onRegenerate;

  const ChatView({super.key, required this.chat, required this.settings, required this.onUpdate, required this.isMobile, required this.onMenuTap, required this.onOpenSettings, required this.accent, required this.onRegenerate});
  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scroll = ScrollController();
  bool _busy = false;
  bool _showScrollDown = false;
  String _mode = 'cepat';
  final FlutterTts _tts = FlutterTts();
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.offset < _scroll.position.maxScrollExtent - 200 && _scroll.offset > 0) {
        if (!_showScrollDown) setState(() => _showScrollDown = true);
      } else {
        if (_showScrollDown) setState(() => _showScrollDown = false);
      }
    });
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    });
  }

  Future<void> _listen() async {
    if (!_isListening) {
      bool available = await _speech.initialize();
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(onResult: (val) => setState(() => _controller.text = val.recognizedWords));
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  Future<void> _send(String text) async {
    if (text.trim().isEmpty || _busy) return;
    Vibration.vibrate(duration: 50); // FITUR 14: HAPTIC
    final chat = widget.chat;
    if (chat.messages.isEmpty) chat.title = text.length > 38 ? '${text.substring(0, 38)}...' : text;

    setState(() {
      chat.messages.add(ChatMessage(role: 'u', text: text, tokens: text.length ~/ 4));
      chat.messages.add(ChatMessage(
        role: 'a', text: '', isLive: true, hasTool: true,
        toolLabel: _mode == 'mendalam' ? 'Menelusuri lebih dalam' : 'Memproses permintaan', isDone: false,
      ));
      _busy = true; _controller.clear();
    });
    _scrollToBottom(); widget.onUpdate();

    final fullText = await AIService.sendMessage(text, _mode, widget.settings.model, widget.settings.temperature);

    setState(() {
      chat.messages.last.isDone = true;
      chat.messages.last.toolLabel = _mode == 'mendalam' ? 'Selesai menelusuri' : 'Selesai';
      chat.messages.last.tokens = fullText.length ~/ 4;
    });
    widget.onUpdate();

    if (widget.settings.stream) {
      String current = "";
      for (int i = 0; i < fullText.length; i += 2) {
        current = fullText.substring(0, min(i + 2, fullText.length));
        setState(() => chat.messages.last.text = current);
        widget.onUpdate(); _scrollToBottom();
        await Future.delayed(const Duration(milliseconds: 15));
      }
    }

    setState(() { chat.messages.last.text = fullText; chat.messages.last.isLive = false; _busy = false; });
    widget.onUpdate(); _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: _showScrollDown ? FloatingActionButton(
        backgroundColor: widget.accent, mini: true,
        onPressed: _scrollToBottom, child: const Icon(Icons.arrow_downward, color: Colors.white),
      ) : null,
      body: Column(
        children: [
          Container(
            height: 58, padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: const BoxDecoration(color: Colors.black, border: Border(bottom: BorderSide(color: kLine))),
            child: Row(
              children: [
                if (widget.isMobile) IconButton(icon: const Icon(Icons.menu, color: kAsh), onPressed: widget.onMenuTap),
                Expanded(child: Text(widget.chat.title, style: GoogleFonts.cinzel(fontWeight: FontWeight.bold, fontSize: 16, color: kBone), overflow: TextOverflow.ellipsis)),
                if (!widget.isMobile) ...[
                  // FITUR 5: PEMILIH MODEL
                  DropdownButton<String>(
                    value: widget.settings.model, dropdownColor: kPanel, underline: const SizedBox(),
                    items: ['Dexcloud 6.5 Ultra Max', 'Dukexclod Abiss 1', 'GPT-4o'].map((String value) {
                      return DropdownMenuItem<String>(value: value, child: Text(value, style: GoogleFonts.courierPrime(color: widget.accent, fontSize: 12)));
                    }).toList(),
                    onChanged: (v) { widget.settings.model = v!; widget.onUpdate(); },
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton(style: OutlinedButton.styleFrom(side: const BorderSide(color: kLine2), minimumSize: const Size(60, 36)), onPressed: widget.onOpenSettings, child: Text('Atur', style: GoogleFonts.courierPrime(color: kAsh, fontSize: 13))),
                ]
              ],
            ),
          ),
          Expanded(
            child: widget.chat.messages.isEmpty
                ? _buildHero()
                : ListView.builder(
                    controller: _scroll, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
                    itemCount: widget.chat.messages.length,
                    itemBuilder: (context, i) => _buildMessage(widget.chat.messages[i], i),
                  ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8), color: Colors.black,
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(color: kPanel, border: Border.all(color: kLine2), borderRadius: BorderRadius.circular(14)),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Column(
                    children: [
                      TextField(
                        controller: _controller, maxLines: null,
                        style: GoogleFonts.courierPrime(color: kBone),
                        decoration: InputDecoration(hintText: 'Tulis pesanmu di sini...', hintStyle: GoogleFonts.courierPrime(color: kMute), border: InputBorder.none, isDense: true),
                        onSubmitted: (v) => _send(v),
                      ),
                      Row(
                        children: [
                          _modeBtn('Cepat', 'cepat'), const SizedBox(width: 6), _modeBtn('Mendalam', 'mendalam'),
                          const Spacer(),
                          // FITUR 3: SPEECH TO TEXT
                          IconButton(icon: Icon(_isListening ? Icons.mic : Icons.mic_none, color: _isListening ? widget.accent : kAsh), onPressed: _listen),
                          GestureDetector(
                            onTap: () => _send(_controller.text),
                            child: Container(width: 36, height: 36, decoration: BoxDecoration(color: widget.accent, borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.arrow_upward, color: Colors.white, size: 20)),
                          )
                        ],
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text('Dukexclod bisa keliru, jadi periksa hal penting.', style: GoogleFonts.courierPrime(color: kMute, fontSize: 12)),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _modeBtn(String label, String value) {
    bool active = _mode == value;
    return GestureDetector(
      onTap: () => setState(() => _mode = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        decoration: BoxDecoration(color: active ? const Color(0xFF1A0606) : Colors.transparent, border: Border.all(color: active ? widget.accent : kLine2), borderRadius: BorderRadius.circular(20)),
        child: Text(label, style: GoogleFonts.courierPrime(color: active ? kBone : kAsh, fontSize: 12)),
      ),
    );
  }

  Widget _buildHero() {
    final suggestions = [
      ['Ringkas dokumen panjang', 'Tempel teksnya, saya beri poin paling penting.'],
      ['Tulis cerita horor pendek', 'Mulai dari satu kalimat pembuka sampai akhir.'],
      ['Tinjau kode kamu', 'Cari bug dan celah keamanan, lengkap dengan alasannya.'],
      ['Susun rencana proyek', 'Pecah tujuan besar menjadi langkah harian.'],
    ];
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
      child: Column(
        children: [
          Icon(Icons.change_history, color: widget.accent, size: 88),
          const SizedBox(height: 20),
          Text('Apa yang kamu cari di dalam kegelapan?', textAlign: TextAlign.center, style: GoogleFonts.cinzel(fontSize: 26, fontWeight: FontWeight.bold, letterSpacing: 1.2, color: kBone)),
          const SizedBox(height: 12),
          Text('Tanyakan apa saja. Saya membaca, menulis, dan menelusuri.', textAlign: TextAlign.center, style: GoogleFonts.courierPrime(color: kAsh)),
          const SizedBox(height: 30),
          LayoutBuilder(builder: (context, constraints) {
            bool isWide = constraints.maxWidth > 520;
            return Wrap(spacing: 10, runSpacing: 10, children: suggestions.map((s) {
              return GestureDetector(
                onTap: () => _send(s[0]),
                child: Container(
                  width: isWide ? (constraints.maxWidth - 10) / 2 : constraints.maxWidth,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: kPanel, border: Border.all(color: kLine2), borderRadius: BorderRadius.circular(12)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(s[0], style: GoogleFonts.courierPrime(fontWeight: FontWeight.bold, fontSize: 14, color: kBone)),
                    const SizedBox(height: 4),
                    Text(s[1], style: GoogleFonts.courierPrime(color: kAsh, fontSize: 13)),
                  ]),
                ),
              );
            }).toList());
          })
        ],
      ),
    );
  }

  Widget _buildMessage(ChatMessage msg, int index) {
    if (msg.role == 'u') {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          margin: const EdgeInsets.only(bottom: 22, left: 40), padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: const Color(0xFF140707), border: Border.all(color: kLine2), borderRadius: const BorderRadius.only(topLeft: Radius.circular(14), topRight: Radius.circular(14), bottomLeft: Radius.circular(14), bottomRight: Radius.circular(4))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(msg.text, style: GoogleFonts.courierPrime(color: kBone)),
            const SizedBox(height: 4),
            Text('~${msg.tokens} token', style: GoogleFonts.courierPrime(color: kMute, fontSize: 10)), // FITUR 13
          ]),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 22, right: 40),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(width: 30, height: 30, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: kLine2), color: const Color(0xFF0A0505)), child: Icon(Icons.change_history, color: widget.accent, size: 16)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (msg.hasTool && widget.settings.tools)
                  Container(
                    margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(color: kPanel, border: Border(left: BorderSide(color: widget.accent, width: 2))),
                    child: Row(children: [
                      Icon(Icons.circle, color: msg.isDone ? kAsh : widget.accent, size: 8),
                      const SizedBox(width: 10), Text(msg.toolLabel, style: GoogleFonts.courierPrime(color: kAsh, fontSize: 13)),
                    ]),
                  ),
                if (msg.text.isNotEmpty)
                  // FITUR 2: MARKDOWN
                  MarkdownBody(
                    data: msg.text,
                    styleSheet: MarkdownStyleSheet(
                      p: GoogleFonts.courierPrime(color: kBone, height: 1.5),
                      code: GoogleFonts.courierPrime(backgroundColor: kLine, color: Colors.white),
                      codeblockDecoration: BoxDecoration(color: const Color(0xFF0A0505), border: Border.all(color: kLine2), borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                if (msg.isLive && msg.text.isEmpty)
                  const Padding(padding: EdgeInsets.only(top: 8.0), child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: kAsh))),
                
                // FITUR 4, 6, 7: TTS, COPY, REGENERATE
                if (msg.text.isNotEmpty && !msg.isLive)
                  Row(
                    children: [
                      IconButton(icon: const Icon(Icons.copy, size: 16, color: kAsh), onPressed: () => Clipboard.setData(ClipboardData(text: msg.text))),
                      IconButton(icon: const Icon(Icons.volume_up, size: 16, color: kAsh), onPressed: () => _tts.speak(msg.text)),
                      IconButton(icon: const Icon(Icons.refresh, size: 16, color: kAsh), onPressed: () {
                        widget.chat.messages.removeLast();
                        if (widget.chat.messages.isNotEmpty) _send(widget.chat.messages.last.text);
                      }),
                      const Spacer(),
                      Text('~${msg.tokens} token', style: GoogleFonts.courierPrime(color: kMute, fontSize: 10)),
                    ],
                  )
              ],
            ),
          )
        ],
      ),
    );
  }
}

class AgentsView extends StatelessWidget {
  final bool isMobile; final VoidCallback onMenuTap;
  const AgentsView({super.key, required this.isMobile, required this.onMenuTap});
  @override
  Widget build(BuildContext context) {
    final agents = [
      {'n': 'Penulis Bayangan', 'd': 'Menyusun draf cerita dan naskah', 'on': true},
      {'n': 'Penelusur', 'd': 'Mencari dan merangkum sumber', 'on': true},
      {'n': 'Penjaga Kode', 'd': 'Meninjau perubahan kode dan celah keamanan', 'on': false},
    ];
    return Column(
      children: [
        Container(height: 58, padding: const EdgeInsets.symmetric(horizontal: 18), decoration: const BoxDecoration(color: Colors.black, border: Border(bottom: BorderSide(color: kLine))), child: Row(children: [
          if (isMobile) IconButton(icon: const Icon(Icons.menu, color: kAsh), onPressed: onMenuTap),
          Text('Agen', style: GoogleFonts.cinzel(fontWeight: FontWeight.bold, fontSize: 16, color: kBone)),
        ])),
        Expanded(child: ListView.builder(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28), itemCount: agents.length, itemBuilder: (context, i) {
          final a = agents[i];
          return Container(
            margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: kPanel, border: Border.all(color: kLine), borderRadius: BorderRadius.circular(12)),
            child: Row(children: [
              Icon(Icons.change_history, color: a['on'] == true ? kBlood : kMute, size: 26),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(a['n'] as String, style: GoogleFonts.cinzel(fontSize: 15, fontWeight: FontWeight.bold, color: kBone)),
                Text(a['d'] as String, style: GoogleFonts.courierPrime(color: kAsh, fontSize: 13)),
              ])),
              Switch(value: a['on'] as bool, activeColor: kBlood, onChanged: (v) {}),
            ]),
          );
        })),
      ],
    );
  }
}

class SettingsDialog extends StatefulWidget {
  final SettingsState settings; final Function(SettingsState) onChanged; final VoidCallback onClear;
  const SettingsDialog({super.key, required this.settings, required this.onChanged, required this.onClear});
  @override
  State<SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends State<SettingsDialog> {
  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: kPanel, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: const BorderSide(color: kLine2)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(22.0),
        child: Column(
          mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pengaturan', style: GoogleFonts.cinzel(fontSize: 19, fontWeight: FontWeight.bold, color: kBone)),
            const SizedBox(height: 16),
            // WARNA
            Text('Warna Aksen', style: GoogleFonts.courierPrime(color: kBone)),
            Row(children: ['merah', 'biru', 'hijau', 'ungu'].map((c) {
              bool active = widget.settings.accentColor == c;
              return GestureDetector(
                onTap: () { widget.settings.accentColor = c; widget.onChanged(widget.settings); setState(() {}); },
                child: Container(margin: const EdgeInsets.only(right: 8, top: 8), width: 30, height: 30, decoration: BoxDecoration(color: getAccent(c), shape: BoxShape.circle, border: Border.all(color: active ? Colors.white : Colors.transparent, width: 2))),
              );
            }).toList()),
            const SizedBox(height: 16),
            // TEMPERATURE
            Text('Kreativitas AI (Temperature: ${widget.settings.temperature.toStringAsFixed(1)})', style: GoogleFonts.courierPrime(color: kBone)),
            Slider(value: widget.settings.temperature, min: 0, max: 1, activeColor: getAccent(widget.settings.accentColor), onChanged: (v) { widget.settings.temperature = v; widget.onChanged(widget.settings); setState(() {}); }),
            // SYSTEM PROMPT
            Text('Instruksi Sistem (System Prompt)', style: GoogleFonts.courierPrime(color: kBone)),
            TextField(
              controller: TextEditingController(text: widget.settings.systemPrompt),
              style: GoogleFonts.courierPrime(color: kAsh, fontSize: 13),
              maxLines: 2,
              decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
              onChanged: (v) { widget.settings.systemPrompt = v; widget.onChanged(widget.settings); },
            ),
            const Divider(color: kLine, height: 30),
            // TOGGLES
            _toggle('Kabut bergerak', widget.settings.fog, (v) { widget.settings.fog = v; widget.onChanged(widget.settings); setState(() {}); }),
            _toggle('Respons bertahap', widget.settings.stream, (v) { widget.settings.stream = v; widget.onChanged(widget.settings); setState(() {}); }),
            _toggle('Tampilkan proses', widget.settings.tools, (v) { widget.settings.tools = v; widget.onChanged(widget.settings); setState(() {}); }),
            const SizedBox(height: 16),
            SizedBox(width: double.infinity, child: OutlinedButton(style: OutlinedButton.styleFrom(side: const BorderSide(color: kLine2)), onPressed: () => Navigator.pop(context), child: Text('Selesai', style: GoogleFonts.courierPrime(color: kBone)))),
            const SizedBox(height: 10),
            // FITUR 15: CLEAR DATA
            SizedBox(width: double.infinity, child: OutlinedButton(style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.red)), onPressed: () { widget.onClear(); Navigator.pop(context); }, child: Text('Hapus Semua Data', style: GoogleFonts.courierPrime(color: Colors.red)))),
          ],
        ),
      ),
    );
  }

  Widget _toggle(String title, bool value, Function(bool) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(title, style: GoogleFonts.courierPrime(color: kBone, fontSize: 14)),
        Switch(value: value, activeColor: getAccent(widget.settings.accentColor), onChanged: onChanged),
      ]),
    );
  }
}
