// ignore_for_file: use_build_context_synchronously
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

const Color _aOrange = Color(0xFFFF6B00);
const Color _aAmber  = Color(0xFFFFAA00);
const Color _aDark   = Color(0xFF09060A);
const Color _aCard   = Color(0xFF120A04);
const Color _aRed    = Color(0xFFFF2200);

class AdultBrowserPage extends StatefulWidget {
  const AdultBrowserPage({super.key});
  @override
  State<AdultBrowserPage> createState() => _AdultBrowserPageState();
}

class _AdultBrowserPageState extends State<AdultBrowserPage>
    with TickerProviderStateMixin {
  late WebViewController _webCtrl;
  bool _loading = true;
  int _loadProgress = 0;
  String _currentUrl = 'https://www.pornhub.com';
  String _pageTitle = 'PornHub';
  bool _canGoBack = false;
  bool _canGoFwd = false;
  bool _ageConfirmed = false;

  late AnimationController _glowCtrl;
  late Animation<double> _glowAnim;
  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _glowCtrl = AnimationController(duration: const Duration(seconds: 2), vsync: this)
      ..repeat(reverse: true);
    _fadeCtrl = AnimationController(duration: const Duration(milliseconds: 800), vsync: this)
      ..forward();
    _glowAnim = Tween<double>(begin: 0.4, end: 1.0)
        .animate(CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOutSine));
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut));

    _initWebView();
  }

  void _initWebView() {
    _webCtrl = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF0A0602))
      ..setUserAgent(
        'Mozilla/5.0 (Linux; Android 13; Pixel 7) AppleWebKit/537.36 '
        '(KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36',
      )
      ..setNavigationDelegate(NavigationDelegate(
        onPageStarted: (url) {
          setState(() { _loading = true; _currentUrl = url; _loadProgress = 0; });
        },
        onProgress: (p) => setState(() => _loadProgress = p),
        onPageFinished: (url) async {
          setState(() { _loading = false; _currentUrl = url; });
          _canGoBack = await _webCtrl.canGoBack();
          _canGoFwd  = await _webCtrl.canGoForward();
          final title = await _webCtrl.getTitle();
          setState(() {
            _pageTitle = title ?? 'PornHub';
            _searchCtrl.text = url;
          });
        },
        onWebResourceError: (err) {
          setState(() => _loading = false);
        },
      ))
      ..loadRequest(Uri.parse(_currentUrl));
  }

  void _navigate(String url) {
    String u = url.trim();
    if (!u.startsWith('http://') && !u.startsWith('https://')) {
      u = 'https://$u';
    }
    _webCtrl.loadRequest(Uri.parse(u));
    FocusScope.of(context).unfocus();
  }

  @override
  void dispose() {
    _glowCtrl.dispose();
    _fadeCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  // ── AGE GATE ───────────────────────────────────────────────────────────────
  Widget _ageGate() => Scaffold(
    backgroundColor: _aDark,
    body: FadeTransition(
      opacity: _fadeAnim,
      child: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -0.3),
            radius: 1.2,
            colors: [_aRed.withValues(alpha: 0.12), _aDark],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              AnimatedBuilder(
                animation: _glowAnim,
                builder: (_, child) => Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: _aRed.withValues(alpha: 0.4 * _glowAnim.value), blurRadius: 50)],
                  ),
                  child: child,
                ),
                child: const Text('18+', style: TextStyle(fontSize: 72, color: Color(0xFFFF2200), fontFamily: 'Rajdhani', fontWeight: FontWeight.w900)),
              ),
              const SizedBox(height: 30),
              ShaderMask(
                shaderCallback: (b) => const LinearGradient(
                  colors: [Color(0xFFFF2200), Color(0xFFFF6B00)],
                ).createShader(b),
                child: const Text('KONTEN DEWASA',
                  style: TextStyle(color: Colors.white, fontFamily: 'Rajdhani',
                      fontWeight: FontWeight.w900, fontSize: 28, letterSpacing: 4)),
              ),
              const SizedBox(height: 12),
              Text('Halaman ini mengandung konten\nyang hanya untuk usia 18+',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontFamily: 'Rajdhani',
                    fontSize: 14, height: 1.5, letterSpacing: 1)),
              const SizedBox(height: 40),
              // Confirm button
              GestureDetector(
                onTap: () {
                  HapticFeedback.mediumImpact();
                  setState(() => _ageConfirmed = true);
                },
                child: AnimatedBuilder(
                  animation: _glowAnim,
                  builder: (_, child) => Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [_aRed.withValues(alpha: 0.9), _aOrange.withValues(alpha: 0.9)],
                      ),
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(color: _aRed.withValues(alpha: 0.5 * _glowAnim.value), blurRadius: 24),
                      ],
                    ),
                    child: child,
                  ),
                  child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                    SizedBox(width: 12),
                    Text('YA, SAYA SUDAH 18+',
                      style: TextStyle(color: Colors.white, fontFamily: 'Rajdhani',
                          fontWeight: FontWeight.w900, fontSize: 15, letterSpacing: 3)),
                  ]),
                ),
              ),
              const SizedBox(height: 14),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: _aCard,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                  ),
                  child: Center(
                    child: Text('KELUAR',
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontFamily: 'Rajdhani',
                          fontWeight: FontWeight.w800, fontSize: 13, letterSpacing: 3)),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              Text('© ZEROX 18+ Browser — Private Mode',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.18),
                    fontFamily: 'Rajdhani', fontSize: 10, letterSpacing: 2)),
            ]),
          ),
        ),
      ),
    ),
  );

  // ── BROWSER ────────────────────────────────────────────────────────────────
  Widget _browser() => Scaffold(
    backgroundColor: _aDark,
    appBar: _buildBar(),
    body: Stack(children: [
      WebViewWidget(controller: _webCtrl),
      if (_loading)
        Positioned(
          top: 0, left: 0, right: 0,
          child: LinearProgressIndicator(
            value: _loadProgress / 100,
            backgroundColor: Colors.transparent,
            color: _aOrange,
            minHeight: 2.5,
          ),
        ),
    ]),
    bottomNavigationBar: _buildBottomBar(),
  );

  AppBar _buildBar() => AppBar(
    backgroundColor: _aCard,
    elevation: 0,
    leading: IconButton(
      icon: const Icon(Icons.arrow_back_ios_rounded, color: _aOrange, size: 18),
      onPressed: () => Navigator.pop(context),
    ),
    title: Container(
      height: 38,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _aOrange.withValues(alpha: 0.3)),
      ),
      child: TextField(
        controller: _searchCtrl,
        onSubmitted: _navigate,
        style: const TextStyle(color: Colors.white, fontFamily: 'Rajdhani', fontSize: 12),
        decoration: InputDecoration(
          hintText: 'Masukkan URL...',
          hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 11, fontFamily: 'Rajdhani'),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          suffixIcon: _loading
              ? const Padding(
                  padding: EdgeInsets.all(10),
                  child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: _aOrange)),
                )
              : IconButton(
                  icon: const Icon(Icons.refresh_rounded, color: _aOrange, size: 18),
                  onPressed: () => _webCtrl.reload(),
                ),
        ),
      ),
    ),
    actions: [
      PopupMenuButton<String>(
        icon: const Icon(Icons.more_vert_rounded, color: _aOrange),
        color: const Color(0xFF1A0A04),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        onSelected: (v) {
          if (v == 'home') _navigate('https://www.pornhub.com');
          if (v == 'gay') _navigate('https://www.pornhub.com/gay');
          if (v == 'lesbian') _navigate('https://www.pornhub.com/lesbian');
          if (v == 'trans') _navigate('https://www.pornhub.com/transgender');
          if (v == 'top') _navigate('https://www.pornhub.com/video?o=mv');
          if (v == 'new') _navigate('https://www.pornhub.com/video?o=mr');
          if (v == 'asian') _navigate('https://www.pornhub.com/video?o=tr&ch=asian');
        },
        itemBuilder: (_) => [
          _menuItem('home',    '[H]', 'Home'),
          _menuItem('top', '[V]', 'Most Viewed'),
          _menuItem('new',     '🆕', 'Terbaru'),
          _menuItem('asian', '[A]', 'Asian'),
          _menuItem('lesbian', '[L]', 'Lesbian'),
          _menuItem('gay', '[G]', 'Gay'),
          _menuItem('trans', '[T]', 'Trans'),
        ],
      ),
    ],
    bottom: PreferredSize(
      preferredSize: const Size.fromHeight(1),
      child: Container(height: 1,
        decoration: BoxDecoration(gradient: LinearGradient(
            colors: [Colors.transparent, _aRed.withValues(alpha: 0.5), Colors.transparent]))),
    ),
  );

  PopupMenuItem<String> _menuItem(String v, String emoji, String label) =>
      PopupMenuItem(
        value: v,
        child: Row(children: [
          Text(emoji),
          const SizedBox(width: 10),
          Text(label, style: const TextStyle(color: Colors.white, fontFamily: 'Rajdhani', fontWeight: FontWeight.w700)),
        ]),
      );

  Widget _buildBottomBar() => Container(
    color: _aCard,
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
      _navBtn(Icons.arrow_back_rounded, () async {
        if (await _webCtrl.canGoBack()) _webCtrl.goBack();
      }),
      _navBtn(Icons.arrow_forward_rounded, () async {
        if (await _webCtrl.canGoForward()) _webCtrl.goForward();
      }),
      _navBtn(Icons.home_rounded, () => _navigate('https://www.pornhub.com')),
      _navBtn(Icons.local_fire_department_rounded, () => _navigate('https://www.pornhub.com/video?o=mv')),
      _navBtn(Icons.search_rounded, () {
        showModalBottomSheet(
          context: context,
          backgroundColor: const Color(0xFF1A0A04),
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
          builder: (_) => _searchSheet(),
        );
      }),
    ]),
  );

  Widget _navBtn(IconData icon, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: _aOrange.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _aOrange.withValues(alpha: 0.2)),
      ),
      child: Icon(icon, color: _aOrange, size: 20),
    ),
  );

  Widget _searchSheet() => Padding(
    padding: EdgeInsets.only(
      left: 20, right: 20, top: 20,
      bottom: MediaQuery.of(context).viewInsets.bottom + 24,
    ),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(2))),
      const SizedBox(height: 20),
      Text('Quick Search', style: TextStyle(color: _aOrange, fontFamily: 'Rajdhani', fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 3)),
      const SizedBox(height: 16),
      // Category chips
      Wrap(spacing: 8, runSpacing: 8, children: [
        'Asian', 'Japanese', 'Korean', 'Indonesian', 'Teen (18+)', 'Milf',
        'Amateur', 'Hardcore', 'Solo', 'POV',
      ].map((cat) => GestureDetector(
        onTap: () {
          Navigator.pop(context);
          _navigate('https://www.pornhub.com/video?search=${Uri.encodeComponent(cat)}');
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: _aRed.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _aRed.withValues(alpha: 0.35)),
          ),
          child: Text(cat, style: const TextStyle(color: Colors.white, fontFamily: 'Rajdhani', fontWeight: FontWeight.w700, fontSize: 12)),
        ),
      )).toList()),
      const SizedBox(height: 16),
    ]),
  );

  @override
  Widget build(BuildContext context) =>
      _ageConfirmed ? _browser() : _ageGate();
}
