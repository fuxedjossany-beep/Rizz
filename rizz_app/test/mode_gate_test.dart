import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rizz/core/widgets/mode_gate.dart';
import 'package:rizz/state/auth.dart';
import 'package:rizz/state/providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<ProviderContainer> makeContainer({
    Map<String, Object> initialValues = const {},
  }) async {
    SharedPreferences.setMockInitialValues(initialValues);
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
    );
    addTearDown(container.dispose);
    return container;
  }

  Map<String, Object> kotaAccount() => {
    'rizz.accounts.v1': jsonEncode({
      '244923000000': {'name': 'Kota', 'storeId': 'kula'},
    }),
  };

  testWidgets('buyer-only route shows the gate and switches mode in place', (
    tester,
  ) async {
    final container = await makeContainer(initialValues: kotaAccount());
    container
        .read(authProvider.notifier)
        .login(phone: '+244 923 000 000', role: AuthRole.vendedor);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: BuyerOnly(child: Scaffold(body: Text('BUYER HOME'))),
        ),
      ),
    );

    expect(find.text('Estás em modo vendedor'), findsOneWidget);
    expect(find.text('BUYER HOME'), findsNothing);

    await tester.tap(find.text('Mudar para comprador'));
    await tester.pumpAndSettle();

    expect(container.read(authProvider).activeMode, AppMode.comprador);
    expect(find.text('BUYER HOME'), findsOneWidget);
  });

  testWidgets('buyer in buyer mode sees the child directly', (tester) async {
    final container = await makeContainer();
    container
        .read(authProvider.notifier)
        .login(phone: '+244 923 000 000', role: AuthRole.cliente);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: BuyerOnly(child: Scaffold(body: Text('BUYER HOME'))),
        ),
      ),
    );

    expect(find.text('BUYER HOME'), findsOneWidget);
    expect(find.text('Estás em modo vendedor'), findsNothing);
  });

  testWidgets('no-store gate explains how to open a store', (tester) async {
    final container = await makeContainer();
    container
        .read(authProvider.notifier)
        .login(phone: '+244 923 000 000', role: AuthRole.cliente);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: ModeGate.noStore()),
      ),
    );

    expect(find.text('Abre a tua loja'), findsOneWidget);
    expect(find.text('Começar a vender'), findsOneWidget);
  });
}
