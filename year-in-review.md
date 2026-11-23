# Year in Review — how it works

Branch: `claude/dreamy-gauss-drdr8r`

A story-style recap (tap or swipe through full-screen slides) of a user's year on the hills, ending with a summary card they can share as an image.

## Where users find it

- A gradient **"Your 2026 Year in Review"** card sits at the top of the user's **own** profile (`ProfileYearInReviewCard`). Other people's profiles never show it.
- It is visible from **1 December to 31 January**: the December window shows the year that is ending, and January shows the year just gone. The dates live in `YearInReviewAvailability`.
- **Dev builds always show it** for the current year, so you can test it now (`FlavorState.environment == AppEnvironment.dev`).
- Tapping the card pushes `YearInReviewScreen.route` with `YearInReviewScreenArgs(year:)`. `app_router.dart` creates a route-scoped `YearInReviewState`, the same pattern as `ProfileState`.

## Where the data comes from

The work is split so the database only does what the phone can't do cheaply.

### 1. Personal stats: worked out on the device (no new queries)

`YearInReviewCalculator.calculate(...)` (`lib/screens/year_in_review/helpers/`) is a pure function. It takes:

- `MunroCompletionState.munroCompletions` (already loaded at startup)
- `MunroState.munroList` (already loaded at startup)
- the user's achievements, used only to find the `annualGoal<year>` target

It returns a `YearInReview` model containing:

| Stat | How it's worked out |
|---|---|
| Total summits | Completions whose `dateTimeCompleted` (local time) falls in the year. Repeat climbs count. |
| New munros / old favourites | New = distinct munros in the year that hadn't been climbed before 1 Jan. Repeats = distinct munros minus new ones. |
| Bagged by year end | Distinct munros climbed up to the end of the year, out of 282 |
| Summit height | Sum of `meters` / `feet` over every summit in the year. This is the total of summit heights, not ascent. It's shown in the user's height units (`SettingsState.metricHeight`), with an Everest and Ben Nevis comparison. |
| Days on hill / active months | Distinct calendar days / months with at least one summit |
| Busiest month | Month with the most summits (monthly bar chart) |
| Biggest day | Calendar day with the most munros. Only shown if it's more than one. |
| Highest munro | Highest munro climbed that year |
| First / latest summit | Earliest and latest completions in the year |
| Top areas | Distinct munros per `area`, ranked, with progress against that area's total |
| Areas completed | Areas fully bagged by the end of the year but **not** before it started |
| Milestones | Total-count thresholds crossed during the year (1, 5, 10, 25, 50, 82, 100, 150, 182, 200, 250, 282), matching the existing achievements |
| Time on hill | Sum of `completionDuration`, counted **once per post**, because munros logged on one post share one duration |
| Challenge result | `annualTarget` from the `annualGoal<year>` achievement compared with total summits. This uses the same rule as `vu_user_achievement_progress`: all completions in the year count. |

### 2. Social and community stats: one new RPC

`YearInReviewRepository.getCommunityStats(year:)` calls `get_year_in_review(p_year)`, which returns one row:

- **About the caller:** posts, photos, and reviews created in the year; likes and comments received on their posts from other people; new followers; their own summit count.
- **About the community:** the number of people who logged a summit that year, total community summits, the most-climbed munro of the year, and the caller's percentile (the % of that year's climbers with fewer summits).

## The migration (not applied anywhere)

`supabase/migrations/20261123090000_year_in_review_rpc.sql`

- It is **`SECURITY DEFINER`** because the percentile and community totals have to count every user's completions, and RLS would hide most of those rows from the caller.
- It takes **no user-id parameter**. The caller is always `auth.jwt() ->> 'sub'`, the same identity convention as the existing feed RPCs. It returns only the caller's own counts plus anonymous totals, so nobody can use it to read another user's data.
- **Shadowed (test/review) accounts are excluded** from every count that involves other users.
- `search_path = ''`, `STABLE`, and an explicit `RETURNS TABLE` (no view dependency), matching `feed_keyset_rpcs`.
- `EXECUTE` is granted to `authenticated` only and revoked from `anon`/`PUBLIC`. That follows the explicit-grants approach in `20261025111350_explicit_data_api_grants.sql`.
- It adds an index on `munro_completions(date_time_completed)` (`CREATE INDEX IF NOT EXISTS`), because the community aggregate scans by year rather than by user.
- Year boundaries use **Europe/London** midnight.

**What I did on 282 Dev (read-only):** I inspected the schema, RLS policies, functions, indexes, and data volumes. I then ran the function's body as a plain `SELECT` for 2025, with `auth.jwt()` replaced by a sample user id. It returned 954 climbers, 12,580 summits, and munro 87 as the most climbed. That confirmed the SQL works against the real schema. **I created, altered, and applied nothing.**

To deploy: apply the migration to Dev, test it in the app, then apply it to Prod.

## The state (`YearInReviewState`)

`load(year:)`:

1. Errors if nobody is logged in.
2. Makes sure munros and completions are loaded, fetching them only if not already there.
3. Fetches achievements and the RPC **in parallel**. Each one is wrapped separately: if either fails, the failure is logged and the review still loads without that data. The social and community slides simply don't appear.
4. Runs the calculator and builds the slide list.
5. Tracks `year_in_review_opened`.

**Which slides appear (`slides`)**:

- No summits that year → only the **empty** slide, with a "Log past munros" button into the existing bulk-log flow.
- Otherwise: **intro → summits → height → busiest month → top areas → highlights → challenge** (only if a goal was set) **→ social** (only if the RPC loaded and there's any activity) **→ community** (only if the RPC loaded) **→ summary/share**.

Analytics, using new constants in `analytics_base.dart`:

- `year_in_review_opened` (`year`, `munros_logged`)
- `year_in_review_slide_viewed` (`year`, `slide_name`, `slide_index`): sent once per slide per open
- `year_in_review_shared` (`year`, `munros_logged`)

## The UI

- `YearInReviewScreen` is a full-screen `PageView`. Tapping the left 30% of the screen goes back, tapping anywhere else goes forward, and swiping also works. A progress bar (one segment per slide) and a close button sit at the top.
- Each slide is its own widget in `lib/screens/year_in_review/widgets/`, one widget per file, all exported through `widgets.dart`. `YearInReviewSlideView` maps each slide type to its widget.
- `YearInReviewSlideScrollView` centres a slide's content when it fits and makes it scroll on small phones.
- Big numbers count up with `animated_flip_counter`, which the app already uses, and scale down if they're too wide.
- **Theme:** new tokens in `theme.dart`, defined for both light and dark mode: `storyBackgroundStart`, `storyBackgroundEnd`, `storyText`, `storyTextMuted`, `storyHighlight`, `storySurface`. No colours are hard-coded in the widgets.

## Sharing

On the last slide, the summary card is wrapped in a `RepaintBoundary`. "Share my year" then:

1. renders the card to a PNG at 3× (`YearInReviewShareHelper`)
2. writes it to the temp directory
3. creates the app's Branch link through the existing `ShareState.createAppLink()`
4. opens the share sheet through `share_plus` with the image and the line "My 2026 on the hills with 282 – <link>"

If sharing fails, the error is logged and the user sees a snackbar.

## Tests

All 1,335 tests pass, including the new ones.

- `year_in_review_calculator_test.dart`: counts, new vs repeat munros, busiest month, biggest day, highest munro, first/latest summit, area ranking, areas completed this year vs earlier, milestones, time on hill counted once per post, challenge target lookup, and completions for unknown munros being ignored.
- `year_in_review_availability_test.dart`: the Dec/Jan window and the dev override.
- `year_in_review_state_test.dart`: load, the RPC failing, an empty year, not being logged in, and each slide being tracked once.
- `year_in_review_slides_test.dart`: renders **every slide on a 320×568 screen in light and dark mode** and fails on any overflow. It caught two real layout bugs, both fixed.

`flutter analyze` reports nothing for the new code.

## Not done / next steps

- **The UI has not been checked on a device or simulator.** Please run a dev build and step through it.
- Apply the migration to Dev, then Prod.
- Optional: a one-time startup overlay in December ("Your 2026 Year in Review is ready"), using the existing `OverlayIntentState`/`StartupOverlayPolicies`. It could also be a push notification.
- Optional: put the December–January window behind Remote Config instead of the constant in `YearInReviewAvailability`.
