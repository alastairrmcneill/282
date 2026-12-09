import 'package:two_eight_two/maestro/backend/fake_backend.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';

class FakeReportRepository implements ReportRepository {
  FakeReportRepository(this._backend);

  final FakeBackend _backend;

  @override
  Future<void> create({required Report report}) {
    return _backend.run('reports.create', () => _backend.reports.add(report));
  }
}
