import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/composition_root.dart';
import 'package:frontend/modules/notes/application/folder/delete_note_folder_state_service.dart';
import 'package:frontend/modules/notes/application/folder/note_folder_write_service.dart';
import 'package:frontend/modules/notes/application/note/note_read_service.dart';
import 'package:frontend/modules/notes/application/notes_browser/notes_browser_state_service.dart';
import 'package:frontend/modules/notes/presentation/delete_note_folder/delete_note_folder_view.dart';
import 'package:frontend/modules/notes/presentation/note_folder_dialog/note_folder_dialog_view.dart';
import 'package:go_router/go_router.dart';

/// `/notes/folders/:folderId/delete`. The folder list (the folder's name,
/// and where its notes can go) comes from the NotesBrowserStateService
/// that NotesShellContainer provides.
class DeleteNoteFolderContainer extends StatefulWidget {
  const DeleteNoteFolderContainer({required this.folderId, super.key});

  final String folderId;

  @override
  State<DeleteNoteFolderContainer> createState() =>
      _DeleteNoteFolderContainerState();
}

class _DeleteNoteFolderContainerState extends State<DeleteNoteFolderContainer> {
  late final DeleteNoteFolderStateService _stateService;

  @override
  void initState() {
    super.initState();
    _stateService = DeleteNoteFolderStateService(
      getIt<NoteReadService>(),
      getIt<NoteFolderWriteService>(),
      widget.folderId,
    );
  }

  @override
  void dispose() {
    _stateService.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    void cancel() => context.go('/notes?folder=${widget.folderId}');

    return BlocProvider.value(
      value: _stateService,
      child: BlocConsumer<DeleteNoteFolderStateService, DeleteNoteFolderState>(
        listener: (context, state) {
          if (state is DeleteNoteFolderDeleted) context.go('/notes');
        },
        builder: (context, state) => switch (state) {
          DeleteNoteFolderLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
          DeleteNoteFolderLoadFailure(:final message) => Center(
            child: Text(message),
          ),
          DeleteNoteFolderDeleted() => const SizedBox.shrink(),
          DeleteNoteFolderReady() =>
            BlocBuilder<NotesBrowserStateService, NotesBrowserState>(
              builder: (context, browser) {
                if (browser is! NotesBrowserLoaded) {
                  return const Center(child: CircularProgressIndicator());
                }
                final folder = browser.folders
                    .where((f) => f.id == widget.folderId)
                    .firstOrNull;
                if (folder == null) {
                  return const Center(child: Text('Folder not found.'));
                }
                return DeleteNoteFolderView(
                  folderName: folder.name,
                  otherFolders: [
                    for (final f in browser.folders)
                      if (f.id != widget.folderId) f,
                  ],
                  notes: state.notes,
                  selectedIds: state.selectedIds,
                  moves: state.moves,
                  isDeleting: state.isDeleting,
                  errorMessage: state.error,
                  onToggleSelected: _stateService.toggleSelected,
                  onToggleSelectAll: _stateService.toggleSelectAll,
                  onMoveChoice: (choice) => switch (choice) {
                    MoveToFolderChoice(:final folderId) =>
                      _stateService.moveSelectedToFolder(folderId),
                    MoveToNewFolderChoice() => _askNewFolderName(context),
                    DontMoveChoice() => _stateService.dontMoveSelected(),
                  },
                  onDelete: () => _confirmAndDelete(context, folder.name),
                  onCancel: cancel,
                );
              },
            ),
        },
      ),
    );
  }

  Future<void> _askNewFolderName(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (context) =>
          _NewFolderNameDialog(onSubmit: _stateService.moveSelectedToNewFolder),
    );
  }

  Future<void> _confirmAndDelete(BuildContext context, String name) async {
    final current = _stateService.state;
    if (current is! DeleteNoteFolderReady) return;
    final moved = current.movedCount;
    final deleted = current.deletedCount;
    String notesWord(int n) => n == 1 ? 'note' : 'notes';
    final details = [
      if (moved > 0) '$moved ${notesWord(moved)} will be moved.',
      if (deleted > 0)
        '$deleted ${notesWord(deleted)} will be permanently deleted.',
      'This cannot be undone.',
    ].join(' ');

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete folder "$name"?'),
        content: Text(details),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const ValueKey('confirm-delete-folder'),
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

/// Asks for a new folder's name. Nothing is created here: the folder is
/// only created when the deletion is confirmed.
class _NewFolderNameDialog extends StatefulWidget {
  const _NewFolderNameDialog({required this.onSubmit});

  /// Returns an error message, or null when the name was accepted.
  final String? Function(String name) onSubmit;

  @override
  State<_NewFolderNameDialog> createState() => _NewFolderNameDialogState();
}

class _NewFolderNameDialogState extends State<_NewFolderNameDialog> {
  String? _error;

  @override
  Widget build(BuildContext context) {
    return NoteFolderDialogView(
      title: 'Move to a new folder',
      submitLabel: 'Move',
      isSubmitting: false,
      errorMessage: _error,
      onSubmit: (name) {
        final error = widget.onSubmit(name);
        if (error == null) {
          Navigator.of(context).pop();
        } else {
          setState(() => _error = error);
        }
      },
      onCancel: () => Navigator.of(context).pop(),
    );
  }
}
