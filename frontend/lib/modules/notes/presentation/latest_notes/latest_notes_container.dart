import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/composition_root.dart';
import 'package:frontend/modules/notes/application/latest_notes/latest_notes_state_service.dart';
import 'package:frontend/modules/notes/application/note/note_read_model.dart';
import 'package:frontend/modules/notes/application/note/note_read_service.dart';
import 'package:frontend/modules/notes/application/note/note_write_service.dart';
import 'package:frontend/modules/notes/presentation/latest_notes/latest_notes_view.dart';
import 'package:frontend/modules/notes/presentation/change_note_importance_util.dart';
import 'package:frontend/modules/notes/presentation/toggle_note_pin_util.dart';
import 'package:go_router/go_router.dart';

class LatestNotesContainer extends StatefulWidget {
  const LatestNotesContainer({super.key});

  @override
  State<LatestNotesContainer> createState() => _LatestNotesContainerState();
}

class _LatestNotesContainerState extends State<LatestNotesContainer> {
  late final LatestNotesStateService _stateService;

  @override
  void initState() {
    super.initState();
    _stateService = LatestNotesStateService(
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
    void onNoteTap(NoteReadModel note) => context.push('/notes/${note.id}');
    void onSeeAll() => context.go('/notes/all');

    return BlocProvider.value(
      value: _stateService,
      child: BlocBuilder<LatestNotesStateService, LatestNotesState>(
        builder: (context, state) => switch (state) {
          LatestNotesLoading() => LatestNotesView.loading(
            onNoteTap: onNoteTap,
            onSeeAll: onSeeAll,
          ),
          LatestNotesError(:final message) => LatestNotesView.error(
            message,
            onNoteTap: onNoteTap,
            onSeeAll: onSeeAll,
          ),
          LatestNotesLoaded(:final notes) => LatestNotesView(
            notes: notes,
            onNoteTap: onNoteTap,
            onSeeAll: onSeeAll,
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
