class Book {
  final String id;
  final String title;
  final String author;
  final double price;
  final String imageUrl;
  final int deliveryEstimateDays;
  final String category;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.price,
    required this.imageUrl,
    this.deliveryEstimateDays = 5,
    this.category = 'All',
  });

  factory Book.fromJson(Map<String, dynamic> json) => Book(
        id: json['id'] as String,
        title: json['title'] as String,
        author: json['author'] as String? ?? '',
        price: (json['price'] as num).toDouble(),
        imageUrl: json['image_url'] as String? ?? '',
        deliveryEstimateDays: json['delivery_estimate_days'] as int? ?? 5,
        category: json['category'] as String? ?? 'All',
      );
}

class CartItem {
  final Book book;
  int quantity;
  CartItem({required this.book, this.quantity = 1});
}
