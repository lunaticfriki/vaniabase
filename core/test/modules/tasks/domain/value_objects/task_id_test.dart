import 'package:core/modules/tasks/domain/value_objects/task_id.dart';
import 'package:test/test.dart';

void main() {
  group('TaskId', () {
    test('generate produces a valid v4 UUID', () {
      expect(
        TaskId.generate().value,
        matches(
          RegExp(
            r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
          ),
        ),
      );
    });

    test('generate produces a different id on each call', () {
      expect(TaskId.generate(), isNot(equals(TaskId.generate())));
    });

    test('create accepts a valid v4 UUID string', () {
      const value = '3fa85f64-5717-4562-b3fc-2c963f66afa6';

      expect(TaskId.create(value).value, value);
    });

    test('create throws when the string is not a valid UUID', () {
      expect(
        () => TaskId.create('not-a-uuid'),
        throwsA(isA<InvalidTaskIdError>()),
      );
    });

    test('empty returns the nil UUID sentinel', () {
      expect(TaskId.empty().value, '00000000-0000-0000-0000-000000000000');
    });

    test('equality is structural', () {
      const value = '3fa85f64-5717-4562-b3fc-2c963f66afa6';

      expect(TaskId.create(value), equals(TaskId.create(value)));
    });
  });
}
