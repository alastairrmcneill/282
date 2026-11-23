import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/logging/logging.dart';
import 'package:two_eight_two/repos/repos.dart';
import 'package:two_eight_two/screens/notifiers.dart';

class HomeWidgetState extends ChangeNotifier {
  final HomeWidgetRepository _repository;
  final Logger _logger;

  HomeWidgetState(this._repository, this._logger);

  static const int totalMunros = 282;

  int? _syncedCount;
  int? get syncedCount => _syncedCount;

  // Called whenever the user or their completions change.
  void sync({required UserState userState, required MunroCompletionState munroCompletionState}) {
    if (userState.currentUser == null) {
      // Not logged in: only clear if this session put data on the widget.
      if (_syncedCount != null) _clear();
      return;
    }

    // A failed add/remove sets status to error but leaves the loaded list intact.
    final status = munroCompletionState.status;
    final hasLoaded =
        status == MunroCompletionsStatus.loaded || (status == MunroCompletionsStatus.error && _syncedCount != null);
    if (!hasLoaded) return;

    final count = munroCompletionState.completedMunroIds.length;
    if (count == _syncedCount) return;
    _save(count);
  }

  Future<void> _save(int count) async {
    _syncedCount = count;
    try {
      await _repository.saveProgress(completed: count, total: totalMunros);
    } catch (error, stackTrace) {
      _syncedCount = null;
      _logger.error('Failed to update home widget', error: error, stackTrace: stackTrace);
    }
  }

  Future<void> _clear() async {
    _syncedCount = null;
    try {
      await _repository.clear();
    } catch (error, stackTrace) {
      _logger.error('Failed to clear home widget', error: error, stackTrace: stackTrace);
    }
  }
}
