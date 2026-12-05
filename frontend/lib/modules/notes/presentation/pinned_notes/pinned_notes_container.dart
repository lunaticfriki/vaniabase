import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/composition_root.dart';
import 'package:frontend/modules/notes/application/note/note_read_service.dart';
import 'package:frontend/modules/notes/application/note/note_write_service.dart';
import 'package:frontend/modules/notes/application/pinned_notes/pinned_notes_state_service.dart';
import 'package:frontend/modules/notes/presentation/note_grid_page/note_grid_page_view.dart';
import 'package:frontend/modules/notes/presentation/change_note_importance_util.dart';
import 'package:frontend/modules/notes/presentation/toggle_note_pin_util.dart';
import 'package:go_router/go_router.dart';

const pinnedNotesTitle = 'Pinned';

class PinnedNotesContainer extends StatefulWidget {
  const PinnedNotesContainer({super.key});

  @override
  State<PinnedNotesContainer> createState() => _PinnedNotesContainerState();
}

class _PinnedNotesContainerState extends State<PinnedNotesContainer> {
  late final PinnedNotesStateService _stateService;

  @override
  void initState() {
    super.initState();
    _stateService = PinnedNotesStateService(
      getIt<NoteReadService>(),
      getIt<NoteWriteService>(),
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
      child: BlocBuilder<PinnedNotesStateService, PinnedNotesState>(
        builder: (context, state) => switch (state) {
          PinnedNotesLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
          PinnedNotesError(:final message) => Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(message, textAlign: TextAlign.center),
            ),
          ),
          PinnedNotesLoaded(:final notes) => NoteGridPageView(
            title: pinnedNotesTitle,
            emptyMessage: 'No pinned notes.',
            notes: notes,
            onNoteTap: (note) => context.push('/notes/${note.id}'),
            onTogglePin: (note) => toggleNotePinUtil(
              context,
              () => _stateService.togglePinned(note),
            ),
            onImportanceChanged: (note, importance) => changeNoteImportanceUtil(
              context,
              () => _stateService.changeImportance(note, importance),
            ),
          ),
        },
      ),
    );
  }
}
