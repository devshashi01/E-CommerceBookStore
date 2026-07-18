import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/order.dart';
import '../providers/cart_provider.dart';
import 'home_screen.dart';

class OrderDetailScreen extends StatefulWidget {
  final Order order;
  const OrderDetailScreen({super.key, required this.order});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  bool _cancelling = false;

  void _confirmCancel(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardDark,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text('Cancel Order',
            style: TextStyle(color: Colors.white, fontSize: 17)),
        content: const Text(
          'Are you sure you want to cancel this order?\nRefund will be credited within 1 business day.',
          style: TextStyle(color: AppColors.textMuted, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('No, Keep it',
                style: TextStyle(color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _cancelOrder(context);
            },
            child: const Text('Yes, Cancel',
                style: TextStyle(
                    color: Colors.redAccent, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Future<void> _cancelOrder(BuildContext context) async {
    setState(() => _cancelling = true);
    // Capture refs before async gap
    final cart = CartProvider.of(context);
    final messenger = ScaffoldMessenger.of(context);
    // Simulate a short processing delay
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    final success = cart.cancelOrder(widget.order.orderId);
    setState(() => _cancelling = false);
    if (success) {
      messenger.showSnackBar(
        SnackBar(
          backgroundColor: AppColors.cardDark,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
          content: Row(
            children: const [
              Icon(Icons.check_circle_outline,
                  color: AppColors.blue, size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Order cancelled. Refund will be credited within 1 business day.',
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = CartProvider.of(context);
    return AnimatedBuilder(
      animation: cart,
      builder: (context, _) {
        final order = widget.order;
        final statusInfo = _statusInfo(order.status);
        return Scaffold(
          appBar: AppBar(
            title: const Text('Order Details'),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.canPop(context)
                  ? Navigator.pop(context)
                  : Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const HomeScreen()),
                      (route) => false,
                    ),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // ── Order header card ────────────────────────────────────────
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardDark,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Order ID',
                            style: TextStyle(
                                color: AppColors.textMuted, fontSize: 12)),
                        _statusBadge(statusInfo),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '#${order.orderId}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.access_time,
                            size: 13, color: AppColors.textMuted),
                        const SizedBox(width: 4),
                        Text(_formatDate(order.placedAt),
                            style: const TextStyle(
                                color: AppColors.textMuted, fontSize: 12)),
                      ],
                    ),
                    // Cancelled timestamp
                    if (order.cancelledAt != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.cancel_outlined,
                              size: 13, color: Colors.redAccent),
                          const SizedBox(width: 4),
                          Text(
                            'Cancelled on ${_formatDate(order.cancelledAt!)}',
                            style: const TextStyle(
                                color: Colors.redAccent, fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ── Refund banner (if cancelled) ─────────────────────────────
              if (order.status == OrderStatus.cancelled) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0D2133),
                    borderRadius: BorderRadius.circular(10),
                    border:
                        Border.all(color: AppColors.blue.withValues(alpha: 0.5)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.currency_rupee,
                          color: AppColors.blue, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Refund Initiated',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13)),
                            const SizedBox(height: 4),
                            Text(
                              '₹${order.total.toStringAsFixed(0)} will be credited to your original payment method within 1 business day.',
                              style: const TextStyle(
                                  color: AppColors.textMuted, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // ── Delivery address ─────────────────────────────────────────
              _sectionLabel('Delivery Address'),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.cardDark,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.location_on_outlined,
                        color: AppColors.orange, size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(order.deliveryAddress,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 13)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ── Estimated delivery ───────────────────────────────────────
              if (order.status == OrderStatus.confirmed) ...[
                _sectionLabel('Estimated Delivery'),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.cardDark,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.local_shipping_outlined,
                          color: AppColors.blue, size: 18),
                      const SizedBox(width: 10),
                      Text('Within ${order.estimatedDays} business days',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 13)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // ── Items ordered ────────────────────────────────────────────
              _sectionLabel('Items Ordered'),
              ...order.items.map((item) => _orderItemTile(item)),
              const SizedBox(height: 16),

              // ── Price breakdown ──────────────────────────────────────────
              _sectionLabel('Price Breakdown'),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.cardDark,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    ...order.items.map(
                      (item) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${item.book.title} × ${item.quantity}',
                                style: const TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 12),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text(
                              '₹${(item.book.price * item.quantity).toStringAsFixed(0)}',
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Divider(color: AppColors.textMuted, height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Paid',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14),
                        ),
                        Text(
                          '₹${order.total.toStringAsFixed(0)}',
                          style: const TextStyle(
                              color: AppColors.amber,
                              fontWeight: FontWeight.bold,
                              fontSize: 16),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // ── Cancel order button ───────────────────────────────────────
              if (order.canCancel) ...[
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.redAccent),
                      foregroundColor: Colors.redAccent,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                    icon: _cancelling
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                                color: Colors.redAccent, strokeWidth: 2),
                          )
                        : const Icon(Icons.cancel_outlined),
                    label: Text(_cancelling
                        ? 'Cancelling...'
                        : 'Cancel Order'),
                    onPressed:
                        _cancelling ? null : () => _confirmCancel(context),
                  ),
                ),
                const SizedBox(height: 8),
                const Center(
                  child: Text(
                    'You can cancel this order within 48 hours of placing',
                    style:
                        TextStyle(color: AppColors.textMuted, fontSize: 11),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // ── Continue shopping ────────────────────────────────────────
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const HomeScreen()),
                    (route) => false,
                  ),
                  child: const Text('Continue Shopping'),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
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

  Widget _statusBadge(({String label, Color bg, Color fg}) info) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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

  Widget _sectionLabel(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text,
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 14)),
      );

  Widget _orderItemTile(OrderItem item) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.cardDark,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                width: 52,
                height: 68,
                child: Image.network(
                  item.book.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (ctx, e, s) => Container(
                    color: AppColors.navyLight,
                    child: const Icon(Icons.menu_book,
                        color: AppColors.orange, size: 24),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.book.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                          fontSize: 13)),
                  Text(item.book.author,
                      style: const TextStyle(
                          color: AppColors.textMuted, fontSize: 11)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text('₹${item.book.price.toStringAsFixed(0)}',
                          style: const TextStyle(
                              color: AppColors.amber,
                              fontWeight: FontWeight.bold,
                              fontSize: 12)),
                      const SizedBox(width: 8),
                      Text('Qty: ${item.quantity}',
                          style: const TextStyle(
                              color: AppColors.textMuted, fontSize: 11)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  String _formatDate(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final m = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour < 12 ? 'AM' : 'PM';
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}, $h:$m $ampm';
  }
}
