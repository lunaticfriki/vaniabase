import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/composition_root.dart';
import 'package:frontend/modules/tasks/application/task/add_task_state_service.dart';
import 'package:frontend/modules/tasks/application/task/task_write_service.dart';
import 'package:frontend/modules/tasks/presentation/task_form/task_form_view.dart';
import 'package:go_router/go_router.dart';

class AddTaskContainer extends StatefulWidget {
  const AddTaskContainer({super.key});

  @override
  State<AddTaskContainer> createState() => _AddTaskContainerState();
}

class _AddTaskContainerState extends State<AddTaskContainer> {
  late final AddTaskStateService _stateService;

  @override
  void initState() {
    super.initState();
    _stateService = AddTaskStateService(getIt<TaskWriteService>());
  }

  @override
  void dispose() {
    _stateService.close();
    super.dispose();
  }

  void _back(BuildContext context) =>
      context.canPop() ? context.pop() : context.go('/tasks');

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _stateService,
      child: BlocConsumer<AddTaskStateService, AddTaskState>(
        listener: (context, state) {
          if (state is AddTaskSuccess) _back(context);
        },
        builder: (context, state) => TaskFormView(
          formTitle: 'New task',
          submitLabel: 'Create task',
          initial: const TaskFormInitialValues(),
          isSubmitting: state is AddTaskInProgress || state is AddTaskSuccess,
          errorMessage: state is AddTaskFailure ? state.message : null,
          onSubmit: ({required name, required importance}) =>
              _stateService.submit(name: name, importance: importance),
          onBack: () => _back(context),
        ),
      ),
    );
  }
}
