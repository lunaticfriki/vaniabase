import 'package:flutter/material.dart';

Future<void> changeNoteImportanceUtil(
  BuildContext context,
  Future<void> Function() change,
) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  try {
    await change();
  } catch (error) {
    messenger?.showSnackBar(
      SnackBar(content: Text("Couldn't update the importance: $error")),
    );
  }
}
