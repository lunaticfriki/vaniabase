import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/composition_root.dart';
import 'package:frontend/modules/notes/application/folder/note_folder_read_service.dart';
import 'package:frontend/modules/notes/application/note/note_read_service.dart';
import 'package:frontend/modules/notes/application/notes_browser/notes_browser_state_service.dart';
import 'package:frontend/modules/notes/presentation/notes_browser/notes_browser_view.dart';
import 'package:frontend/modules/notes/presentation/notes_shell/note_folder_sidebar_view.dart';
import 'package:go_router/go_router.dart';

/// Layout shared by every notes route (`/notes`, `/notes/:id`).
///
/// Owns the [NotesBrowserStateService] for all of them, and on wide screens
/// keeps the folder sidebar on screen while [child] (the folder's notes, or
/// an open note) changes next to it.
class NotesShellContainer extends StatefulWidget {
  const NotesShellContainer({
    required this.child,
    this.folderId,
    this.noteId,
    super.key,
  });

  final Widget child;

  /// `?folder=` of `/notes`.
  final String? folderId;

  /// `:id` of `/notes/:id`.
  final String? noteId;

  @override
  State<NotesShellContainer> createState() => _NotesShellContainerState();
}

class _NotesShellContainerState extends State<NotesShellContainer> {
  late final NotesBrowserStateService _stateService;

  @override
  void initState() {
    super.initState();
    _stateService = NotesBrowserStateService(
      getIt<NoteFolderReadService>(),
      getIt<NoteReadService>(),
      initialFolderId: widget.folderId,
    );
    final noteId = widget.noteId;
    if (noteId != null) _stateService.showNote(noteId);
  }

  @override
  void didUpdateWidget(NotesShellContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    final folderId = widget.folderId;
    final noteId = widget.noteId;
    if (noteId != null && noteId != oldWidget.noteId) {
      _stateService.showNote(noteId);
    } else if (folderId != null && folderId != oldWidget.folderId) {
      _stateService.selectFolder(folderId);
    }
  }

  @override
  void dispose() {
    _stateService.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _stateService,
      child: Builder(
        builder: (context) {
          if (!isNotesWideLayout(context)) return widget.child;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: noteFolderSidebarWidth,
                child: BlocBuilder<NotesBrowserStateService, NotesBrowserState>(
                  builder: (context, state) => switch (state) {
                    NotesBrowserLoaded(:final folders)
                        when folders.isNotEmpty =>
                      NoteFolderSidebarView(
                        folders: folders,
                        selectedFolderId: state.selectedFolderId,
                        onFolderSelected: (id) =>
                            context.go('/notes?folder=$id'),
                      ),
                    _ => const SizedBox.shrink(),
                  },
                ),
              ),
              const VerticalDivider(width: 1),
              Expanded(child: widget.child),
            ],
          );
        },
      ),
    );
  }
}
