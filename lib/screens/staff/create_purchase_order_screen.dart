import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/app_theme.dart';
import '../../models/product.dart';
import '../../providers/data_providers.dart';

/// Create Purchase Order screen — select supplier, warehouse, add items
class CreatePurchaseOrderScreen extends ConsumerStatefulWidget {
  const CreatePurchaseOrderScreen({super.key});

  @override
  ConsumerState<CreatePurchaseOrderScreen> createState() =>
      _CreatePurchaseOrderScreenState();
}

class _CreatePurchaseOrderScreenState
    extends ConsumerState<CreatePurchaseOrderScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedSupplierId;
  String? _selectedWarehouseId;
  final _notesController = TextEditingController();
  final List<_POItemEntry> _items = [];
  bool _isSubmitting = false;

  double get _totalAmount =>
      _items.fold(0.0, (sum, item) => sum + item.totalPrice);

  @override
  void dispose() {
    _notesController.dispose();
    for (final item in _items) {
      item.dispose();
    }
    super.dispose();
  }

  void _addItem() {
    setState(() => _items.add(_POItemEntry()));
  }

  void _removeItem(int index) {
    setState(() {
      _items[index].dispose();
      _items.removeAt(index);
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedSupplierId == null) {
      _showError('Please select a supplier');
      return;
    }
    if (_selectedWarehouseId == null) {
      _showError('Please select a destination warehouse');
      return;
    }
    if (_items.isEmpty) {
      _showError('Please add at least one item');
      return;
    }
    for (final item in _items) {
      if (item.productId == null) {
        _showError('Please select a product for all items');
        return;
      }
    }

    setState(() => _isSubmitting = true);
    try {
      final service = ref.read(orderServiceProvider);
      await service.createPurchaseOrder(
        supplierId: _selectedSupplierId!,
        warehouseId: _selectedWarehouseId!,
        items: _items
            .map((item) => {
                  'productId': item.productId!,
                  'quantity': int.parse(item.qtyController.text),
                  'unitPrice': double.parse(item.priceController.text),
                })
            .toList(),
        notes: _notesController.text.isNotEmpty
            ? _notesController.text
            : null,
      );

      ref.invalidate(purchaseOrdersProvider(null));
      ref.invalidate(dashboardMetricsProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Purchase Order created successfully'),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      _showError('Error: $e');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.error),
    );
  }

  @override
  Widget build(BuildContext context) {
    final suppliersAsync = ref.watch(suppliersProvider);
    final warehousesAsync = ref.watch(warehousesProvider);
    final productsAsync = ref.watch(productsProvider(null));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Create Purchase Order'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ──
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.info.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: AppColors.info.withValues(alpha: 0.2)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.shopping_cart_outlined,
                        color: AppColors.info, size: 28),
                    SizedBox(width: 12),
                    Text(
                      'New Purchase Order',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.info,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ── Supplier Picker ──
              _buildLabel('Supplier'),
              const SizedBox(height: 6),
              suppliersAsync.when(
                data: (suppliers) => DropdownButtonFormField<String>(
                  value: _selectedSupplierId,
                  decoration: const InputDecoration(
                      hintText: 'Select a supplier'),
                  dropdownColor: AppColors.surface,
                  style: const TextStyle(
                      color: AppColors.textPrimary, fontSize: 14),
                  isExpanded: true,
                  items: suppliers.map((s) {
                    return DropdownMenuItem(
                      value: s.id,
                      child: Text(
                        '${s.name} (★${s.rating})',
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (val) =>
                      setState(() => _selectedSupplierId = val),
                  validator: (v) => v == null ? 'Required' : null,
                ),
                loading: () => const LinearProgressIndicator(
                    color: AppColors.primary),
                error: (_, __) => const Text('Failed to load suppliers',
                    style: TextStyle(color: AppColors.error, fontSize: 12)),
              ),
              const SizedBox(height: 16),

              // ── Warehouse Picker ──
              _buildLabel('Destination Warehouse'),
              const SizedBox(height: 6),
              warehousesAsync.when(
                data: (warehouses) => DropdownButtonFormField<String>(
                  value: _selectedWarehouseId,
                  decoration: const InputDecoration(
                      hintText: 'Select a warehouse'),
                  dropdownColor: AppColors.surface,
                  style: const TextStyle(
                      color: AppColors.textPrimary, fontSize: 14),
                  isExpanded: true,
                  items: warehouses.map((w) {
                    return DropdownMenuItem(
                      value: w.id,
                      child: Text(
                        '${w.name} — ${w.location}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (val) =>
                      setState(() => _selectedWarehouseId = val),
                  validator: (v) => v == null ? 'Required' : null,
                ),
                loading: () => const LinearProgressIndicator(
                    color: AppColors.primary),
                error: (_, __) => const Text('Failed to load warehouses',
                    style: TextStyle(color: AppColors.error, fontSize: 12)),
              ),
              const SizedBox(height: 24),

              // ── Items Section ──
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildLabel('Items'),
                  TextButton.icon(
                    onPressed: _addItem,
                    icon: const Icon(Icons.add_circle_outline,
                        size: 18, color: AppColors.primary),
                    label: const Text('Add Item',
                        style: TextStyle(
                            color: AppColors.primary, fontSize: 13)),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              if (_items.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border, width: 0.5),
                  ),
                  child: const Column(
                    children: [
                      Icon(Icons.add_shopping_cart_outlined,
                          color: AppColors.textMuted, size: 32),
                      SizedBox(height: 8),
                      Text('Tap "Add Item" to add products',
                          style: TextStyle(
                              color: AppColors.textMuted, fontSize: 13)),
                    ],
                  ),
                ),

              ...productsAsync.when(
                data: (products) => _items.asMap().entries.map((entry) {
                  final i = entry.key;
                  final item = entry.value;
                  return _buildItemCard(i, item, products);
                }).toList(),
                loading: () =>
                    [const LinearProgressIndicator(color: AppColors.primary)],
                error: (_, __) => [
                  const Text('Failed to load products',
                      style: TextStyle(color: AppColors.error))
                ],
              ),

              // ── Total ──
              if (_items.isNotEmpty) ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.info.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: AppColors.info.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Amount',
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary)),
                      Text(
                        '\$${_totalAmount.toStringAsFixed(2)}',
                        style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppColors.info),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),

              // ── Notes ──
              _buildLabel('Notes (optional)'),
              const SizedBox(height: 6),
              TextFormField(
                controller: _notesController,
                style: const TextStyle(color: AppColors.textPrimary),
                maxLines: 3,
                decoration: const InputDecoration(hintText: 'Enter notes...'),
              ),
              const SizedBox(height: 32),

              // ── Submit ──
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _isSubmitting ? null : _submit,
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.send_rounded,
                          color: Colors.white, size: 20),
                  label: const Text('Create Purchase Order',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildItemCard(
      int index, _POItemEntry item, List<Product> products) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Item ${index + 1}',
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary)),
              IconButton(
                onPressed: () => _removeItem(index),
                icon: const Icon(Icons.delete_outline,
                    color: AppColors.error, size: 18),
                constraints: const BoxConstraints(),
                padding: EdgeInsets.zero,
              ),
            ],
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: item.productId,
            decoration: const InputDecoration(
              hintText: 'Select product',
              isDense: true,
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
            dropdownColor: AppColors.surface,
            style: const TextStyle(
                color: AppColors.textPrimary, fontSize: 13),
            isExpanded: true,
            items: products.map((p) {
              return DropdownMenuItem(
                value: p.id,
                child: Text('${p.name} (\$${(p.price ?? 0).toStringAsFixed(2)})',
                    overflow: TextOverflow.ellipsis),
              );
            }).toList(),
            onChanged: (val) {
              setState(() {
                item.productId = val;
                if (val != null) {
                  final product = products.firstWhere((p) => p.id == val);
                  item.priceController.text =
                      (product.price ?? 0).toStringAsFixed(2);
                }
              });
            },
            validator: (v) => v == null ? 'Required' : null,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: item.qtyController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(
                      color: AppColors.textPrimary, fontSize: 13),
                  decoration: const InputDecoration(
                    labelText: 'Qty',
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                  ),
                  onChanged: (_) => setState(() {}),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Required';
                    if (int.tryParse(v) == null || int.parse(v) <= 0) {
                      return 'Invalid';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  controller: item.priceController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  style: const TextStyle(
                      color: AppColors.textPrimary, fontSize: 13),
                  decoration: const InputDecoration(
                    labelText: 'Unit Price',
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                  ),
                  onChanged: (_) => setState(() {}),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Required';
                    if (double.tryParse(v) == null) return 'Invalid';
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 70,
                child: Text(
                  '\$${item.totalPrice.toStringAsFixed(2)}',
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.info),
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.textSecondary,
      ),
    );
  }
}

class _POItemEntry {
  String? productId;
  final TextEditingController qtyController =
      TextEditingController(text: '1');
  final TextEditingController priceController =
      TextEditingController(text: '0.00');

  double get totalPrice {
    final qty = int.tryParse(qtyController.text) ?? 0;
    final price = double.tryParse(priceController.text) ?? 0;
    return qty * price;
  }

  void dispose() {
    qtyController.dispose();
    priceController.dispose();
  }
}
