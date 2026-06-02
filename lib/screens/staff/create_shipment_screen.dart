import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/app_theme.dart';
import '../../models/product.dart';
import '../../providers/data_providers.dart';
import '../../services/shipment_service.dart';

/// Create Shipment screen — Staff creates a shipment from a Sales Order
class CreateShipmentScreen extends ConsumerStatefulWidget {
  const CreateShipmentScreen({super.key});

  @override
  ConsumerState<CreateShipmentScreen> createState() =>
      _CreateShipmentScreenState();
}

class _CreateShipmentScreenState
    extends ConsumerState<CreateShipmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  String? _selectedOriginWarehouseId;
  String? _selectedDestWarehouseId;
  final _notesController = TextEditingController();
  final List<_ShipmentItemEntry> _items = [];
  bool _isSubmitting = false;
  DateTime? _selectedEta;

  @override
  void dispose() {
    _codeController.dispose();
    _notesController.dispose();
    for (final item in _items) {
      item.dispose();
    }
    super.dispose();
  }

  void _addItem() {
    setState(() => _items.add(_ShipmentItemEntry()));
  }

  void _removeItem(int index) {
    setState(() {
      _items[index].dispose();
      _items.removeAt(index);
    });
  }

  Future<void> _pickEta() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.primary,
            surface: AppColors.surface,
          ),
        ),
        child: child!,
      ),
    );
    if (date != null) {
      setState(() => _selectedEta = date);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedOriginWarehouseId == null) {
      _showError('Please select origin warehouse');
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
      final service = ShipmentService();
      await service.createShipment(
        shipmentCode: _codeController.text.trim(),
        originWarehouseId: _selectedOriginWarehouseId!,
        destinationWarehouseId: _selectedDestWarehouseId,
        items: _items
            .map((item) => {
                  'productId': item.productId!,
                  'quantity': int.parse(item.qtyController.text),
                })
            .toList(),
        eta: _selectedEta,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Shipment created successfully'),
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
    final warehousesAsync = ref.watch(warehousesProvider);
    final productsAsync = ref.watch(productsProvider(null));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Create Shipment'),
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
                  color: AppColors.inTransit.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: AppColors.inTransit.withValues(alpha: 0.2)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.local_shipping_outlined,
                        color: AppColors.inTransit, size: 28),
                    SizedBox(width: 12),
                    Text(
                      'New Shipment',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.inTransit,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ── Shipment Code ──
              _buildLabel('Shipment Code'),
              const SizedBox(height: 6),
              TextFormField(
                controller: _codeController,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  hintText: 'e.g. SHP-20260528-001',
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),

              // ── Origin Warehouse ──
              _buildLabel('Origin Warehouse'),
              const SizedBox(height: 6),
              warehousesAsync.when(
                data: (warehouses) => DropdownButtonFormField<String>(
                  value: _selectedOriginWarehouseId,
                  decoration: const InputDecoration(
                      hintText: 'Select origin warehouse'),
                  dropdownColor: AppColors.surface,
                  style: const TextStyle(
                      color: AppColors.textPrimary, fontSize: 14),
                  isExpanded: true,
                  items: warehouses.map((w) {
                    return DropdownMenuItem(
                      value: w.id,
                      child: Text('${w.name} — ${w.location}',
                          overflow: TextOverflow.ellipsis),
                    );
                  }).toList(),
                  onChanged: (val) =>
                      setState(() => _selectedOriginWarehouseId = val),
                  validator: (v) => v == null ? 'Required' : null,
                ),
                loading: () => const LinearProgressIndicator(
                    color: AppColors.primary),
                error: (_, __) => const Text('Failed to load warehouses',
                    style: TextStyle(color: AppColors.error, fontSize: 12)),
              ),
              const SizedBox(height: 16),

              // ── Destination Warehouse (optional) ──
              _buildLabel('Destination Warehouse (optional)'),
              const SizedBox(height: 6),
              warehousesAsync.when(
                data: (warehouses) => DropdownButtonFormField<String>(
                  value: _selectedDestWarehouseId,
                  decoration: const InputDecoration(
                      hintText: 'Select destination (optional)'),
                  dropdownColor: AppColors.surface,
                  style: const TextStyle(
                      color: AppColors.textPrimary, fontSize: 14),
                  isExpanded: true,
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('None — direct to customer'),
                    ),
                    ...warehouses.map((w) {
                      return DropdownMenuItem(
                        value: w.id,
                        child: Text('${w.name} — ${w.location}',
                            overflow: TextOverflow.ellipsis),
                      );
                    }),
                  ],
                  onChanged: (val) =>
                      setState(() => _selectedDestWarehouseId = val),
                ),
                loading: () => const LinearProgressIndicator(
                    color: AppColors.primary),
                error: (_, __) => const Text('Failed to load warehouses',
                    style: TextStyle(color: AppColors.error, fontSize: 12)),
              ),
              const SizedBox(height: 16),

              // ── ETA ──
              _buildLabel('Estimated Arrival'),
              const SizedBox(height: 6),
              GestureDetector(
                onTap: _pickEta,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _selectedEta != null
                            ? '${_selectedEta!.day}/${_selectedEta!.month}/${_selectedEta!.year}'
                            : 'Tap to select date',
                        style: TextStyle(
                          color: _selectedEta != null
                              ? AppColors.textPrimary
                              : AppColors.textMuted,
                          fontSize: 14,
                        ),
                      ),
                      const Icon(Icons.calendar_today_outlined,
                          size: 18, color: AppColors.textMuted),
                    ],
                  ),
                ),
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
                    border:
                        Border.all(color: AppColors.border, width: 0.5),
                  ),
                  child: const Column(
                    children: [
                      Icon(Icons.add_box_outlined,
                          color: AppColors.textMuted, size: 32),
                      SizedBox(height: 8),
                      Text('Tap "Add Item" to add products',
                          style: TextStyle(
                              color: AppColors.textMuted, fontSize: 13)),
                    ],
                  ),
                ),

              ...productsAsync.when(
                data: (products) =>
                    _items.asMap().entries.map((entry) {
                  final i = entry.key;
                  final item = entry.value;
                  return _buildItemCard(i, item, products);
                }).toList(),
                loading: () => [
                  const LinearProgressIndicator(color: AppColors.primary)
                ],
                error: (_, __) => [
                  const Text('Failed to load products',
                      style: TextStyle(color: AppColors.error))
                ],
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
                      : const Icon(Icons.local_shipping_rounded,
                          color: Colors.white, size: 20),
                  label: const Text('Create Shipment',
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
      int index, _ShipmentItemEntry item, List<Product> products) {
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
          // Product dropdown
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
                child: Text('${p.name} (${p.sku})',
                    overflow: TextOverflow.ellipsis),
              );
            }).toList(),
            onChanged: (val) => setState(() => item.productId = val),
            validator: (v) => v == null ? 'Required' : null,
          ),
          const SizedBox(height: 10),
          // Quantity
          TextFormField(
            controller: item.qtyController,
            keyboardType: TextInputType.number,
            style: const TextStyle(
                color: AppColors.textPrimary, fontSize: 13),
            decoration: const InputDecoration(
              labelText: 'Quantity',
              isDense: true,
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Required';
              if (int.tryParse(v) == null || int.parse(v) <= 0) {
                return 'Must be positive';
              }
              return null;
            },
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

class _ShipmentItemEntry {
  String? productId;
  final TextEditingController qtyController =
      TextEditingController(text: '1');

  void dispose() {
    qtyController.dispose();
  }
}
