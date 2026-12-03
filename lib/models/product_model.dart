class ProductModel {
  final int id;
  final String name;
  final double price;
  final int stock;
  final String? image;
  final int categoryId;
  final String categoryName;
  final String description;

  ProductModel({
    required this.id,
    required this.name,
    required this.price,
    required this.stock,
    this.image,
    required this.categoryId,
    required this.categoryName,
    required this.description,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      name: json['name']?.toString() ?? '',
      price: double.tryParse(json['price']?.toString() ?? '0') ?? 0.0,
      stock: json['stock'] is int ? json['stock'] : int.tryParse(json['stock']?.toString() ?? '0') ?? 0,
      image: json['image']?.toString(),
      categoryId: json['category_id'] is int ? json['category_id'] : int.tryParse(json['category_id']?.toString() ?? '0') ?? 0,
      categoryName: json['category_name']?.toString() ?? 'Umum',
      description: json['description']?.toString() ?? '',
    );
  }

  double get realPrice => price < 1000 ? price * 1000 : price;

  String get formattedPrice {
    final val = realPrice.toStringAsFixed(0);
    return 'Rp ${val.replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';
  }
}
