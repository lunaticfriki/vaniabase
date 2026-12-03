import 'package:cloud_firestore/cloud_firestore.dart';

DateTime firestoreDateUtil(dynamic raw) {
  if (raw is Timestamp) return raw.toDate();
  if (raw is String) return DateTime.tryParse(raw) ?? _epoch;
  return _epoch;
}

final _epoch = DateTime.fromMillisecondsSinceEpoch(0);
