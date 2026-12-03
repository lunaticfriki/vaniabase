import 'package:core/modules/notes/domain/value_objects/folder_name.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/modules/notes/application/folder/note_folder_write_service.dart';

sealed class NoteFolderFormState {
  const NoteFolderFormState();
}

class NoteFolderFormIdle extends NoteFolderFormState {
  const NoteFolderFormIdle();
}

class NoteFolderFormInProgress extends NoteFolderFormState {
  const NoteFolderFormInProgress();
}

class NoteFolderFormSuccess extends NoteFolderFormState {
  const NoteFolderFormSuccess(this.folderId);

  final String folderId;
}

class NoteFolderFormFailure extends NoteFolderFormState {
  const NoteFolderFormFailure(this.message);

  final String message;
}

/// Creates a folder, or renames [folderId] when it's given.
class NoteFolderFormStateService extends Cubit<NoteFolderFormState> {
  NoteFolderFormStateService(this._writeService, {this.folderId})
    : super(const NoteFolderFormIdle());

  final NoteFolderWriteService _writeService;
  final String? folderId;

  Future<void> submit(String name) async {
    if (state is NoteFolderFormInProgress) return;
    emit(const NoteFolderFormInProgress());
    try {
      final validName = FolderName.create(name).value;
      final folderId = this.folderId;
      if (folderId == null) {
        emit(
          NoteFolderFormSuccess(
            await _writeService.createFolder(name: validName),
          ),
        );
      } else {
        await _writeService.renameFolder(id: folderId, name: validName);
        emit(NoteFolderFormSuccess(folderId));
      }
    } catch (error) {
      emit(NoteFolderFormFailure(error.toString()));
    }
  }
}
