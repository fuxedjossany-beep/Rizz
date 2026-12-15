import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/rizz_colors.dart';
import '../../core/widgets/rizz_app_bar.dart';
import '../../core/widgets/rizz_buttons.dart';
import '../../core/widgets/rizz_list_row.dart';
import '../../core/widgets/rizz_sheet.dart';
import '../../state/providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  void _showInfo(
    BuildContext context, {
    required String title,
    required String body,
  }) {
    showRizzSheet<void>(
      context,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetHeader(title: title),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Text(body, style: Theme.of(context).textTheme.bodyMedium),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: RizzButton(
              label: 'Fechar',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ],
      ),
    );
  }

  void _changePassword(BuildContext context) {
    showRizzSheet<void>(
      context,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SheetHeader(
            title: 'Alterar palavra-passe',
            subtitle: 'Enviamos-te um link seguro para o teu e-mail.',
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: RizzColors.canvas,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.mail_outline_rounded,
                        size: 18,
                        color: RizzColors.ink,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Vais receber um link para redefinires a palavra-passe com segurança.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                RizzButton(
                  label: 'Enviar link',
                  icon: Icons.send_rounded,
                  onPressed: () {
                    Navigator.of(context).pop();
                    showRizzSnackBar(
                      context,
                      'Link enviado para o teu e-mail.',
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);
    final profile = ref.watch(profileProvider);

    return Scaffold(
      appBar: const RizzAppBar(title: 'Definições'),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          const _GroupLabel('Conta'),
          const SizedBox(height: 8),
          RizzMenuGroup(
            children: [
              RizzListRow(
                title: 'Dados pessoais',
                subtitle: profile.email,
                onTap: () => _showInfo(
                  context,
                  title: 'Dados pessoais',
                  body:
                      'Podes atualizar o teu nome, telefone e e-mail na página de perfil. '
                      'Os teus dados são usados apenas para processar encomendas e melhorar a tua experiência.',
                ),
              ),
              RizzListRow(
                title: 'Palavra-passe e segurança',
                subtitle: 'Alterar palavra-passe',
                onTap: () => _changePassword(context),
              ),
              _SwitchRow(
                title: 'Desbloqueio biométrico',
                subtitle: 'Usa a impressão digital para entrar',
                value: settings.biometric,
                onChanged: controller.setBiometric,
              ),
            ],
          ),
          const SizedBox(height: 22),
          const _GroupLabel('Notificações'),
          const SizedBox(height: 8),
          RizzMenuGroup(
            children: [
              _SwitchRow(
                title: 'Estado das encomendas',
                subtitle: 'Atualizações de entrega em tempo real',
                value: settings.orderUpdates,
                onChanged: controller.setOrderUpdates,
              ),
              _SwitchRow(
                title: 'Promoções e novidades',
                subtitle: 'Cupões, lançamentos e recomendações',
                value: settings.promotions,
                onChanged: controller.setPromotions,
              ),
              _SwitchRow(
                title: 'Resumo por e-mail',
                subtitle: 'Recebe um resumo semanal das tuas lojas',
                value: settings.emailDigest,
                onChanged: controller.setEmailDigest,
              ),
            ],
          ),
          const SizedBox(height: 22),
          const _GroupLabel('Preferências'),
          const SizedBox(height: 8),
          RizzMenuGroup(
            children: [
              RizzListRow(
                title: 'Idioma',
                subtitle: 'Português (Angola)',
                trailing: const Icon(
                  Icons.check_rounded,
                  size: 18,
                  color: RizzColors.green,
                ),
                showChevron: false,
                onTap: () => showRizzSnackBar(
                  context,
                  'O RIZZ está disponível em português.',
                ),
              ),
              RizzListRow(
                title: 'Moeda',
                subtitle: 'Kwanza (Kz)',
                onTap: () => showRizzSnackBar(
                  context,
                  'Todos os preços são apresentados em Kwanza.',
                ),
              ),
              RizzListRow(
                title: 'Zona de entrega',
                subtitle: 'Luanda, Talatona',
                onTap: () =>
                    showRizzSnackBar(context, 'Entrega disponível em Luanda.'),
              ),
            ],
          ),
          const SizedBox(height: 22),
          const _GroupLabel('Sobre'),
          const SizedBox(height: 8),
          RizzMenuGroup(
            children: [
              RizzListRow(
                title: 'Termos e condições',
                onTap: () => _showInfo(
                  context,
                  title: 'Termos e condições',
                  body:
                      'Ao usar o RIZZ aceitas os nossos termos de utilização, '
                      'política de devoluções e regras de compra. As encomendas '
                      'estão sujeitas a disponibilidade de stock e confirmação de pagamento.',
                ),
              ),
              RizzListRow(
                title: 'Política de privacidade',
                onTap: () => _showInfo(
                  context,
                  title: 'Política de privacidade',
                  body:
                      'Recolhemos apenas os dados necessários para processar as tuas compras: '
                      'nome, contacto, endereço de entrega e histórico de encomendas. '
                      'Nunca vendemos os teus dados a terceiros.',
                ),
              ),
              const RizzListRow(
                title: 'Versão da aplicação',
                subtitle: '1.7.0 (build 11)',
                showChevron: false,
              ),
            ],
          ),
          const SizedBox(height: 24),
          Center(
            child: Column(
              children: [
                Text(
                  'Feito em Luanda, com intenção.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 2),
                Text(
                  'RIZZ © 2026',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(fontSize: 10, color: RizzColors.mutedLight),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: const TextStyle(
        fontFamily: 'Manrope',
        fontSize: 9.5,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.1,
        color: RizzColors.muted,
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.1,
                      color: RizzColors.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Switch(value: value, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}
