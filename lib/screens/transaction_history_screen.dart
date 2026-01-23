import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:finanzas_app/models/transaction.dart';
import 'package:finanzas_app/models/category.dart';
import 'package:finanzas_app/models/payment_method.dart';
import 'package:finanzas_app/providers/category_provider.dart';
import 'package:finanzas_app/providers/payment_method_provider.dart';
import 'package:finanzas_app/screens/transaction_form_screen.dart';
import 'package:finanzas_app/repositories/transaction_repository.dart';
import 'package:finanzas_app/services/excel_export_service.dart';
import 'package:finanzas_app/services/pdf_export_service.dart';
import 'package:finanzas_app/utils/date_formatter.dart';

// Estado para los filtros
class TransactionFilters {
  final DateTime? startDate;
  final DateTime? endDate;
  final Category? category;
  final PaymentMethod? paymentMethod;
  final String searchText;

  const TransactionFilters({
    this.startDate,
    this.endDate,
    this.category,
    this.paymentMethod,
    this.searchText = '',
  });

  TransactionFilters copyWith({
    DateTime? startDate,
    DateTime? endDate,
    Category? category,
    PaymentMethod? paymentMethod,
    String? searchText,
    bool clearStartDate = false,
    bool clearEndDate = false,
    bool clearCategory = false,
    bool clearPaymentMethod = false,
  }) {
    return TransactionFilters(
      startDate: clearStartDate ? null : startDate ?? this.startDate,
      endDate: clearEndDate ? null : endDate ?? this.endDate,
      category: clearCategory ? null : category ?? this.category,
      paymentMethod: clearPaymentMethod ? null : paymentMethod ?? this.paymentMethod,
      searchText: searchText ?? this.searchText,
    );
  }
}

// Provider para los filtros
final transactionFiltersProvider = StateNotifierProvider<TransactionFiltersNotifier, TransactionFilters>((ref) {
  return TransactionFiltersNotifier();
});

class TransactionFiltersNotifier extends StateNotifier<TransactionFilters> {
  TransactionFiltersNotifier() : super(_getDefaultFilters());

  static TransactionFilters _getDefaultFilters() {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0);
    
    return TransactionFilters(
      startDate: startOfMonth,
      endDate: endOfMonth,
      searchText: '',
    );
  }

  void updateFilters(TransactionFilters filters) {
    state = filters;
  }

  void clearFilters() {
    state = _getDefaultFilters(); // Volver a filtros por defecto en lugar de limpiar completamente
  }
}

// Provider para transacciones filtradas
final filteredTransactionsProvider = FutureProvider<List<Transaction>>((ref) async {
  final filters = ref.watch(transactionFiltersProvider);
  
  List<Transaction> transactions;
  
  // Obtener todas las transacciones primero
  if (filters.startDate != null && filters.endDate != null) {
    // Si hay rango de fechas, empezar con ese filtro
    transactions = await TransactionRepository.getByDateRange(
      filters.startDate!,
      filters.endDate!,
    );
  } else {
    // Si no hay filtro de fechas, obtener todas
    transactions = await TransactionRepository.getAll();
  }

  // Aplicar filtros adicionales usando AND (no OR)
  if (filters.category != null) {
    transactions = transactions.where((transaction) => 
        transaction.categoryId == filters.category!.id
    ).toList();
  }
  
  if (filters.paymentMethod != null) {
    transactions = transactions.where((transaction) => 
        transaction.paymentMethodId == filters.paymentMethod!.id
    ).toList();
  }

  // Filtrar por texto de búsqueda si existe
  if (filters.searchText.isNotEmpty) {
    transactions = transactions.where((transaction) =>
        transaction.descripcion.toLowerCase().contains(filters.searchText.toLowerCase())
    ).toList();
  }

  return transactions;
});

class TransactionHistoryScreen extends ConsumerStatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  ConsumerState<TransactionHistoryScreen> createState() => _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends ConsumerState<TransactionHistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _showFilters = false;

  // Formateo de montos (Pesos Colombianos)
  final NumberFormat _currencyFormatter = NumberFormat.currency(
    locale: 'es_CO',
    symbol: '\$ ',
    decimalDigits: 0,
  );

  String _formatCurrency(double amount) {
    return _currencyFormatter.format(amount).replaceAll(',', '.');
  }

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      final filters = ref.read(transactionFiltersProvider);
      ref.read(transactionFiltersProvider.notifier).updateFilters(
        filters.copyWith(searchText: _searchController.text),
      );
    });
  }

  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _getCurrentDateRange(),
      locale: const Locale('es', 'CO'),
    );

    if (picked != null) {
      final filters = ref.read(transactionFiltersProvider);
      ref.read(transactionFiltersProvider.notifier).updateFilters(
        filters.copyWith(
          startDate: picked.start,
          endDate: picked.end,
        ),
      );
    }
  }

  DateTimeRange? _getCurrentDateRange() {
    final filters = ref.read(transactionFiltersProvider);
    if (filters.startDate != null && filters.endDate != null) {
      return DateTimeRange(start: filters.startDate!, end: filters.endDate!);
    }
    return null;
  }

  void _clearFilters() {
    ref.read(transactionFiltersProvider.notifier).clearFilters();
    _searchController.clear();
    setState(() {
      _showFilters = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final transactionsAsync = ref.watch(filteredTransactionsProvider);
    final filters = ref.watch(transactionFiltersProvider);
    final categoriesAsync = ref.watch(activeCategoriesProvider);
    final paymentMethodsAsync = ref.watch(activePaymentMethodsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de Gastos'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(_showFilters ? Icons.filter_alt : Icons.filter_alt_outlined),
            onPressed: () => setState(() => _showFilters = !_showFilters),
          ),
          IconButton(
            icon: const Icon(Icons.file_download),
            onPressed: () => _showExportDialog(),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Barra de búsqueda
            Container(
              padding: const EdgeInsets.all(16),
              color: Theme.of(context).colorScheme.surface,
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Buscar por descripción...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surface,
                ),
              ),
            ),

            // Panel de filtros
            if (_showFilters) _buildFiltersPanel(categoriesAsync, paymentMethodsAsync),

            // Resumen de filtros activos
            if (_hasActiveFilters(filters)) _buildActiveFiltersChips(filters),

            // Lista de transacciones
            Expanded(
              child: transactionsAsync.when(
              data: (transactions) {
                if (transactions.isEmpty) {
                  return _buildEmptyState();
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(filteredTransactionsProvider);
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: transactions.length + 1, // +1 para el resumen
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return _buildSummaryCard(transactions);
                      }
                      return _buildTransactionCard(transactions[index - 1]);
                    },
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error, size: 64, color: Colors.red),
                    const SizedBox(height: 16),
                    Text('Error al cargar transacciones: $error'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => ref.invalidate(filteredTransactionsProvider),
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const TransactionFormScreen(),
            ),
          );

          if (result == true) {
            // Invalidar el provider para refrescar la lista
            ref.invalidate(filteredTransactionsProvider);
          }
        },
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildFiltersPanel(AsyncValue<List<Category>> categoriesAsync, AsyncValue<List<PaymentMethod>> paymentMethodsAsync) {
    final filters = ref.watch(transactionFiltersProvider);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: Theme.of(context).dividerColor,
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          // Filtro por fecha
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _selectDateRange,
                  icon: const Icon(Icons.date_range),
                  label: Text(
                    filters.startDate != null && filters.endDate != null
                        ? '${DateFormat('dd/MM/yyyy').format(filters.startDate!)} - ${DateFormat('dd/MM/yyyy').format(filters.endDate!)}'
                        : 'Seleccionar fechas',
                  ),
                ),
              ),
              if (filters.startDate != null || filters.endDate != null)
                IconButton(
                  onPressed: () {
                    final updatedFilters = filters.copyWith(
                      clearStartDate: true,
                      clearEndDate: true,
                    );
                    ref.read(transactionFiltersProvider.notifier).updateFilters(updatedFilters);
                  },
                  icon: const Icon(Icons.clear),
                ),
            ],
          ),

          const SizedBox(height: 8),

          // Filtros por categoría y método de pago
          Row(
            children: [
              // Filtro por categoría
              Expanded(
                child: categoriesAsync.when(
                  data: (categories) => DropdownButtonFormField<Category>(
                    initialValue: filters.category,
                    isExpanded: true,
                    menuMaxHeight: 300,
                    decoration: const InputDecoration(
                      labelText: 'Categoría',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('Todas las categorías'),
                      ),
                      ...categories.map((category) => DropdownMenuItem(
                        value: category,
                        child: Row(
                          children: [
                            Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                color: Color(int.parse(category.color.replaceAll('#', '0xFF'))),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Center(
                                child: Text(
                                  category.icono,
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                category.nombre,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      )),
                    ],
                    onChanged: (category) {
                      final updatedFilters = category == null
                          ? filters.copyWith(clearCategory: true)
                          : filters.copyWith(category: category);
                      ref.read(transactionFiltersProvider.notifier).updateFilters(updatedFilters);
                    },
                  ),
                  loading: () => const SizedBox(
                    height: 56,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (error, stack) => const SizedBox(
                    height: 56,
                    child: Center(child: Text('Error')),
                  ),
                ),
              ),

              const SizedBox(width: 8),

              // Filtro por método de pago
              Expanded(
                child: paymentMethodsAsync.when(
                  data: (paymentMethods) => DropdownButtonFormField<PaymentMethod>(
                    initialValue: filters.paymentMethod,
                    isExpanded: true,
                    menuMaxHeight: 300,
                    decoration: const InputDecoration(
                      labelText: 'Método de Pago',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('Todos los métodos'),
                      ),
                      ...paymentMethods.map((method) => DropdownMenuItem(
                        value: method,
                        child: Text(
                          method.nombre,
                          overflow: TextOverflow.ellipsis,
                        ),
                      )),
                    ],
                    onChanged: (paymentMethod) {
                      final updatedFilters = paymentMethod == null
                          ? filters.copyWith(clearPaymentMethod: true)
                          : filters.copyWith(paymentMethod: paymentMethod);
                      ref.read(transactionFiltersProvider.notifier).updateFilters(updatedFilters);
                    },
                  ),
                  loading: () => const SizedBox(
                    height: 56,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (error, stack) => const SizedBox(
                    height: 56,
                    child: Center(child: Text('Error')),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Botón limpiar filtros
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _clearFilters,
              icon: const Icon(Icons.clear_all),
              label: const Text('Limpiar Filtros'),
            ),
          ),
        ],
      ),
    );
  }

  bool _hasActiveFilters(TransactionFilters filters) {
    return filters.startDate != null ||
        filters.endDate != null ||
        filters.category != null ||
        filters.paymentMethod != null ||
        filters.searchText.isNotEmpty;
  }

  Widget _buildActiveFiltersChips(TransactionFilters filters) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          if (filters.startDate != null && filters.endDate != null)
            Chip(
              label: Text('${DateFormat('dd/MM/yyyy').format(filters.startDate!)} - ${DateFormat('dd/MM/yyyy').format(filters.endDate!)}'),
              deleteIcon: const Icon(Icons.close, size: 18),
              onDeleted: () {
                final updatedFilters = filters.copyWith(
                  clearStartDate: true,
                  clearEndDate: true,
                );
                ref.read(transactionFiltersProvider.notifier).updateFilters(updatedFilters);
              },
            ),
          if (filters.category != null)
            Chip(
              label: Text(filters.category!.nombre),
              deleteIcon: const Icon(Icons.close, size: 18),
              onDeleted: () {
                final updatedFilters = filters.copyWith(clearCategory: true);
                ref.read(transactionFiltersProvider.notifier).updateFilters(updatedFilters);
              },
            ),
          if (filters.paymentMethod != null)
            Chip(
              label: Text(filters.paymentMethod!.nombre),
              deleteIcon: const Icon(Icons.close, size: 18),
              onDeleted: () {
                final updatedFilters = filters.copyWith(clearPaymentMethod: true);
                ref.read(transactionFiltersProvider.notifier).updateFilters(updatedFilters);
              },
            ),
          if (filters.searchText.isNotEmpty)
            Chip(
              label: Text('Búsqueda: "${filters.searchText}"'),
              deleteIcon: const Icon(Icons.close, size: 18),
              onDeleted: () {
                _searchController.clear();
              },
            ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(List<Transaction> transactions) {
    final total = transactions.fold<double>(0.0, (sum, transaction) => sum + transaction.monto);
    final count = transactions.length;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              Icons.summarize,
              color: Theme.of(context).primaryColor,
              size: 32,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Resumen',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '$count transacciones • ${_formatCurrency(total)}',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionCard(Transaction transaction) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: transaction.category != null
              ? Color(int.parse(transaction.category!.color.replaceAll('#', '0xFF'))).withOpacity(0.2)
              : Theme.of(context).colorScheme.surfaceContainerHighest,
          child: Text(
            transaction.category?.icono ?? '💰',
            style: const TextStyle(fontSize: 20),
          ),
        ),
        title: Text(
          transaction.descripcion,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${transaction.category?.nombre ?? 'Sin categoría'} • ${transaction.paymentMethod?.nombre ?? 'Sin método'}',
            ),
            Text(
              DateFormatter.formatCompact(transaction.fecha),
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _formatCurrency(transaction.monto),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') {
                  _editTransaction(transaction);
                } else if (value == 'delete') {
                  _deleteTransaction(transaction);
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem<String>(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit, size: 20),
                      SizedBox(width: 8),
                      Text('Editar'),
                    ],
                  ),
                ),
                const PopupMenuItem<String>(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, size: 20, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Eliminar', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        onTap: () => _editTransaction(transaction),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 64,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 16),
          Text(
            'No hay transacciones',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Las transacciones aparecerán aquí cuando las registres',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
        ],
      ),
    );
  }

  void _editTransaction(Transaction transaction) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => TransactionFormScreen(transaction: transaction),
      ),
    );

    if (result == true) {
      ref.invalidate(filteredTransactionsProvider);
    }
  }

  void _deleteTransaction(Transaction transaction) async {
    final bool? confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Transacción'),
        content: Text(
          '¿Estás seguro de eliminar "${transaction.descripcion}"?\n\n'
          'Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      try {
        await TransactionRepository.delete(transaction.id!);
        ref.invalidate(filteredTransactionsProvider);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Transacción "${transaction.descripcion}" eliminada'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error al eliminar transacción: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  void _showExportDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Exportar Datos'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.table_view, color: Colors.green),
              title: const Text('Exportar como Excel'),
              subtitle: const Text('Archivo .xlsx'),
              onTap: () {
                Navigator.of(context).pop();
                _exportToExcel();
              },
            ),
            ListTile(
              leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
              title: const Text('Exportar como PDF'),
              subtitle: const Text('Archivo .pdf'),
              onTap: () {
                Navigator.of(context).pop();
                _exportToPDF();
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
  }

  void _exportToExcel() async {
    try {
      final transactionsAsync = ref.read(filteredTransactionsProvider);
      final transactions = transactionsAsync.when(
        data: (data) => data,
        loading: () => <Transaction>[],
        error: (error, stackTrace) => <Transaction>[],
      );
      
      if (transactions.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No hay transacciones para exportar')),
          );
        }
        return;
      }

      // Mostrar diálogo de carga
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const AlertDialog(
            content: Row(
              children: [
                CircularProgressIndicator(),
                SizedBox(width: 16),
                Text('Generando archivo Excel...'),
              ],
            ),
          ),
        );
      }

      // Preparar datos para resumen por categorías
      final categorySummary = <String, double>{};
      for (final transaction in transactions) {
        final categoryName = transaction.category?.nombre ?? 'Sin categoría';
        categorySummary[categoryName] = (categorySummary[categoryName] ?? 0) + transaction.monto;
      }

      final filePath = await ExcelExportService.exportTransactionsWithSummary(
        transactions: transactions,
        categorySummary: categorySummary,
      );

      if (mounted) {
        Navigator.of(context).pop(); // Cerrar diálogo de carga
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Excel guardado en Descargas: ${filePath.split('/').last}'),
            backgroundColor: Colors.green,
            action: SnackBarAction(
              label: 'OK',
              onPressed: () {},
            ),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop(); // Cerrar diálogo de carga si está abierto
        }
        String errorMessage = 'Error al exportar Excel: $error';
        if (error.toString().contains('Permisos de almacenamiento denegados')) {
          errorMessage = 'Necesitas dar permisos de almacenamiento para exportar archivos';
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  void _exportToPDF() async {
    try {
      final transactionsAsync = ref.read(filteredTransactionsProvider);
      final transactions = transactionsAsync.when(
        data: (data) => data,
        loading: () => <Transaction>[],
        error: (error, stackTrace) => <Transaction>[],
      );
      
      if (transactions.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No hay transacciones para exportar')),
          );
        }
        return;
      }

      // Mostrar diálogo de carga
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const AlertDialog(
            content: Row(
              children: [
                CircularProgressIndicator(),
                SizedBox(width: 16),
                Text('Generando archivo PDF...'),
              ],
            ),
          ),
        );
      }

      // Preparar datos para resumen por categorías
      final categorySummary = <String, double>{};
      for (final transaction in transactions) {
        final categoryName = transaction.category?.nombre ?? 'Sin categoría';
        categorySummary[categoryName] = (categorySummary[categoryName] ?? 0) + transaction.monto;
      }

      final filePath = await PDFExportService.exportTransactionsWithChart(
        transactions: transactions,
        categorySummary: categorySummary,
      );

      if (mounted) {
        Navigator.of(context).pop(); // Cerrar diálogo de carga
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('PDF guardado en Descargas: ${filePath.split('/').last}'),
            backgroundColor: Colors.green,
            action: SnackBarAction(
              label: 'OK',
              onPressed: () {},
            ),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop(); // Cerrar diálogo de carga si está abierto
        }
        String errorMessage = 'Error al exportar PDF: $error';
        if (error.toString().contains('Permisos de almacenamiento denegados')) {
          errorMessage = 'Necesitas dar permisos de almacenamiento para exportar archivos';
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}