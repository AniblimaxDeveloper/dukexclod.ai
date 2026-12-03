import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'theme.dart';
import 'models.dart';
import 'ai_service.dart';
import 'splash_screen.dart';

void main() => runApp(const DukexclodApp());

class DukexclodApp extends StatefulWidget {
  const DukexclodApp({super.key});
  @override
  State<DukexclodApp> createState() => _DukexclodAppState();
}

class _DukexclodAppState extends State<DukexclodApp> {
  SettingsState settings = SettingsState();
  bool _showSplash = true;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dukexclod',
      theme: getDarkTheme(),
      debugShowCheckedModeBanner: false,
      home: _showSplash
          ? SplashScreen(onEnter: () => setState(() => _showSplash = false))
          : MainLayout(
              settings: settings,
              onSettingsChanged: (s) => setState(() => settings = s),
            ),
    );
  }
}

class MainLayout extends StatefulWidget {
  final SettingsState settings;
  final Function(SettingsState) onSettingsChanged;
  const MainLayout({super.key, required this.settings, required this.onSettingsChanged});
  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  List<ChatSession> chats = [
    ChatSession(title: 'Rencana rilis Dukexclod', messages: [
      ChatMessage(role: 'u', text: 'Buatkan rencana rilis Dukexclod untuk dua minggu ke depan.'),
      ChatMessage(role: 'a', text: 'Tentu. Saya pecah jadi tiga bagian: persiapan, uji coba tertutup, lalu rilis publik. Minggu pertama fokus pada stabilitas dan splash screen. Minggu kedua untuk uji coba bersama beberapa pengguna.'),
    ]),
    ChatSession(title: 'Cerita rumah tua di Bogor', messages: []),
    ChatSession(title: 'Debug fungsi login', messages: []),
    ChatSession(title: 'Ide ikon untuk aplikasi', messages: []),
  ];
  int currentChatIndex = 0;
  bool isSidebarOpen = false;
  String currentView = 'chat';

  void _newChat() {
    setState(() {
      chats.insert(0, ChatSession(title: 'Obrolan baru', messages: []));
      currentChatIndex = 0;
      currentView = 'chat';
      if (MediaQuery.of(context).size.width < 860) isSidebarOpen = false;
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
              if (!isMobile)
                SizedBox(
                  width: 262,
                  child: Sidebar(
                    chats: chats,
                    currentIndex: currentChatIndex,
                    onSelectChat: (i) => setState(() { currentChatIndex = i; currentView = 'chat'; }),
                    onNewChat: _newChat,
                    onOpenSettings: () => _showSettings(context),
                    currentView: currentView,
                    onViewChange: (v) => setState(() => currentView = v),
                  ),
                ),
              Expanded(
                child: currentView == 'chat'
                    ? ChatView(
                        chat: chats[currentChatIndex],
                        settings: widget.settings,
                        onUpdate: () => setState(() {}),
                        isMobile: isMobile,
                        onMenuTap: () => setState(() => isSidebarOpen = true),
                        onOpenSettings: () => _showSettings(context),
                      )
                    : AgentsView(isMobile: isMobile, onMenuTap: () => setState(() => isSidebarOpen = true)),
              ),
            ],
          ),
          if (isMobile && isSidebarOpen) ...[
            GestureDetector(
              onTap: () => setState(() => isSidebarOpen = false),
              child: Container(color: Colors.black54),
            ),
            Positioned(
              left: 0, top: 0, bottom: 0,
              child: SizedBox(
                width: 272,
                child: Sidebar(
                  chats: chats,
                  currentIndex: currentChatIndex,
                  onSelectChat: (i) => setState(() { currentChatIndex = i; currentView = 'chat'; isSidebarOpen = false; }),
                  onNewChat: _newChat,
                  onOpenSettings: () { setState(() => isSidebarOpen = false); _showSettings(context); },
                  currentView: currentView,
                  onViewChange: (v) { setState(() => currentView = v); setState(() => isSidebarOpen = false); },
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showSettings(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => SettingsDialog(
        settings: widget.settings,
        onChanged: (s) { widget.onSettingsChanged(s); setState(() {}); },
      ),
    );
  }

  Widget _buildBackground() {
    double fogOpacity = 0.28;
    if (widget.settings.mood == 'redup') fogOpacity = 0.1;
    if (widget.settings.mood == 'abiss') fogOpacity = 0.55;

    return Positioned.fill(
      child: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0.75, -0.5),
            radius: 1.2,
            colors: [kBlood.withOpacity(widget.settings.fog ? fogOpacity : 0), Colors.black],
          ),
        ),
      ),
    );
  }
}

// ==================== SIDEBAR ====================
class Sidebar extends StatelessWidget {
  final List<ChatSession> chats;
  final int currentIndex;
  final Function(int) onSelectChat;
  final VoidCallback onNewChat;
  final VoidCallback onOpenSettings;
  final String currentView;
  final Function(String) onViewChange;

  const Sidebar({super.key, required this.chats, required this.currentIndex, required this.onSelectChat, required this.onNewChat, required this.onOpenSettings, required this.currentView, required this.onViewChange});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(color: kPanel, border: Border(right: BorderSide(color: kLine))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(18.0),
            child: Row(
              children: [
                const Icon(Icons.change_history, color: kGlow, size: 24),
                const SizedBox(width: 10),
                Text('Dukexclod', style: GoogleFonts.cinzel(fontWeight: FontWeight.bold, fontSize: 18, letterSpacing: 2, color: kBone)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF140404),
                  side: const BorderSide(color: kBlood),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: onNewChat,
                child: Text('Obrolan baru', style: GoogleFonts.courierPrime(color: kBone)),
              ),
            ),
          ),
          const SizedBox(height: 20),
          _navItem('Obrolan', 'chat', Icons.chat_bubble_outline),
          _navItem('Agen', 'agents', Icons.smart_toy_outlined),
          ListTile(
            leading: const Icon(Icons.settings_outlined, color: kAsh, size: 20),
            title: Text('Pengaturan', style: GoogleFonts.courierPrime(color: kAsh, fontSize: 14)),
            onTap: onOpenSettings,
          ),
          Padding(
            padding: const EdgeInsets.only(left: 18, top: 16, bottom: 8),
            child: Text('Riwayat', style: GoogleFonts.courierPrime(color: kMute, fontSize: 12)),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: chats.length,
              itemBuilder: (context, i) {
                bool active = i == currentIndex && currentView == 'chat';
                return ListTile(
                  title: Text(chats[i].title, maxLines: 1, overflow: TextOverflow.ellipsis, style: GoogleFonts.courierPrime(color: active ? kBone : kAsh, fontSize: 14)),
                  tileColor: active ? const Color(0xFF150707) : Colors.transparent,
                  shape: const Border(left: BorderSide(color: kBlood, width: 2)),
                  onTap: () => onSelectChat(i),
                );
              },
            ),
          ),
          const Divider(color: kLine),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                CircleAvatar(backgroundColor: const Color(0xFF140707), child: Text('A', style: GoogleFonts.cinzel(color: kBone))),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Anda', style: GoogleFonts.courierPrime(color: kBone, fontSize: 14)),
                    Row(
                      children: [
                        const Icon(Icons.circle, color: kGlow, size: 8),
                        const SizedBox(width: 6),
                        Text('Terhubung', style: GoogleFonts.courierPrime(color: kAsh, fontSize: 12)),
                      ],
                    )
                  ],
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _navItem(String title, String view, IconData icon) {
    bool active = currentView == view;
    return ListTile(
      leading: Icon(icon, color: active ? kGlow : kAsh, size: 20),
      title: Text(title, style: GoogleFonts.courierPrime(color: active ? kBone : kAsh, fontSize: 14)),
      onTap: () => onViewChange(view),
      tileColor: active ? const Color(0xFF150707) : Colors.transparent,
    );
  }
}

// ==================== CHAT VIEW ====================
class ChatView extends StatefulWidget {
  final ChatSession chat;
  final SettingsState settings;
  final VoidCallback onUpdate;
  final bool isMobile;
  final VoidCallback onMenuTap;
  final VoidCallback onOpenSettings;

  const ChatView({super.key, required this.chat, required this.settings, required this.onUpdate, required this.isMobile, required this.onMenuTap, required this.onOpenSettings});
  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scroll = ScrollController();
  bool _busy = false;
  String _mode = 'cepat';

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    });
  }

  Future<void> _send(String text) async {
    if (text.trim().isEmpty || _busy) return;
    final chat = widget.chat;
    if (chat.messages.isEmpty) chat.title = text.length > 38 ? '${text.substring(0, 38)}...' : text;

    setState(() {
      chat.messages.add(ChatMessage(role: 'u', text: text));
      chat.messages.add(ChatMessage(
        role: 'a', text: '', isLive: true, hasTool: true,
        toolLabel: _mode == 'mendalam' ? 'Menelusuri lebih dalam' : 'Memproses permintaan',
        isDone: false,
      ));
      _busy = true;
      _controller.clear();
    });
    _scrollToBottom();
    widget.onUpdate();

    final fullText = await AIService.sendMessage(text, _mode);

    setState(() {
      chat.messages.last.isDone = true;
      chat.messages.last.toolLabel = _mode == 'mendalam' ? 'Menelusuri tiga sumber, selesai' : 'Permintaan diproses, selesai';
    });
    widget.onUpdate();

    if (widget.settings.stream) {
      String current = "";
      for (int i = 0; i < fullText.length; i += 2) {
        current = fullText.substring(0, min(i + 2, fullText.length));
        setState(() => chat.messages.last.text = current);
        widget.onUpdate();
        _scrollToBottom();
        await Future.delayed(const Duration(milliseconds: 18));
      }
    }

    setState(() {
      chat.messages.last.text = fullText;
      chat.messages.last.isLive = false;
      _busy = false;
    });
    widget.onUpdate();
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 58,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: const BoxDecoration(color: Colors.black, border: Border(bottom: BorderSide(color: kLine))),
          child: Row(
            children: [
              if (widget.isMobile) IconButton(icon: const Icon(Icons.menu, color: kAsh), onPressed: widget.onMenuTap),
              Expanded(child: Text(widget.chat.title, style: GoogleFonts.cinzel(fontWeight: FontWeight.bold, fontSize: 16, color: kBone), overflow: TextOverflow.ellipsis)),
              if (!widget.isMobile)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(border: Border.all(color: kLine2), borderRadius: BorderRadius.circular(20)),
                  child: Row(
                    children: [
                      const Icon(Icons.circle, color: kGlow, size: 8),
                      const SizedBox(width: 8),
                      Text('Dukexclod Abiss 1', style: GoogleFonts.courierPrime(color: kAsh, fontSize: 12)),
                    ],
                  ),
                ),
              if (!widget.isMobile) ...[
                const SizedBox(width: 12),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(side: const BorderSide(color: kLine2), minimumSize: const Size(60, 36)),
                  onPressed: widget.onOpenSettings,
                  child: Text('Atur', style: GoogleFonts.courierPrime(color: kAsh, fontSize: 13)),
                )
              ]
            ],
          ),
        ),
        Expanded(
          child: widget.chat.messages.isEmpty
              ? _buildHero()
              : ListView.builder(
                  controller: _scroll,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
                  itemCount: widget.chat.messages.length,
                  itemBuilder: (context, i) => _buildMessage(widget.chat.messages[i]),
                ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          color: Colors.black,
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: kPanel,
                  border: Border.all(color: kLine2),
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Column(
                  children: [
                    TextField(
                      controller: _controller,
                      maxLines: null,
                      style: GoogleFonts.courierPrime(color: kBone),
                      decoration: InputDecoration(
                        hintText: 'Tulis pesanmu di sini...',
                        hintStyle: GoogleFonts.courierPrime(color: kMute),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                      onSubmitted: (v) => _send(v),
                    ),
                    Row(
                      children: [
                        _modeBtn('Cepat', 'cepat'),
                        const SizedBox(width: 6),
                        _modeBtn('Mendalam', 'mendalam'),
                        const Spacer(),
                        GestureDetector(
                          onTap: () => _send(_controller.text),
                          child: Container(
                            width: 36, height: 36,
                            decoration: BoxDecoration(color: kBlood, borderRadius: BorderRadius.circular(10)),
                            child: const Icon(Icons.arrow_upward, color: Colors.white, size: 20),
                          ),
                        )
                      ],
                    )
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text('Enter untuk kirim, Shift + Enter untuk baris baru. Dukexclod bisa keliru, jadi periksa hal penting.', style: GoogleFonts.courierPrime(color: kMute, fontSize: 12), textAlign: TextAlign.center),
            ],
          ),
        )
      ],
    );
  }

  Widget _modeBtn(String label, String value) {
    bool active = _mode == value;
    return GestureDetector(
      onTap: () => setState(() => _mode = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF1A0606) : Colors.transparent,
          border: Border.all(color: active ? kBlood : kLine2),
          borderRadius: BorderRadius.circular(20),
        ),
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
          const Icon(Icons.change_history, color: kGlow, size: 88),
          const SizedBox(height: 20),
          Text('Apa yang kamu cari di dalam kegelapan?', textAlign: TextAlign.center, style: GoogleFonts.cinzel(fontSize: 26, fontWeight: FontWeight.bold, letterSpacing: 1.2, color: kBone)),
          const SizedBox(height: 12),
          Text('Tanyakan apa saja. Saya membaca, menulis, dan menelusuri, lalu memperlihatkan setiap langkahnya.', textAlign: TextAlign.center, style: GoogleFonts.courierPrime(color: kAsh)),
          const SizedBox(height: 30),
          LayoutBuilder(
            builder: (context, constraints) {
              bool isWide = constraints.maxWidth > 520;
              return Wrap(
                spacing: 10, runSpacing: 10,
                children: suggestions.map((s) {
                  return GestureDetector(
                    onTap: () => _send(s[0]),
                    child: Container(
                      width: isWide ? (constraints.maxWidth - 10) / 2 : constraints.maxWidth,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: kPanel, border: Border.all(color: kLine2), borderRadius: BorderRadius.circular(12)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s[0], style: GoogleFonts.courierPrime(fontWeight: FontWeight.bold, fontSize: 14, color: kBone)),
                          const SizedBox(height: 4),
                          Text(s[1], style: GoogleFonts.courierPrime(color: kAsh, fontSize: 13)),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          )
        ],
      ),
    );
  }

  Widget _buildMessage(ChatMessage msg) {
    if (msg.role == 'u') {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          margin: const EdgeInsets.only(bottom: 22, left: 40),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF140707),
            border: Border.all(color: kLine2),
            borderRadius: const BorderRadius.only(topLeft: Radius.circular(14), topRight: Radius.circular(14), bottomLeft: Radius.circular(14), bottomRight: Radius.circular(4)),
          ),
          child: Text(msg.text, style: GoogleFonts.courierPrime(color: kBone)),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 22, right: 40),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30, height: 30,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: kLine2), color: const Color(0xFF0A0505)),
            child: const Icon(Icons.change_history, color: kGlow, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (msg.hasTool && widget.settings.tools)
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: const BoxDecoration(
                      color: kPanel, border: Border(left: BorderSide(color: kBlood, width: 2)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.circle, color: msg.isDone ? kAsh : kGlow, size: 8),
                        const SizedBox(width: 10),
                        Text(msg.toolLabel, style: GoogleFonts.courierPrime(color: kAsh, fontSize: 13)),
                      ],
                    ),
                  ),
                if (msg.text.isNotEmpty)
                  Text(msg.text, style: GoogleFonts.courierPrime(color: kBone, height: 1.5)),
                if (msg.isLive && msg.text.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 8.0),
                    child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: kGlow)),
                  )
              ],
            ),
          )
        ],
      ),
    );
  }
}

// ==================== AGENTS VIEW ====================
class AgentsView extends StatelessWidget {
  final bool isMobile;
  final VoidCallback onMenuTap;
  const AgentsView({super.key, required this.isMobile, required this.onMenuTap});

  @override
  Widget build(BuildContext context) {
    final agents = [
      {'n': 'Penulis Bayangan', 'd': 'Menyusun draf cerita dan naskah', 'on': true},
      {'n': 'Penelusur', 'd': 'Mencari dan merangkum sumber', 'on': true},
      {'n': 'Penjaga Kode', 'd': 'Meninjau perubahan kode dan celah keamanan', 'on': false},
      {'n': 'Pengingat', 'd': 'Mengingatkan tugas harian pada waktu tertentu', 'on': true},
    ];

    return Column(
      children: [
        Container(
          height: 58, padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: const BoxDecoration(color: Colors.black, border: Border(bottom: BorderSide(color: kLine))),
          child: Row(
            children: [
              if (isMobile) IconButton(icon: const Icon(Icons.menu, color: kAsh), onPressed: onMenuTap),
              Text('Agen', style: GoogleFonts.cinzel(fontWeight: FontWeight.bold, fontSize: 16, color: kBone)),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
            itemCount: agents.length,
            itemBuilder: (context, i) {
              final a = agents[i];
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: kPanel, border: Border.all(color: kLine), borderRadius: BorderRadius.circular(12)),
                child: Row(
                  children: [
                    Icon(Icons.change_history, color: a['on'] == true ? kGlow : kMute, size: 26),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(a['n'] as String, style: GoogleFonts.cinzel(fontSize: 15, fontWeight: FontWeight.bold, color: kBone)),
                          Text(a['d'] as String, style: GoogleFonts.courierPrime(color: kAsh, fontSize: 13)),
                        ],
                      ),
                    ),
                    Switch(value: a['on'] as bool, activeColor: kBlood, onChanged: (v) {}),
                  ],
                ),
              );
            },
          ),
        )
      ],
    );
  }
}

// ==================== SETTINGS DIALOG ====================
class SettingsDialog extends StatefulWidget {
  final SettingsState settings;
  final Function(SettingsState) onChanged;
  const SettingsDialog({super.key, required this.settings, required this.onChanged});
  @override
  State<SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends State<SettingsDialog> {
  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: kPanel,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: const BorderSide(color: kLine2)),
      child: Padding(
        padding: const EdgeInsets.all(22.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pengaturan', style: GoogleFonts.cinzel(fontSize: 19, fontWeight: FontWeight.bold, color: kBone)),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tingkat kegelapan', style: GoogleFonts.courierPrime(color: kBone)),
                    Text('Seberapa pekat latar', style: GoogleFonts.courierPrime(color: kMute, fontSize: 12)),
                  ],
                ),
                Container(
                  decoration: BoxDecoration(border: Border.all(color: kLine2), borderRadius: BorderRadius.circular(8)),
                  child: Row(
                    children: ['redup', 'pekat', 'abiss'].map((m) {
                      bool active = widget.settings.mood == m;
                      return GestureDetector(
                        onTap: () { widget.settings.mood = m; widget.onChanged(widget.settings); setState(() {}); },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                          decoration: BoxDecoration(
                            color: active ? kBlood : Colors.transparent,
                            borderRadius: BorderRadius.circular(7)
                          ),
                          child: Text(m.toUpperCase(), style: GoogleFonts.courierPrime(color: active ? Colors.white : kAsh, fontSize: 13)),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
            const Divider(color: kLine, height: 30),
            _toggle('Kabut bergerak', 'Kabut dan kilat samar di latar', widget.settings.fog, (v) { widget.settings.fog = v; widget.onChanged(widget.settings); setState(() {}); }),
            _toggle('Respons bertahap', 'Teks muncul sedikit demi sedikit', widget.settings.stream, (v) { widget.settings.stream = v; widget.onChanged(widget.settings); setState(() {}); }),
            _toggle('Tampilkan proses', 'Kartu langkah yang dikerjakan AI', widget.settings.tools, (v) { widget.settings.tools = v; widget.onChanged(widget.settings); setState(() {}); }),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 40,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(side: const BorderSide(color: kLine2)),
                onPressed: () => Navigator.pop(context),
                child: Text('Selesai', style: GoogleFonts.courierPrime(color: kBone)),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _toggle(String title, String sub, bool value, Function(bool) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: GoogleFonts.courierPrime(color: kBone, fontSize: 14)),
              Text(sub, style: GoogleFonts.courierPrime(color: kMute, fontSize: 12)),
            ],
          ),
          Switch(value: value, activeColor: kBlood, onChanged: onChanged),
        ],
      ),
    );
  }
}
