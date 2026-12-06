import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// ─── PALETTE ────────────────────────────────
class _C {
  static const bg        = Color(0xFF07080B);
  static const surface   = Color(0xFF0C0E13);
  static const card      = Color(0xFF11141A);
  static const border    = Color(0xFF1F242E);
  static const primary   = Color(0xFFA0A0AA);
  static const primaryLight = Color(0xFFE8E8EC);
  static const accent    = Color(0xFF8FA8B8);
  static const emerald   = Color(0xFF8FB89A);
  static const gold      = Color(0xFFB8A88A);
  static const rose      = Color(0xFFB88A8A);
  static const text      = Color(0xFFECECEF);
  static const textSub   = Color(0xFF9095A0);
  static const textDim   = Color(0xFF5A5F6B);

  static const LinearGradient luxeGrad = LinearGradient(
    colors: [Color(0xFFE8E8EC), Color(0xFFA0A0AA), Color(0xFF5B5B66)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class FreeTrialPage extends StatefulWidget {
  const FreeTrialPage({super.key});

  @override
  State<FreeTrialPage> createState() => _FreeTrialPageState();
}

class _FreeTrialPageState extends State<FreeTrialPage>
    with SingleTickerProviderStateMixin {
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _isLoading = false;
  bool _obscurePass = true;
  String? _resultUser;
  String? _resultPass;
  String? _expiresAt;
  String? _errorMsg;

  late AnimationController _glowCtrl;
  late Animation<double> _glow;

  @override
  void initState() {
    super.initState();
    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    _glow = Tween<double>(begin: 0.3, end: 0.8).animate(
      CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOutSine),
    );
  }

  @override
  void dispose() {
    _glowCtrl.dispose();
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _createFreeAccount() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMsg = null;
      _resultUser = null;
      _resultPass = null;
      _expiresAt = null;
    });

    try {
      const apiUrl = 'http://cp.zyrostore.id:38814/api/free-trial';

      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': _usernameCtrl.text.trim(),
          'password': _passwordCtrl.text.trim(),
          'duration_hours': 3,
        }),
      ).timeout(const Duration(seconds: 20));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        setState(() {
          _resultUser = data['username'] ?? _usernameCtrl.text.trim();
          _resultPass = data['password'] ?? _passwordCtrl.text.trim();
          _expiresAt = data['expires_at'] ?? '3 jam dari sekarang';
          _isLoading = false;
        });
      } else {
        final data = jsonDecode(response.body);
        setState(() {
          _errorMsg = data['message'] ?? 'Gagal membuat akun (${response.statusCode})';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMsg = 'Koneksi gagal: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  void _copyToClipboard(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label disalin!'),
        backgroundColor: _C.card,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.bg,
      appBar: AppBar(
        backgroundColor: _C.bg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: _C.text, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'FREE TRIAL 3H',
          style: TextStyle(
            color: _C.text,
            fontSize: 16,
            fontWeight: FontWeight.w900,
            fontFamily: 'Aktura',
            letterSpacing: 2,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0C0E13), Color(0xFF11141A)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: _C.emerald.withOpacity(0.4), width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: _C.emerald.withOpacity(0.15),
                        blurRadius: 25,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      AnimatedBuilder(
                        animation: _glow,
                        builder: (_, __) => Container(
                          width: 70, height: 70,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [
                                _C.emerald.withOpacity(_glow.value * 0.3),
                                _C.emerald.withOpacity(0.05),
                              ],
                            ),
                            border: Border.all(
                              color: _C.emerald.withOpacity(_glow.value),
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: _C.emerald.withOpacity(_glow.value * 0.4),
                                blurRadius: 30,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: const Icon(Icons.card_giftcard_rounded,
                              color: _C.emerald, size: 34),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'AKUN GRATIS 3 HARI',
                        style: TextStyle(
                          color: _C.text,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'Aktura',
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Coba semua fitur premium gratis selama 3 hari.\nTanpa kartu kredit. Tanpa komitmen.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _C.textSub,
                          fontSize: 12,
                          height: 1.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                _buildLabel('USERNAME'),
                const SizedBox(height: 8),
                _buildTextField(
                  controller: _usernameCtrl,
                  hint: 'Masukkan username',
                  icon: Icons.person_outline_rounded,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Username wajib diisi';
                    if (v.trim().length < 3) return 'Minimal 3 karakter';
                    return null;
                  },
                ),

                const SizedBox(height: 18),

                _buildLabel('PASSWORD'),
                const SizedBox(height: 8),
                _buildTextField(
                  controller: _passwordCtrl,
                  hint: 'Masukkan password',
                  icon: Icons.lock_outline_rounded,
                  obscure: _obscurePass,
                  suffix: IconButton(
                    icon: Icon(
                      _obscurePass
                          ? Icons.visibility_off_rounded
                          : Icons.visibility_rounded,
                      color: _C.textDim,
                      size: 20,
                    ),
                    onPressed: () =>
                        setState(() => _obscurePass = !_obscurePass),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Password wajib diisi';
                    if (v.trim().length < 4) return 'Minimal 4 karakter';
                    return null;
                  },
                ),

                const SizedBox(height: 24),

                if (_errorMsg != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: _C.rose.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: _C.rose.withOpacity(0.5), width: 1.5),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline_rounded,
                            color: _C.rose, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _errorMsg!,
                            style: const TextStyle(
                              color: _C.rose,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                ],

                if (_resultUser != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: _C.emerald.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: _C.emerald.withOpacity(0.5), width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: _C.emerald.withOpacity(0.2),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.check_circle_rounded,
                                color: _C.emerald, size: 22),
                            const SizedBox(width: 10),
                            const Text(
                              'AKUN BERHASIL DIBUAT!',
                              style: TextStyle(
                                color: _C.emerald,
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                fontFamily: 'Aktura',
                                letterSpacing: 1,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildResultRow('Username', _resultUser!),
                        const SizedBox(height: 10),
                        _buildResultRow('Password', _resultPass!),
                        const SizedBox(height: 10),
                        _buildResultRow('Berlaku Hingga', _expiresAt!),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                _resultUser == null
                    ? _buildSubmitButton()
                    : _buildLoginNowButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: _C.textSub,
        fontSize: 11,
        fontWeight: FontWeight.w900,
        fontFamily: 'Aktura',
        letterSpacing: 1.5,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    Widget? suffix,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      validator: validator,
      style: const TextStyle(
        color: _C.text,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: _C.textDim, fontSize: 13),
        prefixIcon: Icon(icon, color: _C.textSub, size: 20),
        suffixIcon: suffix,
        filled: true,
        fillColor: _C.card,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _C.border, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _C.border, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _C.primaryLight, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _C.rose, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _C.rose, width: 2),
        ),
        errorStyle: const TextStyle(color: _C.rose, fontSize: 11),
      ),
    );
  }

  Widget _buildResultRow(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: _C.bg.withOpacity(0.6),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _C.border, width: 1),
      ),
      child: Row(
        children: [
          Text(
            '$label:',
            style: const TextStyle(
              color: _C.textSub,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: _C.text,
                fontSize: 13,
                fontWeight: FontWeight.w900,
                fontFamily: 'Ready',
              ),
            ),
          ),
          GestureDetector(
            onTap: () => _copyToClipboard(value, label),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: _C.emerald.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _C.emerald.withOpacity(0.4), width: 1),
              ),
              child: const Icon(Icons.copy_rounded,
                  color: _C.emerald, size: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _createFreeAccount,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        child: Ink(
          decoration: BoxDecoration(
            gradient: _C.luxeGrad,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: _C.emerald, width: 2),
            boxShadow: [
              BoxShadow(
                color: _C.emerald.withOpacity(0.4),
                blurRadius: 25,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Center(
            child: _isLoading
                ? const SizedBox(
                    width: 24, height: 24,
                    child: CircularProgressIndicator(
                      color: Colors.black,
                      strokeWidth: 2.5,
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.rocket_launch_rounded,
                          color: Colors.black, size: 22),
                      const SizedBox(width: 12),
                      const Text(
                        'BUAT AKUN GRATIS',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                          fontFamily: 'Aktura',
                          fontWeight: FontWeight.w900,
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

  Widget _buildLoginNowButton() {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: ElevatedButton(
        onPressed: () {
          Navigator.pop(context);
          Navigator.pushNamed(context, '/login');
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: _C.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: _C.emerald, width: 2),
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.login_rounded, color: _C.emerald, size: 22),
            SizedBox(width: 12),
            Text(
              'LOGIN SEKARANG',
              style: TextStyle(
                color: _C.text,
                fontSize: 16,
                fontFamily: 'Aktura',
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}