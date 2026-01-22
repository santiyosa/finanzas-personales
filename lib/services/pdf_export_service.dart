import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:finanzas_app/models/transaction.dart';
import 'package:finanzas_app/services/file_manager_service.dart';

class PDFExportService {
  static final NumberFormat _currencyFormatter = NumberFormat.currency(
    locale: 'es_CO',
    symbol: '\$ ',
    decimalDigits: 0,
  );

  static String _formatCurrency(double amount) {
    return _currencyFormatter.format(amount).replaceAll(',', '.');
  }

  static Future<String> exportTransactions({
    required List<Transaction> transactions,
    String? fileName,
    String? title,
  }) async {
    final pdf = pw.Document();
    
    // Calcular totales
    final totalAmount = transactions.fold<double>(0.0, (sum, transaction) => sum + transaction.monto);
    final dateRange = transactions.isNotEmpty
        ? '${DateFormat('dd/MM/yyyy').format(transactions.last.fecha)} - ${DateFormat('dd/MM/yyyy').format(transactions.first.fecha)}'
        : 'Sin fechas';

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (context) => _buildHeader(title ?? 'Reporte de Transacciones'),
        footer: (context) => _buildFooter(context),
        build: (context) => [
          // Información del reporte
          _buildReportInfo(
            totalTransactions: transactions.length,
            totalAmount: totalAmount,
            dateRange: dateRange,
          ),
          
          pw.SizedBox(height: 20),
          
          // Tabla de transacciones
          _buildTransactionTable(transactions),
        ],
      ),
    );

    // Guardar archivo usando FileManagerService
    final finalFileName = fileName ?? 
        'transacciones_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.pdf';
    
    final filePath = await FileManagerService.saveFileToDownloads(
      bytes: await pdf.save(),
      fileName: finalFileName,
    );

    return filePath;
  }

  static Future<String> exportTransactionsWithChart({
    required List<Transaction> transactions,
    required Map<String, double> categorySummary,
    String? fileName,
    String? title,
  }) async {
    final pdf = pw.Document();
    
    final totalAmount = transactions.fold<double>(0.0, (sum, transaction) => sum + transaction.monto);
    final dateRange = transactions.isNotEmpty
        ? '${DateFormat('dd/MM/yyyy').format(transactions.last.fecha)} - ${DateFormat('dd/MM/yyyy').format(transactions.first.fecha)}'
        : 'Sin fechas';

    // Página 1: Resumen y gráfico
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            _buildHeader(title ?? 'Reporte Financiero'),
            
            pw.SizedBox(height: 20),
            
            // Información del reporte
            _buildReportInfo(
              totalTransactions: transactions.length,
              totalAmount: totalAmount,
              dateRange: dateRange,
            ),
            
            pw.SizedBox(height: 30),
            
            // Resumen por categorías
            _buildCategorySummary(categorySummary, totalAmount),
            
            pw.Expanded(child: pw.Container()),
            
            _buildFooter(context),
          ],
        ),
      ),
    );

    // Página 2: Detalle de transacciones
    if (transactions.isNotEmpty) {
      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          header: (context) => _buildHeader('Detalle de Transacciones'),
          footer: (context) => _buildFooter(context),
          build: (context) => [
            _buildTransactionTable(transactions),
          ],
        ),
      );
    }

    // Guardar archivo usando FileManagerService
    final finalFileName = fileName ?? 
        'reporte_completo_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.pdf';
    
    final filePath = await FileManagerService.saveFileToDownloads(
      bytes: await pdf.save(),
      fileName: finalFileName,
    );

    return filePath;
  }

  static pw.Widget _buildHeader(String title) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Finanzas Personales',
          style: pw.TextStyle(
            fontSize: 24,
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.blue,
          ),
        ),
        pw.SizedBox(height: 8),
        pw.Text(
          title,
          style: pw.TextStyle(
            fontSize: 18,
            fontWeight: pw.FontWeight.normal,
            color: PdfColors.grey700,
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          'Generado el ${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())}',
          style: const pw.TextStyle(
            fontSize: 12,
            color: PdfColors.grey600,
          ),
        ),
        pw.Divider(thickness: 2, color: PdfColors.blue),
      ],
    );
  }

  static pw.Widget _buildFooter(pw.Context context) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          'Finanzas App',
          style: const pw.TextStyle(
            fontSize: 10,
            color: PdfColors.grey600,
          ),
        ),
        pw.Text(
          'Página ${context.pageNumber}',
          style: const pw.TextStyle(
            fontSize: 10,
            color: PdfColors.grey600,
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildReportInfo({
    required int totalTransactions,
    required double totalAmount,
    required String dateRange,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        color: PdfColors.blue50,
        borderRadius: pw.BorderRadius.circular(8),
        border: pw.Border.all(color: PdfColors.blue200),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Resumen del Reporte',
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.blue800,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('Período:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  pw.Text(dateRange),
                  pw.SizedBox(height: 8),
                  pw.Text('Total de transacciones:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  pw.Text('$totalTransactions registros'),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text('Monto total:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  pw.Text(
                    _formatCurrency(totalAmount),
                    style: pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.green700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildCategorySummary(Map<String, double> categorySummary, double totalAmount) {
    if (categorySummary.isEmpty) {
      return pw.Container();
    }

    final sortedEntries = categorySummary.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Gastos por Categoría',
          style: pw.TextStyle(
            fontSize: 16,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 12),
        pw.Table(
          border: pw.TableBorder.all(color: PdfColors.grey300),
          children: [
            // Cabecera
            pw.TableRow(
              decoration: const pw.BoxDecoration(color: PdfColors.grey100),
              children: [
                pw.Padding(
                  padding: const pw.EdgeInsets.all(8),
                  child: pw.Text('Categoría', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                ),
                pw.Padding(
                  padding: const pw.EdgeInsets.all(8),
                  child: pw.Text('Monto', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                ),
                pw.Padding(
                  padding: const pw.EdgeInsets.all(8),
                  child: pw.Text('Porcentaje', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                ),
              ],
            ),
            // Datos
            ...sortedEntries.map((entry) {
              final percentage = totalAmount > 0 ? (entry.value / totalAmount) * 100 : 0.0;
              return pw.TableRow(
                children: [
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(8),
                    child: pw.Text(entry.key),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(8),
                    child: pw.Text(_formatCurrency(entry.value)),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(8),
                    child: pw.Text('${percentage.toStringAsFixed(1)}%'),
                  ),
                ],
              );
            }).toList(),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildTransactionTable(List<Transaction> transactions) {
    if (transactions.isEmpty) {
      return pw.Center(
        child: pw.Text(
          'No hay transacciones para mostrar',
          style: const pw.TextStyle(fontSize: 16, color: PdfColors.grey600),
        ),
      );
    }

    const int itemsPerPage = 15;
    final pages = <pw.Widget>[];

    for (int i = 0; i < transactions.length; i += itemsPerPage) {
      final endIndex = (i + itemsPerPage < transactions.length) 
          ? i + itemsPerPage 
          : transactions.length;
      final pageTransactions = transactions.sublist(i, endIndex);

      pages.add(_buildSingleTransactionTable(pageTransactions));
      
      if (endIndex < transactions.length) {
        pages.add(pw.SizedBox(height: 20));
      }
    }

    return pw.Column(children: pages);
  }

  static pw.Widget _buildSingleTransactionTable(List<Transaction> transactions) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300),
      columnWidths: {
        0: const pw.FixedColumnWidth(80),  // Fecha
        1: const pw.FlexColumnWidth(2),   // Descripción
        2: const pw.FlexColumnWidth(1),   // Categoría
        3: const pw.FlexColumnWidth(1),   // Método
        4: const pw.FixedColumnWidth(80), // Monto
      },
      children: [
        // Cabecera
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey100),
          children: [
            _buildTableCell('Fecha', isHeader: true),
            _buildTableCell('Descripción', isHeader: true),
            _buildTableCell('Categoría', isHeader: true),
            _buildTableCell('Método', isHeader: true),
            _buildTableCell('Monto', isHeader: true),
          ],
        ),
        // Datos
        ...transactions.map((transaction) => pw.TableRow(
          children: [
            _buildTableCell(DateFormat('dd/MM/yyyy').format(transaction.fecha)),
            _buildTableCell(transaction.descripcion),
            _buildTableCell(transaction.category?.nombre ?? 'N/A'),
            _buildTableCell(transaction.paymentMethod?.nombre ?? 'N/A'),
            _buildTableCell(_formatCurrency(transaction.monto)),
          ],
        )).toList(),
      ],
    );
  }

  static pw.Widget _buildTableCell(String text, {bool isHeader = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: isHeader ? 10 : 9,
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
        maxLines: isHeader ? 1 : 2,
        overflow: pw.TextOverflow.clip,
      ),
    );
  }
}