import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../models/product.dart';
import '../../services/product_service.dart';
import '../../services/api_service.dart';
import '../../providers/cart_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/state_widgets.dart';

class ProductDetailScreen extends StatefulWidget {
  final String slug;

  const ProductDetailScreen({super.key, required this.slug});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late Future<ProductDetail> _productFuture;
  int _quantity = 1;
  bool _isWishlisted = false;
  bool _isAddingToCart = false;

  @override
  void initState() {
    super.initState();
    _productFuture = _loadProduct();
  }

  Future<ProductDetail> _loadProduct() async {
    final product = await ProductService.getProductDetail(widget.slug);
    _isWishlisted = product.isWishlisted;
    return product;
  }

  Future<void> _toggleWishlist(ProductDetail product) async {
    try {
      if (_isWishlisted) {
        await ProductService.removeFromWishlist(product.id);
      } else {
        await ProductService.addToWishlist(product.id);
      }
      setState(() => _isWishlisted = !_isWishlisted);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message), backgroundColor: AppTheme.danger));
    }
  }

  Future<void> _addToCart(ProductDetail product) async {
    setState(() => _isAddingToCart = true);
    final success = await context.read<CartProvider>().addToCart(product.id, quantity: _quantity);
    setState(() => _isAddingToCart = false);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success ? '${product.name} added to cart' : (context.read<CartProvider>().errorMessage ?? 'Could not add to cart')),
        backgroundColor: success ? AppTheme.success : AppTheme.danger,
      ),
    );
  }

  void _showReviewDialog(ProductDetail product) {
    int rating = 5;
    final titleController = TextEditingController();
    final commentController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Write a Review'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (i) {
                    return IconButton(
                      icon: Icon(i < rating ? Icons.star_rounded : Icons.star_border_rounded, color: Colors.amber),
                      onPressed: () => setDialogState(() => rating = i + 1),
                    );
                  }),
                ),
                TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Title (optional)')),
                const SizedBox(height: 8),
                TextField(
                  controller: commentController,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Your review'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                try {
                  await ProductService.addReview(product.slug, rating: rating, title: titleController.text, comment: commentController.text);
                  if (!mounted) return;
                  Navigator.pop(context);
                  setState(() => _productFuture = _loadProduct());
                } on ApiException catch (e) {
                  if (!mounted) return;
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message), backgroundColor: AppTheme.danger));
                }
              },
              child: const Text('Submit'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<ProductDetail>(
        future: _productFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingIndicator();
          }
          if (snapshot.hasError) {
            return Scaffold(
              appBar: AppBar(),
              body: ErrorRetryState(
                message: 'Unable to load this product.',
                onRetry: () => setState(() => _productFuture = _loadProduct()),
              ),
            );
          }

          final product = snapshot.data!;
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 320,
                pinned: true,
                actions: [
                  IconButton(
                    icon: Icon(_isWishlisted ? Icons.favorite : Icons.favorite_border, color: AppTheme.danger),
                    onPressed: () => _toggleWishlist(product),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: product.imageUrl.isNotEmpty
                      ? CachedNetworkImage(imageUrl: product.imageUrl, fit: BoxFit.cover)
                      : Container(color: Colors.grey.shade200, child: const Icon(Icons.image_outlined, size: 80)),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (product.category != null)
                        Text(product.category!.name.toUpperCase(),
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 12, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text(product.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          ...List.generate(5, (i) {
                            return Icon(
                              i < product.averageRating.round() ? Icons.star_rounded : Icons.star_border_rounded,
                              color: Colors.amber,
                              size: 20,
                            );
                          }),
                          const SizedBox(width: 8),
                          Text('${product.averageRating} (${product.reviewCount} reviews)',
                              style: TextStyle(color: Colors.grey.shade600)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          if (product.discountPrice != null) ...[
                            Text('\$${product.price.toStringAsFixed(2)}',
                                style: TextStyle(fontSize: 16, color: Colors.grey.shade500, decoration: TextDecoration.lineThrough)),
                            const SizedBox(width: 8),
                          ],
                          Text('\$${product.currentPrice.toStringAsFixed(2)}',
                              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppTheme.primaryDark)),
                          if (product.discountPercent > 0) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(color: AppTheme.danger, borderRadius: BorderRadius.circular(4)),
                              child: Text('-${product.discountPercent}%', style: const TextStyle(color: Colors.white, fontSize: 12)),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        product.isInStock ? '${product.stock} in stock' : 'Out of stock',
                        style: TextStyle(color: product.isInStock ? AppTheme.success : AppTheme.danger, fontWeight: FontWeight.w600),
                      ),
                      const Divider(height: 32),
                      const Text('Description', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(product.description, style: TextStyle(color: Colors.grey.shade700, height: 1.5)),
                      const Divider(height: 32),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Reviews (${product.reviewCount})', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          TextButton(onPressed: () => _showReviewDialog(product), child: const Text('Write a review')),
                        ],
                      ),
                      if (product.reviews.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text('No reviews yet. Be the first to review this product!', style: TextStyle(color: Colors.grey.shade600)),
                        )
                      else
                        ...product.reviews.map((review) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(review.userName, style: const TextStyle(fontWeight: FontWeight.w600)),
                                      const SizedBox(width: 8),
                                      ...List.generate(5, (i) => Icon(
                                            i < review.rating ? Icons.star_rounded : Icons.star_border_rounded,
                                            size: 14,
                                            color: Colors.amber,
                                          )),
                                    ],
                                  ),
                                  if (review.title.isNotEmpty)
                                    Text(review.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                                  Text(review.comment, style: TextStyle(color: Colors.grey.shade700)),
                                ],
                              ),
                            )),
                      const SizedBox(height: 80),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: FutureBuilder<ProductDetail>(
        future: _productFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const SizedBox.shrink();
          final product = snapshot.data!;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, -2))],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Container(
                    decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(8)),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove, size: 18),
                          onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null,
                        ),
                        Text('$_quantity', style: const TextStyle(fontWeight: FontWeight.bold)),
                        IconButton(
                          icon: const Icon(Icons.add, size: 18),
                          onPressed: _quantity < product.stock ? () => setState(() => _quantity++) : null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomButton(
                      label: product.isInStock ? 'Add to Cart' : 'Out of Stock',
                      isLoading: _isAddingToCart,
                      onPressed: product.isInStock ? () => _addToCart(product) : null,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
