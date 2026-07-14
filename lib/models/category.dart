import '../config/api_config.dart';

class Category {
  final int id;
  final String name;
  final String slug;
  final String description;
  final String? image;
  final int productCount;

  Category({
    required this.id,
    required this.name,
    required this.slug,
    required this.description,
    this.image,
    required this.productCount,
  });

  String get imageUrl => ApiConfig.resolveImageUrl(image);

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'],
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      description: json['description'] ?? '',
      image: json['image'],
      productCount: json['product_count'] ?? 0,
    );
  }
}

class Brand {
  final int id;
  final String name;
  final String slug;
  final String? logo;

  Brand({required this.id, required this.name, required this.slug, this.logo});

  String get logoUrl => ApiConfig.resolveImageUrl(logo);

  factory Brand.fromJson(Map<String, dynamic> json) {
    return Brand(
      id: json['id'],
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      logo: json['logo'],
    );
  }
}
