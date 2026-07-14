import '../config/api_config.dart';
import '../models/category.dart';
import '../models/product.dart';
import 'api_service.dart';

class ProductListResult {
  final List<ProductSummary> products;
  final int count;
  final String? nextPageUrl;

  ProductListResult({required this.products, required this.count, this.nextPageUrl});
}

class ProductService {
  static Future<List<Category>> getCategories() async {
    final data = await ApiService.get(ApiConfig.categories);
    final results = data is Map ? data['results'] ?? data : data;
    return (results as List<dynamic>).map((c) => Category.fromJson(c)).toList();
  }

  static Future<List<Brand>> getBrands() async {
    final data = await ApiService.get(ApiConfig.brands);
    final results = data is Map ? data['results'] ?? data : data;
    return (results as List<dynamic>).map((b) => Brand.fromJson(b)).toList();
  }

  static Future<List<ProductSummary>> getFeaturedProducts() async {
    final data = await ApiService.get(ApiConfig.featuredProducts);
    final results = data is Map ? data['results'] ?? data : data;
    return (results as List<dynamic>).map((p) => ProductSummary.fromJson(p)).toList();
  }

  /// Fetches the product catalog with optional search/filter/sort/pagination.
  static Future<ProductListResult> getProducts({
    String? search,
    String? categorySlug,
    String? brandSlug,
    double? minPrice,
    double? maxPrice,
    String? ordering,
    String? pageUrl,
  }) async {
    final uri = Uri.parse(pageUrl ?? ApiConfig.products);
    final queryParams = Map<String, String>.from(uri.queryParameters);

    if (pageUrl == null) {
      if (search != null && search.isNotEmpty) queryParams['search'] = search;
      if (categorySlug != null && categorySlug.isNotEmpty) queryParams['category__slug'] = categorySlug;
      if (brandSlug != null && brandSlug.isNotEmpty) queryParams['brand__slug'] = brandSlug;
      if (minPrice != null) queryParams['min_price'] = minPrice.toString();
      if (maxPrice != null) queryParams['max_price'] = maxPrice.toString();
      if (ordering != null && ordering.isNotEmpty) queryParams['ordering'] = ordering;
    }

    final finalUri = uri.replace(queryParameters: queryParams);
    final data = await ApiService.get(finalUri.toString());

    final results = (data['results'] as List<dynamic>? ?? []).map((p) => ProductSummary.fromJson(p)).toList();
    return ProductListResult(
      products: results,
      count: data['count'] ?? results.length,
      nextPageUrl: data['next'],
    );
  }

  static Future<ProductDetail> getProductDetail(String slug) async {
    final data = await ApiService.get(ApiConfig.productDetail(slug), auth: true);
    return ProductDetail.fromJson(data);
  }

  static Future<void> addReview(String slug, {required int rating, String title = '', required String comment}) async {
    await ApiService.post(ApiConfig.addReview(slug), auth: true, body: {
      'rating': rating,
      'title': title,
      'comment': comment,
    });
  }

  static Future<List<Map<String, dynamic>>> getWishlist() async {
    final data = await ApiService.get(ApiConfig.wishlist, auth: true);
    return (data as List<dynamic>).cast<Map<String, dynamic>>();
  }

  static Future<void> addToWishlist(int productId) async {
    await ApiService.post(ApiConfig.wishlist, auth: true, body: {'product_id': productId});
  }

  static Future<void> removeFromWishlist(int productId) async {
    await ApiService.delete(ApiConfig.wishlistRemove(productId), auth: true);
  }
}
