import '../config/api_config.dart';
import 'category.dart';

class Review {
  final int id;
  final int user;
  final String userName;
  final int rating;
  final String title;
  final String comment;
  final String createdAt;

  Review({
    required this.id,
    required this.user,
    required this.userName,
    required this.rating,
    required this.title,
    required this.comment,
    required this.createdAt,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'] ?? 0,
      user: json['user'] ?? 0,
      userName: json['user_name'] ?? 'User',
      rating: json['rating'] ?? 0,
      title: json['title'] ?? '',
      comment: json['comment'] ?? '',
      createdAt: json['created_at'] ?? '',
    );
  }
}

/// Lightweight product used in grids/lists (catalog, search results, cart items).
class ProductSummary {
  final int id;
  final String name;
  final String slug;
  final int? category;
  final String? categoryName;
  final int? brand;
  final String? brandName;
  final double price;
  final double? discountPrice;
  final double currentPrice;
  final int discountPercent;
  final int stock;
  final bool isInStock;
  final String? image;
  final bool isFeatured;
  final double averageRating;
  final int reviewCount;

  ProductSummary({
    required this.id,
    required this.name,
    required this.slug,
    this.category,
    this.categoryName,
    this.brand,
    this.brandName,
    required this.price,
    this.discountPrice,
    required this.currentPrice,
    required this.discountPercent,
    required this.stock,
    required this.isInStock,
    this.image,
    required this.isFeatured,
    required this.averageRating,
    required this.reviewCount,
  });

  String get imageUrl => ApiConfig.resolveImageUrl(image);

  factory ProductSummary.fromJson(Map<String, dynamic> json) {
    return ProductSummary(
      id: json['id'],
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      category: json['category'],
      categoryName: json['category_name'],
      brand: json['brand'],
      brandName: json['brand_name'],
      price: double.tryParse('${json['price']}') ?? 0,
      discountPrice: json['discount_price'] != null ? double.tryParse('${json['discount_price']}') : null,
      currentPrice: double.tryParse('${json['current_price']}') ?? 0,
      discountPercent: json['discount_percent'] ?? 0,
      stock: json['stock'] ?? 0,
      isInStock: json['is_in_stock'] ?? false,
      image: json['image'],
      isFeatured: json['is_featured'] ?? false,
      averageRating: double.tryParse('${json['average_rating']}') ?? 0,
      reviewCount: json['review_count'] ?? 0,
    );
  }
}

/// Full product detail used on the product detail screen.
class ProductDetail {
  final int id;
  final String name;
  final String slug;
  final Category? category;
  final Brand? brand;
  final String description;
  final String shortDescription;
  final double price;
  final double? discountPrice;
  final double currentPrice;
  final int discountPercent;
  final int stock;
  final bool isInStock;
  final String sku;
  final String? image;
  final List<String> gallery;
  final bool isFeatured;
  final double averageRating;
  final int reviewCount;
  final List<Review> reviews;
  final bool isWishlisted;

  ProductDetail({
    required this.id,
    required this.name,
    required this.slug,
    this.category,
    this.brand,
    required this.description,
    required this.shortDescription,
    required this.price,
    this.discountPrice,
    required this.currentPrice,
    required this.discountPercent,
    required this.stock,
    required this.isInStock,
    required this.sku,
    this.image,
    required this.gallery,
    required this.isFeatured,
    required this.averageRating,
    required this.reviewCount,
    required this.reviews,
    required this.isWishlisted,
  });

  String get imageUrl => ApiConfig.resolveImageUrl(image);

  factory ProductDetail.fromJson(Map<String, dynamic> json) {
    return ProductDetail(
      id: json['id'],
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      category: json['category'] != null ? Category.fromJson(json['category']) : null,
      brand: json['brand'] != null ? Brand.fromJson(json['brand']) : null,
      description: json['description'] ?? '',
      shortDescription: json['short_description'] ?? '',
      price: double.tryParse('${json['price']}') ?? 0,
      discountPrice: json['discount_price'] != null ? double.tryParse('${json['discount_price']}') : null,
      currentPrice: double.tryParse('${json['current_price']}') ?? 0,
      discountPercent: json['discount_percent'] ?? 0,
      stock: json['stock'] ?? 0,
      isInStock: json['is_in_stock'] ?? false,
      sku: json['sku'] ?? '',
      image: json['image'],
      gallery: (json['images'] as List<dynamic>? ?? [])
          .map((i) => ApiConfig.resolveImageUrl(i['image']))
          .toList()
          .cast<String>(),
      isFeatured: json['is_featured'] ?? false,
      averageRating: double.tryParse('${json['average_rating']}') ?? 0,
      reviewCount: json['review_count'] ?? 0,
      reviews: (json['reviews'] as List<dynamic>? ?? []).map((r) => Review.fromJson(r)).toList(),
      isWishlisted: json['is_wishlisted'] ?? false,
    );
  }
}
