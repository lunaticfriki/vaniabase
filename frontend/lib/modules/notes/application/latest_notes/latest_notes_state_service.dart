import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/modules/notes/application/note/note_read_model.dart';
import 'package:frontend/modules/notes/application/note/note_read_service.dart';
import 'package:frontend/modules/notes/application/note/note_write_service.dart';

const latestNotesCount = 5;

sealed class LatestNotesState {
  const LatestNotesState();
}

class LatestNotesLoading extends LatestNotesState {
  const LatestNotesLoading();
}

class LatestNotesLoaded extends LatestNotesState {
  const LatestNotesLoaded(this.notes);

  final List<NoteReadModel> notes;
}

class LatestNotesError extends LatestNotesState {
  const LatestNotesError(this.message);

  final String message;
}

class LatestNotesStateService extends Cubit<LatestNotesState> {
  LatestNotesStateService(this._readService, this._writeService)
    : super(const LatestNotesLoading()) {
    _subscription = _readService
        .watchAll(limit: latestNotesCount)
        .listen(
          (notes) =>
              emit(LatestNotesLoaded(notes.take(latestNotesCount).toList())),
          onError: (Object error) => emit(LatestNotesError(error.toString())),
        );
  }

  final NoteReadService _readService;
  final NoteWriteService _writeService;

  /// The watched list re-emits on its own. Throws when the write fails, for
  /// the page to report.
  Future<void> togglePinned(NoteReadModel note) =>
      _writeService.update(id: note.id, pinned: !note.pinned);
  late final StreamSubscription<List<NoteReadModel>> _subscription;

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}
