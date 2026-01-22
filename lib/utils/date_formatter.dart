import 'package:intl/intl.dart';

class DateFormatter {
  static const String _locale = 'es_CO';
  
  // Formatters estándar
  static DateFormat get shortDate => DateFormat('dd/MM/yyyy');
  static DateFormat get longDate => _safeFormat('EEEE, dd MMMM yyyy');
  static DateFormat get monthYear => _safeFormat('MMMM yyyy');
  static DateFormat get dateTimeFile => DateFormat('yyyyMMdd_HHmmss');
  static DateFormat get dateTime => DateFormat('dd/MM/yyyy HH:mm');
  static DateFormat get compactDate => _safeFormat('EEEE, dd MMM yyyy');
  
  // Función auxiliar que maneja el locale de forma segura
  static DateFormat _safeFormat(String pattern) {
    try {
      return DateFormat(pattern, _locale);
    } catch (e) {
      // Si falla la localización, usar formato sin locale específico
      return DateFormat(pattern);
    }
  }
  
  // Métodos de conveniencia
  static String formatShort(DateTime date) => shortDate.format(date);
  static String formatLong(DateTime date) => longDate.format(date);
  static String formatMonthYear(DateTime date) => monthYear.format(date);
  static String formatDateTime(DateTime date) => dateTime.format(date);
  static String formatCompact(DateTime date) => compactDate.format(date);
  static String formatForFile(DateTime date) => dateTimeFile.format(date);
}