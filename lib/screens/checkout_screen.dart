import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/order_provider.dart';
import '../utils/app_theme.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  // Each step gets its own form key so validation is per-step
  final _deliveryKey = GlobalKey<FormState>();
  final _paymentKey = GlobalKey<FormState>();

  // Delivery
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _zipCtrl = TextEditingController();

  // Payment
  final _cardCtrl = TextEditingController();
  final _expiryCtrl = TextEditingController();
  final _cvvCtrl = TextEditingController();

  bool _isPlacing = false;
  int _currentStep = 0;

  @override
  void initState() {
    super.initState();
    // Pre-fill name & email from signed-in user
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = context.read<AuthProvider>().user;
      if (user != null) {
        _nameCtrl.text = user.name;
        _emailCtrl.text = user.email;
      }
    });
  }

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

  // ── step navigation with per-step validation ──────────────────────────────

  void _onStepContinue() {
    if (_currentStep == 0) {
      // Validate delivery form before moving to payment
      if (_deliveryKey.currentState!.validate()) {
        setState(() => _currentStep = 1);
      }
    } else if (_currentStep == 1) {
      // Validate payment form before moving to review
      if (_paymentKey.currentState!.validate()) {
        setState(() => _currentStep = 2);
      }
    } else {
      // On review step — place the order
      _placeOrder();
    }
  }

  void _onStepCancel() {
    if (_currentStep > 0) setState(() => _currentStep--);
  }

  // ── place order ───────────────────────────────────────────────────────────

  Future<void> _placeOrder() async {
    setState(() => _isPlacing = true);

    final cart = context.read<CartProvider>();

    // Simulate network call
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;

    // Build full delivery address string
    final deliveryAddress =
        '${_nameCtrl.text.trim()}, ${_addressCtrl.text.trim()}, '
        '${_cityCtrl.text.trim()} ${_zipCtrl.text.trim()}';

    // Save order to OrderProvider
    context.read<OrderProvider>().placeOrder(
          items: cart.items.toList(),
          deliveryAddress: deliveryAddress,
          total: cart.total,
        );

    // Clear the cart
    cart.clearCart();

    setState(() => _isPlacing = false);

    _showSuccessDialog();
  }

  // ── success dialog ────────────────────────────────────────────────────────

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
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_rounded,
                  color: AppColors.success, size: 36),
            ),
            const SizedBox(height: 16),
            const Text(
              'Order Placed!',
              style: TextStyle(
                color: AppColors.accentBright,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "Your order has been confirmed.\nYou can track it in My Orders.",
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted, height: 1.5),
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

  // ── build ─────────────────────────────────────────────────────────────────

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
      body: Stepper(
        currentStep: _currentStep,
        onStepTapped: (s) {
          // Only allow tapping back to completed steps
          if (s < _currentStep) setState(() => _currentStep = s);
        },
        onStepContinue: _onStepContinue,
        onStepCancel: _onStepCancel,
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
    );
  }

  // ── Step 1: Delivery ──────────────────────────────────────────────────────

  Widget _buildDeliveryStep() {
    return Form(
      key: _deliveryKey,
      child: Column(
        children: [
          _field(
            _nameCtrl,
            'Full Name',
            Icons.person_outline,
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Name is required' : null,
          ),
          const SizedBox(height: 12),
          _field(
            _emailCtrl,
            'Email Address',
            Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: (v) =>
                (v != null && v.contains('@')) ? null : 'Enter a valid email',
          ),
          const SizedBox(height: 12),
          _field(
            _addressCtrl,
            'Street Address',
            Icons.location_on_outlined,
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Address is required' : null,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: _field(
                  _cityCtrl,
                  'City',
                  Icons.location_city_outlined,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'City is required'
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _field(
                  _zipCtrl,
                  'ZIP',
                  Icons.pin_outlined,
                  keyboardType: TextInputType.number,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Step 2: Payment ───────────────────────────────────────────────────────

  Widget _buildPaymentStep() {
    return Form(
      key: _paymentKey,
      child: Column(
        children: [
          // Card type hint chips
          Row(
            children: ['Visa', 'Mastercard', 'Amex'].map((brand) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(brand,
                      style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.muted,
                          fontWeight: FontWeight.w500)),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          _field(
            _cardCtrl,
            'Card Number',
            Icons.credit_card_outlined,
            keyboardType: TextInputType.number,
            validator: (v) => (v != null && v.trim().length >= 16)
                ? null
                : 'Enter a valid 16-digit card number',
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _field(
                  _expiryCtrl,
                  'MM / YY',
                  Icons.date_range_outlined,
                  keyboardType: TextInputType.datetime,
                  validator: (v) =>
                      (v != null && v.trim().isNotEmpty) ? null : 'Required',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _field(
                  _cvvCtrl,
                  'CVV',
                  Icons.lock_outline,
                  keyboardType: TextInputType.number,
                  validator: (v) => (v != null && v.trim().length >= 3)
                      ? null
                      : 'Invalid CVV',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Secure badge
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_outline, size: 13, color: AppColors.muted),
              const SizedBox(width: 5),
              Text('Payments are encrypted & secure',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }

  // ── Step 3: Review ────────────────────────────────────────────────────────

  Widget _buildReviewStep(CartProvider cart) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Delivery summary
        _reviewSection(
          icon: Icons.location_on_outlined,
          title: 'Delivering to',
          child: Text(
            '${_nameCtrl.text}\n'
            '${_addressCtrl.text}, ${_cityCtrl.text} ${_zipCtrl.text}\n'
            '${_emailCtrl.text}',
            style: const TextStyle(
                color: AppColors.accent, fontSize: 13, height: 1.5),
          ),
        ),
        const SizedBox(height: 16),

        // Items summary
        _reviewSection(
          icon: Icons.shopping_bag_outlined,
          title: 'Items (${cart.itemCount})',
          child: Column(
            children: cart.items
                .map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            item.product.images.first,
                            width: 52,
                            height: 52,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: 52,
                              height: 52,
                              color: AppColors.surfaceElevated,
                              child: const Icon(Icons.image_not_supported,
                                  color: AppColors.muted, size: 18),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.product.name,
                                  style: const TextStyle(
                                      color: AppColors.accentBright,
                                      fontWeight: FontWeight.w500,
                                      fontSize: 13)),
                              Text(
                                '${item.selectedSize} · ${item.selectedColor} · ×${item.quantity}',
                                style: const TextStyle(
                                    color: AppColors.muted, fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '\$${item.totalPrice.toStringAsFixed(2)}',
                          style: const TextStyle(
                              color: AppColors.accentBright,
                              fontWeight: FontWeight.w600,
                              fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 16),

        // Price breakdown
        _reviewSection(
          icon: Icons.receipt_outlined,
          title: 'Price breakdown',
          child: Column(
            children: [
              _priceRow('Subtotal', cart.subtotal),
              const SizedBox(height: 6),
              _priceRow('Shipping', cart.shipping),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Divider(color: AppColors.border),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total',
                      style: TextStyle(
                          color: AppColors.accentBright,
                          fontWeight: FontWeight.w700,
                          fontSize: 16)),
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
          ),
        ),
      ],
    );
  }

  Widget _reviewSection({
    required IconData icon,
    required String title,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.muted, size: 15),
              const SizedBox(width: 6),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.muted,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _priceRow(String label, double amount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(color: AppColors.muted, fontSize: 13)),
        Text('\$${amount.toStringAsFixed(2)}',
            style: const TextStyle(color: AppColors.accent, fontSize: 13)),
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
