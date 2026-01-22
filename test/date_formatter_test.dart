import 'package:flutter_test/flutter_test.dart';
import 'package:finanzas_app/utils/date_formatter.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  group('DateFormatter Tests', () {
    setUpAll(() async {
      // Inicializar localización para testing
      await initializeDateFormatting('es_CO', null);
    });

    test('should format short date correctly', () {
      final date = DateTime(2026, 1, 20);
      final formatted = DateFormatter.formatShort(date);
      expect(formatted, equals('20/01/2026'));
    });

    test('should format date and time correctly', () {
      final date = DateTime(2026, 1, 20, 15, 30);
      final formatted = DateFormatter.formatDateTime(date);
      expect(formatted, equals('20/01/2026 15:30'));
    });

    test('should format for file names correctly', () {
      final date = DateTime(2026, 1, 20, 15, 30, 45);
      final formatted = DateFormatter.formatForFile(date);
      expect(formatted, equals('20260120_153045'));
    });

    test('should format month and year correctly', () {
      final date = DateTime(2026, 1, 20);
      final formatted = DateFormatter.formatMonthYear(date);
      // Debería incluir el nombre del mes en español
      expect(formatted.contains('2026'), isTrue);
      expect(formatted.contains('enero'), isTrue);
    });

    test('should handle edge cases gracefully', () {
      // Probar con fechas límite
      final date1 = DateTime(2026, 12, 31);
      final date2 = DateTime(2026, 1, 1);
      
      expect(() => DateFormatter.formatShort(date1), returnsNormally);
      expect(() => DateFormatter.formatShort(date2), returnsNormally);
    });
  });
}