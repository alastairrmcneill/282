import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';

void main() {
  late List<http.Request> requests;
  late SupabaseClient client;

  setUp(() {
    requests = [];
    client = SupabaseClient(
      'https://example.supabase.co',
      'anon',
      accessToken: () async => null,
      httpClient: MockClient((request) async {
        requests.add(request);
        return http.Response('[]', 200, request: request, headers: {'content-type': 'application/json'});
      }),
    );
  });

  test('liking a post ignores an existing like', () async {
    await LikesRepository(client).create(
      like: Like(postId: 'post', userId: 'user', userDisplayName: 'User', userProfilePictureURL: null),
    );

    expect(requests.single.url.queryParameters['on_conflict'], 'user_id,post_id');
    expect(requests.single.headers['Prefer'], contains('resolution=ignore-duplicates'));
  });

  test('following a user ignores an existing follow', () async {
    await FollowersRepository(client).create(
      followingRelationship: FollowingRelationship(sourceId: 'a', targetId: 'b'),
    );

    expect(requests.single.url.queryParameters['on_conflict'], 'source_id,target_id');
    expect(requests.single.headers['Prefer'], contains('resolution=ignore-duplicates'));
  });

  test('loading all following reads the table rather than the profile-stats view', () async {
    await FollowersRepository(client).getAllFollowingFromUid(sourceId: 'a', excludedUserIds: []);

    expect(requests.single.url.path, '/rest/v1/followers');
  });
}
