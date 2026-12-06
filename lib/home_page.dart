import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:Fiona/Qaxer/.dart';

// ═══════════════════════════════════════════════════════════════════
// TAMBAHAN IMPORT
// ═══════════════════════════════════════════════════════════════════
import 'ai_chat_page.dart';
import 'amprem_page.dart';
import 'spambot.dart';
import 'webtoapk_page.dart';
import 'spamotp.dart';

final _baseUrl = Api.api;

// ═══════════════════════════════════════════════════════════════════
//  🎖 VX-9 NEO HUD — PALETTE
// ═══════════════════════════════════════════════════════════════════
class _C {
  static const bg        = Color(0xFF06070B);
  static const surface   = Color(0xFF0B0D13);
  static const card      = Color(0xFF11141C);
  static const cardAlt   = Color(0xFF181C27);
  static const cardHi    = Color(0xFF1F2430);
  static const border    = Color(0xFF232936);
  static const borderLit = Color(0xFF3A4256);
  static const glass     = Color(0x1AFFFFFF);

  static const text      = Color(0xFFF0F3F8);
  static const textSub   = Color(0xFF97A0B3);
  static const textDim   = Color(0xFF4A5266);

  static const hud       = Color(0xFF00F0FF);
  static const hudDim    = Color(0xFF00B8CC);
  static const neon      = Color(0xFF00FF9D);
  static const alert     = Color(0xFFFF2A55);
  static const warn      = Color(0xFFFFB020);
  static const purple    = Color(0xFF9B59B6);
  static const violet    = Color(0xFF7C4DFF);
  static const magenta   = Color(0xFFFF3D9E);

  // ═══════════════════════════════════════════════════════════════
  //  TAMBAHAN UNTUK home_page.dart
  // ═══════════════════════════════════════════════════════════════
  static const pink      = Color(0xFFFF6B9D);
  static const yellow    = Color(0xFFFFEB3B);

  static const cyan      = hud;
  static const emerald   = neon;
  static const amber     = warn;
  static const red       = alert;
  static const redMid    = Color(0xFFDC143C);
  static const redLight  = Color(0xFFFF5252);
  static const redFrost  = Color(0xFF4A9EFF);
  static const green     = neon;
  static const greenDim  = Color(0xFF2E8B57);
  static const blue      = Color(0xFF4A9EFF);
  static const greenSoft = neon;
  static const goldColor = alert;
  static const blueColor = hud;
  static const accentRed = Color(0xFFBDBDBD);
  static const primaryDark = bg;
  static const cardDark    = card;
  static const cardDarker  = surface;
  static const accentRead  = Color(0xFFDC143C);
  static const accent1     = Color(0xFFFFFFFF);
  static const accent2     = Color(0xFFB8BEC9);
  static const accent3     = Color(0xFF8A93A3);

  static const LinearGradient hudGrad = LinearGradient(
    colors: [Color(0xFF00F0FF), Color(0xFF00FF9D)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );

  static const LinearGradient alertGrad = LinearGradient(
    colors: [Color(0xFFFF2A55), Color(0xFFFF3D9E)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );

  static const LinearGradient primaryGrad = LinearGradient(
    colors: [Color(0xFFFF2A55), Color(0xFFDC143C), Color(0xFF7C4DFF)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );

  static const LinearGradient btnGrad = LinearGradient(
    colors: [Color(0xFF00F0FF), Color(0xFF00FF9D)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );

  static const LinearGradient cyanGrad = hudGrad;
  static const LinearGradient auroraGrad = LinearGradient(
    colors: [Color(0xFF00F0FF), Color(0xFF7C4DFF), Color(0xFFFF3D9E)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );

  static const LinearGradient cardGrad = LinearGradient(
    colors: [Color(0xFF11141C), Color(0xFF0B0D13)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );

  static const LinearGradient textGrad = LinearGradient(
    colors: [Color(0xFFFFFFFF), Color(0xFF97A0B3)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );

  static const LinearGradient bgGrad = LinearGradient(
    colors: [Color(0xFF06070B), Color(0xFF0B0D13)],
    begin: Alignment.topCenter, end: Alignment.bottomCenter,
  );
}

Color _roleColor(String role) {
  switch (role.toLowerCase()) {
    case 'developer': return const Color(0xFF00FF88);
    case 'owner':     return const Color(0xFFFFEB3B);
    case 'admin':     return const Color(0xFFF0FFF4);
    case 'moderator': return const Color(0xFF4ADE80);
    case 'partner':   return const Color(0xFF4ADE80);
    case 'vip':       return const Color(0xFFFFD54F);
    case 'reseller':  return const Color(0xFF4ADE80);
    default:          return const Color(0xFFF0FFF4);
  }
}

// ═══════════════════════════════════════════════════════════════════
// HOME PAGE
// ═══════════════════════════════════════════════════════════════════
class HomePage extends StatefulWidget {
  final String username;
  final String password;
  final String sessionKey;
  final List<Map<String, dynamic>> listBug;
  final List<Map<String, dynamic>> listBugGroup;
  final String role;
  final String expiredDate;

  const HomePage({
    super.key,
    required this.username,
    required this.password,
    required this.sessionKey,
    required this.listBug,
    required this.listBugGroup,
    required this.role,
    required this.expiredDate,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  final targetCtrl = TextEditingController();
  final loopCtrl = TextEditingController();
  final codeCtrl = TextEditingController();

  late final PageController _modeController;
  int _currentPage = 0;

  String selectedBugId = '';
  String _bugMode = 'number';
  String _senderType = 'private';
  bool _isSending = false;
  String? _responseMsg;

  List<String> _globalSenders = [];
  bool _isLoadingSenders = false;
  bool _modeSelected = false;

  bool _is3DNeo = false;

  String _countryCode = '+62';
  String _countryFlag = '🇮🇩';

  late AnimationController _entranceCtrl;
  late AnimationController _sendBtnCtrl;
  late AnimationController _resultCtrl;
  late AnimationController _waveCtrl;
  late AnimationController _pulseCtrl;

  // ═══════════════════════════════════════════════════════════════
  // FLOATING ANIMATION — PER CARD
  // ═══════════════════════════════════════════════════════════════
  final List<AnimationController> _modeFloatCtrls = [];
  final List<Animation<double>> _modeFloatAnims = [];

  final List<AnimationController> _extraFloatCtrls = [];
  final List<Animation<double>> _extraFloatAnims = [];

  late Animation<double> _entrance;
  late Animation<double> _sendPulse;
  late Animation<double> _sendGlow;
  late Animation<double> _resultFade;
  late Animation<Offset> _resultSlide;
  late Animation<double> _pulseAnim;

  bool get canAccessGlobalSender {
    final r = widget.role.toLowerCase();
    return r == 'owner' ||
        r == 'admin' ||
        r == 'moderator' ||
        r == 'partner' ||
        r == 'developer' ||
        r == 'vip';
  }

  // ═══════════════════════════════════════════════════════════════
  // DATA 5 TOMBOL BARU
  // ═══════════════════════════════════════════════════════════════
  List<Map<String, dynamic>> get _extraButtons => [
        {
          'title': 'AI CHAT',
          'desc': 'TWO AI Copilot',
          'icon': Icons.auto_awesome_rounded,
          'color': _C.accent1,
          'badge': 'AI',
          'btnText': 'BUKA AI CHAT',
          'onTap': () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AiChatPage(username: widget.username),
              ),
            );
          },
        },
        {
          'title': 'AMPREM',
          'desc': 'Alight Motion Premium',
          'icon': Icons.auto_awesome_motion,
          'color': _C.pink,
          'badge': 'PREMIUM',
          'btnText': 'BUKA AMPREM',
          'onTap': () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AmpremPage()),
            );
          },
        },
        {
          'title': 'SPAM BOT',
          'desc': 'Telegram Mass Messaging',
          'icon': Icons.smart_toy_rounded,
          'color': _C.emerald,
          'badge': 'TELE',
          'btnText': 'BUKA SPAM BOT',
          'onTap': () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SpamBotPage(sessionKey: widget.sessionKey),
              ),
            );
          },
        },
        {
          'title': 'WEB TO APK',
          'desc': 'Convert Website ke Android',
          'icon': Icons.android_rounded,
          'color': _C.cyan,
          'badge': 'BUILD',
          'btnText': 'BUKA WEB TO APK',
          'onTap': () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const WebToApkPage()),
            );
          },
        },
        {
          'title': 'SPAM OTP',
          'desc': 'Spam OTP Nguawur',
          'icon': Icons.sms_failed_rounded,
          'color': _C.amber,
          'badge': 'OTP',
          'btnText': 'BUKA SPAM OTP',
          'onTap': () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SpamOTPPage()),
            );
          },
        },
      ];

  @override
  void initState() {
    super.initState();
    _updateSelectedBug();
    _modeController = PageController();

    _entranceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _entrance = CurvedAnimation(
      parent: _entranceCtrl,
      curve: Curves.easeOutCubic,
    );

    _sendBtnCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _sendPulse = Tween<double>(begin: 1.0, end: 1.06)
        .animate(CurvedAnimation(parent: _sendBtnCtrl, curve: Curves.easeInOut));
    _sendGlow = Tween<double>(begin: 0.25, end: 0.7)
        .animate(CurvedAnimation(parent: _sendBtnCtrl, curve: Curves.easeInOut));

    _resultCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _resultFade = CurvedAnimation(parent: _resultCtrl, curve: Curves.easeOut);
    _resultSlide = Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero)
        .animate(CurvedAnimation(parent: _resultCtrl, curve: Curves.easeOutCubic));

    _waveCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _pulseAnim = CurvedAnimation(
      parent: _pulseCtrl,
      curve: Curves.easeInOut,
    );

    // ═══════════════════════════════════════════════════════════════
    // 3 FLOAT CONTROLLER UNTUK 3 MODE LAMA
    // ═══════════════════════════════════════════════════════════════
    for (int i = 0; i < 3; i++) {
      final ctrl = AnimationController(
        vsync: this,
        duration: Duration(milliseconds: 1800 + (i * 300)),
      )..repeat(reverse: true);
      final anim = Tween<double>(begin: -10, end: 10).animate(
        CurvedAnimation(parent: ctrl, curve: Curves.easeInOut),
      );
      _modeFloatCtrls.add(ctrl);
      _modeFloatAnims.add(anim);
    }

    // ═══════════════════════════════════════════════════════════════
    // 5 FLOAT CONTROLLER UNTUK 5 EXTRA CARD
    // ═══════════════════════════════════════════════════════════════
    const durations = [1600, 2000, 1800, 2200, 1700];
    for (int i = 0; i < 5; i++) {
      final ctrl = AnimationController(
        vsync: this,
        duration: Duration(milliseconds: durations[i]),
      )..repeat(reverse: true);
      final anim = Tween<double>(begin: -10, end: 10).animate(
        CurvedAnimation(parent: ctrl, curve: Curves.easeInOut),
      );
      _extraFloatCtrls.add(ctrl);
      _extraFloatAnims.add(anim);
    }

    _entranceCtrl.forward();
    _loadGlobalSenders();
  }

  @override
  void dispose() {
    _entranceCtrl.dispose();
    _sendBtnCtrl.dispose();
    _resultCtrl.dispose();
    _waveCtrl.dispose();
    _pulseCtrl.dispose();
    for (final c in _modeFloatCtrls) c.dispose();
    for (final c in _extraFloatCtrls) c.dispose();
    targetCtrl.dispose();
    loopCtrl.dispose();
    codeCtrl.dispose();
    _modeController.dispose();
    super.dispose();
  }

  void _toggle3DNeo() {
    HapticFeedback.mediumImpact();
    setState(() => _is3DNeo = !_is3DNeo);
  }

  Future<void> _loadGlobalSenders() async {
    setState(() => _isLoadingSenders = true);
    try {
      final res = await http.get(
        Uri.parse('$_baseUrl/getActiveSenders?key=${widget.sessionKey}'),
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(res.body);
      if (data['valid'] == true && data['senders'] != null) {
        if (mounted) setState(() => _globalSenders = List<String>.from(data['senders']));
      } else {
        if (mounted) setState(() => _globalSenders = []);
      }
    } catch (_) {
      if (mounted) setState(() => _globalSenders = []);
    } finally {
      if (mounted) setState(() => _isLoadingSenders = false);
    }
  }

  Future<void> _sendBug() async {
    final rawInput = targetCtrl.text.trim();
    final key = widget.sessionKey;

    if (rawInput.isEmpty) {
      _showAlert('Input Kosong', 'Target tidak boleh kosong.');
      return;
    }

    setState(() {
      _isSending = true;
      _responseMsg = null;
    });
    _resultCtrl.reset();

    try {
      if (_bugMode == 'testfunc') {
        final loop = loopCtrl.text.trim();
        final code = codeCtrl.text.trim();

        if (loop.isEmpty || int.tryParse(loop) == null || int.parse(loop) <= 0) {
          _showAlert('Loop Tidak Valid', 'Masukkan jumlah loop yang benar (angka).');
          setState(() => _isSending = false);
          return;
        }
        if (code.isEmpty || !code.contains('async function')) {
          _showAlert('Kode Tidak Valid', 'Paste kode JS yang valid (harus ada async function).');
          setState(() => _isSending = false);
          return;
        }

        final res = await http.post(
          Uri.parse('$_baseUrl/api/testFunction'),
          headers: {'Content-Type': 'application/json'},
          body: json.encode({
            'key': key,
            'target': rawInput,
            'loop': loop,
            'code': code,
          }),
        ).timeout(const Duration(seconds: 15));

        final data = jsonDecode(res.body);
        if (data['valid'] == true && data['success'] == true) {
          _setResponse('success', data['message'] ?? 'Eksekusi function dimulai!');
        } else {
          _setResponse('error', data['error'] ?? 'Gagal mengeksekusi function.');
        }
      } else {
        String finalTarget = rawInput;
        if (_bugMode == 'number' && !rawInput.startsWith('+')) {
          final cleanNum = rawInput.replaceAll(RegExp(r'\D'), '');
          finalTarget = '$_countryCode$cleanNum';
        }

        if (_bugMode == 'number') {
          if (formatPhone(finalTarget) == null) {
            _showAlert('Nomor Tidak Valid',
                'Gunakan format internasional.\nContoh: 81234567890');
            return;
          }
        } else {
          if (!isValidGroupLink(finalTarget)) {
            _showAlert('Link Tidak Valid',
                'Masukkan link grup WhatsApp yang valid.\nContoh: https://chat.whatsapp.com/XXX');
            return;
          }
        }

        if (_senderType == 'global' && !canAccessGlobalSender) {
          _showAlert('Akses Ditolak',
              'Sender Global hanya untuk Owner, Admin, Moderator, Partner & VIP!');
          return;
        }

        if (selectedBugId.isEmpty) {
          _showAlert('Pilih Bug', 'Silakan pilih bug terlebih dahulu.');
          return;
        }

        final encodedTarget = Uri.encodeComponent(finalTarget);
        final url = Uri.parse(
          '$_baseUrl/sendBug'
          '?key=$key'
          '&target=$encodedTarget'
          '&bug=$selectedBugId'
          '${_senderType == 'global' ? '&senderMode=global' : ''}',
        );
        final res = await http.get(url).timeout(const Duration(seconds: 15));
        final data = jsonDecode(res.body);

        if (data['valid'] == false) {
          _setResponse('error', 'Session key tidak valid. Silakan login ulang.');
        } else if (data['cooldown'] == true) {
          final wait = data['wait'] ?? 0;
          _setResponse('warning', 'Cooldown aktif! Tunggu $wait detik lagi.');
        } else if (data['sended'] == true) {
          final label = _bugMode == 'group' ? 'grup target' : finalTarget;
          final role = data['role'] ?? widget.role;
          _setResponse('success', 'Bug berhasil dikirim ke $label! [$role]');
          targetCtrl.clear();
        } else {
          _setResponse('error', 'Gagal mengirim. Server sedang maintenance.');
        }
      }
    } on Exception catch (e) {
      if (e.toString().contains('TimeoutException')) {
        _setResponse('error', 'Request timeout. Periksa koneksi internet.');
      } else {
        _setResponse('error', 'Koneksi error. Periksa jaringan dan coba lagi.');
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  void _updateSelectedBug() {
    final bugs = _bugMode == 'group' ? widget.listBugGroup : widget.listBug;
    if (bugs.isNotEmpty) {
      selectedBugId = bugs.first['bug_id'];
    } else {
      selectedBugId = '';
    }
  }

  void _setResponse(String type, String msg) {
    if (!mounted) return;
    setState(() => _responseMsg = '$type|$msg');
    _resultCtrl.forward(from: 0);
  }

  String? formatPhone(String s) {
    final c = s.replaceAll(RegExp(r'[^\d+]'), '');
    return (c.startsWith('+') && c.length >= 8) ? c : null;
  }

  bool isValidGroupLink(String s) =>
      s.startsWith('https://') && s.contains('chat.whatsapp.com');

  void _showAlert(String title, String msg) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      barrierColor: Colors.black.withOpacity(0.7),
      transitionDuration: const Duration(milliseconds: 350),
      transitionBuilder: (_, anim, __, child) => ScaleTransition(
        scale: Tween<double>(begin: 0.85, end: 1.0).animate(
          CurvedAnimation(parent: anim, curve: Curves.easeOutBack),
        ),
        child: FadeTransition(
          opacity: Tween<double>(begin: 0, end: 1.0).animate(
            CurvedAnimation(parent: anim, curve: Curves.easeOut),
          ),
          child: child,
        ),
      ),
      pageBuilder: (ctx, _, __) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 28),
        child: Container(
          decoration: BoxDecoration(
            color: _C.card,
            borderRadius: BorderRadius.circular(_is3DNeo ? 0 : 28),
            border: Border.all(color: _C.borderLit, width: 2),
            boxShadow: _is3DNeo
                ? [
                    BoxShadow(color: Colors.black.withOpacity(0.5), offset: const Offset(8, 8), blurRadius: 0),
                    BoxShadow(color: _C.accent1.withOpacity(0.4), offset: const Offset(4, 4), blurRadius: 0),
                  ]
                : [
                    BoxShadow(
                      color: _C.accent1.withOpacity(0.25),
                      blurRadius: 40,
                      spreadRadius: 6,
                    ),
                  ],
          ),
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 54, height: 54,
                decoration: BoxDecoration(
                  shape: _is3DNeo ? BoxShape.rectangle : BoxShape.circle,
                  borderRadius: _is3DNeo ? BorderRadius.circular(0) : null,
                  gradient: _C.primaryGrad,
                  border: Border.all(color: _C.accent1, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: _C.accent1.withOpacity(0.5),
                      blurRadius: 20,
                    ),
                  ],
                ),
                child: const Icon(Icons.warning_amber_rounded,
                    color: Colors.black, size: 28),
              ),
              const SizedBox(height: 16),
              Text(title, style: const TextStyle(
                color: _C.text, fontSize: 18, fontWeight: FontWeight.w900,
              )),
              const SizedBox(height: 8),
              Text(msg, textAlign: TextAlign.center, style: const TextStyle(
                color: _C.textSub, fontSize: 13, height: 1.5,
              )),
              const SizedBox(height: 24),
              _GradBtn(
                  label: 'OK', fullWidth: true, is3DNeo: _is3DNeo,
                  onTap: () => Navigator.pop(ctx)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.bg,
      body: Stack(
        children: [
          // ═══════════════════════════════════════════════════════
          //  BACKGROUND — SAMA SEPERTI dashboard_page.dart
          // ═══════════════════════════════════════════════════════
          Positioned.fill(
            child: _ImageBackground(
              assetPath: 'assets/images/bg.jpg',
              is3DNeo: _is3DNeo,
            ),
          ),
          SafeArea(
            child: FadeTransition(
              opacity: _entrance,
              child: Column(
                children: [
                  _buildAppBar(),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 500),
                        switchInCurve: Curves.easeOutBack,
                        switchOutCurve: Curves.easeIn,
                        child: !_modeSelected
                            ? _buildModeSlider()
                            : Column(
                                key: const ValueKey("menu"),
                                children: [
                                  _buildHeroCard(),
                                  const SizedBox(height: 20),
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: TextButton.icon(
                                      onPressed: () {
                                        setState(() {
                                          _modeSelected = false;
                                        });
                                      },
                                      icon: const Icon(
                                        Icons.arrow_back_ios_new,
                                        color: _C.accent1,
                                        size: 16,
                                      ),
                                      label: const Text(
                                        "Ganti Mode",
                                        style: TextStyle(
                                          color: _C.accent1,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  _buildTargetInput(),
                                  const SizedBox(height: 14),
                                  if (_bugMode == 'testfunc') ...[
                                    _buildLoopInput(),
                                    const SizedBox(height: 14),
                                    _buildCodeInput(),
                                  ] else ...[
                                    _buildBugSelector(),
                                    const SizedBox(height: 14),
                                    _buildSenderCard(),
                                  ],
                                  const SizedBox(height: 28),
                                  _buildSendButton(),
                                  if (_responseMsg != null) ...[
                                    const SizedBox(height: 12),
                                    _buildResultBanner(),
                                  ],
                                  const SizedBox(height: 24),
                                  const Text(
                                    'SHADOW MALIG4NT TEAM',
                                    style: TextStyle(
                                      color: _C.text,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 2,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    '© 2026 SHADOW MALIG4NT Always For You',
                                    style: TextStyle(
                                      color: _C.textDim,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                ShaderMask(
                  shaderCallback: (b) => _C.textGrad.createShader(b),
                  child: const Text(
                    'SHADOW MALIG4NT MENU',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontFamily: 'Orbitron',
                      fontWeight: FontWeight.w900,
                      letterSpacing: 3,
                      shadows: [
                        Shadow(color: Color(0xFF00FF88), blurRadius: 18),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    AnimatedBuilder(
                      animation: _pulseCtrl,
                      builder: (context, _) {
                        return Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _C.green.withOpacity(0.5 + _pulseCtrl.value * 0.5),
                            boxShadow: [
                              BoxShadow(
                                color: _C.green.withOpacity(0.6),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 6),
                    Text(
                      widget.role.toUpperCase(),
                      style: TextStyle(
                        color: _roleColor(widget.role),
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: _toggle3DNeo,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: _is3DNeo ? _C.accent1 : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _C.accent1, width: 1.5),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.view_in_ar_rounded,
                      color: _is3DNeo ? Colors.black : _C.accent1, size: 14),
                  const SizedBox(width: 6),
                  Text(
                    '3D',
                    style: TextStyle(
                      color: _is3DNeo ? Colors.black : _C.accent1,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: _C.cardGrad,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: _C.borderLit, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: _C.accent1.withOpacity(0.15),
            blurRadius: 24,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 62,
                height: 62,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: _C.accent1, width: 2.5),
                  boxShadow: [
                    BoxShadow(color: _C.accent1.withOpacity(0.6), blurRadius: 20),
                  ],
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/avatar_default.png',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => CircleAvatar(
                      backgroundColor: _C.surface,
                      child: Text(
                        widget.username.isNotEmpty
                            ? widget.username[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          color: _C.accent1,
                          fontWeight: FontWeight.w900,
                          fontSize: 24,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.username,
                      style: const TextStyle(
                        color: _C.text,
                        fontWeight: FontWeight.w900,
                        fontSize: 22,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.role.toUpperCase(),
                      style: TextStyle(
                        color: _roleColor(widget.role),
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _C.accent1.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _C.accent1, width: 1.2),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.verified_user, color: _C.accent1, size: 13),
                    const SizedBox(width: 5),
                    Text(
                      widget.expiredDate,
                      style: const TextStyle(
                        color: _C.accent1,
                        fontWeight: FontWeight.w900,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(height: 1, color: _C.border),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _StatusBox(
                  Icons.bug_report,
                  _bugMode == "group"
                      ? "${widget.listBugGroup.length}"
                      : "${widget.listBug.length}",
                  "BUGS",
                  is3DNeo: _is3DNeo,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: _StatusBox(
                  Icons.flash_on,
                  "GACOR",
                  "RATE",
                  is3DNeo: false,
                  highlight: true,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: _StatusBox(
                  Icons.verified,
                  "ACTIVE",
                  "STATUS",
                  is3DNeo: false,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // MODE SLIDER — 8 HALAMAN
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildModeSlider() {
    return Column(
      children: [
        // ═══════════════════════════════════════════════════════
        // BANNER ATAS
        // ═══════════════════════════════════════════════════════
        Container(
          height: 140,
          margin: const EdgeInsets.only(bottom: 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: _C.borderLit, width: 1.5),
            image: const DecorationImage(
              image: AssetImage('assets/images/otax_banner.png'),
              fit: BoxFit.cover,
              onError: _bannerError,
            ),
            gradient: LinearGradient(
              colors: [Colors.black, _C.accent1.withOpacity(0.25)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                left: 20, top: 25,
                child: Row(
                  children: [
                    Container(
                      width: 44, height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _C.accent1,
                        boxShadow: [
                          BoxShadow(color: _C.accent1.withOpacity(0.7), blurRadius: 22),
                        ],
                      ),
                      child: const Icon(Icons.whatshot, color: Colors.black, size: 24),
                    ),
                    const SizedBox(width: 14),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'TWO MENU',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Pilih menu yang tersedia bosque!',
                          style: TextStyle(color: Colors.white70, fontSize: 11),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // ═══════════════════════════════════════════════════════
        // PageView — 8 HALAMAN
        // ═══════════════════════════════════════════════════════
        SizedBox(
          height: MediaQuery.of(context).size.height * .55,
          child: PageView(
            controller: _modeController,
            scrollDirection: Axis.horizontal,
            physics: const PageScrollPhysics(),
            onPageChanged: (i) => setState(() => _currentPage = i),
            children: [
              // ─── 3 MODE CARD LAMA ───
              _buildModeCard(
                floatAnim: _modeFloatAnims[0],
                color: _C.accent1,
                icon: Icons.bug_report,
                badge: 'RECOMMENDED',
                badgeColor: _C.yellow,
                title: 'SHADOW BUG',
                desc: 'Bug Tanpa Custom',
                btnText: 'BUKA SHADOW MALIG4NT BUG',
                onPressed: () {
                  setState(() {
                    _bugMode = 'number';
                    targetCtrl.clear();
                    _updateSelectedBug();
                    _modeSelected = true;
                  });
                },
              ),
              _buildModeCard(
                floatAnim: _modeFloatAnims[1],
                color: _C.pink,
                icon: Icons.groups,
                badge: 'GROUP',
                badgeColor: _C.yellow,
                title: 'BUG GROUP',
                desc: 'Ledakkan Bug Ke Grup WA',
                btnText: 'BUKA BUG GROUP',
                onPressed: () {
                  setState(() {
                    _bugMode = 'group';
                    targetCtrl.clear();
                    _updateSelectedBug();
                    _modeSelected = true;
                  });
                },
              ),
              _buildModeCard(
                floatAnim: _modeFloatAnims[2],
                color: _C.emerald,
                icon: Icons.code,
                badge: 'CUSTOM',
                badgeColor: _C.yellow,
                title: 'TEST FUNCTION',
                desc: 'Eksekusi JS Custom',
                btnText: 'BUKA FUNCTION',
                onPressed: () {
                  setState(() {
                    _bugMode = 'testfunc';
                    targetCtrl.clear();
                    loopCtrl.clear();
                    codeCtrl.clear();
                    _modeSelected = true;
                  });
                },
              ),

              // ─── 5 TOMBOL BARU ───
              for (int i = 0; i < _extraButtons.length; i++)
                _buildExtraModeCard(
                  floatAnim: _extraFloatAnims[i],
                  color: _extraButtons[i]['color'] as Color,
                  icon: _extraButtons[i]['icon'] as IconData,
                  badge: _extraButtons[i]['badge'] as String,
                  title: _extraButtons[i]['title'] as String,
                  desc: _extraButtons[i]['desc'] as String,
                  btnText: _extraButtons[i]['btnText'] as String,
                  onPressed: _extraButtons[i]['onTap'] as VoidCallback,
                ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        // ═══════════════════════════════════════════════════════
        // INDIKATOR — 8 dots
        // ═══════════════════════════════════════════════════════
        SmoothPageIndicator(
          controller: _modeController,
          count: 8,
          effect: ExpandingDotsEffect(
            activeDotColor: _currentPage < 3
                ? (_currentPage == 0
                    ? _C.accent1
                    : _currentPage == 1
                        ? _C.pink
                        : _C.emerald)
                : (_extraButtons[_currentPage - 3]['color'] as Color),
            dotColor: _C.border.withOpacity(0.4),
            dotHeight: 8,
            dotWidth: 8,
            expansionFactor: 3,
          ),
        ),

        const SizedBox(height: 24),

        // ═══════════════════════════════════════════════════════
        // LABEL HALAMAN
        // ═══════════════════════════════════════════════════════
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: _C.accent1.withOpacity(0.08),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _C.accent1.withOpacity(0.4), width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _currentPage < 3 ? Icons.bug_report : Icons.auto_awesome,
                color: _currentPage < 3
                    ? (_currentPage == 0
                        ? _C.accent1
                        : _currentPage == 1
                            ? _C.pink
                            : _C.emerald)
                    : (_extraButtons[_currentPage - 3]['color'] as Color),
                size: 14,
              ),
              const SizedBox(width: 8),
              Text(
                _currentPage < 3
                    ? 'MODE ${_currentPage + 1} / 8'
                    : 'EXTRA ${_currentPage - 2} / 6',
                style: const TextStyle(
                  color: _C.text,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '• geser →',
                style: TextStyle(
                  color: _C.textDim,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Footer note
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _C.accent1.withOpacity(0.08),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: _C.accent1.withOpacity(0.4), width: 1.2),
          ),
          child: Row(
            children: [
              Container(
                width: 36, height: 36,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: _C.accent1,
                ),
                child: const Icon(Icons.verified, color: Colors.black, size: 18),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Semua module 100% real work, no gimmick!',
                      style: TextStyle(
                        color: _C.text,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      '• SHADOW MALIG4NT TEAM',
                      style: TextStyle(color: _C.accent1, fontSize: 11, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // EXTRA MODE CARD — FLOAT ANIMATION
  // ═══════════════════════════════════════════════════════════════
  Widget _buildExtraModeCard({
    required Animation<double> floatAnim,
    required Color color,
    required IconData icon,
    required String badge,
    required String title,
    required String desc,
    required String btnText,
    required VoidCallback onPressed,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 10),
        padding: const EdgeInsets.all(24),
        color: Colors.transparent,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedBuilder(
              animation: floatAnim,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, floatAnim.value),
                  child: child,
                );
              },
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 110, height: 110,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: color.withOpacity(0.55),
                          blurRadius: 30,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Icon(icon, color: Colors.black, size: 55),
                  ),
                  Positioned(
                    top: -10, right: -30,
                    child: Transform.rotate(
                      angle: -0.15,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: _C.yellow,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.black, width: 2),
                        ),
                        child: Text(
                          badge,
                          style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.w900,
                            fontSize: 11,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            Text(
              title,
              style: const TextStyle(
                color: _C.text,
                fontSize: 30,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              desc,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _C.textSub,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.black, width: 2.5),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.5),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    btnText,
                    style: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w900,
                      fontSize: 14,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward, color: Colors.black, size: 18),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // MODE CARD LAMA — FLOAT ANIMATION
  // ═══════════════════════════════════════════════════════════════
  Widget _buildModeCard({
    required Animation<double> floatAnim,
    required Color color,
    required IconData icon,
    required String badge,
    required Color badgeColor,
    required String title,
    required String desc,
    required String btnText,
    required VoidCallback onPressed,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 10),
        padding: const EdgeInsets.all(24),
        color: Colors.transparent,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedBuilder(
              animation: floatAnim,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, floatAnim.value),
                  child: child,
                );
              },
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 110, height: 110,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: color.withOpacity(0.55),
                          blurRadius: 30,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Icon(icon, color: Colors.black, size: 55),
                  ),
                  Positioned(
                    top: -10, right: -30,
                    child: Transform.rotate(
                      angle: -0.15,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: badgeColor,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.black, width: 2),
                        ),
                        child: Text(
                          badge,
                          style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.w900,
                            fontSize: 11,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            Text(
              title,
              style: const TextStyle(
                color: _C.text,
                fontSize: 30,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              desc,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _C.textSub,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.black, width: 2.5),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.5),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    btnText,
                    style: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w900,
                      fontSize: 14,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward, color: Colors.black, size: 18),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTargetInput() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _C.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _C.borderLit, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.phone_android, color: _C.accent1, size: 18),
              const SizedBox(width: 8),
              Text(
                _bugMode == 'testfunc' ? 'TARGET NOMOR' : 'NOMOR TARGET',
                style: const TextStyle(
                  color: _C.accent1,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_bugMode == 'number' || _bugMode == 'testfunc')
            _CountryPhoneInput(
              controller: targetCtrl,
              countryCode: _countryCode,
              countryFlag: _countryFlag,
              onCountryTap: _showCountryPicker,
              is3DNeo: _is3DNeo,
            )
          else
            _BugInput(
              controller: targetCtrl,
              hint: 'https://chat.whatsapp.com/...',
              keyboardType: TextInputType.url,
              icon: Icons.link,
              is3DNeo: _is3DNeo,
            ),
        ],
      ),
    );
  }

  void _showCountryPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: _C.card,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: _C.accent1,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'PILIH NEGARA',
              style: TextStyle(
                color: _C.text,
                fontSize: 14,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 20),
            _countryOption('🇮🇩', '+62', 'Indonesia'),
            _countryOption('🇲🇾', '+60', 'Malaysia'),
            _countryOption('🇸🇬', '+65', 'Singapore'),
            _countryOption('🇹🇭', '+66', 'Thailand'),
            _countryOption('🇻🇳', '+84', 'Vietnam'),
            _countryOption('🇵🇭', '+63', 'Philippines'),
            _countryOption('🇮🇳', '+91', 'India'),
            _countryOption('🇺🇸', '+1', 'United States'),
          ],
        ),
      ),
    );
  }

  Widget _countryOption(String flag, String code, String name) {
    final active = _countryCode == code;
    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
        setState(() {
          _countryFlag = flag;
          _countryCode = code;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: active ? _C.accent1.withOpacity(0.15) : _C.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: active ? _C.accent1 : _C.border,
            width: active ? 2 : 1.5,
          ),
        ),
        child: Row(
          children: [
            Text(flag, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                name,
                style: const TextStyle(
                  color: _C.text,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              code,
              style: const TextStyle(
                color: _C.accent1,
                fontSize: 14,
                fontWeight: FontWeight.w900,
                fontFamily: 'ShareTechMono',
              ),
            ),
            if (active) ...[
              const SizedBox(width: 8),
              const Icon(Icons.check_circle_rounded,
                  color: _C.accent1, size: 18),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLoopInput() {
    return _InputSection(
      icon: Icons.repeat_rounded,
      label: 'Jumlah Loop',
      is3DNeo: _is3DNeo,
      child: _BugInput(
        controller: loopCtrl,
        hint: 'Contoh: 10',
        keyboardType: TextInputType.number,
        icon: Icons.repeat_rounded,
        is3DNeo: _is3DNeo,
      ),
    );
  }

  Widget _buildCodeInput() {
    return _InputSection(
      icon: Icons.code_rounded,
      label: 'Function Code (JS)',
      is3DNeo: _is3DNeo,
      child: Container(
        decoration: BoxDecoration(
          color: _C.surface,
          borderRadius: BorderRadius.circular(_is3DNeo ? 0 : 14),
          border: Border.all(color: _C.borderLit, width: 1.5),
        ),
        padding: const EdgeInsets.all(14),
        child: TextField(
          controller: codeCtrl,
          maxLines: 8,
          style: const TextStyle(
            color: _C.text,
            fontSize: 12,
            fontFamily: 'ShareTechMono',
          ),
          decoration: const InputDecoration(
            hintText:
                'async function myFunc(sock, target) {\n  // paste your bug code here\n  await sock.sendMessage(target, { text: "Hello" });\n}',
            hintStyle: TextStyle(
              color: _C.textDim,
              fontSize: 12,
              fontFamily: 'ShareTechMono',
            ),
            border: InputBorder.none,
          ),
        ),
      ),
    );
  }

  Widget _buildBugSelector() {
    final bugs = _bugMode == "group" ? widget.listBugGroup : widget.listBug;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _C.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _C.borderLit, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.bug_report, color: _C.yellow, size: 18),
              const SizedBox(width: 8),
              const Text(
                'PILIH BUG',
                style: TextStyle(
                  color: _C.yellow,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                ),
              ),
              const Spacer(),
              Text(
                '${bugs.length}/${bugs.length}',
                style: const TextStyle(color: _C.textDim, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 150,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: bugs.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, index) {
                final bug = bugs[index];
                final selected = selectedBugId == bug["bug_id"];
                return GestureDetector(
                  onTap: () => setState(() => selectedBugId = bug["bug_id"]),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: 240,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: selected
                          ? LinearGradient(
                              colors: [
                                _C.accent1.withOpacity(0.35),
                                _C.accent1.withOpacity(0.05),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : null,
                      color: selected ? null : _C.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: selected ? _C.accent1 : _C.border,
                        width: selected ? 2.5 : 1.2,
                      ),
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                color: _C.accent1.withOpacity(0.4),
                                blurRadius: 24,
                                spreadRadius: 2,
                              ),
                            ]
                          : null,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 42, height: 42,
                              decoration: BoxDecoration(
                                color: _C.accent1,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.shield, color: Colors.black, size: 22),
                            ),
                            const Spacer(),
                            if (selected)
                              Container(
                                width: 26, height: 26,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: _C.accent1,
                                ),
                                child: const Icon(Icons.check, color: Colors.black, size: 16),
                              ),
                          ],
                        ),
                        const Spacer(),
                        Text(
                          bug["bug_name"].toString().toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: _C.text,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: _C.bg,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: _C.borderLit, width: 1),
                          ),
                          child: Text(
                            bug["bug_id"].toString(),
                            style: const TextStyle(
                              color: _C.accent1,
                              fontSize: 10,
                              fontFamily: 'ShareTechMono',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSenderCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _C.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _C.borderLit, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.compare_arrows, color: _C.accent1, size: 18),
              const SizedBox(width: 8),
              const Text(
                'PILIH SENDER',
                style: TextStyle(
                  color: _C.accent1,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: _C.accent1.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _C.accent1, width: 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6, height: 6,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: _C.accent1,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '${_globalSenders.length} online',
                      style: const TextStyle(
                        color: _C.accent1,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _SenderOption(
                  icon: FontAwesomeIcons.user,
                  label: 'PRIBADI',
                  sublabel: '× Kosong',
                  selected: _senderType == 'private',
                  locked: false,
                  is3DNeo: _is3DNeo,
                  onTap: () => setState(() => _senderType = 'private'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SenderOption(
                  icon: FontAwesomeIcons.globe,
                  label: 'GLOBAL',
                  sublabel: '${_globalSenders.length}/30 used',
                  selected: _senderType == 'global',
                  locked: !canAccessGlobalSender,
                  is3DNeo: _is3DNeo,
                  onTap: () {
                    if (!canAccessGlobalSender) {
                      _showAlert('Akses Ditolak',
                          'Sender Global hanya untuk Acces VIP! Buy Vip? upgrade Ke @xyzyanzzi');
                      return;
                    }
                    setState(() => _senderType = 'global');
                    _loadGlobalSenders();
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Sisa: ${30 - _globalSenders.length} / 30 kirim',
            style: const TextStyle(color: _C.textDim, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildSendButton() {
    return GestureDetector(
      onTap: _isSending ? null : _sendBug,
      child: Container(
        height: 60,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: _C.btnGrad,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.black, width: 2.5),
          boxShadow: [
            BoxShadow(
              color: _C.accent1.withOpacity(0.5),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Center(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: _isSending
                ? const Row(
                    key: ValueKey('sending'),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 20, height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2.5, color: Colors.black),
                      ),
                      SizedBox(width: 12),
                      Text(
                        'MENGIRIM...',
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  )
                : const Row(
                    key: ValueKey('idle'),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.send, color: Colors.black, size: 22),
                      SizedBox(width: 10),
                      Text(
                        'KIRIM BUG',
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildResultBanner() {
    if (_responseMsg == null) return const SizedBox();
    final parts = _responseMsg!.split('|');
    final type = parts[0];
    final msg = parts.length > 1 ? parts[1] : '';

    Color color;
    IconData icon;
    switch (type) {
      case 'success':
        color = _C.emerald;
        icon = Icons.check_circle_rounded;
        break;
      case 'warning':
        color = _C.amber;
        icon = Icons.warning_rounded;
        break;
      default:
        color = _C.accent1;
        icon = Icons.error_rounded;
    }

    return FadeTransition(
      opacity: _resultFade,
      child: SlideTransition(
        position: _resultSlide,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: color, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.25),
                blurRadius: 22,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [color, color.withOpacity(0.6)],
                  ),
                ),
                child: Icon(icon, color: Colors.black, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      type == 'success'
                          ? 'Berhasil'
                          : type == 'warning'
                              ? 'Peringatan'
                              : 'Gagal',
                      style: TextStyle(
                        color: color,
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      msg,
                      style: const TextStyle(
                        color: _C.textSub,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () {
                  setState(() => _responseMsg = null);
                  _resultCtrl.reset();
                },
                child: const Icon(
                  Icons.close_rounded,
                  color: _C.textDim,
                  size: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// COUNTRY PHONE INPUT
// ═══════════════════════════════════════════════════════════════════
class _CountryPhoneInput extends StatefulWidget {
  final TextEditingController controller;
  final String countryCode;
  final String countryFlag;
  final VoidCallback onCountryTap;
  final bool is3DNeo;

  const _CountryPhoneInput({
    required this.controller,
    required this.countryCode,
    required this.countryFlag,
    required this.onCountryTap,
    this.is3DNeo = false,
  });

  @override
  State<_CountryPhoneInput> createState() => _CountryPhoneInputState();
}

class _CountryPhoneInputState extends State<_CountryPhoneInput> {
  bool _focused = false;
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() => _focused = _focus.hasFocus));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      decoration: BoxDecoration(
        color: _C.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _focused ? _C.accent1 : _C.borderLit,
          width: _focused ? 2 : 1.2,
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: widget.onCountryTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              decoration: const BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.horizontal(left: Radius.circular(14)),
                border: Border(
                  right: BorderSide(color: _C.borderLit, width: 1.2),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(widget.countryFlag, style: const TextStyle(fontSize: 20)),
                  const SizedBox(width: 6),
                  Text(
                    widget.countryCode,
                    style: const TextStyle(
                      color: _C.text,
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'ShareTechMono',
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(
                    Icons.arrow_drop_down_rounded,
                    color: _C.accent1,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: TextField(
              controller: widget.controller,
              focusNode: _focus,
              keyboardType: TextInputType.phone,
              style: const TextStyle(
                color: _C.text,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                fontFamily: 'ShareTechMono',
                letterSpacing: 1,
              ),
              cursorColor: _C.accent1,
              decoration: const InputDecoration(
                hintText: '62xxxxxxxxxx',
                hintStyle: TextStyle(
                  color: _C.textDim,
                  fontSize: 13,
                  letterSpacing: 0.5,
                ),
                border: InputBorder.none,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// WIDGET PENDUKUNG
// ═══════════════════════════════════════════════════════════════════
class _StatusBox extends StatelessWidget {
  final IconData icon;
  final String value;
  final String title;
  final bool is3DNeo;
  final bool highlight;

  const _StatusBox(
    this.icon,
    this.value,
    this.title, {
    this.is3DNeo = false,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = highlight ? _C.yellow : _C.accent1;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: _C.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.5), width: 1.5),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 14,
              fontWeight: FontWeight.w900,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: const TextStyle(
              color: _C.textDim,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class _InputSection extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget child;
  final bool is3DNeo;

  const _InputSection({
    required this.icon,
    required this.label,
    required this.child,
    this.is3DNeo = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _C.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _C.borderLit, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: _C.accent1, size: 18),
              const SizedBox(width: 8),
              Text(
                label.toUpperCase(),
                style: const TextStyle(
                  color: _C.accent1,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _BugInput extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final TextInputType keyboardType;
  final IconData icon;
  final bool is3DNeo;

  const _BugInput({
    required this.controller,
    required this.hint,
    required this.keyboardType,
    required this.icon,
    this.is3DNeo = false,
  });

  @override
  State<_BugInput> createState() => _BugInputState();
}

class _BugInputState extends State<_BugInput> {
  bool _focused = false;
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() => _focused = _focus.hasFocus));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      decoration: BoxDecoration(
        color: _C.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _focused ? _C.accent1 : _C.borderLit,
          width: _focused ? 2 : 1.2,
        ),
      ),
      child: TextField(
        controller: widget.controller,
        focusNode: _focus,
        keyboardType: widget.keyboardType,
        style: const TextStyle(
          color: _C.text,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        cursorColor: _C.accent1,
        decoration: InputDecoration(
          hintText: widget.hint,
          hintStyle: const TextStyle(
            color: _C.textDim,
            fontSize: 13,
          ),
          prefixIcon: Icon(widget.icon, color: _C.accent1, size: 18),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }
}

class _SenderOption extends StatefulWidget {
  final IconData icon;
  final String label;
  final String sublabel;
  final bool selected;
  final bool locked;
  final bool is3DNeo;
  final VoidCallback onTap;

  const _SenderOption({
    required this.icon,
    required this.label,
    required this.sublabel,
    required this.selected,
    required this.locked,
    required this.onTap,
    this.is3DNeo = false,
  });

  @override
  State<_SenderOption> createState() => _SenderOptionState();
}

class _SenderOptionState extends State<_SenderOption> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
          decoration: BoxDecoration(
            gradient: widget.selected
                ? LinearGradient(
                    colors: [
                      _C.accent1.withOpacity(0.25),
                      _C.accent1.withOpacity(0.05),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            color: widget.selected ? null : _C.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: widget.selected ? _C.accent1 : _C.border,
              width: widget.selected ? 2 : 1.2,
            ),
            boxShadow: widget.selected
                ? [
                    BoxShadow(
                      color: _C.accent1.withOpacity(0.35),
                      blurRadius: 18,
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    widget.icon,
                    color: widget.selected ? _C.accent1 : _C.textDim,
                    size: 22,
                  ),
                  if (widget.locked)
                    Positioned(
                      right: -6, top: -6,
                      child: Container(
                        width: 14, height: 14,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: _C.amber,
                        ),
                        child: const Icon(Icons.lock, color: Colors.black, size: 8),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                widget.label,
                style: TextStyle(
                  color: widget.selected ? _C.accent1 : _C.text,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                widget.sublabel,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: widget.selected
                      ? _C.accent1.withOpacity(0.8)
                      : _C.textDim,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
//  🎖 IMAGE BACKGROUND — SAMA SEPERTI dashboard_page.dart
// ═══════════════════════════════════════════════════════════════════
class _ImageBackground extends StatelessWidget {
  final String assetPath;
  final bool is3DNeo;
  const _ImageBackground({required this.assetPath, this.is3DNeo = false});

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
        color: _C.bg,
        child: Stack(fit: StackFit.expand, children: [
          Image.asset(assetPath, fit: BoxFit.cover, alignment: Alignment.center,
            cacheWidth: 1080, filterQuality: FilterQuality.low, gaplessPlayback: true,
            errorBuilder: (_, __, ___) => Container(color: _C.bg,
              child: CustomPaint(painter: _KremGridPainter(), size: Size.infinite))),
          Container(color: _C.bg.withOpacity(0.78)),
          RepaintBoundary(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter, end: Alignment.bottomCenter,
                  colors: [_C.bg.withOpacity(0.6), Colors.transparent, _C.bg.withOpacity(0.75)],
                  stops: const [0.0, 0.5, 1.0]),
              ),
            ),
          ),
          IgnorePointer(child: RepaintBoundary(
            child: CustomPaint(painter: _KremGridPainter(), size: Size.infinite))),
          IgnorePointer(child: RepaintBoundary(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center, radius: 1.0,
                  colors: [Colors.transparent, _C.bg.withOpacity(0.6)],
                  stops: const [0.55, 1.0]),
              ),
            ),
          )),
        ]),
      ),
    );
  }
}

class _KremGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()..color = _C.border.withOpacity(0.12)..strokeWidth = 0.6;
    const step = 32.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
  }
  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

// ═══════════════════════════════════════════════════════════════════
// WAVE PAINTER (masih dipakai kalau ada)
// ═══════════════════════════════════════════════════════════════════
class _WavePainter extends CustomPainter {
  final double t;

  _WavePainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withOpacity(0.15)
      ..style = PaintingStyle.fill;
    final path = Path();
    path.moveTo(0, size.height);
    for (double x = 0; x <= size.width; x++) {
      final y = size.height * 0.5 +
          math.sin((x / size.width * 4 * math.pi) + (t * math.pi * 2)) *
              size.height *
              0.15;
      path.lineTo(x, y);
    }
    path.lineTo(size.width, size.height);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_WavePainter old) => old.t != t;
}

// ═══════════════════════════════════════════════════════════════════
// GRADIENT BUTTON
// ═══════════════════════════════════════════════════════════════════
class _GradBtn extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  final bool fullWidth;
  final bool is3DNeo;

  const _GradBtn({
    required this.label,
    required this.onTap,
    this.fullWidth = false,
    this.is3DNeo = false,
  });

  @override
  State<_GradBtn> createState() => _GradBtnState();
}

class _GradBtnState extends State<_GradBtn> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) {
        setState(() => _down = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _down = false),
      child: AnimatedScale(
        scale: _down ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Container(
          height: 48,
          width: widget.fullWidth ? double.infinity : null,
          decoration: BoxDecoration(
            gradient: _C.btnGrad,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.black, width: 2),
            boxShadow: [
              BoxShadow(
                color: _C.accent1.withOpacity(0.45),
                blurRadius: 18,
                spreadRadius: 2,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Center(
            child: Text(
              widget.label,
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.w900,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

void _bannerError(Object exception, StackTrace? stackTrace) {
  // Fallback kalau banner error
}