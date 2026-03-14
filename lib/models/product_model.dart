class ProductModel {
  final String id;
  final String name;
  final String brand;
  final String category;
  final double price;
  final double? originalPrice;
  final String description;
  final List<String> images;
  final List<String> sizes;
  final List<String> colors;
  final double rating;
  final int reviewCount;
  final bool isNew;
  final bool isFeatured;

  ProductModel({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.price,
    this.originalPrice,
    required this.description,
    required this.images,
    required this.sizes,
    required this.colors,
    this.rating = 4.5,
    this.reviewCount = 0,
    this.isNew = false,
    this.isFeatured = false,
  });

  bool get isOnSale => originalPrice != null && originalPrice! > price;

  double get discountPercent =>
      isOnSale ? ((originalPrice! - price) / originalPrice! * 100) : 0;

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'],
      name: json['name'],
      brand: json['brand'],
      category: json['category'],
      price: (json['price'] as num).toDouble(),
      originalPrice: json['originalPrice'] != null
          ? (json['originalPrice'] as num).toDouble()
          : null,
      description: json['description'],
      images: List<String>.from(json['images']),
      sizes: List<String>.from(json['sizes']),
      colors: List<String>.from(json['colors']),
      rating: (json['rating'] as num?)?.toDouble() ?? 4.5,
      reviewCount: json['reviewCount'] ?? 0,
      isNew: json['isNew'] ?? false,
      isFeatured: json['isFeatured'] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'brand': brand,
    'category': category,
    'price': price,
    'originalPrice': originalPrice,
    'description': description,
    'images': images,
    'sizes': sizes,
    'colors': colors,
    'rating': rating,
    'reviewCount': reviewCount,
    'isNew': isNew,
    'isFeatured': isFeatured,
  };
}
