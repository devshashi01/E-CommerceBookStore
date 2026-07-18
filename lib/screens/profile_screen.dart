import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../providers/user_provider.dart';
import '../providers/cart_provider.dart';
import '../models/user.dart';
import 'login_screen.dart';
import 'order_history_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Initialise with empty strings; populated safely in didChangeDependencies.
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _mobileCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  bool _editing = false;
  final _formKey = GlobalKey<FormState>();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Safe to call InheritedWidget here (and on every dependency change).
    final u = UserProvider.of(context).user;
    if (!_editing) {
      // Only overwrite when not actively editing to avoid disrupting input.
      _nameCtrl.text = u?.name ?? '';
      _mobileCtrl.text = u?.mobile ?? '';
      _emailCtrl.text = u?.email ?? '';
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _mobileCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  void _saveProfile() {
    if (!_formKey.currentState!.validate()) return;
    final updated = AppUser(
      name: _nameCtrl.text.trim(),
      mobile: _mobileCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
    );
    UserProvider.of(context).updateProfile(updated);
    setState(() => _editing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile updated'),
        backgroundColor: AppColors.cardDark,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _logout() {
    UserProvider.of(context).logout();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final userNotifier = UserProvider.of(context);
    return AnimatedBuilder(
      animation: userNotifier,
      builder: (context, _) {
        final user = userNotifier.user;
        final isGuest = userNotifier.isGuest;

        return Scaffold(
          appBar: AppBar(
            title: const Text('My Profile'),
            actions: [
              if (!isGuest)
                TextButton(
                  onPressed: () => setState(() => _editing = !_editing),
                  child: Text(
                    _editing ? 'Cancel' : 'Edit',
                    style: const TextStyle(color: AppColors.orange),
                  ),
                ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  // Avatar
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      color: isGuest
                          ? AppColors.navyLight
                          : AppColors.orange,
                      shape: BoxShape.circle,
                    ),
                    child: isGuest
                        ? const Icon(Icons.person_outline,
                            color: AppColors.textMuted, size: 44)
                        : Center(
                            child: Text(
                              user?.initials ?? '?',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isGuest ? 'Guest User' : (user?.name ?? ''),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold),
                  ),
                  if (!isGuest && (user?.mobile ?? '').isNotEmpty)
                    Text(
                      '+91 ${user!.mobile}',
                      style: const TextStyle(
                          color: AppColors.textMuted, fontSize: 13),
                    ),
                  const SizedBox(height: 28),

                  if (isGuest) ...[
                    // Guest: nudge to register
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.cardDark,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'You are browsing as a guest.',
                            style: TextStyle(color: Colors.white),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Create an account to save your orders and access exclusive deals.',
                            style: TextStyle(
                                color: AppColors.textMuted, fontSize: 12),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () {
                                userNotifier.logout();
                                Navigator.pushAndRemoveUntil(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => const LoginScreen()),
                                  (route) => false,
                                );
                              },
                              child: const Text('Login / Register'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    // Registered user: profile fields
                    _profileCard(
                      children: [
                        _profileRow(
                          label: 'Full Name',
                          icon: Icons.person_outline,
                          controller: _nameCtrl,
                          editing: _editing,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Name required'
                              : null,
                        ),
                        const Divider(
                            color: AppColors.navyLight, height: 1),
                        _profileRow(
                          label: 'Mobile',
                          icon: Icons.phone_outlined,
                          controller: _mobileCtrl,
                          editing: _editing,
                          keyboardType: TextInputType.phone,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly
                          ],
                          maxLength: 10,
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return 'Required';
                            }
                            if (v.length != 10) return 'Invalid';
                            return null;
                          },
                        ),
                        const Divider(
                            color: AppColors.navyLight, height: 1),
                        _profileRow(
                          label: 'Email',
                          icon: Icons.email_outlined,
                          controller: _emailCtrl,
                          editing: _editing,
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return null;
                            final re = RegExp(r'^[^@]+@[^@]+\.[^@]+');
                            if (!re.hasMatch(v.trim())) return 'Invalid';
                            return null;
                          },
                        ),
                      ],
                    ),
                    if (_editing) ...[
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _saveProfile,
                          child: const Text('Save Changes'),
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    // My Orders tile
                    _menuTile(
                      icon: Icons.receipt_long_outlined,
                      label: 'My Orders',
                      trailing: AnimatedBuilder(
                        animation: CartProvider.of(context),
                        builder: (context, _) {
                          final count =
                              CartProvider.of(context).orderHistory.length;
                          if (count == 0) return const SizedBox.shrink();
                          return Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.orange,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text('$count',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600)),
                          );
                        },
                      ),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const OrderHistoryScreen()),
                      ),
                    ),
                  ],

                  const SizedBox(height: 32),
                  // Logout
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
                      icon: const Icon(Icons.logout),
                      label: const Text('Logout'),
                      onPressed: _logout,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _menuTile({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Widget? trailing,
  }) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.cardDark,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(icon, color: AppColors.orange, size: 20),
              const SizedBox(width: 14),
              Expanded(
                child: Text(label,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 14)),
              ),
              ?trailing,
              const SizedBox(width: 6),
              const Icon(Icons.chevron_right,
                  color: AppColors.textMuted, size: 18),
            ],
          ),
        ),
      );

  Widget _profileCard({required List<Widget> children}) => Container(
        decoration: BoxDecoration(
          color: AppColors.cardDark,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(children: children),
      );

  Widget _profileRow({
    required String label,
    required IconData icon,
    required TextEditingController controller,
    required bool editing,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    int? maxLength,
    String? Function(String?)? validator,
  }) =>
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.textMuted, size: 18),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: const TextStyle(
                          color: AppColors.textMuted, fontSize: 11)),
                  const SizedBox(height: 4),
                  editing
                      ? TextFormField(
                          controller: controller,
                          keyboardType: keyboardType,
                          inputFormatters: inputFormatters,
                          maxLength: maxLength,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 14),
                          decoration: InputDecoration(
                            counterText: '',
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                                vertical: 8, horizontal: 10),
                            filled: true,
                            fillColor: AppColors.navyLight,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(6),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(6),
                              borderSide: const BorderSide(
                                  color: AppColors.orange, width: 1.5),
                            ),
                          ),
                          validator: validator,
                        )
                      : Text(
                          controller.text.isEmpty ? '—' : controller.text,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 14),
                        ),
                ],
              ),
            ),
          ],
        ),
      );
}
