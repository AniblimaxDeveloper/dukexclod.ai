import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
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

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dukexclod',
      theme: getDarkTheme(),
      debugShowCheckedModeBanner: false,
      home: SplashScreen(onEnter: () {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => MainLayout(settings: settings, onSettingsChanged: (s) => setState(() => settings = s))));
      }),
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
  List<ChatSession> chats = [ChatSession(title: 'Obrolan baru', messages: [])];
  int currentChatIndex = 0;
  bool isSidebarOpen = false;
  String currentView = 'chat'; // 'chat' atau 'agents'
  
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
          // Background Efek (Fog & Bolt)
          _buildBackground(),
          
          // Layar Utama
          Row(
            children: [
              // Sidebar (Desktop)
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
                    settings: widget.settings,
                  ),
                ),
              
              // Area Konten Utama
              Expanded(
                child: currentView == 'chat' 
                  ? ChatView(
                      chat: chats[currentChatIndex],
                      settings: widget.settings,
                      onUpdate: () => setState(() {}),
                      isMobile: isMobile,
                      onMenuTap: () => setState(() => isSidebarOpen = true),
                    )
                  : AgentsView(isMobile: isMobile, onMenuTap: () => setState(() => isSidebarOpen = true)),
              ),
            ],
          ),

          // Sidebar Mobile (Drawer)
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
                  settings: widget.settings,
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
            colors: [
              kBlood.withOpacity(widget.settings.fog ? fogOpacity : 0),
              Colors.black,
            ],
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
  final SettingsState settings;

  const Sidebar({super.key, required this.chats, required this.currentIndex, required this.onSelectChat, required this.onNewChat, required this.onOpenSettings, required this.currentView, required this.onViewChange, required this.settings});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: kPanel,
        border: Border(right: BorderSide(color: kLine)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(18.0),
            child: Row(
              children: [
                const Icon(Icons.change_history, color: kGlow, size: 24),
                const SizedBox(width: 10),
                const Text('Dukexclod', style: TextStyle(fontFamily: 'Cinzel', fontWeight: FontWeight.bold, fontSize: 18, letterSpacing: 2)),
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
                child: const Text('Obrolan baru', style: TextStyle(color: kBone)),
              ),
            ),
          ),
          const SizedBox(height: 20),
          _navItem('Obrolan', 'chat', Icons.chat_bubble_outline),
          _navItem('Agen', 'agents', Icons.smart_toy_outlined),
          ListTile(
            leading: const Icon(Icons.settings_outlined, color: kAsh, size: 20),
            title: const Text('Pengaturan', style: TextStyle(color: kAsh, fontSize: 14)),
            onTap: onOpenSettings,
          ),
          const Padding(
            padding: EdgeInsets.only(left: 18, top: 16, bottom: 8),
            child: Text('Riwayat', style: TextStyle(color: kMute, fontSize: 12)),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: chats.length,
              itemBuilder: (context, i) {
                bool active = i == currentIndex && currentView == 'chat';
                return ListTile(
                  title: Text(chats[i].title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: active ? kBone : kAsh, fontSize: 14)),
                  tileColor: active ? const Color(0xFF150707) : Colors.transparent,
                  shape: const Border(left: BorderSide(color: kBlood, width: 2)),
                  onTap: () => onSelectChat(i),
                );
              },
            ),
          ),
          const Divider(color: kLine),
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Row(
              children: [
                CircleAvatar(backgroundColor: Color(0xFF140707), child: Text('A', style: TextStyle(color: kBone))),
                SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Anda', style: TextStyle(color: kBone, fontSize: 14)),
                    Row(
                      children: [
                        Icon(Icons.circle, color: kGlow, size: 8),
                        SizedBox(width: 6),
                        Text('Terhubung', style: TextStyle(color: kAsh, fontSize: 12)),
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
      title: Text(title, style: TextStyle(color: active ? kBone : kAsh, fontSize: 14)),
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

  const ChatView({super.key, required this.chat, required this.settings, required this.onUpdate, required this.isMobile, required this.onMenuTap});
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
    
    if (chat.messages.isEmpty) chat.title = text.length > 30 ? '${text.substring(0, 30)}...' : text;

    setState(() {
      chat.messages.add(ChatMessage(role: 'user', text: text));
      chat.messages.add(ChatMessage(
        role: 'ai', text: '', isLive: true, hasTool: true, 
        toolLabel: _mode == 'mendalam' ? 'Menelusuri lebih dalam' : 'Memproses permintaan', 
        isDone: false
      ));
      _busy = true;
      _controller.clear();
    });
    _scrollToBottom();
    widget.onUpdate();

    await Future.delayed(Duration(milliseconds: _mode == 'mendalam' ? 1600 : 900));
    setState(() {
      chat.messages.last.isDone = true;
      chat.messages.last.toolLabel = _mode == 'mendalam' ? 'Selesai menelusuri' : 'Permintaan diproses, selesai';
    });
    widget.onUpdate();

    final fullText = await AIService.sendMessage(text, _mode);
    
    if (widget.settings.stream) {
      String current = "";
      for (int i = 0; i < fullText.length; i += 2) {
        current = fullText.substring(0, min(i + 2, fullText.length));
        setState(() => chat.messages.last.text = current);
        widget.onUpdate();
        _scrollToBottom();
        await Future.delayed(const Duration(milliseconds: 15));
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
        // Header
        Container(
          height: 58,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: const BoxDecoration(color: Colors.black, border: Border(bottom: BorderSide(color: kLine))),
          child: Row(
            children: [
              if (widget.isMobile) IconButton(icon: const Icon(Icons.menu, color: kAsh), onPressed: widget.onMenuTap),
              Expanded(child: Text(widget.chat.title, style: const TextStyle(fontFamily: 'Cinzel', fontWeight: FontWeight.bold, fontSize: 16), overflow: TextOverflow.ellipsis)),
              if (!widget.isMobile) 
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(border: Border.all(color: kLine2), borderRadius: BorderRadius.circular(20)),
                  child: Row(
                    children: const [
                      Icon(Icons.circle, color: kGlow, size: 8),
                      SizedBox(width: 8),
                      Text('Dukexclod Abiss 1', style: TextStyle(color: kAsh, fontSize: 12)),
                    ],
                  ),
                )
            ],
          ),
        ),
        
        // Thread
        Expanded(
          child: widget.chat.messages.isEmpty 
            ? _buildHero()
            : ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.all(20),
                itemCount: widget.chat.messages.length,
                itemBuilder: (context, i) => _buildMessage(widget.chat.messages[i]),
              ),
        ),
        
        // Composer
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(color: Colors.black),
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: kPanel,
                  border: Border.all(color: kLine2),
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: const EdgeInsets.all(10),
                child: Column(
                  children: [
                    TextField(
                      controller: _controller,
                      maxLines: null,
                      style: const TextStyle(color: kBone),
                      decoration: const InputDecoration(
                        hintText: 'Tulis pesanmu di sini...',
                        hintStyle: TextStyle(color: kMute),
                        border: InputBorder.none,
                      ),
                      onSubmitted: (v) => _send(v),
                    ),
                    Row(
                      children: [
                        _modeBtn('Cepat', 'cepat'),
                        const SizedBox(width: 8),
                        _modeBtn('Mendalam', 'mendalam'),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.send, color: kBlood),
                          onPressed: () => _send(_controller.text),
                        )
                      ],
                    )
                  ],
                ),
              ),
              const SizedBox(height: 8),
              const Text('Dukexclod bisa keliru, periksa hal penting.', style: TextStyle(color: kMute, fontSize: 11)),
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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF1A0606) : Colors.transparent,
          border: Border.all(color: active ? kBlood : kLine2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label, style: TextStyle(color: active ? kBone : kAsh, fontSize: 12)),
      ),
    );
  }

  Widget _buildHero() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 40),
          const Icon(Icons.change_history, color: kGlow, size: 80),
          const SizedBox(height: 24),
          const Text('Apa yang kamu cari di dalam kegelapan?', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Cinzel', fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          const Text('Tanyakan apa saja. Saya membaca, menulis, dan menelusuri, lalu memperlihatkan setiap langkahnya.', textAlign: TextAlign.center, style: TextStyle(color: kAsh)),
          const SizedBox(height: 30),
          Wrap(
            spacing: 10, runSpacing: 10,
            children: [
              _suggBtn('Ringkas dokumen', 'Tempel teksnya.'),
              _suggBtn('Tulis cerita horor', 'Mulai dari satu kalimat.'),
              _suggBtn('Tinjau kode kamu', 'Cari bug dan celah.'),
              _suggBtn('Susun rencana', 'Pecah tujuan besar.'),
            ],
          )
        ],
      ),
    );
  }

  Widget _suggBtn(String title, String sub) {
    return GestureDetector(
      onTap: () => _send(title),
      child: Container(
        width: 160,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: kPanel, border: Border.all(color: kLine2), borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: kBone)),
            const SizedBox(height: 4),
            Text(sub, style: const TextStyle(color: kAsh, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildMessage(ChatMessage msg) {
    if (msg.role == 'user') {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          margin: const EdgeInsets.only(bottom: 20, left: 40),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF140707),
            border: Border.all(color: kLine2),
            borderRadius: const BorderRadius.only(topLeft: Radius.circular(14), topRight: Radius.circular(14), bottomLeft: Radius.circular(14), bottomRight: Radius.circular(4)),
          ),
          child: Text(msg.text, style: const TextStyle(color: kBone)),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 20, right: 40),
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
                        Text(msg.toolLabel, style: const TextStyle(color: kAsh, fontSize: 13)),
                      ],
                    ),
                  ),
                if (msg.text.isNotEmpty)
                  Text(msg.text, style: const TextStyle(color: kBone, height: 1.5)),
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
      {'n': 'Penjaga Kode', 'd': 'Meninjau perubahan kode', 'on': false},
    ];

    return Column(
      children: [
        Container(
          height: 58, padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: const BoxDecoration(color: Colors.black, border: Border(bottom: BorderSide(color: kLine))),
          child: Row(
            children: [
              if (isMobile) IconButton(icon: const Icon(Icons.menu, color: kAsh), onPressed: onMenuTap),
              const Text('Agen', style: TextStyle(fontFamily: 'Cinzel', fontWeight: FontWeight.bold, fontSize: 16)),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: agents.length,
            itemBuilder: (context, i) {
              final a = agents[i];
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: kPanel, border: Border.all(color: kLine), borderRadius: BorderRadius.circular(12)),
                child: Row(
                  children: [
                    Icon(Icons.smart_toy, color: a['on'] == true ? kGlow : kMute, size: 26),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(a['n'] as String, style: const TextStyle(fontFamily: 'Cinzel', fontSize: 15, fontWeight: FontWeight.bold)),
                          Text(a['d'] as String, style: const TextStyle(color: kAsh, fontSize: 13)),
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
            const Text('Pengaturan', style: TextStyle(fontFamily: 'Cinzel', fontSize: 19, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            
            // Mood
            const Text('Tingkat Kegelapan', style: TextStyle(color: kBone)),
            const SizedBox(height: 8),
            Row(
              children: ['redup', 'pekat', 'abiss'].map((m) {
                bool active = widget.settings.mood == m;
                return Expanded(
                  child: GestureDetector(
                    onTap: () { widget.settings.mood = m; widget.onChanged(widget.settings); setState(() {}); },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: active ? kBlood : Colors.transparent,
                        border: Border.all(color: kLine2),
                      ),
                      child: Center(child: Text(m.toUpperCase(), style: TextStyle(color: active ? Colors.white : kAsh, fontSize: 12))),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            _toggle('Kabut Bergerak', widget.settings.fog, (v) { widget.settings.fog = v; widget.onChanged(widget.settings); setState(() {}); }),
            _toggle('Respons Bertahap', widget.settings.stream, (v) { widget.settings.stream = v; widget.onChanged(widget.settings); setState(() {}); }),
            _toggle('Tampilkan Proses', widget.settings.tools, (v) { widget.settings.tools = v; widget.onChanged(widget.settings); setState(() {}); }),

            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(side: const BorderSide(color: kLine2)),
                onPressed: () => Navigator.pop(context),
                child: const Text('Selesai', style: TextStyle(color: kBone)),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _toggle(String label, bool value, Function(bool) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: kBone, fontSize: 14)),
          Switch(value: value, activeColor: kBlood, onChanged: onChanged),
        ],
      ),
    );
  }
}
