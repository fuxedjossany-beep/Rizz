import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/rizz_colors.dart';

/// Shared building blocks for the phone entry sheet.

class AuthFieldLabel extends StatelessWidget {
  const AuthFieldLabel(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text.toUpperCase(),
              style: const TextStyle(
                fontFamily: 'Manrope',
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.4,
                color: RizzColors.muted,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

class AuthPhoneField extends StatelessWidget {
  const AuthPhoneField({
    super.key,
    required this.controller,
    this.errorText,
    this.onChanged,
  });

  final TextEditingController controller;
  final String? errorText;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.phone,
      textInputAction: TextInputAction.next,
      onChanged: onChanged,
      inputFormatters: const [PhoneGroupFormatter()],
      style: const TextStyle(
        fontFamily: 'Manrope',
        fontSize: 14.5,
        fontWeight: FontWeight.w700,
      ),
      decoration: InputDecoration(
        hintText: '923 000 000',
        errorText: errorText,
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 16, right: 10),
          child: Center(
            widthFactor: 1,
            child: Text(
              '+244',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: errorText == null ? RizzColors.ink : RizzColors.danger,
              ),
            ),
          ),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
      ),
    );
  }
}

class AuthPasswordField extends StatelessWidget {
  const AuthPasswordField({
    super.key,
    required this.controller,
    required this.obscure,
    required this.onToggle,
    this.errorText,
    this.textInputAction = TextInputAction.done,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final bool obscure;
  final VoidCallback onToggle;
  final String? errorText;
  final TextInputAction textInputAction;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      textInputAction: textInputAction,
      onSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
      style: const TextStyle(
        fontFamily: 'Manrope',
        fontSize: 14.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
      ),
      decoration: InputDecoration(
        hintText: 'A tua palavra-passe',
        errorText: errorText,
        suffixIcon: IconButton(
          onPressed: onToggle,
          tooltip: obscure ? 'Mostrar palavra-passe' : 'Esconder palavra-passe',
          icon: Icon(
            obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
            size: 20,
            color: RizzColors.muted,
          ),
        ),
      ),
    );
  }
}

/// Keeps Angolan mobile numbers readable while typing: `923 000 001`
/// (nine digits, grouped by three).
String formatPhoneGroups(String raw) {
  final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
  final capped = digits.length > 9 ? digits.substring(0, 9) : digits;
  final buffer = StringBuffer();
  for (var i = 0; i < capped.length; i++) {
    if (i > 0 && i % 3 == 0) buffer.write(' ');
    buffer.write(capped[i]);
  }
  return buffer.toString();
}

class PhoneGroupFormatter extends TextInputFormatter {
  const PhoneGroupFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = formatPhoneGroups(newValue.text);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
