import 'package:flutter/material.dart';

/// Runs a pin/unpin write and reports a failure in a snack bar. Success
/// needs no feedback: the watched list re-renders with the new pin.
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
