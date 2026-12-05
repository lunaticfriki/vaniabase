import 'package:core/modules/tasks/domain/value_objects/task_name.dart';
import 'package:test/test.dart';

void main() {
  group('TaskName', () {
    test('create accepts a valid value', () {
      expect(TaskName.create('Buy milk').value, 'Buy milk');
    });

    test('create trims surrounding whitespace', () {
      expect(TaskName.create('  Buy milk  ').value, 'Buy milk');
    });

    test('create throws when empty after trim', () {
      expect(() => TaskName.create('   '), throwsA(isA<InvalidTaskNameError>()));
    });

    test('create throws when longer than 200 characters', () {
      expect(
        () => TaskName.create('a' * 201),
        throwsA(isA<InvalidTaskNameError>()),
      );
    });

    test('create accepts exactly 200 characters', () {
      expect(TaskName.create('a' * 200).value, hasLength(200));
    });

    test('empty returns the neutral instance', () {
      expect(TaskName.empty().value, '');
    });

    test('equality is structural', () {
      expect(TaskName.create('Buy milk'), equals(TaskName.create('Buy milk')));
    });
  });
}
