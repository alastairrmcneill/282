import 'package:two_eight_two/repos/repos.dart';

class FakeShareLinkRepository implements ShareLinkRepository {
  @override
  Future<String> createAppLink() async => 'https://282.app.link/maestro';

  @override
  Future<String> createMunroLink(int munroId) async => 'https://282.app.link/munro/$munroId';
}
