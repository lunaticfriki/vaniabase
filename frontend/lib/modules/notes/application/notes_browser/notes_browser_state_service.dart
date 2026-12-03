import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/modules/notes/application/folder/note_folder_read_model.dart';
import 'package:frontend/modules/notes/application/folder/note_folder_read_service.dart';
import 'package:frontend/modules/notes/application/note/note_read_model.dart';
import 'package:frontend/modules/notes/application/note/note_read_service.dart';
import 'package:frontend/modules/notes/application/note/note_write_service.dart';

sealed class NotesBrowserState {
  const NotesBrowserState();
}

class NotesBrowserLoading extends NotesBrowserState {
  const NotesBrowserLoading();
}

class NotesBrowserLoaded extends NotesBrowserState {
  const NotesBrowserLoaded({
    required this.folders,
    required this.selectedFolderId,
    required this.notes,
    required this.notesLoading,
  });

  final List<NoteFolderReadModel> folders;

  /// Null only when the user has no folders yet.
  final String? selectedFolderId;

  /// Notes of the selected folder: pinned first, then most recently updated.
  final List<NoteReadModel> notes;
  final bool notesLoading;

  NoteFolderReadModel? get selectedFolder {
    for (final folder in folders) {
      if (folder.id == selectedFolderId) return folder;
    }
    return null;
  }
}

class NotesBrowserError extends NotesBrowserState {
  const NotesBrowserError(this.message);

  final String message;
}

class NotesBrowserStateService extends Cubit<NotesBrowserState> {
  NotesBrowserStateService(
    this._folderReadService,
    this._noteReadService,
    this._noteWriteService, {
    String? initialFolderId,
  }) : _selectedFolderId = initialFolderId,
       super(const NotesBrowserLoading()) {
    _foldersSubscription = _folderReadService.watchFolders().listen(
      _onFolders,
      onError: _onError,
    );
  }

  final NoteFolderReadService _folderReadService;
  final NoteReadService _noteReadService;
  final NoteWriteService _noteWriteService;
  late final StreamSubscription<List<NoteFolderReadModel>> _foldersSubscription;
  StreamSubscription<List<NoteReadModel>>? _notesSubscription;

  List<NoteFolderReadModel> _folders = const [];
  String? _selectedFolderId;
  String? _watchedFolderId;
  String? _pendingNoteId;
  List<NoteReadModel> _notes = const [];
  bool _notesLoading = true;

  void selectFolder(String folderId) {
    _pendingNoteId = null;
    if (folderId == _selectedFolderId) return;
    _selectedFolderId = folderId;
    _watchSelectedFolder();
  }

  /// Selects the folder of the note being viewed, so the folder list stays
  /// in sync with the open note. Failures are left to the note page itself.
  Future<void> showNote(String noteId) async {
    _pendingNoteId = noteId;
    try {
      final note = await _noteReadService.getById(id: noteId);
      if (isClosed || _pendingNoteId != noteId) return;
      _pendingNoteId = null;
      if (note.folderId == _selectedFolderId) return;
      _selectedFolderId = note.folderId;
      if (_folders.isNotEmpty) _watchSelectedFolder();
    } catch (_) {
      // The note page shows its own error.
    }
  }

  /// The watched list re-emits on its own (Firestore applies the write
  /// locally first), re-sorting pinned notes to the top. Throws when the
  /// write fails, for the page to report.
  Future<void> togglePinned(NoteReadModel note) =>
      _noteWriteService.update(id: note.id, pinned: !note.pinned);

  void _onFolders(List<NoteFolderReadModel> folders) {
    _folders = folders;
    final stillExists = folders.any((f) => f.id == _selectedFolderId);
    if (!stillExists) {
      _selectedFolderId = folders.isEmpty ? null : folders.first.id;
    }
    _watchSelectedFolder();
  }

  void _watchSelectedFolder() {
    final folderId = _selectedFolderId;
    if (folderId == _watchedFolderId && _notesSubscription != null) {
      _emitLoaded();
      return;
    }
    _notesSubscription?.cancel();
    _notesSubscription = null;
    _watchedFolderId = folderId;
    _notes = const [];
    if (folderId == null) {
      _notesLoading = false;
      _emitLoaded();
      return;
    }
    _notesLoading = true;
    _emitLoaded();
    _notesSubscription = _noteReadService.watchAll(folderId: folderId).listen((
      notes,
    ) {
      _notes = _pinnedFirst(notes);
      _notesLoading = false;
      _emitLoaded();
    }, onError: _onError);
  }

  void _emitLoaded() {
    emit(
      NotesBrowserLoaded(
        folders: _folders,
        selectedFolderId: _selectedFolderId,
        notes: _notes,
        notesLoading: _notesLoading,
      ),
    );
  }

  void _onError(Object error) => emit(NotesBrowserError(error.toString()));

  /// Stable: keeps the read service's recency order within each group.
  static List<NoteReadModel> _pinnedFirst(List<NoteReadModel> notes) => [
    ...notes.where((n) => n.pinned),
    ...notes.where((n) => !n.pinned),
  ];

  @override
  Future<void> close() {
    _foldersSubscription.cancel();
    _notesSubscription?.cancel();
    return super.close();
  }
}
