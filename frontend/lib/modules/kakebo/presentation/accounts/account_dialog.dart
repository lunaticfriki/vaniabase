import 'package:core/modules/kakebo/domain/value_objects/account_color.dart';
import 'package:flutter/material.dart';
import 'package:frontend/modules/kakebo/application/account/bank_account_read_model.dart';
import 'package:frontend/modules/kakebo/presentation/kakebo_colors_util.dart';
import 'package:frontend/modules/kakebo/presentation/kakebo_money_format_util.dart';
import 'package:frontend/shared/layout/color_swatch_view.dart';

typedef AccountDialogSave =
    Future<void> Function({
      required String name,
      required AccountColor color,
      required String openingBalance,
    });

Future<bool> showAccountDialog(
  BuildContext context, {
  required Set<AccountColor> usedColors,
  required AccountDialogSave onSave,
  BankAccountReadModel? account,
}) async {
  final saved = await showDialog<bool>(
    context: context,
    builder: (context) => _AccountDialog(
      account: account,
      initialColor: account?.color ?? AccountColor.firstUnused(usedColors),
      onSave: onSave,
    ),
  );
  return saved ?? false;
}

class _AccountDialog extends StatefulWidget {
  const _AccountDialog({
    required this.account,
    required this.initialColor,
    required this.onSave,
  });

  final BankAccountReadModel? account;
  final AccountColor initialColor;
  final AccountDialogSave onSave;

  @override
  State<_AccountDialog> createState() => _AccountDialogState();
}

class _AccountDialogState extends State<_AccountDialog> {
  late final TextEditingController _name;
  late final TextEditingController _opening;
  late AccountColor _color;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final account = widget.account;
    _name = TextEditingController(text: account?.name ?? '');
    _opening = TextEditingController(
      text: account == null
          ? ''
          : formatAmountInputUtil(account.openingBalanceCents),
    );
    _color = widget.initialColor;
  }

  @override
  void dispose() {
    _name.dispose();
    _opening.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSave(
        name: _name.text,
        color: _color,
        openingBalance: _opening.text,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = error.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final error = _error;
    return AlertDialog(
      title: Text(widget.account == null ? 'New account' : 'Edit account'),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const ValueKey('account-dialog-name'),
              controller: _name,
              autofocus: true,
              maxLength: 50,
              decoration: const InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              key: const ValueKey('account-dialog-opening'),
              controller: _opening,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              onSubmitted: (_) => _save(),
              decoration: const InputDecoration(
                labelText: 'Opening balance',
                hintText: '0,00',
                helperText: 'What it held before your first movement',
                suffixText: '€',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Text('Colour', style: theme.textTheme.labelLarge),
            const SizedBox(height: 4),
            Wrap(
              spacing: 4,
              children: [
                for (final color in AccountColor.defaultOrder)
                  ColorSwatchView(
                    key: ValueKey('account-dialog-color-${color.name}'),
                    color: accountColorUtil(color),
                    size: 24,
                    selected: color == _color,
                    tooltip: accountColorLabelUtil(color),
                    onTap: () => setState(() => _color = color),
                  ),
              ],
            ),
            if (error != null) ...[
              const SizedBox(height: 8),
              Text(error, style: TextStyle(color: theme.colorScheme.error)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const ValueKey('account-dialog-save'),
          onPressed: _saving ? null : _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
