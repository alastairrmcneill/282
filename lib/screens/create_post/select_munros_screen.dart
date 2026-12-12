import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/analytics/analytics.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/create_post/widgets/widgets.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/screens.dart';
import 'package:two_eight_two/support/app_haptics.dart';
import 'package:two_eight_two/widgets/widgets.dart';

// Reusable Munro Card Component
class TestMunroCard extends StatelessWidget {
  final Munro munro;
  final bool isSelected;
  final bool isMain;
  final VoidCallback? onTap;

  const TestMunroCard({
    super.key,
    required this.munro,
    this.isSelected = false,
    this.isMain = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    Color backgroundColor = isSelected || isMain ? colors.accent.withValues(alpha: 0.12) : colors.surface;
    Color borderColor = isMain
        ? colors.accent.withValues(alpha: 0.4)
        : isSelected
            ? colors.accent.withValues(alpha: 0.6)
            : colors.border;

    return Material(
      color: backgroundColor,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: borderColor, width: 1),
        borderRadius: BorderRadius.circular(8),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap == null
            ? null
            : () {
                onTap!();
                context.read<AppHaptics>().selection();
              },
        child: Container(
          height: 70,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      munro.name,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        color: colors.textPrimary,
                      ),
                    ),
                    Text(
                      "${munro.area} - ${munro.meters}m",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: colors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              if (isMain)
                IgnorePointer(
                  child: CustomCheckbox(value: true, onChanged: (_) {}),
                )
              else
                CustomCheckbox(
                  value: isSelected,
                  onChanged: (value) {
                    if (onTap != null) onTap!();
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// Section Header Component
class SectionHeader extends StatelessWidget {
  final String text;

  const SectionHeader({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: context.colors.textPrimary,
      ),
    );
  }
}

class SelectMunrosScreenArgs {
  final Munro mainMunro;

  SelectMunrosScreenArgs({required this.mainMunro});
}

class SelectMunrosScreen extends StatefulWidget {
  const SelectMunrosScreen({super.key, required this.mainMunro});
  final Munro mainMunro;
  static const String route = '/posts/select-munros';

  @override
  State<SelectMunrosScreen> createState() => _SelectMunrosScreenState();
}

class _SelectMunrosScreenState extends State<SelectMunrosScreen> {
  bool _expanded = false;
  bool _hiding = false;

  @override
  Widget build(BuildContext context) {
    final munroState = context.read<MunroState>();
    final createPostState = context.watch<CreatePostState>();

    List<Munro> commonlyClimbedWith = munroState.munroList
        .where((munro) => widget.mainMunro.commonlyClimbedWith.map((e) => e.climbedWithId).contains(munro.id))
        .toList();

    List<Munro> otherMunros = munroState.munroList
        .where((munro) => munro.id != widget.mainMunro.id && !commonlyClimbedWith.map((e) => e.id).contains(munro.id))
        .toList();

    var selectedMunroIds = createPostState.selectedMunroIds;

    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Climbed Together?',
          style: textTheme.headlineMedium,
        ),
        centerTitle: true,
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, _expanded ? 0 : 16),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Select any munros you climbed with ${widget.mainMunro.name}',
                    style: textTheme.titleSmall?.copyWith(color: context.colors.textSubtitle),
                  ),
                  const SizedBox(height: 16),

                  // Main Munro Card
                  TestMunroCard(
                    munro: widget.mainMunro,
                    isMain: true,
                  ),
                  const SizedBox(height: 24),

                  // Often Climbed Together Section
                  if (commonlyClimbedWith.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: SectionHeader(text: 'Often Climbed Together'),
                    ),
                    ...commonlyClimbedWith.map((munro) {
                      bool selected = selectedMunroIds.contains(munro.id);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: TestMunroCard(
                          munro: munro,
                          isSelected: selected,
                          onTap: () {
                            if (selected) {
                              createPostState.removeMunro(munro.id);
                            } else {
                              createPostState.addMunro(munro.id);
                            }
                          },
                        ),
                      );
                    }),
                    const SizedBox(height: 12),
                  ],

                  OtherMunrosToggle(
                    expanded: _expanded && !_hiding,
                    onExpand: () {
                      context.read<AppHaptics>().selection();
                      setState(() => _expanded = true);
                    },
                    onHide: () {
                      context.read<AppHaptics>().selection();
                      setState(() => _hiding = true);
                    },
                  ),
                ],
              ),
            ),
          ),
          if (_expanded)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              sliver: SliverAnimatedOpacity(
                opacity: _hiding ? 0 : 1,
                duration: const Duration(milliseconds: 200),
                onEnd: () {
                  if (_hiding) {
                    setState(() {
                      _hiding = false;
                      _expanded = false;
                    });
                  }
                },
                sliver: SliverList.builder(
                  itemCount: otherMunros.length,
                  itemBuilder: (context, index) {
                    final munro = otherMunros[index];
                    bool selected = selectedMunroIds.contains(munro.id);
                    return StaggeredEntrance(
                      index: index,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: TestMunroCard(
                          munro: munro,
                          isSelected: selected,
                          onTap: () {
                            if (selected) {
                              createPostState.removeMunro(munro.id);
                            } else {
                              createPostState.addMunro(munro.id);
                            }
                          },
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: context.colors.background,
          border: Border(
            top: BorderSide(color: context.colors.divider, width: 1),
          ),
        ),
        child: BottomButtonBar(
          child: PrimaryButton(
            onPressed: () {
              context.read<Analytics>().track(AnalyticsEvent.createPostMunrosSelected, props: {
                AnalyticsProp.munroId: widget.mainMunro.id,
                AnalyticsProp.commonlyClimbedWithCount: commonlyClimbedWith.length,
                AnalyticsProp.selectedMunroCount: createPostState.selectedMunroIds.length,
              });
              Navigator.of(context).pushNamed(CreatePostScreen.route);
            },
            child: const Text(
              'Continue',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
