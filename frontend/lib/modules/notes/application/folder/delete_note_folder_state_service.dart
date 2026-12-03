import 'dart:async';

import 'package:core/modules/notes/domain/value_objects/folder_name.dart';
import 'package:core/shared/errors/domain_error.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/modules/notes/application/folder/note_folder_write_service.dart';
import 'package:frontend/modules/notes/application/folder/note_move_target.dart';
import 'package:frontend/modules/notes/application/note/note_read_model.dart';
import 'package:frontend/modules/notes/application/note/note_read_service.dart';

sealed class DeleteNoteFolderState {
  const DeleteNoteFolderState();
}

class DeleteNoteFolderLoading extends DeleteNoteFolderState {
  const DeleteNoteFolderLoading();
}

class DeleteNoteFolderLoadFailure extends DeleteNoteFolderState {
  const DeleteNoteFolderLoadFailure(this.message);

  final String message;
}

class DeleteNoteFolderReady extends DeleteNoteFolderState {
  const DeleteNoteFolderReady({
    required this.notes,
    this.selectedIds = const {},
    this.moves = const {},
    this.isDeleting = false,
    this.error,
  });

  /// Notes currently in the folder.
  final List<NoteReadModel> notes;
  final Set<String> selectedIds;

  /// Note id → where it goes. Notes not in here are deleted.
  final Map<String, NoteMoveTarget> moves;
  final bool isDeleting;
  final String? error;

  int get movedCount => notes.where((n) => moves.containsKey(n.id)).length;

  int get deletedCount => notes.length - movedCount;

  bool get allSelected =>
      notes.isNotEmpty && notes.every((n) => selectedIds.contains(n.id));

  DeleteNoteFolderReady copyWith({
    List<NoteReadModel>? notes,
    Set<String>? selectedIds,
    Map<String, NoteMoveTarget>? moves,
    bool? isDeleting,
    String? error,
  }) {
    return DeleteNoteFolderReady(
      notes: notes ?? this.notes,
      selectedIds: selectedIds ?? this.selectedIds,
      moves: moves ?? this.moves,
      isDeleting: isDeleting ?? this.isDeleting,
      error: error,
    );
  }
}

class DeleteNoteFolderDeleted extends DeleteNoteFolderState {
  const DeleteNoteFolderDeleted();
}

/// Plans and runs the deletion of a folder: which of its notes move where
/// (existing or new folders), and which are deleted along with it.
class DeleteNoteFolderStateService extends Cubit<DeleteNoteFolderState> {
  DeleteNoteFolderStateService(
    this._noteReadService,
    this._writeService,
    this.folderId,
  ) : super(const DeleteNoteFolderLoading()) {
    _subscription = _noteReadService
        .watchAll(folderId: folderId)
        .listen(_onNotes, onError: _onError);
  }

  final NoteReadService _noteReadService;
  final NoteFolderWriteService _writeService;
  final String folderId;
  late final StreamSubscription<List<NoteReadModel>> _subscription;

  void _onNotes(List<NoteReadModel> notes) {
    final current = state;
    if (current is DeleteNoteFolderDeleted) return;
    if (current is! DeleteNoteFolderReady) {
      emit(DeleteNoteFolderReady(notes: notes));
      return;
    }
    // Forget choices for notes that left the folder in the meantime.
    final ids = {for (final n in notes) n.id};
    emit(
      current.copyWith(
        notes: notes,
        selectedIds: current.selectedIds.where(ids.contains).toSet(),
        moves: {
          for (final e in current.moves.entries)
            if (ids.contains(e.key)) e.key: e.value,
        },
        error: current.error,
      ),
    );
  }

  void _onError(Object error) {
    if (state is DeleteNoteFolderReady) return;
    emit(DeleteNoteFolderLoadFailure(error.toString()));
  }

  DeleteNoteFolderReady? get _editable {
    final current = state;
    if (current is! DeleteNoteFolderReady || current.isDeleting) return null;
    return current;
  }

  void toggleSelected(String noteId) {
    final current = _editable;
    if (current == null) return;
    final selected = {...current.selectedIds};
    if (!selected.remove(noteId)) selected.add(noteId);
    emit(current.copyWith(selectedIds: selected));
  }

  /// Selects every note, or clears the selection when all are selected.
  void toggleSelectAll() {
    final current = _editable;
    if (current == null) return;
    emit(
      current.copyWith(
        selectedIds: current.allSelected
            ? const {}
            : {for (final n in current.notes) n.id},
      ),
    );
  }

  void moveSelectedToFolder(String targetFolderId) {
    if (targetFolderId == folderId) return;
    _assignSelected(ExistingFolderTarget(targetFolderId));
  }

  /// Returns an error message when [name] isn't a valid folder name, and
  /// leaves everything as it was.
  String? moveSelectedToNewFolder(String name) {
    final String validName;
    try {
      validName = FolderName.create(name).value;
    } on DomainError catch (error) {
      return error.message;
    }
    _assignSelected(NewFolderTarget(validName));
    return null;
  }

  /// Selected notes go back to being deleted with the folder.
  void dontMoveSelected() => _assignSelected(null);

  void _assignSelected(NoteMoveTarget? target) {
    final current = _editable;
    if (current == null || current.selectedIds.isEmpty) return;
    final moves = {...current.moves};
    for (final id in current.selectedIds) {
      if (target == null) {
        moves.remove(id);
      } else {
        moves[id] = target;
      }
    }
    emit(current.copyWith(moves: moves, selectedIds: const {}));
  }

  Future<void> delete() async {
    final current = _editable;
    if (current == null) return;
    emit(current.copyWith(isDeleting: true));
    try {
      await _writeService.deleteFolder(id: folderId, moves: current.moves);
      emit(const DeleteNoteFolderDeleted());
    } catch (error) {
      final latest = state;
      emit(
        (latest is DeleteNoteFolderReady ? latest : current).copyWith(
          isDeleting: false,
          error: error.toString(),
        ),
      );
    }
  }

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}
