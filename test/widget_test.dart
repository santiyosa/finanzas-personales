// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:finanzas_app/main.dart';

void main() {
  setUpAll(() {
    // Inicializar sqflite_ffi para tests
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  testWidgets('FinanzasApp loads without crashing', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      const ProviderScope(
        child: FinanzasApp(),
      ),
    );

    // Verify that the app loads without crashing
    expect(find.byType(MaterialApp), findsOneWidget);
    
    // Avanzar frames suficientes para manejar la navegación automática
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    
    // The app should not crash on initial load
    expect(tester.takeException(), isNull);
  });

  testWidgets('LoadingScreen displays correctly', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: LoadingScreen(),
        ),
      ),
    );

    // Verify that the loading screen shows
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Finanzas Personales'), findsOneWidget);
    expect(find.text('Cargando...'), findsOneWidget);
    expect(find.byIcon(Icons.account_balance_wallet), findsOneWidget);
    
    // Limpiar timers pendientes de la navegación
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
  });

  testWidgets('Navigation from LoadingScreen to Dashboard works', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: FinanzasApp(),
      ),
    );

    // Verificar que LoadingScreen está presente inicialmente
    expect(find.text('Finanzas Personales'), findsOneWidget);

    // Avanzar el tiempo para que ocurra la navegación automática
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    // Verificar que llegamos al Dashboard
    expect(find.text('Finanzas'), findsOneWidget); // Title en AppBar
  });

  testWidgets('Dashboard displays main features', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: FinanzasApp(),
      ),
    );

    // Avanzar el tiempo para llegar al Dashboard
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    // Verificar elementos principales del Dashboard
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Gastos del Mes'), findsOneWidget);
  });
}
