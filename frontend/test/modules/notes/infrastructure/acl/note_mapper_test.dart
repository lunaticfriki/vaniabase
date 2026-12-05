import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:core/modules/notes/domain/value_objects/note_color.dart';
import 'package:core/modules/notes/domain/value_objects/note_importance.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/notes/application/note/note_read_model.dart';
import 'package:frontend/modules/notes/infrastructure/acl/note_folder_mapper.dart';
import 'package:frontend/modules/notes/infrastructure/acl/note_mapper.dart';

void main() {
  final created = DateTime(2026, 11, 1, 10);
  final updated = DateTime(2026, 12, 1, 10);

  group('NoteMapper', () {
    test('maps every field of a complete document', () {
      final note = NoteMapper.toReadModel('n1', {
        'owner_id': 'u1',
        'folder_id': 'f1',
        'title': 'Shopping list',
        'body': 'Milk',
        'pinned': true,
        'locked': true,
        'color': 'magenta',
        'importance': 'high',
        'position': 3,
        'created_at': Timestamp.fromDate(created),
        'updated_at': Timestamp.fromDate(updated),
      });

      expect(note.id, 'n1');
      expect(note.ownerId, 'u1');
      expect(note.folderId, 'f1');
      expect(note.title, 'Shopping list');
      expect(note.body, 'Milk');
      expect(note.pinned, isTrue);
      expect(note.locked, isTrue);
      expect(note.color, NoteColor.magenta);
      expect(note.importance, NoteImportance.high);
      expect(note.position, 3.0);
      expect(note.createdAt, created);
      expect(note.updatedAt, updated);
    });

    test('defaults optional fields of a hand-made console document', () {
      final note = NoteMapper.toReadModel('n1', {'owner_id': 'u1'});

      expect(note.folderId, '');
      expect(note.title, '');
      expect(note.body, '');
      expect(note.pinned, isFalse);
      expect(note.locked, isFalse);
      expect(note.color, NoteColor.none);
      expect(note.importance, NoteImportance.low);
      expect(note.updatedAt, DateTime.fromMillisecondsSinceEpoch(0));
    });

    test('an unknown color falls back to none', () {
      final note = NoteMapper.toReadModel('n1', {
        'owner_id': 'u1',
        'color': 'beige',
      });

      expect(note.color, NoteColor.none);
    });

    test('an unknown importance falls back to low', () {
      final note = NoteMapper.toReadModel('n1', {
        'owner_id': 'u1',
        'importance': 'urgent',
      });

      expect(note.importance, NoteImportance.low);
    });

    test('a note without a position sits newest-first among its peers', () {
      NoteReadModel at(DateTime createdAt) => NoteMapper.toReadModel('n', {
        'owner_id': 'u1',
        'created_at': Timestamp.fromDate(createdAt),
      });

      expect(at(updated).position, lessThan(at(created).position));
    });

    test('accepts ISO-8601 string dates', () {
      final note = NoteMapper.toReadModel('n1', {
        'owner_id': 'u1',
        'updated_at': '2026-12-01T10:00:00.000',
      });

      expect(note.updatedAt, updated);
    });
  });

  group('NoteFolderMapper', () {
    test('maps name and dates', () {
      final folder = NoteFolderMapper.toReadModel('f1', {
        'owner_id': 'u1',
        'name': 'Recipes',
        'created_at': Timestamp.fromDate(created),
        'updated_at': Timestamp.fromDate(updated),
      });

      expect(folder.id, 'f1');
      expect(folder.name, 'Recipes');
      expect(folder.updatedAt, updated);
    });
  });
}
