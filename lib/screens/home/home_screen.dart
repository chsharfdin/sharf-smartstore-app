import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../models/category.dart';
import '../../models/product.dart';
import '../../services/product_service.dart';
import '../../services/api_service.dart';
import '../../providers/cart_provider.dart';
import '../../widgets/product_card.dart';
import '../../widgets/state_widgets.dart';
import '../products/shop_screen.dart';
import '../products/product_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<_HomeData> _homeDataFuture;

  @override
  void initState() {
    super.initState();
    _homeDataFuture = _loadHomeData();
  }

  Future<_HomeData> _loadHomeData() async {
    final categories = await ProductService.getCategories();
    final featured = await ProductService.getFeaturedProducts();
    final newArrivals = await ProductService.getProducts(ordering: '-created_at');
    return _HomeData(categories: categories, featured: featured, newArrivals: newArrivals.products);
  }

  Future<void> _refresh() async {
    setState(() => _homeDataFuture = _loadHomeData());
    await _homeDataFuture;
  }

  Future<void> _addToCart(ProductSummary product) async {
    final success = await context.read<CartProvider>().addToCart(product.id);
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${product.name} added to cart'), duration: const Duration(seconds: 1)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.read<CartProvider>().errorMessage ?? 'Could not add to cart'),
            backgroundColor: AppTheme.danger),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: RichText(
          text: const TextSpan(
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            children: [
              TextSpan(text: 'Sharf-', style: TextStyle(color: Colors.white)),
              TextSpan(text: 'SmartStore', style: TextStyle(color: AppTheme.accentGold)),
            ],
          ),
        ),
      ),
      body: FutureBuilder<_HomeData>(
        future: _homeDataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingIndicator();
          }
          if (snapshot.hasError) {
            final message = snapshot.error is ApiException
                ? (snapshot.error as ApiException).message
                : 'Unable to connect to the server. Check that the API is running and reachable.';
            return ErrorRetryState(message: message, onRetry: _refresh);
          }

          final data = snapshot.data!;
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                _buildSearchBar(context),
                if (data.categories.isNotEmpty) _buildCategorySection(data.categories),
                if (data.featured.isNotEmpty) _buildProductSection('Featured Products', data.featured),
                _buildPromoBanner(),
                if (data.newArrivals.isNotEmpty) _buildProductSection('New Arrivals', data.newArrivals),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: GestureDetector(
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ShopScreen())),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6, offset: const Offset(0, 2))],
          ),
          child: Row(
            children: [
              Icon(Icons.search, color: Colors.grey.shade500),
              const SizedBox(width: 10),
              Text('Search products...', style: TextStyle(color: Colors.grey.shade500)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategorySection(List<Category> categories) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Shop by Category'),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              return GestureDetector(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => ShopScreen(initialCategorySlug: category.slug)),
                ),
                child: Container(
                  width: 80,
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: Colors.grey.shade200,
                        backgroundImage: category.imageUrl.isNotEmpty ? CachedNetworkImageProvider(category.imageUrl) : null,
                        child: category.imageUrl.isEmpty
                            ? const Icon(Icons.category_outlined, color: AppTheme.primaryDark)
                            : null,
                      ),
                      const SizedBox(height: 6),
                      Text(category.name,
                          maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildProductSection(String title, List<ProductSummary> products) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(title),
        GridView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.62,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemCount: products.length,
          itemBuilder: (context, index) {
            final product = products[index];
            return ProductCard(
              product: product,
              onTap: () =>
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProductDetailScreen(slug: product.slug))),
              onAddToCart: () => _addToCart(product),
            );
          },
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildPromoBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppTheme.primaryDark, borderRadius: BorderRadius.circular(14)),
      child: Column(
        children: const [
          Text('Free Shipping on Orders Over \$100',
              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
          SizedBox(height: 4),
          Text('Shop now and enjoy fast, reliable delivery.',
              style: TextStyle(color: Colors.white70, fontSize: 13), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    );
  }
}

class _HomeData {
  final List<Category> categories;
  final List<ProductSummary> featured;
  final List<ProductSummary> newArrivals;

  _HomeData({required this.categories, required this.featured, required this.newArrivals});
}
