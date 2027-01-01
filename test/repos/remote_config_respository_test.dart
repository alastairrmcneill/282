import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:two_eight_two/repos/repos.dart';

import 'remote_config_respository_test.mocks.dart';

@GenerateMocks([FirebaseRemoteConfig, AuthRepository])
void main() {
  late MockFirebaseRemoteConfig remoteConfig;
  late MockAuthRepository authRepository;
  late RemoteConfigRespository repository;

  setUp(() {
    remoteConfig = MockFirebaseRemoteConfig();
    authRepository = MockAuthRepository();
    repository = RemoteConfigRespository(remoteConfig, authRepository);
    when(remoteConfig.fetchAndActivate()).thenAnswer((_) async => true);
  });

  group('RemoteConfigRespository.init', () {
    test('sends the user id as a custom signal before fetching', () async {
      when(authRepository.currentUserId).thenReturn('user-1');

      await repository.init();

      verifyInOrder([
        remoteConfig.setCustomSignals({'user_id': 'user-1'}),
        remoteConfig.fetchAndActivate(),
      ]);
    });

    test('clears the signal when signed out', () async {
      when(authRepository.currentUserId).thenReturn(null);

      await repository.init();

      verify(remoteConfig.setCustomSignals({'user_id': null}));
    });
  });
}
