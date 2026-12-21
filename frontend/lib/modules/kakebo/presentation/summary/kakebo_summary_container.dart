import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/composition_root.dart';
import 'package:frontend/modules/kakebo/application/account/bank_account_read_service.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_read_service.dart';
import 'package:frontend/modules/kakebo/application/summary/kakebo_summary_state_service.dart';
import 'package:frontend/modules/kakebo/presentation/summary/kakebo_summary_view.dart';
import 'package:go_router/go_router.dart';

class KakeboSummaryContainer extends StatefulWidget {
  const KakeboSummaryContainer({super.key});

  @override
  State<KakeboSummaryContainer> createState() => _KakeboSummaryContainerState();
}

class _KakeboSummaryContainerState extends State<KakeboSummaryContainer> {
  late final KakeboSummaryStateService _stateService;

  @override
  void initState() {
    super.initState();
    _stateService = KakeboSummaryStateService(
      getIt<BankAccountReadService>(),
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
    void onSeeAll() => context.go('/kakebo');

    return BlocProvider.value(
      value: _stateService,
      child: BlocBuilder<KakeboSummaryStateService, KakeboSummaryState>(
        builder: (context, state) => switch (state) {
          KakeboSummaryLoading() => KakeboSummaryView(
            onSeeAll: onSeeAll,
            loading: true,
          ),
          KakeboSummaryError(:final message) => KakeboSummaryView(
            onSeeAll: onSeeAll,
            errorMessage: message,
          ),
          KakeboSummaryLoaded() => KakeboSummaryView(
            onSeeAll: onSeeAll,
            accounts: state.accounts,
            balances: state.balances,
            totalCents: state.totalCents,
            monthFlow: state.monthFlow,
            today: state.today,
          ),
        },
      ),
    );
  }
}
