import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'screens/login_screen.dart';
import 'providers/cart_provider.dart';
import 'providers/user_provider.dart';

void main() {
  runApp(const BookWormApp());
}

class BookWormApp extends StatelessWidget {
  const BookWormApp({super.key});

  @override
  Widget build(BuildContext context) {
    final cartNotifier = CartNotifier();
    final userNotifier = UserNotifier();
    return UserProvider(
      notifier: userNotifier,
      child: CartProvider(
        notifier: cartNotifier,
        child: MaterialApp(
          title: 'Book Worm',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.theme,
          home: const LoginScreen(),
        ),
      ),
    );
  }
}
