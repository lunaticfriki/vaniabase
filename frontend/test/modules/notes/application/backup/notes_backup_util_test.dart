import 'dart:convert';

import 'package:core/modules/notes/domain/value_objects/note_color.dart';
import 'package:core/modules/notes/domain/value_objects/note_importance.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/notes/application/backup/notes_backup_read_service.dart';
import 'package:frontend/modules/notes/application/backup/notes_backup_util.dart';
import 'package:frontend/modules/notes/application/folder/note_folder_read_model.dart';
import 'package:frontend/modules/notes/application/note/note_read_model.dart';

final _created = DateTime.utc(2026, 1, 1);

NoteFolderReadModel _folder({String id = 'f1', DateTime? createdAt}) =>
    NoteFolderReadModel(
      id: id,
      ownerId: 'owner',
      name: 'Ideas',
      createdAt: createdAt ?? _created,
      updatedAt: createdAt ?? _created,
    );

NoteReadModel _note({String id = 'n1', DateTime? createdAt}) => NoteReadModel(
  id: id,
  ownerId: 'owner',
  folderId: 'f1',
  title: 'Shopping',
  body: '**milk**',
  pinned: true,
  locked: true,
  color: NoteColor.teal,
  importance: NoteImportance.high,
  position: 2.5,
  createdAt: createdAt ?? _created,
  updatedAt: _created,
);

class _FakeReadService implements NotesBackupReadService {
  _FakeReadService({required this.folders, required this.notes});

  final List<NoteFolderReadModel> folders;
  final List<NoteReadModel> notes;

  @override
  Future<List<NoteFolderReadModel>> fetchAllFolders() async => folders;

  @override
  Future<List<NoteReadModel>> fetchAllNotes() async => notes;
}

Map<String, dynamic> _decode(List<int> bytes) =>
    jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;

void main() {
  final exportedAt = DateTime.utc(2026, 12, 21);

  test('serialises folders and every note field', () {
    final file = buildNotesBackup(
      folders: [_folder()],
      notes: [_note()],
      exportedAt: exportedAt,
    );

    final json = _decode(file.bytes);
    expect(json['module'], 'notes');
    expect(json['folders'], [
      {
        'id': 'f1',
        'name': 'Ideas',
        'createdAt': '2026-01-01T00:00:00.000Z',
        'updatedAt': '2026-01-01T00:00:00.000Z',
      },
    ]);
    expect(json['notes'], [
      {
        'id': 'n1',
        'folderId': 'f1',
        'title': 'Shopping',
        'body': '**milk**',
        'pinned': true,
        'locked': true,
        'color': 'teal',
        'importance': 'high',
        'position': 2.5,
        'createdAt': '2026-01-01T00:00:00.000Z',
        'updatedAt': '2026-01-01T00:00:00.000Z',
      },
    ]);
    expect(json['counts'], {'folders': 1, 'notes': 1});
    expect(file.fileName, 'vaniabase-notes-2026-12-21.json');
  });

  test('loads folders and notes from the read service, oldest first', () async {
    final file = await loadNotesBackup(
      _FakeReadService(
        folders: [_folder()],
        notes: [
          _note(id: 'new', createdAt: DateTime.utc(2026, 5)),
          _note(id: 'old', createdAt: DateTime.utc(2025, 5)),
        ],
      ),
      now: exportedAt,
    );

    final ids = (_decode(file.bytes)['notes'] as List).map((n) => n['id']);
    expect(ids, ['old', 'new']);
    expect(file.recordCount, 3);
  });
}
