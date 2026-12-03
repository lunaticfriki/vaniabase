import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/modules/notes/application/note/note_read_model.dart';
import 'package:frontend/modules/notes/application/note/note_read_service.dart';
import 'package:frontend/modules/notes/application/note/note_write_service.dart';
import 'package:frontend/modules/notes/application/note/validate_note_input_util.dart';

sealed class EditNoteState {
  const EditNoteState();
}

class EditNoteLoading extends EditNoteState {
  const EditNoteLoading();
}

class EditNoteLoadFailure extends EditNoteState {
  const EditNoteLoadFailure(this.message);

  final String message;
}

class EditNoteReady extends EditNoteState {
  const EditNoteReady(this.note, {this.isSubmitting = false, this.submitError});

  final NoteReadModel note;
  final bool isSubmitting;
  final String? submitError;
}

class EditNoteSuccess extends EditNoteState {
  const EditNoteSuccess(this.noteId);

  final String noteId;
}

class EditNoteDeleted extends EditNoteState {
  const EditNoteDeleted(this.folderId);

  /// Folder the note was in, to go back to its list.
  final String folderId;
}

class EditNoteStateService extends Cubit<EditNoteState> {
  EditNoteStateService(this._readService, this._writeService, this._noteId)
    : super(const EditNoteLoading()) {
    _load();
  }

  final NoteReadService _readService;
  final NoteWriteService _writeService;
  final String _noteId;

  Future<void> _load() async {
    try {
      final note = await _readService.getById(id: _noteId);
      emit(EditNoteReady(note));
    } catch (error) {
      emit(EditNoteLoadFailure(error.toString()));
    }
  }

  Future<void> submit({
    required String folderId,
    required String title,
    required String body,
    required bool pinned,
  }) async {
    final current = state;
    if (current is! EditNoteReady || current.isSubmitting) return;
    emit(EditNoteReady(current.note, isSubmitting: true));
    try {
      final input = validateNoteInputUtil(title: title, body: body);
      await _writeService.update(
        id: _noteId,
        folderId: folderId,
        title: input.title,
        body: input.body,
        pinned: pinned,
      );
      emit(EditNoteSuccess(_noteId));
    } catch (error) {
      emit(EditNoteReady(current.note, submitError: error.toString()));
    }
  }

  Future<void> delete() async {
    final current = state;
    if (current is! EditNoteReady || current.isSubmitting) return;
    emit(EditNoteReady(current.note, isSubmitting: true));
    try {
      await _writeService.delete(id: _noteId);
      emit(EditNoteDeleted(current.note.folderId));
    } catch (error) {
      emit(EditNoteReady(current.note, submitError: error.toString()));
    }
  }
}
