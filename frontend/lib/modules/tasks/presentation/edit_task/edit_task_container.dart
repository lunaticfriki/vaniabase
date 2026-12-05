import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/composition_root.dart';
import 'package:frontend/modules/tasks/application/task/edit_task_state_service.dart';
import 'package:frontend/modules/tasks/application/task/task_read_service.dart';
import 'package:frontend/modules/tasks/application/task/task_write_service.dart';
import 'package:frontend/modules/tasks/presentation/task_form/task_form_view.dart';
import 'package:go_router/go_router.dart';

class EditTaskContainer extends StatefulWidget {
  const EditTaskContainer({required this.taskId, super.key});

  final String taskId;

  @override
  State<EditTaskContainer> createState() => _EditTaskContainerState();
}

class _EditTaskContainerState extends State<EditTaskContainer> {
  late final EditTaskStateService _stateService;

  @override
  void initState() {
    super.initState();
    _stateService = EditTaskStateService(
      getIt<TaskReadService>(),
      getIt<TaskWriteService>(),
      widget.taskId,
    );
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
      child: BlocConsumer<EditTaskStateService, EditTaskState>(
        listenWhen: (previous, current) =>
            current is EditTaskDeleted ||
            (current is EditTaskReady && current.justSaved),
        listener: (context, state) {
          if (state is EditTaskDeleted) context.go('/tasks');
          if (state is EditTaskReady) {
            ScaffoldMessenger.maybeOf(context)
              ?..hideCurrentSnackBar()
              ..showSnackBar(
                const SnackBar(
                  content: Text('Task saved'),
                  duration: Duration(seconds: 2),
                ),
              );
          }
        },
        builder: (context, state) => switch (state) {
          EditTaskLoading() => const Center(child: CircularProgressIndicator()),
          EditTaskLoadFailure(:final message) => Center(child: Text(message)),
          EditTaskDeleted() => const SizedBox.shrink(),
          EditTaskReady(:final task, :final isSubmitting, :final submitError) =>
            TaskFormView(
              formTitle: 'Task',
              submitLabel: 'Save',
              initial: TaskFormInitialValues(
                name: task.name,
                completed: task.completed,
                importance: task.importance,
              ),
              isSubmitting: isSubmitting,
              errorMessage: submitError,
              onSubmit: ({required name, required importance}) =>
                  _stateService.save(name: name),
              onToggleCompleted: _stateService.toggleCompleted,
              onImportanceChanged: _stateService.changeImportance,
              onBack: () => _back(context),
              onDelete: () => _confirmAndDelete(context),
            ),
        },
      ),
    );
  }

  Future<void> _confirmAndDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete task'),
        content: const Text(
          'This will permanently delete this task. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) _stateService.delete();
  }
}
