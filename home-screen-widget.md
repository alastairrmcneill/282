# Home screen widget — munros bagged

Branch: `claude/home-screen-widget`

A home screen widget (Android and iOS) showing **how many of the 282 munros the user has bagged**, with a progress bar. On iOS it also comes in two lock-screen styles. Tapping it opens the app.

## How it works

Flutter can't draw home screen widgets itself. Each platform renders them natively (Android `RemoteViews`, iOS WidgetKit/SwiftUI). The [`home_widget`](https://pub.dev/packages/home_widget) package (0.10.0) is the bridge between them:

```
MunroCompletionState / UserState change
        │  (ChangeNotifierProxyProvider2 in app_providers.dart)
        ▼
HomeWidgetState.sync()             lib/screens/nav/state/home_widget_state.dart
        │  only writes when the count actually changes
        ▼
HomeWidgetRepository               lib/repos/home_widget_repository.dart
        │  HomeWidget.saveWidgetData('munros_completed', n) + ('munros_total', 282)
        │  HomeWidget.updateWidget(...)  → tells the OS to redraw
        ▼
Android: SharedPreferences "HomeWidgetPreferences"  →  MunroProgressWidgetProvider.kt
iOS:     UserDefaults(suiteName: App Group)          →  MunroProgressWidget.swift
```

**What count it shows:** `completedMunroIds.length`, the number of distinct munros bagged. This is the same number the profile progress card shows.

**When it updates:** every time completions change. That covers the initial load after login, logging a summit, bulk logging, deleting a post, and editing a summit. There's no background polling; the widget only changes when the app writes a new value.

**Edge cases (all covered by tests in `test/screens/nav/state/home_widget_state_test.dart`):**
- The widget isn't written until completions have loaded, so it never briefly flashes 0.
- If the **first** load fails, nothing is written, so the widget doesn't show 0.
- If a later add or remove fails, sync still continues. Status becomes `error` in that case, but the list in memory is still valid.
- **On sign out, the widget is cleared**, so it shows "Open 282 to sync your progress". On a cold start while signed out, nothing is cleared.
- If a write fails, the error is logged and the next change tries again.

## Android (done in code, needs a real-device check)

| File | Purpose |
|---|---|
| `android/app/src/main/kotlin/com/example/two_eight_two/MunroProgressWidgetProvider.kt` | Reads the count and fills in the layout. Tapping opens `MainActivity`. |
| `res/layout/munro_progress_widget.xml` | "MUNROS BAGGED", **117**/282, a progress bar, and "165 to go" |
| `res/xml/munro_progress_widget_info.xml` | 2×2 by default and resizable. `updatePeriodMillis=0`, because the app pushes updates. |
| `res/drawable/munro_progress_widget_*.xml` | Rounded background and progress-bar drawables |
| `res/values{,-night}/munro_progress_widget.xml` | Light and dark colours (copied from `theme.dart`) and strings |
| `AndroidManifest.xml` | Registers the `<receiver>` |

**Note:** the Kotlin package is `com.example.two_eight_two` (that's the real `MainActivity`), while the applicationId is `com.alastairrmcneill.TwoEightTwo`. The repository therefore passes `qualifiedAndroidName`. The plain `androidName` would be resolved against the applicationId and wouldn't find the class.

**To test:** `flutter run --flavor development`, log in, long-press the home screen, open Widgets → 282 → "Munro progress". Bag a munro and the widget should update.

## iOS (needs ~15 minutes in Xcode plus the Apple Developer portal)

The code and config files are in the repo. Creating the extension **target** has to be done in Xcode; I didn't hand-edit `project.pbxproj` to add a target.

Already done in the repo:
- `ios/MunroProgressWidget/MunroProgressWidget.swift`: small and medium home-screen widgets, plus circular and rectangular lock-screen widgets. Light and dark colours match the app. It targets iOS 16, with `containerBackground` on iOS 17 and later.
- `ios/MunroProgressWidget/Info.plist`: the WidgetKit extension point, plus `AppGroupId = $(APP_GROUP_ID)`.
- `ios/MunroProgressWidget/MunroProgressWidget.entitlements`: App Group `$(APP_GROUP_ID)`.
- `APP_GROUP_ID` is set as a **project-level** build setting for all six configurations:
  - `*-production` → `group.com.alastairrmcneill.TwoEightTwo`
  - `*-development` → `group.com.alastairrmcneill.TwoEightTwo.dev`
- The App Group (`$(APP_GROUP_ID)`) is added to `Runner.entitlements` and `RunnerRelease-production.entitlements`.
- The Dart side picks the same group from the flavour (`HomeWidgetRepository.appGroupId`). The dev and prod apps therefore keep separate data, even when both are installed.

> ⚠️ **Because the Runner entitlements now include an App Group, iOS builds (including CI) will fail to sign until step 1 below is done** and the provisioning profiles are regenerated. Don't merge before that.

### 1. Apple Developer portal
1. Identifiers → **App Groups** → create `group.com.alastairrmcneill.TwoEightTwo` and `group.com.alastairrmcneill.TwoEightTwo.dev`.
2. On the App IDs `com.alastairrmcneill.TwoEightTwo` and `com.alastairrmcneill.TwoEightTwo.dev`, enable **App Groups** and assign the matching group.
3. Create App IDs for the extension: `com.alastairrmcneill.TwoEightTwo.MunroProgressWidget` and `com.alastairrmcneill.TwoEightTwo.dev.MunroProgressWidget`. Enable App Groups on both with the matching group.
4. Regenerate the app's provisioning profiles, and create profiles for the extension (development, and App Store distribution for prod).

### 2. Xcode
1. Open `ios/Runner.xcworkspace`. Choose File → New → Target → **Widget Extension**.
   - Product name: **`MunroProgressWidget`**. Untick "Include Live Activity" and "Include Configuration App Intent". When asked to activate the scheme, choose "Activate".
2. Xcode creates its own template files in `ios/MunroProgressWidget/`. **Delete the generated Swift files and the generated `Info.plist`/entitlements, and keep the ones from this branch** (re-add them to the target if Xcode removed the references).
   - Target → Build Settings: set `INFOPLIST_FILE = MunroProgressWidget/Info.plist` and `CODE_SIGN_ENTITLEMENTS = MunroProgressWidget/MunroProgressWidget.entitlements`. Turn off `GENERATE_INFOPLIST_FILE`.
3. Target → General → Minimum Deployments: **iOS 16.0**.
4. Xcode only creates Debug/Release/Profile for the new target, so give it the flavour configurations. Make sure it has all six `*-production`/`*-development` configurations: Xcode usually copies them from the project, so check under Project → Info → Configurations. Then set `PRODUCT_BUNDLE_IDENTIFIER` for each:
   - `*-production` → `com.alastairrmcneill.TwoEightTwo.MunroProgressWidget`
   - `*-development` → `com.alastairrmcneill.TwoEightTwo.dev.MunroProgressWidget`
5. Signing & Capabilities on **both** Runner and MunroProgressWidget: add the **App Groups** capability. It should pick up `$(APP_GROUP_ID)` from the entitlements; don't let Xcode replace it with a hard-coded value.
6. Check that Runner → Build Phases → "Embed Foundation Extensions" contains `MunroProgressWidget.appex` (Xcode adds this automatically).
   - If the build fails with a "Cycle inside Runner" error, drag "Embed Foundation Extensions" above "Run Script" (the Flutter build phase).
7. Run the **development** scheme on a device or simulator, log in, then add the widget from the home screen gallery.

### 3. CI (`ios_build_and_release.yml` / `GithubActionsExportOptions.plist`)
CI signs manually with a single profile, `282 - Distribution`. Two changes are needed:
- Add a second entry to `provisioningProfiles` in `GithubActionsExportOptions.plist`:
  `com.alastairrmcneill.TwoEightTwo.MunroProgressWidget` → *(the extension's distribution profile name)*
- Install the extension's profile in the workflow too: a second `provisioning-profile-base64` secret or step.

I left CI unchanged because I don't know the profile name you'll create.

## Not verified here

- **Android isn't compiled.** This environment blocks `dl.google.com`, so I couldn't install the Android SDK. I validated the XML resources and the manifest, and checked the Kotlin by hand against the plugin's source.
- **iOS isn't compiled.** There's no Xcode or Swift toolchain on Linux, and the target doesn't exist until step 2 above.
- `flutter analyze` is clean for the new Dart code, and all 1,322 tests pass, including 9 new ones for `HomeWidgetState`.

## Ideas for later
- Include the current year's challenge progress, for example "12 this year, goal 30". `home_widget` would just need a couple more keys.
- Add a "next munro" or nearest-unclimbed widget.
- Add an Android 12+ generated preview (Glance `providePreview`) so the widget gallery shows real data.
