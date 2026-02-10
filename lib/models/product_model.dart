class Product {
  final String id;
  final String name;
  final String category;
  final String weight;
  final double originalPrice;
  final double price;
  final String imageUrl;
  int quantity;

  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.weight,
    required this.originalPrice,
    required this.price,
    required this.imageUrl,
    this.quantity = 1,
  });

  int get discountPercentage {
    if (originalPrice <= price) return 0;
    return (((originalPrice - price) / originalPrice) * 100).round();
  }
}