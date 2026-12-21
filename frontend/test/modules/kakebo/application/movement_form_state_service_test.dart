import 'package:core/modules/kakebo/domain/value_objects/calendar_day.dart';
import 'package:core/modules/kakebo/domain/value_objects/movement_kind.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_form_state_service.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_input.dart';
import 'package:mocktail/mocktail.dart';

import 'kakebo_fakes.dart';
import 'kakebo_read_model_mother.dart';

void main() {
  late MockBankAccountReadService accounts;
  late MockMovementCategoryReadService categories;
  late MockMovementReadService movements;
  late MockMovementWriteService writes;
  final day = CalendarDay.of(2026, 12, 21);

  setUpAll(() {
    registerFallbackValue(
      MovementInput(
        kind: MovementKind.expense,
        day: day,
        amountCents: 1,
        accountId: 'a',
      ),
    );
  });

  setUp(() {
    accounts = MockBankAccountReadService();
    categories = MockMovementCategoryReadService();
    movements = MockMovementReadService();
    writes = MockMovementWriteService();
    when(() => accounts.watchAccounts()).thenAnswer(
      (_) => Stream.value([
        KakeboReadModelMother.account(),
        KakeboReadModelMother.account(id: 'b', name: 'Savings'),
      ]),
    );
    when(() => categories.watchCategories()).thenAnswer(
      (_) => Stream.value([
        KakeboReadModelMother.category(id: 'z', name: 'Zoo'),
        KakeboReadModelMother.category(id: 'c', name: 'cinema'),
      ]),
    );
    when(
      () => movements.getMovement(id: any(named: 'id')),
    ).thenAnswer((_) async => KakeboReadModelMother.movement(id: 'm1'));
    when(() => writes.createMovement(any())).thenAnswer((_) async => 'new');
    when(
      () => writes.updateMovement(
        id: any(named: 'id'),
        input: any(named: 'input'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => writes.deleteMovement(id: any(named: 'id')),
    ).thenAnswer((_) async {});
  });

  Future<MovementFormStateService> build({String? movementId}) async {
    final service = MovementFormStateService(
      accounts,
      categories,
      movements,
      writes,
      movementId: movementId,
    );
    addTearDown(service.close);
    await pumpEventQueue();
    return service;
  }

  group('MovementFormStateService', () {
    test('loads accounts and sorted categories for a new movement', () async {
      final state = (await build()).state as MovementFormReady;

      expect(state.isNew, isTrue);
      expect(state.accounts.map((a) => a.id), ['a', 'b']);
      expect(state.categories.map((c) => c.name), ['cinema', 'Zoo']);
    });

    test('creates a movement and reports where it landed', () async {
      final service = await build();

      await service.submit(
        kind: MovementKind.expense,
        day: day,
        amount: '3,20',
        accountId: 'a',
        categoryId: 'c',
      );

      final input =
          verify(() => writes.createMovement(captureAny())).captured.single
              as MovementInput;
      expect(input.amountCents, 320);
      expect(input.categoryId, 'c');
      expect(service.state, isA<MovementFormSaved>());
    });

    test('updates an existing movement', () async {
      final service = await build(movementId: 'm1');
      expect((service.state as MovementFormReady).movement?.id, 'm1');

      await service.submit(
        kind: MovementKind.expense,
        day: day,
        amount: '1',
        accountId: 'b',
      );

      verify(
        () => writes.updateMovement(
          id: 'm1',
          input: any(named: 'input'),
        ),
      ).called(1);
      verifyNever(() => writes.createMovement(any()));
    });

    test('shows the domain error and writes nothing on bad input', () async {
      final service = await build();

      await service.submit(
        kind: MovementKind.transfer,
        day: day,
        amount: '1',
        accountId: 'a',
        toAccountId: 'a',
      );

      final state = service.state as MovementFormReady;
      expect(state.submitError, contains('two different accounts'));
      verifyNever(() => writes.createMovement(any()));
    });

    test('deletes an existing movement', () async {
      final service = await build(movementId: 'm1');

      await service.delete();

      verify(() => writes.deleteMovement(id: 'm1')).called(1);
      expect(service.state, isA<MovementFormDeleted>());
    });

    test('a load failure is reported', () async {
      when(
        () => movements.getMovement(id: any(named: 'id')),
      ).thenThrow(StateError('movement "x" not found'));

      final service = await build(movementId: 'x');

      expect(service.state, isA<MovementFormLoadFailure>());
    });
  });
}
