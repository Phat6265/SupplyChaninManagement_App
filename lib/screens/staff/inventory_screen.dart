import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/app_theme.dart';
import '../../providers/data_providers.dart';
import '../../widgets/common_widgets.dart';
import 'barcode_scanner_screen.dart';

/// Inventory screen — shows warehouse inventory and logs
class InventoryScreen extends ConsumerWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logsAsync = ref.watch(
        inventoryLogsProvider((productId: null, warehouseId: null)));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Inventory'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.invalidate(
                inventoryLogsProvider((productId: null, warehouseId: null))),
          ),
        ],
      ),
      body: logsAsync.when(
        data: (logs) {
          if (logs.isEmpty) {
            return const EmptyStateWidget(
              icon: Icons.inventory_outlined,
              title: 'No inventory logs',
              subtitle: 'Import or export stock to see activity',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: logs.length,
            itemBuilder: (context, index) {
              final log = logs[index];
              final isImport = log.actionType.value == 'import';
              final isExport = log.actionType.value == 'export';
              final color = isImport
                  ? AppColors.success
                  : isExport
                      ? AppColors.warning
                      : AppColors.info;
              final icon = isImport
                  ? Icons.add_box_outlined
                  : isExport
                      ? Icons.outbox_outlined
                      : Icons.tune_outlined;

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border, width: 0.5),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(icon, color: color, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            log.actionType.value.toUpperCase(),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: color,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            log.notes ?? 'Product: ${log.productId.substring(0, 8)}...',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${isImport ? '+' : isExport ? '-' : ''}${log.quantity}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: color,
                          ),
                        ),
                        if (log.createdAt != null)
                          Text(
                            '${log.createdAt!.day}/${log.createdAt!.month}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textMuted,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
        loading: () => const ShimmerLoading(itemCount: 5),
        error: (e, _) => ErrorStateWidget(
          message: 'Failed to load inventory logs',
          onRetry: () => ref.invalidate(
              inventoryLogsProvider((productId: null, warehouseId: null))),
        ),
      ),
    );
  }
}

/// Inventory action screen — import/export/adjust
class InventoryActionScreen extends ConsumerStatefulWidget {
  final String type; // 'import', 'export', 'adjust'
  const InventoryActionScreen({super.key, required this.type});

  @override
  ConsumerState<InventoryActionScreen> createState() =>
      _InventoryActionScreenState();
}

class _InventoryActionScreenState
    extends ConsumerState<InventoryActionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController();
  final _notesController = TextEditingController();
  bool _isSubmitting = false;

  String? _selectedProductId;
  String? _selectedWarehouseId;

  String get _title {
    switch (widget.type) {
      case 'import':
        return 'Import Stock';
      case 'export':
        return 'Export Stock';
      case 'adjust':
        return 'Adjust Stock';
      default:
        return 'Inventory';
    }
  }

  Color get _color {
    switch (widget.type) {
      case 'import':
        return AppColors.success;
      case 'export':
        return AppColors.warning;
      default:
        return AppColors.info;
    }
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedProductId == null || _selectedWarehouseId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select both product and warehouse'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final service = ref.read(inventoryServiceProvider);
      final qty = int.parse(_quantityController.text);

      switch (widget.type) {
        case 'import':
          await service.importStock(
            productId: _selectedProductId!,
            warehouseId: _selectedWarehouseId!,
            quantity: qty,
            notes: _notesController.text.isNotEmpty
                ? _notesController.text
                : null,
          );
          break;
        case 'export':
          await service.exportStock(
            productId: _selectedProductId!,
            warehouseId: _selectedWarehouseId!,
            quantity: qty,
            notes: _notesController.text.isNotEmpty
                ? _notesController.text
                : null,
          );
          break;
        case 'adjust':
          await service.adjustStock(
            productId: _selectedProductId!,
            warehouseId: _selectedWarehouseId!,
            quantity: qty,
            notes: _notesController.text.isNotEmpty
                ? _notesController.text
                : null,
          );
          break;
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Stock ${widget.type}ed successfully'),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsProvider(null));
    final warehousesAsync = ref.watch(warehousesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text(_title),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _color.withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    Icon(
                      widget.type == 'import'
                          ? Icons.add_box_outlined
                          : widget.type == 'export'
                              ? Icons.outbox_outlined
                              : Icons.tune_outlined,
                      color: _color,
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      _title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: _color,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Product Dropdown
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildLabel('Product'),
                  if (widget.type == 'import')
                    GestureDetector(
                      onTap: () async {
                        final barcode = await Navigator.push<String>(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const BarcodeScannerScreen()),
                        );
                        if (barcode != null && barcode.isNotEmpty && mounted) {
                          final service = ref.read(productServiceProvider);
                          final product = await service.getByBarcode(barcode);
                          if (product != null && mounted) {
                            setState(() => _selectedProductId = product.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Product found: ${product.name}'),
                                backgroundColor: AppColors.success,
                              ),
                            );
                          } else if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Product not found for this barcode'),
                                backgroundColor: AppColors.error,
                              ),
                            );
                          }
                        }
                      },
                      child: const Row(
                        children: [
                          Icon(Icons.qr_code_scanner, size: 16, color: AppColors.primary),
                          SizedBox(width: 4),
                          Text('Scan Barcode', style: TextStyle(color: AppColors.primary, fontSize: 13, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              productsAsync.when(
                data: (products) => DropdownButtonFormField<String>(
                  value: _selectedProductId,
                  decoration: const InputDecoration(
                    hintText: 'Select a product',
                  ),
                  dropdownColor: AppColors.surface,
                  style: const TextStyle(
                      color: AppColors.textPrimary, fontSize: 14),
                  isExpanded: true,
                  items: products.map((p) {
                    return DropdownMenuItem(
                      value: p.id,
                      child: Text(
                        '${p.name} (${p.sku})',
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (val) =>
                      setState(() => _selectedProductId = val),
                  validator: (v) => v == null ? 'Required' : null,
                ),
                loading: () => const LinearProgressIndicator(
                    color: AppColors.primary),
                error: (_, __) => const Text(
                  'Failed to load products',
                  style: TextStyle(color: AppColors.error, fontSize: 12),
                ),
              ),
              const SizedBox(height: 16),

              // Warehouse Dropdown
              _buildLabel('Warehouse'),
              const SizedBox(height: 6),
              warehousesAsync.when(
                data: (warehouses) => DropdownButtonFormField<String>(
                  value: _selectedWarehouseId,
                  decoration: const InputDecoration(
                    hintText: 'Select a warehouse',
                  ),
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
                error: (_, __) => const Text(
                  'Failed to load warehouses',
                  style: TextStyle(color: AppColors.error, fontSize: 12),
                ),
              ),
              const SizedBox(height: 16),

              // Quantity
              _buildLabel('Quantity'),
              const SizedBox(height: 6),
              TextFormField(
                controller: _quantityController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  hintText: 'Enter quantity',
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Required';
                  if (int.tryParse(v) == null || int.parse(v) <= 0) {
                    return 'Must be a positive number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Notes
              _buildLabel('Notes (optional)'),
              const SizedBox(height: 6),
              TextFormField(
                controller: _notesController,
                style: const TextStyle(color: AppColors.textPrimary),
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Enter notes...',
                ),
              ),
              const SizedBox(height: 32),

              // Submit
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _color,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          'Submit ${widget.type.toUpperCase()}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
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

