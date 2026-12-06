import 'dart:convert';
import 'dart:async'; // Wajib ditambahkan untuk fitur Timeout
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:Fiona/Qaxer/.dart';

final baseUrl = Api.api;

// ═══════════════════════════════════════════════════════════════════
//  🎨 REDBULL PALETTE (Sesuai Gambar)
// ═══════════════════════════════════════════════════════════════════
class _C {
  static const bg        = Color(0xFF121212); 
  static const cardBg    = Color(0xFF1E1E1E); 
  static const inputBg   = Color(0xFF2C2C2C); 
  
  static const red       = Color(0xFFD32F2F); 
  static const redLight  = Color(0xFFF44336);
  
  static const text      = Color(0xFFFFFFFF);
  static const textSub   = Color(0xFFAAAAAA);
  static const textDim   = Color(0xFF666666);
  
  static const border    = Color(0xFF333333);
}

// ═══════════════════════════════════════════════════════════════════════════
//  LOGIN PAGE
// ═══════════════════════════════════════════════════════════════════════════
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final userCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  static const platform = MethodChannel('app_security');

  bool _isLoading   = false;
  bool _obscurePass = true;
  String? _androidId;

  // ✅ Variabel TTS (Text-to-Speech)
  late FlutterTts _flutterTts;
  bool _hasGreeted = false;
  bool _hasSaidUsername = false;
  bool _hasSaidPassword = false;

  @override
  void initState() {
    super.initState();
    _initTts();
    _initLogin();
  }

  // Setup Suara AI
  void _initTts() {
    try {
      _flutterTts = FlutterTts();
      _flutterTts.setLanguage("id-ID");
      _flutterTts.setSpeechRate(0.5);
      _flutterTts.setVolume(1.0);
      _flutterTts.setPitch(1.0);
    } catch (e) {
      print("TTS Init Error: $e");
    }
  }

  Future<void> _speak(String text) async {
    try {
      await _flutterTts.stop();
      await _flutterTts.speak(text);
    } catch (e) {
      print("TTS Speak Error: $e");
    }
  }

  @override
  void dispose() {
    userCtrl.dispose();
    passCtrl.dispose();
    try { _flutterTts.stop(); } catch (_) {}
    super.dispose();
  }

  Future<void> _initLogin() async {
    try {
      final deviceInfo = await DeviceInfoPlugin().androidInfo;
      _androidId = deviceInfo.id;

      final packageInfo = await PackageInfo.fromPlatform();
      final appVersion = packageInfo.version;

      String appCertificate;
      try {
        appCertificate = await platform.invokeMethod<String>('getSignature') ?? '';
      } catch (_) {
        appCertificate = '';
      }

      if (appVersion.isEmpty || appCertificate.isEmpty) return;

      final prefs = await SharedPreferences.getInstance();
      final savedUser = prefs.getString('username');
      final savedPass = prefs.getString('password');
      final savedKey = prefs.getString('key');

      if (savedUser == null || savedPass == null || savedKey == null) return;

      final uri = Uri.parse('$baseUrl/myInfo').replace(
        queryParameters: {
          'username': savedUser,
          'password': savedPass,
          'androidId': _androidId ?? '',
          'key': savedKey,
          'appVersion': appVersion,
          'appCertificate': appCertificate,
        },
      );

      // Timeout Auto-Login
      final res = await http.get(uri).timeout(const Duration(seconds: 15));
      final data = jsonDecode(res.body);

      if (data['valid'] == true && mounted) {
        _navigateToMain(savedUser, savedPass, data);
      }
    } catch (e) {
      // Silent error untuk auto-login
    }
  }

  List<Map<String, dynamic>> _parseList(dynamic raw) =>
      (raw as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)).toList();

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    final username = userCtrl.text.trim();
    final password = passCtrl.text.trim();

    _speak("Tunggu sebentar, sedang memeriksa akun kamu.");
    setState(() => _isLoading = true);

    try {
      String appVersion = "";
      String appCertificate = "";

      final info = await PackageInfo.fromPlatform();
      appVersion = info.version;

      try {
        appCertificate = await platform.invokeMethod<String>('getSignature') ?? '';
      } catch (_) {
        appCertificate = '';
      }

      if (appVersion.isEmpty || appCertificate.isEmpty) {
        _showAlert(
          title: 'APK Tidak Valid',
          message: 'Informasi keamanan aplikasi tidak dapat diverifikasi.',
          type: _AlertType.error,
          showContact: true,
        );
        if (mounted) setState(() => _isLoading = false);
        return;
      }

      // ✅ KUNCI ANTI-STUCK: Tambahkan timeout 15 detik
      final res = await http.post(Uri.parse('$baseUrl/validate'), body: {
        'username': username,
        'password': password,
        'androidId': _androidId ?? 'unknown',
        'appVersion': appVersion,
        'appCertificate': appCertificate,
      }).timeout(const Duration(seconds: 15)); 

      final data = jsonDecode(res.body);

      if (data['error'] == 'SECURITY_FAILED') {
        _showAlert(
          title: 'Akses Ditolak',
          message: data['message'] ?? 'APK tidak valid.',
          type: _AlertType.error,
          showContact: true,
        );
      } else if (data['maintenance'] == true) {
        _showAlert(
          title: 'Maintenance',
          message: data['message'] ?? 'Server sedang dalam pemeliharaan.',
          type: _AlertType.warning,
        );
        _speak("Server sedang dalam pemeliharaan.");
      } else if (data['banned'] == true) {
        _showAlert(
          title: 'Akun Dibanned',
          message: data['message'] ?? 'Akun Anda telah dibanned oleh Admin.',
          type: _AlertType.error,
        );
        _speak("Akun kamu telah dibanned oleh admin.");
      } else if (data['expired'] == true) {
        _showAlert(
          title: 'Akses Habis',
          message: 'Masa akses Anda telah berakhir. Silakan perpanjang.',
          type: _AlertType.warning,
          showContact: true,
        );
        _speak("Masa akses kamu telah berakhir.");
      } else if (data['valid'] != true) {
        final msg = (data['message'] ?? '').toString().toLowerCase();
        if (msg.contains('perangkat') || msg.contains('device')) {
          _showAlert(
            title: 'Sesi Aktif',
            message: 'Akun ini sedang login di perangkat lain.',
            type: _AlertType.warning,
          );
          _speak("Akun ini sedang login di perangkat lain.");
        } else {
          _speak("Akun kamu tidak terdaftar di database. Tolong hubungi admin.");
          _showAlert(
            title: 'Login Gagal',
            message: 'Username atau password salah.',
            type: _AlertType.error,
          );
        }
      } else {
        _speak("Akun kamu terdaftar, selamat datang.");
        
        final prefs = await SharedPreferences.getInstance();
        prefs.setString('username', username);
        prefs.setString('password', password);
        prefs.setString('key', data['key']);

        if (mounted) _navigateToMain(username, password, data);
      }
    } on TimeoutException {
      // ✅ JIKA SERVER LEMOT / MATI
      _showAlert(
        title: 'Waktu Habis',
        message: 'Server tidak merespon (Timeout). Periksa koneksi internet atau hubungi admin.',
        type: _AlertType.error,
      );
      _speak("Server tidak merespon. Periksa koneksi internet kamu.");
    } catch (e) {
      _showAlert(
        title: 'Koneksi Error',
        message: 'Gagal terhubung ke server. Periksa jaringan Anda.',
        type: _AlertType.error,
      );
      _speak("Gagal terhubung ke server.");
    } finally {
      // ✅ APAPUN YANG TERJADI, LOADING PASTI BERHENTI
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _navigateToMain(String username, String password, Map<String, dynamic> data) {
    Navigator.pushReplacementNamed(
      context,
      '/musik',
      arguments: {
        'username':     username,
        'password':     password,
        'role':         data['role'],
        'sessionKey':   data['key'],
        'expiredDate':  data['expiredDate'],
        'listBug':      _parseList(data['listBug']),
        'listBugGroup': _parseList(data['listBugGroup']),
        'listDoos':     _parseList(data['listDDoS']),
        'news':         _parseList(data['news']),
        'jjVideos':     _parseList(data['jjVideos']),
        'thanksTo':     _parseList(data['thanksTo']),
      },
    );
  }

  void _showAlert({
    required String title,
    required String message,
    required _AlertType type,
    bool showContact = false,
  }) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      barrierColor: Colors.black.withOpacity(0.8),
      transitionDuration: const Duration(milliseconds: 300),
      transitionBuilder: (_, anim, __, child) => ScaleTransition(
        scale: CurvedAnimation(parent: anim, curve: Curves.easeOutBack),
        child: FadeTransition(opacity: anim, child: child),
      ),
      pageBuilder: (ctx, _, __) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 28),
        child: Container(
          decoration: BoxDecoration(
            color: _C.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _C.border, width: 1),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(
              type == _AlertType.error ? Icons.error_outline_rounded : 
              type == _AlertType.warning ? Icons.warning_amber_rounded : 
              Icons.check_circle_outline_rounded,
              color: type == _AlertType.error ? _C.redLight : 
                     type == _AlertType.warning ? Colors.amber : Colors.green,
              size: 48,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _C.text,
                fontSize: 18,
                fontFamily: 'Qaxer',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _C.textSub,
                fontSize: 14,
                height: 1.5,
                fontFamily: 'Qaxer',
              ),
            ),
            const SizedBox(height: 24),
            if (showContact) ...[
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _C.red,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () async {
                    Navigator.pop(ctx);
                    await launchUrl(Uri.parse('https://t.me/xyzyanzzi'), mode: LaunchMode.externalApplication);
                  },
                  child: const Text(
                    'Hubungi Admin', 
                    style: TextStyle(
                      color: Colors.white, 
                      fontFamily: 'Qaxer',
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: _C.border),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () => Navigator.pop(ctx),
                child: Text(
                  showContact ? 'Tutup' : 'OK', 
                  style: const TextStyle(
                    color: _C.textSub,
                    fontFamily: 'Qaxer',
                  ),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_hasGreeted) {
      _hasGreeted = true;
      Future.delayed(const Duration(milliseconds: 800), () {
        _speak("Silakan Masukkan nama dan password kamu.");
      });
    }

    return Scaffold(
      backgroundColor: _C.bg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // LOGO
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: _C.red, width: 2.5),
                    boxShadow: [
                      BoxShadow(
                        color: _C.red.withOpacity(0.3),
                        blurRadius: 25,
                        spreadRadius: 2,
                      ),
                    ],
                    image: const DecorationImage(
                      image: AssetImage('assets/images/logo.png'),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                
                // TITLE
                const Text(
                  'SHADOW MALIG4NT',
                  style: TextStyle(
                    color: _C.text,
                    fontSize: 32,
                    letterSpacing: 4.0,
                    fontFamily: 'Qaxer',
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'S H A D O W   T E A M',
                  style: TextStyle(
                    color: _C.textSub,
                    fontSize: 11,
                    letterSpacing: 3.0,
                    fontFamily: 'Qaxer',
                  ),
                ),
                const SizedBox(height: 40),

                // CARD FORM
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: _C.cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _C.border, width: 1),
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        const Text(
                          'Welcome Back',
                          style: TextStyle(
                            color: _C.text,
                            fontSize: 22,
                            fontFamily: 'Qaxer',
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Sign in to continue to your account',
                          style: TextStyle(
                            color: _C.textSub,
                            fontSize: 13,
                            fontFamily: 'Qaxer',
                          ),
                        ),
                        const SizedBox(height: 28),

                        // USERNAME FIELD
                        TextFormField(
                          controller: userCtrl,
                          onTap: () {
                            if (!_hasSaidUsername) {
                              _hasSaidUsername = true;
                              _speak("Masukkan nama kamu.");
                            }
                          },
                          style: const TextStyle(color: _C.text, fontSize: 15, fontFamily: 'Qaxer'),
                          decoration: InputDecoration(
                            hintText: 'Username',
                            hintStyle: const TextStyle(color: _C.textDim, fontSize: 14, fontFamily: 'Qaxer'),
                            prefixIcon: const Icon(Icons.person_outline, color: _C.textSub, size: 22),
                            filled: true,
                            fillColor: _C.inputBg,
                            contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _C.red, width: 1.5)),
                          ),
                          validator: (v) => (v == null || v.isEmpty) ? 'Username tidak boleh kosong' : null,
                        ),
                        const SizedBox(height: 16),

                        // PASSWORD FIELD
                        TextFormField(
                          controller: passCtrl,
                          obscureText: _obscurePass,
                          onTap: () {
                            if (!_hasSaidPassword) {
                              _hasSaidPassword = true;
                              _speak("Masukkan password kamu.");
                            }
                          },
                          style: const TextStyle(color: _C.text, fontSize: 15, fontFamily: 'Qaxer'),
                          decoration: InputDecoration(
                            hintText: 'Password',
                            hintStyle: const TextStyle(color: _C.textDim, fontSize: 14, fontFamily: 'Qaxer'),
                            prefixIcon: const Icon(Icons.lock_outline, color: _C.textSub, size: 22),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePass ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                color: _C.textSub,
                                size: 22,
                              ),
                              onPressed: () => setState(() => _obscurePass = !_obscurePass),
                            ),
                            filled: true,
                            fillColor: _C.inputBg,
                            contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _C.red, width: 1.5)),
                          ),
                          validator: (v) => (v == null || v.isEmpty) ? 'Password tidak boleh kosong' : null,
                        ),
                        const SizedBox(height: 28),

                        // LOGIN BUTTON
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _C.red,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              elevation: 0,
                            ),
                            onPressed: _isLoading ? null : () {
                              // TTS dipanggil tanpa await agar tidak memblokir UI
                              _speak("Silakan pencet login.");
                              // Langsung eksekusi login
                              _login();
                            },
                            child: _isLoading
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                                  )
                                : const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text('SIGN IN', style: TextStyle(color: Colors.white, fontSize: 16, letterSpacing: 1.0, fontFamily: 'Qaxer')),
                                      SizedBox(width: 8),
                                      Icon(Icons.arrow_forward, color: Colors.white, size: 20),
                                    ],
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 40),

                // FOOTER
                Container(width: 60, height: 1, color: _C.border),
                const SizedBox(height: 20),
                const Text(
                  '© 2026 SHADOW MALIG4NT ',
                  style: TextStyle(color: _C.textSub, fontSize: 12, fontFamily: 'Qaxer'),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Version 2.8.86',
                  style: TextStyle(color: _C.textDim, fontSize: 11, fontFamily: 'Qaxer'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

enum _AlertType { error, warning, success }