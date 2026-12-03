import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/composition_root.dart';
import 'package:frontend/modules/notes/application/note/edit_note_state_service.dart';
import 'package:frontend/modules/notes/application/note/note_read_service.dart';
import 'package:frontend/modules/notes/application/note/note_write_service.dart';
import 'package:frontend/modules/notes/application/notes_browser/notes_browser_state_service.dart';
import 'package:frontend/modules/notes/presentation/note_form/note_form_view.dart';
import 'package:go_router/go_router.dart';

/// `/notes/:id/edit`. The folder list (for moving the note) comes from the
/// NotesBrowserStateService that NotesShellContainer provides.
class EditNoteContainer extends StatefulWidget {
  const EditNoteContainer({required this.noteId, super.key});

  final String noteId;

  @override
  State<EditNoteContainer> createState() => _EditNoteContainerState();
}

class _EditNoteContainerState extends State<EditNoteContainer> {
  late final EditNoteStateService _stateService;

  @override
  void initState() {
    super.initState();
    _stateService = EditNoteStateService(
      getIt<NoteReadService>(),
      getIt<NoteWriteService>(),
      widget.noteId,
    );
  }

  @override
  void dispose() {
    _stateService.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    void backToNote() => context.go('/notes/${widget.noteId}');

    return BlocProvider.value(
      value: _stateService,
      child: BlocConsumer<EditNoteStateService, EditNoteState>(
        listener: (context, state) {
          if (state is EditNoteSuccess) context.go('/notes/${state.noteId}');
          if (state is EditNoteDeleted) {
            context.go('/notes?folder=${state.folderId}');
          }
        },
        builder: (context, state) => switch (state) {
          EditNoteLoading() => const Center(child: CircularProgressIndicator()),
          EditNoteLoadFailure(:final message) => Center(child: Text(message)),
          EditNoteSuccess() || EditNoteDeleted() => const SizedBox.shrink(),
          EditNoteReady(:final note, :final isSubmitting, :final submitError) =>
            BlocBuilder<NotesBrowserStateService, NotesBrowserState>(
              builder: (context, browser) => NoteFormView(
                formTitle: 'Edit note',
                submitLabel: 'Save',
                folders: browser is NotesBrowserLoaded ? browser.folders : [],
                initial: NoteFormInitialValues(
                  folderId: note.folderId,
                  title: note.title,
                  body: note.body,
                  pinned: note.pinned,
                ),
                isSubmitting: isSubmitting,
                errorMessage: submitError,
                onSubmit:
                    ({
                      required folderId,
                      required title,
                      required body,
                      required pinned,
                    }) => _stateService.submit(
                      folderId: folderId,
                      title: title,
                      body: body,
                      pinned: pinned,
                    ),
                onCancel: backToNote,
                onDelete: () => _confirmAndDelete(context),
              ),
            ),
        },
      ),
    );
  }

  Future<void> _confirmAndDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete note'),
        content: const Text(
          'This will permanently delete this note. This cannot be undone.',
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
