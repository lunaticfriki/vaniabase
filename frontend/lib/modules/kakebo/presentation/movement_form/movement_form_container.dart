import 'package:core/modules/kakebo/domain/value_objects/calendar_day.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/composition_root.dart';
import 'package:frontend/modules/kakebo/application/account/bank_account_read_service.dart';
import 'package:frontend/modules/kakebo/application/category/movement_category_read_service.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_form_state_service.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_read_service.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_write_service.dart';
import 'package:frontend/modules/kakebo/presentation/confirm_kakebo_delete_util.dart';
import 'package:frontend/modules/kakebo/presentation/movement_form/movement_form_view.dart';
import 'package:go_router/go_router.dart';

class MovementFormContainer extends StatefulWidget {
  const MovementFormContainer({this.movementId, this.initialDate, super.key});

  final String? movementId;
  final String? initialDate;

  @override
  State<MovementFormContainer> createState() => _MovementFormContainerState();
}

class _MovementFormContainerState extends State<MovementFormContainer> {
  late final MovementFormStateService _stateService;

  @override
  void initState() {
    super.initState();
    _stateService = MovementFormStateService(
      getIt<BankAccountReadService>(),
      getIt<MovementCategoryReadService>(),
      getIt<MovementReadService>(),
      getIt<MovementWriteService>(),
      movementId: widget.movementId,
    );
  }

  @override
  void dispose() {
    _stateService.close();
    super.dispose();
  }

  CalendarDay get _initialDay {
    try {
      final date = widget.initialDate;
      if (date != null) return CalendarDay.parse(date);
    } on Exception {
      return CalendarDay.today();
    }
    return CalendarDay.today();
  }

  void _back(BuildContext context) =>
      context.canPop() ? context.pop() : context.go('/kakebo');

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _stateService,
      child: BlocConsumer<MovementFormStateService, MovementFormState>(
        listenWhen: (previous, current) =>
            current is MovementFormSaved || current is MovementFormDeleted,
        listener: (context, state) {
          ScaffoldMessenger.maybeOf(context)
            ?..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(
                  state is MovementFormDeleted
                      ? 'Movement deleted'
                      : 'Movement saved',
                ),
                duration: const Duration(seconds: 2),
              ),
            );
          _back(context);
        },
        builder: (context, state) => switch (state) {
          MovementFormLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
          MovementFormLoadFailure(:final message) => Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(message, textAlign: TextAlign.center),
            ),
          ),
          MovementFormReady(:final accounts) when accounts.isEmpty => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Add an account before recording movements.'),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => context.go('/kakebo/accounts'),
                  child: const Text('Go to accounts'),
                ),
              ],
            ),
          ),
          MovementFormReady() => MovementFormView(
            accounts: state.accounts,
            categories: state.categories,
            movement: state.movement,
            initialDay: _initialDay,
            isSubmitting: state.isSubmitting,
            errorMessage: state.submitError,
            onSubmit: _stateService.submit,
            onBack: () => _back(context),
            onDelete: state.isNew ? null : () => _confirmAndDelete(context),
          ),
          MovementFormSaved() ||
          MovementFormDeleted() => const SizedBox.shrink(),
        },
      ),
    );
  }

  Future<void> _confirmAndDelete(BuildContext context) async {
    final confirmed = await confirmKakeboDeleteUtil(
      context,
      title: 'Delete movement',
      message: 'This movement will be permanently deleted.',
    );
    if (confirmed && mounted) await _stateService.delete();
  }
}
