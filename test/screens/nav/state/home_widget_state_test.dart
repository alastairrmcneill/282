import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:two_eight_two/logging/logging.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';
import 'package:two_eight_two/screens/notifiers.dart';

import 'home_widget_state_test.mocks.dart';

@GenerateMocks([HomeWidgetRepository, UserState, MunroCompletionState, Logger])
void main() {
  late MockHomeWidgetRepository mockRepository;
  late MockUserState mockUserState;
  late MockMunroCompletionState mockCompletions;
  late MockLogger mockLogger;
  late HomeWidgetState state;

  setUp(() {
    mockRepository = MockHomeWidgetRepository();
    mockUserState = MockUserState();
    mockCompletions = MockMunroCompletionState();
    mockLogger = MockLogger();
    state = HomeWidgetState(mockRepository, mockLogger);

    when(mockUserState.currentUser).thenReturn(AppUser(uid: 'user'));
    when(mockCompletions.status).thenReturn(MunroCompletionsStatus.loaded);
    when(mockCompletions.completedMunroIds).thenReturn({1, 2, 3});
    when(mockRepository.saveProgress(completed: anyNamed('completed'), total: anyNamed('total')))
        .thenAnswer((_) async {});
    when(mockRepository.clear()).thenAnswer((_) async {});
  });

  void sync() => state.sync(userState: mockUserState, munroCompletionState: mockCompletions);

  group('HomeWidgetState', () {
    test('saves the distinct completed count out of 282', () async {
      sync();
      await Future<void>.delayed(Duration.zero);

      verify(mockRepository.saveProgress(completed: 3, total: 282)).called(1);
      expect(state.syncedCount, 3);
    });

    test('does not write again when the count is unchanged', () async {
      sync();
      sync();
      await Future<void>.delayed(Duration.zero);

      verify(mockRepository.saveProgress(completed: 3, total: 282)).called(1);
    });

    test('writes the new count when completions change', () async {
      sync();
      when(mockCompletions.completedMunroIds).thenReturn({1, 2, 3, 4});
      sync();
      await Future<void>.delayed(Duration.zero);

      verify(mockRepository.saveProgress(completed: 4, total: 282)).called(1);
    });

    test('waits for completions to load before writing', () async {
      when(mockCompletions.status).thenReturn(MunroCompletionsStatus.loading);
      sync();
      when(mockCompletions.status).thenReturn(MunroCompletionsStatus.initial);
      sync();
      await Future<void>.delayed(Duration.zero);

      verifyNever(mockRepository.saveProgress(completed: anyNamed('completed'), total: anyNamed('total')));
    });

    test('does not write 0 when the first load fails', () async {
      when(mockCompletions.status).thenReturn(MunroCompletionsStatus.error);
      when(mockCompletions.completedMunroIds).thenReturn({});
      sync();
      await Future<void>.delayed(Duration.zero);

      verifyNever(mockRepository.saveProgress(completed: anyNamed('completed'), total: anyNamed('total')));
    });

    test('keeps syncing after a failed add/remove once loaded', () async {
      sync();
      when(mockCompletions.status).thenReturn(MunroCompletionsStatus.error);
      when(mockCompletions.completedMunroIds).thenReturn({1, 2});
      sync();
      await Future<void>.delayed(Duration.zero);

      verify(mockRepository.saveProgress(completed: 2, total: 282)).called(1);
    });

    test('clears the widget on sign out', () async {
      sync();
      when(mockUserState.currentUser).thenReturn(null);
      sync();
      await Future<void>.delayed(Duration.zero);

      verify(mockRepository.clear()).called(1);
      expect(state.syncedCount, isNull);
    });

    test('does not clear on a signed-out cold start', () async {
      when(mockUserState.currentUser).thenReturn(null);
      sync();
      await Future<void>.delayed(Duration.zero);

      verifyNever(mockRepository.clear());
    });

    test('logs and retries next time when saving fails', () async {
      when(mockRepository.saveProgress(completed: anyNamed('completed'), total: anyNamed('total')))
          .thenThrow(Exception('channel'));
      sync();
      await Future<void>.delayed(Duration.zero);

      expect(state.syncedCount, isNull);
      verify(mockLogger.error(any, error: anyNamed('error'), stackTrace: anyNamed('stackTrace'))).called(1);

      when(mockRepository.saveProgress(completed: anyNamed('completed'), total: anyNamed('total')))
          .thenAnswer((_) async {});
      sync();
      await Future<void>.delayed(Duration.zero);
      expect(state.syncedCount, 3);
    });
  });
}
