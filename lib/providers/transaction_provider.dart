import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finanzas_app/models/transaction.dart';
import 'package:finanzas_app/repositories/transaction_repository.dart';

// Provider para todas las transacciones
final transactionProvider = FutureProvider<List<Transaction>>((ref) async {
  return await TransactionRepository.getAll();
});

// Provider para transacciones del mes actual
final currentMonthTransactionsProvider = FutureProvider<List<Transaction>>((ref) async {
  return await TransactionRepository.getCurrentMonthTransactions();
});

// Provider para el total del mes actual
final currentMonthTotalProvider = FutureProvider<double>((ref) async {
  return await TransactionRepository.getCurrentMonthTotal();
});

// Provider para gastos por categoría del mes actual
final monthlyExpensesByCategoryProvider = FutureProvider<Map<String, double>>((ref) async {
  final now = DateTime.now();
  final startOfMonth = DateTime(now.year, now.month, 1);
  final endOfMonth = DateTime(now.year, now.month + 1, 0);
  
  return await TransactionRepository.getAmountsByCategory(
    startDate: startOfMonth,
    endDate: endOfMonth,
  );
});

// Provider para transacciones por rango de fechas
final transactionsByDateRangeProvider = FutureProvider.family<List<Transaction>, Map<String, DateTime>>((ref, dateRange) async {
  return await TransactionRepository.getByDateRange(
    dateRange['startDate']!,
    dateRange['endDate']!,
  );
});

// Provider para transacciones por categoría
final transactionsByCategoryProvider = FutureProvider.family<List<Transaction>, int>((ref, categoryId) async {
  return await TransactionRepository.getByCategory(categoryId);
});

// Provider para transacciones por método de pago
final transactionsByPaymentMethodProvider = FutureProvider.family<List<Transaction>, int>((ref, paymentMethodId) async {
  return await TransactionRepository.getByPaymentMethod(paymentMethodId);
});