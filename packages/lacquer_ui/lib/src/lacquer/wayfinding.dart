/// Ways to get around: breadcrumbs, page numbers, steps, page dots, a menu bar
/// and a command palette.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'actions.dart' show LacquerLink;
import 'button.dart';
import 'corners.dart';
import 'entry_well.dart';
import 'menu_frame.dart';
import 'paint.dart';
import 'plate.dart';
import 'route_theme.dart';
import 'spring_value.dart';
import 'states.dart';
import 'popovers.dart' show LacquerMenuItem;
import 'text_field.dart';
import 'theme.dart';

/// A page in a [LacquerBreadcrumb].
@immutable
class LacquerCrumb {
  /// A page with [label].
  const LacquerCrumb({required this.label, this.onPressed});

  /// The label.
  final Widget label;

  /// Called when pressed; null for the current page.
  final VoidCallback? onPressed;

  @override
  String toString() => 'LacquerCrumb($label)';
}

/// The path from the first page to the current one, with a link to each page
/// above it.
///
/// ```dart
/// LacquerBreadcrumb(
///   crumbs: [
///     LacquerCrumb(label: const Text('Shelves'), onPressed: () {}),
///     const LacquerCrumb(label: Text('Poetry')),
///   ],
/// )
/// ```
class LacquerBreadcrumb extends StatelessWidget {
  /// A breadcrumb with [crumbs].
  const LacquerBreadcrumb({super.key, required this.crumbs, this.style});

  /// The pages, the topmost first.
  final List<LacquerCrumb> crumbs;

  /// Its style, over [LacquerThemeData.breadcrumbStyle].
  ///
  /// Uses only `foregroundColor`, `iconColor` and `textStyle`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.breadcrumbStyle], const {});
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: RawTapTargetScope(
        // A lozenge stands as far from a short step as from a long one.
        targets: RawTapTargets.of(context).inLine,
        child: RawChipGroup(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: LacquerSpacing.small,
          children: [
            for (final (i, crumb) in crumbs.indexed) ...[
              if (i > 0)
                IgnorePointer(
                  child: ExcludeSemantics(
                    child: CustomPaint(
                      size: const Size.square(8),
                      painter: _LozengePainter(
                        fill: layered.iconColor ?? c.metal,
                      ),
                    ),
                  ),
                ),
              if (i < crumbs.length - 1 && crumb.onPressed != null)
                LacquerLink(crumb.label, onPressed: crumb.onPressed)
              else
                Semantics(
                  // The place the reader is: said as the current page. It
                  // stands in the room a link's plate takes round its words, so
                  // the lozenges stand evenly between the places.
                  selected: i == crumbs.length - 1,
                  child: Padding(
                    padding:
                        RawStyleOf([
                          theme.textButtonStyle,
                        ], const {}).padding(Directionality.of(context)) ??
                        const EdgeInsets.symmetric(
                          horizontal: LacquerSpacing.small,
                          vertical: 2,
                        ),
                    child: lacquerText(
                      crumb.label,
                      style: theme.textTheme.body
                          .copyWith(
                            color: layered.foregroundColor ?? c.text,
                            fontWeight: FontWeight.w500,
                          )
                          .merge(layered.textStyle),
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
    properties
      ..add(IntProperty('crumbs', crumbs.length))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

/// Draws a diamond: [fill] inside, [edge] as its outline, and [ring] as a
/// second outline around it.
const double _ringGap = 3;

class _LozengePainter extends CustomPainter {
  const _LozengePainter({
    this.fill,
    this.edge,
    this.stroke = 1,
    this.inset = 0,
    this.ring,
  });

  final Color? fill;
  final Color? edge;
  final double stroke;
  final double inset;
  final Color? ring;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final face = Size(size.width - 2 * inset, size.height - 2 * inset);
    final path = lacquerLozengePath(centre, face);
    if (fill != null && fill!.a > 0) {
      canvas.drawPath(path, Paint()..color = fill!);
    }
    if (edge != null && edge!.a > 0) {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..color = edge!,
      );
    }
    if (ring != null && ring!.a > 0) {
      canvas.drawPath(
        lacquerLozengePath(
          centre,
          Size(face.width + 2 * _ringGap, face.height + 2 * _ringGap),
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = ring!,
      );
    }
  }

  @override
  bool shouldRepaint(_LozengePainter old) =>
      old.fill != fill ||
      old.edge != edge ||
      old.stroke != stroke ||
      old.inset != inset ||
      old.ring != ring;
}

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

/// The least width and height of a page number.
const double _pageKey = 40;

/// Buttons for the pages of a long list, and for the previous and the next one.
///
/// With more than seven pages, or in a narrow space, it leaves some out.
///
/// ```dart
/// LacquerPagination(page: 3, pageCount: 12, onPageChanged: (page) {})
/// ```
class LacquerPagination extends StatelessWidget {
  /// Buttons for [pageCount] pages.
  const LacquerPagination({
    super.key,
    required this.page,
    required this.pageCount,
    required this.onPageChanged,
    this.style,
  }) : assert(pageCount >= 1),
       assert(page >= 1 && page <= pageCount);

  /// The current page. The first is 1.
  final int page;

  /// The number of pages.
  final int pageCount;

  /// Called with the number of the page that is chosen; null disables it.
  final ValueChanged<int>? onPageChanged;

  /// Its style, over [LacquerThemeData.paginationStyle].
  ///
  /// Doesn't use `backgroundColor`, `side` and `iconSize`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final keyStyle = lacquerStyleOver(style, theme.paginationStyle);
    Widget turn(bool next) {
      final to = next ? page + 1 : page - 1;
      final can = to >= 1 && to <= pageCount && onPageChanged != null;
      return LacquerIconButton(
        onPressed: can ? () => onPageChanged!(to) : null,
        semanticLabel: next ? words.nextPageTooltip : words.previousPageTooltip,
        icon: lacquerGlyph(
          context,
          next ? RawGlyph.chevronEnd : RawGlyph.chevronStart,
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, box) {
        final room = box.maxWidth - 2 * (_pageKey + LacquerSpacing.tight);
        final siblings = room >= 7 * (_pageKey + 2) ? 1 : 0;
        return Semantics(
          container: true,
          explicitChildNodes: true,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              turn(false),
              const SizedBox(width: LacquerSpacing.tight),
              Flexible(
                // No scrollbar over the pages, as over a strip of tabs.
                child: ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context)
                      .copyWith(scrollbars: false),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final p in _pagesShown(
                          page,
                          pageCount,
                          siblings: siblings,
                        ))
                          if (p == null)
                            SizedBox(
                              width: 24,
                              height: _pageKey,
                              child: Center(
                                child: Text(
                                  '…',
                                  style: theme.textTheme.body.copyWith(
                                    color: c.textMuted,
                                  ),
                                ),
                              ),
                            )
                          else
                            _PageKey(
                              key: ValueKey(p),
                              style: keyStyle,
                              label: words.formatDecimal(p),
                              semanticLabel: words.positionLabel(p, pageCount),
                              current: p == page,
                              // The current page stays a key among its
                              // neighbours (MUI's and USWDS's pagination keep
                              // it so): said as the current page, the same
                              // click, and a press on it changes nothing.
                              onPressed: onPageChanged == null
                                  ? null
                                  : p == page
                                  ? () {}
                                  : () => onPageChanged!(p),
                            ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: LacquerSpacing.tight),
              turn(true),
            ],
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('page', page))
      ..add(IntProperty('pageCount', pageCount))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

class _PageKey extends StatelessWidget {
  const _PageKey({
    super.key,
    required this.label,
    required this.semanticLabel,
    required this.current,
    required this.onPressed,
    this.style,
  });

  final LacquerStyle? style;
  final String label;
  final String semanticLabel;
  final bool current;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      semanticSelected: current,
      excludeSemantics: true,
      // A bar turned off still says which page is the current one.
      enabled: onPressed != null || current,
      builder: (context, states, _) => LacquerStateSprings(
        states: {...states, if (current) WidgetState.selected},
        builder: (context, v, _) {
          final layered = RawStyleOf(
            [style],
            {...states, if (current) WidgetState.selected},
          );
          final rest = onPressed == null && !current ? c.textDisabled : c.text;
          final ink =
              layered.foregroundColor ?? lacquerInkOnPlaque(c, rest, v.select);
          return lacquerTarget(
            layered,
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 1),
              child: ConstrainedBox(
                constraints: lacquerConstraints(
                  layered,
                  minWidth: _pageKey,
                  minHeight: _pageKey,
                ),
                child: CustomPaint(
                  painter: LacquerPlatePainter(
                    lacquerPlaque(
                      theme,
                      v,
                      shape: lacquerShape(
                        theme,
                        RawCorner.extraSmall,
                        corners: layered.corners,
                        shape: layered.shape,
                        borderRadius: layered.borderRadius,
                      ),
                      foregroundColor: ink,
                      side: onPressed == null && !current
                          ? lacquerStateSide(layered, theme)
                          : null,
                      chosen: v.select,
                    ),
                    Directionality.of(context),
                  ),
                  child: Padding(
                    padding:
                        layered.padding(Directionality.of(context)) ??
                        const EdgeInsets.symmetric(
                          horizontal: LacquerSpacing.small,
                        ),
                    child: Center(
                      widthFactor: 1,
                      child: Text(
                        label,
                        style: theme.textTheme.body
                            .copyWith(
                              color: ink,
                              fontWeight: current
                                  ? FontWeight.w500
                                  : FontWeight.w400,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            )
                            .merge(layered.textStyle),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The width and height of a step's mark.
const double _stepMark = 30;

/// Numbered steps along a line, for a task with several pages. Completed steps
/// have a check mark.
///
/// ```dart
/// LacquerStepProgress(
///   steps: const [Text('Book'), Text('Shelf'), Text('Reminder')],
///   currentStep: 1,
/// )
/// ```
class LacquerStepProgress extends StatelessWidget {
  /// Progress through [steps], at [currentStep].
  const LacquerStepProgress({
    super.key,
    required this.steps,
    required this.currentStep,
    this.style,
  });

  /// The names of the steps, in order. A screen reader reads the current one
  /// when it is a [Text]; another widget needs a name of its own.
  final List<Widget> steps;

  /// The index of the current step; the number of steps when all are done.
  final int currentStep;

  /// Its style. The theme has none for it.
  ///
  /// `backgroundColor` is for completed steps, and `sideColor` for the line and
  /// the outline of completed and current ones. Doesn't use `side`, `shape`,
  /// `borderRadius`, `corners` and `iconSize`. Also uses `iconColor` and
  /// `sideColor`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style], const {});
    final brass = layered.sideColor ?? c.metal;
    // Each step's mark: 30 square, or the style's size.
    final mark = lacquerSizeOf(
      layered,
      const Size.square(_stepMark),
    ).shortestSide;
    final words = RawWidgetsLocalizations.of(context);
    final now = math.max(0, math.min(currentStep, steps.length - 1));
    final said = steps.isEmpty ? null : lacquerTextOf(steps[now]);
    return Semantics(
      container: true,
      label: steps.isEmpty
          ? null
          : said == null
          ? words.positionLabel(now + 1, steps.length)
          : '$said, ${words.positionLabel(now + 1, steps.length)}',
      child: ExcludeSemantics(
        excluding: steps.isEmpty || said != null,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, name) in steps.indexed)
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: mark,
                      child: CustomPaint(
                        painter: _StepLine(
                          into: i == 0
                              ? null
                              : (i <= currentStep ? brass : c.line),
                          onward: i == steps.length - 1
                              ? null
                              : (i < currentStep ? brass : c.line),
                          gap: mark / 2 + 4,
                          stroke: theme.stroke,
                          direction: Directionality.of(context),
                        ),
                        child: Center(
                          child: CustomPaint(
                            size: Size.square(mark),
                            painter: _LozengePainter(
                              fill: i < currentStep
                                  ? layered.backgroundColor ?? c.lacquer
                                  : (i == currentStep ? c.surface : null),
                              edge: i <= currentStep ? brass : c.lineStrong,
                              stroke: i == currentStep ? 1.5 : theme.stroke,
                              inset: 1,
                            ),
                            child: SizedBox.square(
                              dimension: mark,
                              child: Center(
                                child: SizedBox.square(
                                  dimension: mark / 2,
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: i < currentStep
                                        ? lacquerGlyph(
                                            context,
                                            RawGlyph.check,
                                            size: 14,
                                            color:
                                                layered.iconColor ??
                                                c.onLacquer,
                                          )
                                        : Text(
                                            words.formatDecimal(i + 1),
                                            maxLines: 1,
                                            style: theme.textTheme.secondary
                                                .copyWith(
                                                  color: i == currentStep
                                                      ? layered.foregroundColor ??
                                                            c.accent
                                                      : c.textMuted,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                          ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: LacquerSpacing.small),
                    Padding(
                      padding:
                          layered.padding(Directionality.of(context)) ??
                          const EdgeInsets.symmetric(
                            horizontal: LacquerSpacing.tight,
                          ),
                      child: _StepName(
                        name: name,
                        style: theme.textTheme.secondary
                            .copyWith(
                              color: i == currentStep
                                  ? layered.foregroundColor ?? c.text
                                  : c.textMuted,
                              fontWeight: i == currentStep
                                  ? FontWeight.w500
                                  : FontWeight.w400,
                            )
                            .merge(layered.textStyle),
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
      ..add(IntProperty('currentStep', currentStep))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

/// Draws the line through a step: [into] before its mark, [onward] after it,
/// each [gap] away from its middle.
class _StepLine extends CustomPainter {
  const _StepLine({
    required this.into,
    required this.onward,
    required this.gap,
    required this.stroke,
    required this.direction,
  });

  final Color? into;
  final Color? onward;
  final double gap;
  final double stroke;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final mid = size.width / 2;
    final rtl = direction == TextDirection.rtl;
    void run(Color? color, double from, double to) {
      if (color == null || to <= from) return;
      canvas.drawLine(
        Offset(from, y),
        Offset(to, y),
        Paint()
          ..color = color
          ..strokeWidth = stroke,
      );
    }

    run(rtl ? onward : into, 0, mid - gap);
    run(rtl ? into : onward, mid + gap, size.width);
  }

  @override
  bool shouldRepaint(_StepLine old) =>
      old.into != into ||
      old.onward != onward ||
      old.gap != gap ||
      old.stroke != stroke ||
      old.direction != direction;
}

// A step's name under its lozenge: it wraps between words; a word too wide
// for its cell (large text on a phone) lowers the name's size until it
// fits, rather than break inside the word.
class _StepName extends StatelessWidget {
  const _StepName({required this.name, required this.style});

  final Widget name;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final scaler = MediaQuery.textScalerOf(context);
      var widest = 0.0;
      for (final word in (lacquerTextOf(name) ?? '').split(RegExp(r'\s+'))) {
        final painter = TextPainter(
          text: TextSpan(text: word, style: style),
          textDirection: Directionality.of(context),
          textScaler: scaler,
          maxLines: 1,
        )..layout();
        widest = math.max(widest, painter.width);
        painter.dispose();
      }
      final size = style.fontSize ?? 14;
      final fits = widest <= box.maxWidth || widest == 0;
      final scaled = scaler.scale(size);
      return MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: fits
              ? scaler
              : TextScaler.linear(scaled * box.maxWidth / widest / size),
        ),
        child: lacquerText(name, textAlign: TextAlign.center, style: style),
      );
    },
  );
}

/// A mark for each page, the current one filled. With [onPageChanged], each one
/// goes to its page.
///
/// ```dart
/// LacquerPageDots(pageCount: 4, page: 1, onPageChanged: (page) {})
/// ```
class LacquerPageDots extends StatelessWidget {
  /// Marks for [pageCount] pages, with [page] as the current one.
  const LacquerPageDots({
    super.key,
    required this.pageCount,
    required this.page,
    this.onPageChanged,
    this.style,
  }) : assert(page >= 0 && page < pageCount);

  /// The number of pages.
  final int pageCount;

  /// The current page, counted from 0.
  final int page;

  /// Called with the index of the page that is pressed; null for dots that only
  /// show the page.
  final ValueChanged<int>? onPageChanged;

  /// Its style. The theme has none for it.
  ///
  /// `backgroundColor` is for the current page, `sideColor` for the outline of
  /// the others. Uses only those two, `minimumSize`, `maximumSize` and
  /// `fixedSize`.
  final LacquerStyle? style;

  // How much of its brass a held page's lozenge shows; half of it under the
  // pointer.
  static const double _polished = 0.7;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style], const {});
    final mark = layered.backgroundColor ?? c.metal;
    final outline = layered.sideColor ?? c.lineStrong;
    Widget dot(int i, Set<WidgetState> states) {
      // Under the pointer another page's lozenge takes a faint polish of
      // brass, and more of it, a size smaller, while held. The shown page's
      // stays as it is: a press on it changes nothing.
      final answer = i == page
          ? 0.0
          : states.contains(WidgetState.pressed)
          ? 1.0
          : states.contains(WidgetState.hovered)
          ? 0.5
          : 0.0;
      return LacquerSpringValue(
        value: answer,
        spring: LacquerMotion.of(context).hoverSpring,
        builder: (context, polish, _) => LacquerSpringValue(
          value: i == page ? 1 : 0,
          spring: LacquerMotion.of(context).toggleSpring,
          spatial: true,
          builder: (context, t, _) {
            // A dot's slot: 20 square, or the style's size; the lozenge
            // keeps its share of it.
            final slot = lacquerSizeOf(layered, const Size.square(20));
            final sunk = math.max(0.0, 2 * polish - 1);
            final side = (7 + 5 * t - sunk) * slot.shortestSide / 20;
            final brass = math.max(t, _polished * polish).clamp(0.0, 1.0);
            return SizedBox.fromSize(
              size: slot,
              child: Center(
                child: CustomPaint(
                  size: Size.square(side),
                  painter: _LozengePainter(
                    fill: mark.withValues(alpha: mark.a * brass),
                    edge: Color.lerp(outline, mark, math.max(t, polish)),
                    stroke: theme.stroke,
                    ring: states.contains(WidgetState.focused)
                        ? c.accent
                        : null,
                  ),
                ),
              ),
            );
          },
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
                ? ExcludeSemantics(child: dot(i, const {}))
                : RawButton(
                    // The shown page's dot stays a key among the others, as
                    // a pagination's current page does: a press on it
                    // changes nothing.
                    onPressed: i == page ? () {} : () => onPageChanged!(i),
                    semanticLabel: words.positionLabel(i + 1, pageCount),
                    semanticSelected: i == page,
                    excludeSemantics: true,
                    // The platform's floor: a finger's 40, a pointer's 24.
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
      ..add(IntProperty('page', page))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

/// A menu of a [LacquerMenuBar].
@immutable
class LacquerMenuBarMenu {
  /// A menu named [label], with [items].
  const LacquerMenuBarMenu({required this.label, required this.items});

  /// The name in the bar. A screen reader reads it when it is a [Text]; another
  /// widget needs a name of its own.
  final Widget label;

  /// The items.
  final List<LacquerMenuItem> items;

  @override
  String toString() => 'LacquerMenuBarMenu($label)';
}

/// A menu bar for a desktop app.
///
/// The left and right arrow keys move between the menus, up and down inside of
/// one.
///
/// ```dart
/// LacquerMenuBar(
///   menus: [
///     LacquerMenuBarMenu(
///       label: const Text('Book'),
///       items: [LacquerMenuItem(label: const Text('New book'), onPressed: () {})],
///     ),
///   ],
/// )
/// ```
class LacquerMenuBar extends StatelessWidget {
  /// A menu bar with [menus].
  const LacquerMenuBar({
    super.key,
    required this.menus,
    this.semanticLabel,
    this.style,
  });

  /// The menus, in order.
  final List<LacquerMenuBarMenu> menus;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [LacquerThemeData.menuStyle]: for the bar and for its
  /// menus.
  ///
  /// Also uses `iconColor`, `depth` and `shadows`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final bar = RawStyleOf([style, theme.menuStyle], const {});
    const inset = 4.0;
    return RawMenuBar(
      semanticLabel: semanticLabel,
      menus: [
        for (final menu in menus)
          RawMenuEntry(
            label: lacquerTextOf(menu.label) ?? '',
            data: menu,
            children: [
              for (final item in menu.items)
                RawMenuEntry(
                  label: lacquerTextOf(item.label) ?? '',
                  onPressed: item.onPressed,
                  shortcut: item.shortcut,
                  checked: item.checked,
                  isDestructiveAction: item.isDestructiveAction,
                  data: item,
                ),
            ],
          ),
      ],
      barBuilder: (context, items) => SizedBox(
        height: math.max(
          RawTapTargets.of(context).touch.height,
          _pageKey + 2 * inset,
        ),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: bar.backgroundColor ?? c.raised,
            shape: lacquerShape(
              theme,
              RawCorner.small,
              side: BorderSide(
                color: Color.lerp(c.line, c.metal, 0.45)!,
                width: theme.stroke,
              ),
              styleSide: bar.side,
              corners: bar.corners,
              shape: bar.shape,
              borderRadius: bar.borderRadius,
            ),
          ),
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
          final item = entry.data as LacquerMenuItem?;
          return LacquerMenuRow(
            label: item?.label ?? Text(entry.label),
            style: style,
            enabled: entry.onPressed != null,
            chosen: entry.checked ?? false,
            leading: item?.icon,
            trailing: entry.shortcut == null ? null : Text(entry.shortcut!),
            isDestructiveAction: entry.isDestructiveAction,
            highlighted:
                states.contains(WidgetState.focused) ||
                states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.pressed),
          );
        }
        return LacquerStateSprings(
          states: states,
          builder: (context, v, _) {
            final named = RawStyleOf([style, theme.menuStyle], states);
            final ink =
                named.foregroundColor ??
                lacquerInkOnPlaque(c, c.text, v.select);
            return CustomPaint(
              painter: LacquerPlatePainter(
                lacquerPlaque(
                  theme,
                  v,
                  shape: lacquerShape(theme, RawCorner.extraSmall),
                  foregroundColor: ink,
                  chosen: v.select,
                ),
                Directionality.of(context),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: LacquerSpacing.medium,
                ),
                child: Center(
                  widthFactor: 1,
                  child: lacquerText(
                    (entry.data as LacquerMenuBarMenu?)?.label ??
                        Text(entry.label),
                    caps: true,
                    maxLines: 1,
                    style: theme.textTheme.label
                        .copyWith(color: ink)
                        .merge(named.textStyle),
                  ),
                ),
              ),
            );
          },
        );
      },
      surfaceBuilder: (context, info, items) => LacquerMenuReveal(
        animation: info.animation,
        below: info.side != RawPopoverSide.above,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 160, maxWidth: 320),
          child: IntrinsicWidth(
            child: LacquerMenuPanel(
              maxHeight: info.maxSize.height.clamp(120.0, 420.0),
              style: style,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: items,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<LacquerMenuBarMenu>('menus', menus))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

/// A command of a [LacquerCommandPalette].
@immutable
class LacquerCommand {
  /// A command with [label].
  const LacquerCommand({
    required this.label,
    required this.onPressed,
    this.group,
    this.icon,
    this.shortcut,
    this.keywords = const [],
  });

  /// The label. The search finds the text of a [Text]; another widget is only
  /// found by its [keywords].
  final Widget label;

  /// Called when it is chosen; null disables it.
  final VoidCallback? onPressed;

  /// The heading it is listed below.
  final String? group;

  /// An icon before the label.
  final Widget? icon;

  /// The keyboard shortcut to show, such as "⌘N". Your app handles the keys
  /// itself.
  final String? shortcut;

  /// Other words that find it too.
  final List<String> keywords;

  @override
  String toString() => 'LacquerCommand($label)';
}

/// A search field over a list of commands. The arrow keys move through them and
/// Enter runs one.
///
/// [showLacquerCommandPalette] opens it over the page.
///
/// ```dart
/// LacquerCommandPalette(
///   commands: [LacquerCommand(label: const Text('New book'), onPressed: () {})],
/// )
/// ```
class LacquerCommandPalette extends StatelessWidget {
  /// A palette of [commands].
  const LacquerCommandPalette({
    super.key,
    required this.commands,
    this.onSelected,
    this.hintText,
    this.empty,
    this.autofocus = false,
    this.style,
  });

  /// The commands to search in.
  final List<LacquerCommand> commands;

  /// Called with the command the user chose, after its own
  /// [LacquerCommand.onPressed].
  final ValueChanged<LacquerCommand>? onSelected;

  /// Shown while the field is empty; "Search" in the app's language when null.
  final String? hintText;

  /// Shown when nothing matches; "No results" in the app's language when null.
  final Widget? empty;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [LacquerThemeData.commandPaletteStyle], then
  /// [LacquerThemeData.menuStyle].
  ///
  /// Also uses `iconColor`, `depth` and `shadows`.
  final LacquerStyle? style;

  LacquerStyle? _styleIn(BuildContext context) =>
      lacquerStyleOver(style, LacquerTheme.of(context).commandPaletteStyle);

  RawCommandPalette _body(BuildContext context, ValueChanged<RawCommand>? run) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final rowStyle = lacquerStyleOver(style, theme.commandPaletteStyle);
    final words = RawWidgetsLocalizations.of(context);
    final said = hintText ?? words.searchFieldLabel;
    return RawCommandPalette(
      commands: [
        for (final command in commands)
          RawCommand(
            label: lacquerTextOf(command.label) ?? '',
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
      fieldBuilder: (context, field) => Semantics(
        container: true,
        child: LacquerEntryWell(
          controller: field.controller,
          focusNode: field.focusNode,
          leading: lacquerGlyph(
            context,
            RawGlyph.search,
            size: 18,
            color: c.textMuted,
          ),
          hintText: said,
          semanticLabel: said,
          // Enter runs the lit command and the well keeps the focus.
          onEditingComplete: field.submit,
        ),
      ),
      itemBuilder: (context, command, states) {
        final given = command.data! as LacquerCommand;
        return LacquerMenuRow(
          label: given.label,
          style: rowStyle,
          enabled: command.enabled,
          leading: given.icon,
          trailing: given.shortcut == null ? null : Text(given.shortcut!),
          // The lit command is the keys' (the focus stays in the well); the
          // pointer's row is only hovered, so two rows never read as lit.
          highlighted:
              states.contains(WidgetState.focused) ||
              states.contains(WidgetState.pressed),
          hovered: states.contains(WidgetState.hovered),
        );
      },
      groupBuilder: (context, group) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          LacquerSpacing.medium - 2,
          LacquerSpacing.medium,
          LacquerSpacing.medium,
          LacquerSpacing.tight,
        ),
        child: Semantics(
          header: true,
          child: lacquerCaps(
            Text(group, style: theme.textTheme.label.copyWith(color: c.accent)),
          ),
        ),
      ),
      emptyBuilder: (context) => Padding(
        padding: const EdgeInsets.all(LacquerSpacing.medium),
        child: lacquerText(
          empty ?? Text(words.noResultsLabel),
          style: theme.textTheme.secondary.copyWith(color: c.textMuted),
        ),
      ),
      layoutBuilder: (context, field, results) => RawScrollingBody(
        // A row at least; with less, the field scrolls away with the list.
        minChildHeight: MediaQuery.textScalerOf(context).scale(32) + 16,
        childMayScroll: true,
        top: Padding(
          padding: const EdgeInsets.only(bottom: LacquerSpacing.small),
          child: field,
        ),
        child: results,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final panelStyle = lacquerStyleOver(
      style,
      LacquerTheme.of(context).commandPaletteStyle,
    );
    return _palettePanel(
      _body(
        context,
        onSelected == null
            ? null
            : (c) => onSelected!(c.data! as LacquerCommand),
      ),
      panelStyle,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('commands', commands.length))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

// The palette's panel: 560 wide at most, or as the style sizes it; its
// room round the field and the commands the style's padding.
Widget _palettePanel(Widget child, LacquerStyle? style) {
  final look = RawStyleOf([style], const {});
  return ConstrainedBox(
    constraints: lacquerConstraints(look, maxWidth: 560),
    // It scrolls by itself: the list between the field and the edge.
    child: Builder(
      builder: (context) => lacquerMenuFrame(
        context,
        style: style,
        inside: (padding) => Padding(
          padding: padding.add(
            look.padding(Directionality.of(context)) ??
                const EdgeInsets.all(LacquerSpacing.tight),
          ),
          child: child,
        ),
      ),
    ),
  );
}

/// Opens a [LacquerCommandPalette] with [commands] over the page. Choosing a
/// command closes it.
///
/// [style] uses only `backgroundColor`, `foregroundColor`, `iconColor`, `side`,
/// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
/// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
///
/// ```dart
/// showLacquerCommandPalette(
///   context,
///   commands: [LacquerCommand(label: const Text('New book'), onPressed: () {})],
/// );
/// ```
Future<void> showLacquerCommandPalette(
  BuildContext context, {
  required List<LacquerCommand> commands,
  String? hintText,
  LacquerStyle? style,
}) {
  final theme = LacquerTheme.of(context);
  final palette = LacquerCommandPalette(
    commands: commands,
    hintText: hintText,
    autofocus: true,
    style: style,
  );
  final dressed = lacquerRouteTheme(context);
  return showRawCommandPalette(
    context: context,
    barrierColor: theme.colors.scrim,
    palette: (run) => palette._body(context, run),
    surfaceBuilder: (context, body) => dressed(
      Padding(
        padding: const EdgeInsets.all(LacquerSpacing.regular),
        child: _palettePanel(body, palette._styleIn(context)),
      ),
    ),
  );
}
