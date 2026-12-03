import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/composition_root.dart';
import 'package:frontend/modules/notes/application/note/note_detail_state_service.dart';
import 'package:frontend/modules/notes/application/note/note_read_service.dart';
import 'package:frontend/modules/notes/presentation/note_detail/note_detail_view.dart';
import 'package:go_router/go_router.dart';

class NoteDetailContainer extends StatefulWidget {
  const NoteDetailContainer({required this.noteId, super.key});

  final String noteId;

  @override
  State<NoteDetailContainer> createState() => _NoteDetailContainerState();
}

class _NoteDetailContainerState extends State<NoteDetailContainer> {
  late final NoteDetailStateService _stateService;

  @override
  void initState() {
    super.initState();
    _stateService = NoteDetailStateService(
      getIt<NoteReadService>(),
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
      child: BlocBuilder<NoteDetailStateService, NoteDetailState>(
        builder: (context, state) => switch (state) {
          NoteDetailLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
          NoteDetailError(:final message) => Center(child: Text(message)),
          NoteDetailLoaded(:final note) => NoteDetailView(
            note: note,
            onBack: () => context.canPop()
                ? context.pop()
                : context.go('/notes?folder=${note.folderId}'),
            onEdit: () => context.go('/notes/${note.id}/edit'),
          ),
        },
      ),
    );
  }
}
