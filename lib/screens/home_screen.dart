import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/book.dart';
import '../providers/cart_provider.dart';
import '../providers/user_provider.dart';
import 'product_detail_screen.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';
import 'order_history_screen.dart';

// ─── Deal / price-range definition ──────────────────────────────────────────
class _Deal {
  final String label;
  final String subtitle;
  final IconData icon;
  final double? maxPrice; // null = all prices
  _Deal(this.label, this.subtitle, this.icon, this.maxPrice);
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Category filter — filters by genre
  int _selectedCategory = 0;
  final List<String> categories = [
    'All',
    'Fiction',
    'Non-Fiction',
    'Comics',
    'Kids',
    'Biography',
    'History',
    'Travel',
    'Fantasy',
  ];

  // Deal filter — filters by price range (independent of genre)
  int _selectedDeal = 0;
  final List<_Deal> _deals = [
    _Deal('All Prices', 'Browse everything', Icons.store_outlined, null),
    _Deal('Under ₹250', 'Budget picks', Icons.savings_outlined, 250),
    _Deal('Under ₹400', 'Great value', Icons.local_offer_outlined, 400),
    _Deal('Under ₹500', 'Mid range', Icons.trending_up_outlined, 500),
    _Deal('Premium', 'Above ₹500', Icons.workspace_premium_outlined, -1.0),
  ];

  // ── Full catalogue ────────────────────────────────────────────────────────
  final List<Book> _allBooks = [
    // ── Fiction ──────────────────────────────────────────────────────────────
    Book(id: 'f1', title: 'The Great Gatsby', author: 'F. Scott Fitzgerald',
        price: 299, imageUrl: 'https://covers.openlibrary.org/b/id/7222246-L.jpg',
        category: 'Fiction', deliveryEstimateDays: 3),
    Book(id: 'f2', title: 'To Kill a Mockingbird', author: 'Harper Lee',
        price: 349, imageUrl: 'https://covers.openlibrary.org/b/id/8228691-L.jpg',
        category: 'Fiction', deliveryEstimateDays: 4),
    Book(id: 'f3', title: '1984', author: 'George Orwell',
        price: 279, imageUrl: 'https://covers.openlibrary.org/b/id/8575708-L.jpg',
        category: 'Fiction', deliveryEstimateDays: 3),
    Book(id: 'f4', title: 'Pride and Prejudice', author: 'Jane Austen',
        price: 259, imageUrl: 'https://covers.openlibrary.org/b/id/8739161-L.jpg',
        category: 'Fiction', deliveryEstimateDays: 5),
    Book(id: 'f5', title: 'The Catcher in the Rye', author: 'J.D. Salinger',
        price: 319, imageUrl: 'https://covers.openlibrary.org/b/id/8231432-L.jpg',
        category: 'Fiction', deliveryEstimateDays: 4),
    Book(id: 'f6', title: 'Brave New World', author: 'Aldous Huxley',
        price: 289, imageUrl: 'https://covers.openlibrary.org/b/id/8369812-L.jpg',
        category: 'Fiction', deliveryEstimateDays: 3),
    Book(id: 'f7', title: 'The Alchemist', author: 'Paulo Coelho',
        price: 249, imageUrl: 'https://covers.openlibrary.org/b/id/8091613-L.jpg',
        category: 'Fiction', deliveryEstimateDays: 3),
    Book(id: 'f8', title: 'Crime and Punishment', author: 'Fyodor Dostoevsky',
        price: 399, imageUrl: 'https://covers.openlibrary.org/b/id/8091550-L.jpg',
        category: 'Fiction', deliveryEstimateDays: 5),

    // ── Non-Fiction ───────────────────────────────────────────────────────────
    Book(id: 'nf1', title: 'Sapiens', author: 'Yuval Noah Harari',
        price: 499, imageUrl: 'https://covers.openlibrary.org/b/id/8289564-L.jpg',
        category: 'Non-Fiction', deliveryEstimateDays: 4),
    Book(id: 'nf2', title: 'Thinking, Fast and Slow', author: 'Daniel Kahneman',
        price: 449, imageUrl: 'https://covers.openlibrary.org/b/id/8091343-L.jpg',
        category: 'Non-Fiction', deliveryEstimateDays: 5),
    Book(id: 'nf3', title: 'Atomic Habits', author: 'James Clear',
        price: 399, imageUrl: 'https://covers.openlibrary.org/b/id/10381605-L.jpg',
        category: 'Non-Fiction', deliveryEstimateDays: 3),
    Book(id: 'nf4', title: 'The Power of Now', author: 'Eckhart Tolle',
        price: 329, imageUrl: 'https://covers.openlibrary.org/b/id/8091346-L.jpg',
        category: 'Non-Fiction', deliveryEstimateDays: 4),
    Book(id: 'nf5', title: 'Deep Work', author: 'Cal Newport',
        price: 379, imageUrl: 'https://covers.openlibrary.org/b/id/10220541-L.jpg',
        category: 'Non-Fiction', deliveryEstimateDays: 4),
    Book(id: 'nf6', title: 'Zero to One', author: 'Peter Thiel',
        price: 419, imageUrl: 'https://covers.openlibrary.org/b/id/9257341-L.jpg',
        category: 'Non-Fiction', deliveryEstimateDays: 5),
    Book(id: 'nf7', title: 'The Psychology of Money', author: 'Morgan Housel',
        price: 349, imageUrl: 'https://covers.openlibrary.org/b/id/12167688-L.jpg',
        category: 'Non-Fiction', deliveryEstimateDays: 3),
    Book(id: 'nf8', title: 'Outliers', author: 'Malcolm Gladwell',
        price: 359, imageUrl: 'https://covers.openlibrary.org/b/id/8231456-L.jpg',
        category: 'Non-Fiction', deliveryEstimateDays: 4),

    // ── Comics ────────────────────────────────────────────────────────────────
    Book(id: 'c1', title: 'Watchmen', author: 'Alan Moore',
        price: 599, imageUrl: 'https://covers.openlibrary.org/b/id/8091366-L.jpg',
        category: 'Comics', deliveryEstimateDays: 4),
    Book(id: 'c2', title: 'Maus', author: 'Art Spiegelman',
        price: 549, imageUrl: 'https://covers.openlibrary.org/b/id/8226230-L.jpg',
        category: 'Comics', deliveryEstimateDays: 5),
    Book(id: 'c3', title: 'The Dark Knight Returns', author: 'Frank Miller',
        price: 649, imageUrl: 'https://covers.openlibrary.org/b/id/8091380-L.jpg',
        category: 'Comics', deliveryEstimateDays: 3),
    Book(id: 'c4', title: 'Persepolis', author: 'Marjane Satrapi',
        price: 479, imageUrl: 'https://covers.openlibrary.org/b/id/8226240-L.jpg',
        category: 'Comics', deliveryEstimateDays: 4),
    Book(id: 'c5', title: 'V for Vendetta', author: 'Alan Moore',
        price: 529, imageUrl: 'https://covers.openlibrary.org/b/id/8091370-L.jpg',
        category: 'Comics', deliveryEstimateDays: 4),
    Book(id: 'c6', title: 'Sandman Vol. 1', author: 'Neil Gaiman',
        price: 699, imageUrl: 'https://covers.openlibrary.org/b/id/8226250-L.jpg',
        category: 'Comics', deliveryEstimateDays: 5),
    Book(id: 'c7', title: 'Batman: Year One', author: 'Frank Miller',
        price: 449, imageUrl: 'https://covers.openlibrary.org/b/id/8091382-L.jpg',
        category: 'Comics', deliveryEstimateDays: 3),
    Book(id: 'c8', title: 'From Hell', author: 'Alan Moore',
        price: 749, imageUrl: 'https://covers.openlibrary.org/b/id/8226260-L.jpg',
        category: 'Comics', deliveryEstimateDays: 6),

    // ── Kids ─────────────────────────────────────────────────────────────────
    Book(id: 'k1', title: "Charlotte's Web", author: 'E. B. White',
        price: 199, imageUrl: 'https://covers.openlibrary.org/b/id/8226760-L.jpg',
        category: 'Kids', deliveryEstimateDays: 3),
    Book(id: 'k2', title: 'The Very Hungry Caterpillar', author: 'Eric Carle',
        price: 149, imageUrl: 'https://covers.openlibrary.org/b/id/8226780-L.jpg',
        category: 'Kids', deliveryEstimateDays: 2),
    Book(id: 'k3', title: 'Harry Potter & the Sorcerer\'s Stone', author: 'J.K. Rowling',
        price: 449, imageUrl: 'https://covers.openlibrary.org/b/id/10110415-L.jpg',
        category: 'Kids', deliveryEstimateDays: 3),
    Book(id: 'k4', title: 'The Lion, the Witch and the Wardrobe', author: 'C.S. Lewis',
        price: 229, imageUrl: 'https://covers.openlibrary.org/b/id/8341834-L.jpg',
        category: 'Kids', deliveryEstimateDays: 4),
    Book(id: 'k5', title: 'Matilda', author: 'Roald Dahl',
        price: 219, imageUrl: 'https://covers.openlibrary.org/b/id/8739171-L.jpg',
        category: 'Kids', deliveryEstimateDays: 3),
    Book(id: 'k6', title: 'Diary of a Wimpy Kid', author: 'Jeff Kinney',
        price: 249, imageUrl: 'https://covers.openlibrary.org/b/id/8226790-L.jpg',
        category: 'Kids', deliveryEstimateDays: 3),

    // ── Biography ─────────────────────────────────────────────────────────────
    Book(id: 'bio1', title: 'Steve Jobs', author: 'Walter Isaacson',
        price: 549, imageUrl: 'https://covers.openlibrary.org/b/id/7984916-L.jpg',
        category: 'Biography', deliveryEstimateDays: 4),
    Book(id: 'bio2', title: 'The Diary of a Young Girl', author: 'Anne Frank',
        price: 229, imageUrl: 'https://covers.openlibrary.org/b/id/8226840-L.jpg',
        category: 'Biography', deliveryEstimateDays: 3),
    Book(id: 'bio3', title: 'Long Walk to Freedom', author: 'Nelson Mandela',
        price: 499, imageUrl: 'https://covers.openlibrary.org/b/id/8226850-L.jpg',
        category: 'Biography', deliveryEstimateDays: 5),
    Book(id: 'bio4', title: 'Leonardo da Vinci', author: 'Walter Isaacson',
        price: 579, imageUrl: 'https://covers.openlibrary.org/b/id/8675315-L.jpg',
        category: 'Biography', deliveryEstimateDays: 4),
    Book(id: 'bio5', title: 'Wings of Fire', author: 'A.P.J. Abdul Kalam',
        price: 199, imageUrl: 'https://covers.openlibrary.org/b/id/8226870-L.jpg',
        category: 'Biography', deliveryEstimateDays: 2),
    Book(id: 'bio6', title: 'I Am Malala', author: 'Malala Yousafzai',
        price: 329, imageUrl: 'https://covers.openlibrary.org/b/id/8675316-L.jpg',
        category: 'Biography', deliveryEstimateDays: 4),

    // ── History ───────────────────────────────────────────────────────────────
    Book(id: 'h1', title: 'Homo Deus', author: 'Yuval Noah Harari',
        price: 469, imageUrl: 'https://covers.openlibrary.org/b/id/8469903-L.jpg',
        category: 'History', deliveryEstimateDays: 4),
    Book(id: 'h2', title: 'Guns, Germs and Steel', author: 'Jared Diamond',
        price: 429, imageUrl: 'https://covers.openlibrary.org/b/id/8231467-L.jpg',
        category: 'History', deliveryEstimateDays: 5),
    Book(id: 'h3', title: 'The Silk Roads', author: 'Peter Frankopan',
        price: 519, imageUrl: 'https://covers.openlibrary.org/b/id/8675320-L.jpg',
        category: 'History', deliveryEstimateDays: 5),
    Book(id: 'h4', title: 'SPQR: A History of Ancient Rome', author: 'Mary Beard',
        price: 489, imageUrl: 'https://covers.openlibrary.org/b/id/8675321-L.jpg',
        category: 'History', deliveryEstimateDays: 4),
    Book(id: 'h5', title: 'India After Gandhi', author: 'Ramachandra Guha',
        price: 599, imageUrl: 'https://covers.openlibrary.org/b/id/8675322-L.jpg',
        category: 'History', deliveryEstimateDays: 3),

    // ── Travel ────────────────────────────────────────────────────────────────
    Book(id: 't1', title: 'Eat Pray Love', author: 'Elizabeth Gilbert',
        price: 319, imageUrl: 'https://covers.openlibrary.org/b/id/8226910-L.jpg',
        category: 'Travel', deliveryEstimateDays: 4),
    Book(id: 't2', title: 'Into the Wild', author: 'Jon Krakauer',
        price: 349, imageUrl: 'https://covers.openlibrary.org/b/id/8341860-L.jpg',
        category: 'Travel', deliveryEstimateDays: 3),
    Book(id: 't3', title: 'A Year in Provence', author: 'Peter Mayle',
        price: 289, imageUrl: 'https://covers.openlibrary.org/b/id/8226920-L.jpg',
        category: 'Travel', deliveryEstimateDays: 5),
    Book(id: 't4', title: 'The Road to Little Dribbling', author: 'Bill Bryson',
        price: 379, imageUrl: 'https://covers.openlibrary.org/b/id/8675330-L.jpg',
        category: 'Travel', deliveryEstimateDays: 4),
    Book(id: 't5', title: 'Wild', author: 'Cheryl Strayed',
        price: 299, imageUrl: 'https://covers.openlibrary.org/b/id/8675331-L.jpg',
        category: 'Travel', deliveryEstimateDays: 4),

    // ── Fantasy ───────────────────────────────────────────────────────────────
    Book(id: 'fan1', title: 'The Hobbit', author: 'J.R.R. Tolkien',
        price: 399, imageUrl: 'https://covers.openlibrary.org/b/id/8406786-L.jpg',
        category: 'Fantasy', deliveryEstimateDays: 3),
    Book(id: 'fan2', title: 'The Fellowship of the Ring', author: 'J.R.R. Tolkien',
        price: 479, imageUrl: 'https://covers.openlibrary.org/b/id/9255566-L.jpg',
        category: 'Fantasy', deliveryEstimateDays: 4),
    Book(id: 'fan3', title: 'A Game of Thrones', author: 'George R.R. Martin',
        price: 549, imageUrl: 'https://covers.openlibrary.org/b/id/8231890-L.jpg',
        category: 'Fantasy', deliveryEstimateDays: 4),
    Book(id: 'fan4', title: 'The Name of the Wind', author: 'Patrick Rothfuss',
        price: 499, imageUrl: 'https://covers.openlibrary.org/b/id/8226960-L.jpg',
        category: 'Fantasy', deliveryEstimateDays: 5),
    Book(id: 'fan5', title: 'Mistborn', author: 'Brandon Sanderson',
        price: 529, imageUrl: 'https://covers.openlibrary.org/b/id/8675340-L.jpg',
        category: 'Fantasy', deliveryEstimateDays: 4),
    Book(id: 'fan6', title: 'American Gods', author: 'Neil Gaiman',
        price: 449, imageUrl: 'https://covers.openlibrary.org/b/id/8675341-L.jpg',
        category: 'Fantasy', deliveryEstimateDays: 3),
  ];

  List<Book> get _filtered {
    Iterable<Book> pool = _allBooks;
    if (_selectedCategory != 0) {
      pool = pool.where((b) => b.category == categories[_selectedCategory]);
    }
    final deal = _deals[_selectedDeal];
    if (deal.maxPrice != null) {
      if (deal.maxPrice! < 0) {
        // Premium = above ₹500
        pool = pool.where((b) => b.price > 500);
      } else {
        // Use <= so a book priced exactly at the limit is included
        pool = pool.where((b) => b.price <= deal.maxPrice!);
      }
    }
    return pool.toList();
  }

  // "Buy it again" — one per available category
  List<Book> get _buyItAgain {
    final cats = ['Fiction', 'Non-Fiction', 'Comics', 'Kids', 'Fantasy', 'Biography'];
    return cats
        .map((c) => _allBooks.firstWhere(
              (b) => b.category == c,
              orElse: () => _allBooks.first,
            ))
        .toList();
  }

  void _addToCart(BuildContext context, Book book) {
    CartProvider.of(context).addBook(book);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.cardDark,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: AppColors.orange, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '"${book.title}" added to cart',
                style: const TextStyle(color: Colors.white, fontSize: 13),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = CartProvider.of(context);
    final userNotifier = UserProvider.of(context);
    return AnimatedBuilder(
      animation: Listenable.merge([cart, userNotifier]),
      builder: (context, _) {
        final user = userNotifier.user;
        final isGuest = userNotifier.isGuest;
        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: const [
                Icon(Icons.menu_book, color: AppColors.orange, size: 20),
                SizedBox(width: 8),
                Text('Book Worm',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            actions: [
              // Cart icon with badge
              Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.shopping_cart_outlined),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CartScreen()),
                    ),
                  ),
                  if (cart.totalCount > 0)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${cart.totalCount}',
                          style: const TextStyle(
                              fontSize: 9, color: Colors.white),
                        ),
                      ),
                    ),
                ],
              ),
              // My Orders shortcut
              Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.receipt_long_outlined),
                    tooltip: 'My Orders',
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const OrderHistoryScreen()),
                    ),
                  ),
                  if (cart.orderHistory.isNotEmpty)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          color: AppColors.orange,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${cart.orderHistory.length}',
                          style: const TextStyle(
                              fontSize: 9, color: Colors.white),
                        ),
                      ),
                    ),
                ],
              ),
              // Profile avatar button
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfileScreen()),
                ),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor: isGuest
                        ? AppColors.navyLight
                        : AppColors.orange,
                    child: isGuest
                        ? const Icon(Icons.person_outline,
                            color: AppColors.textMuted, size: 18)
                        : Text(
                            user?.initials ?? '?',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold),
                          ),
                  ),
                ),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.symmetric(vertical: 12),
            children: [
              // ── Buy it again ────────────────────────────────────────────
              _sectionHeader('Buy it again'),
              SizedBox(
                height: 110,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _buyItAgain.length,
                  separatorBuilder: (ctx, idx) =>
                      const SizedBox(width: 10),
                  itemBuilder: (_, i) =>
                      _buyItAgainThumb(context, _buyItAgain[i]),
                ),
              ),
              const SizedBox(height: 16),

              // ── Category chips ──────────────────────────────────────────
              _sectionHeader('Categories'),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: categories.length,
                  separatorBuilder: (ctx, idx) => const SizedBox(width: 8),
                  itemBuilder: (_, i) => ChoiceChip(
                    label: Text(categories[i]),
                    selected: _selectedCategory == i,
                    onSelected: (_) =>
                        setState(() => _selectedCategory = i),
                    selectedColor: AppColors.orange,
                    backgroundColor: AppColors.cardDark,
                    labelStyle: TextStyle(
                      color: _selectedCategory == i
                          ? Colors.white
                          : AppColors.textMuted,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ── Deals of the Day ────────────────────────────────────────
              _sectionHeader('Deals of the Day'),
              SizedBox(
                height: 82,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _deals.length,
                  separatorBuilder: (ctx, idx) =>
                      const SizedBox(width: 10),
                  itemBuilder: (_, i) => _dealTile(i),
                ),
              ),
              const SizedBox(height: 16),

              // ── Catalogue grid ──────────────────────────────────────────
              _sectionHeader(
                () {
                  final cat = _selectedCategory == 0
                      ? 'Catalogue'
                      : categories[_selectedCategory];
                  final deal = _selectedDeal == 0
                      ? ''
                      : ' · ${_deals[_selectedDeal].label}';
                  return '$cat$deal';
                }(),
              ),
              _filtered.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(
                        child: Text('No books match this filter',
                            style: TextStyle(color: AppColors.textMuted)),
                      ),
                    )
                  : GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding:
                          const EdgeInsets.symmetric(horizontal: 16),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 0.58,
                      ),
                      itemCount: _filtered.length,
                      itemBuilder: (_, i) =>
                          _bookCard(context, _filtered[i]),
                    ),
              const SizedBox(height: 24),

              // ── Footer ──────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: const [
                    Divider(color: AppColors.textMuted),
                    SizedBox(height: 8),
                    Text('Book Worm © 2026',
                        style: TextStyle(
                            color: AppColors.textMuted, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ── Helpers ─────────────────────────────────────────────────────────────────

  Widget _sectionHeader(String title) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Text(title,
            style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white)),
      );

  Widget _dealTile(int index) {
    final deal = _deals[index];
    final selected = _selectedDeal == index;
    return GestureDetector(
      onTap: () => setState(() {
        _selectedDeal = index;
        // Reset category to "All" when switching deal filter
        // so books aren't accidentally hidden by a combined filter.
        _selectedCategory = 0;
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 100,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.orange : AppColors.cardDark,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AppColors.orange : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(deal.icon,
                color: selected ? Colors.white : AppColors.orange,
                size: 20),
            const SizedBox(height: 4),
            Text(deal.label,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600),
                overflow: TextOverflow.ellipsis),
            Text(deal.subtitle,
                style: TextStyle(
                    color: selected
                        ? Colors.white.withValues(alpha: 0.75)
                        : AppColors.textMuted,
                    fontSize: 9),
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }

  Widget _buyItAgainThumb(BuildContext context, Book book) =>
      GestureDetector(
        onTap: () => _addToCart(context, book),
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 62,
                height: 90,
                child: Image.network(
                  book.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (ctx, err, stack) => Container(
                    color: AppColors.cardDark,
                    child: const Icon(Icons.book,
                        color: AppColors.orange, size: 24),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 4,
              right: 4,
              child: Container(
                width: 20,
                height: 20,
                decoration: const BoxDecoration(
                  color: AppColors.orange,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.add, size: 14, color: Colors.white),
              ),
            ),
          ],
        ),
      );

  Widget _bookCard(BuildContext context, Book book) => GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => ProductDetailScreen(book: book)),
        ),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.cardDark,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(10)),
                      child: Image.network(
                        book.imageUrl,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (ctx, err, stack) => Container(
                          color: AppColors.navyLight,
                          child: const Center(
                            child: Icon(Icons.menu_book,
                                size: 40, color: AppColors.orange),
                          ),
                        ),
                        loadingBuilder: (_, child, progress) {
                          if (progress == null) return child;
                          return Container(
                            color: AppColors.navyLight,
                            child: const Center(
                              child: CircularProgressIndicator(
                                  color: AppColors.orange,
                                  strokeWidth: 2),
                            ),
                          );
                        },
                      ),
                    ),
                    Positioned(
                      top: 6,
                      left: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(book.category,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 9)),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(book.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                            fontSize: 13)),
                    Text(book.author,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: AppColors.textMuted, fontSize: 11)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text('₹${book.price.toStringAsFixed(0)}',
                            style: const TextStyle(
                                color: AppColors.amber,
                                fontWeight: FontWeight.bold,
                                fontSize: 13)),
                        const Spacer(),
                        GestureDetector(
                          onTap: () => _addToCart(context, book),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: AppColors.orange,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Icon(Icons.add_shopping_cart,
                                size: 14, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'Delivery in ${book.deliveryEstimateDays} days',
                      style: const TextStyle(
                          color: AppColors.textMuted, fontSize: 10),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}
