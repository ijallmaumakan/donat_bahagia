import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'home_screen.dart';
import 'admin_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // false = Pelanggan, true = Admin
  bool _isAdminRole = false;

  final _nameOrEmailController = TextEditingController(text: '');
  final _passwordController = TextEditingController(text: '');
  bool _obscurePassword = true;
  bool _isLoading = false;

  void _switchRole(bool isAdmin) {
    setState(() {
      _isAdminRole = isAdmin;
      if (isAdmin) {
        _nameOrEmailController.text = 'admin@donatbahagia.com';
        _passwordController.text = 'admin';
      } else {
        // Pelanggan mulai dengan kolom kosong bebas nama
        _nameOrEmailController.clear();
        _passwordController.clear();
      }
    });
  }

  void _handleLogin() async {
    final rawIdentifier = _nameOrEmailController.text.trim();
    final password = _passwordController.text.trim();

    if (_isAdminRole && rawIdentifier.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Email admin wajib diisi!'),
          backgroundColor: Colors.red[700],
        ),
      );
      return;
    }

    if (_isAdminRole && password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Password admin wajib diisi!'),
          backgroundColor: Colors.red[700],
        ),
      );
      return;
    }

    final identifier = rawIdentifier.isNotEmpty ? rawIdentifier : 'Sahabat Dobah';

    setState(() => _isLoading = true);

    // Untuk Pelanggan, jika password tidak diisi maka otomatis menggunakan password default '123456'
    final effectivePassword = password.isNotEmpty ? password : (_isAdminRole ? '' : '123456');

    var res = await ApiService.login(
      email: identifier.contains('@') ? identifier : '${identifier.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '')}@donatbahagia.com',
      password: effectivePassword,
      name: identifier,
    );

    setState(() => _isLoading = false);

    if (res['token'] != null) {
      if (!mounted) return;

      final int roleId = res['role_id'] is int
          ? res['role_id']
          : int.tryParse(res['role_id']?.toString() ?? (_isAdminRole ? '1' : '2')) ?? (_isAdminRole ? 1 : 2);

      final displayName = (res['name'] != null && res['name'].toString().isNotEmpty)
          ? res['name'].toString()
          : identifier;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            roleId == 1
                ? 'Login sukses sebagai Admin! 👑'
                : 'Selamat datang, $displayName! 🍩',
          ),
          backgroundColor: const Color(0xFF2E170A),
          duration: const Duration(seconds: 2),
        ),
      );

      if (roleId == 1) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const AdminScreen()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      }
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res['message'] ?? 'Login Gagal'),
          backgroundColor: Colors.red[700],
        ),
      );
    }
  }

  void _handleQuickSocialLogin(String provider) async {
    final inputName = _nameOrEmailController.text.trim();
    final nameToUse = inputName.isNotEmpty ? inputName : 'Pelanggan $provider';

    setState(() => _isLoading = true);
    var res = await ApiService.login(
      email: '${nameToUse.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '')}@donatbahagia.com',
      password: 'social_login',
      name: nameToUse,
    );
    setState(() => _isLoading = false);

    if (res['token'] != null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Selamat datang, $nameToUse via $provider! 🍩')),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      body: Stack(
        children: [
          // Dekorasi lengkungan artistik ganda di sudut kanan atas (seperti referensi MATCHÉ)
          Positioned(
            top: 0,
            right: 0,
            width: 220,
            height: 280,
            child: CustomPaint(painter: _TopCornerDecorPainter()),
          ),

          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 430),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 26.0, vertical: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 20),

                      // Logo & Brand Header Minimalis Elegan
                      Center(
                        child: Column(
                          children: [
                            // Ikon Donat Minimalis
                            Container(
                              width: 38,
                              height: 38,
                              decoration: const BoxDecoration(
                                color: Color(0xFF2E170A),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Container(
                                  width: 13,
                                  height: 13,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFFAF7F2),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'DONAT BAHAGIA',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 4.5,
                                color: Color(0xFF23160D),
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'DONAT & KOPI',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 3.5,
                                color: Color(0xFF7E6F65),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 28),

                      // TOGGLE PERAN: PELANGGAN VS ADMIN
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEBE3D7),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Row(
                          children: [
                            // Tab Pelanggan
                            Expanded(
                              child: InkWell(
                                onTap: () => _switchRole(false),
                                borderRadius: BorderRadius.circular(26),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: !_isAdminRole ? const Color(0xFF2E170A) : Colors.transparent,
                                    borderRadius: BorderRadius.circular(26),
                                    boxShadow: !_isAdminRole
                                        ? const [BoxShadow(color: Color(0x22000000), blurRadius: 6, offset: Offset(0, 2))]
                                        : null,
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.person_outline,
                                        size: 16,
                                        color: !_isAdminRole ? Colors.white : const Color(0xFF6E5D52),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Pelanggan',
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.bold,
                                          color: !_isAdminRole ? Colors.white : const Color(0xFF6E5D52),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            // Tab Admin
                            Expanded(
                              child: InkWell(
                                onTap: () => _switchRole(true),
                                borderRadius: BorderRadius.circular(26),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: _isAdminRole ? const Color(0xFF8B4513) : Colors.transparent,
                                    borderRadius: BorderRadius.circular(26),
                                    boxShadow: _isAdminRole
                                        ? const [BoxShadow(color: Color(0x22000000), blurRadius: 6, offset: Offset(0, 2))]
                                        : null,
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.admin_panel_settings_outlined,
                                        size: 16,
                                        color: _isAdminRole ? Colors.white : const Color(0xFF6E5D52),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Admin',
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.bold,
                                          color: _isAdminRole ? Colors.white : const Color(0xFF6E5D52),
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

                      const SizedBox(height: 24),

                      // Header Text Bersih & Minimalis
                      Text(
                        _isAdminRole ? 'Admin' : 'Selamat Datang',
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                          color: Color(0xFF23160D),
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Field Nama atau Email (Simple & Clean)
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: const Color(0xFFEBE6DF), width: 1.2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(8),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: TextFormField(
                          controller: _nameOrEmailController,
                          keyboardType: _isAdminRole ? TextInputType.emailAddress : TextInputType.text,
                          style: const TextStyle(fontSize: 14.5, color: Color(0xFF23160D)),
                          decoration: InputDecoration(
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                            prefixIcon: Icon(
                              _isAdminRole ? Icons.mail_outline_rounded : Icons.person_outline_rounded,
                              color: const Color(0xFF9E968F),
                              size: 21,
                            ),
                            hintText: _isAdminRole ? 'Email Admin' : 'Nama',
                            hintStyle: const TextStyle(color: Color(0xFFAAA39C), fontSize: 14),
                            border: InputBorder.none,
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Field Password (Simple & Clean)
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: const Color(0xFFEBE6DF), width: 1.2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(8),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          style: const TextStyle(fontSize: 14.5, color: Color(0xFF23160D)),
                          decoration: InputDecoration(
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                            prefixIcon: const Icon(Icons.lock_outline_rounded, color: Color(0xFF9E968F), size: 21),
                            hintText: 'Password',
                            hintStyle: const TextStyle(color: Color(0xFFAAA39C), fontSize: 14),
                            border: InputBorder.none,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                color: const Color(0xFF9E968F),
                                size: 20,
                              ),
                              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                            ),
                          ),
                        ),
                      ),

                      if (_isAdminRole) ...[
                        const SizedBox(height: 6),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () {
                              setState(() {
                                _nameOrEmailController.text = 'admin@donatbahagia.com';
                                _passwordController.text = 'admin';
                              });
                            },
                            style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
                            child: const Text(
                              '⚡ Demo Admin',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF8B4513)),
                            ),
                          ),
                        ),
                      ],

                      const SizedBox(height: 18),

                      // Tombol Masuk Utama
                      SizedBox(
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _handleLogin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _isAdminRole ? const Color(0xFF8B4513) : const Color(0xFF2E170A),
                            foregroundColor: Colors.white,
                            elevation: 2,
                            shadowColor: const Color(0x332E170A),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                )
                              : const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'Masuk',
                                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                                    ),
                                    SizedBox(width: 8),
                                    Icon(Icons.arrow_forward_rounded, size: 17),
                                  ],
                                ),
                        ),
                      ),

                      // Social Login & Link Daftar Akun (Ringkas & Elegan)
                      if (!_isAdminRole) ...[
                        const SizedBox(height: 22),
                        const Row(
                          children: [
                            Expanded(child: Divider(color: Color(0xFFE8E2D9), thickness: 1)),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 14),
                              child: Text(
                                'atau',
                                style: TextStyle(fontSize: 12, color: Color(0xFFA59E97)),
                              ),
                            ),
                            Expanded(child: Divider(color: Color(0xFFE8E2D9), thickness: 1)),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 46,
                                child: OutlinedButton(
                                  onPressed: () => _handleQuickSocialLogin('Google'),
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    side: const BorderSide(color: Color(0xFFEBE6DF), width: 1.2),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'G',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w900,
                                          color: Colors.red[600],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      const Text(
                                        'Google',
                                        style: TextStyle(color: Color(0xFF23160D), fontWeight: FontWeight.w600, fontSize: 13.5),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: SizedBox(
                                height: 46,
                                child: OutlinedButton(
                                  onPressed: () => _handleQuickSocialLogin('Apple'),
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    side: const BorderSide(color: Color(0xFFEBE6DF), width: 1.2),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                                  ),
                                  child: const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.apple, color: Colors.black, size: 20),
                                      SizedBox(width: 6),
                                      Text(
                                        'Apple',
                                        style: TextStyle(color: Color(0xFF23160D), fontWeight: FontWeight.w600, fontSize: 13.5),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        // Link Daftar Akun Minimalis
                        Center(
                          child: TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => const RegisterScreen()),
                              );
                            },
                            child: RichText(
                              text: const TextSpan(
                                style: TextStyle(fontSize: 13.5, color: Color(0xFF7A736E)),
                                children: [
                                  TextSpan(text: 'Belum punya akun? '),
                                  TextSpan(
                                    text: 'Daftar',
                                    style: TextStyle(
                                      color: Color(0xFF2E170A),
                                      fontWeight: FontWeight.bold,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],

                      const SizedBox(height: 20),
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
}

// Painter dekoratif dua kelopak daun melengkung di sudut kanan atas (persis seperti MATCHÉ)
class _TopCornerDecorPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paintBack = Paint()
      ..color = const Color(0xFFEBE2D5).withAlpha(180)
      ..style = PaintingStyle.fill;

    final pathBack = Path();
    pathBack.moveTo(size.width * 0.15, 0);
    pathBack.cubicTo(
      size.width * 0.25,
      size.height * 0.45,
      size.width * 0.70,
      size.height * 0.65,
      size.width,
      size.height * 0.70,
    );
    pathBack.lineTo(size.width, 0);
    pathBack.close();
    canvas.drawPath(pathBack, paintBack);

    final paintFront = Paint()
      ..color = const Color(0xFFD8C7B3).withAlpha(210)
      ..style = PaintingStyle.fill;

    final pathFront = Path();
    pathFront.moveTo(size.width * 0.52, 0);
    pathFront.cubicTo(
      size.width * 0.45,
      size.height * 0.50,
      size.width * 0.82,
      size.height * 0.80,
      size.width,
      size.height * 0.92,
    );
    pathFront.lineTo(size.width, 0);
    pathFront.close();
    canvas.drawPath(pathFront, paintFront);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
