import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:frontend/modules/notes/application/folder/note_folder_read_model.dart';
import 'package:frontend/modules/notes/application/folder/note_folder_read_service.dart';
import 'package:frontend/modules/notes/application/note/note_read_model.dart';
import 'package:frontend/modules/notes/application/note/note_read_service.dart';
import 'package:frontend/modules/notes/infrastructure/acl/note_folder_mapper.dart';
import 'package:frontend/modules/notes/infrastructure/acl/note_mapper.dart';

class FirestoreNoteRepository
    implements NoteReadService, NoteFolderReadService {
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
  Stream<List<NoteReadModel>> watchAll({String? folderId, int? limit}) {
    Query<Map<String, dynamic>> query = _notes.where(
      'owner_id',
      isEqualTo: _uid,
    );
    if (folderId != null) {
      query = query.where('folder_id', isEqualTo: folderId);
    }
    query = query.orderBy('updated_at', descending: true);
    if (limit != null) query = query.limit(limit);
    return query.snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => NoteMapper.toReadModel(doc.id, doc.data()))
          .toList(),
    );
  }

  @override
  Future<NoteReadModel> getById({required String id}) async {
    final doc = await _notes.doc(id).get();
    final data = doc.data();
    if (data == null) throw StateError('note "$id" not found');
    return NoteMapper.toReadModel(doc.id, data);
  }

  /// Sorted client-side: a user has few folders, and this avoids a
  /// composite index on (owner_id, name).
  @override
  Stream<List<NoteFolderReadModel>> watchFolders() {
    return _folders
        .where('owner_id', isEqualTo: _uid)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs
                  .map(
                    (doc) => NoteFolderMapper.toReadModel(doc.id, doc.data()),
                  )
                  .toList()
                ..sort(
                  (a, b) =>
                      a.name.toLowerCase().compareTo(b.name.toLowerCase()),
                ),
        );
  }
}
