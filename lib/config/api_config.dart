/// API configuration for the Sharf-SmartStore backend.
///
/// IMPORTANT - set the correct base URL for your setup:
///   - Android emulator connecting to a server on your own computer -> http://10.0.2.2:8000
///   - iOS simulator connecting to a server on your own computer    -> http://127.0.0.1:8000
///   - Physical phone (same Wi-Fi as your computer)                 -> http://<your-computer-LAN-IP>:8000
///   - Deployed/production server                                    -> https://yourdomain.com
///
/// Run the Django server with: python manage.py runserver 0.0.0.0:8000
/// so it accepts connections from devices other than the computer itself.
class ApiConfig {
  static const String baseUrl = 'http://192.168.10.8:8000/api';

  // Auth
  static const String register = '$baseUrl/auth/register/';
  static const String login = '$baseUrl/auth/login/';
  static const String tokenRefresh = '$baseUrl/auth/token/refresh/';
  static const String profile = '$baseUrl/auth/profile/';
  static const String changePassword = '$baseUrl/auth/change-password/';
  static const String forgotPassword = '$baseUrl/auth/forgot-password/';
  static const String resetPasswordConfirm = '$baseUrl/auth/reset-password-confirm/';

  // Products
  static const String categories = '$baseUrl/categories/';
  static const String brands = '$baseUrl/brands/';
  static const String products = '$baseUrl/products/';
  static const String featuredProducts = '$baseUrl/products/featured/';
  static String productDetail(String slug) => '$baseUrl/products/$slug/';
  static String addReview(String slug) => '$baseUrl/products/$slug/reviews/';

  // Wishlist
  static const String wishlist = '$baseUrl/wishlist/';
  static String wishlistRemove(int productId) => '$baseUrl/wishlist/$productId/';

  // Cart
  static const String cart = '$baseUrl/cart/';
  static const String cartAdd = '$baseUrl/cart/add/';
  static String cartUpdate(int itemId) => '$baseUrl/cart/update/$itemId/';
  static String cartRemove(int itemId) => '$baseUrl/cart/remove/$itemId/';
  static const String cartClear = '$baseUrl/cart/clear/';

  // Orders
  static const String checkout = '$baseUrl/orders/checkout/';
  static const String orders = '$baseUrl/orders/';
  static String orderDetail(String orderNumber) => '$baseUrl/orders/$orderNumber/';
  static String orderTrack(String orderNumber) => '$baseUrl/orders/$orderNumber/track/';

  // Payments
  static String processPayment(String orderNumber) => '$baseUrl/payments/process/$orderNumber/';

  /// Media files (product images etc.) are served from the Django host root,
  /// not under /api - this strips the /api suffix to build the host root.
  static String get mediaBaseUrl => baseUrl.replaceAll('/api', '');

  /// Product image URLs from the API can be relative (e.g. /media/products/x.jpg).
  /// This turns them into a full URL the app can load.
  static String resolveImageUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    if (path.startsWith('http')) return path;
    return '$mediaBaseUrl$path';
  }
}
