# Micro-interactions and haptics guide

Dec 11, 2026 · @Jake

## Summary

282 works, but it doesn't yet feel tactile. It has one haptic call in 422 Dart files, no shared-element transitions and almost no success confirmations. Its biggest moment, bagging a munro, ends on a blank frame. Most of the fix is cheap: five shared pieces reach most of the app through the existing button and tile wrappers.

The five changes with the most effect:

1. A "Munro bagged" success moment after posting a climb (`create_post_screen.dart`).
2. Optimistic, animated likes and follows (`user_like_state.dart`, `post_social_row.dart`, `follow_button.dart`).
3. Haptics and a press-scale in the shared buttons, checkbox, option tile and bottom bar.
4. A refresh that keeps content on screen, and tabs that keep their scroll position (`feed_list_view.dart`, `home_screen.dart`).
5. Retry on every error state, and success snackbars for deletes, saves and the bulk log.

Keep what already works: shimmer skeletons in 15 places, the rolling global counter on Explore, confetti on achievements, and the staggered onboarding entrances.

## The blueprint: nine principles of a tactile app

282 partly meets two of the nine principles below (skeleton loading and one rolling counter) and misses the other seven. Instagram can't be reached from the environment where this guide was written, so the reel itself was not viewed. These nine are the standard set that micro-interaction showcases demonstrate.

Open question: which moments in the reel should 282 match exactly? Add them here and the haptics map can be lined up against them.

| Principle                          | What it looks like                                                                                            | 282 today                                                                                                                           |
| ---------------------------------- | ------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------- |
| Every touch answers at once        | A pressed element scales to about 0.96 within 100 ms; meaningful taps add a haptic                            | Material ripple only; one haptic call in 422 Dart files (`post_social_row.dart`)                                                    |
| The UI believes the user           | Optimistic updates: the heart fills on tap and rolls back, with an error haptic, if the request fails         | Like and follow wait for the network before the UI changes (`user_like_state.dart`, `current_user_follower_state.dart`)             |
| Haptics have a vocabulary          | Selection tick for choices, light for toggles, medium for commits, success and error patterns for outcomes    | `lightImpact` on like only; no success or error haptics anywhere                                                                    |
| Motion keeps continuity            | Shared-element (Hero) transitions, cross-fades instead of pops, animated list inserts and removals            | 0 Hero, 0 AnimatedSwitcher, 0 AnimatedList; bottom tabs swap instantly and rebuild, losing scroll position (`home_screen.dart`)     |
| Numbers move                       | Counters roll; progress bars fill when they appear                                                            | `AnimatedFlipCounter` used once (global completion count); like counts and munro totals are static text                             |
| Celebrations scale with the moment | A small burst for a like, a check-draw for bagging a munro, confetti plus a haptic pattern for an achievement | Confetti only in the achievements dialog; a successful climb post flashes a blank screen, then opens the review form                |
| Loading has shape                  | Skeletons that match the content; old content stays visible during a refresh                                  | Shimmer skeletons in 15 places (good); pull-to-refresh doesn't await and swaps the whole feed for skeletons (`feed_list_view.dart`) |
| Gestures feel physical             | Double-tap to like, swipe actions with a detent haptic, long-press with a medium impact                       | No double-tap, no swipe actions, one long-press (`review_list_tile.dart`)                                                           |
| Motion respects the user           | Honour the OS Reduce Motion setting; a Haptics switch in Settings                                             | Neither exists                                                                                                                      |

## Foundations to build first

Build five shared pieces first. After that, most screen changes below become a one-line call. Each piece sits where the repo's conventions already put shared code.

| Piece            | Where                                                                  | What it does                                                                                                                                                                                                                                                              | Replaces                                                                                                                    |
| ---------------- | ---------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------- |
| `AppHaptics`     | `lib/support/haptics.dart`, provided in `app_providers.dart`           | Seven semantic calls: `selection`, `light`, `medium`, `heavy`, `success`, `warning`, `error`. Silent when the Settings switch is off                                                                                                                                      | The raw `HapticFeedback.lightImpact()` in `post_social_row.dart`                                                            |
| Motion tokens    | `AppMotion` in `theme.dart`, read through a `context.motion` extension | Durations: `fast` 100 ms, `base` 200 ms, `slow` 320 ms, `celebrate` 600 ms. Curves: `standard` (easeOutCubic), `emphasised` (easeOutBack), `exit` (easeInCubic). Durations drop to zero when the phone's Reduce Motion (iOS) or Remove animations (Android) setting is on | Inline 150 ms and 200 ms durations in `custom_check_box.dart`, `filter_screen_area_group.dart` and `munro_list_screen.dart` |
| Semantic colours | `AppColors` in `theme.dart`, light and dark                            | `like`, `success`, `warning`, `danger`                                                                                                                                                                                                                                    | `Colors.redAccent` on the heart, `Colors.red` on destructive sheet items, `Colors.grey[400]` on image errors                |
| `PressableScale` | `lib/widgets/pressable_scale.dart`                                     | Scales its child to 0.96 and dims it to 85% while pressed, springs back on release. Purely visual: the button it wraps fires the haptic from onPressed                                                                                                                    | Nothing: a press shows only the Material ripple today                                                                       |
| Typed snackbar   | `custom_snack_bar.dart`                                                | `showSnackBar(context, message, type:, action:)` with `success`, `error` and `info` types: icon, colour, floating shape, matching haptic, optional Undo                                                                                                                   | The current plain one-line `SnackBar`                                                                                       |

Flutter's own `HapticFeedback` covers the whole vocabulary, so no new package is needed. Its `successNotification`, `warningNotification` and `errorNotification` use iOS notification haptics, and need Android API 30 or later ([source](https://github.com/flutter/flutter/blob/stable/packages/flutter/lib/src/services/haptic_feedback.dart)).

```dart
class AppHaptics {
  final SettingsState _settings;
  AppHaptics(this._settings);

  bool get _on => _settings.hapticsEnabled;

  void selection() { if (_on) HapticFeedback.selectionClick(); }
  void light() { if (_on) HapticFeedback.lightImpact(); }
  void medium() { if (_on) HapticFeedback.mediumImpact(); }
  void heavy() { if (_on) HapticFeedback.heavyImpact(); }
  void success() { if (_on) HapticFeedback.successNotification(); }
  void warning() { if (_on) HapticFeedback.warningNotification(); }
  void error() { if (_on) HapticFeedback.errorNotification(); }
}
```

`AppHaptics` is a provided service because it reads the haptics switch in `SettingsState`. Widgets reach it through `context.haptics`, a shortcut over the provider in `lib/extensions/app_haptics_extension.dart`. After an `await`, read it first (`final haptics = context.haptics;`), since the widget may be gone when the work finishes.

```dart
extension AppHapticsExtension on BuildContext {
  AppHaptics get haptics => read<AppHaptics>();
}
```

`AppMotion` follows the `AppColors` pattern. `theme.dart` holds a normal and a reduced set of tokens, and `context.motion` picks one, the way `context.colors` picks light or dark. Widgets read every motion token through it; code with no `BuildContext`, such as `RowHighlightSplash`, uses `AppMotion.normal`.

```dart
class AppMotion {
  final bool isReduced;

  const AppMotion._(this.isReduced);

  static const AppMotion normal = AppMotion._(false);
  static const AppMotion reduced = AppMotion._(true);

  Duration get fast => _duration(100);
  Duration get base => _duration(200);
  Duration get slow => _duration(320);
  Duration get celebrate => _duration(600);

  Curve get standard => Curves.easeOutCubic;
  Curve get emphasised => Curves.easeOutBack;
  Curve get exit => Curves.easeInCubic;

  Duration _duration(int ms) => isReduced ? Duration.zero : Duration(milliseconds: ms);
}
```

The extension sits in `lib/extensions/app_motion_extension.dart`, exported from `extensions.dart`:

```dart
extension AppMotionExtension on BuildContext {
  AppMotion get motion {
    final reduceMotion = View.of(this).platformDispatcher.accessibilityFeatures.reduceMotion;
    return reduceMotion || MediaQuery.disableAnimationsOf(this) ? AppMotion.reduced : AppMotion.normal;
  }
}
```

It reads two flags because each platform reports the setting its own way: Android's Remove animations sets `disableAnimations`, iOS Reduce Motion sets `reduceMotion`. Flutter 3.47 doesn't put the iOS flag on `MediaQuery`, so widgets pick up a change on their next rebuild. From Flutter 3.50, use `MediaQuery.reduceMotionOf(this)` instead.

`PressableScale` is a plain wrapper around any child, not a base class or mixin, so it also works on widgets the app doesn't own, like FilledButton. It listens to raw pointer events, so it never competes with the wrapped button's own tap handling. It dims as it scales: the press takes 100 ms, and the release animates back over 200 ms with a slight overshoot on the scale. Under Reduce Motion it keeps the dim but drops the scale. It lets go once the finger moves past touch slop, so a card in a scrolling list never stays pressed:

```dart
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';

class PressableScale extends StatefulWidget {
  final Widget child;
  final bool enabled;
  final double scale;
  final double pressedOpacity;

  const PressableScale({
    super.key,
    required this.child,
    this.enabled = true,
    this.scale = 0.96,
    this.pressedOpacity = 0.85,
  });

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _down = false;
  Offset? _origin;

  void _set(bool down) {
    if (_down != down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final motion = context.motion;
    final duration = _down ? motion.fast : motion.base;

    return Listener(
      onPointerDown: (event) {
        if (!widget.enabled) return;
        _origin = event.position;
        _set(true);
      },
      onPointerMove: (event) {
        if (_origin != null && (event.position - _origin!).distance > kTouchSlop) {
          _set(false);
        }
      },
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedOpacity(
        opacity: _down ? widget.pressedOpacity : 1,
        duration: duration,
        curve: motion.standard,
        child: AnimatedScale(
          scale: _down && !motion.isReduced ? widget.scale : 1,
          duration: duration,
          curve: _down ? motion.standard : motion.emphasised,
          child: widget.child,
        ),
      ),
    );
  }
}
```

Use the scale or the ripple on a surface, never both. Buttons, cards, chips and icon buttons get the scale and the dim, with no ripple and no Material pressed tint. That default tint is white at 10% on the filled buttons, so it lightens the emerald, and it fades in over 200 ms. In `theme.dart`, add `splashFactory: NoSplash.splashFactory` to each button style and clear the pressed tint. Leave `ThemeData.splashFactory` alone on Android, so list rows keep their ripple. On iOS it switches to a row highlight, set out under Platform differences below.

```dart
final _noPressedTint = WidgetStateProperty.resolveWith<Color?>(
  (states) => states.contains(WidgetState.pressed) ? Colors.transparent : null,
);

filledButtonTheme: FilledButtonThemeData(
  style: FilledButton.styleFrom(
    backgroundColor: AppColors.light.accent,
    foregroundColor: Colors.white,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    textStyle: textTheme.labelLarge,
    elevation: 0,
    splashFactory: NoSplash.splashFactory,
  ).copyWith(overlayColor: _noPressedTint),
),
```

Returning `null` for the other states keeps Material's default hover and focus highlights. The `InkWell` in `PrimaryIconButton` takes `splashFactory: NoSplash.splashFactory` and `highlightColor: Colors.transparent`.

Full-width rows (`ListTile`, settings rows, notification tiles) don't scale; they keep each platform's own press feedback. Size the scale to the element: 0.98 for full-width buttons, 0.96 for cards and standard buttons, 0.9 for icon buttons.

Then wire them into the shared widgets, where one edit reaches many screens:

- `PrimaryButton`, `SecondaryButton`, `CtaButton`, `PrimaryIconButton` and `SliverAppBarButton`: wrap in `PressableScale`, and add an optional `haptic` parameter beside the existing `analyticsEvent`.
- `CustomCheckbox`, `OptionListTile` and the filter chips: a `selection` tick, plus a check or dot that scales in.
- `showActionSheet`: a `warning` haptic when a destructive item is tapped.
- `HomeScreen` bottom bar: a `selection` tick on every tab change.
- `AppSettings`: a `hapticsEnabled` field (default on), with a switch on the Settings screen.

Three rules keep the haptics tasteful:

1. One haptic per gesture. Fire it on tap for toggles and commits, and on completion for anything the user waits for.
2. No haptics on scrolling, page pushes or typing.
3. Keep `success` and `error` for results the user waited on, such as a post uploading or a save failing.

### Platform differences

Buttons, cards and chips are 282's own design, so they press the same way on iOS and Android. Rows, sheets and dialogs are platform patterns people compare with their phone's own apps, so they follow the platform.

| Element                                      | iOS                                                            | Android                                     |
| -------------------------------------------- | -------------------------------------------------------------- | ------------------------------------------- |
| Buttons, cards, chips, icon buttons          | Scale and dim (`PressableScale`)                               | Same                                        |
| Full-width rows (`ListTile`, `InkWell` rows) | Grey highlight at full strength on tap, fading out over 200 ms | Material ripple (Flutter's default sparkle) |
| Bottom nav items                             | No ink                                                         | Ripple                                      |
| Action sheets, dialogs, back arrow           | iOS style, already split on `Platform.isIOS`                   | Material                                    |
| Page transitions, swipe back, overscroll     | Flutter adapts these itself                                    | Same                                        |
| Haptics                                      | Same `AppHaptics` calls                                        | Same calls; strength varies by phone        |

Set the iOS row highlight once, in `ThemeData`, so the 24 `ListTile`s in 11 files, and tiles built on them such as `OptionListTile`, need no changes. `RowHighlightSplash`, in `lib/support/row_highlight_splash.dart`, paints the highlight at full strength as soon as the row takes the tap, then fades it out.

`NoSplash` on its own falls short. In a scrolling list, Flutter waits up to 100 ms to tell a tap from a scroll, so a quick tap reaches the row only as the finger lifts. `InkWell`'s own highlight then starts a 200 ms fade-in and is removed at once, so the tap shows nothing.

```dart
import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/support/theme.dart';

class RowHighlightSplash extends InteractiveInkFeature {
  static const InteractiveInkFeatureFactory splashFactory = _RowHighlightSplashFactory();

  final TextDirection _textDirection;
  final RectCallback? _rectCallback;
  final BorderRadius _borderRadius;
  late final AnimationController _fade;

  RowHighlightSplash({
    required super.controller,
    required super.referenceBox,
    required super.color,
    required TextDirection textDirection,
    super.customBorder,
    RectCallback? rectCallback,
    BorderRadius? borderRadius,
    super.onRemoved,
  })  : _textDirection = textDirection,
        _rectCallback = rectCallback,
        _borderRadius = borderRadius ?? BorderRadius.zero {
    _fade = AnimationController(
      value: 1,
      duration: AppMotion.normal.base,
      vsync: controller.vsync,
    )
      ..addListener(controller.markNeedsPaint)
      ..addStatusListener((status) {
        if (status.isDismissed) dispose();
      });
    controller.addInkFeature(this);
  }

  @override
  void confirm() => _fade.reverse();

  @override
  void cancel() => _fade.reverse();

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  void paintFeature(Canvas canvas, Matrix4 transform) {
    final rect = _rectCallback?.call() ?? Offset.zero & referenceBox.size;
    final paint = Paint()..color = color.withValues(alpha: color.a * _fade.value);
    canvas.save();
    canvas.transform(transform.storage);
    if (customBorder != null) {
      canvas.drawPath(customBorder!.getOuterPath(rect, textDirection: _textDirection), paint);
    } else {
      canvas.drawRRect(_borderRadius.toRRect(rect), paint);
    }
    canvas.restore();
  }
}

class _RowHighlightSplashFactory extends InteractiveInkFeatureFactory {
  const _RowHighlightSplashFactory();

  @override
  InteractiveInkFeature create({
    required MaterialInkController controller,
    required RenderBox referenceBox,
    required Offset position,
    required Color color,
    required TextDirection textDirection,
    bool containedInkWell = false,
    RectCallback? rectCallback,
    BorderRadius? borderRadius,
    ShapeBorder? customBorder,
    double? radius,
    VoidCallback? onRemoved,
  }) {
    // Unbounded ink, such as bottom nav items, shows nothing on iOS.
    if (!containedInkWell) {
      return NoSplash.splashFactory.create(
        controller: controller,
        referenceBox: referenceBox,
        position: position,
        color: color,
        textDirection: textDirection,
        onRemoved: onRemoved,
      );
    }
    return RowHighlightSplash(
      controller: controller,
      referenceBox: referenceBox,
      color: color,
      textDirection: textDirection,
      customBorder: customBorder,
      rectCallback: rectCallback,
      borderRadius: borderRadius,
      onRemoved: onRemoved,
    );
  }
}
```

Add these to both themes in `theme.dart`, with `import 'dart:io';` at the top. The dark theme uses `AppColors.dark`.

```dart
splashFactory: Platform.isIOS ? RowHighlightSplash.splashFactory : null,
splashColor: Platform.isIOS ? AppColors.light.textPrimary.withValues(alpha: 0.12) : null,
highlightColor: Platform.isIOS ? Colors.transparent : null,
```

`null` keeps Flutter's default ripple on Android. The 282 buttons keep the `NoSplash` from their own themes, so on iOS this changes rows, tabs and plain `IconButton`s only.

## Haptics map: 25 moments to add

Twenty-five moments in 282 should give a haptic; today only the like button does. Rows run from the lightest haptic to the strongest. Tune the Haptic column on a real device; each cell is a dropdown.

| Moment                                                       | Haptic    | Where                                                                                                                                  | Note                                                      |
| ------------------------------------------------------------ | --------- | -------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------- |
| Bottom-nav tab change                                        | Selection | `nav/home_screen.dart`                                                                                                                 | A re-tap on the current tab scrolls it to the top instead |
| Top tabs change (feed, profile, followers, munro details)    | Selection | `feed_tab.dart`, `profile_screen.dart`, `followers_screen.dart`, `munro_details_tabs.dart`                                             | Fire on index change, not during the swipe                |
| Map marker selected                                          | Selection | `mapbox_map_screen.dart` (`handleMapTap`)                                                                                              | Only when a munro is actually selected                    |
| Explore panel snaps open or closed                           | Selection | `explore_tab.dart` (`SlidingUpPanel`)                                                                                                  | Use `onPanelOpened` and `onPanelClosed`                   |
| Filter chips and sort options                                | Selection | `filter_screen_area_group.dart`, `filter_screen_sort_options.dart`, `filter_screen_completed_group.dart`                               | One tick per change                                       |
| Settings options (units, appearance, map style, privacy)     | Selection | `widgets/option_list_tile.dart`                                                                                                        | One edit covers all four options screens                  |
| Star rating changes                                          | Selection | `star_rating_form_field.dart`                                                                                                          | One tick per star while dragging                          |
| Challenge goal minus and plus                                | Selection | `challenge_goal_selector.dart`                                                                                                         | Medium when the goal crosses a tier: 12, 24, 52, 100      |
| List and map view switch                                     | Selection | `bulk_munro_update_screen.dart`                                                                                                        |                                                           |
| Like, unlike, double-tap like                                | Light     | `post_social_row.dart`, `post_image_carousel.dart`                                                                                     | Fire with the optimistic heart fill                       |
| Checkbox toggles in the bulk log                             | Light     | `widgets/custom_check_box.dart`                                                                                                        | One edit covers both bulk list tiles                      |
| Save or unsave to a list                                     | Light     | `save_munro_bottom_sheet_tile.dart`                                                                                                    |                                                           |
| Follow or unfollow                                           | Light     | `follow_button.dart`, `user_trailing_button.dart`                                                                                      |                                                           |
| Send a comment                                               | Light     | `comment_input_field.dart`                                                                                                             |                                                           |
| Switch toggled (push notifications)                          | Light     | `notification_settings_screen.dart`                                                                                                    |                                                           |
| Link or email copied                                         | Light     | `munro_bottom_buttons.dart`, `munro_sliver_app_bar.dart`, `settings_screen.dart`, `contact_support.dart`                               | Pair with a "Copied" snackbar                             |
| Pull-to-refresh triggers                                     | Light     | The six `RefreshIndicator`s: feed, profile, notifications, comments, likes, saved                                                      | Fire inside `onRefresh`                                   |
| Long-press opens review actions                              | Medium    | `review_list_tile.dart`                                                                                                                | Add the same long-press to posts and comments             |
| Submit a climb post or bulk log                              | Medium    | `create_post_screen.dart`, `bulk_munro_update_screen.dart`                                                                             | Follow with Success or Error when the upload ends         |
| Achievement badge lands                                      | Heavy     | `achievements_completed_dialog.dart`                                                                                                   | Heavy with the badge pop, then Success with the confetti  |
| Munro bagged (post uploaded)                                 | Success   | `create_post_screen.dart` (status `loaded`)                                                                                            | The biggest moment in the app; see the posting flow below |
| Review posted, list created, goal set, bulk log saved        | Success   | `create_review_screen.dart`, `create_new_saved_list_widget.dart`, `create_munro_challenge_screen.dart`, `munro_completions_state.dart` | Pair with a success snackbar                              |
| Destructive choice (delete post, unbag munro, delete review) | Warning   | `action_sheet_menu.dart`, `confirmation_dialog.dart`                                                                                   | Only on the destructive item                              |
| Submit blocked by validation                                 | Warning   | `create_post_screen.dart` (`_munroError`), auth form fields                                                                            | Pair with a short shake of the field                      |
| A request failed after the user waited                       | Error     | `AuthErrorBanner` in `login_screen.dart`, the `MaterialBanner` in `create_post_screen.dart`, typed `showSnackBar`                      | Never for background loads                                |

Everything else stays silent: scrolling, opening screens, typing and background loads.

## Micro-interactions by feature

The biggest gaps sit in the three loops people repeat most: logging a climb, reacting in the feed, and saving munros. Each area below lists what to add, most important first, with the file to change.

### Logging a climb: the moment that matters most

A successful post shows a black "Uploading..." overlay, then a blank frame, then the review form. After the review, another blank frame drops the user on Explore. No step confirms that the munro was bagged.

- Replace the blank `SizedBox()` returned for `CreatePostStatus.loaded` (`create_post_screen.dart`) with a "Munro bagged" view. Add a check-draw animation, a Success haptic, and the user's total rolling up (say, 37 to 38 of 282) with `AnimatedFlipCounter`.
- Swap the full-screen `BlockingLoadingOverlay` for progress inside the Post button: label, then spinner, then check, through `AnimatedSwitcher`. Show "Uploading 2 of 4 photos" from the upload loop in `create_post_state.dart`.
- Offer the review as a choice on the success view ("Rate it" or "Done"), not an unannounced form.
- After the review (`create_review_screen.dart`), return to the munro or the feed with the new post highlighted, not to a reset Explore tab.
- If the climb unlocks an achievement, queue its confetti dialog after the success view so the two don't compete.

### Feed and posts

- Make likes optimistic (`user_like_state.dart`). Add the post to `_likedPosts` and bump the count before the request; on failure, roll back with an Error haptic. Today the heart fills only after the network replies, and a failed like throws.
- Animate the heart (`post_social_row.dart`): scale 1 to 1.3 to 1 on the `emphasised` curve, a colour fill, and a small burst on like only. Roll the count with `AnimatedFlipCounter`.
- Add double-tap to like on photos (`post_image_carousel.dart`): a large heart scales in over the image, then fades.
- Fade photos in. `fadeInDuration` is `Duration.zero` in `post_image_carousel.dart`, so photos pop over the placeholder; use `fast` (100 ms).
- Fix pull-to-refresh (`feed_list_view.dart`). `onRefresh` doesn't await the reload, so the spinner vanishes at once and the list flashes to skeletons. Await it and keep the current posts on screen.
- Stop the skeleton flash on every visit: tapping the Feed tab refetches both feeds (`home_screen.dart`). Refresh in the background instead.
- Delete with Undo. Deleting a post (`post_header_widget.dart`) removes it with no confirmation and no feedback. Animate the card out, show "Post deleted" with Undo, and call the server once the snackbar closes.

### Munro detail and Explore

- Make the tapped photo grow into the munro page's header, and shrink back into its card on return. Today the page arrives on top of the list and nothing on screen connects the two. Wrap the photo in `munro_card.dart`, `munro_summary_tile.dart` and `munro_sliver_app_bar.dart` in a `Hero`. The explore tab builds the map tile and the list cards at once, so give each its own tag (`'munro-${munro.id}-list'`, `'munro-${munro.id}-map'`) and pass it in `MunroScreenArgs`. Set `transitionOnUserGestures: true` so the photo follows the iOS back swipe, and wrap the header's `Hero` in `HeroMode(enabled: !context.motion.isReduced)`.
- Give `MunroCard` a press state. It uses a bare `GestureDetector`, so a tap shows nothing until the next screen appears; wrap it in `PressableScale`.
- Animate the bookmark fill on save (`munro_save_button.dart` and the app-bar bookmark). Then show "Saved to \<list name>" with a Change action.
- Map (`mapbox_map_screen.dart`): a Selection haptic and a short pulse on the chosen marker. The summary tile appears and disappears instantly; slide it up instead.
- Share (`munro_sliver_app_bar.dart`): the button waits for the Branch link with no feedback. Show a spinner in the button while the link is created.

### Profile and social

- Follow (`follow_button.dart`): the follower count changes at once, but the button flips only after the request. Flip the button optimistically too, and cross-fade "Follow" to "Following".
- Progress cards (`profile_munro_progress_card.dart`, `profile_challenge_card.dart`): fill the bars from zero on first view, and roll the "37 / 282" number.
- "Goal reached!" in `profile_challenge_card.dart` is plain text. Give it the success treatment once: a badge and a Success haptic.

### Comments

- `comment_input_field.dart`: dim the send button until there is text, then scale it to full. Light haptic on send.
- Insert the new comment at once at half opacity, settle it to full when saved, and scroll to it. Today a thin progress bar is the only feedback.

### Saved lists

- `save_munro_bottom_sheet_tile.dart`: toggle the tile at once with a check that scales in, then save in the background. Today each tap waits for the network.
- Deleting a list (`saved_list_header.dart`) happens straight from the action sheet with no confirmation. Add Undo, as for posts.

### Achievements and the annual challenge

- `achievements_completed_dialog.dart`: pop the badge in (scale 0.6 to 1, `emphasised`) with a Heavy haptic, then Success as the confetti fires. Add a Selection tick between badges.
- `challenge_goal_selector.dart`: a Selection tick per step, press-and-hold to repeat, and a rolling number. Cross-fade the motivational line when the goal crosses a tier.
- `challenge_detail_hero_card.dart` and `achievement_progress_card.dart`: animate the progress ring and bars from zero.

### Navigation and the app shell

- Bottom bar (`home_screen.dart`): a Selection haptic, a small bounce on the newly selected icon, and re-tap to scroll to top.
- Keep tabs alive. `_screens[_currentIndex]` rebuilds each tab, so switching away loses scroll position; use an `IndexedStack` or `PageStorageKey`s.
- Swipe down to close the full-screen photo viewer (`full_screen_photo_view.dart`), with the background fading as the photo moves.
- Long-press posts and comments to open their action sheet, as reviews already do, with a Medium haptic.

### Forms, auth and settings

- `AuthErrorBanner` in `login_screen.dart`: slide it in with an Error haptic and a short horizontal shake. Treat the munro validation error in `create_post_screen.dart` the same way.
- `OptionListTile`: the selection dot snaps between rows. Scale it in with a Selection tick.
- Add the Haptics switch to Settings, beside Appearance.

Onboarding already shows the target quality. `welcome_screen.dart` and `progress_screen.dart` stagger their entrances with `Interval` curves; reuse that pattern for the success view and achievement reveals.

## Loading, empty, error and success states

Success is the state 282 lacks most. Of 11 snackbar calls, only the survey's thank-you confirms that something worked. Errors come next: 16 screens show a failure as a bare line of text, with no way to retry.

| State            | Today                                                                                                                                                     | Change to                                                                                                                          | Where                                                                                                                                   |
| ---------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------- |
| First load       | Shimmer skeletons in 15 places (keep). Eight screens show `LoadingWidget` instead: a 128 px spinner over "Loading..."                                     | Skeletons shaped like the content. Where a spinner stays, delay it 300 ms so fast loads never flash it                             | `loading_widget.dart`; `explore_tab.dart`, `saved_tab.dart`, `settings_screen.dart`, `create_munro_challenge_screen.dart` and four more |
| Refresh          | The feed and notifications don't await `onRefresh`, so the spinner vanishes at once and the feed flashes to skeletons                                     | Await the reload, keep the old content visible, and fire a Light haptic as the refresh starts                                      | `feed_list_view.dart`, `notifications_screen.dart`                                                                                      |
| Blocking actions | A black 70% `BlockingLoadingOverlay` in 8 flows, including login, sign-up and review submit                                                               | Progress inside the pressed button for actions under about 2 s. Keep an overlay only for photo uploads, with a real count          | `blocking_loading_overlay.dart`; `login_screen.dart`, `signup_screen.dart`, `create_review_screen.dart`                                 |
| Errors           | 16 screens render `error.message` through `CenterText`; only the post form offers Try Again                                                               | An `ErrorState` widget: icon, message, and a Retry button that reruns the loader. Error haptic only when the user started the load | `profile_screen.dart`, `feed_list_view.dart`, `comments_screen.dart`, `saved_tab.dart` and 12 more                                      |
| Empty            | Designed empty states for the Pals feed, notifications, saved lists and user search (keep). The global feed and the followers lists show a plain sentence | An `EmptyState` widget: icon or illustration, one line, one action, such as "Find people to follow"                                | `feed_list_view.dart`, `followers_screen.dart`                                                                                          |
| Success          | Post delete, list delete and bulk log finish silently                                                                                                     | A typed success snackbar with a Success haptic: "12 munros added", "Saved to \<list name>", "Post deleted" with Undo               | `custom_snack_bar.dart`; `bulk_munro_update_screen.dart`, `saved_list_header.dart`, `post_header_widget.dart`                           |
| Snackbar style   | The default Material snackbar; `theme.dart` has no `snackBarTheme`                                                                                        | One themed, floating, rounded snackbar with an icon per type                                                                       | `theme.dart`                                                                                                                            |

Two silent failures belong in the same pass. `deletePost` doesn't await `deletePostWithUID`. The bulk log screen pops before `addBulkCompletions` finishes, and no screen ever reads that state's error. Either can fail without the user knowing.

## Roadmap: three phases

Ship in three phases, each finished by a check on a real device. Foundations come first because every later change calls them.

&#91;embedded content: roadmap · 3 phases, 2 gates\]

Phase 2 is highlighted because it holds the munro-bagged moment and the like loop. Move on to the next phase only once the current phase's check passes.

Rough estimate for one developer: Phase 1 takes two to three days, and Phases 2 and 3 about a week each. Run `flutter analyze` after each phase, and feel every haptic on both an iPhone and an Android phone on API 30 or later.

## Sources

- [Flutter `HapticFeedback` API, stable branch](https://github.com/flutter/flutter/blob/stable/packages/flutter/lib/src/services/haptic_feedback.dart)
- The 282 codebase at commit `b234f18`: all 422 Dart files under `lib/`
- [material_ui 1.3.0 package source](https://pub.dev/packages/material_ui/versions/1.3.0): `ink_well.dart`, `theme_data.dart`, `list_tile.dart`
