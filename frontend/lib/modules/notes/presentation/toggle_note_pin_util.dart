import 'package:flutter/material.dart';

Future<void> toggleNotePinUtil(
  BuildContext context,
  Future<void> Function() toggle,
) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  try {
    await toggle();
  } catch (error) {
    messenger?.showSnackBar(
      SnackBar(content: Text("Couldn't update the pin: $error")),
    );
  }
}
