import 'book.dart';

enum OrderStatus { confirmed, cancelled, refunded, delivered }

class OrderItem {
  final Book book;
  final int quantity;
  OrderItem({required this.book, required this.quantity});
}

class Order {
  final String orderId;
  final List<OrderItem> items;
  final double total;
  final String deliveryAddress;
  final DateTime placedAt;
  OrderStatus status;
  DateTime? cancelledAt;

  Order({
    required this.orderId,
    required this.items,
    required this.total,
    required this.deliveryAddress,
    required this.placedAt,
    this.status = OrderStatus.confirmed,
    this.cancelledAt,
  });

  int get estimatedDays => items.fold(
      0, (m, i) => i.book.deliveryEstimateDays > m ? i.book.deliveryEstimateDays : m);

  /// Can cancel within 48 hours of placing if not already cancelled/refunded.
  bool get canCancel =>
      (status == OrderStatus.confirmed || status == OrderStatus.delivered) &&
      DateTime.now().difference(placedAt).inHours < 48;
}
