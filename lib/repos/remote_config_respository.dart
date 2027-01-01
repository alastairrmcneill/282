import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';

class RemoteConfigRespository {
  final FirebaseRemoteConfig remoteConfig;

  final AuthRepository authRepository;

  RemoteConfigRespository(this.remoteConfig, this.authRepository);

  Future<void> init() async {
    await remoteConfig.setConfigSettings(
      RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 10),
        minimumFetchInterval: const Duration(seconds: 10),
      ),
    );

    final defaultConfig = RemoteConfig.defaultConfig;

    await remoteConfig.setDefaults({
      RCFields.feedbackSurveyNumber: defaultConfig.feedbackSurveyNumber,
      RCFields.latestAppVersion: defaultConfig.latestAppVersion,
      RCFields.hardUpdateBuildNumber: defaultConfig.hardUpdateBuildNumber,
      RCFields.whatsNew: defaultConfig.whatsNew,
      RCFields.groupFilterNewIcon: defaultConfig.groupFilterNewIcon,
      RCFields.yearInReviewYear: defaultConfig.yearInReviewYear,
      RCFields.stravaConnectEnabled: defaultConfig.stravaConnectEnabled,
    });

    await remoteConfig.setCustomSignals({'user_id': authRepository.currentUserId});

    await remoteConfig.fetchAndActivate();
  }

  String getString(String key) => remoteConfig.getString(key);
  bool getBool(String key) => remoteConfig.getBool(key);
  int getInt(String key) => remoteConfig.getInt(key);
}
