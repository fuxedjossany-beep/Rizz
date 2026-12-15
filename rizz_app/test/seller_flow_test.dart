import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rizz/app/app.dart';
import 'package:rizz/features/seller/seller_bottom_nav.dart';
import 'package:rizz/state/providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('seller logs in and navigates the seller shell', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({
      'rizz.accounts.v1': jsonEncode({
        '244923000000': {'name': 'Kota', 'storeId': 'kula'},
      }),
    });
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
        child: const RizzApp(),
      ),
    );

    // Splash hands over to the single entry screen.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Continuar com Google'), findsOneWidget);

    // The phone form lives in a sheet: one action enters or creates the account.
    await tester.tap(find.text('Continuar com telefone'));
    await tester.pumpAndSettle();
    expect(find.text('Entrar com telefone'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '923 000 000');
    await tester.enterText(find.byType(TextField).last, 'rizz2026');
    await tester.tap(find.text('Continuar'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    // A single account starts in buyer mode; the seller surface is a switch.
    expect(find.text('O que procuras hoje?'), findsOneWidget);
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mudar para vendedor'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mudar para vendedor').last);
    await tester.pumpAndSettle();

    // Seller shell / dashboard.
    expect(find.text('Resumo'), findsWidgets);
    expect(find.text('RECEITA ESTE MÊS'), findsOneWidget);
    expect(find.text('Precisam de atenção'), findsOneWidget);

    // Products tab.
    await tester.tap(
      find.descendant(
        of: find.byType(SellerBottomNav),
        matching: find.byIcon(Icons.inventory_2_outlined),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('A mostrar 5 de 5 produtos'), findsOneWidget);
    expect(find.text('Ver mais produtos'), findsNothing);

    // Orders tab.
    await tester.tap(
      find.descendant(
        of: find.byType(SellerBottomNav),
        matching: find.byIcon(Icons.receipt_long_outlined),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Todos (4)'), findsOneWidget);
    expect(find.text('A preparar (2)'), findsOneWidget);
    expect(find.text('A caminho (1)'), findsOneWidget);

    // Open a real order and move it forward. The same order is what the buyer
    // sees, so the seller action updates both timelines.
    await tester.ensureVisible(find.text('RZ-2049'));
    await tester.tap(find.text('RZ-2049'));
    await tester.pumpAndSettle();
    expect(find.text('Pedido RZ-2049'), findsOneWidget);

    await tester.ensureVisible(find.text('Marcar como enviado'));
    await tester.tap(find.text('Marcar como enviado'));
    await tester.pumpAndSettle();
    expect(find.text('Marcar como entregue'), findsOneWidget);

    await tester.ensureVisible(find.text('Marcar como entregue'));
    await tester.tap(find.text('Marcar como entregue'));
    await tester.pumpAndSettle();
    expect(find.text('Pedido entregue'), findsOneWidget);
  });
}
