/// Stable identifiers the Maestro flows rely on (credentials typed into the
/// login form, munros searched for, etc).
class FixtureIds {
  static const currentUserId = 'maestro-user';
  static const currentUserEmail = 'maestro@282.test';
  static const currentUserPassword = 'Password1!';
  static const wrongPassword = 'WrongPassword1!';

  // Ben Nevis is left un-bagged so the flows can always log a climb for it.
  static const benNevisId = 93;

  static String otherUserId(int index) => 'user-$index';
}
