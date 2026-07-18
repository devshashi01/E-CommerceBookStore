import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../providers/cart_provider.dart';
import 'payment_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _selectedAddress = 0;
  bool _redeemPoints = false;

  final List<String> _addresses = [
    '221B Baker Street, London',
    '4 Privet Drive, Little Whinging',
    'E-307, Amrapali Princely Estate, Noida',
  ];

  // Controllers for the "Add new address" sheet
  final _nameCtrl = TextEditingController();
  final _streetCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _pincodeCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _streetCtrl.dispose();
    _cityCtrl.dispose();
    _pincodeCtrl.dispose();
    super.dispose();
  }

  void _showAddAddressSheet() {
    _nameCtrl.clear();
    _streetCtrl.clear();
    _cityCtrl.clear();
    _pincodeCtrl.clear();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.navyLight,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetCtx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 20,
            bottom: MediaQuery.of(sheetCtx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Add New Address',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600)),
                  IconButton(
                    icon: const Icon(Icons.close, color: AppColors.textMuted),
                    onPressed: () => Navigator.pop(sheetCtx),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _sheetField('Full name / Flat no.', _nameCtrl,
                  Icons.person_outline),
              const SizedBox(height: 10),
              _sheetField('Street / Area', _streetCtrl,
                  Icons.edit_road_outlined),
              const SizedBox(height: 10),
              _sheetField('City', _cityCtrl, Icons.location_city_outlined),
              const SizedBox(height: 10),
              _sheetField('Pincode', _pincodeCtrl, Icons.pin_outlined,
                  keyboardType: TextInputType.number),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    final name = _nameCtrl.text.trim();
                    final street = _streetCtrl.text.trim();
                    final city = _cityCtrl.text.trim();
                    final pin = _pincodeCtrl.text.trim();
                    if (name.isEmpty || street.isEmpty || city.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please fill all required fields'),
                          backgroundColor: Colors.redAccent,
                        ),
                      );
                      return;
                    }
                    final full = '$name, $street, $city${pin.isNotEmpty ? ' - $pin' : ''}';
                    setState(() {
                      _addresses.add(full);
                      _selectedAddress = _addresses.length - 1;
                    });
                    Navigator.pop(sheetCtx);
                  },
                  child: const Text('Save Address'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _sheetField(
    String hint,
    TextEditingController ctrl,
    IconData icon, {
    TextInputType keyboardType = TextInputType.text,
  }) =>
      TextField(
        controller: ctrl,
        keyboardType: keyboardType,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: AppColors.textMuted),
          prefixIcon: Icon(icon, color: AppColors.textMuted, size: 18),
          filled: true,
          fillColor: AppColors.cardDark,
          contentPadding:
              const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final cart = CartProvider.of(context);
    return AnimatedBuilder(
      animation: cart,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Delivery Address')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('Select delivery address',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
              ...List.generate(
                _addresses.length,
                (i) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: AppColors.cardDark,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: _selectedAddress == i
                          ? AppColors.orange
                          : Colors.transparent,
                      width: 1.5,
                    ),
                  ),
                  child: RadioListTile<int>(
                    value: i,
                    groupValue: _selectedAddress,
                    onChanged: (v) => setState(() => _selectedAddress = v!),
                    activeColor: AppColors.orange,
                    title: Text(_addresses[i],
                        style: const TextStyle(
                            color: Colors.white, fontSize: 13)),
                    secondary: i == 2
                        ? Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.orange.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text('Home',
                                style: TextStyle(
                                    color: AppColors.orange,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600)),
                          )
                        : null,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: _showAddAddressSheet,
                icon: const Icon(Icons.add, color: AppColors.blue),
                label: const Text('Add new address',
                    style: TextStyle(color: AppColors.blue)),
              ),
              const SizedBox(height: 20),
              SwitchListTile(
                value: _redeemPoints,
                onChanged: (v) => setState(() => _redeemPoints = v),
                activeColor: AppColors.orange,
                tileColor: AppColors.cardDark,
                title: const Text('Redeem gift points',
                    style: TextStyle(color: Colors.white)),
                subtitle: const Text('You have 150 points available',
                    style: TextStyle(color: AppColors.textMuted)),
              ),
              const SizedBox(height: 8),
              // Order summary mini preview
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.cardDark,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Order Total',
                            style: TextStyle(
                                color: AppColors.textMuted, fontSize: 12)),
                        Text(
                          '₹${cart.totalPrice.toStringAsFixed(0)}',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    Text(
                      '${cart.totalCount} item${cart.totalCount == 1 ? '' : 's'}',
                      style: const TextStyle(
                          color: AppColors.textMuted, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PaymentScreen(
                    selectedAddress: _addresses[_selectedAddress],
                    redeemPoints: _redeemPoints,
                  ),
                ),
              ),
              child: const Text('Continue to Payment'),
            ),
          ),
        );
      },
    );
  }
}
