/// Sketch's wayfinding: a breadcrumb trail, page keys, a step line, page
/// dots, a desktop menu bar and a command palette.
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
import 'theme.dart';

const double _key = 40;

/// One place in a [SketchBreadcrumb].
///
/// {@category Shell and navigation}
@immutable
class SketchCrumb {
  /// A place named [label]; [onPressed] goes back to it.
  const SketchCrumb({required this.label, this.onPressed});

  /// Its name.
  final String label;

  /// What a press does; null: it is only said.
  final VoidCallback? onPressed;

  @override
  String toString() => 'SketchCrumb($label)';
}

/// A breadcrumb trail: the places above the reader's as underlined links,
/// a short pencil slash between them, the current place last in plain colour
/// (said as the current one). It wraps where it runs out of space.
///
/// ```dart
/// SketchBreadcrumb(crumbs: [SketchCrumb(label: 'Library', onPressed: goLibrary), SketchCrumb(label: 'Middlemarch')])
/// ```
///
/// {@category Shell and navigation}
class SketchBreadcrumb extends StatelessWidget {
  /// A trail of [crumbs], the current place last.
  const SketchBreadcrumb({super.key, required this.crumbs, this.style});

  /// The places, outermost first.
  final List<SketchCrumb> crumbs;

  /// Overrides, over [SketchThemeData.breadcrumbStyle]: the current place's
  /// text ([RawStyle.foregroundColor], [RawStyle.textStyle]), the slash between
  /// places ([RawStyle.side], else [RawStyle.sideColor]) and the trail's space
  /// ([RawStyle.padding]). The places above are links, as
  /// [SketchThemeData.linkStyle] draws them. `fill`, `overlay`, `shape`,
  /// `borderRadius`, `corners` and `shadows` don't apply: a trail is text
  /// on the page.
  ///
  /// Reads only `foreground`, `edge`, `side`, `padding` and `textStyle`.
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
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: SketchSpacing.small,
        children: [
          for (final (i, crumb) in crumbs.indexed) ...[
            if (i > 0)
              ExcludeSemantics(
                child: CustomPaint(
                  size: const Size(8, 16),
                  painter: _SlashPainter(
                    color: side?.style == BorderStyle.none
                        ? const Color(0x00000000)
                        : side?.color ?? layered.sideColor ?? c.disabledLine,
                    width: side?.width ?? 1.3,
                    seed: i,
                    roughness: theme.effects.line,
                  ),
                ),
              ),
            if (i < crumbs.length - 1 && crumb.onPressed != null)
              SketchLink(Text(crumb.label), onPressed: crumb.onPressed)
            else
              Semantics(
                selected: i == crumbs.length - 1,
                child: Text(
                  crumb.label,
                  style: theme.textTheme.strong
                      .merge(layered.textStyle)
                      .copyWith(color: layered.foregroundColor ?? c.text),
                ),
              ),
          ],
        ],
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

/// The pages a key row shows round [page]: the first, the last, the
/// current with [siblings] each side, null where a run is left out.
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

/// Page keys: back and on, the first and last pages and those round the
/// current one as figures, a run left out as an ellipsis. The current
/// page is circled in the accent and said as the current one; a narrow row
/// shows fewer keys.
///
/// ```dart
/// SketchPagination(page: page, pageCount: 12, onPageChanged: setPage)
/// ```
///
/// {@category Shell and navigation}
class SketchPagination extends StatelessWidget {
  /// Pages 1 to [pageCount], [page] current.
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

  /// A page chosen; null turns the keys off.
  final ValueChanged<int>? onPageChanged;

  /// Overrides, over [SketchThemeData.paginationStyle], for each page key's
  /// state (selected for the current page, hovered, pressed, focused,
  /// disabled): its paper ([RawStyle.backgroundColor]; the colour on the current page of
  /// its own), its line ([RawStyle.side], else [RawStyle.sideColor]), its outline
  /// (a circle unless [RawStyle.shape], [RawStyle.borderRadius] or
  /// [RawStyle.corners] give another), [RawStyle.shadows], its overlay
  /// ([RawStyle.overlayColor]), its figure ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]), the space round its circle ([RawStyle.padding]),
  /// its size (40 square of its own) and its pointer
  /// ([RawStyle.mouseCursor]); the glyphs of the keys back and on
  /// ([RawStyle.iconColor], [RawStyle.iconSize]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `mouseCursor` and
  /// `shadows`.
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

/// A step line: each step a pencil circle on one line, the steps done
/// ticked in the accent, the current one inked in, those to come in pencil;
/// each name under its circle. A screen reader hears "Step 2 of 4" with
/// the name, and which is the current one.
///
/// ```dart
/// SketchStepProgress(steps: const [Text('Book'), Text('Pace'), Text('Reminders')], currentStep: 1)
/// ```
///
/// {@category Shell and navigation}
class SketchStepProgress extends StatelessWidget {
  /// [steps] by name, [currentStep] (from 0) the one the reader is on.
  const SketchStepProgress({
    super.key,
    required this.steps,
    required this.currentStep,
    this.style,
  }) : assert(currentStep >= 0, 'a step from 0');

  /// The steps' names, in order (a [Text] takes the small reading hand,
  /// centred; all names shrink alike until their widest word fits).
  final List<Widget> steps;

  /// The step the reader is on, from 0; [steps].length when all are done.
  final int currentStep;

  /// Overrides, over [SketchThemeData.stepProgressStyle], for each step's
  /// state (selected for the current one): its circle's paper
  /// ([RawStyle.backgroundColor]), line ([RawStyle.side], else [RawStyle.sideColor]),
  /// outline ([RawStyle.shape], [RawStyle.borderRadius] or
  /// [RawStyle.corners]; a circle of its own), [RawStyle.shadows] and size
  /// (28 square of its own); the colour of what is done, the tick and the line
  /// ([RawStyle.iconColor]); the names ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]) and the space round it all ([RawStyle.padding]).
  /// `overlay` doesn't apply: a step takes no press.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and `shadows`.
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
                                      child: Center(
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
                                                    .copyWith(
                                                      color: i == currentStep
                                                          ? c.onAccent
                                                          : c.textMuted,
                                                    ),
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
      canvas.drawPath(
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

/// Page dots: one pencil dot a page, the current one inked and larger.
/// With [onPageChanged] each dot is a key ("2 of 5"); without, the row is
/// said once as where the reader is.
///
/// ```dart
/// SketchPageDots(pageCount: 4, page: page, onPageChanged: setPage)
/// ```
///
/// {@category Shell and navigation}
class SketchPageDots extends StatelessWidget {
  /// [pageCount] dots, [page] current.
  const SketchPageDots({
    super.key,
    required this.pageCount,
    required this.page,
    this.onPageChanged,
    this.style,
  }) : assert(page >= 0 && page < pageCount, 'page is one of them');

  /// How many pages.
  final int pageCount;

  /// The current page, from 0.
  final int page;

  /// A page chosen; null: the dots only show.
  final ValueChanged<int>? onPageChanged;

  /// Overrides, over [SketchThemeData.pageDotsStyle], for each dot's state
  /// (selected for the current page, hovered, pressed, focused): its paper
  /// ([RawStyle.backgroundColor]), its line ([RawStyle.side], else [RawStyle.sideColor]),
  /// its outline ([RawStyle.shape], [RawStyle.borderRadius] or
  /// [RawStyle.corners]; a circle of its own), [RawStyle.shadows], its size
  /// ([RawStyle.fixedSize], at least [RawStyle.minimumSize], at most
  /// [RawStyle.maximumSize]; 8, the current 12, of its own), the spring it
  /// grows on ([RawStyle.motion]) and its pointer ([RawStyle.mouseCursor]).
  /// `overlay`, `foreground`, `textStyle` and `padding` don't apply: a
  /// dot is a pencil mark.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `mouseCursor`, `shadows` and
  /// `motion`.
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
  /// A menu named [label] holding [items].
  const SketchMenuBarMenu({required this.label, required this.items});

  /// Its name on the bar.
  final String label;

  /// What it holds.
  final List<SketchMenuItem> items;

  @override
  String toString() => 'SketchMenuBarMenu($label)';
}

/// The desktop's menu bar: a strip of paper ruled in pencil under it, each
/// menu's name in the hand; the open one shaded, its menu on a sheet under
/// it. The arrows walk the bar and its menus.
///
/// ```dart
/// SketchMenuBar(menus: [SketchMenuBarMenu(label: 'Book', items: [SketchMenuItem(label: 'New book', onPressed: addBook)])])
/// ```
///
/// {@category Shell and navigation}
class SketchMenuBar extends StatelessWidget {
  /// A bar of [menus].
  const SketchMenuBar({
    super.key,
    required this.menus,
    this.semanticLabel,
    this.style,
    this.menuStyle,
  });

  /// The menus, in order.
  final List<SketchMenuBarMenu> menus;

  /// What a screen reader calls the bar.
  final String? semanticLabel;

  /// Overrides, over [SketchThemeData.menuBarStyle]: the strip's paper
  /// ([RawStyle.backgroundColor]) and the pencil rule under it ([RawStyle.side], else
  /// [RawStyle.sideColor]); each menu's name on it, for its state (selected while
  /// its menu is open, hovered, pressed, focused): its overlay
  /// ([RawStyle.overlayColor]) and corners ([RawStyle.borderRadius]), its text
  /// ([RawStyle.foregroundColor], [RawStyle.textStyle]), its space
  /// ([RawStyle.padding]), its height ([RawStyle.minimumSize]; never under
  /// a finger's) and its pointer ([RawStyle.mouseCursor]). `shape`,
  /// `corners` and `shadows` don't apply: the bar is a ruled strip of the
  /// page.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `mouseCursor` and `shadows`.
  final SketchStyle? style;

  /// Overrides for the menus it opens, over [SketchThemeData.menuStyle], as
  /// [SketchMenu.style] reads them.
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

/// One command of a [SketchCommandPalette].
///
/// {@category Shell and navigation}
@immutable
class SketchCommand {
  /// A command named [label] that does [onPressed].
  const SketchCommand({
    required this.label,
    required this.onPressed,
    this.group,
    this.icon,
    this.shortcut,
    this.keywords = const [],
  });

  /// Its name.
  final String label;

  /// What it does; null shows it off.
  final VoidCallback? onPressed;

  /// The heading it is listed under.
  final String? group;

  /// Its glyph.
  final Widget? icon;

  /// Its keys, as the reader's keyboard writes them (⌘N).
  final String? shortcut;

  /// Other text it is found by.
  final List<String> keywords;

  @override
  String toString() => 'SketchCommand($label)';
}

/// A command palette: a search box over the commands it finds, grouped
/// under hand-lettered headings, on a sheet of paper. Up and Down walk
/// the list (the highlighted row shaded); Enter runs it.
/// [showSketchCommandPalette] opens it over the page.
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

  /// The commands it searches.
  final List<SketchCommand> commands;

  /// A command run (after its own [SketchCommand.onPressed]).
  final ValueChanged<SketchCommand>? onSelected;

  /// What the empty box says; null: the app's word for search.
  final String? hintText;

  /// What it says when nothing matches; null: the app's "No results".
  final String? emptyText;

  /// Whether the box takes the focus once built.
  final bool autofocus;

  /// Overrides, over [SketchThemeData.commandPaletteStyle]: the sheet's
  /// paper ([RawStyle.backgroundColor]), its line ([RawStyle.side], else
  /// [RawStyle.sideColor]), its outline ([RawStyle.shape],
  /// [RawStyle.borderRadius] or [RawStyle.corners]), [RawStyle.shadows],
  /// its space ([RawStyle.padding]) and its size (560 wide at most of its
  /// own); and each command's row, for its state (disabled, focused,
  /// hovered): its overlay ([RawStyle.overlayColor]) and corners
  /// ([RawStyle.borderRadius]), its text ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]), its glyphs ([RawStyle.iconColor],
  /// [RawStyle.iconSize]), its height ([RawStyle.minimumSize]) and its
  /// pointer ([RawStyle.mouseCursor]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `mouseCursor`,
  /// `shadows`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final SketchStyle? style;

  /// Overrides for the search box, over [SketchThemeData.textFieldStyle]:
  /// its paper, overlay, line, outline, shadows, space and size, as a text
  /// field reads them; the typed text ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]) and the glyph ([RawStyle.iconColor],
  /// [RawStyle.iconSize]).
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

/// Opens a [SketchCommandPalette] of [commands] over the page, the page
/// dimmed under it; a command chosen closes it and runs. [style] and
/// [fieldStyle] are the palette's [SketchCommandPalette.style] and
/// [SketchCommandPalette.fieldStyle].
///
/// ```dart
/// showSketchCommandPalette(context, commands: [SketchCommand(label: 'New book', onPressed: addBook)])
/// ```
///
/// {@category Shell and navigation}
///
/// [style] reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`,
/// `side`, `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
/// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `mouseCursor` and
/// `shadows`.
Future<void> showSketchCommandPalette(
  BuildContext context, {
  required List<SketchCommand> commands,
  String? hintText,
  SketchStyle? style,
  SketchStyle? fieldStyle,
}) {
  final theme = SketchTheme.of(context);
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
    surfaceBuilder: (context, palette) => SketchTheme(
      data: theme,
      child: Padding(
        padding: const EdgeInsets.all(SketchSpacing.regular),
        child: _palettePanel(style, palette),
      ),
    ),
  );
}
