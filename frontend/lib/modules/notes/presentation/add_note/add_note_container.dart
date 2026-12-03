import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/composition_root.dart';
import 'package:frontend/modules/notes/application/note/add_note_state_service.dart';
import 'package:frontend/modules/notes/application/note/note_write_service.dart';
import 'package:frontend/modules/notes/application/notes_browser/notes_browser_state_service.dart';
import 'package:frontend/modules/notes/presentation/note_form/note_form_view.dart';
import 'package:frontend/shared/rich_text_editor/rich_text_editor.dart';
import 'package:go_router/go_router.dart';

/// `/notes/new?folder=<id>`. The folder list comes from the
/// NotesBrowserStateService that NotesShellContainer provides.
class AddNoteContainer extends StatefulWidget {
  const AddNoteContainer({this.folderId, super.key});

  /// Preselected folder; defaults to the shell's selected one.
  final String? folderId;

  @override
  State<AddNoteContainer> createState() => _AddNoteContainerState();
}

class _AddNoteContainerState extends State<AddNoteContainer> {
  late final AddNoteStateService _stateService;

  @override
  void initState() {
    super.initState();
    _stateService = AddNoteStateService(getIt<NoteWriteService>());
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
      child: BlocConsumer<AddNoteStateService, AddNoteState>(
        listener: (context, state) {
          if (state is AddNoteSuccess) context.go('/notes/${state.noteId}');
        },
        builder: (context, state) =>
            BlocBuilder<NotesBrowserStateService, NotesBrowserState>(
              builder: (context, browser) => switch (browser) {
                NotesBrowserLoading() => const Center(
                  child: CircularProgressIndicator(),
                ),
                NotesBrowserError(:final message) => Center(
                  child: Text(message),
                ),
                NotesBrowserLoaded(:final folders) when folders.isEmpty =>
                  const Center(child: Text('Create a folder first.')),
                NotesBrowserLoaded(:final folders) => NoteFormView(
                  formTitle: 'New note',
                  submitLabel: 'Create note',
                  editor: getIt<RichTextEditor>(),
                  folders: folders,
                  initial: NoteFormInitialValues(
                    folderId:
                        widget.folderId ??
                        browser.selectedFolderId ??
                        folders.first.id,
                  ),
                  isSubmitting:
                      state is AddNoteInProgress || state is AddNoteSuccess,
                  errorMessage: state is AddNoteFailure ? state.message : null,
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
                  onBack: () => context.canPop()
                      ? context.pop()
                      : context.go(_folderLocation(browser.selectedFolderId)),
                ),
              },
            ),
      ),
    );
  }

  static String _folderLocation(String? folderId) =>
      folderId == null ? '/notes' : '/notes?folder=$folderId';
}
