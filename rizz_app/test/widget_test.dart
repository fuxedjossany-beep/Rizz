import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rizz/app/app.dart';
import 'package:rizz/state/providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('RIZZ home renders the catalogue for a guest', (tester) async {
    SharedPreferences.setMockInitialValues({
      'rizz.auth.v2': jsonEncode({'session': null, 'guest': true}),
    });
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
        child: const RizzApp(),
      ),
    );
    // Let the splash animation finish and hand over to the buyer shell.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.text('O que procuras hoje?'), findsOneWidget);
    expect(find.text('Escolhidos para ti'), findsOneWidget);
    expect(find.text('Sapatilha Urban 01'), findsWidgets);
  });
}
