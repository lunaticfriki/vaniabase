import 'dart:async';

import 'package:core/modules/notes/domain/value_objects/note_importance.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/modules/notes/application/note/note_read_model.dart';
import 'package:frontend/modules/notes/application/note/note_read_service.dart';
import 'package:frontend/modules/notes/application/note/note_write_service.dart';

sealed class PinnedNotesState {
  const PinnedNotesState();
}

class PinnedNotesLoading extends PinnedNotesState {
  const PinnedNotesLoading();
}

class PinnedNotesLoaded extends PinnedNotesState {
  const PinnedNotesLoaded(this.notes);

  final List<NoteReadModel> notes;
}

class PinnedNotesError extends PinnedNotesState {
  const PinnedNotesError(this.message);

  final String message;
}

class PinnedNotesStateService extends Cubit<PinnedNotesState> {
  PinnedNotesStateService(this._readService, this._writeService)
    : super(const PinnedNotesLoading()) {
    _subscription = _readService
        .watchAll(pinned: true)
        .listen(
          (notes) => emit(PinnedNotesLoaded(notes)),
          onError: (Object error) => emit(PinnedNotesError(error.toString())),
        );
  }

  final NoteReadService _readService;
  final NoteWriteService _writeService;
  late final StreamSubscription<List<NoteReadModel>> _subscription;

  Future<void> togglePinned(NoteReadModel note) =>
      _writeService.update(id: note.id, pinned: !note.pinned);

  Future<void> changeImportance(
    NoteReadModel note,
    NoteImportance importance,
  ) => _writeService.update(id: note.id, importance: importance);

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}
