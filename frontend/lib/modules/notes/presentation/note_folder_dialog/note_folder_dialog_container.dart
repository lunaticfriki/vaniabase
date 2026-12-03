import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/composition_root.dart';
import 'package:frontend/modules/notes/application/folder/note_folder_form_state_service.dart';
import 'package:frontend/modules/notes/application/folder/note_folder_read_model.dart';
import 'package:frontend/modules/notes/application/folder/note_folder_write_service.dart';
import 'package:frontend/modules/notes/presentation/note_folder_dialog/note_folder_dialog_view.dart';
import 'package:go_router/go_router.dart';

/// Opens the new-folder dialog, or the rename dialog when [folder] is
/// given. Resolves to the saved folder's id, or null when cancelled.
Future<String?> showNoteFolderDialog(
  BuildContext context, {
  NoteFolderReadModel? folder,
}) {
  return showDialog<String>(
    context: context,
    builder: (context) => NoteFolderDialogContainer(folder: folder),
  );
}

/// Opens the new-folder dialog and, once it's created, shows that folder.
Future<void> openNewFolderDialog(BuildContext context) async {
  final folderId = await showNoteFolderDialog(context);
  if (folderId != null && context.mounted) {
    context.go('/notes?folder=$folderId');
  }
}

class NoteFolderDialogContainer extends StatefulWidget {
  const NoteFolderDialogContainer({this.folder, super.key});

  final NoteFolderReadModel? folder;

  @override
  State<NoteFolderDialogContainer> createState() =>
      _NoteFolderDialogContainerState();
}

class _NoteFolderDialogContainerState extends State<NoteFolderDialogContainer> {
  late final NoteFolderFormStateService _stateService;

  @override
  void initState() {
    super.initState();
    _stateService = NoteFolderFormStateService(
      getIt<NoteFolderWriteService>(),
      folderId: widget.folder?.id,
    );
  }

  @override
  void dispose() {
    _stateService.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final folder = widget.folder;
    return BlocProvider.value(
      value: _stateService,
      child: BlocConsumer<NoteFolderFormStateService, NoteFolderFormState>(
        listener: (context, state) {
          if (state is NoteFolderFormSuccess) {
            Navigator.of(context).pop(state.folderId);
          }
        },
        builder: (context, state) => NoteFolderDialogView(
          title: folder == null ? 'New folder' : 'Rename folder',
          submitLabel: folder == null ? 'Create' : 'Rename',
          initialName: folder?.name ?? '',
          isSubmitting:
              state is NoteFolderFormInProgress ||
              state is NoteFolderFormSuccess,
          errorMessage: state is NoteFolderFormFailure ? state.message : null,
          onSubmit: _stateService.submit,
          onCancel: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }
}
