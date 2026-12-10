import 'package:two_eight_two/maestro/backend/fake_backend.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';

class FakeMunroRepository implements MunroRepository {
  FakeMunroRepository(this._backend);

  final FakeBackend _backend;

  @override
  Future<List<Munro>> getMunroData() {
    return _backend.run('munros.getMunroData', () {
      for (final munro in _backend.munros) {
        final ratings = _backend.reviews.where((r) => r.munroId == munro.id).map((r) => r.rating).toList();
        munro.reviewCount = ratings.length;
        munro.averageRating = ratings.isEmpty ? null : ratings.reduce((a, b) => a + b) / ratings.length;
        munro.totalSummitCount = _backend.completions.where((c) => c.munroId == munro.id).length;
      }
      return List<Munro>.of(_backend.munros);
    });
  }
}
