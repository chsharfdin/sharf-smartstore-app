import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../models/category.dart';
import '../../models/product.dart';
import '../../services/product_service.dart';
import '../../providers/cart_provider.dart';
import '../../widgets/product_card.dart';
import '../../widgets/state_widgets.dart';
import 'product_detail_screen.dart';

class ShopScreen extends StatefulWidget {
  final String? initialCategorySlug;
  final String? initialSearch;

  const ShopScreen({super.key, this.initialCategorySlug, this.initialSearch});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  List<ProductSummary> _products = [];
  List<Category> _categories = [];
  String? _selectedCategorySlug;
  String _ordering = '';
  String? _nextPageUrl;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _selectedCategorySlug = widget.initialCategorySlug;
    _searchController.text = widget.initialSearch ?? '';
    _scrollController.addListener(_onScroll);
    _loadProducts();
    _loadCategories();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      _loadMore();
    }
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await ProductService.getCategories();
      if (mounted) setState(() => _categories = categories);
    } catch (_) {}
  }

  Future<void> _loadProducts() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final result = await ProductService.getProducts(
        search: _searchController.text.trim(),
        categorySlug: _selectedCategorySlug,
        ordering: _ordering.isEmpty ? null : _ordering,
      );
      setState(() {
        _products = result.products;
        _nextPageUrl = result.nextPageUrl;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Unable to load products. Check your connection.';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_nextPageUrl == null || _isLoadingMore) return;
    setState(() => _isLoadingMore = true);
    try {
      final result = await ProductService.getProducts(pageUrl: _nextPageUrl);
      setState(() {
        _products.addAll(result.products);
        _nextPageUrl = result.nextPageUrl;
        _isLoadingMore = false;
      });
    } catch (_) {
      setState(() => _isLoadingMore = false);
    }
  }

  Future<void> _addToCart(ProductSummary product) async {
    final success = await context.read<CartProvider>().addToCart(product.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success ? '${product.name} added to cart' : 'Could not add to cart'),
        backgroundColor: success ? null : AppTheme.danger,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Filter & Sort', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  const Text('Category', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('All'),
                        selected: _selectedCategorySlug == null,
                        onSelected: (_) => setSheetState(() => _selectedCategorySlug = null),
                      ),
                      ..._categories.map((c) => ChoiceChip(
                            label: Text(c.name),
                            selected: _selectedCategorySlug == c.slug,
                            onSelected: (_) => setSheetState(() => _selectedCategorySlug = c.slug),
                          )),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text('Sort By', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Newest'),
                        selected: _ordering == '-created_at',
                        onSelected: (_) => setSheetState(() => _ordering = '-created_at'),
                      ),
                      ChoiceChip(
                        label: const Text('Price: Low to High'),
                        selected: _ordering == 'price',
                        onSelected: (_) => setSheetState(() => _ordering = 'price'),
                      ),
                      ChoiceChip(
                        label: const Text('Price: High to Low'),
                        selected: _ordering == '-price',
                        onSelected: (_) => setSheetState(() => _ordering = '-price'),
                      ),
                      ChoiceChip(
                        label: const Text('Name'),
                        selected: _ordering == 'name',
                        onSelected: (_) => setSheetState(() => _ordering = 'name'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _loadProducts();
                      },
                      child: const Text('Apply Filters'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shop'),
        actions: [
          IconButton(icon: const Icon(Icons.tune), onPressed: _showFilterSheet),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search products...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _loadProducts();
                        },
                      )
                    : null,
              ),
              onSubmitted: (_) => _loadProducts(),
            ),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const LoadingIndicator();
    if (_errorMessage != null) return ErrorRetryState(message: _errorMessage!, onRetry: _loadProducts);
    if (_products.isEmpty) {
      return const EmptyState(
        icon: Icons.search_off_rounded,
        title: 'No products found',
        subtitle: 'Try a different search term or clear your filters.',
      );
    }

    return GridView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.62,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: _products.length + (_isLoadingMore ? 2 : 0),
      itemBuilder: (context, index) {
        if (index >= _products.length) {
          return const Center(child: CircularProgressIndicator());
        }
        final product = _products[index];
        return ProductCard(
          product: product,
          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProductDetailScreen(slug: product.slug))),
          onAddToCart: () => _addToCart(product),
        );
      },
    );
  }
}
