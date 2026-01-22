import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finanzas_app/models/payment_method.dart';
import 'package:finanzas_app/repositories/payment_method_repository.dart';

// Provider para obtener todos los métodos de pago (incluye inactivos)
final allPaymentMethodsProvider = FutureProvider<List<PaymentMethod>>((ref) async {
  return await PaymentMethodRepository.getAll();
});

// Provider para obtener solo métodos de pago activos
final activePaymentMethodsProvider = FutureProvider<List<PaymentMethod>>((ref) async {
  return await PaymentMethodRepository.getAllActive();
});

// Provider para manejar operaciones CRUD de métodos de pago
final paymentMethodNotifierProvider = StateNotifierProvider<PaymentMethodNotifier, AsyncValue<List<PaymentMethod>>>((ref) {
  return PaymentMethodNotifier();
});

class PaymentMethodNotifier extends StateNotifier<AsyncValue<List<PaymentMethod>>> {
  PaymentMethodNotifier() : super(const AsyncValue.loading()) {
    loadPaymentMethods();
  }

  Future<void> loadPaymentMethods() async {
    state = const AsyncValue.loading();
    try {
      final paymentMethods = await PaymentMethodRepository.getAll();
      state = AsyncValue.data(paymentMethods);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> createPaymentMethod({
    required String nombre,
    required String icono,
  }) async {
    try {
      await PaymentMethodRepository.create(PaymentMethod(
        nombre: nombre,
        tipo: 'General',
        icono: icono,
        color: '#2196F3',
      ));
      await loadPaymentMethods(); // Recargar lista
    } catch (error) {
      rethrow;
    }
  }

  Future<void> updatePaymentMethod({
    required int id,
    String? nombre,
    String? icono,
  }) async {
    try {
      // Obtener método de pago actual para mantener valores existentes
      final existingPaymentMethod = state.value?.firstWhere((pm) => pm.id == id);
      if (existingPaymentMethod != null) {
        await PaymentMethodRepository.update(PaymentMethod(
          id: id,
          nombre: nombre ?? existingPaymentMethod.nombre,
          tipo: existingPaymentMethod.tipo,
          icono: icono ?? existingPaymentMethod.icono,
          color: existingPaymentMethod.color,
          activo: existingPaymentMethod.activo,
          createdAt: existingPaymentMethod.createdAt,
        ));
      }
      await loadPaymentMethods(); // Recargar lista
    } catch (error) {
      rethrow;
    }
  }

  Future<void> togglePaymentMethodStatus(int id) async {
    try {
      final paymentMethods = state.value ?? [];
      final paymentMethod = paymentMethods.firstWhere((pm) => pm.id == id);
      
      if (paymentMethod.isActive) {
        await PaymentMethodRepository.deactivate(id);
      } else {
        await PaymentMethodRepository.activate(id);
      }
      
      await loadPaymentMethods(); // Recargar lista
    } catch (error) {
      rethrow;
    }
  }

  Future<bool> isPaymentMethodBeingUsed(int paymentMethodId) async {
    return await PaymentMethodRepository.isBeingUsed(paymentMethodId);
  }
}