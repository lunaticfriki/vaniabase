import 'package:frontend/modules/notes/application/backup/notes_backup_read_service.dart';
import 'package:frontend/modules/notes/application/folder/note_folder_read_model.dart';
import 'package:frontend/modules/notes/application/note/note_read_model.dart';
import 'package:frontend/shared/backup/backup_file.dart';
import 'package:frontend/shared/backup/backup_file_util.dart';

Map<String, Object?> noteFolderBackupEntry(NoteFolderReadModel folder) => {
  'id': folder.id,
  'name': folder.name,
  'createdAt': backupTimestamp(folder.createdAt),
  'updatedAt': backupTimestamp(folder.updatedAt),
};

Map<String, Object?> noteBackupEntry(NoteReadModel note) => {
  'id': note.id,
  'folderId': note.folderId,
  'title': note.title,
  'body': note.body,
  'pinned': note.pinned,
  'locked': note.locked,
  'color': note.color.name,
  'importance': note.importance.name,
  'position': note.position,
  'createdAt': backupTimestamp(note.createdAt),
  'updatedAt': backupTimestamp(note.updatedAt),
};

BackupFile buildNotesBackup({
  required List<NoteFolderReadModel> folders,
  required List<NoteReadModel> notes,
  required DateTime exportedAt,
}) {
  final sortedFolders = [...folders]
    ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  final sortedNotes = [...notes]
    ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  return buildBackupFile(
    module: 'notes',
    fileSlug: 'notes',
    collections: {
      'folders': sortedFolders.map(noteFolderBackupEntry).toList(),
      'notes': sortedNotes.map(noteBackupEntry).toList(),
    },
    exportedAt: exportedAt,
  );
}

Future<BackupFile> loadNotesBackup(
  NotesBackupReadService readService, {
  DateTime? now,
}) async {
  final (folders, notes) = await (
    readService.fetchAllFolders(),
    readService.fetchAllNotes(),
  ).wait;
  return buildNotesBackup(
    folders: folders,
    notes: notes,
    exportedAt: now ?? DateTime.now(),
  );
}
