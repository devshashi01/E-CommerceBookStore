import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../providers/cart_provider.dart';
import '../models/order.dart';
import 'confirmation_screen.dart';

class PaymentScreen extends StatefulWidget {
  final String selectedAddress;
  final bool redeemPoints;

  const PaymentScreen({
    super.key,
    required this.selectedAddress,
    this.redeemPoints = false,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  int _method = 0; // 0=Credit, 1=Debit, 2=UPI, 3=Wallet
  bool _paying = false;
  final _formKey = GlobalKey<FormState>();

  final methods = ['Credit Card', 'Debit Card', 'UPI', 'Wallet'];

  // Card fields
  final _cardNumberCtrl = TextEditingController();
  final _cvvCtrl = TextEditingController();
  final _expiryCtrl = TextEditingController();

  // UPI field
  final _upiCtrl = TextEditingController();

  // Wallet field
  final _walletPinCtrl = TextEditingController();

  @override
  void dispose() {
    _cardNumberCtrl.dispose();
    _cvvCtrl.dispose();
    _expiryCtrl.dispose();
    _upiCtrl.dispose();
    _walletPinCtrl.dispose();
    super.dispose();
  }

  // Clear all fields when switching method so stale data doesn't linger
  void _switchMethod(int v) {
    setState(() => _method = v);
    _cardNumberCtrl.clear();
    _cvvCtrl.clear();
    _expiryCtrl.clear();
    _upiCtrl.clear();
    _walletPinCtrl.clear();
  }

  void _onPayNow() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _paying = true);
    final cartNotifier = CartProvider.of(context);
    final nav = Navigator.of(context);

    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;

    final Order order = cartNotifier.placeOrder(
        deliveryAddress: widget.selectedAddress);
    nav.pushReplacement(
      MaterialPageRoute(builder: (_) => ConfirmationScreen(order: order)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = CartProvider.of(context);

    return AnimatedBuilder(
      animation: cart,
      builder: (context, _) {
        final total = cart.totalPrice;

        return Scaffold(
          appBar: AppBar(title: const Text('Complete Payment')),
          body: Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Payable amount ──────────────────────────────────────
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.cardDark,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Payable Amount',
                                style:
                                    TextStyle(color: AppColors.textMuted)),
                            Text(
                              '₹${total.toStringAsFixed(0)}',
                              style: const TextStyle(
                                  color: AppColors.amber,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20),
                            ),
                          ],
                        ),
                        if (widget.redeemPoints) ...[
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: const [
                              Text('Gift points discount',
                                  style: TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 12)),
                              Text('- ₹150',
                                  style: TextStyle(
                                      color: Color(0xFF4CAF50),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ── Delivery address summary ─────────────────────────────
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.cardDark,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.location_on_outlined,
                            color: AppColors.orange, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            widget.selectedAddress,
                            style: const TextStyle(
                                color: AppColors.textMuted, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ── Payment method selector ──────────────────────────────
                  const Text('Payment Method',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 14)),
                  const SizedBox(height: 8),
                  ...List.generate(
                    methods.length,
                    (i) => Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      decoration: BoxDecoration(
                        color: AppColors.cardDark,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: _method == i
                              ? AppColors.payBlue
                              : Colors.transparent,
                          width: 1.5,
                        ),
                      ),
                      child: RadioListTile<int>(
                        value: i,
                        groupValue: _method,
                        onChanged: (v) => _switchMethod(v!),
                        activeColor: AppColors.payBlue,
                        title: Text(methods[i],
                            style:
                                const TextStyle(color: Colors.white)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // ── Dynamic fields based on method ───────────────────────
                  if (_method == 0 || _method == 1) ...[
                    _fieldLabel('Card Number *'),
                    _buildField(
                      controller: _cardNumberCtrl,
                      hint: 'XXXX  XXXX  XXXX  XXXX',
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        _CardNumberFormatter(),
                      ],
                      maxLength: 19, // 16 digits + 3 spaces
                      validator: (v) {
                        final digits =
                            (v ?? '').replaceAll(' ', '');
                        if (digits.isEmpty) {
                          return 'Card number is required';
                        }
                        if (digits.length != 16) {
                          return 'Enter a valid 16-digit card number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _fieldLabel('CVV *'),
                              _buildField(
                                controller: _cvvCtrl,
                                hint: '•••',
                                obscure: true,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                maxLength: 3,
                                validator: (v) {
                                  if (v == null || v.isEmpty) {
                                    return 'Required';
                                  }
                                  if (v.length != 3) {
                                    return 'Invalid CVV';
                                  }
                                  return null;
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _fieldLabel('Expiry *'),
                              _buildField(
                                controller: _expiryCtrl,
                                hint: 'MM/YY',
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  _ExpiryFormatter(),
                                ],
                                maxLength: 5, // MM/YY
                                validator: _validateExpiry,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],

                  if (_method == 2) ...[
                    _fieldLabel('UPI ID *'),
                    _buildField(
                      controller: _upiCtrl,
                      hint: 'yourname@upi',
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'UPI ID is required';
                        }
                        if (!v.contains('@') || v.trim().length < 5) {
                          return 'Enter a valid UPI ID (e.g. name@upi)';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.cardDark,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: const [
                          Icon(Icons.info_outline,
                              size: 14, color: AppColors.textMuted),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'You will receive a payment request on your UPI app',
                              style: TextStyle(
                                  color: AppColors.textMuted, fontSize: 11),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  if (_method == 3) ...[
                    _fieldLabel('Wallet PIN *'),
                    _buildField(
                      controller: _walletPinCtrl,
                      hint: '4-digit wallet PIN',
                      obscure: true,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      maxLength: 4,
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return 'Wallet PIN is required';
                        }
                        if (v.length != 4) {
                          return 'PIN must be exactly 4 digits';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.cardDark,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.account_balance_wallet_outlined,
                              size: 14, color: AppColors.blue),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Available balance: ₹${total.toStringAsFixed(0)}',
                              style: const TextStyle(
                                  color: AppColors.textMuted, fontSize: 11),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
          bottomNavigationBar: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: ElevatedButton.icon(
              icon: _paying
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2),
                    )
                  : const Icon(Icons.lock_outline, size: 18),
              label: Text(
                _paying ? 'Processing...' : 'Pay  ₹${total.toStringAsFixed(0)}',
                style: const TextStyle(fontSize: 15),
              ),
              onPressed: _paying ? null : _onPayNow,
            ),
          ),
        );
      },
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  Widget _fieldLabel(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text,
            style: const TextStyle(
                color: AppColors.textMuted, fontSize: 12)),
      );

  Widget _buildField({
    required TextEditingController controller,
    required String hint,
    bool obscure = false,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    int? maxLength,
    String? Function(String?)? validator,
  }) =>
      TextFormField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        maxLength: maxLength,
        style: const TextStyle(color: Colors.white, fontSize: 15),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: AppColors.textMuted),
          counterText: '',
          filled: true,
          fillColor: AppColors.cardDark,
          contentPadding:
              const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide:
                const BorderSide(color: AppColors.payBlue, width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide:
                const BorderSide(color: Colors.redAccent, width: 1.5),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide:
                const BorderSide(color: Colors.redAccent, width: 1.5),
          ),
          errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 11),
        ),
        validator: validator,
      );

  String? _validateExpiry(String? v) {
    if (v == null || v.isEmpty) return 'Expiry is required';
    if (v.length != 5) return 'Use MM/YY format';
    final parts = v.split('/');
    if (parts.length != 2) return 'Use MM/YY format';
    final month = int.tryParse(parts[0]);
    final year = int.tryParse(parts[1]);
    if (month == null || year == null) return 'Invalid date';
    if (month < 1 || month > 12) return 'Invalid month';
    final now = DateTime.now();
    final expiry = DateTime(2000 + year, month + 1);
    if (expiry.isBefore(now)) return 'Card has expired';
    return null;
  }
}

// ── Input formatters ─────────────────────────────────────────────────────────

/// Formats 16 digits as XXXX XXXX XXXX XXXX while typing.
class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(' ', '');
    if (digits.length > 16) return oldValue;
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write('  ');
      buffer.write(digits[i]);
    }
    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

/// Formats digits as MM/YY while typing.
class _ExpiryFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll('/', '');
    if (digits.length > 4) return oldValue;
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i == 2) buffer.write('/');
      buffer.write(digits[i]);
    }
    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
