import 'package:core/modules/kakebo/domain/value_objects/calendar_day.dart';
import 'package:core/modules/kakebo/domain/value_objects/kakebo_period.dart';
import 'package:core/modules/kakebo/domain/value_objects/movement_kind.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/kakebo/application/calendar/kakebo_calendar_state_service.dart';
import 'package:mocktail/mocktail.dart';

import 'kakebo_fakes.dart';
import 'kakebo_read_model_mother.dart';

void main() {
  late MockBankAccountReadService accounts;
  late MockMovementCategoryReadService categories;
  late MockMovementReadService movements;
  final today = CalendarDay.of(2026, 12, 21);

  setUp(() {
    accounts = MockBankAccountReadService();
    categories = MockMovementCategoryReadService();
    movements = MockMovementReadService();
    when(() => accounts.watchAccounts()).thenAnswer(
      (_) => Stream.value([
        KakeboReadModelMother.account(
          id: 'b',
          name: 'Savings',
          openingCents: 5000,
          createdAt: DateTime(2026, 2, 1),
        ),
        KakeboReadModelMother.account(id: 'a', openingCents: 10000),
      ]),
    );
    when(
      () => categories.watchCategories(),
    ).thenAnswer((_) => Stream.value([KakeboReadModelMother.category()]));
    when(() => movements.watchMovements()).thenAnswer(
      (_) => Stream.value([
        KakeboReadModelMother.movement(id: 'm1', cents: 2500),
        KakeboReadModelMother.movement(
          id: 'm2',
          kind: MovementKind.income,
          accountId: 'b',
          cents: 1000,
        ),
      ]),
    );
  });

  Future<KakeboCalendarStateService> loaded() async {
    final service = KakeboCalendarStateService(
      accounts,
      categories,
      movements,
      today: today,
    );
    addTearDown(service.close);
    await pumpEventQueue();
    return service;
  }

  KakeboCalendarLoaded stateOf(KakeboCalendarStateService service) =>
      service.state as KakeboCalendarLoaded;

  group('KakeboCalendarStateService', () {
    test('loads once every stream delivered, on this month', () async {
      final state = stateOf(await loaded());

      expect(state.period, KakeboPeriod(KakeboView.month, today));
      expect(state.accounts.map((a) => a.id), ['a', 'b']);
      expect(state.visibleAccountIds, {'a', 'b'});
      expect(state.ledger.totalAt(today, state.visibleAccountIds), 13500);
      expect(state.movementsOn(today), hasLength(2));
      expect(state.categories.keys, ['cat']);
    });

    test('stays loading until all three streams delivered', () async {
      when(
        () => movements.watchMovements(),
      ).thenAnswer((_) => const Stream.empty());

      final service = await loaded();

      expect(service.state, isA<KakeboCalendarLoading>());
    });

    test('emits the error when a stream fails', () async {
      when(
        () => movements.watchMovements(),
      ).thenAnswer((_) => Stream.error(Exception('permission-denied')));

      final service = await loaded();

      expect(service.state, isA<KakeboCalendarError>());
    });

    test('switches view and steps through periods', () async {
      final service = await loaded();

      service.setView(KakeboView.week);
      expect(stateOf(service).period.start, CalendarDay.of(2026, 12, 21));
      service.next();
      expect(stateOf(service).period.start, CalendarDay.of(2026, 12, 28));
      service.goToToday();
      expect(stateOf(service).period.anchor, today);
      service.openDay(CalendarDay.of(2026, 3, 4));
      expect(
        stateOf(service).period,
        KakeboPeriod(KakeboView.day, CalendarDay.of(2026, 3, 4)),
      );
      service.openMonth(CalendarDay.of(2026, 5, 1));
      expect(stateOf(service).period.view, KakeboView.month);
      service.previous();
      expect(stateOf(service).period.start, CalendarDay.of(2026, 4, 1));
    });

    test('toggleAccount hides and shows, never the last one', () async {
      final service = await loaded();

      service.toggleAccount('a');
      expect(stateOf(service).visibleAccountIds, {'b'});
      service.toggleAccount('b');
      expect(stateOf(service).visibleAccountIds, {'b'});
      service.toggleAccount('a');
      expect(stateOf(service).visibleAccountIds, {'a', 'b'});
      service.toggleAccount('ghost');
      expect(stateOf(service).hiddenAccountIds, isEmpty);
    });
  });
}
