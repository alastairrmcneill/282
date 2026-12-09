# Maestro end-to-end tests

`app_flows.yaml` clicks through the app's main flows with [Maestro](https://docs.maestro.dev). It is one
flow file split into sections, one per scenario: each section relaunches the app with its storage cleared,
picks a scenario on the harness's start screen and then works through the app from there.

The flows run against `lib/main_maestro.dart`, which is the real app wired to an in-memory fake backend
(`lib/maestro/`) instead of Supabase and Firebase, so no real data is read or written and every scenario
starts from the same state.

## Scenarios

| Scenario | Starts as | What the flow covers |
| --- | --- | --- |
| `first_run` | Logged out, nothing seen yet | Onboarding, logging a past Munro, sign up (with validation errors), the age check, then as a guest: log in with a wrong password, reset the password, log in and the in-app onboarding |
| `happy` | Signed in with typical data | Munro page and its tabs, saved lists, logging past Munros, logging a climb with a post and reviews, the group filter, likes, comments, notifications, following, editing a post, renaming and deleting lists, profile, annual goal, achievements, followers, editing the profile, every settings screen, sign out |
| `empty` | A brand new account | Every empty state, setting a first annual goal, a first list and a first climb, deleting a post |
| `errors` | Signed in, every backend call fails | Each screen's error message; a failed post can be retried, dismissed and left |
| `lots_of_data` | Thousands of posts, followers, notifications, comments, likes and reviews | Long lists scroll and load more pages without errors |
| `long_text` | Very long names, descriptions, comments and list names | Feed, profiles, report and block, comments, notifications, group filter, lists, achievements, munro reviews and logging a climb, to catch overflowing layouts |
| `large_text` | Long text with the font at 130% and the dark theme | The same screens at a larger text size |
| `under_13` | The device says the user is under 13 | The app is blocked, and is also blocked for a date of birth under 13 |
| `announcements` | Everything queued at start-up | New badge, feedback survey, what's new and the optional update dialogs |
| `hard_update` | This build is too old | The update dialog can't be dismissed |
| `first_run_offline` | No connection at all | The error shown for munros and for logging in |

The signed-in user is Maestro Tester (`maestro@282.test`, password `Password1!`).

## Catching errors

The harness shows a red banner (accessibility id `maestro_error_banner`) whenever Flutter reports an error:
a layout overflow, an uncaught exception, or an error logged through `Logger` in a scenario where every
backend call should succeed. `subflows/assert_no_errors.yaml` fails the flow while that banner is showing,
and the flow runs it after each important screen.

Overflows are only reported in debug builds, so always test a debug build.

## Running on a device

Install Maestro, start an Android emulator or iOS simulator with a phone-sized screen (the flows were
written for a 390×844 portrait screen, such as an iPhone 15 or Pixel 7), then install the harness. It needs
`config/dev.json` (see `SETUP.md`) for the Mapbox token. The easiest way is to run it once and stop it:

```bash
flutter run --debug --flavor development -t lib/main_maestro.dart --dart-define-from-file=config/dev.json
```

Then run the flows:

```bash
maestro test .maestro/app_flows.yaml
```

The whole file takes a while. To run just a few sections, copy them into a new flow file next to this one
and run that.

## Dry run without a device

`test/maestro/maestro_flows_test.dart` runs the same YAML inside `flutter test`. It reads the app's
accessibility tree the way Maestro does on Android and iOS, so a selector that doesn't match, matches more
than one element or only matches on one platform fails before it gets to a device:

```bash
flutter test test/maestro/maestro_flows_test.dart
```

Set `MAESTRO_FLOW=.maestro/<file>.yaml` to dry-run another flow file. Overflows are printed as warnings
rather than failures, because text renders with test fonts there. A device run is still what checks how
things look. `test/maestro/maestro_harness_smoke_test.dart` is a quicker check that every scenario starts.

## Writing flows

- Start a section with `runFlow: subflows/start_scenario.yaml` and the scenario key in `SCENARIO`.
- Maestro matches `text` as a whole, case-insensitive regex. Flutter joins a widget's texts into one
  accessibility node, such as `"Feed\nTab 2 of 5"`, so match with `.*` and `\n` where needed.
- Icon buttons have semantic labels (`Back`, `Settings`, `Share`, `Post options`, ...) so they can be tapped by
  name.
- On Android a text field's label is part of its hint, and goes away once the field has text, so tap a
  filled field by its value. Password fields show their value as `•` characters.
- When a text appears more than once, narrow it down with `childOf`, `below` or `above`.
- Don't use `back`: it only works on Android. Tap the screen's own `Back` button instead.
