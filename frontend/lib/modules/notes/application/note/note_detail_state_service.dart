import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/modules/notes/application/note/note_read_model.dart';
import 'package:frontend/modules/notes/application/note/note_read_service.dart';

sealed class NoteDetailState {
  const NoteDetailState();
}

class NoteDetailLoading extends NoteDetailState {
  const NoteDetailLoading();
}

class NoteDetailLoaded extends NoteDetailState {
  const NoteDetailLoaded(this.note);

  final NoteReadModel note;
}

class NoteDetailError extends NoteDetailState {
  const NoteDetailError(this.message);

  final String message;
}

class NoteDetailStateService extends Cubit<NoteDetailState> {
  NoteDetailStateService(this._readService, this._noteId)
    : super(const NoteDetailLoading()) {
    _load();
  }

  final NoteReadService _readService;
  final String _noteId;

  Future<void> _load() async {
    try {
      emit(NoteDetailLoaded(await _readService.getById(id: _noteId)));
    } catch (error) {
      emit(NoteDetailError(error.toString()));
    }
  }
}
