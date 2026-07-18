import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/book.dart';
import '../providers/cart_provider.dart';
import 'cart_screen.dart';

class ProductDetailScreen extends StatelessWidget {
  final Book book;
  const ProductDetailScreen({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(book.title, overflow: TextOverflow.ellipsis),
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart_outlined),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CartScreen()),
                ),
              ),
              AnimatedBuilder(
                animation: CartProvider.of(context),
                builder: (context, _) {
                  final count = CartProvider.of(context).totalCount;
                  if (count == 0) return const SizedBox.shrink();
                  return Positioned(
                    right: 6,
                    top: 6,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '$count',
                        style: const TextStyle(
                            fontSize: 9, color: Colors.white),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Book cover image
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: 260,
              width: double.infinity,
              child: Image.network(
                book.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (ctx, err, stack) => Container(
                  color: AppColors.navyLight,
                  child: const Center(
                    child: Icon(Icons.menu_book,
                        size: 80, color: AppColors.orange),
                  ),
                ),
                loadingBuilder: (_, child, progress) {
                  if (progress == null) return child;
                  return Container(
                    color: AppColors.navyLight,
                    child: const Center(
                      child: CircularProgressIndicator(
                          color: AppColors.orange, strokeWidth: 2),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            book.title,
            style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(book.author,
              style:
                  const TextStyle(fontSize: 14, color: AppColors.textMuted)),
          const SizedBox(height: 12),
          Text(
            '₹${book.price.toStringAsFixed(0)}',
            style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.amber),
          ),
          Text(
            'Delivery in ${book.deliveryEstimateDays} days',
            style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              CartProvider.of(context).addBook(book);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: AppColors.cardDark,
                  behavior: SnackBarBehavior.floating,
                  duration: const Duration(seconds: 2),
                  content: Row(
                    children: [
                      const Icon(Icons.check_circle,
                          color: AppColors.orange, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '"${book.title}" added to cart',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 13),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
            icon: const Icon(Icons.add_shopping_cart, size: 18),
            label: const Text('Add to Cart'),
          ),
        ],
      ),
    );
  }
}
