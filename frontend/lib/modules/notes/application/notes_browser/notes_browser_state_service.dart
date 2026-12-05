import 'dart:async';

import 'package:core/modules/notes/domain/value_objects/note_importance.dart';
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

  final String? selectedFolderId;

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

  Future<void> showNote(String noteId) async {
    _pendingNoteId = noteId;
    try {
      final note = await _noteReadService.getById(id: noteId);
      if (isClosed || _pendingNoteId != noteId) return;
      _pendingNoteId = null;
      if (note.folderId == _selectedFolderId) return;
      _selectedFolderId = note.folderId;
      if (_folders.isNotEmpty) _watchSelectedFolder();
    } catch (_) {}
  }

  Future<void> togglePinned(NoteReadModel note) =>
      _noteWriteService.update(id: note.id, pinned: !note.pinned);

  Future<void> changeImportance(
    NoteReadModel note,
    NoteImportance importance,
  ) => _noteWriteService.update(id: note.id, importance: importance);

  Future<void> reorder(int oldIndex, int newIndex) async {
    if (oldIndex == newIndex) return;
    if (oldIndex < 0 || oldIndex >= _notes.length) return;
    final reordered = [..._notes];
    final moved = reordered.removeAt(oldIndex);
    reordered.insert(newIndex.clamp(0, reordered.length), moved);
    final positions = _positionsAfterMove(reordered, reordered.indexOf(moved));
    _notes = [
      for (final note in reordered)
        positions.containsKey(note.id)
            ? note.copyWith(position: positions[note.id])
            : note,
    ];
    _emitLoaded();
    await _noteWriteService.reorder(positions: positions);
  }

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
      _notes = _byPosition(notes);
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

  static List<NoteReadModel> _byPosition(List<NoteReadModel> notes) =>
      [...notes]..sort((a, b) => a.position.compareTo(b.position));

  static Map<String, double> _positionsAfterMove(
    List<NoteReadModel> notes,
    int index,
  ) {
    final before = index > 0 ? notes[index - 1].position : null;
    final after = index < notes.length - 1 ? notes[index + 1].position : null;
    final double position;
    if (before == null && after == null) {
      position = notes[index].position;
    } else if (before == null) {
      position = after! - 1;
    } else if (after == null) {
      position = before + 1;
    } else {
      position = before + (after - before) / 2;
    }
    final fits =
        (before == null || position > before) &&
        (after == null || position < after);
    if (fits) return {notes[index].id: position};
    return {for (var i = 0; i < notes.length; i++) notes[i].id: i.toDouble()};
  }

  @override
  Future<void> close() {
    _foldersSubscription.cancel();
    _notesSubscription?.cancel();
    return super.close();
  }
}
