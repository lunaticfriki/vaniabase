import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/composition_root.dart';
import 'package:frontend/modules/notes/application/note/edit_note_state_service.dart';
import 'package:frontend/modules/notes/application/note/note_read_service.dart';
import 'package:frontend/modules/notes/application/note/note_write_service.dart';
import 'package:frontend/modules/notes/application/notes_browser/notes_browser_state_service.dart';
import 'package:frontend/modules/notes/application/shared/format_note_date_util.dart';
import 'package:frontend/modules/notes/presentation/note_form/note_form_view.dart';
import 'package:frontend/shared/rich_text_editor/rich_text_editor.dart';
import 'package:go_router/go_router.dart';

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
    return BlocProvider.value(
      value: _stateService,
      child: BlocConsumer<EditNoteStateService, EditNoteState>(
        listenWhen: (previous, current) =>
            current is EditNoteDeleted ||
            (current is EditNoteReady && current.justSaved),
        listener: (context, state) {
          if (state is EditNoteDeleted) {
            context.go('/notes?folder=${state.folderId}');
          }
          if (state is EditNoteReady) {
            context.read<NotesBrowserStateService>().selectFolder(
              state.note.folderId,
            );
            ScaffoldMessenger.maybeOf(context)
              ?..hideCurrentSnackBar()
              ..showSnackBar(
                const SnackBar(
                  content: Text('Note saved'),
                  duration: Duration(seconds: 2),
                ),
              );
          }
        },
        builder: (context, state) => switch (state) {
          EditNoteLoading() => const Center(child: CircularProgressIndicator()),
          EditNoteLoadFailure(:final message) => Center(child: Text(message)),
          EditNoteDeleted() => const SizedBox.shrink(),
          EditNoteReady(:final note, :final isSubmitting, :final submitError) =>
            BlocBuilder<NotesBrowserStateService, NotesBrowserState>(
              builder: (context, browser) => NoteFormView(
                submitLabel: 'Save',
                editor: getIt<RichTextEditor>(),
                subtitle: formatNoteDateUtil(note.updatedAt),
                folders: browser is NotesBrowserLoaded ? browser.folders : [],
                initial: NoteFormInitialValues(
                  folderId: note.folderId,
                  title: note.title,
                  body: note.body,
                  pinned: note.pinned,
                  locked: note.locked,
                  color: note.color,
                  importance: note.importance,
                ),
                isSubmitting: isSubmitting,
                errorMessage: submitError,
                onSubmit:
                    ({
                      required folderId,
                      required title,
                      required body,
                      required pinned,
                      required color,
                      required importance,
                    }) => _stateService.save(
                      folderId: folderId,
                      title: title,
                      body: body,
                    ),
                onTogglePin: _stateService.togglePinned,
                onColorChanged: _stateService.recolor,
                onImportanceChanged: _stateService.changeImportance,
                onToggleLock:
                    ({
                      required folderId,
                      required title,
                      required body,
                      required pinned,
                      required color,
                      required importance,
                    }) => note.locked
                    ? _stateService.unlock()
                    : _stateService.lock(
                        folderId: folderId,
                        title: title,
                        body: body,
                      ),
                onBack: () => context.canPop()
                    ? context.pop()
                    : context.go('/notes?folder=${note.folderId}'),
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
