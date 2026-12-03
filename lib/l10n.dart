class L10n {
  static final Map<String, Map<String, String>> _localizedValues = {
    'id': {
      'new_chat': 'Obrolan baru',
      'chat': 'Obrolan',
      'agents': 'Agen',
      'settings': 'Pengaturan',
      'history': 'Riwayat',
      'search': 'Cari riwayat...',
      'type_msg': 'Tulis pesanmu di sini...',
      'fast': 'Cepat',
      'deep': 'Mendalam',
      'image': 'Gambar',
      'send': 'Kirim',
      'connected': 'Terhubung',
      'offline': 'Offline',
      'you': 'Anda',
      'export': 'Ekspor',
      'delete': 'Hapus',
      'pin': 'Sematkan',
    },
    'en': {
      'new_chat': 'New chat',
      'chat': 'Chat',
      'agents': 'Agents',
      'settings': 'Settings',
      'history': 'History',
      'search': 'Search history...',
      'type_msg': 'Type your message...',
      'fast': 'Fast',
      'deep': 'Deep',
      'image': 'Image',
      'send': 'Send',
      'connected': 'Connected',
      'offline': 'Offline',
      'you': 'You',
      'export': 'Export',
      'delete': 'Delete',
      'pin': 'Pin',
    }
  };

  static String t(String key, String lang) {
    return _localizedValues[lang]?[key] ?? _localizedValues['id']![key] ?? key;
  }
}
