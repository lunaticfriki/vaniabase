import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/modules/notes/application/note/note_write_service.dart';
import 'package:frontend/modules/notes/application/note/validate_note_input_util.dart';

sealed class AddNoteState {
  const AddNoteState();
}

class AddNoteIdle extends AddNoteState {
  const AddNoteIdle();
}

class AddNoteInProgress extends AddNoteState {
  const AddNoteInProgress();
}

class AddNoteSuccess extends AddNoteState {
  const AddNoteSuccess(this.noteId);

  final String noteId;
}

class AddNoteFailure extends AddNoteState {
  const AddNoteFailure(this.message);

  final String message;
}

class AddNoteStateService extends Cubit<AddNoteState> {
  AddNoteStateService(this._writeService) : super(const AddNoteIdle());

  final NoteWriteService _writeService;

  Future<void> submit({
    required String folderId,
    required String title,
    required String body,
    bool pinned = false,
  }) async {
    emit(const AddNoteInProgress());
    try {
      final input = validateNoteInputUtil(title: title, body: body);
      final id = await _writeService.create(
        folderId: folderId,
        title: input.title,
        body: input.body,
        pinned: pinned,
      );
      emit(AddNoteSuccess(id));
    } catch (error) {
      emit(AddNoteFailure(error.toString()));
    }
  }
}
