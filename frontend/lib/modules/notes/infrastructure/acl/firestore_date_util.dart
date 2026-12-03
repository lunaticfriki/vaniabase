import 'package:cloud_firestore/cloud_firestore.dart';

/// Folders and notes may be created by hand in the Firebase console, so a
/// missing or non-Timestamp date falls back to the epoch instead of throwing.
DateTime firestoreDateUtil(dynamic raw) {
  if (raw is Timestamp) return raw.toDate();
  if (raw is String) return DateTime.tryParse(raw) ?? _epoch;
  return _epoch;
}

final _epoch = DateTime.fromMillisecondsSinceEpoch(0);
