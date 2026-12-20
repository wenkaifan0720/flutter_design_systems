import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import 'actions.dart';
import 'common.dart';

/// A step of a [HologramBreadcrumb]'s trail.
///
/// {@category Navigation}
@immutable
class HologramCrumb {
  /// A step called [label] that [onPressed] goes back to.
  const HologramCrumb({required this.label, this.onPressed});

  /// Its name.
  final String label;

  /// Goes back to it; null for the page shown.
  final VoidCallback? onPressed;
}

/// Where a page sits: the trail of pages over it as links, the page shown
/// last in plain words.
///
/// {@category Navigation}
class HologramBreadcrumb extends StatelessWidget {
  /// A trail of [crumbs], the page shown last.
  const HologramBreadcrumb({super.key, required this.crumbs, this.style});

  /// The trail, from the top.
  final List<HologramCrumb> crumbs;

  /// Its style over [HologramThemeData.breadcrumbStyle]: `textStyle`,
  /// `foregroundColor` (the page shown), `iconColor` (the chevrons).
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([style, theme.breadcrumbStyle], const {});
    final words = theme.textTheme.body.merge(look.textStyle);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 6,
        runSpacing: 4,
        children: [
          for (final (i, crumb) in crumbs.indexed)
            // The chevron stays with the step it leads to.
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (i > 0) ...[
                  ExcludeSemantics(
                    child: IconTheme.merge(
                      data: IconThemeData(
                        color: look.iconColor ?? c.inkFaint,
                        size: hologramGlyphSize(context, 16),
                      ),
                      child: HologramTheme.glyph(context, RawGlyph.chevronEnd),
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: i < crumbs.length - 1 && crumb.onPressed != null
                      ? HologramLink(
                          Text(
                            crumb.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          onPressed: crumb.onPressed,
                          // A way back reads as a link, in the light; only
                          // the style's own words override it.
                          style: switch (look.textStyle) {
                            final own? => RawStyle(
                              textStyle: WidgetStatePropertyAll(own),
                            ),
                            null => null,
                          },
                        )
                      : Semantics(
                          selected: i == crumbs.length - 1,
                          child: Text(
                            crumb.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            // Where the reader is: strong, in the words' ink.
                            style: i == crumbs.length - 1
                                ? theme.textTheme.bodyStrong
                                      .merge(look.textStyle)
                                      .copyWith(
                                        color: look.foregroundColor ?? c.ink,
                                      )
                                : words.copyWith(color: c.inkMuted),
                          ),
                        ),
                ),
              ],
            ),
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

// A pagination's key: a quiet key, the current page lit.
class _PageKey extends StatelessWidget {
  const _PageKey({
    required this.states,
    required this.layers,
    required this.child,
    this.current = false,
  });

  final Set<WidgetState> states;
  final List<RawStyle?> layers;
  final bool current;
  final Widget Function(Color ink) child;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final lit = {...states, if (current) WidgetState.selected};
    final look = RawStyleOf(layers, lit);
    final off = states.contains(WidgetState.disabled);
    final ink = off
        ? c.inkFaint
        : (look.foregroundColor ?? (current ? c.ink : c.inkMuted));
    // A key as tall as the controls beside it; larger text, larger.
    final side = math.max(
      theme.controlHeight,
      MediaQuery.textScalerOf(context).scale(36),
    );
    return HologramSurface(
      kind: HologramSurfaceKind.segment,
      states: lit,
      color: look.sideColor,
      radius: 9,
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: side, minHeight: side),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Center(widthFactor: 1, child: child(ink)),
        ),
      ),
    );
  }
}

/// Pages of a list: the first and the last, the current one lit with its
/// neighbours, and steps to the page before and after. Narrow, the current
/// page stands alone between the ends. Built on ui_core's `RawPagination`.
///
/// {@category Navigation}
class HologramPagination extends StatelessWidget {
  /// [pageCount] pages, [page] shown (from 0).
  const HologramPagination({
    super.key,
    required this.page,
    required this.pageCount,
    required this.onPageChanged,
    this.semanticLabel,
    this.style,
  });

  /// The page shown, from 0.
  final int page;

  /// How many pages there are.
  final int pageCount;

  /// Called with the page chosen; null disables the keys.
  final ValueChanged<int>? onPageChanged;

  /// What a screen reader calls the pages.
  final String? semanticLabel;

  /// Its style over [HologramThemeData.paginationStyle]: `sideColor`,
  /// `foregroundColor` (per state), `textStyle`.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final l = RawWidgetsLocalizations.of(context);
    final layers = [style, theme.paginationStyle];
    final words = theme.textTheme.label.merge(
      RawStyleOf(layers, const {}).textStyle,
    );
    final key =
        math.max(
          theme.controlHeight,
          MediaQuery.textScalerOf(context).scale(36),
        ) +
        4;
    return LayoutBuilder(
      builder: (context, box) => RawPagination(
        page: page,
        count: pageCount,
        onChanged: onPageChanged,
        semanticLabel: semanticLabel,
        mouseCursor: hologramCursor(layers),
        // Nine keys where they fit; else seven, the current page alone
        // between the first and the last; else three, the current page
        // alone between the steps. Never a second line.
        window: box.maxWidth >= 9 * key
            ? const RawPageWindow()
            : box.maxWidth >= 7 * key
            ? const RawPageWindow(siblings: 0)
            : const RawPageWindow(
                siblings: 0,
                boundaries: 0,
                shape: RawPageWindowShape.compact,
              ),
        itemBuilder: (context, d) => d.item.isGap
            ? SizedBox(
                width: 24,
                child: Center(
                  child: Text('…', style: words.copyWith(color: c.inkFaint)),
                ),
              )
            : _PageKey(
                states: d.states,
                layers: layers,
                current: d.current,
                child: (ink) => Text(
                  l.formatDecimal(d.item.page! + 1),
                  maxLines: 1,
                  style: words.copyWith(color: ink),
                ),
              ),
        stepBuilder: (context, d) => _PageKey(
          states: d.states,
          layers: layers,
          child: (ink) => IconTheme.merge(
            data: IconThemeData(
              color: ink,
              size: hologramGlyphSize(context, 18),
            ),
            child: HologramTheme.glyph(
              context,
              d.step == RawPageStep.previous
                  ? RawGlyph.chevronStart
                  : RawGlyph.chevronEnd,
            ),
          ),
        ),
        layoutBuilder: (context, parts) => Wrap(
          spacing: 4,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [?parts.previous, ...parts.items, ?parts.next],
        ),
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

/// The steps of a task: each a ring on a line of light, the steps done lit
/// with a check, the current one lit at its edge, the steps to come faint.
///
/// {@category Navigation}
class HologramStepProgress extends StatelessWidget {
  /// [steps], [currentStep] the one under way (from 0).
  const HologramStepProgress({
    super.key,
    required this.steps,
    required this.currentStep,
    this.style,
  });

  /// The steps' names, in order.
  final List<String> steps;

  /// The step under way, from 0; [steps]' length when all are done.
  final int currentStep;

  /// Its style over [HologramThemeData.stepProgressStyle]: `sideColor` (the
  /// light), `textStyle` (the names).
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final l = RawWidgetsLocalizations.of(context);
    final look = RawStyleOf([style, theme.stepProgressStyle], const {});
    final names = theme.textTheme.caption.merge(look.textStyle);
    final side = MediaQuery.textScalerOf(context).scale(26);
    final lit = look.sideColor ?? c.light;
    // A step's half of the line to its neighbour: clear of its ring, met
    // by the neighbour's half at their columns' edge.
    Widget rule(bool done, {required bool before}) => Expanded(
      child: Container(
        height: done ? 2 : 1,
        margin: before
            ? const EdgeInsetsDirectional.only(end: 6)
            : const EdgeInsetsDirectional.only(start: 6),
        color: done ? lit : c.rule,
      ),
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, step) in steps.indexed)
            Expanded(
              child: Semantics(
                label: [
                  step,
                  l.positionLabel(i + 1, steps.length),
                ].join(l.listSeparator),
                selected: i == currentStep,
                excludeSemantics: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: side,
                      child: Row(
                        children: [
                          if (i > 0)
                            rule(i <= currentStep, before: true)
                          else
                            const Spacer(),
                          HologramSurface(
                            kind: i < currentStep
                                ? HologramSurfaceKind.box
                                : HologramSurfaceKind.control,
                            states: {
                              if (i < currentStep) WidgetState.selected,
                              if (i > currentStep) WidgetState.disabled,
                            },
                            color: look.sideColor,
                            radius: side / 2,
                            child: SizedBox.square(
                              dimension: side,
                              child: Center(
                                child: i < currentStep
                                    ? IconTheme.merge(
                                        data: IconThemeData(
                                          color: c.isNight ? c.ink : c.onSolid,
                                          size: side * 0.55,
                                        ),
                                        child: HologramTheme.glyph(
                                          context,
                                          RawGlyph.check,
                                        ),
                                      )
                                    : Text(
                                        l.formatDecimal(i + 1),
                                        style: names.copyWith(
                                          color: i == currentStep
                                              ? c.ink
                                              : c.inkFaint,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                          if (i < steps.length - 1)
                            rule(i < currentStep, before: false)
                          else
                            const Spacer(),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      step,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: names.copyWith(
                        color: i == currentStep
                            ? c.ink
                            : i < currentStep
                            ? c.inkMuted
                            : c.inkFaint,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('steps', steps.length))
      ..add(IntProperty('currentStep', currentStep));
  }
}

/// Which page of a carousel or an introduction shows: a row of points of
/// light, the shown one lit and longer. With [onPageChanged] each point is
/// a key to its page.
///
/// {@category Navigation}
class HologramPageDots extends StatelessWidget {
  /// [pageCount] points, [page] lit (from 0).
  const HologramPageDots({
    super.key,
    required this.pageCount,
    required this.page,
    this.onPageChanged,
    this.style,
  });

  /// How many pages there are.
  final int pageCount;

  /// The page shown, from 0.
  final int page;

  /// Called with the page chosen; null makes the dots a reading only.
  final ValueChanged<int>? onPageChanged;

  /// Its style over [HologramThemeData.pageDotsStyle]: `sideColor`.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final l = RawWidgetsLocalizations.of(context);
    final layers = [style, theme.pageDotsStyle];
    // Each point's room is its length and one gap; where they take a tap,
    // the gap is as wide as the reach a finger or a pointer needs round a
    // short point, so the gaps either side of the shown page's long point
    // are the others' and the row is centred on its points.
    final gap = onPageChanged == null
        ? 8.0
        : math.max(8.0, RawTapTargets.of(context).sizeOn().width - 6);
    Widget dot(int i, Set<WidgetState> states) {
      final on = i == page;
      final hot =
          states.contains(WidgetState.hovered) ||
          states.contains(WidgetState.focused) ||
          states.contains(WidgetState.pressed);
      final look = RawStyleOf(layers, {
        ...states,
        if (on) WidgetState.selected,
      });
      return SizedBox(
        width: (on ? 18 : 6) + gap,
        height: 14,
        child: Center(
          child: AnimatedContainer(
            duration: RawMotion.durationOf(
              theme.motion.state,
              mode: RawMotionScope.of(context),
            ),
            // A pointer or the keyboard's focus draws a point out longer,
            // inside its own room, so nothing beside it moves.
            width: on ? 18 : (hot ? 10 : 6),
            height: 6,
            // A point of light, lit through: the shown page's at full
            // strength, the others a dim plane in a rim (by night and by
            // day alike, at 3:1 or more against the room), a hover or
            // press bringing one up, the keyboard's focus its beam.
            child: HologramSurface(
              kind: HologramSurfaceKind.knob,
              color: look.sideColor,
              radius: 3,
              light: on
                  ? null
                  : HologramLight.of(
                      HologramSurfaceKind.knob,
                      {
                        WidgetState.selected,
                        if (states.contains(WidgetState.focused))
                          WidgetState.focused,
                      },
                      colors: theme.colors,
                      effects: theme.effects,
                    ).copyWith(
                      light: look.sideColor,
                      fill: states.contains(WidgetState.pressed)
                          ? 0.7
                          : hot
                          ? 0.5
                          : 0.28,
                      // By day an unlit point's ring still finds it on the
                      // page at 3:1: each is a key to its page.
                      edge: theme.colors.isNight ? 0.6 : 0.95,
                      bloom: 0.0,
                    ),
              states: {...states, if (on) WidgetState.selected},
            ),
          ),
        ),
      );
    }

    final change = onPageChanged;
    return Semantics(
      container: true,
      label: l.positionLabel(page + 1, pageCount),
      explicitChildNodes: change != null,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < pageCount; i++)
            change == null
                ? ExcludeSemantics(child: dot(i, const {}))
                : RawButton(
                    // The shown page's point stays a key among the others:
                    // a press on it changes nothing.
                    onPressed: i == page ? () {} : () => change(i),
                    semanticLabel: l.positionLabel(i + 1, pageCount),
                    semanticSelected: i == page,
                    excludeSemantics: true,
                    mouseCursor: hologramCursor(layers),
                    builder: (context, states, _) =>
                        RawTapTargetPadding(child: dot(i, states)),
                  ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('pageCount', pageCount))
      ..add(IntProperty('page', page));
  }
}
