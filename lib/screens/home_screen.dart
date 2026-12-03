import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';
import 'product_detail_screen.dart';
import 'admin_screen.dart';
import 'login_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<ProductModel> _allProducts = [];
  List<ProductModel> _filteredProducts = [];
  List<dynamic> _categories = [];
  int _selectedCategoryId = 0;
  String _searchQuery = '';
  bool _isLoading = true;

  // 0: Beranda (Katalog), 1: Keranjang, 2: Pesanan, 3: Profil
  int _currentBottomNavIndex = 0;

  final List _cart = [];

  double get _cartTotal {
    double total = 0;
    for (var item in _cart) {
      ProductModel p = item['product'];
      total += p.realPrice * item['qty'];
    }
    return total;
  }

  String _formatCurrency(double amount) {
    final val = amount.toStringAsFixed(0);
    return 'Rp ${val.replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final products = await ApiService.getProducts();
    final categories = await ApiService.getCategories();

    // Pastikan tidak ada produk duplikat (satu foto satu produk)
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

  void _addToCart(ProductModel product, int qty) {
    setState(() {
      final index = _cart.indexWhere((item) => item['product'].id == product.id);
      if (index >= 0) {
        _cart[index]['qty'] += qty;
      } else {
        _cart.add({'product': product, 'qty': qty});
      }
    });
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
            Text('Konfirmasi Keluar', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: Color(0xFF2E170A))),
          ],
        ),
        content: Text(
          'Apakah Anda yakin ingin keluar dari akun ${ApiService.currentUserName.isNotEmpty ? ApiService.currentUserName : "Donat Bahagia"} dan kembali ke halaman login?',
          style: const TextStyle(fontSize: 14),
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
                const SnackBar(content: Text('Berhasil logout! Silakan login kembali.')),
              );
            },
            child: const Text('Ya, Logout'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      // Drawer Sidebar Elegan Tematik MATCHÉ Donat Bahagia
      drawer: Drawer(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Container(
          decoration: const BoxDecoration(
            color: Color(0xFF142F22), // Dark forest green MATCHÉ style
            borderRadius: BorderRadius.horizontal(right: Radius.circular(26)),
          ),
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                // Header Logo
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Row(
                    children: [
                      const Icon(Icons.spa_rounded, color: Colors.white, size: 22),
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
                const SizedBox(height: 24),

                // Kartu Profil Mini Pengguna
                InkWell(
                  onTap: () {
                    Navigator.pop(context);
                    setState(() => _currentBottomNavIndex = 3);
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF224332),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            color: Color(0xFFFFD54F),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              (ApiService.currentUserName.isNotEmpty ? ApiService.currentUserName[0] : 'D').toUpperCase(),
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF23160D)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ApiService.currentUserName.isNotEmpty ? ApiService.currentUserName : 'Sahabat Donat Bahagia',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                ApiService.isAdmin ? '👑 Administrator Outlet' : '✨ Member Dobah Club',
                                style: const TextStyle(color: Color(0xFFFFD54F), fontSize: 11, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded, color: Colors.white54, size: 20),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Menu Navigasi
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 3.0),
                  child: InkWell(
                    onTap: () {
                      Navigator.pop(context);
                      setState(() => _currentBottomNavIndex = 0);
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: _currentBottomNavIndex == 0 ? const Color(0xFF284835) : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.storefront_outlined, color: _currentBottomNavIndex == 0 ? Colors.white : const Color(0xFFB0C4B8), size: 20),
                          const SizedBox(width: 16),
                          Text(
                            'Katalog Donat',
                            style: TextStyle(
                              color: _currentBottomNavIndex == 0 ? Colors.white : const Color(0xFFD6E4DC),
                              fontSize: 14.5,
                              fontWeight: _currentBottomNavIndex == 0 ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 3.0),
                  child: InkWell(
                    onTap: () {
                      Navigator.pop(context);
                      setState(() => _currentBottomNavIndex = 1);
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: _currentBottomNavIndex == 1 ? const Color(0xFF284835) : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.shopping_bag_outlined, color: _currentBottomNavIndex == 1 ? Colors.white : const Color(0xFFB0C4B8), size: 20),
                          const SizedBox(width: 16),
                          Text(
                            'Keranjang Belanja',
                            style: TextStyle(
                              color: _currentBottomNavIndex == 1 ? Colors.white : const Color(0xFFD6E4DC),
                              fontSize: 14.5,
                              fontWeight: _currentBottomNavIndex == 1 ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                          const Spacer(),
                          if (_cart.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFB71C1C),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${_cart.length}',
                                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 3.0),
                  child: InkWell(
                    onTap: () {
                      Navigator.pop(context);
                      setState(() => _currentBottomNavIndex = 2);
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: _currentBottomNavIndex == 2 ? const Color(0xFF284835) : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.receipt_long_outlined, color: _currentBottomNavIndex == 2 ? Colors.white : const Color(0xFFB0C4B8), size: 20),
                          const SizedBox(width: 16),
                          Text(
                            'Pesanan & Voucher',
                            style: TextStyle(
                              color: _currentBottomNavIndex == 2 ? Colors.white : const Color(0xFFD6E4DC),
                              fontSize: 14.5,
                              fontWeight: _currentBottomNavIndex == 2 ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 3.0),
                  child: InkWell(
                    onTap: () {
                      Navigator.pop(context);
                      setState(() => _currentBottomNavIndex = 3);
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: _currentBottomNavIndex == 3 ? const Color(0xFF284835) : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.person_outline_rounded, color: _currentBottomNavIndex == 3 ? Colors.white : const Color(0xFFB0C4B8), size: 20),
                          const SizedBox(width: 16),
                          Text(
                            'Profil Saya',
                            style: TextStyle(
                              color: _currentBottomNavIndex == 3 ? Colors.white : const Color(0xFFD6E4DC),
                              fontSize: 14.5,
                              fontWeight: _currentBottomNavIndex == 3 ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                if (ApiService.isAdmin)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 3.0),
                    child: InkWell(
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => const AdminScreen()),
                        );
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: const Row(
                          children: [
                            Icon(Icons.admin_panel_settings_outlined, color: Color(0xFFFFD54F), size: 20),
                            SizedBox(width: 16),
                            Text(
                              'Panel Admin',
                              style: TextStyle(color: Color(0xFFFFD54F), fontSize: 14.5, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                  child: Divider(color: Colors.white12, thickness: 1),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 3.0),
                  child: InkWell(
                    onTap: () {
                      Navigator.pop(context);
                      _confirmLogout();
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: const Row(
                        children: [
                          Icon(Icons.logout_rounded, color: Color(0xFFFF8A80), size: 20),
                          SizedBox(width: 16),
                          Text(
                            'Logout',
                            style: TextStyle(color: Color(0xFFFF8A80), fontSize: 14.5, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const Spacer(),
              ],
            ),
          ),
        ),
      ),
      appBar: _currentBottomNavIndex == 3
          ? null
          : AppBar(
              backgroundColor: const Color(0xFFFAF7F2),
              elevation: 0,
              scrolledUnderElevation: 0,
              centerTitle: false,
              iconTheme: const IconThemeData(color: Color(0xFF23160D)),
              title: _buildAppBarTitle(),
              actions: [
                if (ApiService.isAdmin)
                  Padding(
                    padding: const EdgeInsets.only(right: 14.0),
                    child: TextButton.icon(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => const AdminScreen()),
                        );
                      },
                      icon: const Icon(Icons.admin_panel_settings, color: Color(0xFF8B4513), size: 16),
                      label: const Text(
                        'Admin',
                        style: TextStyle(color: Color(0xFF8B4513), fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ),
                  ),
              ],
            ),
      bottomNavigationBar: _buildBottomNavigationBar(),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF23160D)))
          : _buildCurrentTabBody(),
    );
  }

  Widget _buildAppBarTitle() {
    if (_currentBottomNavIndex == 1) {
      return Row(
        children: [
          const Text(
            'Keranjang Belanja',
            style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w900, color: Color(0xFF23160D)),
          ),
          if (_cart.isNotEmpty) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFF23160D),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${_cart.length}',
                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ],
      );
    } else if (_currentBottomNavIndex == 2) {
      return const Text(
        'Pesanan & Voucher',
        style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w900, color: Color(0xFF23160D)),
      );
    }

    // Default: Beranda Title
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: const BoxDecoration(
            color: Color(0xFF23160D),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: Color(0xFFFAF7F2),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'DONAT BAHAGIA',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w900,
                letterSpacing: 2.2,
                color: Color(0xFF23160D),
              ),
            ),
            Text(
              'ARTISAN BAKEHOUSE & COFFEE',
              style: TextStyle(
                fontSize: 8,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
                color: Color(0xFF8B6B58),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCurrentTabBody() {
    switch (_currentBottomNavIndex) {
      case 0:
        return _buildCatalogView();
      case 1:
        return _buildCartView();
      case 2:
        return _buildOrdersView();
      case 3:
        return const ProfileScreen(showBackButton: false);
      default:
        return _buildCatalogView();
    }
  }

  Widget _buildCatalogView() {
    return Column(
      children: [
        // Search Bar Minimalis & Bersih
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFEBE5DC), width: 1.1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(5),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: TextField(
              onChanged: (val) {
                _searchQuery = val;
                _filterProducts();
              },
              style: const TextStyle(fontSize: 13.5, color: Color(0xFF23160D)),
              decoration: const InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                hintText: 'Cari varian donat favorit...',
                hintStyle: TextStyle(color: Color(0xFFA69C93), fontSize: 13),
                prefixIcon: Icon(Icons.search_rounded, color: Color(0xFF8B6B58), size: 20),
                border: InputBorder.none,
              ),
            ),
          ),
        ),

        // Kategori Donat (Sesuai Permintaan: [✓ Semua] [Special Season] [Savoury Donat] [Donat Klasik])
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildCategoryChip(0, 'Semua'),
                ..._categories.map((cat) => _buildCategoryChip(cat['id'], cat['name'])),
              ],
            ),
          ),
        ),

        // Header Menu Ringkas & Rapi
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 6, 18, 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Menu Pilihan',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF23160D),
                ),
              ),
              Text(
                '${_filteredProducts.length} varian',
                style: const TextStyle(fontSize: 12, color: Color(0xFF8C7E74), fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),

        // Grid Menu Donat Bersih & Elegan (Tidak Rame)
        Expanded(
          child: _filteredProducts.isEmpty
              ? const Center(child: Text('Produk donat tidak ditemukan.', style: TextStyle(color: Color(0xFF8C7E74))))
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.74,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                  ),
                  itemCount: _filteredProducts.length,
                  itemBuilder: (context, index) {
                    final product = _filteredProducts[index];
                    return InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ProductDetailScreen(
                              product: product,
                              onAddToCart: (qty) => _addToCart(product, qty),
                            ),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFFEBE5DC), width: 1.1),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(6),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Foto Donat dengan Wadah Bersih
                            Expanded(
                              child: Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: const BorderRadius.vertical(top: Radius.circular(17)),
                                    child: Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(12),
                                      color: const Color(0xFFFAF7F2),
                                      child: product.image != null && product.image!.isNotEmpty
                                          ? Image.network(
                                              ApiService.getImageUrl(product.image),
                                              width: double.infinity,
                                              fit: BoxFit.contain,
                                              errorBuilder: (context, error, stackTrace) => const Center(
                                                child: Icon(Icons.bakery_dining_rounded, size: 48, color: Color(0xFFD4A373)),
                                              ),
                                            )
                                          : const Center(
                                              child: Icon(Icons.bakery_dining_rounded, size: 48, color: Color(0xFFD4A373)),
                                            ),
                                    ),
                                  ),
                                  // Subtle Category Tag
                                  Positioned(
                                    left: 8,
                                    top: 8,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withAlpha(230),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        product.categoryName,
                                        style: const TextStyle(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF5A4D45),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Info Nama, Harga & Tombol Tambah Minimalis
                            Padding(
                              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13.5,
                                      color: Color(0xFF23160D),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        product.formattedPrice,
                                        style: const TextStyle(
                                          color: Color(0xFF804117),
                                          fontWeight: FontWeight.w900,
                                          fontSize: 13.5,
                                        ),
                                      ),
                                      // Minimalist Circle Add Button
                                      InkWell(
                                        onTap: () {
                                          _addToCart(product, 1);
                                          ScaffoldMessenger.of(context).hideCurrentSnackBar();
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: Text('${product.name} dimasukkan ke keranjang'),
                                              duration: const Duration(seconds: 1),
                                              backgroundColor: const Color(0xFF23160D),
                                            ),
                                          );
                                        },
                                        borderRadius: BorderRadius.circular(16),
                                        child: Container(
                                          width: 30,
                                          height: 30,
                                          decoration: const BoxDecoration(
                                            color: Color(0xFF23160D),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(Icons.add_rounded, color: Color(0xFFFFD54F), size: 18),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildCategoryChip(int id, String label) {
    final isSelected = _selectedCategoryId == id;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedCategoryId = id;
            _filterProducts();
          });
        },
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF804117) : const Color(0xFFFFFDFB),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? const Color(0xFF804117) : const Color(0xFFDCCDC0),
              width: 1.1,
            ),
            boxShadow: isSelected
                ? const [BoxShadow(color: Color(0x33804117), blurRadius: 4, offset: Offset(0, 2))]
                : [BoxShadow(color: Colors.black.withAlpha(4), blurRadius: 3, offset: const Offset(0, 1))],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isSelected) ...[
                const Icon(Icons.check_rounded, size: 16, color: Colors.white),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected ? Colors.white : const Color(0xFF2E170A),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // TAB 1: KERANJANG BELANJA VIEW
  Widget _buildCartView() {
    if (_cart.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 90,
                height: 90,
                decoration: const BoxDecoration(
                  color: Color(0xFFF0EBE1),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Text('🍩', style: TextStyle(fontSize: 44)),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Keranjang Belanja Masih Kosong',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF23160D),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Yuk pilih donat lezat favoritmu di katalog sekarang!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13.5, color: Color(0xFF8C7E74)),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => setState(() => _currentBottomNavIndex = 0),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF23160D),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 13),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                ),
                icon: const Icon(Icons.storefront_rounded, size: 18, color: Color(0xFFFFD54F)),
                label: const Text('Mulai Belanja Donat', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        // Cart Header
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Item Pesanan (${_cart.length})',
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Color(0xFF23160D)),
              ),
              TextButton(
                onPressed: () {
                  setState(() => _cart.clear());
                },
                child: const Text('Kosongkan', style: TextStyle(color: Colors.red, fontSize: 12.5, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            itemCount: _cart.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final item = _cart[index];
              final ProductModel product = item['product'];
              final int qty = item['qty'];

              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFEBE5DC), width: 1.1),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withAlpha(5), blurRadius: 6, offset: const Offset(0, 2)),
                  ],
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: 58,
                        height: 58,
                        color: const Color(0xFFFAF7F2),
                        child: product.image != null && product.image!.isNotEmpty
                            ? Image.network(
                                ApiService.getImageUrl(product.image),
                                fit: BoxFit.cover,
                                errorBuilder: (ctx, err, stack) => const Icon(Icons.bakery_dining_rounded, color: Color(0xFF8B4513)),
                              )
                            : const Icon(Icons.bakery_dining_rounded, color: Color(0xFF8B4513)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.name,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF23160D)),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            product.formattedPrice,
                            style: const TextStyle(color: Color(0xFF8B4513), fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    // Quantity controls
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        InkWell(
                          onTap: () {
                            setState(() {
                              if (qty > 1) {
                                item['qty']--;
                              } else {
                                _cart.removeAt(index);
                              }
                            });
                          },
                          borderRadius: BorderRadius.circular(18),
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: const BoxDecoration(
                              color: Color(0xFFF5EFEB),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.remove, size: 14, color: Color(0xFF23160D)),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Text('$qty', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        ),
                        InkWell(
                          onTap: () {
                            setState(() => item['qty']++);
                          },
                          borderRadius: BorderRadius.circular(18),
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: const BoxDecoration(
                              color: Color(0xFF23160D),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.add, size: 14, color: Color(0xFFFFD54F)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        // Bottom checkout summary bar
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            boxShadow: [
              BoxShadow(color: Color(0x0C000000), blurRadius: 10, offset: Offset(0, -3)),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total Pembayaran', style: TextStyle(color: Color(0xFF7A6F66), fontSize: 13, fontWeight: FontWeight.w500)),
                  Text(
                    _formatCurrency(_cartTotal),
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Color(0xFF23160D)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        backgroundColor: const Color(0xFFFAF7F2),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        title: const Row(
                          children: [
                            Icon(Icons.check_circle_rounded, color: Color(0xFF2E7D32)),
                            SizedBox(width: 8),
                            Text('Pesanan Diterima! 🍩', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: Color(0xFF23160D))),
                          ],
                        ),
                        content: const Text(
                          'Terima kasih! Pesanan donat Anda telah dikonfirmasi dan langsung diproses oleh barista Donat Bahagia.',
                          style: TextStyle(fontSize: 13.5),
                        ),
                        actions: [
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF23160D),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: () {
                              Navigator.pop(ctx);
                              setState(() {
                                _cart.clear();
                                _currentBottomNavIndex = 2; // Pindah ke tab Pesanan
                              });
                            },
                            child: const Text('Lihat Status Pesanan'),
                          ),
                        ],
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF23160D),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  ),
                  icon: const Icon(Icons.check_circle_outline_rounded, size: 18, color: Color(0xFFFFD54F)),
                  label: const Text('Checkout Pesanan Sekarang', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // TAB 2: PESANAN & VOUCHER VIEW
  Widget _buildOrdersView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Status Pesanan Aktif
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF23160D), Color(0xFF4A2A14)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0x33FFD54F),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Center(child: Text('👨‍🍳', style: TextStyle(fontSize: 24))),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PESANAN AKTIF #DB-892',
                        style: TextStyle(color: Color(0xFFFFD54F), fontSize: 10.5, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Sedang Disiapkan di Dapur',
                        style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Estimasi siap saji: 10 - 15 Menit',
                        style: TextStyle(color: Color(0xFFD6C8BF), fontSize: 11.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Voucher & Promo Dobah Club',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF23160D)),
          ),
          const SizedBox(height: 10),
          _buildVoucherCard('🎟️ Diskon 20% Edisi Spesial', 'Gunakan saat checkout menu Special Season', 'Klaim'),
          const SizedBox(height: 10),
          _buildVoucherCard('☕ Gratis 1 Es Kopi Dobah', 'Setiap pembelian 1 lusin donat klasik', 'Pakai'),
          const SizedBox(height: 10),
          _buildVoucherCard('🛵 Gratis Ongkir Instant', 'Minimal belanja Rp 50.000', 'Aktif'),
          const SizedBox(height: 20),
          const Text(
            'Riwayat Pesanan Terakhir',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF23160D)),
          ),
          const SizedBox(height: 10),
          _buildHistoryCard('#DB-881', 'Dobah Milky Attack x2, Kopi Dobah x1', 'Rp 38.000', 'Selesai'),
          const SizedBox(height: 8),
          _buildHistoryCard('#DB-742', 'Donat Klasik Gula x6', 'Rp 45.000', 'Selesai'),
        ],
      ),
    );
  }

  Widget _buildVoucherCard(String title, String desc, String actionText) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEBE5DC), width: 1.1),
        boxShadow: [
          BoxShadow(color: Colors.black.withAlpha(4), blurRadius: 6, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3CD),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(child: Text('🎁', style: TextStyle(fontSize: 22))),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: Color(0xFF23160D))),
                const SizedBox(height: 2),
                Text(desc, style: const TextStyle(fontSize: 11, color: Color(0xFF8C7E74))),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF23160D),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              actionText,
              style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryCard(String code, String summary, String price, String status) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEBE5DC)),
      ),
      child: Row(
        children: [
          const Icon(Icons.receipt_rounded, color: Color(0xFF8B4513), size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(code, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF23160D))),
                Text(summary, style: const TextStyle(fontSize: 11.5, color: Color(0xFF6E5D52)), maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(price, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF23160D))),
              Text(status, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32))),
            ],
          ),
        ],
      ),
    );
  }

  // BOTTOM NAVIGATION BAR MEWAH
  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        border: Border(
          top: BorderSide(color: Color(0xFFEFE8E0), width: 1.1),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildBottomNavItem(
              index: 0,
              icon: Icons.storefront_outlined,
              activeIcon: Icons.storefront_rounded,
              label: 'Beranda',
            ),
            _buildBottomNavItem(
              index: 1,
              icon: Icons.shopping_bag_outlined,
              activeIcon: Icons.shopping_bag_rounded,
              label: 'Keranjang',
              badgeCount: _cart.length,
            ),
            _buildBottomNavItem(
              index: 2,
              icon: Icons.receipt_long_outlined,
              activeIcon: Icons.receipt_long_rounded,
              label: 'Pesanan',
            ),
            _buildBottomNavItem(
              index: 3,
              icon: Icons.person_outline_rounded,
              activeIcon: Icons.person_rounded,
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
    int badgeCount = 0,
  }) {
    final isSelected = _currentBottomNavIndex == index;
    return InkWell(
      onTap: () => setState(() => _currentBottomNavIndex = index),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: isSelected
            ? const EdgeInsets.symmetric(horizontal: 16, vertical: 8)
            : const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF23160D) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  isSelected ? activeIcon : icon,
                  color: isSelected ? const Color(0xFFFFD54F) : const Color(0xFF7A6F66),
                  size: 21,
                ),
                if (badgeCount > 0)
                  Positioned(
                    right: -7,
                    top: -6,
                    child: Container(
                      padding: const EdgeInsets.all(3.5),
                      decoration: const BoxDecoration(
                        color: Color(0xFFB71C1C),
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(minWidth: 15, minHeight: 15),
                      child: Text(
                        '$badgeCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
            if (isSelected) ...[
              const SizedBox(width: 7),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12.5,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
