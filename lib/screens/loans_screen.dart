import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:finanzas_app/models/loan.dart';
import 'package:finanzas_app/repositories/loan_repository.dart';
import 'package:finanzas_app/screens/loan_form_screen.dart';
import 'package:finanzas_app/utils/date_formatter.dart';

// Provider para cargar préstamos
final loansProvider = FutureProvider<List<Loan>>((ref) async {
  return await LoanRepository.getAll();
});

// Provider para préstamos pendientes
final pendingLoansProvider = FutureProvider<List<Loan>>((ref) async {
  return await LoanRepository.getPending();
});

// Provider para estadísticas de préstamos
final loanStatsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  return await LoanRepository.getStatistics();
});

class LoansScreen extends ConsumerStatefulWidget {
  const LoansScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<LoansScreen> createState() => _LoansScreenState();
}

class _LoansScreenState extends ConsumerState<LoansScreen> {
  bool _showOnlyPending = true;

  // Formateo de montos (Pesos Colombianos)
  final NumberFormat _currencyFormatter = NumberFormat.currency(
    locale: 'es_CO',
    symbol: '\$ ',
    decimalDigits: 0,
  );

  String _formatCurrency(double amount) {
    return _currencyFormatter.format(amount).replaceAll(',', '.');
  }

  Future<void> _refreshLoans() async {
    ref.invalidate(loansProvider);
    ref.invalidate(pendingLoansProvider);
    ref.invalidate(loanStatsProvider);
  }

  Future<void> _marcarComoPagado(Loan loan) async {
    final bool? confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Pago'),
        content: Text(
          '¿Confirmas que ${loan.nombreDeudor} pagó \$${_formatCurrency(loan.monto)}?\n\n'
          'El préstamo se marcará como pagado y podrás verlo en la sección de "Pagados".',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Confirmar Pago'),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      try {
        await LoanRepository.markAsPaid(loan.id!);
        _refreshLoans();
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Préstamo de ${loan.nombreDeudor} marcado como pagado'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error al marcar como pagado: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _editarPrestamo(Loan loan) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => LoanFormScreen(loan: loan),
      ),
    );

    if (result == true) {
      _refreshLoans();
    }
  }

  @override
  Widget build(BuildContext context) {
    final loansAsync = _showOnlyPending 
        ? ref.watch(pendingLoansProvider)
        : ref.watch(loansProvider);
    final statsAsync = ref.watch(loanStatsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Préstamos'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshLoans,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshLoans,
        child: Column(
          children: [
            // Estadísticas
            statsAsync.when(
              data: (stats) => _buildStatsCard(stats),
              loading: () => const Card(
                margin: EdgeInsets.all(16),
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
              error: (error, stack) => Card(
                margin: const EdgeInsets.all(16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text('Error al cargar estadísticas: $error'),
                ),
              ),
            ),

            // Filtros
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  Expanded(
                    child: SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment<bool>(
                          value: true,
                          label: Text('Pendientes'),
                          icon: Icon(Icons.schedule),
                        ),
                        ButtonSegment<bool>(
                          value: false,
                          label: Text('Todos'),
                          icon: Icon(Icons.list),
                        ),
                      ],
                      selected: {_showOnlyPending},
                      onSelectionChanged: (Set<bool> newSelection) {
                        setState(() {
                          _showOnlyPending = newSelection.first;
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Lista de préstamos
            Expanded(
              child: loansAsync.when(
                data: (loans) {
                  if (loans.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.monetization_on_outlined,
                            size: 64,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _showOnlyPending 
                                ? 'No hay préstamos pendientes'
                                : 'No hay préstamos registrados',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Registra un nuevo préstamo usando el botón de abajo',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: loans.length,
                    itemBuilder: (context, index) => _buildLoanCard(loans[index]),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error, size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      Text('Error al cargar préstamos: $error'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _refreshLoans,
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
              builder: (context) => const LoanFormScreen(),
            ),
          );

          if (result == true) {
            _refreshLoans();
          }
        },
        backgroundColor: Colors.green,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildStatsCard(Map<String, dynamic> stats) {
    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Resumen de Préstamos',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    'Pendientes',
                    stats['totalPendingCount'].toString(),
                    _formatCurrency(stats['totalPendingAmount']),
                    Colors.orange,
                    Icons.schedule,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatItem(
                    'Pagados',
                    stats['totalPaidCount'].toString(),
                    _formatCurrency(stats['totalPaidAmount']),
                    Colors.green,
                    Icons.check_circle,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String title, String count, String amount, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            count,
            style: TextStyle(
              fontSize: 16,
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            amount,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoanCard(Loan loan) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: loan.estado == 'pendiente' 
                      ? Colors.orange.shade100
                      : Colors.green.shade100,
                  child: Icon(
                    loan.estado == 'pendiente' 
                        ? Icons.schedule 
                        : Icons.check_circle,
                    color: loan.estado == 'pendiente' 
                        ? Colors.orange
                        : Colors.green,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loan.nombreDeudor,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Prestado: ${DateFormatter.formatShort(loan.fechaPrestamo)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  _formatCurrency(loan.monto),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: loan.estado == 'pendiente' 
                        ? Colors.orange.shade700
                        : Colors.green.shade700,
                  ),
                ),
              ],
            ),
            
            if (loan.notas != null && loan.notas!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  loan.notas!,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade700,
                  ),
                ),
              ),
            ],

            const SizedBox(height: 12),
            
            // Acciones
            Row(
              children: [
                if (loan.estado == 'pendiente') ...[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _marcarComoPagado(loan),
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('Marcar como Pagado'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.green,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                IconButton(
                  onPressed: () => _editarPrestamo(loan),
                  icon: const Icon(Icons.edit),
                  tooltip: 'Editar préstamo',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}