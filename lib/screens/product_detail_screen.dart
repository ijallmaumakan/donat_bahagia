import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';

/// Floating Popup Dialog Premium untuk melihat detail produk donat
class ProductDetailDialog extends StatefulWidget {
  final ProductModel product;
  final Function(int) onAddToCart;

  const ProductDetailDialog({
    super.key,
    required this.product,
    required this.onAddToCart,
  });

  static Future<void> show(
    BuildContext context, {
    required ProductModel product,
    required Function(int) onAddToCart,
  }) {
    return showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Detail Donat',
      barrierColor: const Color(0x99000000),
      transitionDuration: const Duration(milliseconds: 320),
      transitionBuilder: (context, anim1, anim2, child) {
        // Animasi meluncur halus & elegan dengan background blur lembut
        final curvedValue = Curves.easeOutCubic.transform(anim1.value);
        return BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: 4.0 * anim1.value,
            sigmaY: 4.0 * anim1.value,
          ),
          child: Transform.translate(
            offset: Offset(0, (1.0 - curvedValue) * 80),
            child: Transform.scale(
              scale: 0.92 + (0.08 * curvedValue),
              child: Opacity(
                opacity: anim1.value.clamp(0.0, 1.0),
                child: child,
              ),
            ),
          ),
        );
      },
      pageBuilder: (context, anim1, anim2) => ProductDetailDialog(
        product: product,
        onAddToCart: onAddToCart,
      ),
    );
  }

  @override
  State<ProductDetailDialog> createState() => _ProductDetailDialogState();
}

class _ProductDetailDialogState extends State<ProductDetailDialog> {
  int _qty = 1;
  final TextEditingController _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final totalPrice = product.realPrice * _qty;
    final formattedTotal = 'Rp ${totalPrice.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';
    final screenHeight = MediaQuery.of(context).size.height;

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 410,
          maxHeight: screenHeight * 0.88,
        ),
        child: Material(
          color: Colors.transparent,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFFAF7F2),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: const Color(0xFFE8DCCE), width: 1.2),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x55000000),
                  blurRadius: 36,
                  spreadRadius: 2,
                  offset: Offset(0, 16),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Gambar Donat Besar dengan Glassmorphism Badges
                Stack(
                  children: [
                    SizedBox(
                      height: 220,
                      width: double.infinity,
                      child: product.image != null && product.image!.isNotEmpty
                          ? Image.network(
                              ApiService.getImageUrl(product.image),
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => Container(
                                color: const Color(0xFFF3ECE4),
                                child: const Center(
                                  child: Icon(Icons.bakery_dining, size: 70, color: Color(0xFF8B4513)),
                                ),
                              ),
                            )
                          : Container(
                              color: const Color(0xFFF3ECE4),
                              child: const Center(
                                child: Icon(Icons.bakery_dining, size: 70, color: Color(0xFF8B4513)),
                              ),
                            ),
                    ),

                    // Gradasi lembut pada foto
                    Positioned.fill(
                      child: Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0x66000000), Colors.transparent, Color(0x22000000)],
                            stops: [0.0, 0.4, 1.0],
                          ),
                        ),
                      ),
                    ),

                    // Badge Kategori melayang (kiri atas)
                    Positioned(
                      top: 14,
                      left: 14,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xD92E170A),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white24, width: 1),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('🍩', style: TextStyle(fontSize: 12)),
                            const SizedBox(width: 6),
                            Text(
                              product.categoryName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Tombol Tutup (X) melayang (kanan atas)
                    Positioned(
                      top: 14,
                      right: 14,
                      child: InkWell(
                        onTap: () => Navigator.pop(context),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: const Color(0x99000000),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white38, width: 1),
                          ),
                          child: const Icon(Icons.close, color: Colors.white, size: 16),
                        ),
                      ),
                    ),
                  ],
                ),

                // 2. Konten Detail Produk
                Flexible(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Nama Donat & Status Stok
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                product.name,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF2E170A),
                                  height: 1.25,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: product.stock > 0 ? const Color(0xFFE8F5E9) : const Color(0xFFFFEBEE),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: product.stock > 0 ? const Color(0xFFA5D6A7) : const Color(0xFFFFCDD2),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CircleAvatar(
                                    radius: 3.5,
                                    backgroundColor: product.stock > 0 ? const Color(0xFF2E7D32) : Colors.red,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    product.stock > 0 ? 'Stok: ${product.stock}' : 'Habis',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: product.stock > 0 ? const Color(0xFF2E7D32) : Colors.red,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 6),

                        // Harga Satuan
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              product.formattedPrice,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF2E7D32),
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Text(
                              '/ pcs',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF8C7E74),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 14),

                        // 3 Mini Feature Pills
                        Row(
                          children: [
                            _buildFeatureBadge('🌾', 'Halal & Fresh'),
                            const SizedBox(width: 8),
                            _buildFeatureBadge('🧈', 'Topping Premium'),
                            const SizedBox(width: 8),
                            _buildFeatureBadge('✨', 'Rasa Juara'),
                          ],
                        ),

                        const SizedBox(height: 14),

                        // Box Deskripsi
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
                              const Row(
                                children: [
                                  Icon(Icons.info_outline, size: 14, color: Color(0xFF8B4513)),
                                  SizedBox(width: 5),
                                  Text(
                                    'DESKRIPSI VARIAN',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.8,
                                      color: Color(0xFF8B4513),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                product.description.isNotEmpty
                                    ? product.description
                                    : 'Donat lembut khas Donat Bahagia dengan tekstur empuk dan topping istimewa yang dibuat fresh setiap hari.',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF5A4D43),
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Input Catatan Pesanan
                        TextField(
                          controller: _noteController,
                          maxLines: 1,
                          decoration: InputDecoration(
                            hintText: 'Tambah catatan pesanan (opsional)...',
                            hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF9E8E81)),
                            prefixIcon: const Icon(Icons.edit_note, size: 18, color: Color(0xFF8B4513)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Color(0xFFE8DCCE)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Color(0xFFE8DCCE)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Color(0xFF8B4513), width: 1.5),
                            ),
                          ),
                          style: const TextStyle(fontSize: 12.5),
                        ),
                      ],
                    ),
                  ),
                ),

                // 3. Bottom Action Bar (Stepper + Tombol Beli)
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      top: BorderSide(color: Color(0xFFEDE4D9), width: 1),
                    ),
                  ),
                  child: Row(
                    children: [
                      // Stepper Qty Kapsul Elegan
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFAF7F2),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: const Color(0xFFE8DCCE)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            InkWell(
                              onTap: _qty > 1 ? () => setState(() => _qty--) : null,
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                width: 32,
                                height: 32,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: _qty > 1 ? Colors.white : Colors.transparent,
                                  shape: BoxShape.circle,
                                  boxShadow: _qty > 1
                                      ? [const BoxShadow(color: Color(0x1A000000), blurRadius: 4, offset: Offset(0, 1))]
                                      : null,
                                ),
                                child: Icon(
                                  Icons.remove,
                                  size: 15,
                                  color: _qty > 1 ? const Color(0xFF2E170A) : Colors.grey[400],
                                ),
                              ),
                            ),
                            Container(
                              constraints: const BoxConstraints(minWidth: 32),
                              alignment: Alignment.center,
                              child: Text(
                                '$_qty',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF2E170A),
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: _qty < product.stock ? () => setState(() => _qty++) : null,
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                width: 32,
                                height: 32,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: _qty < product.stock ? Colors.white : Colors.transparent,
                                  shape: BoxShape.circle,
                                  boxShadow: _qty < product.stock
                                      ? [const BoxShadow(color: Color(0x1A000000), blurRadius: 4, offset: Offset(0, 1))]
                                      : null,
                                ),
                                child: Icon(
                                  Icons.add,
                                  size: 15,
                                  color: _qty < product.stock ? const Color(0xFF2E170A) : Colors.grey[400],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 12),

                      // Tombol Beli Kapsul Mewah
                      Expanded(
                        child: ElevatedButton(
                          onPressed: product.stock > 0
                              ? () {
                                  widget.onAddToCart(_qty);
                                  Navigator.pop(context);
                                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Row(
                                        children: [
                                          const Icon(Icons.check_circle, color: Colors.white, size: 18),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text('${product.name} (x$_qty) dimasukkan ke keranjang'),
                                          ),
                                        ],
                                      ),
                                      duration: const Duration(seconds: 2),
                                      backgroundColor: const Color(0xFF2E170A),
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    ),
                                  );
                                }
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF8B4513),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            elevation: 3,
                            shadowColor: const Color(0x558B4513),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.shopping_bag_outlined, size: 17),
                              const SizedBox(width: 6),
                              Text(
                                _qty > 1 ? 'Beli • $formattedTotal' : 'Beli Sekarang',
                                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, letterSpacing: 0.2),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureBadge(String emoji, String text) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFF3ECE4),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE8DCCE), width: 0.8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 11)),
            const SizedBox(width: 4),
            Text(
              text,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF4E3D30),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Layar Detail Produk Donat Bahagia (Modern Artisan Cafe)
class ProductDetailScreen extends StatefulWidget {
  final ProductModel product;
  final Function(int) onAddToCart;

  const ProductDetailScreen({
    super.key,
    required this.product,
    required this.onAddToCart,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _qty = 1;
  final TextEditingController _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final totalPrice = product.realPrice * _qty;
    final formattedTotal = 'Rp ${totalPrice.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';

    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      body: Stack(
        children: [
          // Konten Scrollable dengan CustomScrollView & Hero Header
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // 1. SliverAppBar Modern dengan Gambar Donat & Tombol Melayang
              SliverAppBar(
                expandedHeight: 320.0,
                pinned: true,
                elevation: 0,
                backgroundColor: const Color(0xFFFAF7F2),
                leading: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xEBFFFFFF),
                      shape: BoxShape.circle,
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x22000000),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: Color(0xFF2E170A), size: 20),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
                actions: [
                  Padding(
                    padding: const EdgeInsets.only(right: 12.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xEBFFFFFF),
                        shape: BoxShape.circle,
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x22000000),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.favorite_border, color: Color(0xFF8B4513), size: 20),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Disimpan ke favorit! ❤️'),
                              duration: Duration(seconds: 1),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Lingkaran bayangan lembut di belakang foto donat
                      Container(
                        width: 240,
                        height: 240,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xB3F3ECE4),
                        ),
                      ),
                      // Gambar Donat
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32.0),
                          child: product.image != null && product.image!.isNotEmpty
                              ? Image.network(
                                  ApiService.getImageUrl(product.image),
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) => const Center(
                                    child: Icon(Icons.bakery_dining, size: 90, color: Color(0xFF8B4513)),
                                  ),
                                )
                              : const Center(
                                  child: Icon(Icons.bakery_dining, size: 90, color: Color(0xFF8B4513)),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 2. Lembaran Informasi Produk Putih Melengkung
              SliverToBoxAdapter(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x0F000000),
                        blurRadius: 16,
                        offset: Offset(0, -6),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 130),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Kategori, Stok & Rating
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF3ECE4),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: const Color(0xFFE8DCCE)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text('🍩', style: TextStyle(fontSize: 12)),
                                const SizedBox(width: 5),
                                Text(
                                  product.categoryName,
                                  style: const TextStyle(
                                    color: Color(0xFF7A451A),
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: product.stock > 0 ? const Color(0xFFE8F5E9) : const Color(0xFFFFEBEE),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: product.stock > 0 ? const Color(0xFFA5D6A7) : const Color(0xFFFFCDD2),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircleAvatar(
                                  radius: 3.5,
                                  backgroundColor: product.stock > 0 ? const Color(0xFF2E7D32) : Colors.red,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  product.stock > 0 ? 'Stok: ${product.stock}' : 'Stok Habis',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: product.stock > 0 ? const Color(0xFF2E7D32) : Colors.red,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          const Row(
                            children: [
                              Icon(Icons.star, color: Color(0xFFFFB300), size: 16),
                              SizedBox(width: 3),
                              Text(
                                '4.9',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      // Nama Produk
                      Text(
                        product.name,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF2E170A),
                          letterSpacing: -0.4,
                          height: 1.2,
                        ),
                      ),

                      const SizedBox(height: 8),

                      // Harga Produk
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            product.formattedPrice,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF2E7D32),
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            '/ pcs',
                            style: TextStyle(
                              fontSize: 14,
                              color: Color(0xFF8C7E74),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),
                      const Divider(height: 1, color: Color(0xFFF0EBE3)),
                      const SizedBox(height: 20),

                      // 3 Badge Keunggulan Donat
                      Row(
                        children: [
                          _buildDetailHighlight(Icons.verified_rounded, const Color(0xFF2E7D32), '100% Halal', 'Higienis teruji'),
                          const SizedBox(width: 8),
                          _buildDetailHighlight(Icons.bakery_dining_rounded, const Color(0xFF8B4513), 'Butter Impor', 'Lembut & lumer'),
                          const SizedBox(width: 8),
                          _buildDetailHighlight(Icons.schedule_rounded, const Color(0xFFE65100), 'Fresh Daily', 'Dibuat tiap pagi'),
                        ],
                      ),

                      const SizedBox(height: 22),

                      // Deskripsi Produk
                      const Row(
                        children: [
                          Icon(Icons.notes_outlined, size: 16, color: Color(0xFF8B4513)),
                          SizedBox(width: 6),
                          Text(
                            'DESKRIPSI PRODUK',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                              color: Color(0xFF8B4513),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFAF7F2),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFEDE4D9)),
                        ),
                        child: Text(
                          product.description.isNotEmpty
                              ? product.description
                              : 'Donat lembut khas Donat Bahagia dibuat dengan adonan istimewa dan topping melimpah yang lumer di mulut.',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF4A3F35),
                            height: 1.6,
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Tips Hangat Donat Bahagia
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF9E6),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFFFE082)),
                        ),
                        child: const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('💡', style: TextStyle(fontSize: 14)),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Tips Dobah: Hangatkan di microwave selama 10-15 detik untuk sensasi lelehan topping krim yang super nikmat!',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: Color(0xFF7A5800),
                                  height: 1.45,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Catatan Pesanan (Opsional)
                      TextField(
                        controller: _noteController,
                        maxLines: 1,
                        decoration: InputDecoration(
                          hintText: 'Tambah catatan pesanan (cth: ekstra kantong, gula dipisah)...',
                          hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF9E8E81)),
                          prefixIcon: const Icon(Icons.edit_note, size: 20, color: Color(0xFF8B4513)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          filled: true,
                          fillColor: const Color(0xFFFAF7F2),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: Color(0xFFEDE4D9)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: Color(0xFFEDE4D9)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: Color(0xFF8B4513), width: 1.5),
                          ),
                        ),
                        style: const TextStyle(fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // 3. Sticky Bottom Action Bar
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x18000000),
                    blurRadius: 16,
                    offset: Offset(0, -4),
                  ),
                ],
                border: Border(
                  top: BorderSide(color: Color(0xFFEDE4D9), width: 1),
                ),
              ),
              child: Row(
                children: [
                  // Stepper Kapsul
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFAF7F2),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: const Color(0xFFE8DCCE)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        InkWell(
                          onTap: _qty > 1 ? () => setState(() => _qty--) : null,
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            width: 34,
                            height: 34,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: _qty > 1 ? Colors.white : Colors.transparent,
                              shape: BoxShape.circle,
                              boxShadow: _qty > 1
                                  ? [const BoxShadow(color: Color(0x1A000000), blurRadius: 4, offset: Offset(0, 1))]
                                  : null,
                            ),
                            child: Icon(
                              Icons.remove,
                              size: 16,
                              color: _qty > 1 ? const Color(0xFF2E170A) : Colors.grey[400],
                            ),
                          ),
                        ),
                        Container(
                          constraints: const BoxConstraints(minWidth: 36),
                          alignment: Alignment.center,
                          child: Text(
                            '$_qty',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2E170A),
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: _qty < product.stock ? () => setState(() => _qty++) : null,
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            width: 34,
                            height: 34,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: _qty < product.stock ? Colors.white : Colors.transparent,
                              shape: BoxShape.circle,
                              boxShadow: _qty < product.stock
                                  ? [const BoxShadow(color: Color(0x1A000000), blurRadius: 4, offset: Offset(0, 1))]
                                  : null,
                            ),
                            child: Icon(
                              Icons.add,
                              size: 16,
                              color: _qty < product.stock ? const Color(0xFF2E170A) : Colors.grey[400],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 14),

                  // Tombol Tambah ke Keranjang
                  Expanded(
                    child: ElevatedButton(
                      onPressed: product.stock > 0
                          ? () {
                              widget.onAddToCart(_qty);
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).hideCurrentSnackBar();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Row(
                                    children: [
                                      const Icon(Icons.check_circle, color: Colors.white, size: 18),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text('${product.name} (x$_qty) dimasukkan ke keranjang'),
                                      ),
                                    ],
                                  ),
                                  duration: const Duration(seconds: 2),
                                  backgroundColor: const Color(0xFF2E170A),
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                              );
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF8B4513),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        elevation: 3,
                        shadowColor: const Color(0x558B4513),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.shopping_bag_outlined, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            _qty > 1 ? 'Tambah • $formattedTotal' : 'Tambah ke Keranjang',
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 0.2),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailHighlight(IconData icon, Color iconColor, String title, String subtitle) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFFAF7F2),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFEDE4D9)),
        ),
        child: Column(
          children: [
            Icon(icon, size: 22, color: iconColor),
            const SizedBox(height: 5),
            Text(
              title,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2E170A),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 9.5,
                color: Color(0xFF8C7E74),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
