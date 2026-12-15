import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/rizz_colors.dart';
import '../../core/widgets/rizz_buttons.dart';
import '../../core/widgets/rizz_sheet.dart';
import '../../state/auth.dart';
import 'auth_widgets.dart';

/// Opens the phone form. Returns true when the person entered (or created) an
/// account, so the caller can continue to the app.
Future<bool?> showPhoneAuthSheet(
  BuildContext context, {
  required AuthMethod method,
}) {
  return showRizzSheet<bool>(context, PhoneAuthSheet(method: method));
}

/// The only place where the phone form lives. One action — "Continuar" — both
/// enters an existing account and creates a new one for that number.
class PhoneAuthSheet extends ConsumerStatefulWidget {
  const PhoneAuthSheet({super.key, required this.method});

  /// The method the person tapped (Google, Apple or phone). It is recorded as
  /// the last entry method when the form succeeds.
  final AuthMethod method;

  @override
  ConsumerState<PhoneAuthSheet> createState() => _PhoneAuthSheetState();
}

class _PhoneAuthSheetState extends ConsumerState<PhoneAuthSheet> {
  late final TextEditingController _phone;
  final _password = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _phoneError;
  String? _passwordError;

  @override
  void initState() {
    super.initState();
    final last = ref.read(lastAuthPhoneProvider) ?? '';
    final digits = last
        .replaceAll(RegExp(r'[^0-9]'), '')
        .replaceFirst(RegExp(r'^244'), '');
    _phone = TextEditingController(text: formatPhoneGroups(digits));
  }

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  bool get _phoneValid =>
      _phone.text.replaceAll(RegExp(r'[^0-9]'), '').length >= 9;

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final digits = _phone.text.replaceAll(RegExp(r'[^0-9]'), '');
    final phoneError = digits.length < 9
        ? 'Escreve um número com pelo menos 9 dígitos.'
        : null;
    final passwordError = _password.text.trim().length < 4
        ? 'A palavra-passe precisa de pelo menos 4 caracteres.'
        : null;
    if (phoneError != null || passwordError != null) {
      setState(() {
        _phoneError = phoneError;
        _passwordError = passwordError;
      });
      return;
    }
    setState(() {
      _phoneError = null;
      _passwordError = null;
      _loading = true;
    });
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;
    ref
        .read(authProvider.notifier)
        .enterWithPhone(
          phone: '+244 ${_phone.text.trim()}',
          method: widget.method,
        );
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  void _forgotPassword() {
    showRizzSnackBar(
      context,
      'Enviámos um link de recuperação para o teu telefone.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final usingProvider = widget.method != AuthMethod.phone;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetHeader(
              title: 'Entrar com telefone',
              subtitle: usingProvider
                  ? 'Confirma o teu número para ligar a conta ${widget.method.label} a este dispositivo.'
                  : 'Usa o número ligado à tua conta RIZZ.',
              onClose: () => Navigator.of(context).pop(false),
            ),
            const SizedBox(height: 4),
            AuthFieldLabel(
              'Número de telefone',
              trailing: _phoneValid ? const _ValidBadge() : null,
            ),
            AuthPhoneField(
              controller: _phone,
              errorText: _phoneError,
              onChanged: (_) {
                if (_phoneError != null) {
                  setState(() => _phoneError = null);
                } else {
                  setState(() {});
                }
              },
            ),
            const SizedBox(height: 16),
            AuthFieldLabel(
              'Palavra-passe',
              trailing: GestureDetector(
                onTap: _forgotPassword,
                child: const Text(
                  'Esqueceste?',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: RizzColors.ink,
                  ),
                ),
              ),
            ),
            AuthPasswordField(
              controller: _password,
              obscure: _obscure,
              errorText: _passwordError,
              onToggle: () => setState(() => _obscure = !_obscure),
              onSubmitted: _submit,
            ),
            const SizedBox(height: 18),
            RizzButton(
              label: 'Continuar',
              onPressed: _loading ? null : _submit,
              loading: _loading,
              trailingIcon: Icons.arrow_forward_rounded,
            ),
            const SizedBox(height: 14),
            Text(
              'Se ainda não tens conta, criamos uma com este número.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(fontSize: 10.5, color: RizzColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _ValidBadge extends StatelessWidget {
  const _ValidBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: RizzColors.greenSoft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle_rounded, size: 11, color: RizzColors.green),
          SizedBox(width: 3),
          Text(
            'válido',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 9,
              fontWeight: FontWeight.w800,
              color: RizzColors.green,
            ),
          ),
        ],
      ),
    );
  }
}
