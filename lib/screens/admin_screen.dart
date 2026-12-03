import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';
import 'home_screen.dart';
import 'login_screen.dart';
import 'profile_screen.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // 0: Dashboard, 1: Produk, 2: Kategori, 3: Pesanan, 4: Pengguna, 5: Profil Admin
  int _currentTab = 1;

  List<ProductModel> _allProducts = [];
  List<ProductModel> _filteredProducts = [];
  List<dynamic> _categories = [];
  bool _isLoading = true;
  String _searchQuery = '';
  int _selectedCategoryId = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final products = await ApiService.getProducts();
    final categories = await ApiService.getCategories();

    // Deduplikasi produk agar unik
    final uniqueProducts = <String, ProductModel>{};
    for (var p in products) {
      uniqueProducts.putIfAbsent(p.name, () => p);
    }
    final cleanList = uniqueProducts.values.toList();

    setState(() {
      _allProducts = cleanList;
      _filteredProducts = cleanList;
      _categories = categories;
      _isLoading = false;
    });
  }

  void _filterProducts() {
    setState(() {
      _filteredProducts = _allProducts.where((product) {
        final matchCategory = _selectedCategoryId == 0 || product.categoryId == _selectedCategoryId;
        final matchSearch = product.name.toLowerCase().contains(_searchQuery.toLowerCase());
        return matchCategory && matchSearch;
      }).toList();
    });
  }

  int get _totalStock {
    int total = 0;
    for (var p in _allProducts) {
      total += p.stock;
    }
    return total;
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFFAF7F2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Row(
          children: [
            Icon(Icons.logout, color: Colors.red),
            SizedBox(width: 8),
            Text(
              'Konfirmasi Logout',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: Color(0xFF2E170A)),
            ),
          ],
        ),
        content: const Text(
          'Apakah Anda yakin ingin keluar dari panel admin dan kembali ke halaman login?',
          style: TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade700,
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
                const SnackBar(content: Text('Admin berhasil logout!')),
              );
            },
            child: const Text('Ya, Logout'),
          ),
        ],
      ),
    );
  }

  void _showProductFormDialog({ProductModel? product}) {
    final isEdit = product != null;
    final nameController = TextEditingController(text: product?.name ?? '');
    final priceController = TextEditingController(text: product != null ? '${product.realPrice}' : '');
    final stockController = TextEditingController(text: product != null ? '${product.stock}' : '25');
    final descController = TextEditingController(text: product?.description ?? '');
    final imageUrlController = TextEditingController(text: product?.image ?? '');
    int selectedCatId = product?.categoryId ?? (_categories.isNotEmpty ? _categories.first['id'] : 1);

    Uint8List? selectedImageBytes;
    String? selectedImageName;
    bool isSaving = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFFFAF7F2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Icon(isEdit ? Icons.edit : Icons.add_circle, color: const Color(0xFF2E170A)),
              const SizedBox(width: 8),
              Text(
                isEdit ? 'Edit Varian Donat' : 'Tambah Varian Donat',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF2E170A)),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: SizedBox(
              width: 400,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Nama Varian Donat', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      hintText: 'Contoh: Dobah Red Velvet Cream',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text('Kategori Donat', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade400),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int>(
                        isExpanded: true,
                        value: selectedCatId,
                        items: _categories.map<DropdownMenuItem<int>>((cat) {
                          return DropdownMenuItem<int>(
                            value: cat['id'] as int,
                            child: Text(cat['name'].toString()),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setDialogState(() => selectedCatId = val);
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Harga (Rp)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                            const SizedBox(height: 6),
                            TextField(
                              controller: priceController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                hintText: '13000',
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Stok (pcs)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                            const SizedBox(height: 6),
                            TextField(
                              controller: stockController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                hintText: '25',
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text('Deskripsi Varian', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: descController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      hintText: 'Donat lembut dengan topping lezat khas Donat Bahagia...',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // SEKSI UPLOAD CLOUDINARY
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3ECE4),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE8DCCE)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.cloud_upload_rounded, size: 20, color: Color(0xFF8B4513)),
                            const SizedBox(width: 8),
                            const Text(
                              'Foto Donat (Cloudinary)',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF2E170A)),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE8F5E9),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: const Color(0xFFA5D6A7)),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CircleAvatar(radius: 3, backgroundColor: Color(0xFF2E7D32)),
                                  SizedBox(width: 4),
                                  Text(
                                    'Cloudinary Aktif',
                                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32)),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        // Preview gambar yang dipilih
                        if (selectedImageBytes != null) ...[
                          Center(
                            child: Stack(
                              alignment: Alignment.topRight,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.memory(
                                    selectedImageBytes!,
                                    height: 130,
                                    width: 130,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: InkWell(
                                    onTap: () {
                                      setDialogState(() {
                                        selectedImageBytes = null;
                                        selectedImageName = null;
                                      });
                                    },
                                    child: const CircleAvatar(
                                      radius: 12,
                                      backgroundColor: Colors.red,
                                      child: Icon(Icons.close, size: 14, color: Colors.white),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          Center(
                            child: Text(
                              'File: $selectedImageName (${(selectedImageBytes!.lengthInBytes / 1024).toStringAsFixed(1)} KB)',
                              style: const TextStyle(fontSize: 11, color: Color(0xFF6B5E55)),
                            ),
                          ),
                        ] else ...[
                          // Tombol Pick Image
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF2E170A),
                              side: const BorderSide(color: Color(0xFF8B4513), width: 1.2),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              backgroundColor: Colors.white,
                              minimumSize: const Size(double.infinity, 42),
                            ),
                            icon: const Icon(Icons.add_photo_alternate_rounded, size: 18, color: Color(0xFF8B4513)),
                            label: const Text('Pilih Foto dari Galeri / File', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                            onPressed: () async {
                              final picker = ImagePicker();
                              final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
                              if (picked != null) {
                                final bytes = await picked.readAsBytes();
                                setDialogState(() {
                                  selectedImageBytes = bytes;
                                  selectedImageName = picked.name;
                                });
                              }
                            },
                          ),
                        ],
                        const SizedBox(height: 10),
                        const Text(
                          'Atau tempel URL Foto langsung:',
                          style: TextStyle(fontSize: 11, color: Color(0xFF6B5E55)),
                        ),
                        const SizedBox(height: 4),
                        TextField(
                          controller: imageUrlController,
                          decoration: InputDecoration(
                            hintText: 'https://res.cloudinary.com/...',
                            hintStyle: const TextStyle(fontSize: 11, color: Colors.grey),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSaving ? null : () => Navigator.pop(ctx),
              child: const Text('Batal', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2E170A),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              onPressed: isSaving ? null : () async {
                final name = nameController.text.trim();
                final price = int.tryParse(priceController.text.trim()) ?? 0;
                final stock = int.tryParse(stockController.text.trim()) ?? 0;
                final desc = descController.text.trim();
                final directUrl = imageUrlController.text.trim();

                if (name.isEmpty || price <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Nama dan harga wajib diisi!')),
                  );
                  return;
                }

                setDialogState(() => isSaving = true);

                Map<String, dynamic> result;
                if (isEdit) {
                  result = await ApiService.updateProduct(
                    id: product.id,
                    categoryId: selectedCatId,
                    name: name,
                    description: desc,
                    price: price,
                    stock: stock,
                    imageBytes: selectedImageBytes,
                    imageName: selectedImageName,
                    imageUrl: directUrl.isNotEmpty ? directUrl : null,
                  );
                } else {
                  result = await ApiService.createProduct(
                    categoryId: selectedCatId,
                    name: name,
                    description: desc,
                    price: price,
                    stock: stock,
                    imageBytes: selectedImageBytes,
                    imageName: selectedImageName,
                    imageUrl: directUrl.isNotEmpty ? directUrl : null,
                  );
                }

                if (!mounted) return;
                Navigator.of(context, rootNavigator: true).pop();
                setState(() => _isLoading = true);

                if (result['success'] == true) {
                  final isCloud = result['imageUrl'] != null && result['imageUrl'].toString().contains('cloudinary.com');
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: const Color(0xFF19251E),
                      content: Row(
                        children: [
                          const Icon(Icons.check_circle_outline, color: Color(0xFF81C784)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              isCloud
                                  ? 'Varian "$name" berhasil diunggah ke Cloudinary! ☁️'
                                  : 'Varian "$name" berhasil disimpan!',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: Colors.red.shade800,
                      content: Text(result['message'] ?? 'Gagal menyimpan varian'),
                    ),
                  );
                }

                await _loadData();
              },
              child: isSaving
                  ? const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        ),
                        SizedBox(width: 8),
                        Text('Menyimpan ke Cloudinary...'),
                      ],
                    )
                  : Text(isEdit ? 'Simpan Perubahan' : 'Tambah Donat'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteProduct(ProductModel product) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFFAF7F2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red),
            SizedBox(width: 8),
            Text('Hapus Varian Donat?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
        content: Text('Apakah Anda yakin ingin menghapus "${product.name}" dari menu toko?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () async {
              Navigator.pop(ctx);
              setState(() => _isLoading = true);
              final res = await ApiService.deleteProduct(product.id);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(res['message'] ?? 'Produk dihapus')),
                );
              }
              await _loadData();
            },
            child: const Text('Ya, Hapus'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF7F4EF),

      // SIDEBAR DRAWER ELEGAN (PERSIS SEPERTI REFERENSI TEMA MATCHÉ VERSI DONAT BAHAGIA)
      drawer: _buildMatcheStyleDrawer(),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F4EF),
        elevation: 0,
        foregroundColor: const Color(0xFF2E170A),
        leading: IconButton(
          icon: const Icon(Icons.grid_view_rounded, size: 24, color: Color(0xFF2E170A)),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        actions: [
          // Tombol Refresh
          IconButton(
            tooltip: 'Refresh Data',
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFF2E170A), size: 22),
            onPressed: _loadData,
          ),
          // Tombol + Tambah
          Padding(
            padding: const EdgeInsets.only(right: 14.0, top: 8.0, bottom: 8.0),
            child: ElevatedButton.icon(
              onPressed: () => _showProductFormDialog(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1F1108), // Dark espresso khas tema referensi
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              icon: const Icon(Icons.add, size: 15),
              label: const Text('Tambah', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),

      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF2E170A)))
          : Stack(
              children: [
                _buildBodyContent(),

                // Floating Action Button di bawah (+ Tambah Produk) persis seperti referensi
                if (_currentTab == 1)
                  Positioned(
                    bottom: 20,
                    right: 20,
                    child: ElevatedButton.icon(
                      onPressed: () => _showProductFormDialog(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1F1108),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                        elevation: 4,
                        shadowColor: const Color(0x66000000),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                      ),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text(
                        'Tambah Produk',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  // WIDGET DRAWER: Persis seperti tangkapan layar MATCHÉ dalam versi Donat Bahagia
  Widget _buildMatcheStyleDrawer() {
    return Drawer(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF19251E), // Dark forest/cafe tone persis seperti screenshot referensi
          borderRadius: BorderRadius.horizontal(right: Radius.circular(24)),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),

              // Header Logo: Daun / Donat + MATCHÉ / DONAT BAHAGIA
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Row(
                  children: [
                    // Ikon Daun / Donat Minimalis
                    const Text('🍃', style: TextStyle(fontSize: 20)),
                    const SizedBox(width: 10),
                    const Text(
                      'DONAT BAHAGIA',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2.8,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 36),

              // MENU UTAMA (Persis seperti screenshot referensi):
              // 1. Dashboard
              _buildDrawerItem(
                tabIndex: 0,
                icon: Icons.grid_view_rounded,
                label: 'Dashboard',
              ),

              // 2. Produk (Active pill)
              _buildDrawerItem(
                tabIndex: 1,
                icon: Icons.inventory_2_outlined,
                label: 'Produk',
              ),

              // 3. Kategori
              _buildDrawerItem(
                tabIndex: 2,
                icon: Icons.category_outlined,
                label: 'Kategori',
              ),

              // 4. Pesanan
              _buildDrawerItem(
                tabIndex: 3,
                icon: Icons.receipt_long_outlined,
                label: 'Pesanan',
              ),

              // 5. Pengguna
              _buildDrawerItem(
                tabIndex: 4,
                icon: Icons.group_outlined,
                label: 'Pengguna',
              ),

              // 6. Lihat Tampilan Customer
              _buildDrawerActionItem(
                icon: Icons.storefront_outlined,
                label: 'Lihat Tampilan Customer',
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const HomeScreen()),
                  );
                },
              ),

              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                child: Divider(color: Colors.white12, thickness: 1),
              ),

              // 7. Profil Admin
              _buildDrawerItem(
                tabIndex: 5,
                icon: Icons.person_outline,
                label: 'Profil Admin',
              ),

              // 8. Logout (Merah soft / coral persis seperti screenshot)
              _buildDrawerActionItem(
                icon: Icons.logout_rounded,
                label: 'Logout',
                textColor: const Color(0xFFFF8A80),
                iconColor: const Color(0xFFFF8A80),
                onTap: () {
                  Navigator.pop(context);
                  _confirmLogout();
                },
              ),

              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  // Tombol item menu drawer dengan highlight pill aktif
  Widget _buildDrawerItem({
    required int tabIndex,
    required IconData icon,
    required String label,
  }) {
    final isSelected = _currentTab == tabIndex;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 3.0),
      child: InkWell(
        onTap: () {
          setState(() => _currentTab = tabIndex);
          Navigator.pop(context);
        },
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0x1FFFFFFF) : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: isSelected ? Colors.white : Colors.white70,
                size: 20,
              ),
              const SizedBox(width: 16),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.white70,
                  fontSize: 14.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Tombol aksi drawer (Lihat Customer & Logout)
  Widget _buildDrawerActionItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? textColor,
    Color? iconColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 3.0),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Icon(
                icon,
                color: iconColor ?? Colors.white70,
                size: 20,
              ),
              const SizedBox(width: 16),
              Text(
                label,
                style: TextStyle(
                  color: textColor ?? Colors.white70,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Konten Body Utama Berdasarkan Tab yang Dipilih
  Widget _buildBodyContent() {
    switch (_currentTab) {
      case 0:
        return _buildDashboardTab();
      case 1:
        return _buildProdukTab();
      case 2:
        return _buildKategoriTab();
      case 3:
        return _buildPesananTab();
      case 4:
        return _buildPenggunaTab();
      case 5:
        return _buildProfilAdminTab();
      default:
        return _buildProdukTab();
    }
  }

  // TAB 1: DAFTAR PRODUK (Persis seperti latar belakang di tangkapan layar)
  Widget _buildProdukTab() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Filter Kategori Chips
          Row(
            children: [
              const Text(
                'Kelola Kategori',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF7A6F66)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 38,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _buildFilterChip(0, 'Semua'),
                      ..._categories.map((c) => _buildFilterChip(c['id'], c['name'])),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Search Box
          TextField(
            onChanged: (val) {
              _searchQuery = val;
              _filterProducts();
            },
            decoration: InputDecoration(
              hintText: 'Cari donat...',
              prefixIcon: const Icon(Icons.search, size: 20, color: Color(0xFF7A6F66)),
              isDense: true,
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFFE5DDD3)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFFE5DDD3)),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // List Produk Donat (Kotak putih bersih persis seperti screenshot)
          if (_filteredProducts.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(40.0),
                child: Text('Tidak ada produk yang sesuai.'),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _filteredProducts.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final product = _filteredProducts[index];
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE8E0D5)),
                    boxShadow: const [
                      BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2)),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Thumbnail
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: SizedBox(
                          width: 48,
                          height: 48,
                          child: product.image != null && product.image!.isNotEmpty
                              ? Image.network(
                                  ApiService.getImageUrl(product.image),
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => Container(
                                    color: const Color(0xFFF3ECE4),
                                    child: const Icon(Icons.bakery_dining, color: Color(0xFF8B4513)),
                                  ),
                                )
                              : Container(
                                  color: const Color(0xFFF3ECE4),
                                  child: const Icon(Icons.bakery_dining, color: Color(0xFF8B4513)),
                                ),
                        ),
                      ),

                      const SizedBox(width: 12),

                      // Nama & Harga
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.name,
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 3),
                            Row(
                              children: [
                                Text(
                                  product.formattedPrice,
                                  style: const TextStyle(color: Color(0xFF2E7D32), fontWeight: FontWeight.bold, fontSize: 13),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '• Stok: ${product.stock}',
                                  style: const TextStyle(color: Color(0xFF7A6F66), fontSize: 12),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Tombol Edit (Pensil) & Delete (Sampah Merah) persis seperti screenshot
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, size: 19, color: Color(0xFF5A4D43)),
                        tooltip: 'Edit Donat',
                        onPressed: () => _showProductFormDialog(product: product),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, size: 19, color: Color(0xFFD32F2F)),
                        tooltip: 'Hapus Donat',
                        onPressed: () => _confirmDeleteProduct(product),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  // TAB 0: DASHBOARD
  Widget _buildDashboardTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Ringkasan Outlet Donat Bahagia', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 14),
          Row(
            children: [
              _buildStatCard('Total Varian', '${_allProducts.length}', const Color(0xFF2E170A)),
              const SizedBox(width: 10),
              _buildStatCard('Kategori', '${_categories.length}', const Color(0xFF8B4513)),
              const SizedBox(width: 10),
              _buildStatCard('Total Stok', '$_totalStock pcs', const Color(0xFF2E7D32)),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFEDE4D9)),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Status Outlet Donat Bahagia', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                SizedBox(height: 8),
                Text('🟢 Toko Sedang Buka & Melayani Pemesanan Online.'),
                SizedBox(height: 4),
                Text('🕒 Jam Operasional: 08.00 - 21.00 WIB.'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // TAB 2: KATEGORI
  Widget _buildKategoriTab() {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _categories.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final cat = _categories[index];
        final count = _allProducts.where((p) => p.categoryId == cat['id']).length;
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFEDE4D9)),
          ),
          child: Row(
            children: [
              const Text('🍩', style: TextStyle(fontSize: 22)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  cat['name'].toString(),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3ECE4),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text('$count Varian', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
    );
  }

  // TAB 3: PESANAN
  Widget _buildPesananTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildOrderItem('#DB-1082', 'Yus Rizal', '3 Donat • Rp 38.000', 'Diproses', Colors.orange),
        _buildOrderItem('#DB-1081', 'Siti Rahma', '6 Donat • Rp 72.000', 'Siap Diambil', Colors.blue),
        _buildOrderItem('#DB-1080', 'Budi Santoso', '12 Donat (1 Box) • Rp 135.000', 'Selesai', Colors.green),
      ],
    );
  }

  Widget _buildOrderItem(String id, String name, String detail, String status, Color statusColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEDE4D9)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$id • $name', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 3),
                Text(detail, style: const TextStyle(color: Color(0xFF7A6F66), fontSize: 12.5)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: statusColor.withAlpha(28),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              status,
              style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 11.5),
            ),
          ),
        ],
      ),
    );
  }

  // TAB 4: PENGGUNA
  Widget _buildPenggunaTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildUserTile('Admin Donat', 'admin@donatbahagia.com', 'Administrator', true),
        _buildUserTile('Yus Rizal', 'yusrizal@donatbahagia.com', 'Pelanggan', false),
      ],
    );
  }

  Widget _buildUserTile(String name, String email, String role, bool isAdmin) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEDE4D9)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: isAdmin ? const Color(0xFF19251E) : const Color(0xFF8B4513),
            foregroundColor: Colors.white,
            child: Text(name.isNotEmpty ? name[0] : 'U'),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                Text(email, style: const TextStyle(color: Color(0xFF7A6F66), fontSize: 12)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isAdmin ? const Color(0xFFE8F5E9) : const Color(0xFFFFF3E0),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              role,
              style: TextStyle(
                color: isAdmin ? const Color(0xFF2E7D32) : const Color(0xFFE65100),
                fontWeight: FontWeight.bold,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // TAB 5: PROFIL ADMIN
  Widget _buildProfilAdminTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFEDE4D9)),
        ),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 40,
              backgroundColor: Color(0xFF19251E),
              child: Text('👑', style: TextStyle(fontSize: 36)),
            ),
            const SizedBox(height: 12),
            Text(
              ApiService.currentUserName.isNotEmpty ? ApiService.currentUserName : 'Admin Donat Bahagia',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text('admin@donatbahagia.com', style: TextStyle(color: Color(0xFF7A6F66), fontSize: 13)),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ProfileScreen()),
                ).then((_) => setState(() {}));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF23160D),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              icon: const Icon(Icons.person_rounded, size: 18, color: Color(0xFFFFD54F)),
              label: const Text('Buka Tampilan Profil Lengkap', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _confirmLogout,
              style: OutlinedButton.styleFrom(
                backgroundColor: const Color(0xFFFFF2F2),
                side: const BorderSide(color: Color(0xFFF7CACA), width: 1.2),
                foregroundColor: const Color(0xFFD32F2F),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: const Text('Logout dari Akun Admin', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFEDE4D9)),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: Color(0xFF7E6F65), fontWeight: FontWeight.bold),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: color),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(int id, String label) {
    final isSelected = _selectedCategoryId == id;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Text(label, style: TextStyle(fontSize: 11, color: isSelected ? Colors.white : Colors.black87)),
        selected: isSelected,
        selectedColor: const Color(0xFF19251E),
        onSelected: (_) {
          setState(() {
            _selectedCategoryId = id;
            _filterProducts();
          });
        },
      ),
    );
  }
}
