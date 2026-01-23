import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:finanzas_app/providers/theme_provider.dart';
import 'package:finanzas_app/screens/categories_screen.dart';
import 'package:finanzas_app/screens/payment_methods_screen.dart';
import 'package:finanzas_app/screens/privacy_security_screen.dart';
import 'package:finanzas_app/services/database_service.dart';
import 'package:finanzas_app/repositories/transaction_repository.dart';
import 'package:finanzas_app/services/excel_export_service.dart';
import 'package:finanzas_app/services/pdf_export_service.dart';

// Importar providers para invalidar después de limpiar datos
import 'package:finanzas_app/providers/transaction_provider.dart';
import 'package:finanzas_app/providers/category_provider.dart';
import 'package:finanzas_app/providers/payment_method_provider.dart';
import 'package:finanzas_app/screens/transaction_history_screen.dart'; // Para filteredTransactionsProvider
import 'package:finanzas_app/screens/dashboard_screen.dart'; // Para dashboardStatsProvider
import 'package:finanzas_app/screens/loans_screen.dart'; // Para loansProvider



class AdvancedConfigScreen extends ConsumerStatefulWidget {
  const AdvancedConfigScreen({super.key});

  @override
  ConsumerState<AdvancedConfigScreen> createState() => _AdvancedConfigScreenState();
}

class _AdvancedConfigScreenState extends ConsumerState<AdvancedConfigScreen> {
  @override
  Widget build(BuildContext context) {
    final currentTheme = ref.watch(themeNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 
                    MediaQuery.of(context).viewPadding.bottom + 16,
          ),
          children: [
            // Sección de Apariencia
            _buildSectionHeader('Apariencia', Icons.palette),
            const SizedBox(height: 8),
            _buildThemeCard(context, ref, currentTheme),
            
            const SizedBox(height: 32),
            
            // Sección de Gestión de Datos
            _buildSectionHeader('Gestión de Datos', Icons.storage),
            const SizedBox(height: 8),
            _buildDataManagementCards(context),
            
            const SizedBox(height: 32),
            
            // Sección de Aplicación
            _buildSectionHeader('Aplicación', Icons.info),
            const SizedBox(height: 8),
            _buildAppInfoCards(context),
            
            const SizedBox(height: 32),
            
            // Sección de Respaldo y Exportación
            _buildSectionHeader('Respaldo y Datos', Icons.backup),
            const SizedBox(height: 8),
            _buildBackupCards(context),
            
            // Espacio adicional para asegurar que el contenido sea completamente visible
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.blue, size: 24),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildThemeCard(BuildContext context, WidgetRef ref, ThemeMode currentTheme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.brightness_6,
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(width: 12),
                const Text(
                  'Tema de la Aplicación',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildThemeOption(
                    context: context,
                    ref: ref,
                    title: 'Sistema',
                    subtitle: 'Sigue el tema del dispositivo',
                    icon: Icons.phone_android,
                    themeMode: ThemeMode.system,
                    currentTheme: currentTheme,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildThemeOption(
                    context: context,
                    ref: ref,
                    title: 'Claro',
                    subtitle: 'Tema claro siempre',
                    icon: Icons.light_mode,
                    themeMode: ThemeMode.light,
                    currentTheme: currentTheme,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildThemeOption(
                    context: context,
                    ref: ref,
                    title: 'Oscuro',
                    subtitle: 'Tema oscuro siempre',
                    icon: Icons.dark_mode,
                    themeMode: ThemeMode.dark,
                    currentTheme: currentTheme,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeOption({
    required BuildContext context,
    required WidgetRef ref,
    required String title,
    required String subtitle,
    required IconData icon,
    required ThemeMode themeMode,
    required ThemeMode currentTheme,
  }) {
    final isSelected = currentTheme == themeMode;
    
    return GestureDetector(
      onTap: () => ref.read(themeNotifierProvider.notifier).setThemeMode(themeMode),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected 
              ? Theme.of(context).primaryColor.withOpacity(0.1)
              : Colors.transparent,
          border: Border.all(
            color: isSelected 
                ? Theme.of(context).primaryColor 
                : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected 
                  ? Theme.of(context).primaryColor 
                  : Colors.grey.shade600,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected 
                    ? Theme.of(context).primaryColor 
                    : null,
              ),
            ),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataManagementCards(BuildContext context) {
    return Column(
      children: [
        Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.green.withOpacity(0.1),
              child: const Icon(Icons.category, color: Colors.green),
            ),
            title: const Text(
              'Gestionar Categorías',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: const Text('Crear, editar y administrar categorías de gastos'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const CategoriesScreen(),
              ),
            ),
          ),
        ),
        Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.blue.withOpacity(0.1),
              child: const Icon(Icons.payment, color: Colors.blue),
            ),
            title: const Text(
              'Gestionar Métodos de Pago',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: const Text('Crear, editar y administrar métodos de pago'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const PaymentMethodsScreen(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAppInfoCards(BuildContext context) {
    return Column(
      children: [
        Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.purple.withOpacity(0.1),
              child: const Icon(Icons.info, color: Colors.purple),
            ),
            title: const Text(
              'Acerca de la App',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: const Text('Información de la aplicación'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => _showAboutDialog(context),
          ),
        ),
        Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.purple.withOpacity(0.1),
              child: const Icon(Icons.security, color: Colors.purple),
            ),
            title: const Text(
              'Privacidad y Seguridad',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: const Text('Configurar autenticación y protección'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const PrivacySecurityScreen(),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildBackupCards(BuildContext context) {
    return Column(
      children: [
        Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.teal.withOpacity(0.1),
              child: const Icon(Icons.download, color: Colors.teal),
            ),
            title: const Text(
              'Exportar Datos',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: const Text('Generar respaldo en Excel/PDF'),
            onTap: () => _showExportDialog(context),
          ),
        ),
        Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.red.withOpacity(0.1),
              child: const Icon(Icons.delete_sweep, color: Colors.red),
            ),
            title: const Text(
              'Limpiar Datos',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: const Text('Eliminar todos los datos de la aplicación'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => _showClearDataDialog(context),
          ),
        ),
      ],
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.account_balance_wallet, color: Theme.of(context).primaryColor),
            const SizedBox(width: 8),
            const Text('Finanzas App'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Versión 1.0.0'),
            SizedBox(height: 8),
            Text('Aplicación para gestión de finanzas personales'),
            SizedBox(height: 16),
            Text(
              'Características:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Text('• Crea Registro de gastos'),
            Text('• Crea Registro de Préstamos'),
            Text('• Agrega métodos de pago'),
            Text('• Agrega Categorías personalizables'),
            Text('• Visualiza tus gastos desde el dashboard'),
            Text('• Funcionamiento offline'),
            Text('• Usa filtros en el historial'),
            Text('• Exporta reportes cuando necesites'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }



  void _showExportDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.download, color: Theme.of(context).primaryColor),
            const SizedBox(width: 8),
            const Text('Exportar Datos'),
          ],
        ),
        content: const Text('Para exportar los datos, ve al Historial de Gastos y selecciona el botón de exportación, ubicado en la parte superior derecha.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  void _showClearDataDialog(BuildContext context) async {
    // Obtener conteos de datos actuales
    final dataCounts = await DatabaseService.getDataCounts();
    final totalTransactions = dataCounts['transactions'] ?? 0;
    final totalLoans = dataCounts['loans'] ?? 0;
    
    if (!mounted) return;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning, color: Colors.red),
            SizedBox(width: 8),
            Text('Eliminar Todos los Datos'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '⚠️ ESTA ACCIÓN ES IRREVERSIBLE',
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
            ),
            const SizedBox(height: 12),
            const Text('Se eliminarán TODOS los datos:'),
            const SizedBox(height: 8),
            Text('• $totalTransactions transacciones'),
            Text('• $totalLoans préstamos'),
            const Text('• Todas las categorías personalizadas'),
            const Text('• Todos los métodos de pago personalizados'),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue),
              ),
              child: const Text(
                '💡 Recomendación: Haz un respaldo antes de continuar',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _showBackupOptionsDialog(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            child: const Text('Hacer Respaldo Primero'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _showFinalConfirmationDialog(context);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  void _showBackupOptionsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.backup, color: Theme.of(context).primaryColor),
            const SizedBox(width: 8),
            const Text('Crear Respaldo'),
          ],
        ),
        content: const Text(
          'Selecciona el formato para crear tu respaldo de datos:',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              print('📊 Usuario seleccionó Excel backup');
              Navigator.of(context).pop();
              
              // Guardar referencia del context antes del await
              final currentContext = context;
              await _createFullBackup(currentContext, 'excel');
              print('📊 Excel backup completado, esperando antes de mostrar diálogo final');
              
              // Esperar un poco más para que el usuario vea la confirmación del backup
              await Future.delayed(const Duration(seconds: 2));
              
              // Usar mounted del StatefulWidget
              if (mounted) {
                print('📊 Mostrando diálogo final de confirmación');
                _showFinalConfirmationDialog(currentContext);
              }
            },
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.table_view, color: Colors.green),
                SizedBox(width: 4),
                Text('Excel'),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              print('📋 Usuario seleccionó PDF backup');
              Navigator.of(context).pop();
              
              // Guardar referencia del context antes del await
              final currentContext = context;
              await _createFullBackup(currentContext, 'pdf');
              print('📋 PDF backup completado, esperando antes de mostrar diálogo final');
              
              // Esperar un poco más para que el usuario vea la confirmación del backup
              await Future.delayed(const Duration(seconds: 2));
              
              // Usar mounted del StatefulWidget
              if (mounted) {
                print('📋 Mostrando diálogo final de confirmación');
                _showFinalConfirmationDialog(currentContext);
              }
            },
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.picture_as_pdf, color: Colors.red),
                SizedBox(width: 4),
                Text('PDF'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showFinalConfirmationDialog(BuildContext context) {
    print('🚨 Mostrando diálogo de confirmación final');
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.delete_forever, color: Colors.red),
            SizedBox(width: 8),
            Text('Confirmación Final'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '🚨 ÚLTIMA ADVERTENCIA',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.red),
            ),
            SizedBox(height: 12),
            Text(
              'Todos los datos serán eliminados PERMANENTEMENTE.',
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8),
            Text(
              'Esta acción NO se puede deshacer.',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              print('🗑️ Usuario confirmó eliminación de datos');
              Navigator.of(context).pop();
              await _clearAllData(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text(
              'SÍ, ELIMINAR TODO',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _createFullBackup(BuildContext context, String format) async {
    BuildContext? loadingDialogContext;
    
    print('🔄 Iniciando backup en formato: $format');
    try {
      // Mostrar diálogo de carga
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext dialogContext) {
          loadingDialogContext = dialogContext; // Guardar referencia del contexto del diálogo
          return AlertDialog(
            content: Row(
              children: [
                const CircularProgressIndicator(),
                const SizedBox(width: 16),
                Text('Creando respaldo completo en $format...'),
              ],
            ),
          );
        },
      );

      // Obtener todas las transacciones
      print('📊 Obteniendo transacciones...');
      final transactions = await TransactionRepository.getAll();
      print('📊 Transacciones obtenidas: ${transactions.length}');
      
      if (transactions.isEmpty) {
        print('⚠️ No hay transacciones para respaldar');
        if (loadingDialogContext != null && loadingDialogContext!.mounted) {
          Navigator.of(loadingDialogContext!).pop();
        }
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No hay datos para respaldar'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }

      print('💾 Generando archivo $format...');
      String filePath;
      if (format == 'excel') {
        final categorySummary = <String, double>{};
        for (final transaction in transactions) {
          final categoryName = transaction.category?.nombre ?? 'Sin categoría';
          categorySummary[categoryName] = (categorySummary[categoryName] ?? 0) + transaction.monto;
        }
        
        filePath = await ExcelExportService.exportTransactionsWithSummary(
          transactions: transactions,
          categorySummary: categorySummary,
          fileName: 'respaldo_completo_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.xlsx',
        );
      } else {
        final categorySummary = <String, double>{};
        for (final transaction in transactions) {
          final categoryName = transaction.category?.nombre ?? 'Sin categoría';
          categorySummary[categoryName] = (categorySummary[categoryName] ?? 0) + transaction.monto;
        }
        
        filePath = await PDFExportService.exportTransactionsWithChart(
          transactions: transactions,
          categorySummary: categorySummary,
          fileName: 'respaldo_completo_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.pdf',
          title: 'Respaldo Completo de Datos',
        );
      }

      print('✅ Archivo creado: $filePath');
      
      // Mantener el modal visible por más tiempo para que el usuario vea el progreso
      await Future.delayed(const Duration(seconds: 2));
      
      // Cerrar el modal de carga usando la referencia específica
      if (loadingDialogContext != null && loadingDialogContext!.mounted) {
        print('🚀 Cerrando modal de carga...');
        Navigator.of(loadingDialogContext!).pop();
      }
      
      // Agregar delay para asegurar que el modal se cierre
      await Future.delayed(const Duration(milliseconds: 500));
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Respaldo creado exitosamente: ${filePath.split('/').last}'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
            action: SnackBarAction(
              label: 'OK',
              textColor: Colors.white,
              onPressed: () {},
            ),
          ),
        );
      }
      
      print('✅ Backup completado exitosamente');
    } catch (error) {
      print('❌ Error en backup: $error');
      
      // Cerrar modal en caso de error
      if (loadingDialogContext != null && loadingDialogContext!.mounted) {
        Navigator.of(loadingDialogContext!).pop();
      }
      
      await Future.delayed(const Duration(milliseconds: 500));
      if (context.mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al crear respaldo: $error'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  Future<void> _clearAllData(BuildContext context) async {
    print('🗑️ Iniciando eliminación de todos los datos');
    try {
      // Mostrar diálogo de carga
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Text('Eliminando todos los datos...'),
            ],
          ),
        ),
      );

      // Limpiar todos los datos
      print('🧹 Ejecutando DatabaseService.clearAllData()');
      await DatabaseService.clearAllData();
      print('✅ Datos eliminados correctamente');

      // Invalidar todos los providers para forzar actualización
      print('🔄 Invalidando providers...');
      ref.invalidate(transactionProvider);
      ref.invalidate(currentMonthTransactionsProvider);
      ref.invalidate(currentMonthTotalProvider);
      ref.invalidate(monthlyExpensesByCategoryProvider);
      ref.invalidate(allCategoriesProvider);
      ref.invalidate(activeCategoriesProvider);
      ref.invalidate(allPaymentMethodsProvider);
      ref.invalidate(activePaymentMethodsProvider);
      ref.invalidate(filteredTransactionsProvider);
      ref.invalidate(dashboardStatsProvider);
      ref.invalidate(categoryChartDataProvider);
      ref.invalidate(loansProvider);
      ref.invalidate(pendingLoansProvider);
      ref.invalidate(loanStatsProvider);
      print('✅ Providers invalidados correctamente');

      if (context.mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Todos los datos han sido eliminados correctamente'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
        
        // Opcional: Navegar de vuelta al dashboard para refrescar la vista
        Navigator.of(context).pushNamedAndRemoveUntil(
          '/',
          (route) => false,
        );
      }
    } catch (error) {
      if (context.mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al eliminar datos: $error'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }
}