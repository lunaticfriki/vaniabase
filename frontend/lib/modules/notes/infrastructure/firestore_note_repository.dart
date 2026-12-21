import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:core/modules/notes/domain/entities/note.dart';
import 'package:core/modules/notes/domain/value_objects/note_color.dart';
import 'package:core/modules/notes/domain/value_objects/note_importance.dart';
import 'package:core/shared/value_objects/timestamp.dart' as domain;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:frontend/modules/notes/application/backup/notes_backup_read_service.dart';
import 'package:frontend/modules/notes/application/folder/note_folder_read_model.dart';
import 'package:frontend/modules/notes/application/folder/note_folder_read_service.dart';
import 'package:frontend/modules/notes/application/folder/note_folder_write_service.dart';
import 'package:frontend/modules/notes/application/folder/note_move_target.dart';
import 'package:frontend/modules/notes/application/note/note_read_model.dart';
import 'package:frontend/modules/notes/application/note/note_read_service.dart';
import 'package:frontend/modules/notes/application/note/note_write_service.dart';
import 'package:frontend/modules/notes/infrastructure/acl/note_folder_mapper.dart';
import 'package:frontend/modules/notes/infrastructure/acl/note_mapper.dart';

class FirestoreNoteRepository
    implements
        NoteReadService,
        NoteWriteService,
        NoteFolderReadService,
        NoteFolderWriteService,
        NotesBackupReadService {
  FirestoreNoteRepository(this._firestore, this._firebaseAuth);

  final FirebaseFirestore _firestore;
  final FirebaseAuth _firebaseAuth;

  String get _uid {
    final uid = _firebaseAuth.currentUser?.uid;
    if (uid == null) throw StateError('no authenticated user');
    return uid;
  }

  CollectionReference<Map<String, dynamic>> get _notes =>
      _firestore.collection('notes');

  CollectionReference<Map<String, dynamic>> get _folders =>
      _firestore.collection('note_folders');

  @override
  Stream<List<NoteReadModel>> watchAll({
    String? folderId,
    bool? pinned,
    int? limit,
  }) {
    Query<Map<String, dynamic>> query = _notes.where(
      'owner_id',
      isEqualTo: _uid,
    );
    if (folderId != null) {
      query = query.where('folder_id', isEqualTo: folderId);
    }
    if (pinned != null) {
      query = query.where('pinned', isEqualTo: pinned);
    }
    query = query.orderBy('updated_at', descending: true);
    if (limit != null) query = query.limit(limit);
    return query.snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => NoteMapper.toReadModel(doc.id, _dataOf(doc)))
          .toList(),
    );
  }

  @override
  Future<List<NoteReadModel>> fetchAllNotes() async {
    final snapshot = await _notes.where('owner_id', isEqualTo: _uid).get();
    return snapshot.docs
        .map((doc) => NoteMapper.toReadModel(doc.id, _dataOf(doc)))
        .toList();
  }

  @override
  Future<List<NoteFolderReadModel>> fetchAllFolders() async {
    final snapshot = await _folders.where('owner_id', isEqualTo: _uid).get();
    return snapshot.docs
        .map((doc) => NoteFolderMapper.toReadModel(doc.id, _dataOf(doc)))
        .toList();
  }

  @override
  Future<NoteReadModel> getById({required String id}) async {
    final doc = await _notes.doc(id).get();
    if (!doc.exists) throw StateError('note "$id" not found');
    return NoteMapper.toReadModel(doc.id, _dataOf(doc));
  }

  @override
  Stream<List<NoteFolderReadModel>> watchFolders() {
    return _folders
        .where('owner_id', isEqualTo: _uid)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs
                  .map(
                    (doc) => NoteFolderMapper.toReadModel(doc.id, _dataOf(doc)),
                  )
                  .toList()
                ..sort(
                  (a, b) =>
                      a.name.toLowerCase().compareTo(b.name.toLowerCase()),
                ),
        );
  }

  @override
  Future<String> create({
    required String folderId,
    required String title,
    required String body,
    bool pinned = false,
    NoteColor color = NoteColor.none,
    NoteImportance importance = NoteImportance.low,
  }) async {
    final doc = _notes.doc();
    await doc.set({
      'owner_id': _uid,
      'folder_id': folderId,
      'title': title,
      'body': body,
      'pinned': pinned,
      'locked': false,
      'color': color.name,
      'importance': importance.name,
      'position': _topPosition(),
      'created_at': FieldValue.serverTimestamp(),
      'updated_at': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  @override
  Future<void> update({
    required String id,
    String? folderId,
    String? title,
    String? body,
    bool? pinned,
    bool? locked,
    NoteColor? color,
    NoteImportance? importance,
  }) async {
    await _notes.doc(id).update({
      'folder_id': ?folderId,
      'title': ?title,
      'body': ?body,
      'pinned': ?pinned,
      'locked': ?locked,
      'color': ?color?.name,
      'importance': ?importance?.name,
      if (folderId != null) 'position': _topPosition(),
      'updated_at': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> reorder({required Map<String, double> positions}) async {
    await _commitInChunks([
      for (final MapEntry(key: id, value: position) in positions.entries)
        (batch) => batch.update(_notes.doc(id), {'position': position}),
    ]);
  }

  static double _topPosition() => Note.topPositionFor(domain.Timestamp.now());

  @override
  Future<void> delete({required String id}) async {
    await _notes.doc(id).delete();
  }

  @override
  Future<String> createFolder({required String name}) async {
    final doc = _folders.doc();
    await doc.set({
      'owner_id': _uid,
      'name': name,
      'created_at': FieldValue.serverTimestamp(),
      'updated_at': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  @override
  Future<void> renameFolder({required String id, required String name}) async {
    await _folders.doc(id).update({
      'name': name,
      'updated_at': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> deleteFolder({
    required String id,
    required Map<String, NoteMoveTarget> moves,
  }) async {
    final uid = _uid;
    final notes = await _notes
        .where('owner_id', isEqualTo: uid)
        .where('folder_id', isEqualTo: id)
        .get();

    final keepOps = <void Function(WriteBatch)>[];
    final newFolderIds = <String, String>{};
    String targetFolderId(NoteMoveTarget target) => switch (target) {
      ExistingFolderTarget(:final folderId) => folderId,
      NewFolderTarget(:final name) => newFolderIds.putIfAbsent(name, () {
        final folder = _folders.doc();
        keepOps.add(
          (batch) => batch.set(folder, {
            'owner_id': uid,
            'name': name,
            'created_at': FieldValue.serverTimestamp(),
            'updated_at': FieldValue.serverTimestamp(),
          }),
        );
        return folder.id;
      }),
    };

    final deleteOps = <void Function(WriteBatch)>[];
    for (final note in notes.docs) {
      final target = moves[note.id];
      if (target == null) {
        deleteOps.add((batch) => batch.delete(note.reference));
        continue;
      }
      final folderId = targetFolderId(target);
      keepOps.add(
        (batch) => batch.update(note.reference, {
          'folder_id': folderId,
          'position': _topPosition(),
          'updated_at': FieldValue.serverTimestamp(),
        }),
      );
    }
    deleteOps.add((batch) => batch.delete(_folders.doc(id)));

    await _commitInChunks(keepOps);
    await _commitInChunks(deleteOps);
  }

  Future<void> _commitInChunks(List<void Function(WriteBatch)> ops) async {
    const chunkSize = 450;
    for (var start = 0; start < ops.length; start += chunkSize) {
      final batch = _firestore.batch();
      for (final op in ops.skip(start).take(chunkSize)) {
        op(batch);
      }
      await batch.commit();
    }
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
