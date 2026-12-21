import 'package:core/modules/kakebo/domain/value_objects/calendar_day.dart';
import 'package:core/modules/kakebo/domain/value_objects/movement_kind.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:frontend/modules/kakebo/application/account/bank_account_read_model.dart';
import 'package:frontend/modules/kakebo/application/category/movement_category_read_model.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_read_model.dart';
import 'package:frontend/modules/kakebo/presentation/kakebo_colors_util.dart';
import 'package:frontend/modules/kakebo/presentation/kakebo_date_format_util.dart';
import 'package:frontend/modules/kakebo/presentation/kakebo_money_format_util.dart';
import 'package:frontend/modules/kakebo/presentation/movement_tile_view.dart';
import 'package:pixelarticons/pixel.dart';

typedef MovementFormSubmit =
    void Function({
      required MovementKind kind,
      required CalendarDay day,
      required String amount,
      required String? accountId,
      String? toAccountId,
      String? categoryId,
      required String concept,
    });

class MovementFormView extends StatefulWidget {
  const MovementFormView({
    required this.accounts,
    required this.categories,
    required this.initialDay,
    required this.isSubmitting,
    required this.errorMessage,
    required this.onSubmit,
    required this.onBack,
    this.movement,
    this.onDelete,
    this.pickDate = showDatePicker,
    super.key,
  });

  final List<BankAccountReadModel> accounts;
  final List<MovementCategoryReadModel> categories;
  final CalendarDay initialDay;
  final MovementReadModel? movement;
  final bool isSubmitting;
  final String? errorMessage;
  final MovementFormSubmit onSubmit;
  final VoidCallback onBack;
  final VoidCallback? onDelete;
  final Future<DateTime?> Function({
    required BuildContext context,
    required DateTime firstDate,
    required DateTime lastDate,
    DateTime? initialDate,
  })
  pickDate;

  @override
  State<MovementFormView> createState() => _MovementFormViewState();
}

class _MovementFormViewState extends State<MovementFormView> {
  final _formKey = GlobalKey<FormState>();
  late MovementKind _kind;
  late CalendarDay _day;
  late final TextEditingController _amount;
  late final TextEditingController _concept;
  String? _accountId;
  String? _toAccountId;
  String? _categoryId;

  bool get _isNew => widget.movement == null;

  @override
  void initState() {
    super.initState();
    final movement = widget.movement;
    final accounts = widget.accounts;
    _kind = movement?.kind ?? MovementKind.expense;
    _day = movement?.day ?? widget.initialDay;
    _amount = TextEditingController(
      text: movement == null ? '' : formatAmountInputUtil(movement.amountCents),
    );
    _concept = TextEditingController(text: movement?.concept ?? '');
    _accountId = movement?.accountId ?? accounts.firstOrNull?.id;
    _toAccountId =
        movement?.toAccountId ??
        accounts.where((a) => a.id != _accountId).firstOrNull?.id;
    _categoryId = movement?.categoryId;
  }

  @override
  void dispose() {
    _amount.dispose();
    _concept.dispose();
    super.dispose();
  }

  List<MovementCategoryReadModel> get _fittingCategories => [
    for (final category in widget.categories)
      if (category.kind == _kind.categoryKind) category,
  ];

  void _submit() {
    if (widget.isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final isTransfer = _kind == MovementKind.transfer;
    widget.onSubmit(
      kind: _kind,
      day: _day,
      amount: _amount.text,
      accountId: _accountId,
      toAccountId: isTransfer ? _toAccountId : null,
      categoryId: isTransfer ? null : _validCategoryId,
      concept: _concept.text,
    );
  }

  String? get _validCategoryId =>
      _fittingCategories.any((c) => c.id == _categoryId) ? _categoryId : null;

  Future<void> _chooseDate() async {
    final picked = await widget.pickDate(
      context: context,
      initialDate: DateTime(_day.year, _day.month, _day.day),
      firstDate: DateTime(1970),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() => _day = CalendarDay.fromDateTime(picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final busy = widget.isSubmitting;
    final error = widget.errorMessage;
    final onDelete = widget.onDelete;
    final isTransfer = _kind == MovementKind.transfer;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyS, meta: true): _submit,
        const SingleActivator(LogicalKeyboardKey.keyS, control: true): _submit,
      },
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          key: const ValueKey('movement-form-back'),
                          onPressed: busy ? null : widget.onBack,
                          icon: const Icon(Pixel.arrowleft),
                          tooltip: 'Back',
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _isNew ? 'New movement' : 'Movement',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                        if (onDelete != null)
                          IconButton(
                            key: const ValueKey('movement-form-delete'),
                            onPressed: busy ? null : onDelete,
                            icon: Icon(
                              Pixel.trash,
                              color: theme.colorScheme.error,
                            ),
                            tooltip: 'Delete movement',
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SegmentedButton<MovementKind>(
                      key: const ValueKey('movement-form-kind'),
                      showSelectedIcon: false,
                      segments: [
                        for (final kind in [
                          MovementKind.expense,
                          MovementKind.income,
                          MovementKind.transfer,
                        ])
                          ButtonSegment(
                            value: kind,
                            icon: Icon(movementKindIconUtil(kind)),
                            label: Text(
                              movementKindLabelUtil(kind),
                              key: ValueKey('movement-kind-${kind.name}'),
                            ),
                          ),
                      ],
                      selected: {_kind},
                      onSelectionChanged: busy || !_isNew
                          ? null
                          : (selection) =>
                                setState(() => _kind = selection.first),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const ValueKey('movement-form-amount'),
                      controller: _amount,
                      enabled: !busy,
                      autofocus: _isNew,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Amount',
                        hintText: '12,50',
                        suffixText: '€',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) => (value ?? '').trim().isEmpty
                          ? 'Enter an amount'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      key: const ValueKey('movement-form-date'),
                      onPressed: busy ? null : _chooseDate,
                      icon: const Icon(Pixel.calendar),
                      label: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(formatLongDayUtil(_day)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _accountField(
                      key: const ValueKey('movement-form-account'),
                      label: isTransfer ? 'From' : 'Account',
                      value: _accountId,
                      enabled: !busy,
                      onChanged: (id) => setState(() => _accountId = id),
                    ),
                    if (isTransfer) ...[
                      const SizedBox(height: 12),
                      _accountField(
                        key: const ValueKey('movement-form-to-account'),
                        label: 'To',
                        value: _toAccountId,
                        enabled: !busy,
                        onChanged: (id) => setState(() => _toAccountId = id),
                        validator: (id) => id != null && id == _accountId
                            ? 'Pick a different account'
                            : null,
                      ),
                    ] else ...[
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String?>(
                        key: ValueKey('movement-form-category-${_kind.name}'),
                        initialValue: _validCategoryId,
                        decoration: InputDecoration(
                          labelText: 'Category',
                          border: const OutlineInputBorder(),
                          helperText: _fittingCategories.isEmpty
                              ? 'Create categories in Kakebo → Categories'
                              : null,
                        ),
                        items: [
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('No category'),
                          ),
                          for (final category in _fittingCategories)
                            DropdownMenuItem<String?>(
                              value: category.id,
                              child: Text(category.name),
                            ),
                        ],
                        onChanged: busy
                            ? null
                            : (id) => setState(() => _categoryId = id),
                      ),
                    ],
                    const SizedBox(height: 12),
                    TextFormField(
                      key: const ValueKey('movement-form-concept'),
                      controller: _concept,
                      enabled: !busy,
                      maxLength: 200,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _submit(),
                      decoration: const InputDecoration(
                        labelText: 'Concept (optional)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    if (error != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        error,
                        key: const ValueKey('movement-form-error'),
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton(
                        key: const ValueKey('movement-form-submit'),
                        onPressed: busy ? null : _submit,
                        child: Text(_isNew ? 'Add movement' : 'Save'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _accountField({
    required Key key,
    required String label,
    required String? value,
    required bool enabled,
    required ValueChanged<String?> onChanged,
    FormFieldValidator<String>? validator,
  }) {
    final known = widget.accounts.any((account) => account.id == value);
    return DropdownButtonFormField<String>(
      key: key,
      initialValue: known ? value : null,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      items: [
        for (final account in widget.accounts)
          DropdownMenuItem(
            value: account.id,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accountColorUtil(account.color),
                  ),
                ),
                const SizedBox(width: 8),
                Text(account.name),
              ],
            ),
          ),
      ],
      validator: (id) => id == null ? 'Pick an account' : validator?.call(id),
      onChanged: enabled ? onChanged : null,
    );
  }
}
