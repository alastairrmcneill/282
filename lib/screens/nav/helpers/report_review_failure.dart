import 'package:material_ui/material_ui.dart';

/// Reviews save in the background, so a failure is reported after the UI has moved on.
Future<void> reportReviewFailure(ScaffoldMessengerState messenger, Future<bool> saved) async {
  if (await saved) return;
  messenger.showSnackBar(const SnackBar(content: Text("Couldn't save your review. Please try again.")));
}
