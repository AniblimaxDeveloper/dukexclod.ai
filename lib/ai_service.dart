import 'dart:math';

class AIService {
  static final List<String> _replies = [
    'Tentu. Saya pecah jadi tiga bagian: persiapan, uji coba, lalu rilis. Mau saya tulis detail tiap bagiannya?',
    'Kalimat pembukanya bisa dibuat lebih menggigit. Coba mulai dari satu kalimat pendek yang langsung menyentuh rasa takut pembaca.',
    'Saya sudah menelusuri sumber yang relevan. Hasilnya konsisten, tetapi ada satu data yang perlu kamu cek ulang sebelum dipakai.',
    'Ada dua cara untuk melakukannya. Cara pertama lebih cepat, cara kedua lebih aman untuk data yang sensitif. Pilih yang paling cocok dengan proyekmu.',
    'Ini kode yang saya sarankan. Fungsi ini menangani kasus kosong lebih dulu, lalu baru memproses sisanya.'
  ];
  static int _rc = 0;

  static Future<String> sendMessage(String prompt, String mode) async {
    // Simulasi delay sesuai HTML
    await Future.delayed(Duration(milliseconds: mode == 'mendalam' ? 1600 : 900));
    final reply = _replies[_rc % _replies.length];
    _rc++;
    return reply;
  }
}
