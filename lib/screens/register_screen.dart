import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'home_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;

  void _handleRegister() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (name.isEmpty) {
      _showSnackbar('Nama lengkap wajib diisi!', isError: true);
      return;
    }

    if (password.isNotEmpty && password.length < 6) {
      _showSnackbar('Password minimal 6 karakter!', isError: true);
      return;
    }

    if (password.isNotEmpty && password != confirmPassword) {
      _showSnackbar('Konfirmasi password tidak cocok!', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    final res = await ApiService.register(
      name: name,
      email: email.isNotEmpty ? email : null,
      password: password.isNotEmpty ? password : '123456',
      roleId: 2,
    );

    setState(() => _isLoading = false);

    if (res['token'] != null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Selamat datang di Donat Bahagia, $name! 🍩✨'),
          backgroundColor: const Color(0xFF23160D),
          duration: const Duration(seconds: 3),
        ),
      );

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
        (route) => false,
      );
    } else {
      if (!mounted) return;
      _showSnackbar(res['message'] ?? 'Gagal mendaftar', isError: true);
    }
  }

  void _showSnackbar(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red[700] : const Color(0xFF23160D),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      body: Stack(
        children: [
          // Dekorasi artistik lengkungan di sudut kanan atas
          Positioned(
            top: 0,
            right: 0,
            width: 220,
            height: 280,
            child: CustomPaint(painter: _RegisterDecorPainter()),
          ),

          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 26.0, vertical: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Tombol Kembali
                      Align(
                        alignment: Alignment.centerLeft,
                        child: InkWell(
                          onTap: () => Navigator.pop(context),
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(color: const Color(0xFFEBE5DC), width: 1.1),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withAlpha(8),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Icon(Icons.arrow_back_rounded, size: 18, color: Color(0xFF23160D)),
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Logo & Brand Header Minimalis Elegan
                      Center(
                        child: Column(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: const BoxDecoration(
                                color: Color(0xFF23160D),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Container(
                                  width: 14,
                                  height: 14,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFFAF7F2),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'DONAT BAHAGIA',
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 4.0,
                                color: Color(0xFF23160D),
                              ),
                            ),
                            const SizedBox(height: 3),
                            const Text(
                              'ARTISAN BAKEHOUSE & COFFEE',
                              style: TextStyle(
                                fontSize: 9.0,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 2.5,
                                color: Color(0xFF8B6B58),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Judul Form Minimalis
                      const Text(
                        'Daftar Akun',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                          color: Color(0xFF23160D),
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Field 1: Nama Lengkap
                      _buildInputField(
                        controller: _nameController,
                        label: 'Nama Lengkap',
                        hint: 'Nama kamu',
                        icon: Icons.person_outline_rounded,
                        keyboardType: TextInputType.name,
                      ),

                      const SizedBox(height: 14),

                      // Field 2: Email (Opsional)
                      _buildInputField(
                        controller: _emailController,
                        label: 'Email (opsional)',
                        hint: 'nama@email.com',
                        icon: Icons.mail_outline_rounded,
                        keyboardType: TextInputType.emailAddress,
                      ),

                      const SizedBox(height: 14),

                      // Field 3: Password
                      _buildInputField(
                        controller: _passwordController,
                        label: 'Password',
                        hint: 'Password (min. 6 karakter)',
                        icon: Icons.lock_outline_rounded,
                        isPassword: true,
                        obscureText: _obscurePassword,
                        onToggleObscure: () => setState(() => _obscurePassword = !_obscurePassword),
                      ),

                      const SizedBox(height: 14),

                      // Field 4: Konfirmasi Password
                      _buildInputField(
                        controller: _confirmPasswordController,
                        label: 'Konfirmasi Password',
                        hint: 'Ulangi password',
                        icon: Icons.lock_reset_rounded,
                        isPassword: true,
                        obscureText: _obscureConfirm,
                        onToggleObscure: () => setState(() => _obscureConfirm = !_obscureConfirm),
                      ),

                      const SizedBox(height: 22),

                      // Tombol Submit Register
                      SizedBox(
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _handleRegister,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF23160D),
                            foregroundColor: Colors.white,
                            elevation: 2,
                            shadowColor: const Color(0x3323160D),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                )
                              : const Text(
                                  'Daftar',
                                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                                ),
                        ),
                      ),

                      const SizedBox(height: 22),

                      // Sudah punya akun? Masuk
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'Sudah punya akun? ',
                            style: TextStyle(color: Color(0xFF7A736E), fontSize: 13.5),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: const Text(
                              'Masuk',
                              style: TextStyle(
                                color: Color(0xFF23160D),
                                fontWeight: FontWeight.w800,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                        ],
                      ),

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

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool isPassword = false,
    bool obscureText = false,
    VoidCallback? onToggleObscure,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 5),
          child: Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF5A4D45)),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFEBE5DC), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(7),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            obscureText: obscureText,
            style: const TextStyle(fontSize: 14, color: Color(0xFF23160D)),
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              prefixIcon: Icon(icon, color: const Color(0xFF9E968F), size: 20),
              hintText: hint,
              hintStyle: const TextStyle(color: Color(0xFFAAA39C), fontSize: 13),
              border: InputBorder.none,
              suffixIcon: isPassword
                  ? IconButton(
                      icon: Icon(
                        obscureText ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        color: const Color(0xFF9E968F),
                        size: 20,
                      ),
                      onPressed: onToggleObscure,
                    )
                  : null,
            ),
          ),
        ),
      ],
    );
  }
}

class _RegisterDecorPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paintBack = Paint()
      ..color = const Color(0xFFEBE2D5).withAlpha(160)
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
      ..color = const Color(0xFFD8C7B3).withAlpha(190)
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
