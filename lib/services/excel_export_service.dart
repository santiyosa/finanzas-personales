import 'dart:io';
import 'package:excel/excel.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:finanzas_app/models/transaction.dart';
import 'package:finanzas_app/services/file_manager_service.dart';

class ExcelExportService {
  static Future<String> exportTransactions({
    required List<Transaction> transactions,
    String? fileName,
  }) async {
    final excel = Excel.createExcel();
    final sheet = excel['Transacciones'];

    // Configurar cabeceras
    final headers = [
      'Fecha',
      'Descripción',
      'Categoría',
      'Método de Pago',
      'Monto (COP)',
    ];

    // Agregar cabeceras
    for (int i = 0; i < headers.length; i++) {
      final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0));
      cell.value = TextCellValue(headers[i]);
    }

    // Agregar datos de transacciones
    for (int i = 0; i < transactions.length; i++) {
      final transaction = transactions[i];
      final rowIndex = i + 1;

      // Fecha
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIndex)).value = 
          TextCellValue(DateFormat('dd/MM/yyyy').format(transaction.fecha));

      // Descripción
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: rowIndex)).value = 
          TextCellValue(transaction.descripcion);

      // Categoría
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: rowIndex)).value = 
          TextCellValue(transaction.category?.nombre ?? 'Sin categoría');

      // Método de pago
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: rowIndex)).value = 
          TextCellValue(transaction.paymentMethod?.nombre ?? 'Sin método');

      // Monto
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: rowIndex)).value = 
          DoubleCellValue(transaction.monto);
    }

    // Agregar fila de total
    final totalRowIndex = transactions.length + 2;
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: totalRowIndex)).value = 
        TextCellValue('TOTAL:');
    
    final totalAmount = transactions.fold<double>(0.0, (sum, transaction) => sum + transaction.monto);
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: totalRowIndex)).value = 
        DoubleCellValue(totalAmount);

    // Guardar archivo usando FileManagerService
    final finalFileName = fileName ?? 
        'transacciones_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.xlsx';
    
    final filePath = await FileManagerService.saveFileToDownloads(
      bytes: excel.encode()!,
      fileName: finalFileName,
    );

    return filePath;
  }

  static Future<String> exportTransactionsWithSummary({
    required List<Transaction> transactions,
    required Map<String, double> categorySummary,
    String? fileName,
  }) async {
    final excel = Excel.createExcel();
    
    // Hoja de transacciones detalladas
    final transactionSheet = excel['Transacciones'];
    await _createTransactionSheet(transactionSheet, transactions);

    // Hoja de resumen por categorías
    final summarySheet = excel['Resumen por Categoría'];
    await _createSummarySheet(summarySheet, categorySummary);

    // Eliminar hoja por defecto
    excel.delete('Sheet1');

    // Guardar archivo usando FileManagerService
    final finalFileName = fileName ?? 
        'reporte_finanzas_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.xlsx';
    
    final filePath = await FileManagerService.saveFileToDownloads(
      bytes: excel.encode()!,
      fileName: finalFileName,
    );

    return filePath;
  }

  static Future<void> _createTransactionSheet(Sheet sheet, List<Transaction> transactions) async {
    // Configurar cabeceras
    final headers = ['Fecha', 'Descripción', 'Categoría', 'Método de Pago', 'Monto (COP)'];
    
    for (int i = 0; i < headers.length; i++) {
      final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0));
      cell.value = TextCellValue(headers[i]);
    }

    // Agregar transacciones
    for (int i = 0; i < transactions.length; i++) {
      final transaction = transactions[i];
      final rowIndex = i + 1;

      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIndex)).value = 
          TextCellValue(DateFormat('dd/MM/yyyy').format(transaction.fecha));
      
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: rowIndex)).value = 
          TextCellValue(transaction.descripcion);
      
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: rowIndex)).value = 
          TextCellValue(transaction.category?.nombre ?? 'Sin categoría');
      
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: rowIndex)).value = 
          TextCellValue(transaction.paymentMethod?.nombre ?? 'Sin método');
      
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: rowIndex)).value = 
          DoubleCellValue(transaction.monto);
    }
  }

  static Future<void> _createSummarySheet(Sheet sheet, Map<String, double> categorySummary) async {
    // Cabeceras del resumen
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 0)).value = 
        TextCellValue('Categoría');
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: 0)).value = 
        TextCellValue('Total (COP)');
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: 0)).value = 
        TextCellValue('Porcentaje');

    final totalAmount = categorySummary.values.fold<double>(0.0, (sum, amount) => sum + amount);
    
    int rowIndex = 1;
    for (final entry in categorySummary.entries) {
      // Categoría
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIndex)).value = 
          TextCellValue(entry.key);
      
      // Total
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: rowIndex)).value = 
          DoubleCellValue(entry.value);
      
      // Porcentaje
      final percentage = totalAmount > 0 ? (entry.value / totalAmount) * 100 : 0.0;
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: rowIndex)).value = 
          TextCellValue('${percentage.toStringAsFixed(1)}%');
      
      rowIndex++;
    }

    // Fila de total
    rowIndex++;
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIndex)).value = 
        TextCellValue('TOTAL');
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: rowIndex)).value = 
        DoubleCellValue(totalAmount);
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: rowIndex)).value = 
        TextCellValue('100.0%');
  }
}