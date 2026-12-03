import 'dart:async';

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

  /// Pinned notes across every folder, most recently updated first.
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

  /// Unpinning drops the note from the watched list on its own. Throws when
  /// the write fails, for the page to report.
  Future<void> togglePinned(NoteReadModel note) =>
      _writeService.update(id: note.id, pinned: !note.pinned);

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}
