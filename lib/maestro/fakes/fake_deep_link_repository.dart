import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';

class FakeDeepLinkRepository implements DeepLinkRepository {
  @override
  Stream<NavigationIntent> get events => const Stream.empty();

  @override
  Stream<BranchLinkClick> get clicks => const Stream.empty();

  @override
  Future<void> init({
    required bool enableLogging,
    void Function(Object error, StackTrace stackTrace)? onSessionError,
  }) async {}

  @override
  Future<void> dispose() async {}
}
