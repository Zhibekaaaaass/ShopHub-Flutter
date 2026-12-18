/// Product model for https://fakestoreapi.com/products
class Product {
  const Product({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.category,
    required this.image,
    required this.rating,
    required this.ratingCount,
  });

  final int id;
  final String title;
  final double price;
  final String description;
  final String category;
  final String image;
  final double rating;
  final int ratingCount;

  /// Type-safe parsing. The server can send `price` as int (e.g. 109)
  /// or double (e.g. 109.95). `as num` accepts both, `.toDouble()` normalises.
  /// A direct `json['price'] as double` would throw a TypeError for ints.
  factory Product.fromJson(Map<String, dynamic> json) {
    final ratingJson = json['rating'] as Map<String, dynamic>?;
    return Product(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String? ?? '',
      price: (json['price'] as num).toDouble(),
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? 'other',
      image: json['image'] as String? ?? '',
      rating: (ratingJson?['rate'] as num?)?.toDouble() ?? 0,
      ratingCount: (ratingJson?['count'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'price': price,
        'description': description,
        'category': category,
        'image': image,
        'rating': {'rate': rating, 'count': ratingCount},
      };
}
