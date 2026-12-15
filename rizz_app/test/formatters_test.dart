import 'package:flutter_test/flutter_test.dart';
import 'package:rizz/core/utils/formatters.dart';

void main() {
  group('formatKz', () {
    test('formats whole kwanzas with spaces and symbol', () {
      expect(formatKz(32500), '32 500 Kz');
      expect(formatKz(0), '0 Kz');
      expect(formatKz(1000), '1 000 Kz');
      expect(formatKz(890000), '890 000 Kz');
    });

    test('formats negative amounts with a leading sign', () {
      expect(formatKz(-34000), '-34 000 Kz');
    });

    test('can omit the symbol', () {
      expect(formatKz(32500, symbol: false), '32 500');
    });
  });

  test('formatInstallments splits into three payments', () {
    expect(formatInstallments(32500), 'ou 3× de 10 834 Kz');
  });

  test('formatDateShort uses Portuguese month abbreviations', () {
    expect(formatDateShort(DateTime(2026, 11, 25)), '25 nov 2026');
  });

  test('relativeTime handles minutes, hours and yesterday', () {
    final now = DateTime(2026, 11, 25, 12);
    expect(
      relativeTime(now.subtract(const Duration(seconds: 20)), now: now),
      'agora',
    );
    expect(
      relativeTime(now.subtract(const Duration(minutes: 5)), now: now),
      'há 5 min',
    );
    expect(
      relativeTime(now.subtract(const Duration(hours: 3)), now: now),
      'há 3 h',
    );
    expect(
      relativeTime(now.subtract(const Duration(days: 1)), now: now),
      'ontem',
    );
  });

  test('greeting changes with the time of day', () {
    expect(greeting(now: DateTime(2026, 1, 1, 8)), 'Bom dia');
    expect(greeting(now: DateTime(2026, 1, 1, 15)), 'Boa tarde');
    expect(greeting(now: DateTime(2026, 1, 1, 22)), 'Boa noite');
  });

  test('initials keeps at most two letters', () {
    expect(initials('Isabel Domingos'), 'ID');
    expect(initials('Isabel'), 'I');
    expect(initials('   '), 'R');
  });
}
