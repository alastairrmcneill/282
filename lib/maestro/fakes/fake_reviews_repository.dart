import 'package:two_eight_two/maestro/backend/fake_backend.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';

class FakeReviewsRepository implements ReviewsRepository {
  FakeReviewsRepository(this._backend);

  final FakeBackend _backend;

  @override
  Future<void> create({required Review review}) {
    return _backend.run('reviews.create', () {
      _backend.reviews.add(review.copyWith(uid: _backend.newId('review')));
    });
  }

  @override
  Future<void> update({required Review review}) {
    return _backend.run('reviews.update', () {
      final index = _backend.reviews.indexWhere((r) => r.uid == review.uid);
      if (index != -1) _backend.reviews[index] = review;
    });
  }

  @override
  Future<List<Review>> readReviewsFromMunro({
    required int munroId,
    required List<String> excludedAuthorIds,
    int offset = 0,
  }) {
    return _backend.run('reviews.readReviewsFromMunro', () {
      final reviews = _backend.reviews
          .where((r) => r.munroId == munroId && !excludedAuthorIds.contains(r.authorId))
          .toList()
        ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
      return _backend.page(reviews, offset: offset, pageSize: 10).map(_backend.reviewView).toList();
    });
  }

  @override
  Future<MunroRatingsBreakdown> readRatingsBreakdownFromMunro({required int munroId}) {
    return _backend.run('reviews.readRatingsBreakdownFromMunro', () {
      final ratings = _backend.reviews.where((r) => r.munroId == munroId).map((r) => r.rating).toList();
      int count(int stars) => ratings.where((r) => r == stars).length;
      return MunroRatingsBreakdown(
        munroId: munroId,
        averageRating: ratings.isEmpty ? 0 : ratings.reduce((a, b) => a + b) / ratings.length,
        totalRatings: ratings.length,
        rating5Count: count(5),
        rating4Count: count(4),
        rating3Count: count(3),
        rating2Count: count(2),
        rating1Count: count(1),
      );
    });
  }

  @override
  Future<void> delete({required String uid}) {
    return _backend.run('reviews.delete', () {
      _backend.reviews.removeWhere((r) => r.uid == uid);
    });
  }
}
