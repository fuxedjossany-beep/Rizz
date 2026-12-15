import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/rizz_colors.dart';
import '../../core/widgets/legal_sheet.dart';
import '../../state/auth.dart';
import 'auth_art.dart';
import 'phone_auth_sheet.dart';

/// The single entry screen: painted backdrop, Google and Apple entering their
/// own local accounts, phone in a sheet, and the last method remembered above
/// the buttons.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  AuthMethod? _pending;

  void _continue() {
    if (!mounted) return;
    context.go(ref.read(authProvider).homeLocation);
  }

  Future<void> _enterWithProvider(AuthMethod method) async {
    if (_pending != null) return;
    setState(() => _pending = method);
    // A short beat makes the provider entry feel like a hand-off rather than
    // an instant jump. There is no network call: the account lives on device.
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;
    ref.read(authProvider.notifier).enterWithProvider(method);
    _continue();
  }

  Future<void> _enterWithPhone() async {
    if (_pending != null) return;
    final last = ref.read(lastAuthMethodProvider);
    final done = await showPhoneAuthSheet(
      context,
      method: last ?? AuthMethod.phone,
    );
    if (done == true) _continue();
  }

  void _explore() {
    ref.read(authProvider.notifier).continueAsGuest();
    context.go('/');
  }

  void _terms() {
    showLegalSheet(
      context,
      title: 'Termos de utilização',
      intro:
          'Resumo simples das regras que aplicamos a compras e vendas na RIZZ.',
      points: const [
        'Uma conta por número de telefone. A mesma conta compra e vende.',
        'Os preços são em kwanzas (Kz) e a entrega é calculada por loja.',
        'Podes devolver um artigo até 14 dias depois da entrega.',
        'O saldo RIZZ só é debitado quando confirmas a compra.',
      ],
    );
  }

  void _privacy() {
    showLegalSheet(
      context,
      title: 'Política de privacidade',
      intro:
          'Guardamos o mínimo necessário para a tua conta, entregas e suporte.',
      points: const [
        'O teu número serve para entregas e contacto com a loja.',
        'Moradas e encomendas ficam ligadas apenas à tua conta.',
        'Não vendemos dados pessoais a terceiros.',
        'Podes pedir a eliminação da conta e dos dados a qualquer momento.',
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final lastMethod = ref.watch(lastAuthMethodProvider);

    return Scaffold(
      backgroundColor: RizzColors.canvas,
      body: Stack(
        children: [
          const Positioned.fill(child: AuthBackdrop()),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 20, 24, 18),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (lastMethod != null) ...[
                            Align(
                              alignment: Alignment.centerLeft,
                              child: _LastMethodChip(method: lastMethod),
                            ),
                            const SizedBox(height: 14),
                          ],
                          _SocialButton(
                            label: 'Continuar com Google',
                            leading: const GoogleMark(size: 21),
                            loading: _pending == AuthMethod.google,
                            background: RizzColors.card,
                            foreground: RizzColors.ink,
                            border: RizzColors.line,
                            onTap: () => _enterWithProvider(AuthMethod.google),
                          ),
                          const SizedBox(height: 12),
                          _SocialButton(
                            label: 'Continuar com Apple',
                            leading: const AppleMark(
                              size: 22,
                              color: RizzColors.white,
                            ),
                            loading: _pending == AuthMethod.apple,
                            background: RizzColors.ink,
                            foreground: RizzColors.canvas,
                            border: RizzColors.ink,
                            onTap: () => _enterWithProvider(AuthMethod.apple),
                          ),
                          const SizedBox(height: 12),
                          _SocialButton(
                            label: 'Continuar com telefone',
                            leading: const Icon(
                              Icons.phone_rounded,
                              size: 20,
                              color: RizzColors.ink,
                            ),
                            loading: false,
                            background: RizzColors.card,
                            foreground: RizzColors.ink,
                            border: RizzColors.line,
                            onTap: _enterWithPhone,
                          ),
                          const SizedBox(height: 6),
                          TextButton(
                            onPressed: _explore,
                            style: TextButton.styleFrom(
                              foregroundColor: RizzColors.muted,
                              minimumSize: const Size.fromHeight(42),
                              textStyle: const TextStyle(
                                fontFamily: 'Manrope',
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            child: const Text('Explorar sem conta'),
                          ),
                          const SizedBox(height: 14),
                          _LegalFooter(onTerms: _terms, onPrivacy: _privacy),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _LastMethodChip extends StatelessWidget {
  const _LastMethodChip({required this.method});

  final AuthMethod method;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: RizzColors.card.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: RizzColors.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: const BoxDecoration(
              color: RizzColors.ink,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            method.lastEntryLabel.toUpperCase(),
            style: const TextStyle(
              fontFamily: 'Manrope',
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.3,
              color: RizzColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.label,
    required this.onTap,
    required this.background,
    required this.foreground,
    required this.border,
    this.leading,
    this.loading = false,
  });

  final String label;
  final VoidCallback onTap;
  final Color background;
  final Color foreground;
  final Color border;
  final Widget? leading;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final leadingWidget = loading
        ? SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(foreground),
            ),
          )
        : leading;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: RizzColors.ink.withValues(alpha: 0.07),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: loading ? null : onTap,
          child: SizedBox(
            height: 56,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ?leadingWidget,
                if (leadingWidget != null) const SizedBox(width: 11),
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.1,
                    color: foreground,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LegalFooter extends StatelessWidget {
  const _LegalFooter({required this.onTerms, required this.onPrivacy});

  final VoidCallback onTerms;
  final VoidCallback onPrivacy;

  @override
  Widget build(BuildContext context) {
    const base = TextStyle(
      fontFamily: 'Manrope',
      fontSize: 11,
      height: 1.6,
      fontWeight: FontWeight.w500,
      color: RizzColors.muted,
    );
    const link = TextStyle(
      fontFamily: 'Manrope',
      fontSize: 11,
      height: 1.6,
      fontWeight: FontWeight.w800,
      color: RizzColors.ink,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Text.rich(
        TextSpan(
          style: base,
          children: [
            const TextSpan(text: 'Ao continuar aceitas os '),
            TextSpan(
              text: 'Termos',
              style: link,
              recognizer: TapGestureRecognizer()..onTap = onTerms,
            ),
            const TextSpan(text: ' e a\n'),
            TextSpan(
              text: 'Política de Privacidade',
              style: link,
              recognizer: TapGestureRecognizer()..onTap = onPrivacy,
            ),
            const TextSpan(text: '.'),
          ],
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
