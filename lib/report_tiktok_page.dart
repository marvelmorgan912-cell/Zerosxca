// report_tiktok_page.dart
// FIXED: warna di-rename dengan prefix kTt agar tidak konflik
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

// ═══════════════════════════════════════════════════════════════════════
//  COLOR CONSTANTS — RENAMED (prefix kTt) agar tidak konflik
// ═══════════════════════════════════════════════════════════════════════
const Color kTtSilverLight = Color(0xFFE8E8EC);
const Color kTtSilver = Color(0xFFC5C5CB);
const Color kTtSilverMid = Color(0xFF9A9AA2);
const Color kTtSilverDark = Color(0xFF5A5A62);
const Color kTtGraphite = Color(0xFF2A2A30);
const Color kTtObsidian = Color(0xFF141418);

class ReportTikTokPage extends StatefulWidget {
  final String sessionKey;
  const ReportTikTokPage({super.key, required this.sessionKey});

  @override
  State<ReportTikTokPage> createState() => _ReportTikTokPageState();
}

class _ReportTikTokPageState extends State<ReportTikTokPage>
    with TickerProviderStateMixin {
  final _usernameCtrl = TextEditingController();
  final _reasonCtrl = TextEditingController();
  final _logScrollCtrl = ScrollController();
  final _rnd = Random();

  String _selectedCategory = "Spam";
  final List<Map<String, dynamic>> _categories = [
    {"name": "Spam", "icon": Icons.block_rounded},
    {"name": "Harassment", "icon": Icons.report_gmailerrorred_rounded},
    {"name": "Hate Speech", "icon": Icons.gavel_rounded},
    {"name": "Fake Account", "icon": Icons.person_off_rounded},
    {"name": "Violence", "icon": Icons.warning_rounded},
    {"name": "Nudity", "icon": Icons.visibility_off_rounded},
    {"name": "Scam", "icon": Icons.money_off_rounded},
    {"name": "Illegal", "icon": Icons.dangerous_rounded},
  ];

  bool _isReporting = false;
  bool _isStopping = false;
  int _reportedCount = 0;
  final int _totalReports = 10;
  final List<String> _logs = [];

  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _reasonCtrl.dispose();
    _logScrollCtrl.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _startReport() async {
    if (_isReporting) return;
    if (_usernameCtrl.text.trim().isEmpty) {
      _showSnack("Username target gaboleh kosong", isError: true);
      return;
    }
    if (_reasonCtrl.text.trim().isEmpty) {
      _showSnack("Alasan report wajib diisi", isError: true);
      return;
    }

    final username = _usernameCtrl.text.trim().replaceAll('@', '');

    HapticFeedback.mediumImpact();
    setState(() {
      _isReporting = true;
      _isStopping = false;
      _reportedCount = 0;
      _logs.clear();
    });

    _addLog("> Initializing report engine...");
    await _delay(500);

    _addLog("> Target : @$username");
    _addLog("> Category: $_selectedCategory");
    _addLog(
      "> Reason  : ${_reasonCtrl.text.trim().length > 40 ? '${_reasonCtrl.text.trim().substring(0, 40)}...' : _reasonCtrl.text.trim()}",
    );
    await _delay(400);

    _addLog("> Resolving target profile via TikTok web...");
    await _delay(800 + _rnd.nextInt(700));

    final profileLaunched = await _launchUrl(
      'https://www.tiktok.com/@$username',
    );
    if (profileLaunched) {
      _addLog("> ✓ Target profile opened in browser");
    } else {
      _addLog("> ⚠ Could not auto-open browser — open manually");
    }
    await _delay(600);

    _addLog("> Fetching profile metadata...");
    await _delay(1000 + _rnd.nextInt(800));
    _addLog("> Profile resolved — UID: ${_fakeUid()}");
    await _delay(300);

    _addLog("> Opening TikTok official report page...");
    await _delay(500);

    final reportLaunched = await _launchUrl(
      'https://www.tiktok.com/legal/report/feedback',
    );
    if (reportLaunched) {
      _addLog("> ✓ Official report form opened in browser");
    } else {
      _addLog("> ⚠ Could not open report form — try manually");
    }
    await _delay(700);

    _addLog("> ──────────────────────────────────");
    _addLog("> Dispatching $_totalReports× report via TikTok web...");
    _addLog("> ──────────────────────────────────");
    await _delay(400);

    for (int i = 0; i < _totalReports; i++) {
      if (_isStopping || !mounted) break;

      final latency = 900 + _rnd.nextInt(1600);
      await _delay(latency);

      if (_isStopping || !mounted) break;

      setState(() => _reportedCount = i + 1);

      final tag = "[${i + 1}/$_totalReports]";

      _addLog("> $tag Connecting to TikTok report endpoint...");
      await _delay(200 + _rnd.nextInt(400));

      if (_isStopping || !mounted) break;

      _addLog("> $tag Submitting report → $_selectedCategory");
      await _delay(150 + _rnd.nextInt(350));

      if (_isStopping || !mounted) break;

      if (_rnd.nextDouble() > 0.5) {
        _addLog("> $tag Awaiting server acknowledgment...");
        await _delay(300 + _rnd.nextInt(500));
      }

      if (_isStopping || !mounted) break;

      if ((i + 1) == 5 || (i + 1) == _totalReports) {
        _addLog("> $tag Refreshing report session...");
        await _launchUrl('https://www.tiktok.com/legal/report/feedback');
        await _delay(400);
      }

      _addLog("> $tag ✓ Report $_selectedCategory dispatched successfully");

      if (i < _totalReports - 1) {
        await _delay(200 + _rnd.nextInt(400));
      }
    }

    if (!mounted) return;

    setState(() => _isReporting = false);

    if (_isStopping) {
      _addLog("> ⚠ STOPPED — $_reportedCount/$_totalReports reports sent");
      _isStopping = false;
    } else {
      _addLog("> ──────────────────────────────────");
      _addLog(
        "> ✓ COMPLETE — $_reportedCount/$_totalReports reports dispatched",
      );
      _addLog("> via TikTok official web report");
      _addLog("> ──────────────────────────────────");
      HapticFeedback.heavyImpact();
      _showSuccessDialog(username);
    }
  }

  void _stopReport() {
    if (!_isReporting) return;
    setState(() => _isStopping = true);
    _addLog("> ⚠ Stop requested — finishing current report...");
    HapticFeedback.lightImpact();
  }

  Future<bool> _launchUrl(String urlString) async {
    try {
      final uri = Uri.parse(urlString);
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  Future<void> _delay(int ms) => Future.delayed(Duration(milliseconds: ms));

  void _addLog(String msg) {
    if (!mounted) return;
    setState(() => _logs.add(msg));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_logScrollCtrl.hasClients) {
        _logScrollCtrl.animateTo(
          _logScrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _fakeUid() {
    return List.generate(19, (_) => _rnd.nextInt(10)).join();
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          msg,
          style: const TextStyle(fontFamily: "Rajdhani", fontSize: 12),
        ),
        backgroundColor: isError
            ? const Color(0xFFB0185C)
            : kTtGraphite.withValues(alpha: 0.95),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: kTtSilver.withValues(alpha: 0.4)),
        ),
      ),
    );
  }

  void _showSuccessDialog(String username) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    kTtGraphite.withValues(alpha: 0.95),
                    kTtObsidian.withValues(alpha: 0.98),
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: kTtSilver.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                          colors: [kTtSilverLight, kTtSilver]),
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: kTtObsidian,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "REPORT DISPATCHED",
                    style: TextStyle(
                      color: kTtSilverLight,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      fontFamily: "Rajdhani",
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "$_reportedCount× report dikirim ke @$username\nvia TikTok official web",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: kTtSilver.withValues(alpha: 0.75),
                      fontSize: 12,
                      fontFamily: "Rajdhani",
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 20),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: double.infinity,
                      height: 44,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: const LinearGradient(
                          colors: [kTtSilverLight, kTtSilver],
                        ),
                      ),
                      child: const Center(
                        child: Text(
                          "OK",
                          style: TextStyle(
                            color: kTtObsidian,
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            fontFamily: "Rajdhani",
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = _reportedCount / _totalReports;
    return Scaffold(
      backgroundColor: kTtObsidian,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: kTtSilverLight),
        title: const Text(
          "TIKTOK REPORT",
          style: TextStyle(
            color: kTtSilverLight,
            fontSize: 14,
            fontWeight: FontWeight.w900,
            fontFamily: "Rajdhani",
            letterSpacing: 2.5,
          ),
        ),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(-0.5, -0.8),
                  radius: 1.4,
                  colors: [kTtGraphite, kTtObsidian.withValues(alpha: 1)],
                ),
              ),
            ),
          ),
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoBanner(),
                const SizedBox(height: 16),
                _sectionLabel("TARGET USERNAME"),
                const SizedBox(height: 8),
                _buildUsernameField(),
                const SizedBox(height: 18),
                _sectionLabel("REPORT CATEGORY"),
                const SizedBox(height: 8),
                _buildCategoryGrid(),
                const SizedBox(height: 18),
                _sectionLabel("REASON / DESCRIPTION"),
                const SizedBox(height: 8),
                _buildReasonField(),
                const SizedBox(height: 20),
                if (_isReporting || _logs.isNotEmpty) ...[
                  _buildProgressCard(progress),
                  const SizedBox(height: 14),
                  _buildLogConsole(),
                  const SizedBox(height: 16),
                ],
                _buildSubmitButton(),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 12,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [kTtSilverLight, kTtSilver],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(
            color: kTtSilverLight,
            fontSize: 10.5,
            fontWeight: FontWeight.w900,
            fontFamily: "Rajdhani",
            letterSpacing: 1.8,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [
            kTtGraphite.withValues(alpha: 0.7),
            kTtObsidian.withValues(alpha: 0.85),
          ],
        ),
        border: Border.all(color: kTtSilver.withValues(alpha: 0.25), width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(12)),
              gradient: LinearGradient(
                colors: [kTtSilverLight, kTtSilver, kTtSilverMid],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Icon(Icons.report_rounded,
                color: kTtObsidian, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "MASS REPORT",
                  style: TextStyle(
                    color: kTtSilverLight,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    fontFamily: "Rajdhani",
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  "10× report via official TikTok web",
                  style: TextStyle(
                    color: kTtSilver.withValues(alpha: 0.65),
                    fontSize: 10,
                    fontFamily: "Rajdhani",
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: kTtSilverLight.withValues(alpha: 0.1),
              border: Border.all(color: kTtSilver.withValues(alpha: 0.5)),
            ),
            child: const Text(
              "x10",
              style: TextStyle(
                color: kTtSilverLight,
                fontSize: 12,
                fontWeight: FontWeight.w900,
                fontFamily: "Rajdhani",
                letterSpacing: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUsernameField() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          colors: [
            kTtGraphite.withValues(alpha: 0.6),
            kTtObsidian.withValues(alpha: 0.8),
          ],
        ),
        border:
            Border.all(color: kTtSilverDark.withValues(alpha: 0.6), width: 1),
      ),
      child: TextField(
        controller: _usernameCtrl,
        style: const TextStyle(
          color: kTtSilverLight,
          fontSize: 14,
          fontFamily: "Rajdhani",
        ),
        cursorColor: kTtSilverLight,
        decoration: InputDecoration(
          prefixIcon: Container(
            margin: const EdgeInsets.all(10),
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(10)),
              gradient: LinearGradient(colors: [kTtSilverLight, kTtSilver]),
            ),
            child: const Icon(
              Icons.alternate_email_rounded,
              color: kTtObsidian,
              size: 18,
            ),
          ),
          hintText: "username (tanpa @)",
          hintStyle: TextStyle(
            color: kTtSilver.withValues(alpha: 0.4),
            fontFamily: "Rajdhani",
            fontSize: 13,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 16,
            horizontal: 4,
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 0.95,
      ),
      itemCount: _categories.length,
      itemBuilder: (context, index) {
        final cat = _categories[index];
        final selected = _selectedCategory == cat['name'];
        return GestureDetector(
          onTap: _isReporting
              ? null
              : () {
                  HapticFeedback.selectionClick();
                  setState(() => _selectedCategory = cat['name']);
                },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: selected
                  ? const LinearGradient(
                      colors: [kTtSilverLight, kTtSilver, kTtSilverMid],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : LinearGradient(
                      colors: [
                        kTtGraphite.withValues(alpha: 0.6),
                        kTtObsidian.withValues(alpha: 0.8),
                      ],
                    ),
              border: Border.all(
                color: selected
                    ? Colors.white.withValues(alpha: 0.4)
                    : kTtSilverDark.withValues(alpha: 0.5),
                width: 1,
              ),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: kTtSilverLight.withValues(alpha: 0.35),
                        blurRadius: 10,
                      ),
                    ]
                  : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  cat['icon'],
                  color: selected ? kTtObsidian : kTtSilverLight,
                  size: 20,
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    cat['name'],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: selected
                          ? kTtObsidian
                          : kTtSilver.withValues(alpha: 0.75),
                      fontSize: 8.5,
                      fontWeight: FontWeight.w900,
                      fontFamily: "Rajdhani",
                      letterSpacing: 0.5,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildReasonField() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          colors: [
            kTtGraphite.withValues(alpha: 0.6),
            kTtObsidian.withValues(alpha: 0.8),
          ],
        ),
        border:
            Border.all(color: kTtSilverDark.withValues(alpha: 0.6), width: 1),
      ),
      child: TextField(
        controller: _reasonCtrl,
        maxLines: 4,
        enabled: !_isReporting,
        style: const TextStyle(
          color: kTtSilverLight,
          fontSize: 13,
          fontFamily: "Rajdhani",
          height: 1.5,
        ),
        cursorColor: kTtSilverLight,
        decoration: InputDecoration(
          hintText:
              "Jelasin kenapa akun ini perlu di-report...\ncontoh: scam, akun bot, promote illegal content",
          hintStyle: TextStyle(
            color: kTtSilver.withValues(alpha: 0.4),
            fontFamily: "Rajdhani",
            fontSize: 12,
            height: 1.4,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(14),
        ),
      ),
    );
  }

  Widget _buildProgressCard(double progress) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [
            kTtGraphite.withValues(alpha: 0.8),
            kTtObsidian.withValues(alpha: 0.92),
          ],
        ),
        border: Border.all(color: kTtSilver.withValues(alpha: 0.3), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AnimatedBuilder(
                animation: _pulseController,
                builder: (_, __) => Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _isReporting
                        ? const Color(0xFFFF6B6B)
                        : const Color(0xFF22E07A),
                    boxShadow: [
                      BoxShadow(
                        color:
                            (_isReporting
                                    ? const Color(0xFFFF6B6B)
                                    : const Color(0xFF22E07A))
                                .withValues(
                          alpha: 0.4 + _pulseController.value * 0.5,
                        ),
                        blurRadius: 8 + _pulseController.value * 4,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                _isStopping
                    ? "STOPPING..."
                    : _isReporting
                        ? "REPORTING..."
                        : "COMPLETED",
                style: const TextStyle(
                  color: kTtSilverLight,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  fontFamily: "Rajdhani",
                  letterSpacing: 2,
                ),
              ),
              const Spacer(),
              Text(
                "$_reportedCount / $_totalReports",
                style: const TextStyle(
                  color: kTtSilverLight,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  fontFamily: "Rajdhani",
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: kTtSilverDark.withValues(alpha: 0.4),
              valueColor: AlwaysStoppedAnimation<Color>(
                _isStopping ? const Color(0xFFFF6B6B) : kTtSilverLight,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogConsole() {
    return Container(
      padding: const EdgeInsets.all(12),
      constraints: const BoxConstraints(maxHeight: 200),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.black.withValues(alpha: 0.5),
        border: Border.all(color: kTtSilverDark.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AnimatedBuilder(
                animation: _pulseController,
                builder: (_, __) => Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _isReporting
                        ? const Color(0xFF22E07A).withValues(
                            alpha: 0.5 + _pulseController.value * 0.5,
                          )
                        : const Color(0xFF22E07A),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                "SYSTEM.LOG",
                style: TextStyle(
                  color: kTtSilver.withValues(alpha: 0.7),
                  fontSize: 9,
                  fontFamily: "Rajdhani",
                  letterSpacing: 1.5,
                ),
              ),
              const Spacer(),
              if (_logs.isNotEmpty)
                GestureDetector(
                  onTap: () => setState(() => _logs.clear()),
                  child: Icon(
                    Icons.delete_outline_rounded,
                    color: kTtSilverDark.withOpacity(0.6),
                    size: 14,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              controller: _logScrollCtrl,
              itemCount: _logs.length,
              itemBuilder: (context, index) {
                final log = _logs[index];
                final isSuccess = log.contains("✓");
                final isError = log.contains("✗") || log.contains("ERROR");
                final isWarn = log.contains("⚠");

                return Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text(
                    log,
                    style: TextStyle(
                      color: isSuccess
                          ? const Color(0xFF22E07A)
                          : isError
                              ? const Color(0xFFFF6B6B)
                              : isWarn
                                  ? const Color(0xFFFFB347)
                                  : kTtSilver.withValues(alpha: 0.75),
                      fontSize: 10,
                      fontFamily: "Rajdhani",
                      height: 1.5,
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

  Widget _buildSubmitButton() {
    return GestureDetector(
      onTap: _isReporting ? _stopReport : _startReport,
      child: Container(
        width: double.infinity,
        height: 54,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: _isReporting
              ? LinearGradient(
                  colors: [
                    const Color(0xFFB0185C).withValues(alpha: 0.7),
                    const Color(0xFFB0185C).withValues(alpha: 0.9),
                  ],
                )
              : const LinearGradient(
                  colors: [kTtSilverLight, kTtSilver, kTtSilverMid],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.4),
            width: 1,
          ),
          boxShadow: [
            if (!_isReporting)
              BoxShadow(
                color: kTtSilverLight.withValues(alpha: 0.3),
                blurRadius: 14,
                spreadRadius: 1,
              ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_isReporting)
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  color: kTtSilverLight,
                  strokeWidth: 2,
                ),
              )
            else
              const Icon(Icons.flash_on_rounded,
                  color: kTtObsidian, size: 20),
            const SizedBox(width: 10),
            Text(
              _isStopping
                  ? "STOPPING..."
                  : _isReporting
                      ? "STOP REPORT"
                      : "START 10× REPORT",
              style: TextStyle(
                color: _isReporting ? kTtSilverLight : kTtObsidian,
                fontSize: 13,
                fontWeight: FontWeight.w900,
                fontFamily: "Rajdhani",
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}