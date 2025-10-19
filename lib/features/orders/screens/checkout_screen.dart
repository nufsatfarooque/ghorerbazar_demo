import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ghorerbazar_demo/features/cart/models/address_model.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../cart/providers/cart_provider.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/order_provider.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();

  final _cityController = TextEditingController();
  final _laneController = TextEditingController();
  final _buildingController = TextEditingController();
  final _additionalController = TextEditingController();
  final _phoneController = TextEditingController();

  final _currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    try {
      final profile = await ref.read(userProfileProvider.future);
      if (profile != null && profile.address != null) {
        // Make sure these fields exist in your profile model
        final address = profile.address as Address;
        _cityController.text = address.city;
        _laneController.text = address.lane;
        _buildingController.text = address.building;
        _additionalController.text = address.additionalInfo ?? '';
        _phoneController.text = profile.phone ?? '';
      }
    } catch (e) {
      debugPrint('Failed to load profile: $e');
    }
  }

  @override
  void dispose() {
    _cityController.dispose();
    _laneController.dispose();
    _buildingController.dispose();
    _additionalController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _handlePlaceOrder() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isProcessing = true);

    try {
      final createOrder = ref.read(createOrderProvider(null));
      final address = Address(
        city: _cityController.text.trim(),
        lane: _laneController.text.trim(),
        building: _buildingController.text.trim(),
        additionalInfo: _additionalController.text.trim().isEmpty
            ? null
            : _additionalController.text.trim(),
      );

      final order = await createOrder(
        address: address,
        phone: _phoneController.text.trim(),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Order placed successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        context.go('/orders/${order.id}');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to place order: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartItemsAsync = ref.watch(cartItemsProvider);
    final cartTotalAsync = ref.watch(cartTotalProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: cartItemsAsync.when(
        data: (items) {
          if (items.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.shopping_cart_outlined, size: 100),
                  const SizedBox(height: 16),
                  const Text('Your cart is empty'),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => context.go('/products'),
                    child: const Text('Browse Products'),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('Delivery Information',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 16),
                        ...[
                          {'label': 'Phone Number', 'controller': _phoneController, 'icon': Icons.phone_outlined},
                          {'label': 'City', 'controller': _cityController, 'icon': Icons.location_city_outlined},
                          {'label': 'Lane', 'controller': _laneController, 'icon': Icons.streetview_outlined},
                          {'label': 'Building', 'controller': _buildingController, 'icon': Icons.home_outlined},
                        ].map(
                          (field) => Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: TextFormField(
                              controller: field['controller'] as TextEditingController,
                              decoration: InputDecoration(
                                labelText: field['label'] as String,
                                prefixIcon: Icon(field['icon'] as IconData),
                              ),
                              validator: (value) =>
                                  (value == null || value.isEmpty) ? 'Please enter ${field['label'].toString().toLowerCase()}' : null,
                            ),
                          ),
                        ),
                        TextFormField(
                          controller: _additionalController,
                          decoration: const InputDecoration(
                            labelText: 'Additional Info (Optional)',
                            prefixIcon: Icon(Icons.notes_outlined),
                          ),
                        ),
                        const SizedBox(height: 32),
                        Text('Order Summary',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 16),
                        ...items.map((item) {
                          final product = item.product;
                          if (product == null) return const SizedBox.shrink();
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(child: Text('${product.name} x ${item.quantity}', maxLines: 2, overflow: TextOverflow.ellipsis)),
                                Text(_currencyFormat.format(item.totalPrice), style: const TextStyle(fontWeight: FontWeight.bold)),
                              ],
                            ),
                          );
                        }),
                        const Divider(height: 32),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Total', style: Theme.of(context).textTheme.titleLarge),
                            cartTotalAsync.when(
                              data: (total) => Text(_currencyFormat.format(total),
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary)),
                              loading: () => const CircularProgressIndicator(),
                              error: (_, __) => const Text('Error'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, -5))],
                ),
                child: SafeArea(
                  child: ElevatedButton(
                    onPressed: _isProcessing ? null : _handlePlaceOrder,
                    child: _isProcessing
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('Place Order'),
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: ${error.toString()}')),
      ),
    );
  }
}
