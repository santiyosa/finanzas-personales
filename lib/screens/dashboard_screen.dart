import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:finanzas_app/repositories/transaction_repository.dart';
import 'package:finanzas_app/repositories/loan_repository.dart';
import 'package:finanzas_app/screens/transaction_form_screen.dart';
import 'package:finanzas_app/screens/loan_form_screen.dart';
import 'package:finanzas_app/screens/loans_screen.dart';
import 'package:finanzas_app/screens/transaction_history_screen.dart';
import 'package:finanzas_app/screens/advanced_config_screen.dart';
import 'package:finanzas_app/utils/date_formatter.dart';

// Provider para estadísticas del dashboard
final dashboardStatsProvider =
    FutureProvider<Map<String, dynamic>>((ref) async {
  final now = DateTime.now();
  final startOfMonth = DateTime(now.year, now.month, 1);
  final endOfMonth = DateTime(now.year, now.month + 1, 0);

  final monthlyTotal = await TransactionRepository.getMonthlyExpenseTotal(
    startDate: startOfMonth,
    endDate: endOfMonth,
  );

  final loanStats = await LoanRepository.getStatistics();

  return {
    'monthlyTotal': monthlyTotal,
    'currentMonth': DateFormatter.formatMonthYear(now),
    'loanStats': loanStats,
  };
});

// Provider para datos del gráfico de categorías
final categoryChartDataProvider =
    FutureProvider<List<PieChartSectionData>>((ref) async {
  final now = DateTime.now();
  final startOfMonth = DateTime(now.year, now.month, 1);
  final endOfMonth = DateTime(now.year, now.month + 1, 0);

  final transactions = await TransactionRepository.getByDateRange(
    startOfMonth,
    endOfMonth,
  );

  // Agrupar por categoría
  final categoryTotals = <String, Map<String, dynamic>>{};

  for (final transaction in transactions) {
    final categoryName = transaction.category?.nombre ?? 'Sin categoría';
    final categoryColor = transaction.category?.color ?? '#9E9E9E';
    final categoryIcon = transaction.category?.icono ?? '💰';

    if (categoryTotals.containsKey(categoryName)) {
      categoryTotals[categoryName]!['total'] += transaction.monto;
    } else {
      categoryTotals[categoryName] = {
        'total': transaction.monto,
        'color': categoryColor,
        'icon': categoryIcon,
      };
    }
  }

  final total =
      categoryTotals.values.fold<double>(0, (sum, data) => sum + data['total']);

  if (total == 0) {
    return [];
  }

  final colors = [
    Colors.blue,
    Colors.red,
    Colors.green,
    Colors.orange,
    Colors.purple,
    Colors.teal,
    Colors.pink,
    Colors.indigo,
  ];

  int colorIndex = 0;
  return categoryTotals.entries.map((entry) {
    final percentage = (entry.value['total'] / total) * 100;
    final color = colors[colorIndex % colors.length];
    colorIndex++;

    return PieChartSectionData(
      color: color,
      value: entry.value['total'],
      title: percentage > 5 ? '${percentage.toStringAsFixed(1)}%' : '',
      radius: 60,
      titleStyle: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    );
  }).toList();
});

class DashboardScreen extends ConsumerWidget {
  DashboardScreen({super.key});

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
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(dashboardStatsProvider);
    final chartDataAsync = ref.watch(categoryChartDataProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Finanzas Personales'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AdvancedConfigScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: statsAsync.when(
        data: (stats) => chartDataAsync.when(
          data: (chartData) => RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(dashboardStatsProvider);
              ref.invalidate(categoryChartDataProvider);
            },
            child: _buildDashboardContent(context, stats, chartData, ref),
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                const Text('Error al cargar datos del gráfico'),
                Text('$error'),
                ElevatedButton(
                  onPressed: () => ref.invalidate(categoryChartDataProvider),
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              const Text('Error al cargar estadísticas'),
              Text('$error'),
              ElevatedButton(
                onPressed: () => ref.invalidate(dashboardStatsProvider),
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDashboardContent(
      BuildContext context,
      Map<String, dynamic> stats,
      List<PieChartSectionData> chartData,
      WidgetRef ref) {
    return SafeArea(
      child: ListView(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 
                  MediaQuery.of(context).viewPadding.bottom + 16,
        ),
        children: [
          // Saludo y fecha
          _buildHeader(),
          const SizedBox(height: 24),

          // Estadísticas principales
          _buildStatsSection(context, stats, chartData, ref),

          const SizedBox(height: 16),

          // Acciones rápidas
          _buildQuickActions(context, ref),

          const SizedBox(height: 24),

          // Navegación
          _buildNavigationSection(context, ref),
          
          // Espacio adicional para asegurar que el contenido sea completamente visible
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tu Resumen',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          DateFormatter.formatLong(DateTime.now()),
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildStatsSection(BuildContext context, Map<String, dynamic> stats,
      List<PieChartSectionData> chartData, WidgetRef ref) {
    return Column(
      children: [
        // Gasto mensual
        Card(
          elevation: 4,
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).primaryColor,
                  Theme.of(context).primaryColor.withOpacity(0.8),
                ],
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.trending_up,
                        color: Colors.white,
                        size: 28,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Gastos de ${stats['currentMonth']}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => _navigateToHistory(context, ref),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Ver historial',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              SizedBox(width: 4),
                              Icon(
                                Icons.arrow_forward_ios,
                                color: Colors.white,
                                size: 12,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _formatCurrency(stats['monthlyTotal']),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Gráfico de gastos por categoría
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.pie_chart, color: Colors.blue),
                    SizedBox(width: 8),
                    Text(
                      'Gastos por Categoría',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 220,
                  child: chartData.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.pie_chart_outline,
                                size: 48,
                                color: Colors.grey,
                              ),
                              SizedBox(height: 8),
                              Text(
                                'No hay gastos este mes',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        )
                      : PieChart(
                          PieChartData(
                            sections: chartData,
                            sectionsSpace: 2,
                            centerSpaceRadius: 50,
                            startDegreeOffset: -90,
                          ),
                        ),
                ),
                if (chartData.isNotEmpty) const SizedBox(height: 12),
                if (chartData.isNotEmpty) _buildChartLegend(chartData),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Estadísticas de préstamos
        _buildLoanStats(stats['loanStats']),
      ],
    );
  }

  Widget _buildLoanStats(Map<String, dynamic> loanStats) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            const Icon(
              Icons.schedule,
              color: Colors.orange,
              size: 20,
            ),
            const SizedBox(height: 6),
            const Text(
              'Préstamos Pendientes',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 2),
            Text(
              loanStats['totalPendingCount'].toString(),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.orange,
              ),
            ),
            const Text(
              'Dinero Prestado',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            Text(
              _formatCurrency(loanStats['totalPendingAmount']),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.orange,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartLegend(List<PieChartSectionData> chartData) {
    // Obtener las categorías del provider para mapear nombres
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _getCategoryData(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox.shrink();
        }

        final categoryData = snapshot.data!;
        final sortedData = List<PieChartSectionData>.from(chartData)
          ..sort((a, b) => b.value.compareTo(a.value));

        // Mostrar solo las top 3 categorías
        final topCategories = sortedData.take(3).toList();

        return Wrap(
          spacing: 12,
          runSpacing: 8,
          children: topCategories.asMap().entries.map((entry) {
            final index = entry.key;
            final section = entry.value;

            // Intentar obtener el nombre de la categoría
            String categoryName = 'Categoría ${index + 1}';
            if (index < categoryData.length) {
              categoryName = categoryData[index]['name'] ?? categoryName;
            }

            final percentage = (section.value /
                    chartData.fold<double>(
                        0, (sum, item) => sum + item.value)) *
                100;

            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: section.color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '$categoryName (${percentage.toStringAsFixed(0)}%)',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            );
          }).toList(),
        );
      },
    );
  }

  Future<List<Map<String, dynamic>>> _getCategoryData() async {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0);

    final transactions = await TransactionRepository.getByDateRange(
      startOfMonth,
      endOfMonth,
    );

    final categoryTotals = <String, double>{};

    for (final transaction in transactions) {
      final categoryName = transaction.category?.nombre ?? 'Sin categoría';
      categoryTotals[categoryName] =
          (categoryTotals[categoryName] ?? 0) + transaction.monto;
    }

    final sortedEntries = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return sortedEntries
        .map((entry) => {
              'name': entry.key,
              'value': entry.value,
            })
        .toList();
  }

  Widget _buildLoadingStats() {
    return Card(
      child: SizedBox(
        height: 120,
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      ),
    );
  }

  Widget _buildErrorStats(Object error, WidgetRef ref) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(Icons.error, size: 48, color: Colors.red),
            const SizedBox(height: 8),
            Text('Error al cargar datos: $error'),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => ref.invalidate(dashboardStatsProvider),
              child: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Mis acciones',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildQuickActionCard(
                context,
                'Nuevo Gasto',
                Icons.attach_money,
                Colors.red,
                () => _navigateToTransactionForm(context, ref),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildQuickActionCard(
                context,
                'Nuevo Préstamo',
                Icons.account_balance,
                Colors.red,
                () => _navigateToLoanForm(context, ref),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActionCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavigationSection(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Gestionable',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.list_alt),
                title: const Text('Historial de Gastos'),
                subtitle: const Text('Ver todos los gastos registrados'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => _navigateToHistory(context, ref),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.monetization_on),
                title: const Text('Gestionar Préstamos'),
                subtitle: const Text('Ver y administrar préstamos'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => _navigateToLoans(context, ref),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _navigateToTransactionForm(BuildContext context, WidgetRef ref) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const TransactionFormScreen(),
      ),
    );
    // Invalidar providers para refrescar la gráfica
    ref.invalidate(dashboardStatsProvider);
    ref.invalidate(categoryChartDataProvider);
  }

  void _navigateToLoanForm(BuildContext context, WidgetRef ref) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const LoanFormScreen(),
      ),
    );
    // Invalidar providers para refrescar las estadísticas
    ref.invalidate(dashboardStatsProvider);
    ref.invalidate(categoryChartDataProvider);
  }

  void _navigateToLoans(BuildContext context, WidgetRef ref) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const LoansScreen(),
      ),
    );
    // Invalidar providers para refrescar las estadísticas
    ref.invalidate(dashboardStatsProvider);
    ref.invalidate(categoryChartDataProvider);
  }

  void _navigateToHistory(BuildContext context, WidgetRef ref) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const TransactionHistoryScreen(),
      ),
    );
    // Invalidar providers para refrescar la gráfica
    ref.invalidate(dashboardStatsProvider);
    ref.invalidate(categoryChartDataProvider);
  }
}
