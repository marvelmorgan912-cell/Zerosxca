import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:video_player/video_player.dart';

import 'fingerprint_verify.dart';
import 'buy_account.dart';
import 'free_trial.dart';

// ─── SHADOW MALIG4NT PALETTE (DARK EMERALD) ───────────────────────
class _C {
  static const bg         = Color(0xFF05070A);
  static const cardBg     = Color(0xFF0A1212);
  static const border     = Color(0xFF1A2626);
  static const borderLit  = Color(0xFF26332F);

  static const emerald    = Color(0xFF34D399);
  static const emeraldDim = Color(0xFF10B981);
  static const cyan       = Color(0xFF22D3EE);
  static const violet     = Color(0xFFA78BFA);
  static const gold       = Color(0xFFFBBF24);

  static const text       = Color(0xFFFFFFFF);
  static const textSub    = Color(0xFF9CA3AF);
  static const textDim    = Color(0xFF4B5563);

  static const emeraldGrad = LinearGradient(
    colors: [Color(0xFF6EE7B7), Color(0xFF34D399), Color(0xFF10B981)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

// ═══════════════════════════════════════════════════════════════════
// INTRO DATA MODEL
// ═══════════════════════════════════════════════════════════════════
class _IntroData {
  final String badge;
  final String title;
  final String description;
  final Color accentColor;
  final String imagePath;
  final bool isIcon;

  _IntroData({
    required this.badge,
    required this.title,
    required this.description,
    required this.accentColor,
    required this.imagePath,
    this.isIcon = false,
  });
}

final List<_IntroData> _introPages = [
  _IntroData(
    badge: 'SISTEM UTAMA',
    title: 'SHADOW MALIG4NT',
    description:
        'Aplikasi utilitas cyber serbaguna generasi baru yang menghadirkan performa tinggi, proteksi keamanan menyeluruh, sistem modular canggih, dan integrasi multi-server tanpa hambatan.',
    accentColor: const Color(0xFFE11D48),
    imagePath: 'assets/images/reze.png',
  ),
  _IntroData(
    badge: 'SUPPORT',
    title: 'DEVELOPER',
    description:
        'Dirancang dan dikembangkan oleh Robetz sebagai Engine Architect yang merancang struktur sistem modular berkecepatan tinggi, latensi rendah, serta stabilitas server responsif.',
    accentColor: const Color(0xFFF97316),
    imagePath: 'assets/images/xyanz.png',
  ),
  _IntroData(
    badge: 'EXECUTIVE OWNER',
    title: 'PEMILIK PROJECT',
    description:
        'Nucxk sebagai Executive Owner dan pencetus visi utama Shadow, memimpin perkembangan ekosistem serta keseimbangan komunitas Spider-Verse yang solid.',
    accentColor: const Color(0xFFFBBF24),
    imagePath: 'assets/images/xyanzzi.png',
  ),
  _IntroData(
    badge: 'DASHBOARD ACCESS',
    title: 'SELAMAT DATANG',
    description:
        'Selamat memasuki Landing SHADOW MALIG4NT! Seluruh modul eksklusif, fitur otomasi, dan proteksi sistem telah siap untuk Anda operasikan secara maksimal.',
    accentColor: _C.emerald,
    imagePath: 'assets/images/twoblue.png',
  ),
];

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage>
    with TickerProviderStateMixin {
  bool _fingerprintVerified = false;
  bool _showIntro = true;

  final PageController _pageController = PageController();
  int _currentIntroPage = 0;

  // Controllers for Landing Page
  late AnimationController _bgCtrl;
  late AnimationController _entranceCtrl;
  late AnimationController _btnCtrl;
  late AnimationController _floatCtrl;

  late Animation<double> _fade;
  late Animation<Offset> _slide;
  late Animation<double> _btnGlow;

  // 🎬 Video Banner Controller
  late VideoPlayerController _videoCtrl;
  bool _videoReady = false;

  @override
  void initState() {
    super.initState();

    _bgCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 30))
      ..repeat();

    _entranceCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1400));
    _fade = CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOutQuad);
    _slide = Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero)
        .animate(CurvedAnimation(
            parent: _entranceCtrl, curve: Curves.easeOutCubic));

    _btnCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2000))
      ..repeat(reverse: true);
    _btnGlow = Tween<double>(begin: 0.3, end: 0.7)
        .animate(CurvedAnimation(parent: _btnCtrl, curve: Curves.easeInOutSine));

    _floatCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2500))
      ..repeat(reverse: true);

    _entranceCtrl.forward();

    // 🎬 Inisialisasi video banner
    _videoCtrl = VideoPlayerController.asset('assets/videos/landing_intro.mp4')
      ..initialize().then((_) {
        if (mounted) {
          setState(() => _videoReady = true);
          _videoCtrl.setLooping(true);
          _videoCtrl.setVolume(0);
          _videoCtrl.play();
        }
      }).catchError((_) {
        if (mounted) setState(() => _videoReady = false);
      });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _bgCtrl.dispose();
    _entranceCtrl.dispose();
    _btnCtrl.dispose();
    _floatCtrl.dispose();
    _videoCtrl.dispose();
    super.dispose();
  }

  Future<void> _openUrl(String url) async {
    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  void _goToBuyAccount() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const BuyAccountPage()),
    );
  }

  void _goToFreeTrial() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const FreeTrialPage()),
    );
  }

  void _nextIntroPage() {
    if (_currentIntroPage == _introPages.length - 1) {
      setState(() {
        _showIntro = false;
      });
    } else {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_fingerprintVerified) {
      return FingerprintVerifyPage(
        title: 'VERIFIKASI SIDIK JARI',
        subtitle: 'Tekan & tahan sampai 100% untuk lanjut',
        onVerified: () {
          if (mounted) {
            setState(() => _fingerprintVerified = true);
          }
        },
        onCancel: () {},
      );
    }

    if (_showIntro) {
      return _buildIntroScreen();
    }

    return Scaffold(
      backgroundColor: _C.bg,
      body: Stack(
        children: [
          Positioned.fill(
            child: _AnimatedBg(bgCtrl: _bgCtrl),
          ),
          SafeArea(
            child: FadeTransition(
              opacity: _fade,
              child: SlideTransition(
                position: _slide,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                  child: Column(
                    children: [
                      const SizedBox(height: 16),
                      _buildTopBanner(),
                      const SizedBox(height: 32),
                      _buildTitleSection(),
                      const SizedBox(height: 22),
                      _buildRibbonDivider(),
                      const SizedBox(height: 22),
                      _buildBadgesSection(),
                      const SizedBox(height: 22),
                      _buildSubtitleText(),
                      const SizedBox(height: 48),
                      _buildLoginButton(),
                      const SizedBox(height: 14),
                      _buildSupportButton(),
                      const SizedBox(height: 40),
                      _buildFooter(),
                      const SizedBox(height: 24),
                      _buildHiddenFeatures(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // INTRO SCREEN
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildIntroScreen() {
    final currentColor = _introPages[_currentIntroPage].accentColor;

    return Scaffold(
      backgroundColor: _C.bg,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() => _currentIntroPage = index);
                },
                itemCount: _introPages.length,
                itemBuilder: (context, index) {
                  final data = _introPages[index];
                  return _buildIntroCard(data);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: List.generate(
                      _introPages.length,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.only(right: 8),
                        height: 8,
                        width: _currentIntroPage == index ? 24 : 8,
                        decoration: BoxDecoration(
                          color: _currentIntroPage == index
                              ? currentColor
                              : _C.border,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  _PressableBtn(
                    onTap: _nextIntroPage,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        color: currentColor,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: currentColor.withOpacity(0.4),
                            blurRadius: 15,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Text(
                            _currentIntroPage == _introPages.length - 1
                                ? 'MASUK LANDING'
                                : 'LANJUTKAN',
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 13,
                              letterSpacing: 1.0,
                              fontFamily: 'Qaxer', // ✅ Font Qaxer
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            _currentIntroPage == _introPages.length - 1
                                ? Icons.rocket_launch_rounded
                                : Icons.arrow_forward_rounded,
                            color: Colors.black,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIntroCard(_IntroData data) {
    return Center(
      child: AnimatedBuilder(
        animation: _floatCtrl,
        builder: (context, child) {
          final offsetY = math.sin(_floatCtrl.value * math.pi * 2) * 10;
          return Transform.translate(
            offset: Offset(0, offsetY),
            child: child,
          );
        },
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(
            color: _C.cardBg,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: _C.border, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: data.accentColor.withOpacity(0.15),
                blurRadius: 40,
                spreadRadius: 0,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(color: data.accentColor),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: Colors.black,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'SLIDE PAGE • 0${_introPages.indexOf(data) + 1}',
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 10,
                              letterSpacing: 1.5,
                              fontFamily: 'Qaxer', // ✅ Font Qaxer
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          data.badge,
                          style: TextStyle(
                            color: data.accentColor,
                            fontSize: 9,
                            letterSpacing: 1.0,
                            fontFamily: 'Qaxer', // ✅ Font Qaxer
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          image: DecorationImage(
                            image: AssetImage(data.imagePath),
                            fit: BoxFit.cover,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: data.accentColor.withOpacity(0.5),
                              blurRadius: 30,
                              spreadRadius: 2,
                            ),
                          ],
                          border:
                              Border.all(color: data.accentColor, width: 2),
                        ),
                      ),
                      const SizedBox(height: 24),
                      ShaderMask(
                        shaderCallback: (b) => LinearGradient(
                          colors: [Colors.white, data.accentColor],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ).createShader(b),
                        child: Text(
                          data.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 24,
                            color: Colors.white,
                            letterSpacing: 2.0,
                            fontFamily: 'Qaxer', // ✅ Font Qaxer
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: 40,
                        height: 3,
                        decoration: BoxDecoration(
                          color: data.accentColor,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        data.description,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: _C.textSub,
                          fontSize: 13.5,
                          height: 1.7,
                          letterSpacing: 0.3,
                          fontFamily: 'Qaxer', // ✅ Font Qaxer
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // 🎬 TOP BANNER
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildTopBanner() {
    return Container(
      width: double.infinity,
      height: 190,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [Color(0xFF0B1414), Color(0xFF050707)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: _C.border, width: 1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (_videoReady)
              FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: _videoCtrl.value.size.width,
                  height: _videoCtrl.value.size.height,
                  child: VideoPlayer(_videoCtrl),
                ),
              )
            else
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF0B1414), Color(0xFF050707)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            Container(
              color: Colors.black.withOpacity(0.15),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitleSection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'TWO',
          style: TextStyle(
            color: Colors.white,
            fontSize: 44,
            letterSpacing: 1.5,
            height: 1,
            fontFamily: 'Qaxer', // ✅ Font Qaxer
          ),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            color: _C.emerald,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: _C.emerald.withOpacity(0.45),
                blurRadius: 22,
                spreadRadius: 1,
              ),
            ],
          ),
          child: const Text(
            'BLUE',
            style: TextStyle(
              color: Colors.black,
              fontSize: 26,
              letterSpacing: 0.5,
              height: 1,
              fontFamily: 'Qaxer', // ✅ Font Qaxer
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRibbonDivider() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: Container(
            height: 1.2,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  _C.emerald.withOpacity(0.5),
                ],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF0A1212),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _C.emerald.withOpacity(0.5),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: _C.emerald.withOpacity(0.15),
                blurRadius: 14,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.auto_awesome, color: _C.emerald, size: 13),
              SizedBox(width: 8),
              Text(
                'SHADOW MALIG4NT',
                style: TextStyle(
                  color: _C.emerald,
                  fontSize: 12,
                  letterSpacing: 1.2,
                  fontFamily: 'Qaxer', // ✅ Font Qaxer
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            height: 1.2,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  _C.emerald.withOpacity(0.5),
                  Colors.transparent,
                ],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBadgesSection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildBadge('STABIL', Icons.verified_user, _C.emerald),
        const SizedBox(width: 10),
        _buildBadge('GACOR', Icons.local_fire_department, _C.emerald),
        const SizedBox(width: 10),
        _buildBadge('TERBARU', Icons.update, _C.emerald),
      ],
    );
  }

  Widget _buildBadge(String text, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.5), width: 1),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontFamily: 'Qaxer', // ✅ Font Qaxer
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubtitleText() {
    return const Text(
      'Aplikasi Bug X Rat Terbaru Dan Selalu Update',
      textAlign: TextAlign.center,
      style: TextStyle(
        color: _C.textSub,
        fontSize: 14,
        fontFamily: 'Qaxer', // ✅ Font Qaxer
      ),
    );
  }

  Widget _buildLoginButton() {
    return AnimatedBuilder(
      animation: _btnCtrl,
      builder: (_, __) => _PressableBtn(
        onTap: () => Navigator.pushNamed(context, '/login'),
        child: Container(
          width: double.infinity,
          height: 60,
          decoration: BoxDecoration(
            color: _C.emerald,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: _C.emerald.withOpacity(_btnGlow.value * 0.5),
                blurRadius: 25,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.login_rounded, color: Colors.black, size: 22),
              SizedBox(width: 12),
              Text(
                'LOGIN TO APK',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 16,
                  letterSpacing: 1.0,
                  fontFamily: 'Qaxer', // ✅ Font Qaxer
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSupportButton() {
    return _PressableBtn(
      onTap: () => _openUrl('https://t.me/robetzstur'),
      child: Container(
        width: double.infinity,
        height: 60,
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _C.borderLit, width: 1.5),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.support_agent_rounded, color: _C.textSub, size: 22),
            SizedBox(width: 12),
            Text(
              'HUBUNGI SUPPORT (CS)',
              style: TextStyle(
                color: _C.textSub,
                fontSize: 15,
                letterSpacing: 1.0,
                fontFamily: 'Qaxer', // ✅ Font Qaxer
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Column(
      children: [
        const Text(
          '© 2026 APK BUG SHADOW MALIG4NT',
          style: TextStyle(
            color: _C.textDim,
            fontSize: 12,
            fontFamily: 'Qaxer', // ✅ Font Qaxer
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'All Systems Operational & Protected',
          style: TextStyle(
            color: _C.textDim.withOpacity(0.6),
            fontSize: 11,
            fontFamily: 'Qaxer', // ✅ Font Qaxer
          ),
        ),
      ],
    );
  }

  Widget _buildHiddenFeatures() {
    return Column(
      children: [
        const Divider(color: _C.border, height: 40),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextButton(
              onPressed: _goToBuyAccount,
              child: const Text(
                "Beli Akses",
                style: TextStyle(color: _C.gold, fontFamily: 'Qaxer'), // ✅ Font Qaxer
              ),
            ),
            const Text("|", style: TextStyle(color: _C.border)),
            TextButton(
              onPressed: _goToFreeTrial,
              child: const Text(
                "Free Trial 3H",
                style: TextStyle(color: _C.emerald, fontFamily: 'Qaxer'), // ✅ Font Qaxer
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ─── Custom Hexagon Logo Painter ───
class _HexLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {}

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─── Pressable Button ───
class _PressableBtn extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  const _PressableBtn({required this.child, required this.onTap});

  @override
  State<_PressableBtn> createState() => _PressableBtnState();
}

class _PressableBtnState extends State<_PressableBtn> {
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
        duration: const Duration(milliseconds: 140),
        child: AnimatedOpacity(
          opacity: _down ? 0.9 : 1.0,
          duration: const Duration(milliseconds: 140),
          child: widget.child,
        ),
      ),
    );
  }
}

// ─── Animated Background ───
class _AnimatedBg extends StatelessWidget {
  final AnimationController bgCtrl;
  const _AnimatedBg({required this.bgCtrl});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: bgCtrl,
      builder: (_, __) => CustomPaint(
        painter: _BgPainter(bgCtrl.value),
      ),
    );
  }
}

class _BgPainter extends CustomPainter {
  final double t;

  _BgPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = _C.bg;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    final grid = Paint()
      ..color = _C.border.withOpacity(0.1)
      ..strokeWidth = 0.5;
    const step = 45.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    final glow = Paint()
      ..shader = RadialGradient(
        colors: [
          _C.emerald.withOpacity(0.08 + math.sin(t * math.pi * 2) * 0.02),
          Colors.transparent,
        ],
        radius: 0.7,
      ).createShader(Rect.fromCircle(
        center: Offset(size.width / 2, size.height * 0.3),
        radius: size.width * 0.7,
      ));
    canvas.drawCircle(
      Offset(size.width / 2, size.height * 0.3),
      size.width * 0.7,
      glow,
    );
  }

  @override
  bool shouldRepaint(_BgPainter old) => old.t != t;
}