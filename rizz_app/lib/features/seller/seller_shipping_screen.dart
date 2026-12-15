import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/rizz_colors.dart';
import '../../core/theme/rizz_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/rizz_app_bar.dart';
import '../../core/widgets/rizz_buttons.dart';
import '../../core/widgets/rizz_sheet.dart';
import '../../data/models/store.dart';
import '../../state/auth.dart';
import '../../state/providers.dart';
import '../../state/seller_settings.dart';

/// Seller settings for delivery: base fee (which really drives checkout), free
/// delivery threshold, store pickup and per-zone fees. Everything is stored per
/// store, never shared between storefronts.
class SellerShippingScreen extends ConsumerStatefulWidget {
  const SellerShippingScreen({super.key});

  @override
  ConsumerState<SellerShippingScreen> createState() =>
      _SellerShippingScreenState();
}

class _SellerShippingScreenState extends ConsumerState<SellerShippingScreen> {
  final _fee = TextEditingController();
  final _freeOver = TextEditingController();
  bool _pickup = true;
  List<ShippingZone> _zones = [];
  String? _feeError;
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    _load();
  }

  void _load() {
    final storeId = ref.read(authProvider).session?.storeId;
    if (storeId == null) return;
    final store = ref.read(storesProvider.notifier).byId(storeId);
    _fee.text = '${store?.deliveryFee ?? 1500}';
    final settings = ref
        .read(shippingSettingsProvider.notifier)
        .forStore(storeId);
    _freeOver.text = settings.hasFreeDelivery ? '${settings.freeOver}' : '';
    _pickup = settings.pickup;
    _zones = [...settings.zones];
  }

  @override
  void dispose() {
    _fee.dispose();
    _freeOver.dispose();
    super.dispose();
  }

  int? _parse(TextEditingController controller) {
    final digits = controller.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return null;
    return int.tryParse(digits);
  }

  void _save() {
    final storeId = ref.read(authProvider).session?.storeId;
    if (storeId == null) return;
    final fee = _parse(_fee);
    if (fee == null) {
      setState(() => _feeError = 'Indica uma taxa de entrega válida.');
      return;
    }
    final freeOver = _parse(_freeOver) ?? 0;
    final stores = ref.read(storesProvider.notifier);
    final store = stores.byId(storeId);
    if (store != null) {
      stores.update(store.copyWith(deliveryFee: fee));
    }
    ref
        .read(shippingSettingsProvider.notifier)
        .save(
          storeId,
          ShippingSettings(
            freeOver: freeOver,
            pickup: _pickup,
            zones: List.unmodifiable(_zones),
          ),
        );
    setState(() => _feeError = null);
    showRizzSnackBar(context, 'Condições de envio guardadas.');
  }

  Future<void> _addZone() async {
    final zone = await showRizzSheet<ShippingZone>(context, const _ZoneSheet());
    if (zone == null || !mounted) return;
    setState(() => _zones = [..._zones, zone]);
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authProvider).session;
    final storeId = session?.storeId;
    Store? store;
    for (final item in ref.watch(storesProvider)) {
      if (item.id == storeId) store = item;
    }

    return Scaffold(
      appBar: const RizzAppBar(title: 'Envio e entregas'),
      body: store == null
          ? _NoStore(onCreate: () => context.push('/seller/onboarding'))
          : ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              children: [
                _Panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _PanelTitle('TAXA DE ENTREGA'),
                      TextField(
                        controller: _fee,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        onChanged: (_) {
                          if (_feeError != null) {
                            setState(() => _feeError = null);
                          }
                        },
                        style: const TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Taxa por encomenda',
                          suffixText: 'Kz',
                          errorText: _feeError,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'É o valor que o comprador paga na entrega desta loja.',
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 11.5,
                          height: 1.45,
                          color: RizzColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _Panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _PanelTitle('ENTREGA GRÁTIS'),
                      TextField(
                        controller: _freeOver,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        onChanged: (_) => setState(() {}),
                        style: const TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'A partir de',
                          hintText: 'Ex.: 25 000',
                          suffixText: 'Kz',
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _parse(_freeOver) == null
                            ? 'Deixa vazio para não oferecer entrega grátis.'
                            : 'Entrega grátis em compras acima de ${formatKz(_parse(_freeOver)!)}.',
                        style: const TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 11.5,
                          height: 1.45,
                          color: RizzColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _Panel(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Recolha na loja',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'O comprador pode buscar a encomenda.',
                              style: TextStyle(
                                fontFamily: 'Manrope',
                                fontSize: 11.5,
                                color: RizzColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _pickup,
                        activeThumbColor: RizzColors.canvas,
                        activeTrackColor: RizzColors.ink,
                        onChanged: (value) => setState(() => _pickup = value),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    const Expanded(
                      child: _PanelTitle('ZONAS DE ENTREGA', padded: false),
                    ),
                    TextButton(
                      onPressed: _addZone,
                      style: TextButton.styleFrom(
                        foregroundColor: RizzColors.ink,
                        minimumSize: const Size(0, 36),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      child: const Text(
                        'Adicionar zona',
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                if (_zones.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: RizzColors.surface,
                      borderRadius: BorderRadius.circular(RizzRadii.card),
                      border: Border.all(color: RizzColors.line),
                    ),
                    child: const Text(
                      'Ainda não tens zonas definidas. A taxa base cobre toda a cidade até adicionares zonas com preços próprios.',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 12,
                        height: 1.5,
                        color: RizzColors.muted,
                      ),
                    ),
                  )
                else
                  Container(
                    decoration: BoxDecoration(
                      color: RizzColors.card,
                      borderRadius: BorderRadius.circular(RizzRadii.card),
                      border: Border.all(color: RizzColors.line),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        for (var i = 0; i < _zones.length; i++) ...[
                          if (i > 0)
                            const Divider(height: 1, indent: 16, endIndent: 16),
                          _ZoneRow(
                            zone: _zones[i],
                            onRemove: () => setState(
                              () => _zones = [..._zones]..removeAt(i),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                const SizedBox(height: 24),
                RizzButton(
                  label: 'Guardar alterações',
                  icon: Icons.check_rounded,
                  onPressed: _save,
                ),
              ],
            ),
    );
  }
}

class _ZoneRow extends StatelessWidget {
  const _ZoneRow({required this.zone, required this.onRemove});

  final ShippingZone zone;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  zone.name,
                  style: const TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: RizzColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${zone.days == 1 ? '1 dia' : '${zone.days} dias'} · ${formatKz(zone.fee)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onRemove,
            style: TextButton.styleFrom(
              foregroundColor: RizzColors.danger,
              minimumSize: const Size(0, 36),
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            child: const Text(
              'Remover',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ZoneSheet extends StatefulWidget {
  const _ZoneSheet();

  @override
  State<_ZoneSheet> createState() => _ZoneSheetState();
}

class _ZoneSheetState extends State<_ZoneSheet> {
  final _name = TextEditingController();
  final _fee = TextEditingController();
  final _days = TextEditingController(text: '2');
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _fee.dispose();
    _days.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    final fee = int.tryParse(_fee.text.replaceAll(RegExp(r'[^0-9]'), ''));
    final days = int.tryParse(_days.text.replaceAll(RegExp(r'[^0-9]'), ''));
    if (name.length < 2) {
      setState(() => _error = 'Dá um nome à zona, por exemplo "Talatona".');
      return;
    }
    if (fee == null) {
      setState(() => _error = 'Indica a taxa de entrega desta zona.');
      return;
    }
    Navigator.of(context).pop(
      ShippingZone(
        name: name,
        fee: fee,
        days: days == null || days < 1
            ? 1
            : days > 30
            ? 30
            : days,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom + 16,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetHeader(
              title: 'Nova zona de entrega',
              subtitle: 'Define o preço e o prazo para uma zona específica.',
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              decoration: InputDecoration(
                labelText: 'Zona',
                hintText: 'Ex.: Talatona',
                errorText: _error,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _fee,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'Taxa',
                      suffixText: 'Kz',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _days,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'Prazo',
                      suffixText: 'dias',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            RizzButton(label: 'Adicionar zona', onPressed: _save),
          ],
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child, this.padding = const EdgeInsets.all(16)});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: RizzColors.card,
        borderRadius: BorderRadius.circular(RizzRadii.card),
        border: Border.all(color: RizzColors.line),
      ),
      child: child,
    );
  }
}

class _PanelTitle extends StatelessWidget {
  const _PanelTitle(this.text, {this.padded = true});

  final String text;
  final bool padded;

  @override
  Widget build(BuildContext context) {
    final title = Text(
      text,
      style: const TextStyle(
        fontFamily: 'Manrope',
        fontSize: 9.5,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.8,
        color: RizzColors.mutedLight,
      ),
    );
    return padded
        ? Padding(padding: const EdgeInsets.only(bottom: 10), child: title)
        : title;
  }
}

class _NoStore extends StatelessWidget {
  const _NoStore({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Sem loja ativa',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Cria a tua loja para definires taxas, zonas e prazos de entrega.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: RizzColors.muted),
          ),
          const SizedBox(height: 22),
          RizzButton(label: 'Criar a minha loja', onPressed: onCreate),
        ],
      ),
    );
  }
}
