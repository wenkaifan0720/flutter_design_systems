/// Studio's wayfinding: [StudioBreadcrumb] (the way here, printed on the
/// metal), [StudioPagination] (a page readout between two keys, as a track
/// selector), [StudioStepProgress] (lamps along an engraved line) and
/// [StudioPageDots] (a row of small lamps).
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'component_themes.dart';
import 'button.dart';
import 'parts/control_light.dart';
import 'parts/strip.dart';
import 'surface.dart';
import 'theme.dart';
import 'words.dart';
import 'lettering.dart';
import 'glyphs.dart';
import 'pointer_light.dart';

/// One place in a [StudioBreadcrumb].
///
/// ```dart
/// StudioCrumb(Text('Library'), onPressed: () => go(library))
/// ```
@immutable
class StudioCrumb {
  /// A crumb reading [label]; [onPressed] goes there (null for where you
  /// are).
  const StudioCrumb(this.label, {this.onPressed});

  /// Its text.
  final Widget label;

  /// Goes there; null for the page you are on.
  final VoidCallback? onPressed;
}

/// The way here: each place printed in the legend's colour, a small engraved
/// chevron between them, the last (where you are) heavier and not a key.
/// A place you can go back to sinks a recess under its text when pressed.
///
/// Reads [style]'s `foreground` and `textStyle`, then
/// [StudioComponentThemes.breadcrumb].
///
/// ```dart
/// StudioBreadcrumb(crumbs: [StudioCrumb(Text('Library'), onPressed: back), const StudioCrumb(Text('Season 2'))])
/// ```
class StudioBreadcrumb extends StatelessWidget {
  /// A breadcrumb over [crumbs].
  const StudioBreadcrumb({super.key, required this.crumbs, this.style});

  /// The places, first to last.
  final List<StudioCrumb> crumbs;

  /// Its style, over [StudioComponentThemes.breadcrumb].
  ///
  /// Reads only `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`,
  /// `depth`, `shadows`, `tapTargetSize`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: RawChipGroup(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: StudioSpacing.tight,
        children: [
          for (final (i, crumb) in crumbs.indexed) ...[
            if (i > 0)
              ExcludeSemantics(
                child: StudioGlyph(
                  RawGlyph.chevronEnd,
                  size:
                      RawStyleOf([
                        style,
                        theme.components.breadcrumb,
                      ], const {}).iconSize ??
                      StudioIconSizes.small,
                  color: c.legendMuted,
                ),
              ),
            if (i == crumbs.length - 1 || crumb.onPressed == null)
              Semantics(
                // The page you are on.
                selected: i == crumbs.length - 1,
                child: Padding(
                  padding:
                      RawStyleOf(
                        [style, theme.components.breadcrumb],
                        const {WidgetState.selected},
                      ).padding(Directionality.of(context)) ??
                      const EdgeInsets.symmetric(
                        horizontal: StudioSpacing.hair,
                      ),
                  child: StudioSlotText(
                    crumb.label,
                    style:
                        RawStyleOf(
                          [style, theme.components.breadcrumb],
                          const {WidgetState.selected},
                        ).text(
                          theme.textTheme.secondary.copyWith(
                            color: c.legend,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                  ),
                ),
              )
            else
              RawButton(
                onPressed: crumb.onPressed,
                semanticLabel: studioPlainText(crumb.label),
                excludeSemantics: true,
                role: RawButtonRole.link,
                builder: (context, states, _) {
                  final layered = RawStyleOf([
                    style,
                    theme.components.breadcrumb,
                  ], states);
                  return RawTapTargetPadding(
                    minSize: studioMinTapTargetSize(
                      context,
                      layered.tapTargetSize,
                    ),
                    child: AnimatedStudioSurface(
                      style: layered,
                      states: states,
                      // An app's outline, line, relief and shadows on the
                      // recess a press shows.
                      decoration: layered.frameOn(
                        c.recessDecoration.copyWith(
                          radius: theme.radiusSmall,
                          presence: states.contains(WidgetState.pressed)
                              ? 1
                              : 0,
                          focus: studioEdgeLight(c, states),
                        ),
                      ),
                      child: Padding(
                        padding:
                            layered.padding(Directionality.of(context)) ??
                            const EdgeInsets.symmetric(
                              horizontal: StudioSpacing.hair,
                            ),
                        child: StudioSlotText(
                          crumb.label,
                          style: layered.text(
                            theme.textTheme.secondary.copyWith(
                              color: layered.foregroundColor ?? c.legendMuted,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('crumbs', crumbs.length));
  }
}

/// Pages, as a player picks a track: a key back, the page and the count in
/// a readout (`03 / 12`), a key on. A key at an end goes dark.
///
/// [page] counts from 1. A null [onChanged] disables it.
///
/// ```dart
/// StudioPagination(page: page, pageCount: 12, onChanged: (p) => setState(() => page = p))
/// ```
class StudioPagination extends StatelessWidget {
  /// Pages at [page] of [pageCount].
  const StudioPagination({
    super.key,
    required this.page,
    required this.pageCount,
    required this.onChanged,
    this.semanticLabel,
    this.style,
  }) : assert(pageCount > 0),
       assert(page >= 1 && page <= pageCount);

  /// Its style, over [StudioComponentThemes.pagination].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`,
  /// `shadows`, `backgroundBuilder` and `foregroundBuilder`.
  final StudioStyle? style;

  /// The page shown, from 1.
  final int page;

  /// How many pages there are.
  final int pageCount;

  /// Called with the page to show; null disables it.
  final ValueChanged<int>? onChanged;

  /// What a screen reader calls the readout; when null, the localized
  /// [StudioLocalizations.paginationLabel] ("Page").
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.pagination,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final change = onChanged;
    final width = '$pageCount'.length.clamp(2, 4);
    // Zero-padded figures in the reader's digits, ungrouped.
    String two(int n) => [
      for (final d in n.toString().padLeft(width, '0').codeUnits)
        words.formatDecimal(d - 0x30),
    ].join();
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return StudioStrip(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          StudioIconButton(
            icon: Transform.flip(
              flipX: rtl,
              child: const Icon(LucideIcons.skipBack),
            ),
            tooltip: words.previousPageTooltip,
            onPressed: change != null && page > 1
                ? () => change(page - 1)
                : null,
          ),
          const SizedBox(width: StudioSpacing.small),
          Semantics(
            label:
                semanticLabel ??
                StudioLocalizations.of(context).paginationLabel,
            value: words.positionLabel(page, pageCount),
            liveRegion: true,
            excludeSemantics: true,
            child: StudioReadout(
              '${two(page)} / ${two(pageCount)}',
              minWidth: 96,
            ),
          ),
          const SizedBox(width: StudioSpacing.small),
          StudioIconButton(
            icon: Transform.flip(
              flipX: rtl,
              child: const Icon(LucideIcons.skipForward),
            ),
            tooltip: words.nextPageTooltip,
            onPressed: change != null && page < pageCount
                ? () => change(page + 1)
                : null,
          ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('page', page))
      ..add(IntProperty('pageCount', pageCount));
  }
}

/// Steps along an engraved line, each a lamp with its name printed under
/// it: the steps done lit, the [currentStep] one lit with a ring round it and
/// its name heavier, the ones to come dark. Read to a screen reader as
/// "Step 2 of 3, Details".
///
/// ```dart
/// StudioStepProgress(steps: const [Text('Record'), Text('Edit'), Text('Publish')], currentStep: 1)
/// ```
class StudioStepProgress extends StatelessWidget {
  /// Progress through [steps], at [currentStep] (from 0).
  const StudioStepProgress({
    super.key,
    required this.steps,
    required this.currentStep,
    this.style,
  });

  /// Its style, over [StudioComponentThemes.stepProgress].
  ///
  /// `depth` doesn't apply: the steps stand on no surface of their own, and the lit run between them glows rather than stands.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`,
  /// `shadows`, `backgroundBuilder` and `foregroundBuilder`.
  final StudioStyle? style;

  /// The steps' names, in order: each a [Text] or any widget.
  final List<Widget> steps;

  /// The step you are on, from 0.
  final int currentStep;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.stepProgress,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    assert(steps.length > 1, 'A step progress has two steps or more.');
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    return Semantics(
      container: true,
      label: [
        StudioLocalizations.of(context).stepOf(currentStep + 1, steps.length),
        studioPlainText(steps[currentStep.clamp(0, steps.length - 1)]) ?? '',
      ].join(RawWidgetsLocalizations.of(context).listSeparator),
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final n = steps.length;
          return Stack(
            children: [
              // The engraved line from the first lamp to the last, lit as
              // far as the current step.
              Positioned(
                top: 8,
                left: 0,
                right: 0,
                child: FractionallySizedBox(
                  widthFactor: (n - 1) / n,
                  child: Stack(
                    children: [
                      Container(height: 2, color: c.groove),
                      Container(
                        height: 1,
                        margin: const EdgeInsets.only(top: StudioSpacing.hair),
                        color: c.edgeLight,
                      ),
                      FractionallySizedBox(
                        alignment: AlignmentDirectional.centerStart,
                        widthFactor: (currentStep / (n - 1)).clamp(0.0, 1.0),
                        child: Container(
                          height: 2,
                          decoration: BoxDecoration(
                            color: c.indicator,
                            boxShadow: [
                              BoxShadow(
                                color: c.indicator.withValues(alpha: 0.5),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (i, name) in steps.indexed)
                    Expanded(
                      child: Column(
                        children: [
                          SizedBox.square(
                            dimension: 18,
                            child: Center(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: i == currentStep
                                        ? c.indicator.withValues(alpha: 0.7)
                                        : c.indicator.withValues(alpha: 0),
                                    width: 1.5,
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(
                                    StudioMetrics.lip,
                                  ),
                                  child: StudioLamp(
                                    on: i <= currentStep,
                                    size: 10,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: StudioSpacing.small),
                          StudioSlotText(
                            name,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.caption.copyWith(
                              color: i <= currentStep
                                  ? c.legend
                                  : c.legendMuted,
                              fontWeight: i == currentStep
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<Widget>('steps', steps))
      ..add(IntProperty('current', currentStep));
  }
}

/// Where you are among pages: a row of small lamps, the current one lit.
/// Given [onChanged], each lamp is a key (a target at the minimum tap target round it) that goes
/// to its page.
///
/// ```dart
/// StudioPageDots(count: 4, index: page, onChanged: goTo)
/// ```
class StudioPageDots extends StatelessWidget {
  /// [count] lamps, [index] lit.
  const StudioPageDots({
    super.key,
    required this.count,
    required this.index,
    this.onChanged,
    this.style,
  });

  /// Its style, over [StudioComponentThemes.pageDots].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`,
  /// `shadows`, `tapTargetSize`, `backgroundBuilder` and `foregroundBuilder`.
  final StudioStyle? style;

  /// How many pages.
  final int count;

  /// The page shown, from 0.
  final int index;

  /// Goes to a page; null makes the lamps a readout only.
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.pageDots,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final change = onChanged;
    return Semantics(
      container: true,
      value: words.positionLabel(index + 1, count),
      excludeSemantics: change == null,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < count; i++)
            change == null
                ? Padding(
                    padding: const EdgeInsets.all(StudioSpacing.tight + 2),
                    child: StudioLamp(on: i == index, size: 8),
                  )
                : RawButton(
                    onPressed: () => change(i),
                    semanticLabel: words.positionLabel(i + 1, count),
                    selected: i == index,
                    semanticSelected: i == index,
                    builder: (context, states, _) {
                      final theme = StudioTheme.of(context);
                      final c = theme.colors;
                      return RawTapTargetPadding(
                        minSize: studioMinTapTargetSize(
                          context,
                          RawStyleOf([
                            style,
                            theme.components.pageDots,
                          ], states).tapTargetSize,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(
                            StudioSpacing.tight + 2,
                          ),
                          // The lamp lights itself: its lens warms with
                          // the keyboard on it, and a soft glow falls off
                          // round it (fainter under a pointer). No ring.
                          child: _DotGlow(
                            color: states.contains(WidgetState.pressed)
                                ? c.focusRing
                                : studioEdgeLight(c, states),
                            child: StudioControlLamp(
                              on: i == index,
                              states: states,
                              size: 8,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('count', count))
      ..add(IntProperty('index', index));
  }
}

// A page dot's own glow, eased to [color].
class _DotGlow extends StatelessWidget {
  const _DotGlow({required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<Color?>(
    // The lamp's own light, at the strength asked for.
    tween: ColorTween(
      end: studioFocusLight(StudioTheme.of(context).colors)
          .withValues(alpha: color.a),
    ),
    duration: RawMotionPolicy.of(context).reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 140),
    builder: (context, lit, child) => DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: lit == null || lit.a == 0
            ? null
            : [
                // A glow that falls off round the lit lens: not a ring.
                BoxShadow(
                  color: lit.withValues(alpha: lit.a * 0.8),
                  blurRadius: 9,
                  spreadRadius: 1,
                ),
              ],
      ),
      child: child,
    ),
    child: child,
  );
}
