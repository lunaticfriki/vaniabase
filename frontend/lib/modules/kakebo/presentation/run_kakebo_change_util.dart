import 'package:flutter/material.dart';

Future<bool> runKakeboChangeUtil(
  BuildContext context,
  Future<void> Function() change, {
  String? done,
}) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  try {
    await change();
    if (done != null) {
      messenger
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(done)));
    }
    return true;
  } catch (error) {
    messenger?.showSnackBar(
      SnackBar(content: Text("Couldn't save the change: $error")),
    );
    return false;
  }
}
