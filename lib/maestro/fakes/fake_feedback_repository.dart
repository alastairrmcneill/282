import 'package:two_eight_two/maestro/backend/fake_backend.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';

class FakeFeedbackRepository implements FeedbackRepository {
  FakeFeedbackRepository(this._backend);

  final FakeBackend _backend;

  @override
  Future<void> create({required AppFeedback feedback}) {
    return _backend.run('feedback.create', () => _backend.feedback.add(feedback));
  }
}
