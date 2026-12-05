import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/composition_root.dart';
import 'package:frontend/modules/notes/application/all_notes/all_notes_state_service.dart';
import 'package:frontend/modules/notes/application/note/note_read_service.dart';
import 'package:frontend/modules/notes/application/note/note_write_service.dart';
import 'package:frontend/modules/notes/presentation/note_grid_page/note_grid_page_view.dart';
import 'package:frontend/modules/notes/presentation/change_note_importance_util.dart';
import 'package:frontend/modules/notes/presentation/toggle_note_pin_util.dart';
import 'package:go_router/go_router.dart';

const allNotesTitle = 'All notes';

class AllNotesContainer extends StatefulWidget {
  const AllNotesContainer({super.key});

  @override
  State<AllNotesContainer> createState() => _AllNotesContainerState();
}

class _AllNotesContainerState extends State<AllNotesContainer> {
  late final AllNotesStateService _stateService;

  @override
  void initState() {
    super.initState();
    _stateService = AllNotesStateService(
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
      child: BlocBuilder<AllNotesStateService, AllNotesState>(
        builder: (context, state) => switch (state) {
          AllNotesLoading() => const Center(child: CircularProgressIndicator()),
          AllNotesError(:final message) => Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(message, textAlign: TextAlign.center),
            ),
          ),
          AllNotesLoaded(:final notes) => NoteGridPageView(
            title: allNotesTitle,
            emptyMessage: 'No notes yet.',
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
