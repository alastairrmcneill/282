import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:two_eight_two/logging/logging.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/strava/helpers/match_strava_activity.dart';

const _stravaCallbackUrlScheme = 'twoeightwo';

class StravaState extends ChangeNotifier {
  final StravaConnectionsRepository _stravaConnectionsRepository;
  final StravaMatchingConfigRepository _stravaMatchingConfigRepository;
  final MunroState _munroState;
  final Logger _logger;

  StravaState(
    this._stravaConnectionsRepository,
    this._stravaMatchingConfigRepository,
    this._munroState,
    this._logger,
  );
  StravaConnectionStatus _connectionStatus = StravaConnectionStatus.initial;
  StravaScanningStatus _scanningStatus = StravaScanningStatus.initial;
  List<StravaActivity> _activities = [];
  int _activitiesScannedCount = 0;
  List<StravaMunroMatch> _matches = [];
  List<StravaMunroMatch> _selectedMatches = [];

  StravaConnection? _connection;
  String? _connectErrorMessage;

  StravaConnectionStatus get connectionStatus => _connectionStatus;
  StravaConnection? get connection => _connection;
  String? get connectErrorMessage => _connectErrorMessage;
  StravaScanningStatus get scanningStatus => _scanningStatus;
  List<StravaActivity> get activities => _activities;
  int get activitiesScannedCount => _activitiesScannedCount;
  List<StravaMunroMatch> get matches => _matches;
  List<StravaMunroMatch> get selectedMatches => _selectedMatches;

  Future<StravaConnectionStatus> getStravaConnectionStatus({required String userId}) async {
    try {
      final stravaConnection = await _stravaConnectionsRepository.stravaConnectionForUser(userId: userId);
      final isConnected = stravaConnection != null && stravaConnection.revokedAt == null;
      _connection = isConnected ? stravaConnection : null;
      _connectionStatus = isConnected ? StravaConnectionStatus.connected : StravaConnectionStatus.disconnected;
      notifyListeners();
    } catch (error, stackTrace) {
      _logger.error(error.toString(), stackTrace: stackTrace);
      _connectionStatus = StravaConnectionStatus.error;
      notifyListeners();
    }
    return _connectionStatus;
  }

  // Opens the Strava OAuth flow and suspends until the strava-connect edge
  // function redirects back to the app, so callers only resume once the
  // user has actually finished (or abandoned) the browser flow.
  Future<StravaConnectionStatus> connectWithStrava({required String userId, Future<bool>? accountReady}) async {
    _connectErrorMessage = null;
    final authUrl = Uri.https('www.strava.com', '/oauth/authorize', {
      'client_id': const String.fromEnvironment('STRAVA_CLIENT_ID'),
      'redirect_uri': '${const String.fromEnvironment('SUPABASE_URL')}/functions/v1/strava-connect',
      'response_type': 'code',
      'approval_prompt': 'force',
      'scope': 'activity:read_all',
      'state': userId,
    });

    try {
      final callback = await FlutterWebAuth2.authenticate(
        url: authUrl.toString(),
        callbackUrlScheme: _stravaCallbackUrlScheme,
      );
      final params = Uri.parse(callback).queryParameters;
      if (params['status'] != 'success') {
        _connectErrorMessage = params['message'];
        _logger.error('Strava OAuth callback did not report success: $callback');
        _connectionStatus = StravaConnectionStatus.error;
        notifyListeners();
        return _connectionStatus;
      }
    } on PlatformException catch (error, stackTrace) {
      // Dismissing the browser is not an error.
      final cancelled = error.code == 'CANCELED';
      if (!cancelled) _logger.error('Strava OAuth flow did not complete', error: error, stackTrace: stackTrace);
      _connectionStatus = cancelled ? StravaConnectionStatus.disconnected : StravaConnectionStatus.error;
      notifyListeners();
      return _connectionStatus;
    } catch (error, stackTrace) {
      _logger.error('Strava OAuth flow did not complete', stackTrace: stackTrace);
      _connectionStatus = StravaConnectionStatus.error;
      notifyListeners();
      return _connectionStatus;
    }

    // The connection can only be read back once the new account is set up.
    if (accountReady != null && !await accountReady) {
      _connectionStatus = StravaConnectionStatus.error;
      notifyListeners();
      return _connectionStatus;
    }
    return await getStravaConnectionStatus(userId: userId);
  }

  Future<void> startHistoricalScan() async {
    if (_scanningStatus == StravaScanningStatus.loading || _scanningStatus == StravaScanningStatus.scanning) return;
    _scanningStatus = StravaScanningStatus.loading;
    _clearScan();
    notifyListeners();

    try {
      await _scanHistory();
      _scanningStatus = StravaScanningStatus.completed;
    } catch (error, stackTrace) {
      _logger.error('Strava history scan failed', error: error, stackTrace: stackTrace);
      _scanningStatus = StravaScanningStatus.error;
    }
    notifyListeners();
  }

  Future<void> _scanHistory() async {
    final response = await Supabase.instance.client.functions.invoke('strava-scan-activities');

    _activities = (response.data as List<dynamic>).map((r) => StravaActivity.fromJSON(r)).toList();
    _scanningStatus = StravaScanningStatus.scanning;
    notifyListeners();

    final matchingConfig = await _stravaMatchingConfigRepository.getStravaMatchingConfig();

    for (StravaActivity activity in _activities) {
      await Future.delayed(const Duration(milliseconds: 10));
      final matches = matchStravaActivity(
        activity: activity,
        config: matchingConfig,
        munros: _munroState.munroList,
      );

      _matches.insertAll(0, matches);
      _selectedMatches.insertAll(0, matches);
      _activitiesScannedCount++;
      notifyListeners();
    }
  }

  void _clearScan() {
    _activities = [];
    _activitiesScannedCount = 0;
    _matches = [];
    _selectedMatches = [];
  }

  Future<bool> disconnect() async {
    try {
      await _stravaConnectionsRepository.disconnect();
    } catch (error, stackTrace) {
      _logger.error('Failed to disconnect Strava', error: error, stackTrace: stackTrace);
      return false;
    }
    _connection = null;
    _clearScan();
    _scanningStatus = StravaScanningStatus.initial;
    _connectionStatus = StravaConnectionStatus.disconnected;
    notifyListeners();
    return true;
  }

  void toggleMatchSelection(StravaMunroMatch match) {
    if (_selectedMatches.contains(match)) {
      _selectedMatches.remove(match);
    } else {
      _selectedMatches.add(match);
    }
    notifyListeners();
  }
}

enum StravaConnectionStatus { initial, connected, disconnected, error }

enum StravaScanningStatus { initial, loading, scanning, completed, error }
