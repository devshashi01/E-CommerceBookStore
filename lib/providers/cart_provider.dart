import 'package:flutter/material.dart';
import '../models/book.dart';
import '../models/order.dart';

/// Holds cart + order-history state for the whole app.
class CartProvider extends InheritedNotifier<CartNotifier> {
  const CartProvider({
    super.key,
    required CartNotifier notifier,
    required super.child,
  }) : super(notifier: notifier);

  static CartNotifier of(BuildContext context) {
    final provider =
        context.dependOnInheritedWidgetOfExactType<CartProvider>();
    assert(provider != null, 'No CartProvider found in widget tree');
    return provider!.notifier!;
  }
}

class CartNotifier extends ChangeNotifier {
  final List<CartItem> _items = [];

  /// Full history of every placed order (most-recent first).
  final List<Order> _orderHistory = [];

  List<CartItem> get items => List.unmodifiable(_items);
  List<Order> get orderHistory => List.unmodifiable(_orderHistory);

  int get totalCount => _items.fold(0, (sum, i) => sum + i.quantity);
  double get totalPrice =>
      _items.fold(0.0, (sum, i) => sum + i.book.price * i.quantity);

  // ── Cart mutations ─────────────────────────────────────────────────────────

  void addBook(Book book) {
    final existing = _items.indexWhere((i) => i.book.id == book.id);
    if (existing >= 0) {
      _items[existing].quantity++;
    } else {
      _items.add(CartItem(book: book));
    }
    notifyListeners();
  }

  void increment(String bookId) {
    final i = _items.indexWhere((e) => e.book.id == bookId);
    if (i >= 0) {
      _items[i].quantity++;
      notifyListeners();
    }
  }

  void decrement(String bookId) {
    final i = _items.indexWhere((e) => e.book.id == bookId);
    if (i >= 0) {
      if (_items[i].quantity > 1) {
        _items[i].quantity--;
      } else {
        _items.removeAt(i);
      }
      notifyListeners();
    }
  }

  void remove(String bookId) {
    _items.removeWhere((e) => e.book.id == bookId);
    notifyListeners();
  }

  // ── Order mutations ────────────────────────────────────────────────────────

  /// Snapshots the current cart as a new Order, adds it to history, clears cart.
  Order placeOrder({required String deliveryAddress}) {
    final orderId = DateTime.now().millisecondsSinceEpoch.toString();
    final order = Order(
      orderId: orderId,
      items: _items
          .map((ci) => OrderItem(book: ci.book, quantity: ci.quantity))
          .toList(),
      total: totalPrice,
      deliveryAddress: deliveryAddress,
      placedAt: DateTime.now(),
      status: OrderStatus.confirmed,
    );
    _orderHistory.insert(0, order); // newest first
    _items.clear();
    notifyListeners();
    return order;
  }

  /// Cancels an order (within 48 h window) and marks it for refund.
  /// Returns true if cancellation succeeded.
  bool cancelOrder(String orderId) {
    final i = _orderHistory.indexWhere((o) => o.orderId == orderId);
    if (i < 0) return false;
    final order = _orderHistory[i];
    if (!order.canCancel) return false;
    order.status = OrderStatus.cancelled;
    order.cancelledAt = DateTime.now();
    notifyListeners();
    return true;
  }
}
