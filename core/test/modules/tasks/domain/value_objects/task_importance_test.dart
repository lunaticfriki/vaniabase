import 'package:core/modules/tasks/domain/value_objects/task_importance.dart';
import 'package:test/test.dart';

void main() {
  group('TaskImportance', () {
    test('parse returns the importance with that name', () {
      expect(TaskImportance.parse('low'), TaskImportance.low);
      expect(TaskImportance.parse('mid'), TaskImportance.mid);
      expect(TaskImportance.parse('high'), TaskImportance.high);
    });

    test('parse throws on an unknown name', () {
      expect(
        () => TaskImportance.parse('urgent'),
        throwsA(isA<InvalidTaskImportanceError>()),
      );
    });
  });
}
