import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/modules/notes/application/notes_browser/notes_browser_state_service.dart';
import 'package:frontend/modules/notes/presentation/note_folder_dialog/note_folder_dialog_container.dart';
import 'package:frontend/modules/notes/presentation/notes_browser/notes_browser_view.dart';
import 'package:frontend/modules/notes/presentation/change_note_importance_util.dart';
import 'package:frontend/modules/notes/presentation/toggle_note_pin_util.dart';
import 'package:go_router/go_router.dart';

class NotesBrowserContainer extends StatelessWidget {
  const NotesBrowserContainer({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotesBrowserStateService, NotesBrowserState>(
      builder: (context, state) => switch (state) {
        NotesBrowserLoading() => const Center(
          child: CircularProgressIndicator(),
        ),
        NotesBrowserError(:final message) => Center(child: Text(message)),
        NotesBrowserLoaded() => NotesBrowserView(
          folders: state.folders,
          selectedFolderId: state.selectedFolderId,
          notes: state.notes,
          notesLoading: state.notesLoading,
          onFolderSelected: (id) => context.go('/notes?folder=$id'),
          onNoteTap: (note) => context.push('/notes/${note.id}'),
          onTogglePin: (note) => toggleNotePinUtil(
            context,
            () => context.read<NotesBrowserStateService>().togglePinned(note),
          ),
          onImportanceChanged: (note, importance) => changeNoteImportanceUtil(
            context,
            () => context.read<NotesBrowserStateService>().changeImportance(
              note,
              importance,
            ),
          ),
          onReorder: (oldIndex, newIndex) => _reorder(context, () {
            return context.read<NotesBrowserStateService>().reorder(
              oldIndex,
              newIndex,
            );
          }),
          onNewNote: () =>
              context.push('/notes/new?folder=${state.selectedFolderId}'),
          onNewFolder: () => openNewFolderDialog(context),
          onRenameFolder: (folder) =>
              showNoteFolderDialog(context, folder: folder),
          onDeleteFolder: (folder) =>
              context.go('/notes/folders/${folder.id}/delete'),
        ),
      },
    );
  }

  static Future<void> _reorder(
    BuildContext context,
    Future<void> Function() write,
  ) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      await write();
    } catch (_) {
      messenger?.showSnackBar(
        const SnackBar(content: Text("Couldn't save the new order")),
      );
    }
  }
}
