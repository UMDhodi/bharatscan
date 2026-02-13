class Product {
  final String id; // This is the barcode
  final String name;
  final String category;
  final double basePrice;
  final double finalPrice;
  final double gstPercent;
  final int stock;
  final int quantity;
  final String imageUrl;

  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.basePrice,
    required this.finalPrice,
    required this.gstPercent,
    required this.stock,
    this.quantity = 1,
    this.imageUrl = '',
  });

  factory Product.fromFirestore(Map<String, dynamic> data) {
    return Product(
      // Mapping exactly to Firestore field names
      id: data['barcode'] ?? '',
      name: data['name'] ?? 'Unknown Item',
      category: data['category'] ?? 'General',
      basePrice: (data['base_price'] ?? 0).toDouble(),
      finalPrice: (data['final_price'] ?? 0).toDouble(),
      gstPercent: (data['gst_percent'] ?? 0).toDouble(),
      stock: data['stock'] ?? 0,
    );
  }
}