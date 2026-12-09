/// The app states the Maestro flows can start from. Each one is picked on the
/// harness start screen by tapping the button with id `scenario_<key>`.
enum MaestroScenario {
  firstRun('first_run', 'First run', 'Logged out, onboarding and the age check still to do.'),
  firstRunOffline('first_run_offline', 'First run offline', 'First run where every backend call fails.'),
  happy('happy', 'Happy path', 'Signed in with a typical amount of data.'),
  empty('empty', 'Empty account', 'Signed in to a brand new account with no data at all.'),
  errors('errors', 'Backend errors', 'Signed in, but every backend call after sign-in fails.'),
  lotsOfData('lots_of_data', 'Lots of data', 'Thousands of posts, followers, likes, reviews and notifications.'),
  longText('long_text', 'Long text', 'Every name, description, comment and list name is extremely long.'),
  largeText('large_text', 'Large text, dark mode', 'Typical data with the font scaled up and the dark theme.'),
  under13('under_13', 'Under 13', 'The device reports that the user is under 13.'),
  announcements('announcements', 'Announcements', "Update available, what's new, feedback survey and a new badge."),
  hardUpdate('hard_update', 'Hard update', 'This build is older than the minimum supported version.');

  const MaestroScenario(this.key, this.title, this.description);

  final String key;
  final String title;
  final String description;
}
