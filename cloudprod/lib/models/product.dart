
class Product {
  final int id;
  final String title;
  final double price;
  final String description;
  final String category;
  final String imageUrl;
  final double rating;
  final int reviewCount;

  const Product({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.category,
    required this.imageUrl,
    required this.rating,
    required this.reviewCount,
  });

  // Convert JSON data into a Product object
  factory Product.fromJson(Map<String, dynamic> json) {
    final ratingData = json['rating'];

    final ratingMap = ratingData is Map
        ? Map<String, dynamic>.from(ratingData)
        : <String, dynamic>{};

    return Product(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title'] as String? ?? 'Unknown Product',
      price: (json['price'] as num? ?? 0).toDouble(),
      description:
          json['description'] as String? ?? 'No description available.',
      category: json['category'] as String? ?? 'Uncategorized',
      imageUrl: json['image'] as String? ?? '',
      rating: (ratingMap['rate'] as num? ?? 0).toDouble(),
      reviewCount: (ratingMap['count'] as num?)?.toInt() ?? 0,
    );
  }
}
