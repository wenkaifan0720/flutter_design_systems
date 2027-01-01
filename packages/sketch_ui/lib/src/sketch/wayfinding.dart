/// Sketch's breadcrumb, pagination, step progress, page dots, menu bar and
/// command palette.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'actions.dart' show SketchLink;
import 'button.dart';
import 'icons.dart';
import 'parts/words.dart';
import 'parts/choice_faces.dart' show sketchChoiceOverlay;
import 'parts/field_box.dart';
import 'parts/menu.dart';
import 'parts/spring.dart';
import 'parts/state_wash.dart';
import 'parts/styled.dart';
import 'pencil.dart';
import 'popovers.dart' show SketchMenuItem;
import 'route_theme.dart';
import 'theme.dart';

const double _key = 40;

/// A page in a [SketchBreadcrumb].
///
/// {@category Shell and navigation}
@immutable
class SketchCrumb {
  /// A page with [label].
  const SketchCrumb({required this.label, this.onPressed});

  /// Its label.
  final String label;

  /// Called when it is pressed; null for the page the user is on.
  final VoidCallback? onPressed;

  @override
  String toString() => 'SketchCrumb($label)';
}

/// The path to this page, with a link for each page above it. The last one is
/// this page.
///
/// ```dart
/// SketchBreadcrumb(crumbs: [SketchCrumb(label: 'Library', onPressed: goLibrary), SketchCrumb(label: 'Middlemarch')])
/// ```
///
/// {@category Shell and navigation}
class SketchBreadcrumb extends StatelessWidget {
  /// A breadcrumb with [crumbs].
  const SketchBreadcrumb({super.key, required this.crumbs, this.style});

  /// The pages, from the first to this one.
  final List<SketchCrumb> crumbs;

  /// The style; it overrides [SketchThemeData.breadcrumbStyle].
  /// `foregroundColor` and `textStyle` are for the last page, and `side` is for
  /// the line between two pages. The links have [SketchThemeData.linkStyle].
  ///
  /// Uses only `foregroundColor`, `sideColor`, `side`, `padding` and
  /// `textStyle`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.breadcrumbStyle], const {});
    final side = layered.side;
    final room = layered.padding(Directionality.of(context));
    final trail = Semantics(
      container: true,
      explicitChildNodes: true,
      child: RawTapTargetScope(
        // A slash stands as far from a short step as from a long one.
        targets: RawTapTargets.of(context).inLine,
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: SketchSpacing.small,
          children: [
            for (final (i, crumb) in crumbs.indexed) ...[
              if (i > 0)
                IgnorePointer(
                  child: ExcludeSemantics(
                    child: CustomPaint(
                      size: const Size(8, 16),
                      painter: _SlashPainter(
                        color: side?.style == BorderStyle.none
                            ? const Color(0x00000000)
                            : side?.color ??
                                  layered.sideColor ??
                                  c.disabledLine,
                        width: side?.width ?? 1.3,
                        seed: i,
                        roughness: theme.effects.line,
                      ),
                    ),
                  ),
                ),
              if (i < crumbs.length - 1 && crumb.onPressed != null)
                SketchLink(Text(crumb.label), onPressed: crumb.onPressed)
              else
                Semantics(
                  selected: i == crumbs.length - 1,
                  child: Padding(
                    // The room a link has beside its words.
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Text(
                      crumb.label,
                      style: theme.textTheme.strong
                          .merge(layered.textStyle)
                          .copyWith(color: layered.foregroundColor ?? c.text),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
    return room == null ? trail : Padding(padding: room, child: trail);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IterableProperty<SketchCrumb>('crumbs', crumbs));
  }
}

class _SlashPainter extends CustomPainter {
  const _SlashPainter({
    required this.color,
    required this.seed,
    required this.roughness,
    this.width = 1.3,
  });

  final Color color;
  final int seed;
  final double roughness;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Path();
    SketchPencil.stroke(
      p,
      SketchRandom(seed + 0x2f),
      Offset(size.width - 1, 1),
      Offset(1, size.height - 1),
      0.8 * roughness,
      0,
    );
    canvas.drawPath(
      p,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_SlashPainter old) =>
      old.color != color ||
      old.seed != seed ||
      old.roughness != roughness ||
      old.width != width;
}

/// The page numbers to show for [page] of [count]: the first, the last and
/// [siblings] on each side of [page], with null for a gap.
List<int?> _pagesShown(int page, int count, {required int siblings}) {
  final shown = <int>{1, count};
  for (var p = page - siblings; p <= page + siblings; p++) {
    if (p >= 1 && p <= count) shown.add(p);
  }
  final sorted = shown.toList()..sort();
  final out = <int?>[];
  for (final (i, p) in sorted.indexed) {
    if (i > 0) {
      final gap = p - sorted[i - 1];
      if (gap == 2) {
        out.add(p - 1);
      } else if (gap > 2) {
        out.add(null);
      }
    }
    out.add(p);
  }
  return out;
}

/// Buttons for the previous and the next page, for the first and the last one,
/// and for those round the current one. In a narrow space it shows fewer.
///
/// ```dart
/// SketchPagination(page: page, pageCount: 12, onPageChanged: setPage)
/// ```
///
/// {@category Shell and navigation}
class SketchPagination extends StatelessWidget {
  /// A pagination at [page] of [pageCount].
  const SketchPagination({
    super.key,
    required this.page,
    required this.pageCount,
    required this.onPageChanged,
    this.style,
  }) : assert(pageCount >= 1, 'there is a page'),
       assert(page >= 1 && page <= pageCount, 'page is one of them');

  /// The current page, from 1.
  final int page;

  /// How many pages there are.
  final int pageCount;

  /// Called with the page to show; null disables it.
  final ValueChanged<int>? onPageChanged;

  /// The style; it overrides [SketchThemeData.paginationStyle]. It is for the
  /// page numbers, in each state; by default they are round, and 40 by 40.
  /// `iconColor` and `iconSize` are for the arrows.
  ///
  /// Doesn't use `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final layers = [style, theme.paginationStyle];
    final rest = RawStyleOf(layers, const {});
    final key = sketchControlSize(rest, const Size.square(_key));
    Widget turn(bool next) {
      final to = next ? page + 1 : page - 1;
      final can = to >= 1 && to <= pageCount && onPageChanged != null;
      return SketchIconButton(
        onPressed: can ? () => onPageChanged!(to) : null,
        semanticLabel: next ? words.nextPageTooltip : words.previousPageTooltip,
        icon: sketchGlyph(
          context,
          next ? RawGlyph.chevronEnd : RawGlyph.chevronStart,
          size: rest.iconSize,
          color: rest.iconColor,
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, box) {
        final room = box.maxWidth - 2 * (_key + SketchSpacing.tight);
        final siblings = room >= 7 * (key.width + 2) ? 1 : 0;
        return Semantics(
          container: true,
          explicitChildNodes: true,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              turn(false),
              const SizedBox(width: SketchSpacing.tight),
              Flexible(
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
                            height: key.height,
                            child: Center(
                              child: ExcludeSemantics(
                                child: Text(
                                  '…',
                                  style: theme.textTheme.body.copyWith(
                                    color: c.textMuted,
                                  ),
                                ),
                              ),
                            ),
                          )
                        else
                          _PageKey(
                            key: ValueKey(p),
                            layers: layers,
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
              const SizedBox(width: SketchSpacing.tight),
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
      ..add(IntProperty('pageCount', pageCount));
  }
}

class _PageKey extends StatelessWidget {
  const _PageKey({
    super.key,
    required this.layers,
    required this.label,
    required this.semanticLabel,
    required this.current,
    required this.onPressed,
  });

  final List<RawStyle?> layers;
  final String label;
  final String semanticLabel;
  final bool current;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      semanticSelected: current,
      excludeSemantics: true,
      enabled: onPressed != null || current,
      mouseCursor: sketchCursor(layers),
      builder: (context, given, _) {
        final states = {...given, if (current) WidgetState.selected};
        final layered = RawStyleOf(layers, states);
        final face = sketchControlSize(layered, const Size.square(_key));
        final ink = states.contains(WidgetState.disabled) && !current
            ? c.disabledText
            : layered.foregroundColor ?? (current ? c.onAccent : c.text);
        return SizedBox.fromSize(
          size: face,
          child: SketchStateLayer(
            color:
                layered.overlayColor?.resolve(states) ??
                (current
                    ? null
                    : states.contains(WidgetState.pressed)
                    ? c.pressOverlay
                    : states.contains(WidgetState.hovered)
                    ? c.hoverOverlay
                    : null),
            child: Padding(
              padding: sketchPadding(layered, context, const EdgeInsets.all(3)),
              child: SketchFrame(
                seed: sketchSeed('page$label'),
                decoration: sketchDecoration(
                  theme,
                  layered,
                  SketchDecoration(
                    round: true,
                    fill: current ? c.accent : null,
                    edge: current ? c.accent : null,
                    stroke: theme.stroke,
                  ),
                  corners: const RawCorners.all(RawCorner.full),
                  size: Size(face.width - 6, face.height - 6),
                ),
                child: Center(
                  child: SketchScribble(
                    shown: states.contains(WidgetState.focused),
                    seed: label.hashCode,
                    color: current ? ink : null,
                    child: Text(
                      label,
                      style: theme.textTheme.figure
                          .merge(layered.textStyle)
                          .copyWith(color: ink),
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

/// The steps of a longer task along a line, each with its name. The finished
/// ones have a tick, and the current one is filled.
///
/// ```dart
/// SketchStepProgress(steps: const [Text('Book'), Text('Pace'), Text('Reminders')], currentStep: 1)
/// ```
///
/// {@category Shell and navigation}
class SketchStepProgress extends StatelessWidget {
  /// Progress through [steps], at [currentStep].
  const SketchStepProgress({
    super.key,
    required this.steps,
    required this.currentStep,
    this.style,
  }) : assert(currentStep >= 0, 'a step from 0');

  /// The names of the steps, in order, usually [Text]s.
  final List<Widget> steps;

  /// The index of the current step, or the length of [steps] when all are
  /// finished.
  final int currentStep;

  /// The style; it overrides [SketchThemeData.stepProgressStyle]. It is for the
  /// circle of each step, in each state, 28 by 28 by default. `iconColor` is
  /// for the ticks and the line of the finished steps, and `foregroundColor`
  /// and `textStyle` are for the names. `overlayColor` does nothing.
  ///
  /// Doesn't use `iconSize`, `mouseCursor`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final layers = [style, theme.stepProgressStyle];
    final rest = RawStyleOf(layers, const {});
    final face = sketchControlSize(rest, const Size.square(28));
    final dot = face.height;
    final done = rest.iconColor ?? c.accent;
    final room = rest.padding(Directionality.of(context));
    // A step's figure grows with the text up to 1.3 times (as a calendar's
    // day does), so it stays inside its circle.
    final figures = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3);
    final line = Semantics(
      container: true,
      explicitChildNodes: true,
      child: LayoutBuilder(
        builder: (context, box) {
          final names = _namesScaler(context, box.maxWidth, theme, rest);
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, step) in steps.indexed)
                Expanded(
                  child: Semantics(
                    label: [
                      ?sketchStringOf(step),
                      words.positionLabel(i + 1, steps.length),
                    ].join(', '),
                    selected: i == currentStep,
                    excludeSemantics: true,
                    child: Builder(
                      builder: (context) {
                        final layered = RawStyleOf(layers, {
                          if (i == currentStep) WidgetState.selected,
                        });
                        final own = sketchControlSize(layered, face);
                        return Column(
                          children: [
                            SizedBox(
                              height: dot,
                              child: CustomPaint(
                                painter: _StepLinePainter(
                                  before: i > 0,
                                  after: i < steps.length - 1,
                                  doneBefore: i <= currentStep,
                                  doneAfter: i < currentStep,
                                  ink: done,
                                  pencil: c.hairline,
                                  gap: own.width / 2 + 4,
                                  seed: i,
                                  rtl:
                                      Directionality.of(context) ==
                                      TextDirection.rtl,
                                  roughness: theme.effects.line,
                                ),
                                child: Center(
                                  child: SizedBox.fromSize(
                                    size: own,
                                    child: SketchFrame(
                                      seed: sketchSeed('step$i'),
                                      decoration: sketchDecoration(
                                        theme,
                                        layered,
                                        SketchDecoration(
                                          round: true,
                                          fill: i == currentStep
                                              ? c.accent
                                              : c.surface,
                                          edge: i <= currentStep
                                              ? c.accent
                                              : c.pencil,
                                          stroke: theme.stroke,
                                        ),
                                        corners: const RawCorners.all(
                                          RawCorner.full,
                                        ),
                                        size: own,
                                      ),
                                      foreground: i == currentStep
                                          ? c.onAccent
                                          : c.textMuted,
                                      builder: (context, ink) => Center(
                                        child: i < currentStep
                                            ? CustomPaint(
                                                size: const Size(13, 11),
                                                painter: SketchTickPainter(
                                                  done,
                                                  roughness: theme.effects.line,
                                                ),
                                              )
                                            : Text(
                                                words.formatDecimal(i + 1),
                                                maxLines: 1,
                                                softWrap: false,
                                                textScaler: figures,
                                                style: theme
                                                    .textTheme
                                                    .labelSmall
                                                    .copyWith(color: ink),
                                              ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: SketchSpacing.small),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: SketchSpacing.tight,
                              ),
                              child: MediaQuery(
                                data: MediaQuery.of(context)
                                    .copyWith(textScaler: names),
                                child: sketchSlotText(
                                  step,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodySmall
                                      .merge(layered.textStyle)
                                      .copyWith(
                                        color:
                                            layered.foregroundColor ??
                                            (i == currentStep
                                                ? c.text
                                                : c.textMuted),
                                        fontWeight: i == currentStep
                                            ? FontWeight.w600
                                            : null,
                                      ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
    return room == null ? line : Padding(padding: room, child: line);
  }

  // The names' scaler: the text's, unless one of their words can't fit its
  // step at it; then all names are set smaller, the same size, until the
  // widest word fits (never below 100%), so a name breaks between words.
  TextScaler _namesScaler(
    BuildContext context,
    double width,
    SketchThemeData theme,
    RawStyleOf rest,
  ) {
    final scaler = MediaQuery.textScalerOf(context);
    if (!width.isFinite || steps.isEmpty) return scaler;
    final room = width / steps.length - 2 * SketchSpacing.tight;
    final direction = Directionality.of(context);
    var widest = 0.0;
    for (final (i, step) in steps.indexed) {
      final name = sketchStringOf(step);
      if (name == null) continue;
      final style = theme.textTheme.bodySmall
          .merge(rest.textStyle)
          .copyWith(fontWeight: i == currentStep ? FontWeight.w600 : null);
      for (final word in name.split(RegExp(r'\s+'))) {
        final painter = TextPainter(
          text: TextSpan(text: word, style: style),
          textDirection: direction,
          textScaler: scaler,
          maxLines: 1,
        )..layout();
        widest = math.max(widest, painter.width);
        painter.dispose();
      }
    }
    if (widest <= room) return scaler;
    final size =
        rest.textStyle?.fontSize ?? theme.textTheme.bodySmall.fontSize ?? 14;
    final now = scaler.scale(size) / size;
    return TextScaler.linear(math.max(math.min(1.0, now), now * room / widest));
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<String?>('steps', steps.map(sketchStringOf)))
      ..add(IntProperty('currentStep', currentStep));
  }
}

// The line through a step's cell: in from the side before, out to the side
// after, broken round the circle; inked where the steps are done.
class _StepLinePainter extends CustomPainter {
  const _StepLinePainter({
    required this.before,
    required this.after,
    required this.doneBefore,
    required this.doneAfter,
    required this.ink,
    required this.pencil,
    required this.gap,
    required this.seed,
    required this.rtl,
    required this.roughness,
  });

  final bool before;
  final bool after;
  final bool doneBefore;
  final bool doneAfter;
  final Color ink;
  final Color pencil;
  final double gap;
  final int seed;
  final bool rtl;
  final double roughness;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final mid = size.width / 2;
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    void run(double a, double b, bool done, int s) {
      if (b - a < 2) return;
      final p = Path();
      SketchPencil.stroke(
        p,
        SketchRandom(s),
        Offset(a, y),
        Offset(b, y),
        1.4 * roughness,
        0,
      );
      SketchPencil.ink(
        canvas,
        p,
        pen
          ..color = done ? ink : pencil
          ..strokeWidth = done ? 2 : 1.3,
      );
    }

    final startSide = rtl ? after : before;
    final endSide = rtl ? before : after;
    final startDone = rtl ? doneAfter : doneBefore;
    final endDone = rtl ? doneBefore : doneAfter;
    if (startSide) run(0, mid - gap, startDone, seed * 7 + 1);
    if (endSide) run(mid + gap, size.width, endDone, seed * 7 + 2);
  }

  @override
  bool shouldRepaint(_StepLinePainter old) =>
      old.before != before ||
      old.after != after ||
      old.doneBefore != doneBefore ||
      old.doneAfter != doneAfter ||
      old.ink != ink ||
      old.pencil != pencil ||
      old.rtl != rtl ||
      old.roughness != roughness;
}

/// A dot for each page, the current one larger. With [onPageChanged] a press on
/// a dot goes to its page.
///
/// ```dart
/// SketchPageDots(pageCount: 4, page: page, onPageChanged: setPage)
/// ```
///
/// {@category Shell and navigation}
class SketchPageDots extends StatelessWidget {
  /// Dots for [pageCount] pages, with [page] as the current one.
  const SketchPageDots({
    super.key,
    required this.pageCount,
    required this.page,
    this.onPageChanged,
    this.style,
  }) : assert(page >= 0 && page < pageCount, 'page is one of them');

  /// How many pages.
  final int pageCount;

  /// The index of the current page.
  final int page;

  /// Called with the index of the pressed page; null only shows the dots.
  final ValueChanged<int>? onPageChanged;

  /// The style; it overrides [SketchThemeData.pageDotsStyle]. It is for the
  /// dots, in each state. By default a dot is 8 by 8, and the current one 12 by
  /// 12. `overlayColor`, `foregroundColor`, `textStyle` and `padding` do
  /// nothing.
  ///
  /// Doesn't use `iconColor`, `iconSize`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final layers = [style, theme.pageDotsStyle];
    final spring =
        sketchSpring(RawStyleOf(layers, const {})) ??
        SketchMotion.of(context).stateSpring;
    Color line(RawStyleOf s, Color own) => s.side?.style == BorderStyle.none
        ? const Color(0x00000000)
        : s.side?.color ?? s.sideColor ?? own;
    Widget dot(int i, Set<WidgetState> states) => SketchSpringValue(
      value: i == page ? 1 : 0,
      spring: spring,
      builder: (context, t, _) {
        final off = RawStyleOf(layers, states);
        final on = RawStyleOf(layers, {...states, WidgetState.selected});
        final small = sketchControlSize(off, const Size.square(8)).width;
        final side =
            small +
            (sketchControlSize(on, const Size.square(12)).width - small) * t;
        final shaped = t < 0.5 ? off : on;
        final cell = math.max(20.0, side + 8);
        return SizedBox.square(
          dimension: cell,
          // A pointer shades the dot's own cell, a press darker, as it shades a radio: a wash as wide as the cell, so
          // it never reaches the dot beside it.
          child: SketchStateLayer(
            color: sketchChoiceOverlay(c, states),
            diameter: cell,
            child: Center(
              child: SketchScribble(
                shown: states.contains(WidgetState.focused),
                seed: i,
                child: SizedBox.square(
                  dimension: side,
                  child: SketchFrame(
                    seed: sketchSeed('dot$i'),
                    decoration:
                        sketchDecoration(
                          theme,
                          shaped,
                          SketchDecoration(round: true, stroke: theme.stroke),
                          corners: const RawCorners.all(RawCorner.full),
                          size: Size.square(side),
                        ).copyWith(
                          fill: Color.lerp(
                            off.backgroundColor ?? c.surface,
                            on.backgroundColor ?? c.accent,
                            t,
                          ),
                          edge: Color.lerp(
                            line(off, c.pencil),
                            line(on, c.accent),
                            t,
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
                    mouseCursor: sketchCursor(layers),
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

/// One menu of a [SketchMenuBar].
///
/// {@category Shell and navigation}
@immutable
class SketchMenuBarMenu {
  /// A menu with [label] and [items].
  const SketchMenuBarMenu({required this.label, required this.items});

  /// The title.
  final String label;

  /// The actions, in order.
  final List<SketchMenuItem> items;

  @override
  String toString() => 'SketchMenuBarMenu($label)';
}

/// A menu bar for a desktop app. The left and right arrow keys move between the
/// menus, up and down inside of one.
///
/// ```dart
/// SketchMenuBar(menus: [SketchMenuBarMenu(label: 'Book', items: [SketchMenuItem(label: 'New book', onPressed: addBook)])])
/// ```
///
/// {@category Shell and navigation}
class SketchMenuBar extends StatelessWidget {
  /// A menu bar with [menus].
  const SketchMenuBar({
    super.key,
    required this.menus,
    this.semanticLabel,
    this.style,
    this.menuStyle,
  });

  /// The menus, in order.
  final List<SketchMenuBarMenu> menus;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style; it overrides [SketchThemeData.menuBarStyle]. `side` is the line
  /// below the bar. `overlayColor`, `foregroundColor`, `textStyle` and
  /// `padding` are for the titles of the menus, in each state. `shape`,
  /// `corners` and `shadows` do nothing.
  ///
  /// Doesn't use `iconColor`, `iconSize`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final SketchStyle? style;

  /// The style of the menus; it overrides [SketchThemeData.menuStyle].
  final SketchStyle? menuStyle;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.menuBarStyle];
    final rest = RawStyleOf(layers, const {});
    final side = rest.side;
    final menu = [menuStyle, theme.menuStyle];
    final panel = RawStyleOf(menu, const {});
    return RawMenuBar(
      semanticLabel: semanticLabel,
      mouseCursor: sketchCursor(layers),
      menus: [
        for (final menu in menus)
          RawMenuEntry(
            label: menu.label,
            children: [
              for (final item in menu.items)
                RawMenuEntry(
                  label: item.label,
                  onPressed: item.onPressed,
                  shortcut: item.shortcut,
                  checked: item.checked,
                  isDestructiveAction: item.isDestructiveAction,
                  data: item,
                ),
            ],
          ),
      ],
      // The menus wrap onto a second line where their words outgrow the
      // width (twice the text on a phone), each at least a key tall.
      barBuilder: (context, items) {
        final bar = SketchRule(
          color: side?.style == BorderStyle.none
              ? const Color(0x00000000)
              : side?.color ?? rest.sideColor ?? c.hairline,
          width: side?.width ?? 1.2,
          side: AxisDirection.down,
          seed: 0x6d62,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final item in items)
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: math.max(
                        RawTapTargets.of(context).touch.height,
                        rest.minimumSize?.height ?? _key,
                      ),
                    ),
                    child: item,
                  ),
              ],
            ),
          ),
        );
        return switch (rest.backgroundColor) {
          final paper? => ColoredBox(color: paper, child: bar),
          null => bar,
        };
      },
      itemBuilder: (context, entry, level, states) {
        if (level == RawMenuLevel.menu) {
          return sketchMenuEntryRow(entry, states, styles: menu);
        }
        final layered = RawStyleOf(layers, states);
        final open =
            states.contains(WidgetState.selected) ||
            states.contains(WidgetState.pressed);
        final wash =
            layered.overlayColor?.resolve(states) ??
            (open
                ? c.pressOverlay
                : states.contains(WidgetState.hovered)
                ? c.hoverOverlay
                : null);
        return DecoratedBox(
          decoration: BoxDecoration(
            color: wash,
            borderRadius:
                layered.borderRadius ??
                const BorderRadius.all(Radius.circular(4)),
          ),
          child: Padding(
            padding: sketchPadding(
              layered,
              context,
              const EdgeInsets.symmetric(horizontal: SketchSpacing.medium),
            ),
            child: Center(
              widthFactor: 1,
              child: SketchScribble(
                shown: states.contains(WidgetState.focused),
                seed: sketchSeed(entry.label),
                child: Text(
                  entry.label,
                  maxLines: 1,
                  style: theme.textTheme.label
                      .merge(layered.textStyle)
                      .copyWith(
                        color:
                            layered.foregroundColor ??
                            (open ? c.accent : c.text),
                      ),
                ),
              ),
            ),
          ),
        );
      },
      surfaceBuilder: (context, info, items) => SketchPanelReveal(
        animation: info.animation,
        below: info.side != RawPopoverSide.above,
        child: ConstrainedBox(
          constraints: sketchConstraints(
            panel,
            minWidth: sketchMenuMinWidth,
            maxWidth: sketchMenuMaxWidth,
          ),
          child: IntrinsicWidth(
            child: SketchPanel(
              style: panel,
              maxHeight: sketchMenuHeight(panel, info.maxSize.height, 420),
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
    properties.add(IterableProperty<SketchMenuBarMenu>('menus', menus));
  }
}

/// A command of a [SketchCommandPalette].
///
/// {@category Shell and navigation}
@immutable
class SketchCommand {
  /// A command with [label].
  const SketchCommand({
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

  @override
  String toString() => 'SketchCommand($label)';
}

/// A command palette: a search field with a list of commands that gets shorter
/// as the user types. The arrow keys move through the list and Enter runs the
/// highlighted command.
///
/// To show it over a page, use [showSketchCommandPalette].
///
/// ```dart
/// SketchCommandPalette(commands: [SketchCommand(label: 'New book', onPressed: addBook)])
/// ```
///
/// {@category Shell and navigation}
class SketchCommandPalette extends StatelessWidget {
  /// A palette of [commands].
  const SketchCommandPalette({
    super.key,
    required this.commands,
    this.onSelected,
    this.hintText,
    this.emptyText,
    this.autofocus = false,
    this.style,
    this.fieldStyle,
  });

  /// The commands, in order.
  final List<SketchCommand> commands;

  /// Called with the command the user chose, after its
  /// [SketchCommand.onPressed].
  final ValueChanged<SketchCommand>? onSelected;

  /// Shown while the search field is empty; null says "Search" in the user's
  /// language.
  final String? hintText;

  /// The text of the list when nothing matches; null says "No results" in the
  /// user's language.
  final String? emptyText;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The style; it overrides [SketchThemeData.commandPaletteStyle]. It is at
  /// most 560 wide by default. `overlayColor`, `foregroundColor`, `textStyle`,
  /// `iconColor`, `iconSize` and `mouseCursor` are for the rows, in each state.
  final SketchStyle? style;

  /// The style of the search field; it overrides
  /// [SketchThemeData.textFieldStyle]. See [SketchTextField.style].
  final SketchStyle? fieldStyle;

  RawCommandPalette _body(BuildContext context, ValueChanged<RawCommand>? run) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final said = hintText ?? words.searchFieldLabel;
    final layers = [style, theme.commandPaletteStyle];
    final box = [fieldStyle, theme.textFieldStyle];
    final typed = RawStyleOf(box, const {});
    return RawCommandPalette(
      mouseCursor: sketchCursor(layers),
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
      fieldBuilder: (context, field) => Semantics(
        container: true,
        textField: true,
        label: said,
        child: SketchFocusShown(
          node: field.focusNode,
          builder: (context, focused, shown) => SketchFieldBox(
            style: RawStyleOf(box, {if (focused) WidgetState.focused}),
            focused: focused,
            focusShown: shown,
            seed: 0x6370,
            padding: const EdgeInsetsDirectional.only(start: 12, end: 14),
            child: Row(
              children: [
                sketchGlyph(
                  context,
                  RawGlyph.search,
                  size: typed.iconSize ?? 18,
                  color: typed.iconColor ?? c.textMuted,
                ),
                const SizedBox(width: SketchSpacing.small),
                Expanded(
                  child: SketchEditable(
                    controller: field.controller,
                    focusNode: field.focusNode,
                    hintText: said,
                    onEditingComplete: field.submit,
                    textStyle: typed.textStyle,
                    color: typed.foregroundColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      itemBuilder: (context, command, states) {
        final given = command.data! as SketchCommand;
        final highlighted = states.contains(WidgetState.focused);
        // The row Enter runs keeps the press wash, and the zigzag under its
        // words once a key has moved (the look's focus); a row under the
        // pointer alone takes the lighter hover wash.
        return _PaletteRow(
          highlighted: highlighted,
          builder: (context, shown) => SketchMenuRow(
            styles: layers,
            label: given.label,
            enabled: command.enabled,
            leading: given.icon == null ? null : sketchIconSlot(given.icon!),
            trailing: given.shortcut == null ? null : Text(given.shortcut!),
            focused: shown,
            highlighted: highlighted || states.contains(WidgetState.pressed),
            hovered: states.contains(WidgetState.hovered),
          ),
        );
      },
      groupBuilder: (context, group) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          SketchSpacing.medium,
          SketchSpacing.medium,
          SketchSpacing.medium,
          SketchSpacing.tight,
        ),
        child: Semantics(
          header: true,
          child: Text(
            group,
            style: theme.textTheme.labelSmall.copyWith(color: c.textMuted),
          ),
        ),
      ),
      emptyBuilder: (context) => Padding(
        padding: const EdgeInsets.all(SketchSpacing.medium),
        child: Text(
          emptyText ?? words.noResultsLabel,
          style: theme.textTheme.bodySmall.copyWith(color: c.textMuted),
        ),
      ),
      layoutBuilder: (context, field, results) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          field,
          const SizedBox(height: SketchSpacing.small),
          Flexible(child: results),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => _palettePanel(
    style,
    _body(
      context,
      onSelected == null ? null : (c) => onSelected!(c.data! as SketchCommand),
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

// A command palette's row, told whether its highlight shows as focus: the
// highlighted row, once the last input was a key.
class _PaletteRow extends StatefulWidget {
  const _PaletteRow({required this.highlighted, required this.builder});

  final bool highlighted;

  final Widget Function(BuildContext context, bool shown) builder;

  @override
  State<_PaletteRow> createState() => _PaletteRowState();
}

class _PaletteRowState extends State<_PaletteRow> {
  bool _shown = false;
  bool _quiet = true;
  late final RawFocusShown _watch = RawFocusShown((shown) {
    if (_quiet) {
      _shown = shown;
    } else if (mounted && shown != _shown) {
      setState(() => _shown = shown);
    }
  });

  @override
  void initState() {
    super.initState();
    _watch.onFocusChange(widget.highlighted);
    _quiet = false;
  }

  @override
  void didUpdateWidget(_PaletteRow old) {
    super.didUpdateWidget(old);
    if (old.highlighted == widget.highlighted) return;
    _quiet = true;
    _watch.onFocusChange(widget.highlighted);
    _quiet = false;
  }

  @override
  void dispose() {
    _watch.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, widget.highlighted && _shown);
}

Widget _palettePanel(SketchStyle? style, Widget child) => Builder(
  builder: (context) {
    final sheet = RawStyleOf([
      style,
      SketchTheme.of(context).commandPaletteStyle,
    ], const {});
    return ConstrainedBox(
      constraints: sketchConstraints(sheet, maxWidth: 560),
      child: SketchPanel(
        style: sheet,
        padding: sketchPadding(
          sheet,
          context,
          const EdgeInsets.all(SketchSpacing.small),
        ),
        child: child,
      ),
    );
  },
);

/// Shows a [SketchCommandPalette] with [commands] over the page and runs the
/// chosen command. [hintText] is the text of the empty search field.
///
/// [style] and [fieldStyle] work as [SketchCommandPalette.style] and
/// [SketchCommandPalette.fieldStyle].
///
/// ```dart
/// showSketchCommandPalette(context, commands: [SketchCommand(label: 'New book', onPressed: addBook)])
/// ```
///
/// {@category Shell and navigation}
Future<void> showSketchCommandPalette(
  BuildContext context, {
  required List<SketchCommand> commands,
  String? hintText,
  SketchStyle? style,
  SketchStyle? fieldStyle,
}) {
  final theme = SketchTheme.of(context);
  final dressed = sketchRouteTheme(context);
  return showRawCommandPalette(
    context: context,
    barrierColor: theme.colors.scrim,
    palette: (run) => SketchCommandPalette(
      commands: commands,
      hintText: hintText,
      autofocus: true,
      style: style,
      fieldStyle: fieldStyle,
    )._body(context, run),
    surfaceBuilder: (context, palette) => dressed(
      Padding(
        padding: const EdgeInsets.all(SketchSpacing.regular),
        child: _palettePanel(style, palette),
      ),
    ),
  );
}
