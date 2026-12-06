import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dashboard_page.dart';
import 'audio_manager.dart';

class AudioDashboardScreen extends StatefulWidget {
  final String username;
  final String password;
  final String role;
  final String expiredDate;
  final String sessionKey;
  final List<Map<String, dynamic>> listBug;
  final List<Map<String, dynamic>> listBugGroup;
  final List<Map<String, dynamic>> listDoos;
  final List<dynamic> news;
  final List<dynamic> jjVideos;
  final List<dynamic> thanksTo;

  const AudioDashboardScreen({
    super.key,
    required this.username,
    required this.password,
    required this.role,
    required this.expiredDate,
    required this.sessionKey,
    required this.listBug,
    required this.listBugGroup,
    required this.listDoos,
    required this.news,
    required this.jjVideos,
    required this.thanksTo,
  });

  @override
  State<AudioDashboardScreen> createState() => _AudioDashboardScreenState();
}

class _AudioDashboardScreenState extends State<AudioDashboardScreen>
    with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _eqController;
  late AnimationController _logoController;
  late AnimationController _floatController;
  late Animation<double> _floatAnimation;

  final AudioManager _audioManager = AudioManager();
  final List<double> _barHeights = List.generate(15, (index) => 5.0);

  @override
  void initState() {
    super.initState();

    // Putaran vinyl
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );

    // Putaran logo di tengah
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    );

    // Animasi gerak atas-bawah SELURUH VINYL PLAYER
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _floatAnimation = Tween<double>(begin: -8.0, end: 8.0).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );

    // Equalizer
    _eqController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    )..addListener(() {
        if (_audioManager.isPlaying) {
          setState(() {
            for (int i = 0; i < _barHeights.length; i++) {
              _barHeights[i] = 5.0 + (math.Random().nextDouble() * 30.0);
            }
          });
        }
      });

    _eqController.repeat();

    _audioManager.init().then((_) {
      if (_audioManager.isPlaying) {
        _startAnimations();
      }
    });

    _audioManager.addListener(_onAudioChanged);
  }

  void _startAnimations() {
    _rotationController.repeat();
    _logoController.repeat();
    _eqController.repeat();
    _floatController.repeat(reverse: true);
  }

  void _stopAnimations() {
    _rotationController.stop();
    _logoController.stop();
    _eqController.stop();
    _floatController.stop();
  }

  void _onAudioChanged() {
    if (!mounted) return;
    setState(() {
      if (_audioManager.isPlaying) {
        _startAnimations();
      } else {
        _stopAnimations();
      }
    });
  }

  @override
  void dispose() {
    _audioManager.removeListener(_onAudioChanged);
    _rotationController.dispose();
    _logoController.dispose();
    _eqController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  void _goToDashboard() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => DashboardPage(
          username: widget.username,
          password: widget.password,
          role: widget.role,
          expiredDate: widget.expiredDate,
          sessionKey: widget.sessionKey,
          listBug: widget.listBug,
          listBugGroup: widget.listBugGroup,
          listDoos: widget.listDoos,
          news: widget.news,
          jjVideos: widget.jjVideos,
          thanksTo: widget.thanksTo,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF07070B),
      body: Stack(
        children: [
          // ===== LATAR BELAKANG =====
          _buildStarfieldBackground(),

          // ===== KONTEN UTAMA =====
          SafeArea(
            child: SingleChildScrollView(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
              child: Column(
                children: [
                  _buildHeader(),
                  const SizedBox(height: 20),
                  _buildTitleSection(),
                  const SizedBox(height: 30),
                  _buildVinylPlayer(),
                  const SizedBox(height: 20),
                  _buildTrackInfo(),
                  const SizedBox(height: 30),
                  _buildEnterButton(),
                  const SizedBox(height: 10),
                  _buildFooter(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== BACKGROUND ====================
  Widget _buildStarfieldBackground() {
    return Positioned.fill(
      child: CustomPaint(
        painter: _StarfieldPainter(),
      ),
    );
  }

  // ==================== HEADER ====================
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF151515),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.yellowAccent, width: 2),
              color: Colors.black,
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/images/twoblue.png',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const Center(
                    child: Icon(Icons.music_note, color: Colors.white, size: 20),
                  );
                },
              ),
            ),
          ),
          const SizedBox(width: 10),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("SHADOW AUDIO",
                  style: TextStyle(
                      fontFamily: 'Qaxer',
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                      color: Colors.white,
                      letterSpacing: 0.5)),
              Text("ENGINE",
                  style: TextStyle(
                      fontFamily: 'Qaxer',
                      fontWeight: FontWeight.w900,
                      fontSize: 10,
                      fontStyle: FontStyle.italic,
                      color: Colors.white54,
                      letterSpacing: 0.5)),
            ],
          ),
          const Spacer(),
          Flexible(
            child: Text(
              "AKUN: ${widget.username.toUpperCase()}",
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontFamily: 'Qaxer',
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  color: Colors.white70),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.greenAccent),
            ),
            child: const Row(
              children: [
                Icon(Icons.circle, size: 6, color: Colors.greenAccent),
                SizedBox(width: 4),
                Text("STEREO",
                    style: TextStyle(
                        fontFamily: 'Qaxer',
                        fontSize: 9,
                        color: Colors.white,
                        fontWeight: FontWeight.bold)),
              ],
            ),
          )
        ],
      ),
    );
  }

  // ==================== TITLE SECTION ====================
  Widget _buildTitleSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: const Color(0xFF151515),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFFFC107),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text("SOUNDTRACK",
                style: TextStyle(
                    fontFamily: 'Qaxer',
                    color: Colors.black,
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                    letterSpacing: 1.5)),
          ),
          const SizedBox(height: 15),
          const Text(
            "DENGARKAN MUSIK",
            style: TextStyle(
              fontFamily: 'Qaxer',
              fontSize: 26,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
              letterSpacing: 1.5,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            "Nikmati lagu pembuka sebelum masuk ke dashboard\nutama.",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Qaxer',
              color: Colors.white54,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // ==================== VINYL PLAYER (GERAK ATAS-BAWAH) ====================
  Widget _buildVinylPlayer() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.white10),
      ),
      child: AnimatedBuilder(
        animation: _floatAnimation,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(0, _floatAnimation.value),
            child: child,
          );
        },
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Efek glow merah di belakang vinyl
            Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.red.withOpacity(0.6),
                    blurRadius: 60,
                    spreadRadius: 15,
                  ),
                ],
              ),
            ),

            // ===== VINYL HITAM (BERPUTAR) =====
            RotationTransition(
              turns: _rotationController,
              child: CustomPaint(
                size: const Size(240, 240),
                painter: _VinylPainter(),
                child: Container(
                  width: 240,
                  height: 240,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black,
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Alur-alur vinyl
                      for (int i = 0; i < 5; i++)
                        Container(
                          width: 200.0 - (i * 30),
                          height: 200.0 - (i * 30),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border:
                                Border.all(color: Colors.white12, width: 1),
                          ),
                        ),

                      // ===== LOGO DI TENGAH =====
                      ClipOval(
                        child: RotationTransition(
                          turns: _logoController,
                          child: Container(
                            width: 90,
                            height: 90,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.grey,
                            ),
                            child: Image.asset(
                              'assets/images/twoblue_logo.png',
                              fit: BoxFit.cover,
                              width: 90,
                              height: 90,
                              errorBuilder: (context, error, stackTrace) {
                                return const Center(
                                  child: Text(
                                    "Shadow",
                                    style: TextStyle(
                                      fontFamily: 'Qaxer',
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ===== LENGAN / TONEARM =====
            Positioned(
              top: 10,
              right: 20,
              child: Transform.rotate(
                angle: -math.pi / 5,
                child: Column(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Colors.grey[400],
                        shape: BoxShape.circle,
                      ),
                    ),
                    Container(
                      width: 6,
                      height: 100,
                      decoration: BoxDecoration(
                        color: Colors.grey[400],
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: Colors.red[700],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Status RPM
            Positioned(
              bottom: 10,
              left: 10,
              child: Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: Colors.greenAccent,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                  const Text("33 1/3 RPM • SYNC",
                      style: TextStyle(
                          fontFamily: 'Qaxer',
                          color: Colors.greenAccent,
                          fontSize: 9,
                          fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== TRACK INFO + EQUALIZER ====================
  Widget _buildTrackInfo() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF151515),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: Colors.greenAccent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              const Text("SEDANG DIPUTAR",
                  style: TextStyle(
                      fontFamily: 'Qaxer',
                      color: Colors.white70,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5)),
            ],
          ),
          const SizedBox(height: 15),
          const Text(
            "DJ MANTA",
            style: TextStyle(
                fontFamily: 'Qaxer',
                fontSize: 22,
                fontWeight: FontWeight.w900,
                fontStyle: FontStyle.italic,
                letterSpacing: 1.5,
                color: Colors.white),
          ),
          const SizedBox(height: 20),
          Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(15, (index) {
                Color barColor;
                if (index % 3 == 0) {
                  barColor = const Color(0xFFFFC107);
                } else if (index % 3 == 1) {
                  barColor = const Color(0xFFFF9800);
                } else {
                  barColor = const Color(0xFFD32F2F);
                }

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  width: 6,
                  height: _audioManager.isPlaying ? _barHeights[index] : 5.0,
                  decoration: BoxDecoration(
                    color: _audioManager.isPlaying ? barColor : Colors.grey,
                    borderRadius: BorderRadius.circular(3),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== TOMBOL MASUK ====================
  Widget _buildEnterButton() {
    return Container(
      width: double.infinity,
      height: 80,
      decoration: BoxDecoration(
        color: const Color(0xFFD32F2F),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: _goToDashboard,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                const Icon(Icons.rocket_launch, color: Colors.white, size: 35),
                const SizedBox(width: 15),
                const Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("MASUK DASHBOARD",
                          style: TextStyle(
                              fontFamily: 'Qaxer',
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                              fontStyle: FontStyle.italic)),
                      SizedBox(height: 4),
                      Text("Lanjut ke Menu Shadow",
                          style: TextStyle(
                              fontFamily: 'Qaxer',
                              color: Colors.white70,
                              fontSize: 11,
                              fontStyle: FontStyle.italic)),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFC107),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Row(
                    children: [
                      Text("ENTER",
                          style: TextStyle(
                              fontFamily: 'Qaxer',
                              color: Colors.black,
                              fontWeight: FontWeight.w900,
                              fontStyle: FontStyle.italic,
                              fontSize: 14)),
                      SizedBox(width: 5),
                      Icon(Icons.arrow_forward, size: 18, color: Colors.black),
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==================== FOOTER ====================
  Widget _buildFooter() {
    return const Text(
      "• AUDIO OTOMATIS AKTIF • SELAMAT DATANG DI SHADOW •",
      textAlign: TextAlign.center,
      style: TextStyle(
        fontFamily: 'Qaxer',
        color: Colors.white38,
        fontSize: 9,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.0,
      ),
    );
  }
}

// ==================== CUSTOM PAINTER VINYL ====================
class _VinylPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final paintBlack = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, paintBlack);

    final paintRed = Paint()
      ..color = Colors.redAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0;
    canvas.drawCircle(center, radius - 2, paintRed);

    final paintWhite = Paint()
      ..color = Colors.white24
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(center, radius - 10, paintWhite);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ==================== CUSTOM PAINTER STARFIELD ====================
class _StarfieldPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final gradient = RadialGradient(
      center: Alignment.center,
      radius: 1.2,
      colors: [
        const Color(0xFF1A0A12),
        const Color(0xFF07070B),
      ],
      stops: const [0.0, 1.0],
    );
    final paintBg = Paint()..shader = gradient.createShader(rect);
    canvas.drawRect(rect, paintBg);

    final starPaint = Paint()..color = Colors.white.withOpacity(0.25);
    final random = math.Random(42);
    for (int i = 0; i < 80; i++) {
      final dx = random.nextDouble() * size.width;
      final dy = random.nextDouble() * size.height;
      final radius = random.nextDouble() * 1.2 + 0.2;
      canvas.drawCircle(Offset(dx, dy), radius, starPaint);
    }

    final purplePaint = Paint()
      ..color = const Color(0xFF8E24AA).withOpacity(0.15);
    for (int i = 0; i < 20; i++) {
      final dx = random.nextDouble() * size.width;
      final dy = random.nextDouble() * size.height;
      canvas.drawCircle(Offset(dx, dy), 2.0, purplePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}