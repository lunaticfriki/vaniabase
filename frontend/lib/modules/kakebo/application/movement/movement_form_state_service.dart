import 'package:core/modules/kakebo/domain/value_objects/calendar_day.dart';
import 'package:core/modules/kakebo/domain/value_objects/movement_kind.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/modules/kakebo/application/account/bank_account_read_model.dart';
import 'package:frontend/modules/kakebo/application/account/bank_account_read_service.dart';
import 'package:frontend/modules/kakebo/application/account/sort_accounts_util.dart';
import 'package:frontend/modules/kakebo/application/category/movement_category_read_model.dart';
import 'package:frontend/modules/kakebo/application/category/movement_category_read_service.dart';
import 'package:frontend/modules/kakebo/application/category/sort_categories_util.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_read_model.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_read_service.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_write_service.dart';
import 'package:frontend/modules/kakebo/application/movement/validate_movement_input_util.dart';

sealed class MovementFormState {
  const MovementFormState();
}

class MovementFormLoading extends MovementFormState {
  const MovementFormLoading();
}

class MovementFormLoadFailure extends MovementFormState {
  const MovementFormLoadFailure(this.message);

  final String message;
}

class MovementFormReady extends MovementFormState {
  const MovementFormReady({
    required this.accounts,
    required this.categories,
    this.movement,
    this.isSubmitting = false,
    this.submitError,
  });

  final List<BankAccountReadModel> accounts;
  final List<MovementCategoryReadModel> categories;
  final MovementReadModel? movement;
  final bool isSubmitting;
  final String? submitError;

  bool get isNew => movement == null;

  MovementFormReady copyWith({
    bool isSubmitting = false,
    String? submitError,
  }) => MovementFormReady(
    accounts: accounts,
    categories: categories,
    movement: movement,
    isSubmitting: isSubmitting,
    submitError: submitError,
  );
}

class MovementFormSaved extends MovementFormState {
  const MovementFormSaved(this.movementId, this.day);

  final String movementId;
  final CalendarDay day;
}

class MovementFormDeleted extends MovementFormState {
  const MovementFormDeleted();
}

class MovementFormStateService extends Cubit<MovementFormState> {
  MovementFormStateService(
    this._accountReadService,
    this._categoryReadService,
    this._movementReadService,
    this._writeService, {
    this._movementId,
  }) : super(const MovementFormLoading()) {
    _load();
  }

  final BankAccountReadService _accountReadService;
  final MovementCategoryReadService _categoryReadService;
  final MovementReadService _movementReadService;
  final MovementWriteService _writeService;
  final String? _movementId;

  Future<void> _load() async {
    try {
      final movementId = _movementId;
      final results = await Future.wait([
        _accountReadService.watchAccounts().first,
        _categoryReadService.watchCategories().first,
        if (movementId != null)
          _movementReadService.getMovement(id: movementId),
      ]);
      if (isClosed) return;
      emit(
        MovementFormReady(
          accounts: sortAccountsUtil(results[0] as List<BankAccountReadModel>),
          categories: sortCategoriesUtil(
            results[1] as List<MovementCategoryReadModel>,
          ),
          movement: results.length > 2 ? results[2] as MovementReadModel : null,
        ),
      );
    } catch (error) {
      if (!isClosed) emit(MovementFormLoadFailure(error.toString()));
    }
  }

  Future<void> submit({
    required MovementKind kind,
    required CalendarDay day,
    required String amount,
    required String? accountId,
    String? toAccountId,
    String? categoryId,
    String concept = '',
  }) async {
    final current = state;
    if (current is! MovementFormReady || current.isSubmitting) return;
    try {
      final input = validateMovementInputUtil(
        kind: kind,
        day: day,
        amount: amount,
        accountId: accountId,
        toAccountId: toAccountId,
        category: current.categories
            .where((category) => category.id == categoryId)
            .firstOrNull,
        concept: concept,
      );
      emit(current.copyWith(isSubmitting: true));
      final existing = current.movement;
      final id = existing == null
          ? await _writeService.createMovement(input)
          : existing.id;
      if (existing != null) {
        await _writeService.updateMovement(id: id, input: input);
      }
      emit(MovementFormSaved(id, input.day));
    } catch (error) {
      emit(current.copyWith(submitError: error.toString()));
    }
  }

  Future<void> delete() async {
    final current = state;
    final movement = current is MovementFormReady ? current.movement : null;
    if (current is! MovementFormReady || current.isSubmitting) return;
    if (movement == null) return;
    emit(current.copyWith(isSubmitting: true));
    try {
      await _writeService.deleteMovement(id: movement.id);
      emit(const MovementFormDeleted());
    } catch (error) {
      emit(current.copyWith(submitError: error.toString()));
    }
  }
}
