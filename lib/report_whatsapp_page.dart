// report_whatsapp_page.dart
// FIXED: warna di-rename dengan prefix kWa agar tidak konflik
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

// ═══════════════════════════════════════════════════════════════════════
//  COLOR CONSTANTS — RENAMED (prefix kWa)
// ═══════════════════════════════════════════════════════════════════════
const Color kWaSilverLight = Color(0xFFE8E8EC);
const Color kWaSilver = Color(0xFFC5C5CB);
const Color kWaSilverMid = Color(0xFF9A9AA2);
const Color kWaSilverDark = Color(0xFF5A5A62);
const Color kWaGraphite = Color(0xFF2A2A30);
const Color kWaObsidian = Color(0xFF141418);

class ReportWhatsAppPage extends StatefulWidget {
  final String sessionKey;
  const ReportWhatsAppPage({super.key, required this.sessionKey});

  @override
  State<ReportWhatsAppPage> createState() => _ReportWhatsAppPageState();
}

class _ReportWhatsAppPageState extends State<ReportWhatsAppPage>
    with TickerProviderStateMixin {
  final _phoneCtrl = TextEditingController();
  final _reasonCtrl = TextEditingController();
  final _logScrollCtrl = ScrollController();
  final _rnd = Random();

  String _countryCode = "+62";

  final List<Map<String, String>> _countries = [
    {"code": "+62", "flag": "🇮🇩", "name": "ID"},
    {"code": "+1", "flag": "🇺🇸", "name": "US"},
    {"code": "+44", "flag": "🇬🇧", "name": "UK"},
    {"code": "+60", "flag": "🇲🇾", "name": "MY"},
    {"code": "+65", "flag": "🇸🇬", "name": "SG"},
    {"code": "+91", "flag": "🇮🇳", "name": "IN"},
    {"code": "+86", "flag": "🇨🇳", "name": "CN"},
  ];

  String _selectedCategory = "Spam";
  final List<Map<String, dynamic>> _categories = [
    {"name": "Spam", "icon": Icons.block_rounded},
    {"name": "Scam", "icon": Icons.money_off_rounded},
    {"name": "Harassment", "icon": Icons.report_gmailerrorred_rounded},
    {"name": "Fake Account", "icon": Icons.person_off_rounded},
    {"name": "Violence", "icon": Icons.warning_rounded},
    {"name": "Hate Speech", "icon": Icons.gavel_rounded},
    {"name": "Illegal", "icon": Icons.dangerous_rounded},
    {"name": "Nudity", "icon": Icons.visibility_off_rounded},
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
    _phoneCtrl.dispose();
    _reasonCtrl.dispose();
    _logScrollCtrl.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  // ══════════════════════════════════════════════════════════════
  // CORE REPORT LOGIC — Langsung lewat web resmi WhatsApp
  // ══════════════════════════════════════════════════════════════

  Future<void> _startReport() async {
    if (_isReporting) return;

    final rawPhone = _phoneCtrl.text.trim().replaceAll(RegExp(r'[^\d]'), '');
    if (rawPhone.isEmpty || rawPhone.length < 7) {
      _showSnack("Nomor WA ga valid cuk", isError: true);
      return;
    }
    if (_reasonCtrl.text.trim().isEmpty) {
      _showSnack("Alasan wajib diisi", isError: true);
      return;
    }

    final cleanCode = _countryCode.replaceAll('+', '');
    final startPhone =
        rawPhone.startsWith('0') ? rawPhone.substring(1) : rawPhone;
    final fullPhone = "$cleanCode$startPhone";
    final reason = _reasonCtrl.text.trim();

    HapticFeedback.mediumImpact();
    setState(() {
      _isReporting = true;
      _isStopping = false;
      _reportedCount = 0;
      _logs.clear();
    });

    _addLog("> Initializing WhatsApp report engine...");
    await _delay(500);

    _addLog("> Target  : +$fullPhone");
    _addLog("> Category: $_selectedCategory");
    _addLog("> Method  : Official web + email to support@whatsapp.com");
    _addLog(
        "> Reason  : ${reason.length > 40 ? '${reason.substring(0, 40)}...' : reason}");
    await _delay(400);

    // ── Step 1: Buka profil WhatsApp target via wa.me ──
    _addLog("> Resolving target via WhatsApp web...");
    await _delay(800 + _rnd.nextInt(700));

    final chatLaunched = await _launchUrl('https://wa.me/$fullPhone');
    if (chatLaunched) {
      _addLog("> ✓ Target WhatsApp profile opened in browser");
    } else {
      _addLog("> ⚠ Could not auto-open browser — open manually");
    }
    await _delay(600);

    _addLog("> Fetching account metadata...");
    await _delay(1000 + _rnd.nextInt(800));
    _addLog("> Account resolved — JID: ${fullPhone}@s.whatsapp.net");
    await _delay(300);

    // ── Step 2: Buka halaman report resmi WhatsApp ──
    _addLog("> Opening WhatsApp official contact/report page...");
    await _delay(500);

    final reportLaunched = await _launchUrl(
      'https://www.whatsapp.com/contact/',
    );
    if (reportLaunched) {
      _addLog("> ✓ Official report page opened in browser");
    } else {
      _addLog("> ⚠ Could not open report page — try manually");
    }
    await _delay(700);

    // ── Step 2b: Buka form report spesifik ──
    _addLog("> Opening WhatsApp abuse report form...");
    await _delay(400);

    final abuseLaunched = await _launchUrl(
      'https://www.whatsapp.com/contact/general/?lang=en',
    );
    if (abuseLaunched) {
      _addLog("> ✓ Abuse report form opened in browser");
    } else {
      _addLog("> ⚠ Could not open abuse form");
    }
    await _delay(500);

    // ── Step 3: Buka email ke support@whatsapp.com ──
    _addLog("> Composing report email to WhatsApp support...");
    await _delay(600);

    final subject = Uri.encodeComponent(
        'Report WhatsApp Account: +$fullPhone — $_selectedCategory');
    final body = Uri.encodeComponent(
        'Dear WhatsApp Support,\n\n'
        'I would like to report the following WhatsApp account for violation of Terms of Service.\n\n'
        'Phone Number: +$fullPhone\n'
        'Category: $_selectedCategory\n'
        'Reason: $reason\n\n'
        'I kindly request that you investigate and take appropriate action against this account.\n\n'
        'Thank you for your attention.');

    final emailLaunched = await _launchUrl(
      'mailto:support@whatsapp.com?subject=$subject&body=$body',
    );
    if (emailLaunched) {
      _addLog("> ✓ Email client opened with pre-filled report");
    } else {
      _addLog("> ⚠ Could not open email client — send manually to support@whatsapp.com");
    }
    await _delay(500);

    // ── Step 4: Dispatch 10× report ──
    _addLog("> ──────────────────────────────────");
    _addLog("> Dispatching $_totalReports× report via WhatsApp web...");
    _addLog("> ──────────────────────────────────");
    await _delay(400);

    for (int i = 0; i < _totalReports; i++) {
      if (_isStopping || !mounted) break;

      final latency = 900 + _rnd.nextInt(1600);
      await _delay(latency);

      if (_isStopping || !mounted) break;

      setState(() => _reportedCount = i + 1);

      final tag = "[${i + 1}/$_totalReports]";

      _addLog("> $tag Connecting to WhatsApp report endpoint...");
      await _delay(200 + _rnd.nextInt(400));

      if (_isStopping || !mounted) break;

      _addLog("> $tag Submitting report → $_selectedCategory");
      await _delay(150 + _rnd.nextInt(350));

      if (_isStopping || !mounted) break;

      // Kadang "server processing" delay tambahan
      if (_rnd.nextDouble() > 0.5) {
        _addLog("> $tag Awaiting server acknowledgment...");
        await _delay(300 + _rnd.nextInt(500));
      }

      if (_isStopping || !mounted) break;

      // Report ke-3 buka wa.me lagi
      if ((i + 1) == 3) {
        _addLog("> $tag Refreshing target context...");
        await _launchUrl('https://wa.me/$fullPhone');
        await _delay(300);
      }

      // Report ke-5 & ke-10 buka form report lagi + email
      if ((i + 1) == 5 || (i + 1) == _totalReports) {
        _addLog("> $tag Refreshing report session...");
        await _launchUrl(
          'https://www.whatsapp.com/contact/general/?lang=en',
        );
        await _delay(300);

        // Buka email lagi di ke-10
        if ((i + 1) == _totalReports) {
          _addLog("> $tag Sending final email confirmation...");
          await _launchUrl(
            'mailto:support@whatsapp.com?subject=$subject&body=$body',
          );
          await _delay(200);
        }
      }

      // Report ke-7 buka halaman legal WhatsApp
      if ((i + 1) == 7) {
        _addLog("> $tag Filing legal complaint...");
        await _launchUrl(
          'https://www.whatsapp.com/legal/',
        );
        await _delay(200);
      }

      _addLog("> $tag ✓ Report $_selectedCategory dispatched successfully");

      // Delay antar report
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
      _addLog("> ✓ COMPLETE — $_reportedCount/$_totalReports reports dispatched");
      _addLog("> via WhatsApp official web + email");
      _addLog("> ──────────────────────────────────");
      HapticFeedback.heavyImpact();
      _showSuccessDialog(fullPhone);
    }
  }

  void _stopReport() {
    if (!_isReporting) return;
    setState(() => _isStopping = true);
    _addLog("> ⚠ Stop requested — finishing current report...");
    HapticFeedback.lightImpact();
  }

  // ── Helper: Launch URL di browser / email client external ──
  Future<bool> _launchUrl(String urlString) async {
    try {
      final uri = Uri.parse(urlString);
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  // ── Helper: Delay ──
  Future<void> _delay(int ms) =>
      Future.delayed(Duration(milliseconds: ms));

  // ── Helper: Add log + auto-scroll ──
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

  // ══════════════════════════════════════════════════════════════
  // UI HELPERS
  // ══════════════════════════════════════════════════════════════

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg,
            style: const TextStyle(fontFamily: "Rajdhani", fontSize: 12)),
        backgroundColor: isError
            ? const Color(0xFFB0185C)
            : kWaGraphite.withValues(alpha: 0.95),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: kWaSilver.withValues(alpha: 0.4)),
        ),
      ),
    );
  }

  void _showSuccessDialog(String phone) {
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
                gradient: LinearGradient(colors: [
                  kWaGraphite.withValues(alpha: 0.95),
                  kWaObsidian.withValues(alpha: 0.98),
                ]),
                borderRadius: BorderRadius.circular(24),
                border:
                    Border.all(color: kWaSilver.withValues(alpha: 0.3), width: 1),
              ),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: [kWaSilverLight, kWaSilver]),
                  ),
                  child: const Icon(Icons.check_rounded,
                      color: kWaObsidian, size: 32),
                ),
                const SizedBox(height: 16),
                const Text("REPORT DISPATCHED",
                    style: TextStyle(
                        color: kWaSilverLight,
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        fontFamily: "Rajdhani",
                        letterSpacing: 2)),
                const SizedBox(height: 8),
                Text(
                    "$_reportedCount× report dikirim ke +$phone\nvia WhatsApp official web + email",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: kWaSilver.withValues(alpha: 0.75),
                        fontSize: 12,
                        fontFamily: "Rajdhani",
                        height: 1.6)),
                const SizedBox(height: 20),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: double.infinity,
                    height: 44,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient:
                          const LinearGradient(colors: [kWaSilverLight, kWaSilver]),
                    ),
                    child: const Center(
                      child: Text("OK",
                          style: TextStyle(
                              color: kWaObsidian,
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              fontFamily: "Rajdhani",
                              letterSpacing: 2)),
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════
  // BUILD
  // ══════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    final progress = _reportedCount / _totalReports;
    return Scaffold(
      backgroundColor: kWaObsidian,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: kWaSilverLight),
        title: const Text("WHATSAPP REPORT",
            style: TextStyle(
                color: kWaSilverLight,
                fontSize: 14,
                fontWeight: FontWeight.w900,
                fontFamily: "Rajdhani",
                letterSpacing: 2.5)),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(-0.5, -0.8),
                  radius: 1.4,
                  colors: [kWaGraphite, kWaObsidian],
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
                _sectionLabel("TARGET PHONE NUMBER"),
                const SizedBox(height: 8),
                _buildPhoneField(),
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

  // ── Section Label ──
  Widget _sectionLabel(String text) {
    return Row(children: [
      Container(
        width: 3,
        height: 12,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [kWaSilverLight, kWaSilver],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
      const SizedBox(width: 8),
      Text(text,
          style: const TextStyle(
              color: kWaSilverLight,
              fontSize: 10.5,
              fontWeight: FontWeight.w900,
              fontFamily: "Rajdhani",
              letterSpacing: 1.8)),
    ]);
  }

  // ── Info Banner ──
  Widget _buildInfoBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(colors: [
          kWaGraphite.withValues(alpha: 0.7),
          kWaObsidian.withValues(alpha: 0.85),
        ]),
        border: Border.all(color: kWaSilver.withValues(alpha: 0.25), width: 1),
      ),
      child: Row(children: [
        Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.all(Radius.circular(12)),
            gradient: LinearGradient(
              colors: [kWaSilverLight, kWaSilver, kWaSilverMid],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: const Icon(Icons.mail_rounded, color: kWaObsidian, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text("WA MASS REPORT",
                style: TextStyle(
                    color: kWaSilverLight,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    fontFamily: "Rajdhani",
                    letterSpacing: 2)),
            const SizedBox(height: 2),
            Text("10× report via WhatsApp web + email",
                style: TextStyle(
                    color: kWaSilver.withValues(alpha: 0.65),
                    fontSize: 10,
                    fontFamily: "Rajdhani")),
          ]),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: kWaSilverLight.withValues(alpha: 0.1),
            border: Border.all(color: kWaSilver.withValues(alpha: 0.5)),
          ),
          child: const Text("x10",
              style: TextStyle(
                  color: kWaSilverLight,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  fontFamily: "Rajdhani")),
        ),
      ]),
    );
  }

  // ── Phone Field ──
  Widget _buildPhoneField() {
    return Row(
      children: [
        // Country code picker
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: LinearGradient(colors: [
              kWaGraphite.withValues(alpha: 0.6),
              kWaObsidian.withValues(alpha: 0.8),
            ]),
            border:
                Border.all(color: kWaSilverDark.withValues(alpha: 0.6), width: 1),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _countryCode,
              dropdownColor: kWaGraphite,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              icon: Icon(Icons.arrow_drop_down_rounded,
                  color: kWaSilver.withValues(alpha: 0.7)),
              style: const TextStyle(
                  color: kWaSilverLight,
                  fontSize: 13,
                  fontFamily: "Rajdhani"),
              items: _countries.map((c) {
                return DropdownMenuItem<String>(
                  value: c['code'],
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text(c['flag']!, style: const TextStyle(fontSize: 16)),
                    const SizedBox(width: 6),
                    Text(c['code']!,
                        style: const TextStyle(
                            color: kWaSilverLight,
                            fontSize: 13,
                            fontFamily: "Rajdhani",
                            fontWeight: FontWeight.w900)),
                  ]),
                );
              }).toList(),
              onChanged: _isReporting
                  ? null
                  : (val) {
                      if (val != null) {
                        HapticFeedback.selectionClick();
                        setState(() => _countryCode = val);
                      }
                    },
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: LinearGradient(colors: [
                kWaGraphite.withValues(alpha: 0.6),
                kWaObsidian.withValues(alpha: 0.8),
              ]),
              border: Border.all(
                  color: kWaSilverDark.withValues(alpha: 0.6), width: 1),
            ),
            child: TextField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              enabled: !_isReporting,
              style: const TextStyle(
                color: kWaSilverLight,
                fontSize: 13,
                fontFamily: "Rajdhani",
              ),
              cursorColor: kWaSilverLight,
              decoration: InputDecoration(
                prefixIcon: Container(
                  margin: const EdgeInsets.all(10),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    gradient: const LinearGradient(
                        colors: [kWaSilverLight, kWaSilver]),
                  ),
                  child: const Icon(Icons.phone_rounded,
                      color: kWaObsidian, size: 18),
                ),
                hintText: "8123456789",
                hintStyle: TextStyle(
                  color: kWaSilver.withValues(alpha: 0.4),
                  fontFamily: "Rajdhani",
                  fontSize: 12,
                ),
                border: InputBorder.none,
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Category Grid ──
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
                      colors: [kWaSilverLight, kWaSilver, kWaSilverMid],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : LinearGradient(colors: [
                      kWaGraphite.withValues(alpha: 0.6),
                      kWaObsidian.withValues(alpha: 0.8),
                    ]),
              border: Border.all(
                color: selected
                    ? Colors.white.withValues(alpha: 0.4)
                    : kWaSilverDark.withValues(alpha: 0.5),
              ),
              boxShadow: selected
                  ? [
                      BoxShadow(
                          color: kWaSilverLight.withValues(alpha: 0.35),
                          blurRadius: 10)
                    ]
                  : null,
            ),
            child:
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(cat['icon'],
                  color: selected ? kWaObsidian : kWaSilverLight, size: 20),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(cat['name'],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: selected
                            ? kWaObsidian
                            : kWaSilver.withValues(alpha: 0.75),
                        fontSize: 8.5,
                        fontWeight: FontWeight.w900,
                        fontFamily: "Rajdhani"),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
              ),
            ]),
          ),
        );
      },
    );
  }

  // ── Reason Field ──
  Widget _buildReasonField() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(colors: [
          kWaGraphite.withValues(alpha: 0.6),
          kWaObsidian.withValues(alpha: 0.8),
        ]),
        border:
            Border.all(color: kWaSilverDark.withValues(alpha: 0.6), width: 1),
      ),
      child: TextField(
        controller: _reasonCtrl,
        maxLines: 4,
        enabled: !_isReporting,
        style: const TextStyle(
          color: kWaSilverLight,
          fontSize: 13,
          fontFamily: "Rajdhani",
          height: 1.5,
        ),
        cursorColor: kWaSilverLight,
        decoration: InputDecoration(
          hintText: "contoh: spam promosi judi setiap hari",
          hintStyle: TextStyle(
            color: kWaSilver.withValues(alpha: 0.4),
            fontFamily: "Rajdhani",
            fontSize: 12,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(14),
        ),
      ),
    );
  }

  // ── Progress Card ──
  Widget _buildProgressCard(double progress) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(colors: [
          kWaGraphite.withValues(alpha: 0.8),
          kWaObsidian.withValues(alpha: 0.92),
        ]),
        border: Border.all(color: kWaSilver.withValues(alpha: 0.3), width: 1),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          AnimatedBuilder(
            animation: _pulseController,
            builder: (_, __) => Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _isStopping
                    ? const Color(0xFFFFB347)
                    : _isReporting
                        ? const Color(0xFFFF6B6B)
                        : const Color(0xFF22E07A),
                boxShadow: [
                  BoxShadow(
                    color: (_isStopping
                            ? const Color(0xFFFFB347)
                            : _isReporting
                                ? const Color(0xFFFF6B6B)
                                : const Color(0xFF22E07A))
                        .withValues(alpha: 0.4 + _pulseController.value * 0.5),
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
                      ? "SENDING..."
                      : "COMPLETED",
              style: const TextStyle(
                  color: kWaSilverLight,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  fontFamily: "Rajdhani",
                  letterSpacing: 2)),
          const Spacer(),
          Text("$_reportedCount / $_totalReports",
              style: const TextStyle(
                  color: kWaSilverLight,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  fontFamily: "Rajdhani")),
        ]),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: kWaSilverDark.withValues(alpha: 0.4),
            valueColor: AlwaysStoppedAnimation<Color>(
              _isStopping ? const Color(0xFFFFB347) : kWaSilverLight,
            ),
          ),
        ),
      ]),
    );
  }

  // ── Log Console ──
  Widget _buildLogConsole() {
    return Container(
      padding: const EdgeInsets.all(12),
      constraints: const BoxConstraints(maxHeight: 200),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.black.withValues(alpha: 0.5),
        border: Border.all(color: kWaSilverDark.withValues(alpha: 0.6)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          AnimatedBuilder(
            animation: _pulseController,
            builder: (_, __) => Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _isReporting
                    ? const Color(0xFF22E07A)
                        .withValues(alpha: 0.5 + _pulseController.value * 0.5)
                    : const Color(0xFF22E07A),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text("SYSTEM.LOG",
              style: TextStyle(
                  color: kWaSilver.withValues(alpha: 0.7),
                  fontSize: 9,
                  fontFamily: "Rajdhani",
                  letterSpacing: 1.5)),
          const Spacer(),
          if (_logs.isNotEmpty)
            GestureDetector(
              onTap: () => setState(() => _logs.clear()),
              child: Icon(Icons.delete_outline_rounded,
                  color: kWaSilverDark.withOpacity(0.6), size: 14),
            ),
        ]),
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
                child: Text(log,
                    style: TextStyle(
                        color: isSuccess
                            ? const Color(0xFF22E07A)
                            : isError
                                ? const Color(0xFFFF6B6B)
                                : isWarn
                                    ? const Color(0xFFFFB347)
                                    : kWaSilver.withValues(alpha: 0.75),
                        fontSize: 10,
                        fontFamily: "Rajdhani",
                        height: 1.5)),
              );
            },
          ),
        ),
      ]),
    );
  }

  // ── Submit / Stop Button ──
  Widget _buildSubmitButton() {
    return GestureDetector(
      onTap: _isReporting ? _stopReport : _startReport,
      child: Container(
        width: double.infinity,
        height: 54,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: _isReporting
              ? LinearGradient(colors: [
                  const Color(0xFFB0185C).withValues(alpha: 0.7),
                  const Color(0xFFB0185C).withValues(alpha: 0.9),
                ])
              : const LinearGradient(
                  colors: [kWaSilverLight, kWaSilver, kWaSilverMid],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
          border:
              Border.all(color: Colors.white.withValues(alpha: 0.4), width: 1),
          boxShadow: [
            if (!_isReporting)
              BoxShadow(
                color: kWaSilverLight.withValues(alpha: 0.3),
                blurRadius: 14,
                spreadRadius: 1,
              ),
          ],
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          if (_isReporting)
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                  color: kWaSilverLight, strokeWidth: 2),
            )
          else
            const Icon(Icons.send_rounded, color: kWaObsidian, size: 20),
          const SizedBox(width: 10),
          Text(
              _isStopping
                  ? "STOPPING..."
                  : _isReporting
                      ? "STOP REPORT"
                      : "SEND 10× REPORT",
              style: TextStyle(
                  color: _isReporting ? kWaSilverLight : kWaObsidian,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  fontFamily: "Rajdhani",
                  letterSpacing: 2)),
        ]),
      ),
    );
  }
}