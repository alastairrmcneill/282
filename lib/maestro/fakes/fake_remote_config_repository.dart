import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:two_eight_two/maestro/backend/fake_backend.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';

class FakeRemoteConfigRepository implements RemoteConfigRespository {
  FakeRemoteConfigRepository(this._backend);

  final FakeBackend _backend;

  static final Map<String, Object> _defaults = {
    RCFields.feedbackSurveyNumber: RemoteConfig.defaultConfig.feedbackSurveyNumber,
    RCFields.latestAppVersion: RemoteConfig.defaultConfig.latestAppVersion,
    RCFields.hardUpdateBuildNumber: RemoteConfig.defaultConfig.hardUpdateBuildNumber,
    RCFields.whatsNew: RemoteConfig.defaultConfig.whatsNew,
    RCFields.groupFilterNewIcon: RemoteConfig.defaultConfig.groupFilterNewIcon,
  };

  @override
  FirebaseRemoteConfig get remoteConfig => throw UnsupportedError('Firebase Remote Config is not used by the harness');

  @override
  Future<void> init() => _backend.run('remoteConfig.init', () {});

  Object? _value(String key) => _backend.remoteConfig[key] ?? _defaults[key];

  @override
  String getString(String key) => _value(key) as String? ?? '';

  @override
  bool getBool(String key) => _value(key) as bool? ?? false;

  @override
  int getInt(String key) => _value(key) as int? ?? 0;
}
