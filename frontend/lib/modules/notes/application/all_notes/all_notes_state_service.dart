import 'dart:async';

import 'package:core/modules/notes/domain/value_objects/note_importance.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/modules/notes/application/note/note_read_model.dart';
import 'package:frontend/modules/notes/application/note/note_read_service.dart';
import 'package:frontend/modules/notes/application/note/note_write_service.dart';

sealed class AllNotesState {
  const AllNotesState();
}

class AllNotesLoading extends AllNotesState {
  const AllNotesLoading();
}

class AllNotesLoaded extends AllNotesState {
  const AllNotesLoaded(this.notes);

  final List<NoteReadModel> notes;
}

class AllNotesError extends AllNotesState {
  const AllNotesError(this.message);

  final String message;
}

class AllNotesStateService extends Cubit<AllNotesState> {
  AllNotesStateService(this._readService, this._writeService)
    : super(const AllNotesLoading()) {
    _subscription = _readService.watchAll().listen(
      (notes) => emit(AllNotesLoaded(notes)),
      onError: (Object error) => emit(AllNotesError(error.toString())),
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
