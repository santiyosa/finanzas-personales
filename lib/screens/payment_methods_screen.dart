import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finanzas_app/providers/payment_method_provider.dart';
import 'package:finanzas_app/models/payment_method.dart';
import 'package:finanzas_app/screens/payment_method_form_screen.dart';

class PaymentMethodsScreen extends ConsumerWidget {
  const PaymentMethodsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paymentMethodsAsync = ref.watch(paymentMethodNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Medios de Pago'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: paymentMethodsAsync.when(
          data: (paymentMethods) => _buildPaymentMethodsList(context, ref, paymentMethods),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Colors.red[300],
                ),
                const SizedBox(height: 16),
                const Text(
                  'Error al cargar medios de pago',
                  style: TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 8),
                Text(
                  error.toString(),
                  style: TextStyle(color: Colors.grey[600]),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => ref.read(paymentMethodNotifierProvider.notifier).loadPaymentMethods(),
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const PaymentMethodFormScreen(),
            ),
          );
          // Recargar lista después de crear/editar
          ref.read(paymentMethodNotifierProvider.notifier).loadPaymentMethods();
        },
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildPaymentMethodsList(BuildContext context, WidgetRef ref, List<PaymentMethod> paymentMethods) {
    if (paymentMethods.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.payment,
              size: 64,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'No hay medios de pago creados',
              style: TextStyle(fontSize: 18),
            ),
            SizedBox(height: 8),
            Text(
              'Presiona + para agregar tu primer medio de pago',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 
                MediaQuery.of(context).viewPadding.bottom + 16,
      ),
      itemCount: paymentMethods.length,
      itemBuilder: (context, index) {
        final paymentMethod = paymentMethods[index];
        return _buildPaymentMethodCard(context, ref, paymentMethod);
      },
    );
  }

  Widget _buildPaymentMethodCard(BuildContext context, WidgetRef ref, PaymentMethod paymentMethod) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            _getIconData(paymentMethod.icono),
            color: Colors.blue,
            size: 24,
          ),
        ),
        title: Text(
          paymentMethod.nombre,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: paymentMethod.isActive ? Colors.black : Colors.grey,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              'Ícono: ${paymentMethod.icono}',
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              paymentMethod.isActive ? 'Activo' : 'Inactivo',
              style: TextStyle(
                color: paymentMethod.isActive ? Colors.green : Colors.red,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Switch para activar/desactivar
            Switch(
              value: paymentMethod.isActive,
              activeThumbColor: Colors.green,
              onChanged: (value) async {
                try {
                  await ref.read(paymentMethodNotifierProvider.notifier).togglePaymentMethodStatus(paymentMethod.id!);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        paymentMethod.isActive 
                          ? 'Medio de pago desactivado' 
                          : 'Medio de pago activado'
                      ),
                      backgroundColor: paymentMethod.isActive ? Colors.orange : Colors.green,
                    ),
                  );
                } catch (error) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error: $error'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
            ),
            
            // Botón de editar
            IconButton(
              onPressed: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => PaymentMethodFormScreen(paymentMethod: paymentMethod),
                  ),
                );
                // Recargar lista después de editar
                ref.read(paymentMethodNotifierProvider.notifier).loadPaymentMethods();
              },
              icon: const Icon(Icons.edit, color: Colors.blue),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getIconData(String iconName) {
    // Mapeo de nombres de iconos a IconData
    final iconMap = {
      'payments': Icons.payments,
      'credit_card': Icons.credit_card,
      'swap_horiz': Icons.swap_horiz,
      'account_balance_wallet': Icons.account_balance_wallet,
      'account_balance': Icons.account_balance,
      'money': Icons.money,
      'attach_money': Icons.attach_money,
      'payment': Icons.payment,
      // Agregar más iconos según necesidad
    };
    
    return iconMap[iconName] ?? Icons.payment;
  }
}