import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:core/modules/tasks/domain/value_objects/task_importance.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/tasks/infrastructure/acl/task_mapper.dart';

void main() {
  final created = DateTime(2026, 11, 1, 10);
  final updated = DateTime(2026, 12, 1, 10);

  group('TaskMapper', () {
    test('maps every field of a complete document', () {
      final task = TaskMapper.toReadModel('t1', {
        'owner_id': 'u1',
        'name': 'Buy milk',
        'completed': true,
        'importance': 'high',
        'created_at': Timestamp.fromDate(created),
        'updated_at': Timestamp.fromDate(updated),
      });

      expect(task.id, 't1');
      expect(task.ownerId, 'u1');
      expect(task.name, 'Buy milk');
      expect(task.completed, isTrue);
      expect(task.importance, TaskImportance.high);
      expect(task.createdAt, created);
      expect(task.updatedAt, updated);
    });

    test('falls back to defaults for missing or unknown fields', () {
      final task = TaskMapper.toReadModel('t1', {'importance': 'urgent'});

      expect(task.ownerId, '');
      expect(task.name, '');
      expect(task.completed, isFalse);
      expect(task.importance, TaskImportance.low);
      expect(task.createdAt, DateTime.fromMillisecondsSinceEpoch(0));
    });
  });
}
