import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_highlight/flutter_highlight.dart';
import 'package:flutter_highlight/themes/monokai-sublime.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:share_plus/share_plus.dart';
import 'package:vibration/vibration.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'theme.dart';
import 'models.dart';
import 'ai_service.dart';
import 'services.dart';
import 'splash_screen.dart';
import 'lock_screen.dart';
import 'l10n.dart';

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
  bool _isUnlocked = false;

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
        settings.language = s['language'] ?? 'id';
        settings.autoPlayTTS = s['autoPlayTTS'] ?? false;
        settings.typingSpeed = s['typingSpeed'] ?? 15.0;
        settings.pinCode = s['pinCode'] ?? '';
        _isUnlocked = settings.pinCode.isEmpty;
      });
    } else {
      chats = [ChatSession(title: 'Obrolan Baru', messages: [])];
      _isUnlocked = true;
    }
    setState(() => _isLoading = false);
  }

  void _save() => StorageService.saveData(chats, settings);

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(backgroundColor: Colors.black, body: Center(child: CircularProgressIndicator(color: kBlood)));
    
    if (_showSplash) {
      return MaterialApp(
        theme: getDarkTheme(), debugShowCheckedModeBanner: false,
        home: SplashScreen(onEnter: () => setState(() => _showSplash = false)),
      );
    }

    if (!_isUnlocked) {
      return MaterialApp(
        theme: getDarkTheme(), debugShowCheckedModeBanner: false,
        home: LockScreen(correctPin: settings.pinCode, onUnlock: () => setState(() => _isUnlocked = true)),
      );
    }
    
    return MaterialApp(
      title: 'Dukexclod', theme: getDarkTheme(), debugShowCheckedModeBanner: false,
      home: MainLayout(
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
  String searchQuery = '';
  Color get accent => getAccent(widget.settings.accentColor);
  String get lang => widget.settings.language;

  void _newChat() {
    setState(() {
      widget.chats.insert(0, ChatSession(title: L10n.t('new_chat', lang), messages: []));
      currentChatIndex = 0; currentView = 'chat'; isSidebarOpen = false;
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
              if (!isMobile) SizedBox(width: 280, child: _buildSidebar()),
              Expanded(
                child: currentView == 'chat'
                    ? ChatView(
                        chat: widget.chats[currentChatIndex], settings: widget.settings,
                        onUpdate: widget.onChatsChanged, isMobile: isMobile,
                        onMenuTap: () => setState(() => isSidebarOpen = true),
                        onOpenSettings: () => _showSettings(context), accent: accent,
                      )
                    : AgentsView(isMobile: isMobile, onMenuTap: () => setState(() => isSidebarOpen = true)),
              ),
            ],
          ),
          if (isMobile && isSidebarOpen) ...[
            GestureDetector(onTap: () => setState(() => isSidebarOpen = false), child: Container(color: Colors.black54)),
            Positioned(left: 0, top: 0, bottom: 0, child: SizedBox(width: 280, child: _buildSidebar())),
          ],
        ],
      ),
    );
  }

  Widget _buildSidebar() {
    final filteredChats = widget.chats.where((c) => c.title.toLowerCase().contains(searchQuery.toLowerCase())).toList();
    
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
            onPressed: _newChat, child: Text(L10n.t('new_chat', lang), style: GoogleFonts.courierPrime(color: kBone)),
          ))),
          const SizedBox(height: 10),
          // FITUR 3: PENCARIAN
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14.0),
            child: TextField(
              style: GoogleFonts.courierPrime(color: kBone, fontSize: 13),
              decoration: InputDecoration(
                hintText: L10n.t('search', lang), hintStyle: GoogleFonts.courierPrime(color: kMute, fontSize: 13),
                prefixIcon: const Icon(Icons.search, color: kMute, size: 16),
                filled: true, fillColor: kBg, isDense: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: kLine2)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: kLine2)),
              ),
              onChanged: (v) => setState(() => searchQuery = v),
            ),
          ),
          const SizedBox(height: 10),
          ListTile(leading: Icon(Icons.chat_bubble_outline, color: currentView == 'chat' ? accent : kAsh, size: 20), title: Text(L10n.t('chat', lang), style: GoogleFonts.courierPrime(color: currentView == 'chat' ? kBone : kAsh, fontSize: 14)), onTap: () => setState(() { currentView = 'chat'; isSidebarOpen = false; })),
          ListTile(leading: Icon(Icons.smart_toy_outlined, color: currentView == 'agents' ? accent : kAsh, size: 20), title: Text(L10n.t('agents', lang), style: GoogleFonts.courierPrime(color: currentView == 'agents' ? kBone : kAsh, fontSize: 14)), onTap: () => setState(() { currentView = 'agents'; isSidebarOpen = false; })),
          ListTile(leading: const Icon(Icons.settings_outlined, color: kAsh, size: 20), title: Text(L10n.t('settings', lang), style: GoogleFonts.courierPrime(color: kAsh, fontSize: 14)), onTap: () { setState(() => isSidebarOpen = false); _showSettings(context); }),
          Padding(padding: const EdgeInsets.only(left: 18, top: 16, bottom: 8), child: Text(L10n.t('history', lang), style: GoogleFonts.courierPrime(color: kMute, fontSize: 12))),
          
          Expanded(child: ListView.builder(
            itemCount: filteredChats.length,
            itemBuilder: (context, i) {
              final chat = filteredChats[i];
              final realIndex = widget.chats.indexOf(chat);
              bool active = realIndex == currentChatIndex && currentView == 'chat';
              return ListTile(
                title: Text(chat.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: GoogleFonts.courierPrime(color: active ? kBone : kAsh, fontSize: 14)),
                tileColor: active ? const Color(0xFF150707) : Colors.transparent,
                shape: Border(left: BorderSide(color: active ? accent : Colors.transparent, width: 2)),
                onTap: () => setState(() { currentChatIndex = realIndex; currentView = 'chat'; isSidebarOpen = false; }),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  // FITUR 4: PIN
                  IconButton(icon: Icon(chat.isPinned ? Icons.push_pin : Icons.push_pin_outlined, color: chat.isPinned ? accent : kMute, size: 16), onPressed: () { chat.isPinned = !chat.isPinned; widget.onChatsChanged(); setState(() {}); }),
                  // FITUR 5: DELETE
                  IconButton(icon: const Icon(Icons.delete_outline, color: kMute, size: 16), onPressed: () {
                    setState(() { widget.chats.removeAt(realIndex); if (currentChatIndex >= widget.chats.length) currentChatIndex = max(0, widget.chats.length - 1); });
                    widget.onChatsChanged();
                  }),
                ]),
              );
            },
          )),
          ListTile(leading: Icon(Icons.share, color: kAsh, size: 20), title: Text(L10n.t('export', lang), style: GoogleFonts.courierPrime(color: kAsh, fontSize: 14)), onTap: () {
            final chat = widget.chats[currentChatIndex];
            String text = chat.messages.map((m) => '${m.role == 'u' ? 'Anda' : 'AI'}: ${m.text}').join('\n\n');
            Share.share(text, subject: chat.title);
          }),
          const Divider(color: kLine),
          Padding(padding: const EdgeInsets.all(16.0), child: Row(children: [
            CircleAvatar(backgroundColor: const Color(0xFF140707), child: Text('A', style: GoogleFonts.cinzel(color: kBone))),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(L10n.t('you', lang), style: GoogleFonts.courierPrime(color: kBone, fontSize: 14)),
              Row(children: [Icon(Icons.circle, color: accent, size: 8), const SizedBox(width: 6), Text(L10n.t('connected', lang), style: GoogleFonts.courierPrime(color: kAsh, fontSize: 12))]),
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

  const ChatView({super.key, required this.chat, required this.settings, required this.onUpdate, required this.isMobile, required this.onMenuTap, required this.onOpenSettings, required this.accent});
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
  bool _isOnline = true;
  StreamSubscription? _connectivitySub;

  String get lang => widget.settings.language;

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

    // FITUR 10: INDIKATOR OFFLINE
    _connectivitySub = Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> result) {
      setState(() => _isOnline = result.isNotEmpty && result.first != ConnectivityResult.none);
    });
  }

  @override
  void dispose() {
    _connectivitySub?.cancel();
    super.dispose();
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
    if (text.trim().isEmpty || _busy || !_isOnline) return;
    Vibration.vibrate(duration: 50);
    final chat = widget.chat;
    if (chat.messages.isEmpty) chat.title = text.length > 38 ? '${text.substring(0, 38)}...' : text;

    setState(() {
      chat.messages.add(ChatMessage(role: 'u', text: text, tokens: text.length ~/ 4, isImagePrompt: widget.settings.isImageMode));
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
      // FITUR 13: KECEPATAN KETIK
      int delay = (1000 / widget.settings.typingSpeed).round();
      for (int i = 0; i < fullText.length; i += 2) {
        current = fullText.substring(0, min(i + 2, fullText.length));
        setState(() => chat.messages.last.text = current);
        widget.onUpdate(); _scrollToBottom();
        await Future.delayed(Duration(milliseconds: max(1, delay)));
      }
    }

    setState(() { chat.messages.last.text = fullText; chat.messages.last.isLive = false; _busy = false; });
    widget.onUpdate(); _scrollToBottom();

    // FITUR 8: AUTO PLAY TTS
    if (widget.settings.autoPlayTTS) {
      _tts.speak(fullText);
    }
  }

  void _editMessage(int index) {
    TextEditingController editCtrl = TextEditingController(text: widget.chat.messages[index].text);
    showDialog(context: context, builder: (context) => AlertDialog(
      backgroundColor: kPanel, title: Text('Edit Pesan', style: GoogleFonts.cinzel(color: kBone)),
      content: TextField(controller: editCtrl, maxLines: null, style: GoogleFonts.courierPrime(color: kBone), decoration: const InputDecoration(border: OutlineInputBorder())),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text('Batal', style: GoogleFonts.courierPrime(color: kAsh))),
        TextButton(onPressed: () {
          setState(() {
            widget.chat.messages[index].text = editCtrl.text;
            // Hapus pesan setelahnya untuk regenerate
            if (index + 1 < widget.chat.messages.length) widget.chat.messages.removeRange(index + 1, widget.chat.messages.length);
          });
          Navigator.pop(context);
          _send(editCtrl.text);
        }, child: Text('Kirim Ulang', style: GoogleFonts.courierPrime(color: widget.accent))),
      ],
    ));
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
          if (!_isOnline) Container(
            width: double.infinity, padding: const EdgeInsets.all(8), color: Colors.red,
            child: Text(L10n.t('offline', lang), textAlign: TextAlign.center, style: GoogleFonts.courierPrime(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
          Container(
            height: 58, padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: const BoxDecoration(color: Colors.black, border: Border(bottom: BorderSide(color: kLine))),
            child: Row(
              children: [
                if (widget.isMobile) IconButton(icon: const Icon(Icons.menu, color: kAsh), onPressed: widget.onMenuTap),
                Expanded(child: Text(widget.chat.title, style: GoogleFonts.cinzel(fontWeight: FontWeight.bold, fontSize: 16, color: kBone), overflow: TextOverflow.ellipsis)),
                if (!widget.isMobile) ...[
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
                        decoration: InputDecoration(
                          hintText: widget.settings.isImageMode ? 'Deskripsikan gambar yang ingin dibuat...' : L10n.t('type_msg', lang),
                          hintStyle: GoogleFonts.courierPrime(color: kMute), border: InputBorder.none, isDense: true,
                          prefixIcon: widget.settings.isImageMode ? Icon(Icons.image, color: widget.accent) : null,
                        ),
                        onSubmitted: (v) => _send(v),
                      ),
                      Row(
                        children: [
                          // FITUR 7: MODE GAMBAR
                          IconButton(
                            icon: Icon(Icons.image, color: widget.settings.isImageMode ? widget.accent : kAsh),
                            onPressed: () { setState(() => widget.settings.isImageMode = !widget.settings.isImageMode); widget.onUpdate(); },
                          ),
                          _modeBtn('Cepat', 'cepat'), const SizedBox(width: 6), _modeBtn('Mendalam', 'mendalam'),
                          const Spacer(),
                          IconButton(icon: Icon(_isListening ? Icons.mic : Icons.mic_none, color: _isListening ? widget.accent : kAsh), onPressed: _listen),
                          GestureDetector(
                            onTap: () => _send(_controller.text),
                            child: Container(width: 36, height: 36, decoration: BoxDecoration(color: _isOnline ? widget.accent : kMute, borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.arrow_upward, color: Colors.white, size: 20)),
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
        child: GestureDetector(
          onLongPress: () => _editMessage(index), // FITUR 11: EDIT PESAN
          child: Container(
            margin: const EdgeInsets.only(bottom: 22, left: 40), padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: const Color(0xFF140707), border: Border.all(color: kLine2), borderRadius: const BorderRadius.only(topLeft: Radius.circular(14), topRight: Radius.circular(14), bottomLeft: Radius.circular(14), bottomRight: Radius.circular(4))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              if (msg.isImagePrompt) Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.image, color: widget.accent, size: 14), const SizedBox(width: 4), Text('Image Prompt', style: GoogleFonts.courierPrime(color: widget.accent, fontSize: 10))]),
              Text(msg.text, style: GoogleFonts.courierPrime(color: kBone)),
              const SizedBox(height: 4),
              Text('~${msg.tokens} token', style: GoogleFonts.courierPrime(color: kMute, fontSize: 10)),
            ]),
          ),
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
                  // FITUR 2 & 12: SYNTAX HIGHLIGHT & TABEL
                  MarkdownBody(
                    data: msg.text,
                    styleSheet: MarkdownStyleSheet(
                      p: GoogleFonts.courierPrime(color: kBone, height: 1.5),
                      tableBody: GoogleFonts.courierPrime(color: kBone, fontSize: 13),
                      tableHead: GoogleFonts.courierPrime(color: kBone, fontWeight: FontWeight.bold),
                      tableBorder: TableBorder.all(color: kLine2),
                    ),
                    builders: {
                      'code': CodeElementBuilder(),
                    },
                  ),
                // FITUR 14: TYPING INDICATOR (ANIMASI TITIK)
                if (msg.isLive && msg.text.isEmpty)
                  Padding(padding: const EdgeInsets.only(top: 8.0), child: Row(children: List.generate(3, (i) => _dot(i)))),
                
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
                      // FITUR 15: BERSIHKAN KONTEKS
                      TextButton(
                        onPressed: () { setState(() => widget.chat.messages.clear()); widget.onUpdate(); },
                        child: Text('Hapus Konteks', style: GoogleFonts.courierPrime(color: kMute, fontSize: 10)),
                      ),
                    ],
                  )
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _dot(int index) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(right: 4),
      width: 6, height: 6,
      decoration: BoxDecoration(shape: BoxShape.circle, color: widget.accent),
    );
  }
}

// FITUR 2: BUILDER KODE WARNA-WARNI
class CodeElementBuilder extends MarkdownElementBuilder {
  @override
  Widget visitElementAfter(md.Element element, TextStyle? preferredStyle) {
    String code = element.textContent;
    String lang = '';
    if (element.attributes['class'] != null) {
      lang = element.attributes['class']!.replaceAll('language-', '');
    }
    return HighlightView(
      code,
      language: lang.isEmpty ? 'dart' : lang,
      theme: monokaiSublimeTheme,
      padding: const EdgeInsets.all(12),
      textStyle: const TextStyle(fontFamily: 'Courier'),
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
  late String tempPin;

  @override
  void initState() {
    super.initState();
    tempPin = widget.settings.pinCode;
  }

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
            // FITUR 1: MULTI-BAHASA
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Bahasa', style: GoogleFonts.courierPrime(color: kBone)),
              DropdownButton<String>(
                value: widget.settings.language, dropdownColor: kPanel, underline: const SizedBox(),
                items: ['id', 'en'].map((v) => DropdownMenuItem(value: v, child: Text(v == 'id' ? 'Indonesia' : 'English', style: GoogleFonts.courierPrime(color: kBone)))).toList(),
                onChanged: (v) { widget.settings.language = v!; widget.onChanged(widget.settings); setState(() {}); },
              ),
            ]),
            const SizedBox(height: 16),
            // FITUR 6: PERSONA AI
            Text('Persona AI Instan', style: GoogleFonts.courierPrime(color: kBone)),
            Wrap(spacing: 8, children: [
              _personaBtn('Programmer', 'Kamu adalah programmer ahli. Berikan kode yang bersih dan efisien.'),
              _personaBtn('Penulis', 'Kamu adalah penulis kreatif. Gunakan bahasa yang indah.'),
              _personaBtn('Analis', 'Kamu adalah analis data. Berikan jawaban berbasis logika.'),
            ]),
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
            // FITUR 9: PIN LOCK
            Text('Kunci Aplikasi (PIN 4 Digit)', style: GoogleFonts.courierPrime(color: kBone)),
            TextField(
              controller: TextEditingController(text: tempPin), maxLength: 4, keyboardType: TextInputType.number,
              style: GoogleFonts.courierPrime(color: kBone),
              decoration: const InputDecoration(hintText: 'Kosongkan jika tidak ingin dikunci', border: OutlineInputBorder(), isDense: true),
              onChanged: (v) { tempPin = v; widget.settings.pinCode = v; widget.onChanged(widget.settings); },
            ),
            const SizedBox(height: 16),
            // TEMPERATURE
            Text('Kreativitas AI (Temperature: ${widget.settings.temperature.toStringAsFixed(1)})', style: GoogleFonts.courierPrime(color: kBone)),
            Slider(value: widget.settings.temperature, min: 0, max: 1, activeColor: getAccent(widget.settings.accentColor), onChanged: (v) { widget.settings.temperature = v; widget.onChanged(widget.settings); setState(() {}); }),
            // KECEPATAN KETIK
            Text('Kecepatan Ketik AI', style: GoogleFonts.courierPrime(color: kBone)),
            Slider(value: widget.settings.typingSpeed, min: 5, max: 50, activeColor: getAccent(widget.settings.accentColor), onChanged: (v) { widget.settings.typingSpeed = v; widget.onChanged(widget.settings); setState(() {}); }),
            const Divider(color: kLine, height: 30),
            // TOGGLES
            _toggle('Auto-play Suara AI', widget.settings.autoPlayTTS, (v) { widget.settings.autoPlayTTS = v; widget.onChanged(widget.settings); setState(() {}); }),
            _toggle('Kabut bergerak', widget.settings.fog, (v) { widget.settings.fog = v; widget.onChanged(widget.settings); setState(() {}); }),
            _toggle('Respons bertahap', widget.settings.stream, (v) { widget.settings.stream = v; widget.onChanged(widget.settings); setState(() {}); }),
            _toggle('Tampilkan proses', widget.settings.tools, (v) { widget.settings.tools = v; widget.onChanged(widget.settings); setState(() {}); }),
            const SizedBox(height: 16),
            SizedBox(width: double.infinity, child: OutlinedButton(style: OutlinedButton.styleFrom(side: const BorderSide(color: kLine2)), onPressed: () => Navigator.pop(context), child: Text('Selesai', style: GoogleFonts.courierPrime(color: kBone)))),
            const SizedBox(height: 10),
            SizedBox(width: double.infinity, child: OutlinedButton(style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.red)), onPressed: () { widget.onClear(); Navigator.pop(context); }, child: Text('Hapus Semua Data', style: GoogleFonts.courierPrime(color: Colors.red)))),
          ],
        ),
      ),
    );
  }

  Widget _personaBtn(String label, String prompt) {
    return ActionChip(
      label: Text(label, style: GoogleFonts.courierPrime(color: kBone, fontSize: 12)),
      backgroundColor: kBg, side: const BorderSide(color: kLine2),
      onPressed: () { widget.settings.systemPrompt = prompt; widget.onChanged(widget.settings); setState(() {}); },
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
