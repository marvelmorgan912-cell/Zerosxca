// ═══════════════════════════════════════════════════════════════════════
// FILE: setoran_config.dart
// Konfigurasi setoran (Telegram Bot, QRIS, harga, backend)
// ═══════════════════════════════════════════════════════════════════════

class SetoranConfig {
  // ── TELEGRAM BOT ──────────────────────────────────────────────────
  /// Token bot dari @BotFather
  static const String botToken = "8791743604:AAG1HCvjYGfe1pcVjLy-3XLMm16yMbyQ-YU";

  /// Chat ID owner (dari @userinfobot)
  static const String ownerChatId = "7565486613";

  // ── BACKEND API ───────────────────────────────────────────────────
  /// URL backend untuk ACC/Tolak setoran
  static const String backendUrl = "http://xyanzzi.pteroqdactyl.my.id:3044";

  /// Key khusus untuk bot (dipakai saat bot panggil backend)
  static const String botSystemKey = "SYSTEM_BOT_KEY_2026";

  // ── QRIS ──────────────────────────────────────────────────────────
  static const String qrisImagePath = "assets/images/qris_owner.jpg";
  static const String merchantName  = "Toko kelontong XyanzZz";
  static const String merchantId    = "ID1234567890123";

  // ── HARGA SETORAN PER ROLE ────────────────────────────────────────
  static const Map<String, int> hargaPerRole = {
    'member':   2000,
    'reseller': 2000,
    'vip':      2000,
    'admin':    2000,
    'partner':  2000,
  };

  static int getHarga(String role) =>
      hargaPerRole[role.toLowerCase()] ?? 2000;

  // ── TELEGRAM API BASE ─────────────────────────────────────────────
  static String get telegramApi => "https://api.telegram.org/bot$botToken";

  // ── POLLING INTERVAL (detik) ──────────────────────────────────────
  static const int pollingIntervalSeconds = 3;
}