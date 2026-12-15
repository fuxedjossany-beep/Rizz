import 'package:flutter/material.dart';

/// Formats an integer amount of Kwanzas the way the RIZZ design does:
/// `32 500 Kz`.
String formatKz(num value, {bool symbol = true}) {
  final rounded = value.round();
  final digits = rounded.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(' ');
    buffer.write(digits[i]);
  }
  final sign = rounded < 0 ? '-' : '';
  return symbol ? '$sign$buffer Kz' : '$sign$buffer';
}

/// `32 500` — useful for compact price labels where "Kz" is implicit.
String formatNumber(num value) => formatKz(value, symbol: false);

String formatInstallments(int total, {int parts = 3}) {
  final value = (total / parts).ceil();
  return 'ou $parts× de ${formatKz(value)}';
}

const _months = [
  'jan',
  'fev',
  'mar',
  'abr',
  'mai',
  'jun',
  'jul',
  'ago',
  'set',
  'out',
  'nov',
  'dez',
];

const _monthsLong = [
  'janeiro',
  'fevereiro',
  'março',
  'abril',
  'maio',
  'junho',
  'julho',
  'agosto',
  'setembro',
  'outubro',
  'novembro',
  'dezembro',
];

String formatDateShort(DateTime date) =>
    '${date.day} ${_months[date.month - 1]} ${date.year}';

String formatDateLong(DateTime date) =>
    '${date.day} de ${_monthsLong[date.month - 1]} de ${date.year}';

String formatDateTime(DateTime date) =>
    '${date.day} ${_months[date.month - 1]} · ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

String relativeTime(DateTime date, {DateTime? now}) {
  final reference = now ?? DateTime.now();
  final diff = reference.difference(date);
  if (diff.inMinutes < 1) return 'agora';
  if (diff.inMinutes < 60) return 'há ${diff.inMinutes} min';
  if (diff.inHours < 24) return 'há ${diff.inHours} h';
  if (diff.inDays == 1) return 'ontem';
  if (diff.inDays < 7) return 'há ${diff.inDays} dias';
  return formatDateShort(date);
}

String greeting({DateTime? now}) {
  final hour = (now ?? DateTime.now()).hour;
  if (hour < 12) return 'Bom dia';
  if (hour < 19) return 'Boa tarde';
  return 'Boa noite';
}

String initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
  if (parts.isEmpty) return 'R';
  if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
  return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
      .toUpperCase();
}

Color colorFromHex(String hex) {
  var value = hex.replaceAll('#', '').trim();
  if (value.length == 6) value = 'FF$value';
  return Color(int.parse(value, radix: 16));
}

String pluralize(int count, String singular, String plural) =>
    count == 1 ? singular : plural;
