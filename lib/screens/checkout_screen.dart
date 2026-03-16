import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/order_provider.dart';
import '../services/api_service.dart';
import '../utils/app_theme.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();

  // Delivery
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _zipCtrl = TextEditingController();

  // Payment — moved from inline to state fields to avoid memory leaks
  final _cardCtrl = TextEditingController();
  final _expiryCtrl = TextEditingController();
  final _cvvCtrl = TextEditingController();

  bool _isPlacing = false;
  int _currentStep = 0;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    _zipCtrl.dispose();
    _cardCtrl.dispose();
    _expiryCtrl.dispose();
    _cvvCtrl.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isPlacing = true);

    final cart = context.read<CartProvider>();
    final success = await ApiService().placeOrder({
      'name': _nameCtrl.text,
      'email': _emailCtrl.text,
      'address': _addressCtrl.text,
      'total': cart.total,
    });

    if (!mounted) return;
    setState(() => _isPlacing = false);

    if (success) {
      // Save order to OrderProvider before clearing cart
      const address =
          '\${_nameCtrl.text}, \${_addressCtrl.text}, \${_cityCtrl.text} \${_zipCtrl.text}';
      context.read<OrderProvider>().placeOrder(
            items: cart.items.toList(),
            deliveryAddress: address,
            total: cart.total,
          );
      cart.clearCart();
      _showSuccessDialog();
    }
  }

  void _showSuccessDialog() {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surfaceElevated,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_rounded,
                  color: AppColors.success, size: 30),
            ),
            const SizedBox(height: 16),
            const Text(
              'Order Placed!',
              style: TextStyle(
                  color: AppColors.accentBright,
                  fontSize: 20,
                  fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            const Text(
              "Thank you for your purchase.\nWe'll email you a confirmation.",
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
              child: const Text('Back to Shop'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Checkout'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Form(
        key: _formKey,
        child: Stepper(
          currentStep: _currentStep,
          onStepTapped: (s) => setState(() => _currentStep = s),
          onStepContinue: () {
            if (_currentStep < 2) {
              setState(() => _currentStep++);
            } else {
              _placeOrder();
            }
          },
          onStepCancel: () {
            if (_currentStep > 0) setState(() => _currentStep--);
          },
          controlsBuilder: (context, details) {
            return Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: (_currentStep == 2 && _isPlacing)
                          ? null
                          : details.onStepContinue,
                      child: (_currentStep == 2 && _isPlacing)
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.background,
                              ),
                            )
                          : Text(_currentStep < 2 ? 'Continue' : 'Place Order'),
                    ),
                  ),
                  if (_currentStep > 0) ...[
                    const SizedBox(width: 12),
                    OutlinedButton(
                      onPressed: details.onStepCancel,
                      style: OutlinedButton.styleFrom(
                          minimumSize: const Size(80, 52)),
                      child: const Text('Back'),
                    ),
                  ],
                ],
              ),
            );
          },
          steps: [
            Step(
              title: const Text('Delivery',
                  style: TextStyle(color: AppColors.accentBright)),
              isActive: _currentStep >= 0,
              state: _currentStep > 0 ? StepState.complete : StepState.indexed,
              content: _buildDeliveryStep(),
            ),
            Step(
              title: const Text('Payment',
                  style: TextStyle(color: AppColors.accentBright)),
              isActive: _currentStep >= 1,
              state: _currentStep > 1 ? StepState.complete : StepState.indexed,
              content: _buildPaymentStep(),
            ),
            Step(
              title: const Text('Review',
                  style: TextStyle(color: AppColors.accentBright)),
              isActive: _currentStep >= 2,
              state: StepState.indexed,
              content: _buildReviewStep(cart),
            ),
          ],
        ),
      ),
    );
  }

  // ── steps ─────────────────────────────────────────────────────────────────

  Widget _buildDeliveryStep() {
    return Column(
      children: [
        _field(_nameCtrl, 'Full Name', Icons.person_outline,
            validator: (v) =>
                (v == null || v.isEmpty) ? 'Name is required' : null),
        const SizedBox(height: 12),
        _field(_emailCtrl, 'Email Address', Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: (v) =>
                (v != null && v.contains('@')) ? null : 'Enter a valid email'),
        const SizedBox(height: 12),
        _field(_addressCtrl, 'Street Address', Icons.location_on_outlined,
            validator: (v) =>
                (v == null || v.isEmpty) ? 'Address is required' : null),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: _field(_cityCtrl, 'City', Icons.location_city_outlined,
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'City is required' : null),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _field(_zipCtrl, 'ZIP', Icons.pin_outlined,
                  keyboardType: TextInputType.number,
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Required' : null),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPaymentStep() {
    return Column(
      children: [
        _field(_cardCtrl, 'Card Number', Icons.credit_card_outlined,
            keyboardType: TextInputType.number,
            validator: (v) => (v != null && v.length >= 16)
                ? null
                : 'Enter a valid card number'),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _field(_expiryCtrl, 'MM / YY', Icons.date_range_outlined,
                  keyboardType: TextInputType.datetime),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _field(_cvvCtrl, 'CVV', Icons.lock_outline,
                  keyboardType: TextInputType.number,
                  validator: (v) =>
                      (v != null && v.length >= 3) ? null : 'Invalid CVV'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildReviewStep(CartProvider cart) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...cart.items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    item.product.images.first,
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 60,
                      height: 60,
                      color: AppColors.surface,
                      child: const Icon(Icons.image_not_supported,
                          color: AppColors.muted, size: 20),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.product.name,
                        style: const TextStyle(
                            color: AppColors.accentBright,
                            fontWeight: FontWeight.w500),
                      ),
                      Text(
                        '${item.selectedSize} · ${item.selectedColor} · ×${item.quantity}',
                        style: const TextStyle(
                            color: AppColors.muted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Text(
                  '\$${item.totalPrice.toStringAsFixed(2)}',
                  style: const TextStyle(
                      color: AppColors.accentBright,
                      fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
        const Divider(color: AppColors.border),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Total',
              style: TextStyle(
                  color: AppColors.accentBright,
                  fontWeight: FontWeight.w700,
                  fontSize: 16),
            ),
            Text(
              '\$${cart.total.toStringAsFixed(2)}',
              style: const TextStyle(
                  color: AppColors.accentBright,
                  fontWeight: FontWeight.w700,
                  fontSize: 16),
            ),
          ],
        ),
      ],
    );
  }

  // ── shared field builder ──────────────────────────────────────────────────

  Widget _field(
    TextEditingController ctrl,
    String hint,
    IconData icon, {
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(color: AppColors.accentBright),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: AppColors.muted, size: 18),
      ),
    );
  }
}
