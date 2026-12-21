import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:core/modules/tasks/domain/value_objects/task_importance.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:frontend/modules/tasks/application/backup/tasks_backup_read_service.dart';
import 'package:frontend/modules/tasks/application/task/task_read_model.dart';
import 'package:frontend/modules/tasks/application/task/task_read_service.dart';
import 'package:frontend/modules/tasks/application/task/task_write_service.dart';
import 'package:frontend/modules/tasks/infrastructure/acl/task_mapper.dart';

class FirestoreTaskRepository
    implements TaskReadService, TaskWriteService, TasksBackupReadService {
  FirestoreTaskRepository(this._firestore, this._firebaseAuth);

  final FirebaseFirestore _firestore;
  final FirebaseAuth _firebaseAuth;

  String get _uid {
    final uid = _firebaseAuth.currentUser?.uid;
    if (uid == null) throw StateError('no authenticated user');
    return uid;
  }

  CollectionReference<Map<String, dynamic>> get _tasks =>
      _firestore.collection('tasks');

  @override
  Stream<List<TaskReadModel>> watchAll() {
    return _tasks
        .where('owner_id', isEqualTo: _uid)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => TaskMapper.toReadModel(doc.id, _dataOf(doc)))
              .toList(),
        );
  }

  @override
  Future<List<TaskReadModel>> fetchAllTasks() async {
    final snapshot = await _tasks.where('owner_id', isEqualTo: _uid).get();
    return snapshot.docs
        .map((doc) => TaskMapper.toReadModel(doc.id, _dataOf(doc)))
        .toList();
  }

  @override
  Future<TaskReadModel> getById({required String id}) async {
    final doc = await _tasks.doc(id).get();
    if (!doc.exists) throw StateError('task "$id" not found');
    return TaskMapper.toReadModel(doc.id, _dataOf(doc));
  }

  @override
  Future<String> create({
    required String name,
    TaskImportance importance = TaskImportance.low,
  }) async {
    final doc = _tasks.doc();
    await doc.set({
      'owner_id': _uid,
      'name': name,
      'importance': importance.name,
      'completed': false,
      'created_at': FieldValue.serverTimestamp(),
      'updated_at': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  @override
  Future<void> update({
    required String id,
    String? name,
    bool? completed,
    TaskImportance? importance,
  }) async {
    await _tasks.doc(id).update({
      'name': ?name,
      'completed': ?completed,
      'importance': ?importance?.name,
      'updated_at': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> delete({required String id}) async {
    await _tasks.doc(id).delete();
  }

  static Map<String, dynamic> _dataOf(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data()!;
    if (!doc.metadata.hasPendingWrites) return data;
    final now = Timestamp.now();
    return {
      ...data,
      'created_at': data['created_at'] ?? now,
      'updated_at': data['updated_at'] ?? now,
    };
  }
}
