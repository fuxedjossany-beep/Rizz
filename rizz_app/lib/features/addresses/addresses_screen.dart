import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/rizz_colors.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/rizz_app_bar.dart';
import '../../core/widgets/rizz_buttons.dart';
import '../../core/widgets/rizz_chip.dart';
import '../../core/widgets/rizz_sheet.dart';
import '../../data/models/address.dart';
import '../../state/providers.dart';

class AddressesScreen extends ConsumerWidget {
  const AddressesScreen({super.key});

  Future<void> _openForm(
    BuildContext context,
    WidgetRef ref, {
    Address? address,
  }) async {
    final result = await showRizzSheet<Address>(
      context,
      _AddressFormSheet(initial: address),
    );
    if (result == null || !context.mounted) return;
    final controller = ref.read(addressesProvider.notifier);
    if (address == null) {
      controller.add(result);
      showRizzSnackBar(context, 'Endereço adicionado.');
    } else {
      controller.update(result);
      showRizzSnackBar(context, 'Endereço atualizado.');
    }
  }

  void _remove(BuildContext context, WidgetRef ref, Address address) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remover endereço?'),
        content: Text(
          'O endereço "${address.label}" vai ser removido da tua conta.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              ref.read(addressesProvider.notifier).remove(address.id);
              Navigator.of(dialogContext).pop();
              showRizzSnackBar(context, 'Endereço removido.');
            },
            child: const Text(
              'Remover',
              style: TextStyle(color: RizzColors.danger),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final addresses = ref.watch(addressesProvider);

    return Scaffold(
      appBar: RizzAppBar(
        title: 'Endereços',
        actions: [
          RizzIconButton(
            icon: Icons.add_rounded,
            size: 38,
            iconSize: 20,
            onTap: () => _openForm(context, ref),
            tooltip: 'Adicionar endereço',
          ),
        ],
      ),
      body: addresses.isEmpty
          ? EmptyState(
              icon: Icons.location_off_outlined,
              title: 'Sem endereços',
              message: 'Adiciona um endereço para receberes as tuas encomendas sem atrasos.',
              actionLabel: 'Adicionar endereço',
              onAction: () => _openForm(context, ref),
            )
          : ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              children: [
                Text(
                  '${addresses.length} ${addresses.length == 1 ? 'endereço guardado' : 'endereços guardados'}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                for (final address in addresses) ...[
                  _AddressCard(
                    address: address,
                    onEdit: () => _openForm(context, ref, address: address),
                    onRemove: () => _remove(context, ref, address),
                    onSetDefault: () {
                      ref
                          .read(addressesProvider.notifier)
                          .setDefault(address.id);
                      showRizzSnackBar(
                        context,
                        '${address.label} é agora o endereço padrão.',
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                ],
                const SizedBox(height: 4),
                RizzButton(
                  label: 'Adicionar novo endereço',
                  icon: Icons.add_location_alt_outlined,
                  variant: RizzButtonVariant.secondary,
                  onPressed: () => _openForm(context, ref),
                ),
              ],
            ),
    );
  }
}

class _AddressCard extends StatelessWidget {
  const _AddressCard({
    required this.address,
    required this.onEdit,
    required this.onRemove,
    required this.onSetDefault,
  });

  final Address address;
  final VoidCallback onEdit;
  final VoidCallback onRemove;
  final VoidCallback onSetDefault;

  IconData get _icon {
    final label = address.label.toLowerCase();
    if (label.contains('trabalho') || label.contains('escrit')) {
      return Icons.work_outline_rounded;
    }
    if (label.contains('casa')) return Icons.home_outlined;
    return Icons.location_on_outlined;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 10, 10),
      decoration: BoxDecoration(
        color: RizzColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: address.isDefault ? RizzColors.ink : RizzColors.line,
          width: address.isDefault ? 1.3 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: address.isDefault
                      ? RizzColors.sand
                      : RizzColors.canvas,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(_icon, size: 19, color: RizzColors.ink),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            address.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ),
                        if (address.isDefault) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: RizzColors.ink,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: const Text(
                              'PADRÃO',
                              style: TextStyle(
                                fontFamily: 'Manrope',
                                fontSize: 7.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                                color: RizzColors.canvas,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      address.name,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      address.fullLine,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    Text(
                      address.cityLine,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      address.phone,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                icon: const Icon(
                  Icons.more_horiz_rounded,
                  size: 20,
                  color: RizzColors.muted,
                ),
                color: RizzColors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                onSelected: (value) {
                  switch (value) {
                    case 'edit':
                      onEdit();
                    case 'default':
                      onSetDefault();
                    case 'remove':
                      onRemove();
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(value: 'edit', child: Text('Editar')),
                  if (!address.isDefault)
                    const PopupMenuItem(
                      value: 'default',
                      child: Text('Definir como padrão'),
                    ),
                  const PopupMenuItem(
                    value: 'remove',
                    child: Text(
                      'Remover',
                      style: TextStyle(color: RizzColors.danger),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Divider(height: 1),
          const SizedBox(height: 4),
          Row(
            children: [
              if (!address.isDefault)
                TextButton(
                  onPressed: onSetDefault,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    minimumSize: const Size(0, 32),
                    foregroundColor: RizzColors.muted,
                  ),
                  child: const Text(
                    'Tornar padrão',
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              const Spacer(),
              TextButton(
                onPressed: onEdit,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(0, 32),
                ),
                child: const Text(
                  'Editar',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AddressFormSheet extends ConsumerStatefulWidget {
  const _AddressFormSheet({this.initial});

  final Address? initial;

  @override
  ConsumerState<_AddressFormSheet> createState() => _AddressFormSheetState();
}

class _AddressFormSheetState extends ConsumerState<_AddressFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _label;
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _street;
  late final TextEditingController _neighborhood;
  late final TextEditingController _city;
  late bool _isDefault;

  static const _labels = ['Casa', 'Trabalho', 'Outro'];

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    final profile = ref.read(profileProvider);
    _label = TextEditingController(text: initial?.label ?? 'Casa');
    _name = TextEditingController(text: initial?.name ?? profile.name);
    _phone = TextEditingController(text: initial?.phone ?? profile.phone);
    _street = TextEditingController(text: initial?.street ?? '');
    _neighborhood = TextEditingController(text: initial?.neighborhood ?? '');
    _city = TextEditingController(text: initial?.city ?? 'Luanda');
    _isDefault = initial?.isDefault ?? false;
  }

  @override
  void dispose() {
    _label.dispose();
    _name.dispose();
    _phone.dispose();
    _street.dispose();
    _neighborhood.dispose();
    _city.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final initial = widget.initial;
    final address = Address(
      id: initial?.id ?? 'addr-${DateTime.now().millisecondsSinceEpoch}',
      label: _label.text.trim().isEmpty ? 'Casa' : _label.text.trim(),
      name: _name.text.trim(),
      phone: _phone.text.trim(),
      street: _street.text.trim(),
      neighborhood: _neighborhood.text.trim(),
      city: _city.text.trim(),
      isDefault: _isDefault,
    );
    HapticFeedback.selectionClick();
    Navigator.of(context).pop(address);
  }

  String? _required(String? value) =>
      (value ?? '').trim().isEmpty ? 'Campo obrigatório' : null;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.88,
      minChildSize: 0.6,
      maxChildSize: 0.96,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            SheetHeader(
              title: widget.initial == null
                  ? 'Novo endereço'
                  : 'Editar endereço',
              subtitle: 'Indica onde queres receber as tuas compras. Todos os campos são obrigatórios.',
            ),
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  children: [
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final label in _labels)
                          RizzChip(
                            label: label,
                            selected: _label.text == label,
                            onTap: () => setState(() {
                              _label.text = label;
                            }),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _label,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Nome do endereço',
                        hintText: 'Casa, Trabalho...',
                      ),
                      validator: _required,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _name,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Quem recebe',
                      ),
                      validator: _required,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(labelText: 'Telefone'),
                      validator: (value) {
                        final digits = (value ?? '').replaceAll(
                          RegExp(r'[^0-9]'),
                          '',
                        );
                        return digits.length < 9
                            ? 'Escreve um número válido'
                            : null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _street,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Rua e número',
                        hintText: 'Condomínio, casa, andar...',
                      ),
                      validator: _required,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _neighborhood,
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(
                              labelText: 'Bairro',
                            ),
                            validator: _required,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: _city,
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(
                              labelText: 'Cidade',
                            ),
                            validator: _required,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: RizzColors.card,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: RizzColors.line),
                      ),
                      child: SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: _isDefault,
                        activeThumbColor: RizzColors.canvas,
                        activeTrackColor: RizzColors.ink,
                        title: const Text(
                          'Usar como endereço padrão',
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        onChanged: (value) =>
                            setState(() => _isDefault = value),
                      ),
                    ),
                    const SizedBox(height: 18),
                    RizzButton(
                      label: widget.initial == null
                          ? 'Guardar endereço'
                          : 'Guardar alterações',
                      icon: Icons.check_rounded,
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
