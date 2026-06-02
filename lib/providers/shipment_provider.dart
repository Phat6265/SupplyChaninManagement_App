import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/shipment.dart';
import '../services/shipment_service.dart';

class ShipmentState {
  final List<Shipment> shipments;
  final Shipment? selectedShipment;
  final bool isLoading;
  final String? error;
  final String? activeFilter; // null = all

  const ShipmentState({
    this.shipments = const [],
    this.selectedShipment,
    this.isLoading = false,
    this.error,
    this.activeFilter,
  });

  ShipmentState copyWith({
    List<Shipment>? shipments,
    Shipment? selectedShipment,
    bool? isLoading,
    String? error,
    String? activeFilter,
    bool clearError = false,
    bool clearSelected = false,
    bool clearFilter = false,
  }) {
    return ShipmentState(
      shipments: shipments ?? this.shipments,
      selectedShipment:
          clearSelected ? null : (selectedShipment ?? this.selectedShipment),
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      activeFilter: clearFilter ? null : (activeFilter ?? this.activeFilter),
    );
  }

  /// Filter shipments for current driver
  List<Shipment> forDriver(String driverId) {
    return shipments.where((s) => s.driverId == driverId).toList();
  }

  List<Shipment> get activeShipments =>
      shipments.where((s) => s.isActive).toList();

  int get pendingCount =>
      shipments.where((s) => s.status == ShipmentStatus.pending).length;

  int get inTransitCount =>
      shipments.where((s) => s.status == ShipmentStatus.inTransit).length;

  int get deliveredCount =>
      shipments.where((s) => s.status == ShipmentStatus.delivered).length;
}

class ShipmentNotifier extends StateNotifier<ShipmentState> {
  final ShipmentService _service;

  ShipmentNotifier(this._service) : super(const ShipmentState());

  Future<void> loadAll({int page = 1, int limit = 50}) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final shipments = await _service.getAll(page: page, limit: limit);
      state = state.copyWith(shipments: shipments, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadByStatus(String status) async {
    state = state.copyWith(isLoading: true, clearError: true, activeFilter: status);
    try {
      final shipments = await _service.getByStatus(status);
      state = state.copyWith(shipments: shipments, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadById(String id) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final shipment = await _service.getById(id);
      state = state.copyWith(selectedShipment: shipment, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> updateStatus(String id, ShipmentStatus status) async {
    try {
      final updated = await _service.updateStatus(id, status);
      // Update in list
      final updatedList = state.shipments.map((s) {
        return s.id == id ? updated : s;
      }).toList();
      state = state.copyWith(
        shipments: updatedList,
        selectedShipment:
            state.selectedShipment?.id == id ? updated : null,
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> updateLocation(
      String id, double latitude, double longitude) async {
    try {
      final updated = await _service.updateLocation(id, latitude, longitude);
      final updatedList = state.shipments.map((s) {
        return s.id == id ? updated : s;
      }).toList();
      state = state.copyWith(
        shipments: updatedList,
        selectedShipment:
            state.selectedShipment?.id == id ? updated : null,
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  void clearSelection() {
    state = state.copyWith(clearSelected: true);
  }
}

// ── Providers ──────────────────────────────────────────────────────────────
final shipmentServiceProvider = Provider((ref) => ShipmentService());

final shipmentProvider =
    StateNotifierProvider<ShipmentNotifier, ShipmentState>((ref) {
  return ShipmentNotifier(ref.read(shipmentServiceProvider));
});
