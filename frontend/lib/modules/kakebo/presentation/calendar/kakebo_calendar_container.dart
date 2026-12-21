import 'package:core/modules/kakebo/domain/value_objects/kakebo_period.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/composition_root.dart';
import 'package:frontend/modules/kakebo/application/account/bank_account_read_service.dart';
import 'package:frontend/modules/kakebo/application/calendar/kakebo_calendar_state_service.dart';
import 'package:frontend/modules/kakebo/application/category/movement_category_read_service.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_read_service.dart';
import 'package:frontend/modules/kakebo/presentation/calendar/kakebo_calendar_view.dart';
import 'package:go_router/go_router.dart';

class KakeboCalendarContainer extends StatefulWidget {
  const KakeboCalendarContainer({super.key});

  @override
  State<KakeboCalendarContainer> createState() =>
      _KakeboCalendarContainerState();
}

class _KakeboCalendarContainerState extends State<KakeboCalendarContainer> {
  late final KakeboCalendarStateService _stateService;

  @override
  void initState() {
    super.initState();
    _stateService = KakeboCalendarStateService(
      getIt<BankAccountReadService>(),
      getIt<MovementCategoryReadService>(),
      getIt<MovementReadService>(),
    );
  }

  @override
  void dispose() {
    _stateService.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _stateService,
      child: BlocBuilder<KakeboCalendarStateService, KakeboCalendarState>(
        builder: (context, state) => switch (state) {
          KakeboCalendarLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
          KakeboCalendarError(:final message) => Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(message, textAlign: TextAlign.center),
            ),
          ),
          KakeboCalendarLoaded() => KakeboCalendarView(
            data: state,
            onViewChanged: _stateService.setView,
            onPrevious: _stateService.previous,
            onNext: _stateService.next,
            onToday: _stateService.goToToday,
            onDayTap: _stateService.openDay,
            onMonthTap: _stateService.openMonth,
            onToggleAccount: _stateService.toggleAccount,
            onMovementTap: (movement) =>
                context.push('/kakebo/movements/${movement.id}'),
            onNewMovement: () {
              final period = state.period;
              final day = period.view == KakeboView.day
                  ? period.anchor
                  : state.today;
              context.push('/kakebo/movements/new?date=${day.iso}');
            },
            onManageAccounts: () => context.go('/kakebo/accounts'),
          ),
        },
      ),
    );
  }
}
