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
  const EditNoteReady(
    this.note, {
    this.isSubmitting = false,
    this.submitError,
    this.justSaved = false,
  });

  /// The note as last saved.
  final NoteReadModel note;
  final bool isSubmitting;
  final String? submitError;

  /// True only on the state emitted right after the title/body/folder were
  /// saved, for the page to confirm it once.
  final bool justSaved;
}

class EditNoteDeleted extends EditNoteState {
  const EditNoteDeleted(this.folderId);

  /// Folder the note was in, to go back to its list.
  final String folderId;
}

/// `/notes/:id`: the note is always open for editing unless it's locked.
/// Saving keeps the page; pinning and (un)locking are saved right away.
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

  Future<void> save({
    required String folderId,
    required String title,
    required String body,
  }) => _saveContent(folderId: folderId, title: title, body: body);

  /// Saves what's in the form along with the lock, so nothing typed is left
  /// unsaved behind a read-only note.
  Future<void> lock({
    required String folderId,
    required String title,
    required String body,
  }) => _saveContent(folderId: folderId, title: title, body: body, lock: true);

  Future<void> unlock() => _write(
    (note) => note.copyWith(locked: false),
    (_) => _writeService.update(id: _noteId, locked: false),
  );

  Future<void> togglePinned() => _write(
    (note) => note.copyWith(pinned: !note.pinned),
    (note) => _writeService.update(id: _noteId, pinned: !note.pinned),
  );

  Future<void> delete() async {
    final current = state;
    if (current is! EditNoteReady || current.isSubmitting) return;
    if (current.note.locked) {
      emit(
        EditNoteReady(current.note, submitError: 'Unlock the note to delete'),
      );
      return;
    }
    emit(EditNoteReady(current.note, isSubmitting: true));
    try {
      await _writeService.delete(id: _noteId);
      emit(EditNoteDeleted(current.note.folderId));
    } catch (error) {
      emit(EditNoteReady(current.note, submitError: error.toString()));
    }
  }

  Future<void> _saveContent({
    required String folderId,
    required String title,
    required String body,
    bool lock = false,
  }) async {
    final current = state;
    if (current is! EditNoteReady || current.isSubmitting) return;
    if (current.note.locked) {
      emit(EditNoteReady(current.note, submitError: 'Unlock the note to edit'));
      return;
    }
    final ({String title, String body}) input;
    try {
      input = validateNoteInputUtil(title: title, body: body);
    } catch (error) {
      emit(EditNoteReady(current.note, submitError: error.toString()));
      return;
    }
    final moves = folderId != current.note.folderId;
    await _write(
      (note) => note.copyWith(
        folderId: folderId,
        title: input.title,
        body: input.body,
        locked: lock ? true : null,
        updatedAt: DateTime.now(),
      ),
      (_) => _writeService.update(
        id: _noteId,
        folderId: moves ? folderId : null,
        title: input.title,
        body: input.body,
        locked: lock ? true : null,
      ),
      announce: true,
    );
  }

  Future<void> _write(
    NoteReadModel Function(NoteReadModel note) next,
    Future<void> Function(NoteReadModel note) write, {
    bool announce = false,
  }) async {
    final current = state;
    if (current is! EditNoteReady || current.isSubmitting) return;
    emit(EditNoteReady(current.note, isSubmitting: true));
    try {
      await write(current.note);
      emit(EditNoteReady(next(current.note), justSaved: announce));
    } catch (error) {
      emit(EditNoteReady(current.note, submitError: error.toString()));
    }
  }
}
