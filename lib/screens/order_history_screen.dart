import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/order.dart';
import '../providers/cart_provider.dart';
import 'order_detail_screen.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = CartProvider.of(context);
    return AnimatedBuilder(
      animation: cart,
      builder: (context, _) {
        final orders = cart.orderHistory;
        return Scaffold(
          appBar: AppBar(title: const Text('My Orders')),
          body: orders.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.receipt_long_outlined,
                          size: 72,
                          color: AppColors.textMuted.withValues(alpha: 0.4)),
                      const SizedBox(height: 16),
                      const Text('No orders yet',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      const Text('Your placed orders will appear here',
                          style: TextStyle(
                              color: AppColors.textMuted, fontSize: 13)),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: orders.length,
                  separatorBuilder: (ctx, i) => const SizedBox(height: 12),
                  itemBuilder: (ctx, i) => _orderCard(ctx, orders[i]),
                ),
        );
      },
    );
  }

  Widget _orderCard(BuildContext context, Order order) {
    final statusInfo = _statusInfo(order.status);
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => OrderDetailScreen(order: order)),
      ),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.cardDark,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row — order ID + status chip
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order #${order.orderId.substring(order.orderId.length > 6 ? order.orderId.length - 6 : 0)}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _formatDate(order.placedAt),
                      style: const TextStyle(
                          color: AppColors.textMuted, fontSize: 11),
                    ),
                  ],
                ),
                _statusBadge(statusInfo),
              ],
            ),
            const SizedBox(height: 12),

            // Book cover strip
            SizedBox(
              height: 56,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: order.items.length,
                separatorBuilder: (ctx, i) => const SizedBox(width: 6),
                itemBuilder: (ctx, i) {
                  final item = order.items[i];
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: SizedBox(
                      width: 40,
                      child: Image.network(
                        item.book.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (c, e, s) => Container(
                          color: AppColors.navyLight,
                          child: const Icon(Icons.menu_book,
                              color: AppColors.orange, size: 18),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),

            // Footer row — item count + total + chevron
            Row(
              children: [
                Text(
                  '${order.items.length} item${order.items.length == 1 ? '' : 's'}',
                  style: const TextStyle(
                      color: AppColors.textMuted, fontSize: 12),
                ),
                const Spacer(),
                Text(
                  '₹${order.total.toStringAsFixed(0)}',
                  style: const TextStyle(
                      color: AppColors.amber,
                      fontWeight: FontWeight.bold,
                      fontSize: 14),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.chevron_right,
                    color: AppColors.textMuted, size: 18),
              ],
            ),

            // Cancelled: refund info
            if (order.status == OrderStatus.cancelled) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A2E40),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                      color: AppColors.blue.withValues(alpha: 0.4)),
                ),
                child: Row(
                  children: const [
                    Icon(Icons.currency_rupee,
                        color: AppColors.blue, size: 15),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Refund will be credited within 1 business day',
                        style: TextStyle(
                            color: AppColors.blue,
                            fontSize: 11,
                            fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  ({String label, Color bg, Color fg}) _statusInfo(OrderStatus status) {
    switch (status) {
      case OrderStatus.confirmed:
        return (
          label: 'Confirmed',
          bg: const Color(0xFF1A3A28),
          fg: const Color(0xFF4CAF50)
        );
      case OrderStatus.cancelled:
        return (
          label: 'Cancelled',
          bg: const Color(0xFF3A1A1A),
          fg: Colors.redAccent
        );
      case OrderStatus.refunded:
        return (
          label: 'Refunded',
          bg: const Color(0xFF1A2A3A),
          fg: AppColors.blue
        );
      case OrderStatus.delivered:
        return (
          label: 'Delivered',
          bg: const Color(0xFF1A2C3A),
          fg: AppColors.amber
        );
    }
  }

  Widget _statusBadge(({String label, Color bg, Color fg}) info) => Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: info.bg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(info.label,
            style: TextStyle(
                color: info.fg,
                fontSize: 11,
                fontWeight: FontWeight.w600)),
      );

  String _formatDate(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }
}
