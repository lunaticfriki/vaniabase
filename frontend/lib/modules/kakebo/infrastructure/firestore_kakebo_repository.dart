import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:core/modules/kakebo/domain/value_objects/account_color.dart';
import 'package:core/modules/kakebo/domain/value_objects/category_kind.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:frontend/modules/kakebo/application/account/bank_account_read_model.dart';
import 'package:frontend/modules/kakebo/application/account/bank_account_read_service.dart';
import 'package:frontend/modules/kakebo/application/account/bank_account_write_service.dart';
import 'package:frontend/modules/kakebo/application/backup/kakebo_backup_read_service.dart';
import 'package:frontend/modules/kakebo/application/category/movement_category_read_model.dart';
import 'package:frontend/modules/kakebo/application/category/movement_category_read_service.dart';
import 'package:frontend/modules/kakebo/application/category/movement_category_write_service.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_input.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_read_model.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_read_service.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_write_service.dart';
import 'package:frontend/modules/kakebo/infrastructure/acl/kakebo_mapper.dart';

const _batchLimit = 450;

class FirestoreKakeboRepository
    implements
        BankAccountReadService,
        BankAccountWriteService,
        MovementCategoryReadService,
        MovementCategoryWriteService,
        MovementReadService,
        MovementWriteService,
        KakeboBackupReadService {
  FirestoreKakeboRepository(this._firestore, this._firebaseAuth);

  final FirebaseFirestore _firestore;
  final FirebaseAuth _firebaseAuth;

  String get _uid {
    final uid = _firebaseAuth.currentUser?.uid;
    if (uid == null) throw StateError('no authenticated user');
    return uid;
  }

  CollectionReference<Map<String, dynamic>> get _accounts =>
      _firestore.collection('kakebo_accounts');

  CollectionReference<Map<String, dynamic>> get _categories =>
      _firestore.collection('kakebo_categories');

  CollectionReference<Map<String, dynamic>> get _movements =>
      _firestore.collection('kakebo_movements');

  Stream<List<T>> _watch<T>(
    CollectionReference<Map<String, dynamic>> collection,
    T Function(String id, Map<String, dynamic> data) map,
  ) {
    return collection
        .where('owner_id', isEqualTo: _uid)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => map(doc.id, _dataOf(doc))).toList(),
        );
  }

  Future<List<T>> _fetch<T>(
    CollectionReference<Map<String, dynamic>> collection,
    T Function(String id, Map<String, dynamic> data) map,
  ) async {
    final snapshot = await collection.where('owner_id', isEqualTo: _uid).get();
    return snapshot.docs.map((doc) => map(doc.id, _dataOf(doc))).toList();
  }

  @override
  Future<List<BankAccountReadModel>> fetchAllAccounts() =>
      _fetch(_accounts, KakeboMapper.toAccount);

  @override
  Future<List<MovementCategoryReadModel>> fetchAllCategories() =>
      _fetch(_categories, KakeboMapper.toCategory);

  @override
  Future<List<MovementReadModel>> fetchAllMovements() =>
      _fetch(_movements, KakeboMapper.toMovement);

  @override
  Stream<List<BankAccountReadModel>> watchAccounts() =>
      _watch(_accounts, KakeboMapper.toAccount);

  @override
  Future<String> createAccount({
    required String name,
    required AccountColor color,
    required int openingBalanceCents,
  }) async {
    final doc = _accounts.doc();
    await doc.set({
      'owner_id': _uid,
      'name': name,
      'color': color.name,
      'opening_balance_cents': openingBalanceCents,
      'created_at': FieldValue.serverTimestamp(),
      'updated_at': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  @override
  Future<void> updateAccount({
    required String id,
    String? name,
    AccountColor? color,
    int? openingBalanceCents,
  }) async {
    await _accounts.doc(id).update({
      'name': ?name,
      'color': ?color?.name,
      'opening_balance_cents': ?openingBalanceCents,
      'updated_at': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> deleteAccount({required String id}) async {
    final asSource = await _ownMovements()
        .where('account_id', isEqualTo: id)
        .get();
    final asDestination = await _ownMovements()
        .where('to_account_id', isEqualTo: id)
        .get();
    final references = {
      for (final doc in [...asSource.docs, ...asDestination.docs])
        doc.id: doc.reference,
    };
    await _inBatches(references.values, (batch, ref) => batch.delete(ref));
    await _accounts.doc(id).delete();
  }

  @override
  Stream<List<MovementCategoryReadModel>> watchCategories() =>
      _watch(_categories, KakeboMapper.toCategory);

  @override
  Future<String> createCategory({
    required String name,
    required CategoryKind kind,
  }) async {
    final doc = _categories.doc();
    await doc.set({
      'owner_id': _uid,
      'name': name,
      'kind': kind.name,
      'created_at': FieldValue.serverTimestamp(),
      'updated_at': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  @override
  Future<void> renameCategory({
    required String id,
    required String name,
  }) async {
    await _categories.doc(id).update({
      'name': name,
      'updated_at': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> deleteCategory({required String id}) async {
    final using = await _ownMovements()
        .where('category_id', isEqualTo: id)
        .get();
    await _inBatches(
      using.docs.map((doc) => doc.reference),
      (batch, ref) => batch.update(ref, {
        'category_id': null,
        'updated_at': FieldValue.serverTimestamp(),
      }),
    );
    await _categories.doc(id).delete();
  }

  @override
  Stream<List<MovementReadModel>> watchMovements() =>
      _watch(_movements, KakeboMapper.toMovement);

  @override
  Future<MovementReadModel> getMovement({required String id}) async {
    final doc = await _movements.doc(id).get();
    if (!doc.exists) throw StateError('movement "$id" not found');
    return KakeboMapper.toMovement(doc.id, _dataOf(doc));
  }

  @override
  Future<String> createMovement(MovementInput input) async {
    final doc = _movements.doc();
    await doc.set({
      'owner_id': _uid,
      ...KakeboMapper.fromMovementInput(input),
      'created_at': FieldValue.serverTimestamp(),
      'updated_at': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  @override
  Future<void> updateMovement({
    required String id,
    required MovementInput input,
  }) async {
    await _movements.doc(id).update({
      ...KakeboMapper.fromMovementInput(input),
      'updated_at': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> deleteMovement({required String id}) async {
    await _movements.doc(id).delete();
  }

  Query<Map<String, dynamic>> _ownMovements() =>
      _movements.where('owner_id', isEqualTo: _uid);

  Future<void> _inBatches(
    Iterable<DocumentReference<Map<String, dynamic>>> references,
    void Function(WriteBatch batch, DocumentReference<Map<String, dynamic>> ref)
    write,
  ) async {
    final all = references.toList();
    for (var start = 0; start < all.length; start += _batchLimit) {
      final batch = _firestore.batch();
      for (final ref in all.skip(start).take(_batchLimit)) {
        write(batch, ref);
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
