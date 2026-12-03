import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  final bool showBackButton;
  const ProfileScreen({super.key, this.showBackButton = true});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  void _showEditProfileDialog() {
    final nameController = TextEditingController(text: ApiService.currentUserName);
    final emailController = TextEditingController(text: ApiService.currentUserEmail);
    final passwordController = TextEditingController();
    bool isSaving = false;

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFFFAF7F2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.edit_note_rounded, color: Color(0xFF23160D)),
              SizedBox(width: 8),
              Text(
                'Edit Profil',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: Color(0xFF23160D)),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: SizedBox(
              width: 380,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Nama Lengkap', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF5A4D45))),
                  const SizedBox(height: 5),
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      isDense: true,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFEBE5DC))),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text('Email', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF5A4D45))),
                  const SizedBox(height: 5),
                  TextField(
                    controller: emailController,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      isDense: true,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFEBE5DC))),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text('Password Baru (Kosongkan jika tidak diubah)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF5A4D45))),
                  const SizedBox(height: 5),
                  TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      isDense: true,
                      hintText: 'Opsional',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFEBE5DC))),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSaving ? null : () => Navigator.pop(ctx),
              child: const Text('Batal', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF23160D),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: isSaving
                  ? null
                  : () async {
                      final newName = nameController.text.trim();
                      final newEmail = emailController.text.trim();
                      if (newName.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Nama tidak boleh kosong!')),
                        );
                        return;
                      }

                      setDialogState(() => isSaving = true);
                      final res = await ApiService.updateProfile(
                        name: newName,
                        email: newEmail,
                        password: passwordController.text.trim().isNotEmpty ? passwordController.text.trim() : null,
                      );
                      setDialogState(() => isSaving = false);

                      if (res['success'] == true) {
                        if (!mounted) return;
                        if (ctx.mounted) Navigator.pop(ctx);
                        setState(() {});
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Profil berhasil diperbarui! ✨'),
                            backgroundColor: Color(0xFF23160D),
                          ),
                        );
                      } else {
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(res['message'] ?? 'Gagal memperbarui profil')),
                        );
                      }
                    },
              child: isSaving
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('Simpan Perubahan'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFFAF7F2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Row(
          children: [
            Icon(Icons.logout_rounded, color: Color(0xFFB71C1C)),
            SizedBox(width: 8),
            Text('Konfirmasi Keluar', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: Color(0xFF23160D))),
          ],
        ),
        content: const Text(
          'Apakah Anda yakin ingin keluar dari akun Donat Bahagia?',
          style: TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFB71C1C),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              ApiService.logout();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                (route) => false,
              );
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Berhasil keluar akun!')),
              );
            },
            child: const Text('Ya, Keluar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userName = ApiService.currentUserName.isNotEmpty ? ApiService.currentUserName : 'Sahabat Dobah';
    final userEmail = ApiService.currentUserEmail.isNotEmpty
        ? ApiService.currentUserEmail
        : '${userName.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '')}@donatbahagia.com';
    final initial = (userName.isNotEmpty ? userName[0] : 'D').toUpperCase();

    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAF7F2),
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        leading: widget.showBackButton
            ? IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFEBE5DC), width: 1.1),
                  ),
                  child: const Icon(Icons.arrow_back_rounded, size: 18, color: Color(0xFF23160D)),
                ),
                onPressed: () => Navigator.pop(context),
              )
            : null,
        title: const Text(
          'Profil Saya',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.5,
            color: Color(0xFF23160D),
          ),
        ),
        actions: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFEBE5DC), width: 1.1),
              ),
              child: const Icon(Icons.edit_outlined, size: 18, color: Color(0xFF23160D)),
            ),
            tooltip: 'Edit Profil',
            onPressed: _showEditProfileDialog,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Card Hero Profil Mewah
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF23160D), Color(0xFF452614)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0x33FFD54F), width: 1.2),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x3323160D),
                    blurRadius: 14,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFFFD54F),
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: const [
                            BoxShadow(color: Color(0x44000000), blurRadius: 8, offset: Offset(0, 3)),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            initial,
                            style: const TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF23160D),
                            ),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(5),
                        decoration: const BoxDecoration(
                          color: Color(0xFF23160D),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.stars_rounded, size: 16, color: Color(0xFFFFD54F)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    userName,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    userEmail,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: Color(0xFFD6CBC1),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0x28FFD54F),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0x55FFD54F)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          ApiService.isAdmin ? Icons.admin_panel_settings : Icons.verified_rounded,
                          size: 14,
                          color: const Color(0xFFFFD54F),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          ApiService.isAdmin ? 'Administrator Outlet 👑' : 'Member Dobah Club ✨',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFFFD54F),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),
                  const Divider(color: Color(0x22FFFFFF), height: 1),
                  const SizedBox(height: 14),

                  // 3 Stat Loyalty
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildProfileStat('120', 'Poin Dobah 🍩'),
                      Container(width: 1, height: 26, color: const Color(0x22FFFFFF)),
                      _buildProfileStat('Gold', 'Tier Member ⭐'),
                      Container(width: 1, height: 26, color: const Color(0x22FFFFFF)),
                      _buildProfileStat('8x', 'Pesanan 📦'),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // Card Informasi Akun
            const Padding(
              padding: EdgeInsets.only(left: 4, bottom: 8),
              child: Text(
                'INFORMASI PENGGUNA',
                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, letterSpacing: 1.2, color: Color(0xFF8B6B58)),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFEBE5DC), width: 1.1),
                boxShadow: [
                  BoxShadow(color: Colors.black.withAlpha(6), blurRadius: 10, offset: const Offset(0, 3)),
                ],
              ),
              child: Column(
                children: [
                  _buildInfoTile(icon: Icons.person_rounded, title: 'Nama Lengkap', value: userName),
                  const Divider(height: 1, indent: 50, color: Color(0xFFF0EBE1)),
                  _buildInfoTile(icon: Icons.mail_rounded, title: 'Alamat Email', value: userEmail),
                  const Divider(height: 1, indent: 50, color: Color(0xFFF0EBE1)),
                  _buildInfoTile(
                    icon: Icons.security_rounded,
                    title: 'Role Akun',
                    value: ApiService.isAdmin ? 'Admin Outlet' : 'Pelanggan Regular',
                  ),
                  const Divider(height: 1, indent: 50, color: Color(0xFFF0EBE1)),
                  _buildInfoTile(icon: Icons.check_circle_rounded, title: 'Status Verifikasi', value: 'Terverifikasi Aktif ✅'),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // Card Menu Layanan & Fitur
            const Padding(
              padding: EdgeInsets.only(left: 4, bottom: 8),
              child: Text(
                'AKTIVITAS & VOUCHER',
                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, letterSpacing: 1.2, color: Color(0xFF8B6B58)),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFEBE5DC), width: 1.1),
                boxShadow: [
                  BoxShadow(color: Colors.black.withAlpha(6), blurRadius: 10, offset: const Offset(0, 3)),
                ],
              ),
              child: Column(
                children: [
                  _buildActionTile(
                    icon: Icons.receipt_long_rounded,
                    title: 'Riwayat Pesanan Donat',
                    subtitle: 'Lihat daftar donat yang pernah kamu beli',
                    trailingBadge: '8 Selesai',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Menampilkan riwayat pesanan Donat Bahagia')),
                      );
                    },
                  ),
                  const Divider(height: 1, indent: 50, color: Color(0xFFF0EBE1)),
                  _buildActionTile(
                    icon: Icons.card_giftcard_rounded,
                    title: 'Voucher & Promo Dobah',
                    subtitle: 'Gunakan kupon diskon untuk pesanan hemat',
                    trailingBadge: '2 Kupon',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Voucher: Diskon 20% Paket Bahagia tersedia!')),
                      );
                    },
                  ),
                  const Divider(height: 1, indent: 50, color: Color(0xFFF0EBE1)),
                  _buildActionTile(
                    icon: Icons.location_on_rounded,
                    title: 'Alamat Pengiriman',
                    subtitle: 'Atur alamat outlet terdekat atau alamat rumah',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Alamat tersimpan: Bandung Outlet Utama')),
                      );
                    },
                  ),
                  const Divider(height: 1, indent: 50, color: Color(0xFFF0EBE1)),
                  _buildActionTile(
                    icon: Icons.support_agent_rounded,
                    title: 'Bantuan & WhatsApp Kasir',
                    subtitle: 'Tanya stok varian atau reservasi catering',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('CS Donat Bahagia: 0812-3456-7890 🍩')),
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            // Tombol Logout Profil
            SizedBox(
              height: 50,
              child: OutlinedButton.icon(
                onPressed: _confirmLogout,
                style: OutlinedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFF2F2),
                  side: const BorderSide(color: Color(0xFFF7CACA), width: 1.2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                ),
                icon: const Icon(Icons.logout_rounded, color: Color(0xFFB71C1C), size: 18),
                label: const Text(
                  'Keluar dari Akun',
                  style: TextStyle(
                    color: Color(0xFFB71C1C),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileStat(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            color: Color(0xFFFFD54F),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10.5,
            color: Color(0xFFD6CBC1),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoTile({required IconData icon, required String title, required String value}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: const Color(0xFF8B6B58)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 11, color: Color(0xFF8C7E74))),
                const SizedBox(height: 1),
                Text(
                  value,
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: Color(0xFF23160D)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    String? trailingBadge,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFAF7F2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 20, color: const Color(0xFF23160D)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: Color(0xFF23160D))),
                  const SizedBox(height: 1),
                  Text(subtitle, style: const TextStyle(fontSize: 11, color: Color(0xFF8C7E74))),
                ],
              ),
            ),
            if (trailingBadge != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3CD),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFFFEBAA)),
                ),
                child: Text(
                  trailingBadge,
                  style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Color(0xFF856404)),
                ),
              ),
              const SizedBox(width: 6),
            ],
            const Icon(Icons.arrow_forward_ios_rounded, size: 13, color: Color(0xFFC7BCB2)),
          ],
        ),
      ),
    );
  }
}
