/// Claymorphism's breadcrumb, pagination, step progress, page dots, menu bar
/// and command palette.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'actions.dart' show ClayLink;
import 'button.dart';
import 'fonts.dart';
import 'localizations.dart';
import 'route_theme.dart';
import 'shared/glyph_slot.dart';
import 'shared/corners.dart';
import 'shared/entry_parts.dart';
import 'shared/menu.dart';
import 'shared/words_fit.dart';
import 'popovers.dart' show ClayMenuItem;
import 'select.dart' show ClayMenuReveal;
import 'surface.dart';
import 'theme.dart';
import 'shared/slot.dart';
import 'shared/mound.dart';

/// A page in a [ClayBreadcrumb].
@immutable
class ClayCrumb {
  /// A page with [label]; the last one, where the user is, has no [onPressed].
  const ClayCrumb({required this.label, this.onPressed});

  /// Its label.
  final Widget label;

  /// Called when it is pressed; null for the page the user is on.
  final VoidCallback? onPressed;
}

/// The path to this page, with a link for each page above it. The last one is
/// this page.
///
/// ```dart
/// ClayBreadcrumb(crumbs: [ClayCrumb(label: const Text('Habits'), onPressed: () {}), const ClayCrumb(label: Text('Drink water'))])
/// ```
class ClayBreadcrumb extends StatelessWidget {
  /// A breadcrumb with [crumbs].
  const ClayBreadcrumb({super.key, required this.crumbs, this.style});

  /// The pages, from the first to this one.
  final List<ClayCrumb> crumbs;

  /// The style; it overrides [ClayThemeData.breadcrumbStyle]. Uses only
  /// `foregroundColor`, for this page, and `textStyle`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.breadcrumbStyle], const {});
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: RawTapTargetScope(
        // An arrow stands as far from a short step as from a long one.
        targets: RawTapTargets.of(context).inLine,
        child: RawChipGroup(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: ClaySpacing.tight,
          children: [
            for (final (i, crumb) in crumbs.indexed) ...[
              if (i > 0)
                IgnorePointer(
                  child: ExcludeSemantics(
                    child: clayGlyph(
                      context,
                      RawGlyph.chevronEnd,
                      size: 16,
                      color: c.textSecondary,
                    ),
                  ),
                ),
              if (i < crumbs.length - 1 && crumb.onPressed != null)
                ClayLink(
                  RawCapCenter(
                    capHeightFactor: theme.capHeightFactor,
                    child: crumb.label,
                  ),
                  onPressed: crumb.onPressed,
                )
              else
                Semantics(
                  // The place the reader is: said as the current page.
                  selected: i == crumbs.length - 1,
                  child: Padding(
                    // The room a link has beside its words.
                    padding: const EdgeInsets.symmetric(
                      horizontal: ClaySpacing.tight,
                    ),
                    child: claySlot(
                      crumb.label,
                      theme.textTheme.body
                          .copyWith(
                            color: layered.foregroundColor ?? c.text,
                            fontWeight: FontWeight.w600,
                            fontVariations: clayWeight(FontWeight.w600),
                          )
                          .merge(layered.textStyle),
                      (w, s) => RawCapCenter(
                        capHeightFactor: theme.capHeightFactor,
                        child: Text(w, style: s),
                      ),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('crumbs', crumbs.length));
  }
}

/// The pages that a [ClayPagination] shows: the first and the last one, [page]
/// and those beside it. Null is for a gap.
// The pages a bar shows: the first, the last, the current one with
// [siblings] either side, and a gap (null) for each run left out; always
// 2 × [siblings] + 5 places, or every page when there are no more.
List<int?> _pagesShown(int page, int count, {int siblings = 1}) {
  final places = 2 * siblings + 5;
  if (count <= places) return [for (var i = 1; i <= count; i++) i];
  final run = places - 2;
  final from = math.max(page - siblings, 1);
  final to = math.min(page + siblings, count);
  if (from <= 3) {
    return [for (var i = 1; i <= run; i++) i, null, count];
  }
  if (to >= count - 2) {
    return [1, null, for (var i = count - run + 1; i <= count; i++) i];
  }
  return [1, null, for (var i = from; i <= to; i++) i, null, count];
}

/// Buttons for the previous and the next page, for the first and the last one,
/// and for those round the current one.
///
/// ```dart
/// ClayPagination(page: 3, pageCount: 12, onPageChanged: (page) {})
/// ```
class ClayPagination extends StatelessWidget {
  /// A pagination at [page] of [pageCount].
  const ClayPagination({
    super.key,
    required this.page,
    required this.pageCount,
    required this.onPageChanged,
    this.style,
  }) : assert(pageCount >= 1),
       assert(page >= 1 && page <= pageCount);

  /// The current page; the first one is 1.
  final int page;

  /// The number of pages.
  final int pageCount;

  /// Called with the page to show; null disables it.
  final ValueChanged<int>? onPageChanged;

  /// The style; it overrides [ClayThemeData.paginationStyle]. `backgroundColor`
  /// is for the current page.
  ///
  /// Doesn't use `iconSize`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final side = theme.controlHeight - 8;
    Widget arrow(bool next) {
      final to = next ? page + 1 : page - 1;
      final can = to >= 1 && to <= pageCount && onPageChanged != null;
      return ClayIconButton.plain(
        onPressed: can ? () => onPageChanged!(to) : null,
        tooltip: next ? words.nextPageTooltip : words.previousPageTooltip,
        icon: clayGlyph(
          context,
          next ? RawGlyph.chevronEnd : RawGlyph.chevronStart,
        ),
      );
    }

    // Each page takes a finger's tap: its key a little wider than its face.
    // Where seven places do not fit beside the arrows (a phone), the bar
    // keeps the first, the current and the last page.
    final key = side + 4;
    final ends = 2 * theme.controlHeight + 2 * ClaySpacing.tight + 4;
    // The groove in the style's outline, line, depth and shadows; the keys
    // keep to its corners less their inset (family rule 8).
    final frame = RawStyleOf([style, theme.paginationStyle], const {});
    final groove = clayStyledDecoration(
      ClaySurfaceDecoration.well(
        c,
        color: Color.lerp(c.well, c.track, 0.25),
        radius: theme.controlHeight / 2,
      ),
      theme,
      frame,
      RawCorner.full,
    );
    return LayoutBuilder(
      builder: (context, box) => Semantics(
        container: true,
        explicitChildNodes: true,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            arrow(false),
            const SizedBox(width: ClaySpacing.tight),
            Flexible(
              child: SizedBox(
                height: theme.controlHeight,
                child: ClaySurface(
                  decoration: groove,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: ClaySpacing.hairline,
                    ),
                    // No scrollbar over the pages, as over a strip of tabs.
                    child: ScrollConfiguration(
                      behavior: ScrollConfiguration.of(context)
                          .copyWith(scrollbars: false),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        clipBehavior: Clip.none,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (final p in _pagesShown(
                              page,
                              pageCount,
                              siblings: box.maxWidth - ends >= 7 * key ? 1 : 0,
                            ))
                              p == null
                                  ? SizedBox(
                                      width: side * 0.75,
                                      child: Center(
                                        child: Text(
                                          '…',
                                          style: theme.textTheme.body
                                              .merge(frame.textStyle)
                                              .copyWith(color: c.textSecondary),
                                        ),
                                      ),
                                    )
                                  : _PageKey(
                                      key: ValueKey(p),
                                      label: Text(words.formatDecimal(p)),
                                      current: p == page,
                                      side: side,
                                      // The current page stays a key among
                                      // its neighbours (MUI's and USWDS's
                                      // pagination keep it so): said as the
                                      // current page, the same click, and a
                                      // press on it changes nothing.
                                      onPressed: onPageChanged == null
                                          ? null
                                          : p == page
                                          ? () {}
                                          : () => onPageChanged!(p),
                                      semanticLabel: ClayLocalizations.of(
                                        context,
                                      ).pageLabel(p, pageCount),
                                      style: style,
                                      groove: groove,
                                    ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: ClaySpacing.tight),
            arrow(true),
          ],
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

class _PageKey extends StatelessWidget {
  const _PageKey({
    super.key,
    required this.label,
    required this.current,
    required this.side,
    required this.onPressed,
    required this.semanticLabel,
    required this.style,
    required this.groove,
  });

  // The groove the key stands in, whose corners it keeps to.
  final ClaySurfaceDecoration groove;

  final Widget label;
  final bool current;
  final double side;
  final VoidCallback? onPressed;
  final String semanticLabel;
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      semanticSelected: current,
      // A bar turned off still says which page is the current one.
      enabled: onPressed != null || current,
      builder: (context, states, _) {
        final layered = RawStyleOf(
          [style, theme.paginationStyle],
          {...states, if (current) WidgetState.selected},
        );
        final focus = states.contains(WidgetState.focused) ? 1.0 : 0.0;
        final face = current
            ? ClaySurfaceDecoration.raised(
                c,
                color: layered.backgroundColor ?? c.risen,
                radius: side / 2,
              ).copyWith(elevation: 0.7, focus: focus, focusColor: c.focus)
            : clayMound(
                c,
                states,
                radius: side / 2,
              ).copyWith(focus: focus, focusColor: c.focus);
        final weight = current ? FontWeight.w600 : FontWeight.w400;
        final nested = clayNestedIn(
          face,
          groove,
          const EdgeInsets.all(ClaySpacing.tight),
        );
        // The key takes a tap over the groove's whole height and 2 px
        // beside its face; the face sits inset in it.
        return SizedBox(
          height: theme.controlHeight,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ClaySpacing.hairline,
              vertical: ClaySpacing.tight,
            ),
            child: ConstrainedBox(
              constraints: layered.boxOf(BoxConstraints(minWidth: side)),
              child: AnimatedClaySurface(
                decoration: clayStyledDecoration(
                  face,
                  theme,
                  layered,
                  RawCorner.full,
                ).copyWith(radius: nested.radius, shape: nested.shape),
                child: Padding(
                  padding:
                      layered.padding(Directionality.of(context)) ??
                      const EdgeInsets.symmetric(horizontal: ClaySpacing.tight),
                  child: Center(
                    widthFactor: 1,
                    child: ExcludeSemantics(
                      child: claySlot(
                        label,
                        theme.textTheme.body
                            .merge(layered.textStyle)
                            .copyWith(
                              color: layered.foregroundColor ?? c.text,
                              fontWeight: weight,
                              fontVariations: clayWeight(weight),
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                        (w, s) => Text(w, style: s),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The steps of a task, such as an order, as numbered dots along a line, with
/// the name of each below it.
///
/// ```dart
/// ClayStepProgress(steps: const ['Habit', 'Schedule', 'Reminder'], currentStep: 1)
/// ```
class ClayStepProgress extends StatelessWidget {
  /// The [steps], with the one at [currentStep] as the current one.
  const ClayStepProgress({
    super.key,
    required this.steps,
    required this.currentStep,
    this.style,
  });

  /// The names of the steps, in order.
  final List<String> steps;

  /// The index of the current step, from 0; the length of [steps] when all are
  /// done.
  final int currentStep;

  /// The style; it overrides [ClayThemeData.stepProgressStyle].
  /// `backgroundColor` is for the steps that are done.
  ///
  /// Doesn't use `foregroundColor`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.stepProgressStyle], const {});
    final done = layered.backgroundColor ?? c.accent;
    final ball = layered.squareOf(32);
    // Each ball in the style's outline, line, depth and shadows.
    ClaySurfaceDecoration styled(ClaySurfaceDecoration face) =>
        clayStyledDecoration(
          face,
          theme,
          layered,
          RawCorner.full,
          alwaysRound: true,
        );
    return Semantics(
      container: true,
      label: ClayLocalizations.of(context)
          .stepOf(math.min(currentStep + 1, steps.length), steps.length),
      child: ExcludeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, name) in steps.indexed)
              Expanded(
                child: Column(
                  children: [
                    SizedBox(
                      height: ball,
                      child: LayoutBuilder(
                        // The cell's whole width, so the groove starts at
                        // its ball's edge, not at the next cell's.
                        builder: (context, box) => SizedBox(
                          width: box.maxWidth,
                          child: Stack(
                            clipBehavior: Clip.none,
                            alignment: Alignment.center,
                            children: [
                              // One groove across the gap from this ball to the
                              // next (the steps are a cell apart), filled where
                              // the flow has passed.
                              if (i < steps.length - 1)
                                PositionedDirectional(
                                  start: box.maxWidth / 2 + ball / 2 + 4,
                                  width: math.max(0, box.maxWidth - ball - 8),
                                  top: (ball - 6) / 2,
                                  height: 6,
                                  child: _Run(
                                    filled: i < currentStep,
                                    color: done,
                                  ),
                                ),
                              SizedBox.square(
                                dimension: ball,
                                child: AnimatedClaySurface(
                                  decoration: i < currentStep
                                      ? styled(
                                          ClaySurfaceDecoration.raised(
                                            c,
                                            color: done,
                                            radius: ball / 2,
                                          ).copyWith(elevation: 0.7),
                                        )
                                      : i == currentStep
                                      ? styled(
                                          ClaySurfaceDecoration.raised(
                                            c,
                                            radius: ball / 2,
                                          ).copyWith(elevation: 0.7),
                                        ).copyWith(
                                          focus: 1,
                                          focusColor: c.accentText,
                                        )
                                      // A step to come is pressed in, as a
                                      // field is: a well, not the off
                                      // groove (track), so its figure reads.
                                      : styled(
                                          ClaySurfaceDecoration.well(
                                            c,
                                            radius: ball / 2,
                                          ),
                                        ),
                                  child: Center(
                                    child: i < currentStep
                                        ? clayGlyph(
                                            context,
                                            RawGlyph.check,
                                            size: layered.iconSize ?? 16,
                                            color: c.onColor(done),
                                          )
                                        // The figure grows with the text
                                        // until it fills the square the
                                        // ball holds, then holds there,
                                        // inside the ball.
                                        : SizedBox.square(
                                            dimension: ball / math.sqrt2,
                                            child: FittedBox(
                                              fit: BoxFit.scaleDown,
                                              child: Text(
                                                RawWidgetsLocalizations.of(
                                                  context,
                                                ).formatDecimal(i + 1),
                                                maxLines: 1,
                                                softWrap: false,
                                                style: theme.textTheme.secondary
                                                    .copyWith(
                                                      color: i == currentStep
                                                          ? c.text
                                                          : c.textSecondary,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      fontVariations:
                                                          clayWeight(
                                                            FontWeight.w600,
                                                          ),
                                                    ),
                                              ),
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: ClaySpacing.small),
                    Padding(
                      padding:
                          layered.padding(Directionality.of(context)) ??
                          const EdgeInsets.symmetric(
                            horizontal: ClaySpacing.tight,
                          ),
                      child: _StepName(
                        name: name,
                        style: theme.textTheme.caption
                            .merge(layered.textStyle)
                            .copyWith(
                              color: i == currentStep
                                  ? c.text
                                  : c.textSecondary,
                              fontWeight: i == currentStep
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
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

// A step's name under its ball: it wraps between words; a word too wide for
// its cell (large text on a phone) lowers the name's size until it fits,
// rather than break across two lines.
class _StepName extends StatelessWidget {
  const _StepName({required this.name, required this.style});

  final String name;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => Text(
      name,
      textAlign: TextAlign.center,
      style: style,
      textScaler: clayScalerToFit(
        MediaQuery.textScalerOf(context),
        fontSize: style.fontSize ?? 14,
        widest: clayWidestWord(context, [name], style),
        maxWidth: box.maxWidth,
      ),
    ),
  );
}

class _Run extends StatelessWidget {
  const _Run({required this.filled, required this.color});

  final bool filled;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = ClayTheme.of(context).colors;
    return ClaySurface(
      decoration: filled
          ? ClaySurfaceDecoration.raised(
              c,
              color: color,
              radius: 3,
            ).copyWith(shadowOpacity: 0)
          : ClaySurfaceDecoration.well(
              c,
              color: Color.lerp(c.well, c.track, 0.5),
              radius: 3,
            ),
    );
  }
}

/// A dot for each page, the current one in the accent colour. With
/// [onPageChanged] a press on a dot goes to its page.
///
/// ```dart
/// ClayPageDots(pageCount: 4, page: 1, onPageChanged: (page) {})
/// ```
class ClayPageDots extends StatelessWidget {
  // Another page's dot is a little darker than a groove (lighter in dark mode), so
  // that it has a contrast of 3:1 with the clay round it, its light and shade included.
  static Color _rest(ClayColors c) => c.brightness == Brightness.dark
      ? Color.lerp(c.well, c.text, 0.55)!
      : Color.lerp(c.track, c.text, 0.06)!;

  /// Dots for [pageCount] pages, at [page].
  const ClayPageDots({
    super.key,
    required this.pageCount,
    required this.page,
    this.onPageChanged,
    this.style,
  });

  /// How many pages.
  final int pageCount;

  /// The index of the current page, from 0.
  final int page;

  /// Called with the index of the pressed page; null only shows the dots.
  final ValueChanged<int>? onPageChanged;

  /// The style; it overrides [ClayThemeData.pageDotsStyle]. `backgroundColor`
  /// is for the current page.
  ///
  /// Doesn't use `foregroundColor`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `iconSize`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.pageDotsStyle], const {});
    final fill = layered.backgroundColor ?? c.accent;
    // Each dot's padding.
    final own =
        layered.padding(Directionality.of(context)) ??
        const EdgeInsets.symmetric(horizontal: ClaySpacing.tight);
    // Where the dots take a tap, each slot is its dot's length and one gap
    // as wide as the reach a finger or a pointer needs round an 8 dot, so
    // the gaps either side of the current page's longer dot are the
    // others' and the row is centred on its dots.
    final side = onPageChanged == null
        ? null
        : math.max(
            own.horizontal / 2,
            (RawTapTargets.of(context).sizeOn().width - 8) / 2,
          );
    final pad = side == null
        ? own
        : EdgeInsets.fromLTRB(side, own.top, side, own.bottom);
    Widget dot(int i, Set<WidgetState> states) {
      final current = i == page;
      // The dot in the style's outline, line, depth and shadows.
      final shown = RawStyleOf(
        [style, theme.pageDotsStyle],
        {...states, if (current) WidgetState.selected},
      );
      final pressed = states.contains(WidgetState.pressed);
      final hovered = states.contains(WidgetState.hovered);
      // The shown page's dot is raised and lifts and sinks as a key does;
      // another's well comes up as a bead under the pointer and sinks
      // under a press. The keys' rim stands on either.
      final face = current
          ? ClaySurfaceDecoration.raised(
              c,
              color: fill,
              radius: 4,
            ).copyWith(elevation: 0.5)
          : hovered || pressed
          ? ClaySurfaceDecoration.flat(c, radius: 4)
          : ClaySurfaceDecoration.well(c, color: _rest(c), radius: 4);
      return AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        width: current ? 22 : 8,
        height: 8,
        child: AnimatedClaySurface(
          decoration:
              clayStyledDecoration(
                face,
                theme,
                shown,
                RawCorner.full,
                alwaysRound: true,
              ).copyWith(
                press: pressed ? 1 : 0,
                lift: hovered && !pressed ? 0.6 : 0,
                focus: states.contains(WidgetState.focused) ? 1 : 0,
                focusColor: c.focus,
              ),
        ),
      );
    }

    final words = RawWidgetsLocalizations.of(context);
    return Semantics(
      container: true,
      label: words.positionLabel(page + 1, pageCount),
      explicitChildNodes: onPageChanged != null,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < pageCount; i++)
            onPageChanged == null
                ? Padding(
                    padding: pad,
                    child: ExcludeSemantics(child: dot(i, const {})),
                  )
                : RawButton(
                    // The shown page's dot stays a key among the others, as
                    // a pagination's current page does: a press on it
                    // changes nothing.
                    onPressed: i == page ? () {} : () => onPageChanged!(i),
                    semanticLabel: words.positionLabel(i + 1, pageCount),
                    semanticSelected: i == page,
                    // The platform's floor: a finger's 40, a pointer's 24.
                    builder: (context, states, _) => RawTapTargetPadding(
                      child: Padding(padding: pad, child: dot(i, states)),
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
      ..add(IntProperty('pageCount', pageCount))
      ..add(IntProperty('page', page));
  }
}

/// One menu of a [ClayMenuBar].
@immutable
class ClayMenuBarMenu {
  /// A menu with [label] and [items].
  const ClayMenuBarMenu({required this.label, required this.items});

  /// The label.
  final String label;

  /// The items, in order.
  final List<ClayMenuItem> items;

  @override
  String toString() => 'ClayMenuBarMenu($label)';
}

/// A menu bar for a desktop app. The left and right arrow keys move between the
/// menus, up and down inside of one.
///
/// ```dart
/// ClayMenuBar(menus: [ClayMenuBarMenu(label: 'Habit', items: [ClayMenuItem(label: const Text('New habit'), onPressed: () {})])])
/// ```
class ClayMenuBar extends StatelessWidget {
  /// A menu bar with [menus].
  const ClayMenuBar({super.key, required this.menus, this.style});

  /// The menus, in order.
  final List<ClayMenuBarMenu> menus;

  /// The style; it overrides [ClayThemeData.menuBarStyle].
  ///
  /// Doesn't use `iconSize`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.menuBarStyle];
    final bar = RawStyleOf(layers, const {});
    const inset = 4.0;
    // The bar in the style's outline, line, depth and shadows; its items'
    // wells keep to its corners less the inset (family rule 8).
    final slab = clayStyledDecoration(
      ClaySurfaceDecoration.raised(
        c,
        color: bar.backgroundColor,
        radius: theme.shapeScheme.corners.medium,
      ).copyWith(elevation: 0.6),
      theme,
      bar,
      RawCorner.medium,
    );
    final nested = clayNestedIn(
      ClaySurfaceDecoration.well(c),
      slab,
      const EdgeInsets.all(inset),
    );
    return RawMenuBar(
      closeMotion: clayListCloses(context),
      menus: [
        for (final menu in menus)
          RawMenuEntry(
            label: menu.label,
            children: [
              for (final item in menu.items)
                RawMenuEntry(
                  label: clayTextOf(item.label) ?? '',
                  onPressed: item.onPressed,
                  shortcut: item.shortcut,
                  checked: item.checked,
                  isDestructiveAction: item.isDestructiveAction,
                  data: item,
                ),
            ],
          ),
      ],
      barBuilder: (context, items) => ConstrainedBox(
        constraints: bar.boxOf(
          BoxConstraints.tightFor(
            height: math.max(
              bar.minimumSize?.height ?? RawTapTargets.of(context).touch.height,
              RawTapTargets.of(context).sizeOn().height + 2 * inset,
            ),
          ),
        ),
        child: ClaySurface(
          decoration: slab,
          child: Padding(
            padding: const EdgeInsets.all(inset),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: items,
            ),
          ),
        ),
      ),
      itemBuilder: (context, entry, level, states) {
        if (level == RawMenuLevel.menu) {
          final item = entry.data as ClayMenuItem?;
          return ClayMenuRow(
            label: switch (entry.data) {
              ClayMenuItem(:final label) => label,
              _ => Text(entry.label),
            },
            leading: item?.icon,
            isDestructiveAction: entry.isDestructiveAction,
            chosen: entry.checked ?? false,
            states: states,
            trailing: entry.shortcut == null ? null : Text(entry.shortcut!),
          );
        }
        final layered = RawStyleOf(layers, states);
        final open = states.contains(WidgetState.selected);
        // An open menu's name stays pressed in; another's clay comes up
        // under the pointer and sinks under a press.
        final well = nested;
        return AnimatedClaySurface(
          decoration:
              (open
                      ? well
                      : clayMound(
                          c,
                          states,
                          radius: well.radius,
                          shape: well.shape,
                        ))
                  .copyWith(
                    focus: states.contains(WidgetState.focused) ? 1 : 0,
                    focusColor: c.focus,
                  ),
          child: Padding(
            padding:
                layered.padding(Directionality.of(context)) ??
                const EdgeInsets.symmetric(horizontal: ClaySpacing.medium),
            child: Center(
              widthFactor: 1,
              child: claySlot(
                switch (entry.data) {
                  ClayMenuItem(:final label) => label,
                  _ => Text(entry.label),
                },
                theme.textTheme.label
                    .copyWith(color: layered.foregroundColor ?? c.text)
                    .merge(layered.textStyle),
                (w, s) => RawCapCenter(
                  capHeightFactor: ClayTheme.of(context).capHeightFactor,
                  child: Text(w, maxLines: 1, style: s),
                ),
                maxLines: 1,
              ),
            ),
          ),
        );
      },
      surfaceBuilder: (context, info, items) => ClayMenuReveal(
        info: info,
        child: clayMenuPanel(
          context,
          items,
          maxHeight: info.maxSize.height.clamp(120.0, 420.0),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IterableProperty<ClayMenuBarMenu>('menus', menus));
  }
}

/// A command of a [ClayCommandPalette].
@immutable
class ClayCommand {
  /// A command with [label] that calls [onPressed]; null disables it.
  const ClayCommand({
    required this.label,
    required this.onPressed,
    this.group,
    this.icon,
    this.shortcut,
    this.keywords = const [],
  });

  /// The label.
  final String label;

  /// Called when it is chosen; null disables it.
  final VoidCallback? onPressed;

  /// The heading it is listed under.
  final String? group;

  /// An icon before the label.
  final Widget? icon;

  /// The keyboard shortcut to show at the end, such as "⌘N". The palette
  /// doesn't listen for it.
  final String? shortcut;

  /// Other words that find it too.
  final List<String> keywords;
}

/// A command palette: a search field with a list of commands that gets shorter
/// as the user types. The arrow keys move through the list and Enter runs the
/// highlighted command. To show it over a page, use [showClayCommandPalette].
///
/// ```dart
/// ClayCommandPalette(commands: [ClayCommand(label: 'New habit', onPressed: () {})])
/// ```
class ClayCommandPalette extends StatelessWidget {
  /// A search in [commands].
  const ClayCommandPalette({
    super.key,
    required this.commands,
    this.onSelected,
    this.hintText,
    this.emptyText,
    this.autofocus = false,
    this.style,
  });

  /// The commands, in order.
  final List<ClayCommand> commands;

  /// Called with the command the user chose, after its [ClayCommand.onPressed].
  final ValueChanged<ClayCommand>? onSelected;

  /// Shown while the search field is empty; null says "Search" in the user's
  /// language.
  final String? hintText;

  /// The text of the list when nothing matches; null says "No results" in the
  /// user's language.
  final String? emptyText;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The style; it overrides [ClayThemeData.commandPaletteStyle].
  ///
  /// Doesn't use `foregroundColor`.
  final ClayStyle? style;

  RawCommandPalette _body(BuildContext context, ValueChanged<RawCommand>? run) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final said = hintText ?? words.searchFieldLabel;
    // The field's and the rows' words in the style's text style; the rows
    // keep to the panel's corners less its padding (family rule 8).
    final layered = RawStyleOf([style, theme.commandPaletteStyle], const {});
    // Under an outline of the style's own the rows keep to it less the
    // panel's padding; otherwise Clay's menu wells stay.
    final within = clayOutlines(layered)
        ? clayNestedIn(
            ClaySurfaceDecoration.well(c),
            _paletteFace(theme, layered),
            _palettePadding(context, layered),
          )
        : null;
    return RawCommandPalette(
      commands: [
        for (final command in commands)
          RawCommand(
            label: command.label,
            onPressed: command.onPressed,
            group: command.group,
            keywords: command.keywords,
            shortcut: command.shortcut,
            enabled: command.onPressed != null,
            data: command,
          ),
      ],
      autofocus: autofocus,
      onSelected: run,
      // The field is a node of its own: a screen reader outlines its well,
      // never the page round the palette.
      fieldBuilder: (context, field) => ListenableBuilder(
        listenable: field.focusNode,
        builder: (context, _) => Semantics(
          container: true,
          child: ClayEntryWell(
            focusNode: field.focusNode,
            decoration: clayEntryDecoration(theme, {
              if (field.focusNode.hasFocus) WidgetState.focused,
            }),
            leading: clayGlyph(context, RawGlyph.search),
            // Enter runs the lit command and the well keeps the focus.
            child: ClayEntryText(
              controller: field.controller,
              focusNode: field.focusNode,
              hintText: said,
              semanticLabel: said,
              onEditingComplete: field.submit,
              textStyle: layered.textStyle,
            ),
          ),
        ),
      ),
      itemBuilder: (context, command, states) {
        final given = command.data! as ClayCommand;
        return ClayMenuRow(
          label: Text(given.label),
          leading: given.icon,
          // The lit command sinks into a soft well with no rim: the focus
          // stays in the field, and only one thing on screen is ringed.
          states: {
            for (final s in states)
              s == WidgetState.focused ? WidgetState.hovered : s,
          },
          trailing: given.shortcut == null ? null : Text(given.shortcut!),
          style: layered,
          well: within,
        );
      },
      groupBuilder: (context, group) => Padding(
        padding: const EdgeInsets.fromLTRB(
          ClaySpacing.medium,
          ClaySpacing.medium,
          ClaySpacing.medium,
          ClaySpacing.tight,
        ),
        child: Text(
          group,
          style: theme.textTheme.caption.copyWith(
            color: c.textSecondary,
            fontWeight: FontWeight.w600,
            fontVariations: clayWeight(FontWeight.w600),
          ),
        ),
      ),
      emptyBuilder: (context) => Padding(
        padding: const EdgeInsets.all(ClaySpacing.medium),
        child: Text(
          emptyText ?? words.noResultsLabel,
          style: theme.textTheme.secondary,
        ),
      ),
      layoutBuilder: (context, field, results) => RawScrollingBody(
        // A row at least; with less, the field scrolls away with the list.
        minChildHeight: MediaQuery.textScalerOf(context).scale(32) + 16,
        childMayScroll: true,
        top: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            field,
            const SizedBox(height: ClaySpacing.small),
          ],
        ),
        child: results,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => _palettePanel(
    context,
    style,
    _body(
      context,
      onSelected == null ? null : (c) => onSelected!(c.data! as ClayCommand),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('commands', commands.length))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

// A palette's panel in [layered].
ClaySurfaceDecoration _paletteFace(ClayThemeData theme, RawStyleOf layered) =>
    clayStyledDecoration(
      clayMenuDecoration(theme).copyWith(
        color: layered.backgroundColor,
        radius: clayPanelRadius(
          theme.shapeScheme.corners.extraLarge,
          height: clayMenuRowHeight(theme),
          inset: ClaySpacing.small,
        ),
      ),
      theme,
      layered,
      RawCorner.extraLarge,
    );

// The room inside a palette's panel.
EdgeInsets _palettePadding(BuildContext context, RawStyleOf layered) =>
    layered.padding(Directionality.of(context)) ??
    const EdgeInsets.all(ClaySpacing.small);

Widget _palettePanel(BuildContext context, ClayStyle? style, Widget child) {
  final theme = ClayTheme.of(context);
  final layered = RawStyleOf([style, theme.commandPaletteStyle], const {});
  return ConstrainedBox(
    constraints: layered.boxOf(const BoxConstraints(maxWidth: 560)),
    child: ClaySurface(
      decoration: _paletteFace(theme, layered),
      child: Padding(padding: _palettePadding(context, layered), child: child),
    ),
  );
}

/// Opens a [ClayCommandPalette] with [commands] over the page. Choosing a
/// command closes it and runs the command. [style] overrides
/// [ClayThemeData.commandPaletteStyle]; it doesn't use `foregroundColor`.
Future<void> showClayCommandPalette(
  BuildContext context, {
  required List<ClayCommand> commands,
  String? hintText,
  ClayStyle? style,
}) {
  final theme = ClayTheme.of(context);
  final dressed = clayRouteTheme(context);
  return showRawCommandPalette(
    context: context,
    barrierColor: theme.colors.scrim,
    palette: (run) => ClayCommandPalette(
      commands: commands,
      hintText: hintText,
      autofocus: true,
      style: style,
    )._body(context, run),
    surfaceBuilder: (context, palette) => dressed(
      Padding(
        padding: const EdgeInsets.all(ClaySpacing.regular),
        child: Builder(
          builder: (context) => _palettePanel(context, style, palette),
        ),
      ),
    ),
  );
}
