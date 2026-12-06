import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

// ═══════════════════════════════════════════════════════════════════════
//  EXISTING IMPORTS
// ═══════════════════════════════════════════════════════════════════════
import 'manage_server.dart';
import 'wifi_internal.dart';
import 'wifi_external.dart';
import 'ddos_panel.dart';
import 'nik_check.dart';
import 'tiktok_page.dart';
import 'instagram_page.dart';
import 'qr_gen.dart';
import 'domain_page.dart';
import 'spam_ngl.dart';
import 'cek_ban_wa.dart';
import 'amprem_page.dart';
import 'anime_home.dart';
import 'spamotp.dart';
import 'youtube_tools.dart';
import 'dracin_page.dart';
import 'ddos_cloudflare.dart';
import 'create_vps_page.dart';
import 'comic.dart';
import 'breach_checker.dart';
import 'enc.dart';
import 'screens/list_benefit_screen.dart';
import 'wa_report.dart';
import 'tourl.dart';
import 'telegram_report_system.dart';
import 'iqc_page.dart';
import 'hentai_page.dart';
import 'fakestory.dart';
import 'encryption_base64.dart';
import 'donghua.dart';
import 'country_negara.dart';
import 'animek2.dart';
import 'viewhtml.dart';
import 'fixeror.dart';
import 'foto_live.dart';
import 'spotify.dart';
import 'report_whatsapp_page.dart';
import 'report_tiktok_page.dart';
import 'report_instagram_page.dart';
import 'adult_browser_page.dart';
import 'tiktok_booster.dart';
import 'manta_mailer.dart';
import 'installubot.dart';
import 'github_builder.dart';
import 'code_fixer_page.dart';
import 'wifi_bruteforce.dart';

// ═══════════════════════════════════════════════════════════════════════
//  THEME — DARK NEON
// ═══════════════════════════════════════════════════════════════════════
class _C {
  static const bg        = Color(0xFF060A10);
  static const surface   = Color(0xFF0F1620);
  static const card      = Color(0xFF141D29);
  static const cardInner = Color(0xFF1B2532);
  static const border    = Color(0xFF1F2B3A);

  static const neonBlue   = Color(0xFF4DD9E8);
  static const neonRed    = Color(0xFFFF5C7A);
  static const neonPurple = Color(0xFF9C6BFF);
  static const neonViolet = Color(0xFFB56BFF);
  static const neonGreen  = Color(0xFF3DDC97);
  static const neonGold   = Color(0xFFFFB84D);
  static const neonPink   = Color(0xFFFF6B9D);

  static const text      = Color(0xFFF0F4F8);
  static const textSub   = Color(0xFF7A8AA0);
  static const textDim   = Color(0xFF4A5A70);
}

// ═══════════════════════════════════════════════════════════════════════
//  FONT HELPER
// ═══════════════════════════════════════════════════════════════════════
TextStyle _pop({
  Color? color,
  double? size,
  FontWeight? weight,
  double? letter,
  double? height,
}) =>
    GoogleFonts.poppins(
      color: color,
      fontSize: size,
      fontWeight: weight,
      letterSpacing: letter,
      height: height,
    );

Color _getRoleColor(String role) {
  switch (role.toLowerCase()) {
    case 'developer':
      return const Color(0xFF3DDC97);
    case 'owner':
      return const Color(0xFFFF6B9D);
    case 'tk':
      return const Color(0xFF3DDC97);
    case 'admin':
      return const Color(0xFF9C6BFF);
    case 'reseller':
      return const Color(0xFF3DDC97);
    case 'vip':
      return const Color(0xFFFFB84D);
    case 'member':
      return const Color(0xFF7A8AA0);
    default:
      return _C.neonBlue;
  }
}

// ═══════════════════════════════════════════════════════════════════════
//  TOOL CATEGORY DATA
// ═══════════════════════════════════════════════════════════════════════
class _ToolCategory {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final int toolCount;

  const _ToolCategory({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.toolCount,
  });
}

const _categories = [
  _ToolCategory(
    id: 'ddos',
    title: 'DDoS',
    subtitle: 'Stress test & booster server performa tinggi',
    icon: Icons.flash_on_rounded,
    accent: _C.neonRed,
    toolCount: 2,
  ),
  _ToolCategory(
    id: 'panel',
    title: 'Panel',
    subtitle: 'Manajemen Cpanel, Pterodactyl, VPS & RAT',
    icon: Icons.dns_rounded,
    accent: _C.neonBlue,
    toolCount: 3,
  ),
  _ToolCategory(
    id: 'network',
    title: 'Network',
    subtitle: 'Wifi killer, router hack & NGL spam',
    icon: Icons.wifi_rounded,
    accent: _C.neonGreen,
    toolCount: 2,
  ),
  _ToolCategory(
    id: 'osint',
    title: 'OSINT',
    subtitle: 'Pelacak NIK, Domain WHOIS & kontak',
    icon: Icons.search_rounded,
    accent: _C.neonGold,
    toolCount: 4,
  ),
  _ToolCategory(
    id: 'downloader',
    title: 'Downloader',
    subtitle: 'Download video dari sosial media',
    icon: Icons.download_rounded,
    accent: _C.neonBlue,
    toolCount: 3,
  ),
  _ToolCategory(
    id: 'generator',
    title: 'Generator',
    subtitle: 'QR, fake story & HTML editor',
    icon: Icons.build_rounded,
    accent: _C.neonPurple,
    toolCount: 3,
  ),
  _ToolCategory(
    id: 'anime',
    title: 'Anime',
    subtitle: 'Streaming anime, donghua & comic',
    icon: Icons.movie_filter_rounded,
    accent: _C.neonViolet,
    toolCount: 6,
  ),
  _ToolCategory(
    id: 'premium',
    title: 'Premium',
    subtitle: 'Amprem & tools eksklusif',
    icon: Icons.workspace_premium_rounded,
    accent: _C.neonPink,
    toolCount: 1,
  ),
  _ToolCategory(
    id: 'benefit',
    title: 'Benefit',
    subtitle: 'Ambil & upload benefit gratis',
    icon: Icons.card_giftcard_rounded,
    accent: _C.neonGold,
    toolCount: 2,
  ),
  _ToolCategory(
    id: 'vps',
    title: 'VPS',
    subtitle: 'Cloud server & VPS manager',
    icon: Icons.cloud_rounded,
    accent: _C.neonGreen,
    toolCount: 1,
  ),
  _ToolCategory(
    id: 'security',
    title: 'Security',
    subtitle: 'Breach checker & encryption',
    icon: Icons.security_rounded,
    accent: _C.neonRed,
    toolCount: 4,
  ),
  _ToolCategory(
    id: 'entertainment',
    title: 'Entertainment',
    subtitle: 'Comic & drama streaming',
    icon: Icons.theater_comedy_rounded,
    accent: _C.neonViolet,
    toolCount: 2,
  ),
  _ToolCategory(
    id: 'report',
    title: 'Report',
    subtitle: 'WhatsApp, TikTok, IG & Telegram report',
    icon: Icons.report_problem_rounded,
    accent: _C.neonRed,
    toolCount: 5,
  ),
  _ToolCategory(
    id: 'upload',
    title: 'Upload',
    subtitle: 'Upload file to URI',
    icon: Icons.cloud_upload_rounded,
    accent: _C.neonGreen,
    toolCount: 1,
  ),
  _ToolCategory(
    id: 'iqc',
    title: 'IQC',
    subtitle: 'IQC chat generator',
    icon: Icons.chat_bubble_rounded,
    accent: _C.neonBlue,
    toolCount: 1,
  ),
  // ═══════════════════════════════════════════════════════════════════
  //  PREVIOUS NEW CATEGORIES
  // ═══════════════════════════════════════════════════════════════════
  _ToolCategory(
    id: 'fotolive',
    title: 'Foto Live',
    subtitle: 'Upload foto HD & video live photo',
    icon: Icons.photo_library_rounded,
    accent: _C.neonGreen,
    toolCount: 1,
  ),
  _ToolCategory(
    id: 'music',
    title: 'Music',
    subtitle: 'Streaming music player',
    icon: Icons.music_note_rounded,
    accent: _C.neonGreen,
    toolCount: 1,
  ),
  // ═══════════════════════════════════════════════════════════════════
  //  NEW CATEGORIES — UNTUK 5 FILE BARU
  // ═══════════════════════════════════════════════════════════════════
  _ToolCategory(
    id: 'mailer',
    title: 'Mailer',
    subtitle: 'Spam email & unban WhatsApp via SMTP',
    icon: Icons.mail_lock_rounded,
    accent: _C.neonBlue,
    toolCount: 1,
  ),
  _ToolCategory(
    id: 'ubot',
    title: 'Ubot',
    subtitle: 'Auto-installer userbot ke VPS via SSH',
    icon: Icons.smart_toy_rounded,
    accent: _C.neonPurple,
    toolCount: 1,
  ),
  _ToolCategory(
    id: 'builder',
    title: 'Builder',
    subtitle: 'GitHub Actions APK builder & AI code fixer',
    icon: Icons.build_circle_rounded,
    accent: _C.neonGreen,
    toolCount: 2,
  ),
    _ToolCategory(
    id: 'wifihack',
    title: 'WiFi Hack',
    subtitle: 'WPA2 brute-force & WPS attack',
    icon: Icons.wifi_lock_rounded,
    accent: _C.neonRed,
    toolCount: 1,
  ),
  // ═══════════════════════════════════════════════════════════════════
  //  NEW CATEGORIES — ADULT BROWSER & TIKTOK BOOSTER
  // ═══════════════════════════════════════════════════════════════════
  _ToolCategory(
    id: 'adult',
    title: 'Adult Browser',
    subtitle: 'Private 18+ browser dengan age gate',
    icon: Icons.visibility_off_rounded,
    accent: _C.neonRed,
    toolCount: 1,
  ),
  _ToolCategory(
    id: 'booster',
    title: 'TikTok Booster',
    subtitle: 'Suntik followers, likes, views & komentar',
    icon: Icons.trending_up_rounded,
    accent: _C.neonPink,
    toolCount: 1,
  ),
];

// ═══════════════════════════════════════════════════════════════════════
//  PAGE UTAMA
// ═══════════════════════════════════════════════════════════════════════
class ToolsPage extends StatefulWidget {
  final String sessionKey;
  final String userRole;
  final List<Map<String, dynamic>> listDoos;

  const ToolsPage({
    super.key,
    required this.sessionKey,
    required this.userRole,
    required this.listDoos,
  });

  @override
  State<ToolsPage> createState() => _ToolsPageState();
}

class _ToolsPageState extends State<ToolsPage> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _push(Widget page) => Navigator.push(context, _slideRoute(page));

  void _onCategoryTap(String id) {
    switch (id) {
      case 'ddos':
        _showSheet(_ddosItems());
        break;
      case 'panel':
        _showSheet(_panelItems());
        break;
      case 'network':
        _showSheet(_networkItems());
        break;
      case 'osint':
        _showSheet(_osintItems());
        break;
      case 'downloader':
        _showSheet(_downloaderItems());
        break;
      case 'generator':
        _showSheet(_generatorItems());
        break;
      case 'anime':
        _showSheet(_animeItems());
        break;
      case 'premium':
        _showSheet(_premiumItems());
        break;
      case 'benefit':
        _showSheet(_benefitItems());
        break;
      case 'vps':
        _showSheet(_vpsItems());
        break;
      case 'security':
        _showSheet(_securityItems());
        break;
      case 'entertainment':
        _showSheet(_entertainmentItems());
        break;
      case 'report':
        _showSheet(_reportItems());
        break;
      case 'upload':
        _showSheet(_uploadItems());
        break;
      case 'iqc':
        _showSheet(_iqcItems());
        break;
      // ═══════════════════════════════════════════════════════════════════
      //  PREVIOUS CASES
      // ═══════════════════════════════════════════════════════════════════
      case 'fotolive':
        _showSheet(_fotoLiveItems());
        break;
      case 'music':
        _showSheet(_musicItems());
        break;
      // ═══════════════════════════════════════════════════════════════════
      //  NEW CASES — UNTUK 5 FILE BARU
      // ═══════════════════════════════════════════════════════════════════
      case 'mailer':
        _showSheet(_mailerItems());
        break;
      case 'ubot':
      _showSheet(_ubotItems());
      break;
    case 'builder':
      _showSheet(_builderItems());
      break;
    case 'wifihack':
      _showSheet(_wifiHackItems());
      break;
    case 'adult':
      _showSheet(_adultItems());
      break;
    case 'booster':
      _showSheet(_boosterItems());
      break;
  }
}

  // ─── ITEM LISTS ──────────────────────────────────────────────────
  List<_ToolItem> _ddosItems() => [
        _ToolItem(
          icon: Icons.flash_on_rounded,
          label: 'Attack Panel',
          accent: _C.neonBlue,
          onTap: () => _push(AttackPanel(
            sessionKey: widget.sessionKey,
            listDoos: widget.listDoos,
          )),
        ),
        _ToolItem(
          icon: Icons.cloud_off_rounded,
          label: 'DDoS Cloudflare',
          accent: _C.neonRed,
          onTap: () => _push(const DDoSCloudflarePage()),
        ),
      ];

  List<_ToolItem> _panelItems() => [
        _ToolItem(
          icon: Icons.dns_rounded,
          label: 'Manage Server',
          accent: _C.neonBlue,
          onTap: () => _push(ManageServerPage(keyToken: widget.sessionKey)),
        ),
        _ToolItem(
          icon: Icons.flash_on_rounded,
          label: 'Attack Panel',
          accent: _C.neonBlue,
          onTap: () => _push(AttackPanel(
            sessionKey: widget.sessionKey,
            listDoos: widget.listDoos,
          )),
        ),
        _ToolItem(
          icon: Icons.cloud_off_rounded,
          label: 'DDoS Cloudflare',
          accent: _C.neonRed,
          onTap: () => _push(const DDoSCloudflarePage()),
        ),
      ];

  List<_ToolItem> _networkItems() => [
        _ToolItem(
          icon: Icons.verified_user_rounded,
          label: 'Cek Ban WhatsApp',
          accent: _C.neonPurple,
          onTap: () => _push(CekBanWaPage(sessionKey: widget.sessionKey)),
        ),
        _ToolItem(
          icon: Icons.message_rounded,
          label: 'Spam NGL',
          accent: _C.neonRed,
          onTap: () => _push(const NglPage()),
        ),
        _ToolItem(
          icon: Icons.wifi_off_rounded,
          label: 'WiFi Killer (Internal)',
          accent: _C.neonRed,
          onTap: () => _push(const WifiKillerPage()),
        ),
        if (widget.userRole == 'vip' || widget.userRole == 'owner')
          _ToolItem(
            icon: Icons.router_rounded,
            label: 'WiFi Killer (External)',
            accent: _C.neonRed,
            onTap: () => _push(WifiInternalPage(sessionKey: widget.sessionKey)),
          ),
        _ToolItem(
          icon: Icons.sms_failed_rounded,
          label: 'Spam OTP',
          accent: _C.neonGreen,
          onTap: () => _push(const SpamOTPPage()),
        ),
      ];

  List<_ToolItem> _osintItems() => [
        _ToolItem(
          icon: Icons.badge_outlined,
          label: 'NIK Detail',
          accent: _C.neonPurple,
          onTap: () => _push(const NikCheckerPage()),
        ),
        _ToolItem(
          icon: Icons.travel_explore_rounded,
          label: 'Domain OSINT',
          accent: _C.neonPurple,
          onTap: () => _push(const DomainOsintPage()),
        ),
        _ToolItem(
          icon: Icons.public_rounded,
          label: 'Country Info',
          accent: _C.neonBlue,
          onTap: () => _push(const CountryInfoPage()),
        ),
      ];

  List<_ToolItem> _downloaderItems() => [
        _ToolItem(
          icon: Icons.video_library_rounded,
          label: 'TikTok Video',
          accent: _C.neonBlue,
          onTap: () => _push(const TiktokDownloaderPage()),
        ),
        _ToolItem(
          icon: Icons.camera_alt_rounded,
          label: 'Instagram Downloader',
          accent: _C.neonBlue,
          onTap: () => _push(const InstagramDownloaderPage()),
        ),
        _ToolItem(
          icon: Icons.play_circle_fill_rounded,
          label: 'YouTube Browser',
          accent: _C.neonRed,
          onTap: () => _push(const YouTubeToolPage()),
        ),
      ];

  List<_ToolItem> _generatorItems() => [
        _ToolItem(
          icon: Icons.qr_code_2_rounded,
          label: 'QR Generator',
          accent: _C.neonRed,
          onTap: () => _push(const QrGeneratorPage()),
        ),
        _ToolItem(
          icon: Icons.photo_camera_rounded,
          label: 'Fake Story',
          accent: _C.neonViolet,
          onTap: () => _push(const FakeStoryPage()),
        ),
        _ToolItem(
          icon: Icons.code_rounded,
          label: 'HTML Editor',
          accent: _C.neonGreen,
          onTap: () => _push(const ViewHtml()),
        ),
      ];

  List<_ToolItem> _animeItems() => [
        _ToolItem(
          icon: Icons.movie_filter_rounded,
          label: 'Anime Station',
          accent: _C.neonViolet,
          onTap: () => _push(const HomeAnimePage()),
        ),
        _ToolItem(
          icon: Icons.auto_stories_rounded,
          label: 'Comic Zone',
          accent: _C.neonBlue,
          onTap: () => _push(const ComicPage()),
        ),
        _ToolItem(
          icon: Icons.live_tv_rounded,
          label: 'C-Drama Streaming',
          accent: _C.neonViolet,
          onTap: () => _push(const DracinPage()),
        ),
        _ToolItem(
          icon: Icons.local_fire_department_rounded,
          label: 'Donghua Stream',
          accent: _C.neonRed,
          onTap: () => _push(const AnPlayPage()),
        ),
        _ToolItem(
          icon: Icons.animation_rounded,
          label: 'Tempat Wibu',
          accent: _C.neonViolet,
          onTap: () => _push(const HentaiPage()),
        ),
        _ToolItem(
          icon: Icons.video_library_rounded,
          label: 'Nekopoi Stream',
          accent: _C.neonRed,
          onTap: () => _push(const NekopoiHomeScreen()),
        ),
      ];

  List<_ToolItem> _premiumItems() => [
        _ToolItem(
          icon: Icons.auto_awesome_motion,
          label: 'AMPREM',
          accent: _C.neonBlue,
          onTap: () => _push(const AmpremPage()),
        ),
      ];

  List<_ToolItem> _benefitItems() => [
        _ToolItem(
          icon: Icons.card_giftcard_rounded,
          label: 'Ambil Benefit',
          accent: _C.neonGold,
          onTap: () => _push(const ListBenefitScreen()),
        ),
        _ToolItem(
          icon: Icons.upload_rounded,
          label: 'Upload Benefit',
          accent: _C.neonGold,
          onTap: () => Navigator.pushNamed(context, '/benefit/upload'),
        ),
      ];

  List<_ToolItem> _vpsItems() => [
        _ToolItem(
          icon: Icons.cloud_rounded,
          label: 'VPS Manager',
          accent: _C.neonGreen,
          onTap: () => _push(CreateVpsPage(
            sessionKey: widget.sessionKey,
            username: 'user',
            role: widget.userRole,
          )),
        ),
      ];

  List<_ToolItem> _securityItems() => [
        _ToolItem(
          icon: Icons.shield_outlined,
          label: 'Breach Checker',
          accent: _C.neonRed,
          onTap: () => _push(const BreachCheckerPage()),
        ),
        _ToolItem(
          icon: Icons.lock_rounded,
          label: 'JS Encryption',
          accent: _C.neonRed,
          onTap: () => _push(const EncryptionPage()),
        ),
        _ToolItem(
          icon: Icons.lock_person_rounded,
          label: 'Base64 Encrypt',
          accent: _C.neonGreen,
          onTap: () => _push(const EncryptionRavenClawx()),
        ),
        _ToolItem(
          icon: Icons.bug_report_rounded,
          label: 'AI Fix Error',
          accent: _C.neonRed,
          onTap: () => _push(const FixErrorPage()),
        ),
      ];

  List<_ToolItem> _entertainmentItems() => [
        _ToolItem(
          icon: Icons.auto_stories_rounded,
          label: 'Comic Zone',
          accent: _C.neonBlue,
          onTap: () => _push(const ComicPage()),
        ),
        _ToolItem(
          icon: Icons.live_tv_rounded,
          label: 'C-Drama Streaming',
          accent: _C.neonViolet,
          onTap: () => _push(const DracinPage()),
        ),
      ];

  List<_ToolItem> _reportItems() => [
        _ToolItem(
          icon: Icons.chat_rounded,
          label: 'WhatsApp Report',
          accent: _C.neonGreen,
          onTap: () => _push(ReportWaPage(
            username: widget.sessionKey,
            sessionKey: widget.sessionKey,
            role: widget.userRole,
          )),
        ),
        _ToolItem(
          icon: Icons.send_rounded,
          label: 'Telegram Report',
          accent: _C.neonBlue,
          onTap: () => _push(MultiProvider(
            providers: [
              ChangeNotifierProvider<SessionProvider>(
                create: (_) => SessionProvider(),
              ),
            ],
            child: const DashboardPageTelegram(),
          )),
        ),
        _ToolItem(
          icon: Icons.music_video_rounded,
          label: 'TikTok Report',
          accent: _C.neonPink,
          onTap: () => _push(ReportTikTokPage(
            sessionKey: widget.sessionKey,
          )),
        ),
        _ToolItem(
          icon: Icons.camera_alt_rounded,
          label: 'Instagram Report',
          accent: _C.neonPurple,
          onTap: () => _push(ReportInstagramPage(
            sessionKey: widget.sessionKey,
          )),
        ),
        _ToolItem(
          icon: Icons.phone_android_rounded,
          label: 'WA Mass Report',
          accent: _C.neonGreen,
          onTap: () => _push(ReportWhatsAppPage(
            sessionKey: widget.sessionKey,
          )),
        ),
      ];

  List<_ToolItem> _uploadItems() => [
        _ToolItem(
          icon: Icons.cloud_upload_rounded,
          label: 'Upload to URI',
          accent: _C.neonGreen,
          onTap: () => _push(CatboxUploaderPage(
            username: widget.sessionKey,
            role: widget.userRole,
            totalTools: _categories.length,
          )),
        ),
      ];

  List<_ToolItem> _iqcItems() => [
        _ToolItem(
          icon: Icons.chat_bubble_rounded,
          label: 'IQC Generator',
          accent: _C.neonBlue,
          onTap: () => _push(const IQCScreen()),
        ),
      ];

  // ═══════════════════════════════════════════════════════════════════════
  //  PREVIOUS NEW ITEM LISTS
  // ═══════════════════════════════════════════════════════════════════════

  List<_ToolItem> _fotoLiveItems() => [
        _ToolItem(
          icon: Icons.photo_library_rounded,
          label: 'Foto Live HD',
          accent: _C.neonGreen,
          onTap: () => _push(const FotoLivePage()),
        ),
      ];

  List<_ToolItem> _musicItems() => [
        _ToolItem(
          icon: Icons.music_note_rounded,
          label: 'Monsta Music',
          accent: _C.neonGreen,
          onTap: () => _push(const MonstaMusicPage()),
        ),
      ];

  // ═══════════════════════════════════════════════════════════════════════
  //  NEW ITEM LISTS — UNTUK 5 FILE BARU
  // ═══════════════════════════════════════════════════════════════════════

  List<_ToolItem> _mailerItems() => [
        _ToolItem(
          icon: Icons.mail_lock_rounded,
          label: 'Spam Mail Manta',
          accent: _C.neonBlue,
          onTap: () => _push(const MantaMailerPage()),
        ),
      ];

  List<_ToolItem> _ubotItems() => [
        _ToolItem(
          icon: Icons.smart_toy_rounded,
          label: 'Ubot Installer',
          accent: _C.neonPurple,
          onTap: () => _push(const InstallUbotPage()),
        ),
      ];

  List<_ToolItem> _builderItems() => [
        _ToolItem(
          icon: Icons.bolt_rounded,
          label: 'GitHub APK Builder',
          accent: _C.neonGreen,
          onTap: () => _push(const GithubBuilderPage()),
        ),
        _ToolItem(
          icon: Icons.bug_report_rounded,
          label: 'AI Code Fixer',
          accent: _C.neonRed,
          onTap: () => _push(CodeFixerPage(
            sessionKey: widget.sessionKey,
            username: 'user',
            role: widget.userRole,
          )),
        ),
      ];

  List<_ToolItem> _wifiHackItems() => [
      _ToolItem(
        icon: Icons.wifi_lock_rounded,
        label: 'WiFi Brute-Force',
        accent: _C.neonRed,
        onTap: () => _push(const WifiBruteforcePage()),
      ),
    ];

// ═══════════════════════════════════════════════════════════════════════
//  NEW ITEM LISTS — ADULT BROWSER & TIKTOK BOOSTER
// ═══════════════════════════════════════════════════════════════════════

List<_ToolItem> _adultItems() => [      // ✅
      _ToolItem(
        icon: Icons.visibility_off_rounded,
        label: 'Adult Browser 18+',
        accent: _C.neonRed,
        onTap: () => _push(const AdultBrowserPage()),
      ),
    ];

List<_ToolItem> _boosterItems() => [    // ✅
      _ToolItem(
        icon: Icons.trending_up_rounded,
        label: 'TikTok Booster',
        accent: _C.neonPink,
        onTap: () => _push(TikTokBooster(
          sessionKey: widget.sessionKey,
          role: widget.userRole,
        )),
      ),
    ];

  // ─── FILTER ─────────────────────────────────────────────────────
  List<_ToolCategory> get _filtered {
    if (_query.trim().isEmpty) return _categories;
    final q = _query.toLowerCase();
    return _categories
        .where((c) =>
            c.title.toLowerCase().contains(q) ||
            c.subtitle.toLowerCase().contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final roleColor = _getRoleColor(widget.userRole);
    final roleDisplay = widget.userRole.toUpperCase();
    final items = _filtered;

    return Scaffold(
      backgroundColor: _C.bg,
      body: Stack(
        children: [
          // Background pattern
          Positioned.fill(
            child: Image.asset(
              'assets/images/profile_card_bg.jpg',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(color: _C.bg),
            ),
          ),
          // Dark overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    _C.bg.withOpacity(0.92),
                    _C.bg.withOpacity(0.97),
                  ],
                ),
              ),
            ),
          ),
          // Content
          SafeArea(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: _buildHeaderCard(roleColor, roleDisplay),
                ),
                SliverToBoxAdapter(
                  child: _buildSearchBar(),
                ),
                SliverToBoxAdapter(
                  child: _buildSectionTitle(items.length),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.85,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (_, i) => _CategoryCard(
                        category: items[i],
                        onTap: () => _onCategoryTap(items[i].id),
                      ),
                      childCount: items.length,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  //  HEADER CARD
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildHeaderCard(Color roleColor, String roleDisplay) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _C.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _C.border, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.45),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: _C.neonGreen, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: _C.neonGreen.withOpacity(0.55),
                      blurRadius: 16,
                    ),
                  ],
                ),
                child: ClipOval(
                  child: Image.network(
                    'https://files.catbox.moe/ytqdbs.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: _C.cardInner,
                      child: const Icon(Icons.person,
                          color: _C.neonGreen, size: 26),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TOOLS GATEWAY',
                      style: _pop(
                        color: _C.text,
                        size: 19,
                        weight: FontWeight.w900,
                        letter: 0.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'TWOBLUE • TOOLS MENU',
                      style: _pop(
                        color: _C.textSub,
                        size: 10,
                        weight: FontWeight.w700,
                        letter: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: _C.neonGreen,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: _C.neonGreen.withOpacity(0.55),
                      blurRadius: 14,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(Icons.auto_awesome,
                        color: Colors.black, size: 12),
                    const SizedBox(width: 4),
                    Text(
                      'TWOBLUE',
                      style: _pop(
                        color: Colors.black,
                        size: 11,
                        weight: FontWeight.w900,
                        letter: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: _C.cardInner,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                _statCell('ROLE', roleDisplay, roleColor),
                _divider(),
                _statCell('TOTAL TOOLS', '${_categories.length} TOOLS',
                    _C.neonGold),
                _divider(),
                _statCell('SESSION KEY', 'READY', _C.neonBlue),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCell(String label, String value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: _pop(
              color: _C.textDim,
              size: 8,
              weight: FontWeight.w700,
              letter: 1.2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: _pop(
              color: color,
              size: 12,
              weight: FontWeight.w900,
              letter: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return Container(width: 1, height: 28, color: _C.border);
  }

  // ═══════════════════════════════════════════════════════════════════
  //  SEARCH BAR
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      decoration: BoxDecoration(
        color: _C.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _C.border, width: 1.2),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _C.neonGreen.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.search_rounded,
                color: _C.neonGreen, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v),
              style: _pop(
                color: _C.text,
                size: 13,
                weight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                hintText: 'CARI TOOLS TWOBLUE...',
                hintStyle: _pop(
                  color: _C.textDim,
                  size: 12,
                  weight: FontWeight.w700,
                  letter: 0.8,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          if (_query.isNotEmpty)
            GestureDetector(
              onTap: () {
                _searchCtrl.clear();
                setState(() => _query = '');
              },
              child: const Padding(
                padding: EdgeInsets.only(right: 10),
                child: Icon(Icons.close_rounded,
                    color: _C.textSub, size: 18),
              ),
            ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  //  SECTION TITLE
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildSectionTitle(int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: _C.neonGreen.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color: _C.neonGreen.withOpacity(0.4), width: 1.2),
            ),
            child: const Icon(Icons.auto_awesome,
                color: _C.neonGreen, size: 18),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'TOOLS MENU',
                style: _pop(
                  color: _C.text,
                  size: 15,
                  weight: FontWeight.w900,
                  letter: 1,
                ),
              ),
              Text(
                'Ketuk kartu untuk buka daftar tools',
                style: _pop(
                  color: _C.textSub,
                  size: 10,
                  weight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: _C.cardInner,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _C.border, width: 1),
            ),
            child: Text(
              '$count TOOLS',
              style: _pop(
                color: _C.textSub,
                size: 10,
                weight: FontWeight.w900,
                letter: 0.8,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSheet(List<_ToolItem> items) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _ToolSheet(items: items),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════
//  CATEGORY CARD
// ═══════════════════════════════════════════════════════════════════════
class _CategoryCard extends StatefulWidget {
  final _ToolCategory category;
  final VoidCallback onTap;

  const _CategoryCard({required this.category, required this.onTap});

  @override
  State<_CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<_CategoryCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final cat = widget.category;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _C.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _pressed ? cat.accent : _C.border,
            width: _pressed ? 1.8 : 1.2,
          ),
          boxShadow: _pressed
              ? [
                  BoxShadow(
                    color: cat.accent.withOpacity(0.4),
                    blurRadius: 20,
                    spreadRadius: 1,
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: cat.accent,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: cat.accent.withOpacity(0.45),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(cat.icon, color: Colors.black, size: 24),
                ),
                const Spacer(),
                Icon(
                  Icons.arrow_forward_rounded,
                  color: cat.accent,
                  size: 18,
                ),
              ],
            ),
            const Spacer(),
            Text(
              cat.title.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _pop(
                color: _C.text,
                size: 17,
                weight: FontWeight.w900,
                letter: 0.5,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              cat.subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: _pop(
                color: _C.textSub,
                size: 10.5,
                weight: FontWeight.w600,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: cat.accent.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border:
                    Border.all(color: cat.accent.withOpacity(0.5), width: 1),
              ),
              child: Text(
                '${cat.toolCount} TOOLS',
                style: _pop(
                  color: cat.accent,
                  size: 9.5,
                  weight: FontWeight.w900,
                  letter: 0.8,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════
//  TOOL SHEET
// ═══════════════════════════════════════════════════════════════════════
class _ToolSheet extends StatelessWidget {
  final List<_ToolItem> items;

  const _ToolSheet({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.7,
      ),
      decoration: const BoxDecoration(
        color: _C.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Container(
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: _C.neonGreen,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Row(
              children: [
                const Icon(Icons.auto_awesome,
                    color: _C.neonGreen, size: 16),
                const SizedBox(width: 8),
                Text(
                  'PILIH MODULE',
                  style: _pop(
                    color: _C.text,
                    size: 14,
                    weight: FontWeight.w900,
                    letter: 1.5,
                  ),
                ),
                const Spacer(),
                Text(
                  '${items.length} items',
                  style: _pop(
                    color: _C.textSub,
                    size: 11,
                    weight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Flexible(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              shrinkWrap: true,
              physics: const BouncingScrollPhysics(),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (ctx, i) => _ToolRow(
                item: items[i],
                onTap: () {
                  Navigator.pop(ctx);
                  items[i].onTap();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════
//  TOOL ROW
// ═══════════════════════════════════════════════════════════════════════
class _ToolRow extends StatefulWidget {
  final _ToolItem item;
  final VoidCallback onTap;

  const _ToolRow({required this.item, required this.onTap});

  @override
  State<_ToolRow> createState() => _ToolRowState();
}

class _ToolRowState extends State<_ToolRow> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _pressed ? item.accent.withOpacity(0.12) : _C.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _pressed ? item.accent : _C.border,
            width: _pressed ? 1.8 : 1.2,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: item.accent,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: item.accent.withOpacity(0.4),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Icon(item.icon, color: Colors.black, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.label.toUpperCase(),
                    style: _pop(
                      color: _C.text,
                      size: 13,
                      weight: FontWeight.w900,
                      letter: 0.5,
                    ),
                  ),
                  if (item.comingSoon)
                    Text(
                      'COMING SOON',
                      style: _pop(
                        color: _C.textSub,
                        size: 9,
                        letter: 1,
                      ),
                    ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded,
                color: item.accent, size: 14),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════
//  PAGE TRANSITION
// ═══════════════════════════════════════════════════════════════════════
PageRoute _slideRoute(Widget page) => PageRouteBuilder(
      pageBuilder: (_, __, ___) => page,
      transitionDuration: const Duration(milliseconds: 300),
      transitionsBuilder: (_, anim, __, child) => SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: anim,
          curve: Curves.easeOutCubic,
        )),
        child: child,
      ),
    );

// ═══════════════════════════════════════════════════════════════════════
//  DATA MODEL
// ═══════════════════════════════════════════════════════════════════════
class _ToolItem {
  final IconData icon;
  final String label;
  final Color accent;
  final VoidCallback onTap;
  final bool comingSoon;

  const _ToolItem({
    required this.icon,
    required this.label,
    required this.accent,
    required this.onTap,
    this.comingSoon = false,
  });
}