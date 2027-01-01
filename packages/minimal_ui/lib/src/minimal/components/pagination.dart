/// Page numbers, page dots and steps.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../glyphs.dart';
import '../helpers/cap_label.dart';
import '../helpers/pointer_tint.dart';
import '../helpers/controls.dart';
import '../helpers/kit_paint.dart';
import '../helpers/styled.dart';
import '../helpers/slots.dart';
import '../helpers/tap_band.dart';
import '../localizations.dart';
import '../theme.dart';
import 'icon_button.dart';
import 'pressable.dart';

/// The page numbers to show, from 0; null stands for a gap.
List<int?> _pages(int page, int count, int siblings) {
  final shown = <int>{0, count - 1};
  for (var i = page - siblings; i <= page + siblings; i++) {
    if (i >= 0 && i < count) shown.add(i);
  }
  final sorted = shown.toList()..sort();
  final out = <int?>[];
  for (var i = 0; i < sorted.length; i++) {
    if (i > 0 && sorted[i] - sorted[i - 1] > 1) {
      // A gap of one page shows that page rather than an ellipsis.
      if (sorted[i] - sorted[i - 1] == 2) {
        out.add(sorted[i] - 1);
      } else {
        out.add(null);
      }
    }
    out.add(sorted[i]);
  }
  return out;
}

/// The page numbers of a long list, with a button for the page before and the
/// next one. In a narrow space it says "Page 3 of 12".
///
/// ```dart
/// MinimalPagination(page: page, pageCount: 12, onPageChanged: (p) => setState(() => page = p))
/// ```
class MinimalPagination extends StatelessWidget {
  /// The page numbers for [pageCount] pages.
  const MinimalPagination({
    super.key,
    required this.page,
    required this.pageCount,
    this.onPageChanged,
    this.siblings = 1,
    this.style,
  }) : assert(pageCount > 0, 'a pager holds at least one page'),
       assert(
         page >= 0 && page < pageCount,
         'page counts from 0 to pageCount - 1',
       ),
       assert(siblings >= 0, 'siblings is never negative');

  /// The current page, counted from 0. It is shown as 1.
  final int page;

  /// How many pages there are.
  final int pageCount;

  /// Called with the page that is pressed, counted from 0; null disables it.
  final ValueChanged<int>? onPageChanged;

  /// How many numbers show on each side of the current one.
  final int siblings;

  /// The style of a page number, over [MinimalComponentThemes.pagination];
  /// [WidgetState.selected] is the current one. `iconSize` and `iconColor` are
  /// for the arrows.
  ///
  /// Also uses `iconColor`.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final l = MinimalLocalizations.of(context);
    final change = onPageChanged;
    final current = page.clamp(0, pageCount - 1);
    final styles = [style, t.components.pagination];
    final so = RawStyleOf(styles, const {});
    final back = MinimalIconButton(
      MinimalGlyph(
        RawGlyph.chevronStart,
        size: so.iconSize,
        color: so.iconColor,
      ),
      variant: MinimalIconButtonVariant.ghost,
      semanticLabel: l.previousPage,
      onPressed: change == null || current == 0
          ? null
          : () => change(current - 1),
    );
    final on = MinimalIconButton(
      MinimalGlyph(RawGlyph.chevronEnd, size: so.iconSize, color: so.iconColor),
      variant: MinimalIconButtonVariant.ghost,
      semanticLabel: l.nextPage,
      onPressed: change == null || current == pageCount - 1
          ? null
          : () => change(current + 1),
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: LayoutBuilder(
        builder: (context, box) {
          if (box.maxWidth < 360) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                back,
                // Large text in a narrow column wraps between the arrows.
                Flexible(
                  child: Padding(
                    padding: MinimalInsets.horizontal12,
                    child: minimalCapLabel(
                      Text(
                        l.pageOf(current + 1, pageCount),
                        textAlign: TextAlign.center,
                        style: so.text(
                          t.bodySmall,
                          so.foregroundColor ?? t.mutedForeground,
                        ),
                      ),
                    ),
                  ),
                ),
                on,
              ],
            );
          }
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              back,
              const SizedBox.square(dimension: MinimalSpacing.s4),
              for (final p in _pages(current, pageCount, siblings)) ...[
                if (p == null)
                  // Three dots on the figures' middle, not a full stop's
                  // baseline: the gap reads on the numbers' line.
                  SizedBox(
                    width: MinimalChromeMetrics.control,
                    child: ExcludeSemantics(
                      child: Center(
                        heightFactor: 1,
                        child: MinimalGlyph(
                          RawGlyph.more,
                          size: so.iconSize ?? MinimalIconSize.i16,
                          color: so.iconColor,
                        ),
                      ),
                    ),
                  )
                else
                  _PageCell(
                    number: p + 1,
                    current: p == current,
                    label: l.pageOf(p + 1, pageCount),
                    onPressed: change == null ? null : () => change(p),
                    styles: styles,
                  ),
                const SizedBox.square(dimension: MinimalSpacing.s2),
              ],
              const SizedBox.square(dimension: MinimalSpacing.s2),
              on,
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
      ..add(IntProperty('page', page))
      ..add(IntProperty('pageCount', pageCount))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onPageChanged',
          onPageChanged,
        ),
      )
      ..add(IntProperty('siblings', siblings, defaultValue: 1))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

class _PageCell extends StatelessWidget {
  const _PageCell({
    required this.number,
    required this.current,
    required this.label,
    required this.onPressed,
    required this.styles,
  });

  final int number;
  final bool current;
  final String label;
  final VoidCallback? onPressed;
  final List<MinimalStyle?> styles;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf(styles, {
      if (current) WidgetState.selected,
      if (onPressed == null && !current) WidgetState.disabled,
    });
    final shape = so.outlineOr(t, RawCorner.small, t.shapes.small);
    final size = t.density.height(MinimalChromeMetrics.control);
    final edge = so.sideColor;
    // The current page is no control (pressing it would go nowhere), so the
    // pressable hands back its bare face; its own node still says which page
    // this is and that it is the current one.
    final cell = MinimalPressable(
      onPressed: current ? null : onPressed,
      selected: current,
      shape: shape,
      style: so.press,
      semanticLabel: label,
      child: Container(
        constraints: so.boxConstraints(
          BoxConstraints(minWidth: size, minHeight: size),
        ),
        padding:
            so.paddingIn(context) ??
            const EdgeInsets.symmetric(horizontal: MinimalSpacing.s4),
        decoration: minimalFrame(
          shape,
          fill: so.backgroundColor ?? (current ? t.card : null),
          side:
              so.side ??
              (current || edge != null
                  ? minimalLineSide(edge ?? t.input, t.borderWidth)
                  : BorderSide.none),
          shadows: so.lift(t, null),
        ),
        // The number on the cell's middle, the cell its own size in a
        // loose box.
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: ExcludeSemantics(
            child: minimalCapLabel(
              Text(
                RawWidgetsLocalizations.of(context).formatDecimal(number),
                style: so.text(
                  current ? t.mono.semibold : t.mono,
                  so.foregroundColor ??
                      (current ? t.foreground : t.mutedForeground),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    if (!current) return cell;
    return Semantics(
      container: true,
      button: true,
      selected: true,
      label: label,
      child: cell,
    );
  }
}

/// A dot for each page of a carousel or an introduction, with the current one
/// longer. With [onPageChanged], a tap before or after it goes one page back or
/// on.
///
/// ```dart
/// MinimalPageDots(pageCount: 4, page: page, onPageChanged: controller.jumpToPage)
/// ```
class MinimalPageDots extends StatefulWidget {
  /// Dots for [pageCount] pages.
  const MinimalPageDots({
    super.key,
    required this.pageCount,
    required this.page,
    this.onPageChanged,
    this.position,
    this.style,
  }) : assert(pageCount > 0, 'dots for at least one page'),
       assert(
         page >= 0 && page < pageCount,
         'selectedIndex counts from 0 to count - 1',
       );

  /// How many pages there are.
  final int pageCount;

  /// The current page, counted from 0.
  final int page;

  /// Called with the page before or after the current one; null shows only the
  /// dots.
  final ValueChanged<int>? onPageChanged;

  /// Where a swipe is, in pages: 1.5 is half way from the second to the third.
  /// Null moves the dot when [page] changes.
  final double? position;

  /// The style of a dot, over [MinimalComponentThemes.pageDots]. The
  /// `backgroundColor` for [WidgetState.selected] is the current one's; the
  /// rest is the same for all.
  ///
  /// Doesn't use `foregroundColor`, `textStyle`, `iconSize`, `depth`,
  /// `shadows`, `overlayColor` and `tapTargetSize`.
  final MinimalStyle? style;

  static const double _dot = 6;
  static const double _long = 18;
  static const double _cell = 16;

  /// The width of a dot with the space around it.
  static const double _pitch = _dot + 2 * MinimalSpacing.s4;

  @override
  State<MinimalPageDots> createState() => _MinimalPageDotsState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('pageCount', pageCount))
      ..add(IntProperty('page', page))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onPageChanged',
          onPageChanged,
        ),
      )
      ..add(DoubleProperty('position', position, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

class _MinimalPageDotsState extends State<MinimalPageDots> {
  // Focus shows as ui_core's parts show it: after a key, not after a
  // click (on the web, a click that focuses through semantics too).
  late final RawFocusShown _shown = RawFocusShown((shown) {
    if (mounted) setState(() => _focus = shown);
  });

  @override
  void dispose() {
    _shown.dispose();
    super.dispose();
  }

  bool _focus = false;
  bool _over = false;
  bool _down = false;

  void _step(int by) {
    final next = widget.page + by;
    if (next < 0 || next >= widget.pageCount) return;
    widget.onPageChanged?.call(next);
  }

  // The run's measure as last laid out: a dot's cell across, and the
  // current dot's with its air.
  double _pitch = MinimalPageDots._pitch;
  double _longCell = MinimalPageDots._long + 2 * MinimalSpacing.s4;

  // A tap before the current dot steps back, after it on.
  void _tapAt(Offset at, bool rtl) {
    final pitch = _pitch;
    final start = widget.page * pitch;
    final end = start + _longCell;
    final x = rtl ? context.size!.width - at.dx : at.dx;
    if (x < start) _step(-1);
    if (x > end) _step(1);
  }

  // The dots hug their run on their start, whatever stretches them: the
  // control is as wide as the dots it steps through, not its column.
  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    widthFactor: 1,
    heightFactor: 1,
    child: _control(context),
  );

  Widget _control(BuildContext context) {
    final t = context.minimalTheme;
    final l = MinimalLocalizations.of(context);
    final count = widget.pageCount;
    final selected = widget.page;
    final at = widget.position;
    // Followed frame by frame, the dots must not ease after it as well.
    final duration = context.minimalStill || at != null
        ? Duration.zero
        : MinimalMotion.of(context).base;
    final styles = [widget.style, t.components.pageDots];
    final so = RawStyleOf(styles, const {});
    final on = RawStyleOf(styles, {WidgetState.selected});
    final shape = minimalTrackOutline(t, so);
    final rim = so.borderSide(null, t.hairline);
    final dot = so.boxSize(const Size.square(MinimalPageDots._dot));
    const grow = MinimalPageDots._long - MinimalPageDots._dot;
    final air =
        so.paddingIn(context) ??
        const EdgeInsets.symmetric(horizontal: MinimalSpacing.s4);
    _pitch = dot.width + air.horizontal;
    _longCell = dot.width + grow + air.horizontal;
    final cell = math.max(MinimalPageDots._cell, dot.height + air.vertical);
    final idle = so.backgroundColor ?? t.input;
    final lit = on.backgroundColor ?? t.foreground;
    final press = widget.onPageChanged;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // How much of the current page's long dot dot [i] wears: whole on the
    // page, none a page away, measured round the ring (the last page's
    // neighbour on the far side is the first).
    double share(int i) {
      if (at == null) return i == selected ? 1 : 0;
      final d = (i - at).abs();
      return math.max(0.0, 1 - math.min(d, count - d));
    }

    final dots = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < count; i++)
          SizedBox(
            height: cell,
            child: Padding(
              padding: air,
              child: Center(
                child: AnimatedContainer(
                  duration: duration,
                  curve: MinimalMotion.of(context).curve,
                  width: dot.width + grow * share(i),
                  height: dot.height,
                  decoration: minimalFrame(
                    shape,
                    // The other pages on the control edge's ink, 3:1 on
                    // the ground: a hairline's grey would all but vanish.
                    fill: Color.lerp(idle, lit, share(i)),
                    side: rim,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
    if (press == null) {
      return Semantics(
        container: true,
        label: l.pageOf(selected + 1, count),
        child: ExcludeSemantics(child: dots),
      );
    }
    return Semantics(
      container: true,
      value: l.pageOf(selected + 1, count),
      increasedValue: selected < count - 1
          ? l.pageOf(selected + 2, count)
          : null,
      decreasedValue: selected > 0 ? l.pageOf(selected, count) : null,
      onIncrease: selected < count - 1 ? () => _step(1) : null,
      onDecrease: selected > 0 ? () => _step(-1) : null,
      child: ExcludeSemantics(
        child: FocusableActionDetector(
          onFocusChange: _shown.onFocusChange,
          // A value a click sets, as a slider's track: the click cursor.
          mouseCursor: SystemMouseCursors.click,
          shortcuts: minimalSeekShortcuts,
          actions: <Type, Action<Intent>>{
            MinimalSeekIntent: CallbackAction<MinimalSeekIntent>(
              onInvoke: (intent) {
                final forward = switch (intent.seek) {
                  MinimalSeek.right => !rtl,
                  MinimalSeek.left => rtl,
                  MinimalSeek.last => true,
                  MinimalSeek.first => false,
                };
                _step(forward ? 1 : -1);
                return null;
              },
            ),
          },
          // Laid out at the floor round the dots, a tap in the room landing
          // on the nearest dot's side of the current one.
          child: MinimalTapBand(
            childWidth: count * _pitch,
            child: Builder(
              // A pointer can hover even when touch was the last input, as
              // over a MinimalPressable.
              builder: (context) => MouseRegion(
                onEnter: (_) => setState(() => _over = true),
                onExit: (_) => setState(() => _over = false),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (_) => setState(() => _down = true),
                  onTapCancel: () => setState(() => _down = false),
                  onTapUp: (d) {
                    setState(() => _down = false);
                    _tapAt(d.localPosition, rtl);
                  },
                  child: DecoratedBox(
                    position: DecorationPosition.foreground,
                    decoration: minimalRingFrame(
                      shape,
                      // The run answers the pointer as a bare button does:
                      // the hover tint under it, the press wash over that.
                      overlayColor: _over || _down
                          ? minimalPressColor(t).withValues(
                              alpha:
                                  (_over ? minimalHoverShare(t, null) : 0.0) +
                                  (_down ? 0.08 : 0.0),
                            )
                          : null,
                      ring: _focus ? t.ring : null,
                      gapColor: minimalBackgroundColor(context),
                      width: t.focusWidth,
                    ),
                    child: dots,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The steps of something longer, such as a checkout: which are done, which is
/// the current one and what follows. In a narrow space only the name of the
/// current one shows.
///
/// ```dart
/// MinimalStepProgress(steps: const ['Account', 'Plan', 'Pay'], current: 1)
/// ```
class MinimalStepProgress extends StatelessWidget {
  /// The steps in [steps].
  const MinimalStepProgress({
    super.key,
    required this.steps,
    required this.current,
    this.onStepPressed,
    this.labelBuilder,
    this.style,
  });

  /// The names of the steps.
  final List<String> steps;

  /// Builds something in place of a step's name. A screen reader still reads
  /// the one in [steps].
  final Widget Function(BuildContext context, int index)? labelBuilder;

  /// The index of the current step; the length of [steps] when all are done.
  final int current;

  /// Called with the index of a finished step that is pressed, to go back to
  /// it; null for steps that can't be pressed.
  final ValueChanged<int>? onStepPressed;

  /// The style of a step, over [MinimalComponentThemes.stepProgress];
  /// [WidgetState.selected] is the current one, [WidgetState.disabled] one that
  /// follows. `padding` is the space between a circle and its lines.
  ///
  /// Also uses `iconColor`.
  final MinimalStyle? style;

  static const double _mark = 22;

  @override
  Widget build(BuildContext context) {
    assert(steps.isNotEmpty, 'a step progress has at least one step');
    assert(
      current >= 0 && current <= steps.length,
      'current counts from 0 to steps.length (all done)',
    );
    final t = context.minimalTheme;
    final l = MinimalLocalizations.of(context);
    final styles = [style, t.components.stepProgress];
    Set<WidgetState> stateOf(int i) => {
      if (i == current) WidgetState.selected,
      if (i > current) WidgetState.disabled,
    };
    final so = RawStyleOf(styles, const {});
    final mark = so.boxSize(const Size.square(_mark)).shortestSide;
    final air =
        so.paddingIn(context) ??
        const EdgeInsets.symmetric(horizontal: MinimalSpacing.s4);
    return LayoutBuilder(
      builder: (context, box) {
        final roomy = box.maxWidth >= steps.length * 96;
        final row = Row(
          children: [
            for (var i = 0; i < steps.length; i++) ...[
              // The line stands on a whole pixel: centred in the marks'
              // even height, a 1 px line straddles two pixels and prints as
              // a faint 2 px smear (the track fainter than any hairline,
              // the done stretch a mid grey).
              if (i > 0)
                Expanded(
                  child: SizedBox(
                    height: mark,
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: Container(
                        height: t.hairline,
                        margin: EdgeInsets.fromLTRB(
                          air.left,
                          ((mark - t.hairline) / 2).floorToDouble(),
                          air.right,
                          0,
                        ),
                        color: i <= current ? t.foreground : t.border,
                      ),
                    ),
                  ),
                ),
              _StepMark(
                number: i + 1,
                done: i < current,
                current: i == current,
                size: mark,
                styles: styles,
                states: stateOf(i),
                label:
                    '${l.stepOf(i + 1, steps.length)}, ${steps[i]}'
                    '${i < current
                        ? ', ${l.completed}'
                        : i == current
                        ? ', ${l.current}'
                        : ''}',
                onPressed: onStepPressed == null || i >= current
                    ? null
                    : () => onStepPressed!(i),
              ),
            ],
          ],
        );
        // Each name stands under its own circle: centred on it, in the room
        // halfway to each neighbour's; the first starts with the run and
        // the last ends with it. The circles sit at the run's ends and
        // evenly between (the hairlines share the rest).
        final n = steps.length;
        final pitch = n < 2 ? 0.0 : (box.maxWidth - mark) / (n - 1);
        Widget name(int i) {
          final named = RawStyleOf(styles, stateOf(i));
          return ExcludeSemantics(
            child: minimalText(
              labelBuilder?.call(context, i) ?? Text(steps[i]),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: i == 0
                  ? TextAlign.start
                  : i == n - 1
                  ? TextAlign.end
                  : TextAlign.center,
              style: named.text(
                i == current ? t.caption.medium : t.caption,
                named.foregroundColor ??
                    (i == current ? t.foreground : t.mutedForeground),
              ),
            ),
          );
        }

        final names = roomy
            ? Stack(
                clipBehavior: Clip.none,
                children: [
                  // The first name, in flow, gives the line its height.
                  SizedBox(
                    width: n < 2 ? box.maxWidth : pitch / 2 + mark / 2,
                    child: name(0),
                  ),
                  for (var i = 1; i < n; i++)
                    i == n - 1
                        ? PositionedDirectional(
                            end: 0,
                            top: 0,
                            width: pitch / 2 + mark / 2,
                            child: name(i),
                          )
                        : PositionedDirectional(
                            start: mark / 2 + i * pitch - pitch / 2,
                            top: 0,
                            width: pitch,
                            child: name(i),
                          ),
                ],
              )
            : ExcludeSemantics(
                child: Text(
                  '${l.stepOf((current + 1).clamp(1, steps.length), steps.length)}'
                  ' · ${steps[current.clamp(0, steps.length - 1)]}',
                  style: RawStyleOf(styles, {WidgetState.selected}).text(
                    t.caption.medium,
                    RawStyleOf(styles, {
                          WidgetState.selected,
                        }).foregroundColor ??
                        t.foreground,
                  ),
                ),
              );
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            row,
            const SizedBox.square(dimension: MinimalSpacing.s8),
            names,
          ],
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<String>('steps', steps))
      ..add(IntProperty('current', current))
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, int index)
        >.has('labelBuilder', labelBuilder),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onStepPressed',
          onStepPressed,
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

class _StepMark extends StatelessWidget {
  const _StepMark({
    required this.number,
    required this.done,
    required this.current,
    required this.size,
    required this.label,
    required this.onPressed,
    required this.styles,
    required this.states,
  });

  final int number;
  final bool done;
  final bool current;
  final double size;
  final List<MinimalStyle?> styles;
  final Set<WidgetState> states;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf(styles, states);
    final shape = so.outlineOr(t, RawCorner.full, const CircleBorder());
    final mark = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: minimalFrame(
        shape,
        fill: so.backgroundColor ?? (done ? t.foreground : t.card),
        side:
            so.side ??
            BorderSide(
              color:
                  so.sideColor ??
                  (done
                      ? t.foreground
                      : current
                      ? t.foreground
                      : t.input),
              width: current ? t.focusWidth * 0.75 : t.borderWidth,
            ),
        shadows: so.lift(t, null),
      ),
      child: done
          // The tick on Lucide's own full stroke, not the look's lighter
          // cut: a hair of dark on the light disc of a dark theme thins to
          // grey, so the tick is drawn heavier than a row's glyph.
          ? Icon(
              LucideIcons.check,
              size: so.iconSize ?? MinimalIconSize.i14,
              color: so.iconColor ?? t.card,
            )
          : Text(
              RawWidgetsLocalizations.of(context).formatDecimal(number),
              style: so.text(
                t.mono.copyWith(fontSize: 11),
                // An upcoming step's number is read: the secondary ink.
                so.foregroundColor ??
                    (current ? t.foreground : t.mutedForeground),
              ),
            ),
    );
    return MinimalPressable(
      onPressed: onPressed,
      shape: shape,
      style: so.press,
      semanticLabel: label,
      child: onPressed == null
          // A step of its own for a screen reader, not merged into the
          // run's other words.
          ? Semantics(
              container: true,
              label: label,
              child: ExcludeSemantics(child: mark),
            )
          : ExcludeSemantics(child: mark),
    );
  }
}
