// The frame: a desktop of windows. On a phone they stack; from 1024 wide they tile on 12 columns and every column ends
// on one line. The desktop holds which window is active, so a page can't draw two heroes: a window has no `active` of
// its own.
import 'package:flutter/foundation.dart';

import 'parts/marks.dart';
import 'parts/modal.dart';
import 'merge.dart';

import 'dart:math' as math;

import 'package:flutter/gestures.dart' show kDoubleTapTimeout;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'press.dart';
import 'component_themes.dart';
import 'parts/caps.dart';
import 'parts/face.dart';

import 'glyphs.dart';

import 'parts/layout.dart';
import 'pixels.dart';
import 'row_ground.dart';
import 'theme.dart';
import 'shapes.dart';
import 'desk.dart' show RetroDesktopPattern;
import 'tokens.dart';
import 'parts/glyph.dart';
import 'parts/words.dart';

/// Tells what is in a window whether that window is the active one. A [RetroDesktopDesktop] gives each of its windows
/// one.
///
/// For a pane of your own that shows Retro Desktop's components as in a window.
///
/// ```dart
/// RetroDesktopWindowScope(active: true, compact: false, child: const Text('Active pane'))
/// ```
/// {@category Theme}
class RetroDesktopWindowScope extends InheritedWidget {
  /// Around [child].
  const RetroDesktopWindowScope({
    super.key,
    required this.active,
    required this.compact,
    required super.child,
  });

  /// Whether the window is the active one.
  final bool active;

  /// Whether large widgets, such as a [RetroDesktopBigFigure], are small, as on a phone.
  final bool compact;

  /// The nearest one, or null outside a window.
  static RetroDesktopWindowScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RetroDesktopWindowScope>();
  @override
  bool updateShouldNotify(RetroDesktopWindowScope old) =>
      old.active != active || old.compact != compact;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool>('active', active))
      ..add(DiagnosticsProperty<bool>('compact', compact));
  }
}

/// Whether [context] is in the active window, or outside a desktop, and not behind a dialog or a sheet.
bool retroDesktopActiveHere(BuildContext context) =>
    (RetroDesktopWindowScope.maybeOf(context)?.active ?? true) &&
    !retroDesktopUnderModal(context);

/// The title bar of a bottom sheet, with a close button if [onClose] is given.
Widget retroDesktopTitleBar({
  required Widget title,
  VoidCallback? onClose,
  String? closeLabel,
  bool header = true,
}) => RetroDesktopModalWatch(
  builder: (context) => _TitleBar(
    title: title,
    active: retroDesktopActiveHere(context),
    onClose: onClose,
    closeLabel: closeLabel,
    header: header,
    modal: true,
  ),
);

/// The space between the frame of a window and what is in it.
EdgeInsets retroDesktopWindowFrame(RetroDesktopThemeData t) => t.chisel
    ? const EdgeInsets.all(RetroDesktopSpacing.s2 + RetroDesktopSpacing.px)
    : const EdgeInsets.fromLTRB(
        RetroDesktopSpacing.s4 + RetroDesktopSpacing.px,
        RetroDesktopSpacing.px,
        RetroDesktopSpacing.s4 + RetroDesktopSpacing.px,
        RetroDesktopSpacing.s4 + RetroDesktopSpacing.px,
      );

/// Whether a large number or calendar page is small here: in a window that isn't active, and in the active one on a
/// phone.
bool retroDesktopCompactHere(BuildContext context) {
  final s = RetroDesktopWindowScope.maybeOf(context);
  if (s == null) return false;
  if (!s.active) return true;
  return s.compact && !RetroDesktopTheme.of(context).desk;
}

// Window chrome outside the modal content.
class _Chrome extends SingleChildRenderObjectWidget {
  const _Chrome({required Widget super.child});
  @override
  RenderObject createRenderObject(BuildContext context) => _RenderChrome();
}

class _RenderChrome extends RenderProxyBox {}

class _BoxPainter extends RetroDesktopPixelPainter {
  const _BoxPainter(this.c, this.kind, this.shape, {this.pressed = false});
  final RetroDesktopColors c;
  final int kind;
  final OutlinedBorder shape;

  /// Whether it is held.
  final bool pressed;
  @override
  void paint(RetroDesktopPixelGrid px, Size s) {
    final r = px.snap(Offset.zero & s);
    px.lit(r, () => _paint(px, r));
  }

  void _paint(RetroDesktopPixelGrid px, Rect r) {
    final canvas = px.canvas;
    final line = c.brightness == Brightness.dark ? c.control : c.outline;
    final h = px.hair, w = px.hairX;
    final outline = shape.copyWith(
      side: BorderSide(color: line, width: w),
    );
    canvas.drawPath(
      outline.getOuterPath(r),
      // Flat, its bevel doing the modelling (no part fades).
      Paint()
        ..color = pressed
            ? c.titleBoxDark
            : Color.lerp(c.titleBoxDark, c.titleBoxLight, .5)!,
    );
    outline.paint(canvas, r);
    RetroDesktopShapes.inset(outline, w)
        .copyWith(
          side: BorderSide(color: c.bevelDark, width: w),
        )
        .paint(canvas, r.deflate(w));
    if (pressed) {
      // The shade falls inside the top and the start, as a pressed plate's does (the light law).
      final inner = r.deflate(w);
      px.fillExact(inner.left, inner.top, inner.right, inner.top + h, line);
      px.fillExact(inner.left, inner.top, inner.left + w, inner.bottom, line);
    }
    // Each glyph stands on the box's middle, across and down. The zoom box's smaller box is 7 lp in the 13 lp box, so
    // it keeps 3 lp of face on every side at any whole device-pixel ratio (and within half a device pixel at any
    // other); the shade box's two bars and the gap between them are three of its lines, the gap on the middle.
    if (kind == 1) {
      px.frame(Rect.fromCenter(center: r.center, width: 7, height: 7), line);
    } else if (kind == 2) {
      final a = px.y(r.center.dy - 1.5 * h);
      final start = r.left + 2 * w, end = r.right - 2 * w;
      px.fillExact(start, a, end, a + h, line);
      px.fillExact(start, a + 2 * h, end, a + 3 * h, line);
    }
  }

  @override
  bool shouldRepaint(_BoxPainter o) =>
      o.c != c || o.kind != kind || o.shape != shape || o.pressed != pressed;
}

class _Stripes extends RetroDesktopPixelPainter {
  const _Stripes(this.c);
  final RetroDesktopColors c;
  @override
  void paint(RetroDesktopPixelGrid px, Size s) {
    retroDesktopPinstripes(px, Offset.zero & s, c.bevelDark, c.bevelLight);
  }

  @override
  bool shouldRepaint(_Stripes o) => o.c != c;
}

/// How far the middle of [style]'s capitals is below the middle of the line.
double _capsBelowMiddle(TextStyle style, TextScaler scaler) {
  final words = TextPainter(
    text: TextSpan(text: 'H', style: style),
    textDirection: TextDirection.ltr,
    textScaler: scaler,
  )..layout();
  final baseline = words
      .computeDistanceToActualBaseline(TextBaseline.alphabetic)
      .roundToDouble();
  final size = scaler.scale(style.fontSize ?? 14);
  final jersey = (style.fontFamily ?? '').endsWith('Jersey15');
  final below =
      baseline - size * (jersey ? 750 / 1350 : .7) / 2 - words.height / 2;
  words.dispose();
  return below;
}

double _captionTop(double height, double box, double pixel) =>
    ((height - box) / (2 * pixel)).roundToDouble() * pixel;

class _BarLayout extends MultiChildLayoutDelegate {
  _BarLayout(
    this.rtl, {
    this.caps = 0,
    this.line = 0,
    this.pixel = 1,
    this.striped = true,
    this.boxes = true,
    this.close = true,
    this.reach = 0,
    this.center = true,
  });
  final bool rtl;

  /// Whether the title is in the middle of the bar, and not at its start.
  final bool center;

  /// Whether there is a close button at the start.
  final bool close;

  /// How much space the close button takes for a finger.
  final double reach;

  /// Whether there are buttons at the end; without them their space stays empty.
  final bool boxes;

  /// Whether the title stays on one line.
  final bool striped;

  /// How far the capitals are below the middle of the line, the height of a line, and one pixel of the screen.
  final double caps, line, pixel;
  @override
  void performLayout(Size size) {
    const side = 2.0, box = 13.0, boxGap = 3.0, min = 6.0, margin = 6.0;
    double place(double x, double w) => rtl ? size.width - x - w : x;
    final y = _captionTop(size.height, box, pixel);
    final tiny = BoxConstraints.tight(const Size(box, box));
    layoutChild('close', tiny);
    positionChild('close', Offset(place(side, box), y));
    if (hasChild('reach')) {
      // The close box's press: the bar's height, from its start edge across a finger's reach of stripes.
      final wide = reach;
      layoutChild('reach', BoxConstraints.tight(Size(wide, size.height)));
      positionChild('reach', Offset(place(0, wide), 0));
    }
    layoutChild('shade', tiny);
    positionChild('shade', Offset(place(size.width - side - box, box), y));
    layoutChild('zoom', tiny);
    positionChild(
      'zoom',
      Offset(place(size.width - side - 2 * box - boxGap, box), y),
    );
    final start = close ? side + box : side;
    final end = boxes
        ? size.width - side - 2 * box - boxGap - boxGap
        : close
        ? size.width - side - box
        : size.width - side;
    // With no boxes at the end, the end's stripes run on through the close box's room to the bar's edge, as the
    // start's run from the close box: an empty slot there read as a missing box. The title keeps the window's middle.
    // With no close box either, both runs start at the bar's edges.
    // They end as far from the bar's end as the close box starts from its
    // start: the box's room and the gap after it.
    final endRun = boxes || !close ? 0.0 : box + margin;
    final room = end - start;
    final bars = 2 * (min + 2 * margin);
    // A title that wraps (twice the text size on a phone) keeps whole stripes of at least 12 beside its lines: as 6 px
    // stubs they read as nothing, and with none at all the front window read as an inactive one.
    final t = layoutChild(
      'title',
      BoxConstraints(
        maxWidth: math.max(0, room - math.max(bars, 2 * (12 + 2 * margin))),
      ),
    );
    // One line: its capitals' middle on the boxes' middle line, its top on a
    // whole device pixel as the boxes' are (a top on a fraction of one moves
    // the drawn capitals off where they were laid out). More lines centre as
    // a block on the same line.
    final oneLine = line > 0 && t.height < line * 1.5;
    final middle = y + box / 2;
    double snap(double v) => (v / pixel).roundToDouble() * pixel;
    // CSS flex: 1 1 0 on both sides, so the title is centred between the boxes, not the window. The stripes stand
    // where each run is at least 12 px long; shorter, they read as stubs, and the title stands alone between the boxes.
    final spare = (room - t.width) / 2 - 2 * margin;
    final stripes = spare >= 12;
    final bar = stripes ? spare : math.max(0.0, (room - t.width) / 2 - margin);
    final tx = stripes ? start + margin + bar + margin : start + margin + bar;
    final ty = snap(middle - t.height / 2 - (oneLine ? caps : 0));
    if (!center) {
      // At the start: the title after the close box, one run from it to the end (none shorter than 12).
      final at = start + margin;
      positionChild('title', Offset(place(at, t.width).roundToDouble(), ty));
      final sy = (1 + (size.height - 1 - 12) / 2).roundToDouble();
      final run = end - margin - (at + t.width + margin);
      final w = run >= 12 ? run + endRun : 0.0;
      layoutChild('left', BoxConstraints.tight(Size.zero));
      positionChild('left', Offset(place(start, 0), sy));
      layoutChild('right', BoxConstraints.tightFor(width: w, height: 12));
      positionChild(
        'right',
        Offset(place(at + t.width + margin, w).roundToDouble(), sy),
      );
      return;
    }
    positionChild('title', Offset(place(tx, t.width).roundToDouble(), ty));
    final stripe = stripes ? bar : 0.0;
    final st = BoxConstraints.tightFor(width: stripe, height: 12);
    final sy = (1 + (size.height - 1 - 12) / 2).roundToDouble();
    layoutChild('left', st);
    positionChild(
      'left',
      Offset(place(start + margin, stripe).roundToDouble(), sy),
    );
    final endStripe = stripes ? stripe + endRun : 0.0;
    layoutChild('right', BoxConstraints.tightFor(width: endStripe, height: 12));
    positionChild(
      'right',
      Offset(place(tx + t.width + margin, endStripe).roundToDouble(), sy),
    );
  }

  @override
  bool shouldRelayout(_BarLayout o) =>
      o.rtl != rtl ||
      o.boxes != boxes ||
      o.close != close ||
      o.caps != caps ||
      o.line != line ||
      o.pixel != pixel ||
      o.striped != striped ||
      o.reach != reach ||
      o.center != center;
}

/// The title bar of a window.
class _TitleBar extends StatelessWidget {
  const _TitleBar({
    required this.title,
    required this.active,
    this.icon,
    this.strong = false,
    this.folded = false,
    this.onClose,
    this.closeLabel,
    this.style,
    this.header = false,
    this.modal = false,
  });
  final RetroDesktopStyle? style;
  final Widget title;

  /// Whether it is that of a sheet or a dialog.
  final bool modal;
  final Widget? icon;

  /// The name of the close button for a screen reader; null says "Close" in the app's language.
  final String? closeLabel;

  /// Whether the window is active, whether its title is always easy to read, and whether only its title bar is shown.
  final bool active, strong, folded;

  /// Whether a screen reader reads the title as a heading.
  final bool header;
  final VoidCallback? onClose;

  Widget _heading(Widget words) =>
      header && (retroDesktopPlainText(title)?.isNotEmpty ?? true)
      ? Semantics(container: true, header: true, child: words)
      : ExcludeSemantics(child: words);

  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    final states = <WidgetState>{if (active) WidgetState.selected};
    final ink =
        RetroDesktopStyle.first(
          [style, t.windowTheme],
          (s) => s.foregroundColor,
          states,
        ) ??
        _titleInk(t, active, strong: strong);
    final wordsStyle = t.textTheme.chrome
        .merge(
          RetroDesktopStyle.first(
            [style, t.windowTheme],
            (s) => s.textStyle,
            states,
          ),
        )
        .copyWith(color: ink);
    if (t.titleBar.controls == RetroDesktopTitleControls.buttons) {
      return _chiselBar(context, t, ink, wordsStyle);
    }
    // A box is drawn where it acts, as the period drew none on a window that could not close or zoom: the close box
    // when the front window closes, the fold box on a folded window (with its zoom box, active on a desk). Drawn on
    // every window, they read as controls that did nothing; a window behind keeps none, as the period's did.
    Widget box(int kind) => Visibility(
      visible: switch (kind) {
        0 => onClose != null && active,
        1 => folded && active && t.desk && !modal,
        _ => folded,
      },
      maintainSize: true,
      maintainAnimation: true,
      maintainState: true,
      child: RetroDesktopPixelPaint(
        painter: _BoxPainter(c, kind, t.shapes.small),
      ),
    );
    final scaler = MediaQuery.textScalerOf(context);
    final pixel = 1 / MediaQuery.devicePixelRatioOf(context);
    final caps = _capsBelowMiddle(wordsStyle, scaler);
    final line = scaler.scale(
      (wordsStyle.fontSize ?? 14) * (wordsStyle.height ?? 1.2),
    );
    // A bar too narrow for the glyph beside a word or two keeps only the words (at 120 wide the glyph and its gap
    // stood 3 px past the room the boxes leave).
    final name = LayoutBuilder(
      builder: (context, room) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: RetroDesktopSpacing.s2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null && room.maxWidth >= 4 + 20 + 24) ...[
              // The glyph's middle on the capitals' middle.
              Transform.translate(
                offset: Offset(0, caps),
                child: retroDesktopGlyph(icon, size: 14, color: ink),
              ),
              const SizedBox(width: RetroDesktopSpacing.s6),
            ],
            Flexible(
              child: _heading(RetroDesktopSlotText(title, style: wordsStyle)),
            ),
          ],
        ),
      ),
    );
    // The drawing stays 13 pixels; its action has the platform's padded target. Only a finger's reach grows the bar:
    // on a desk the press spans the bar as it stands, so a window that closes stands its title, stripes and boxes
    // level with one that does not, and the bar holds still as a closable window opens beside it.
    final reach = onClose != null;
    final grows = reach && RetroDesktopReach.padsAcross(context);
    // The title's height at a width, and whether it keeps to one line beside its stripes (101 is the boxes, 12 px
    // stripes and their margins).
    // A title that keeps to one line gives way inside it.
    final oneLine = switch (title) {
      Text(maxLines: 1) => true,
      _ => false,
    };
    (double, bool) titleFit(double width) {
      final words = TextPainter(
        maxLines: oneLine ? 1 : null,
        text: TextSpan(
          text: retroDesktopPlainText(title) ?? '',
          style: wordsStyle,
        ),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      );
      final glyph = icon == null ? 0 : 20;
      // Wherever it would leave its stripes shorter than 12, the title wraps instead (one line with 6 to 12 px runs
      // showed no stripes, and the front window read as an inactive one).
      words.layout(maxWidth: math.max(1, width - 101 - glyph));
      final striped =
          !words.didExceedMaxLines && words.computeLineMetrics().length <= 1;
      final height = words.height;
      words.dispose();
      return (
        math.max(grows ? RetroDesktopReach.least(context) : 24, height + 8),
        striped,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final (height, striped) = titleFit(constraints.maxWidth);
        return _Chrome(
          child: _titleGround(
            t,
            active,
            _titleFill(t, style, active),
            child: SizedBox(
              height: height,
              child: CustomMultiChildLayout(
                delegate: _BarLayout(
                  Directionality.of(context) == TextDirection.rtl,
                  caps: caps,
                  line: line,
                  pixel: pixel,
                  striped: striped,
                  boxes: folded,
                  close: onClose != null,
                  reach: RawTapTargets.of(context).touch.width,
                  center: t.titleBar.centerTitle,
                ),
                children: [
                  LayoutId(
                    id: 'close',
                    child: onClose == null || reach
                        ? box(0)
                        : RetroDesktopPressable(
                            onPressed: onClose,
                            child: box(0),
                          ),
                  ),
                  LayoutId(id: 'zoom', child: box(1)),
                  LayoutId(id: 'shade', child: box(2)),
                  LayoutId(id: 'left', child: _titleRun(t, active)),
                  LayoutId(id: 'right', child: _titleRun(t, active)),
                  LayoutId(id: 'title', child: name),
                  if (reach)
                    LayoutId(
                      id: 'reach',
                      child: RetroDesktopPressable(
                        label:
                            closeLabel ??
                            RawWidgetsLocalizations.of(context)
                                .closeButtonLabel,
                        onPressed: onClose,
                        // Focus rings the 13 pixels drawn, not the padded target; held, the box drawn there turns in.
                        builder: (context, states) => LayoutBuilder(
                          builder: (context, room) => Stack(
                            children: [
                              const SizedBox.expand(),
                              PositionedDirectional(
                                start: 2,
                                top: _captionTop(room.maxHeight, 13, pixel),
                                width: 13,
                                height: 13,
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    if (states.contains(WidgetState.pressed))
                                      RetroDesktopPixelPaint(
                                        painter: _BoxPainter(
                                          c,
                                          0,
                                          t.shapes.small,
                                          pressed: true,
                                        ),
                                      ),
                                    _CloseRing(states: states),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Shows the focus of the close button.
class _CloseRing extends StatelessWidget {
  const _CloseRing({required this.states});
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    RetroDesktopHighlightClaim.maybeOf(context)?.claim(context, states);
    return RetroDesktopHighlight(
      shape: RetroDesktopTheme.of(context).shapes.small,
      focused: states.contains(WidgetState.focused),
      child: const SizedBox.expand(),
    );
  }
}

/// The background of a title bar.
Color _titleFill(
  RetroDesktopThemeData t,
  RetroDesktopStyle? style,
  bool active,
) =>
    RetroDesktopStyle.first(
      [style, t.windowTheme],
      (s) => s.backgroundColor,
      {if (active) WidgetState.selected},
    ) ??
    (active
        ? t.titleBar.color ?? t.colors.highlight
        : t.titleBar.inactiveColor ?? t.colors.platinumDark);

/// The colour of the title.
Color _titleInk(RetroDesktopThemeData t, bool active, {required bool strong}) {
  final c = t.colors, bar = t.titleBar;
  if (active && bar.highlighted) {
    final fill = bar.color;
    return bar.textColor ??
        (fill == null
            ? c.onHighlight
            : RawPalette.mostReadable([c.onHighlight, c.text], on: [fill]));
  }
  final quiet = active || strong ? c.text : c.textTertiary;
  final fill = bar.highlighted ? bar.inactiveColor : null;
  if (active || fill == null) return quiet;
  return bar.inactiveTextColor ??
      (RawPalette.contrastRatio(quiet, fill) >= 4.5
          ? quiet
          : RawPalette.mostReadable([c.onHighlight, c.text], on: [fill]));
}

/// The background of a title bar, behind [child].
Widget _titleGround(
  RetroDesktopThemeData t,
  bool active,
  Color fill, {
  required Widget child,
}) => switch (t.titleBar.finish) {
  RetroDesktopTitleFinish.band => ColoredBox(color: fill, child: child),
  RetroDesktopTitleFinish.gradient => DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: AlignmentDirectional.centerStart,
        end: AlignmentDirectional.centerEnd,
        colors: [fill, Color.lerp(fill, t.colors.platinum, .6)!],
      ),
    ),
    child: child,
  ),
  _ => child,
};

/// The lines beside the title of an active window.
Widget _titleRun(RetroDesktopThemeData t, bool active) {
  if (!active) return const SizedBox.shrink();
  final c = t.colors;
  return switch (t.titleBar.finish) {
    RetroDesktopTitleFinish.pinstripes => RetroDesktopPixelPaint(
      painter: _Stripes(c),
    ),
    RetroDesktopTitleFinish.dither => DecoratedBox(
      decoration: RetroDesktopPattern.bitmap(
        const ['10', '01'],
        color: c.bevelDark,
        paper: c.platinum,
      ),
    ),
    _ => const SizedBox.shrink(),
  };
}

extension _ChiselTitleBar on _TitleBar {
  // The title on a bar with buttons at its end, and the runs its finish draws beside it: at the bar's start with one
  // run after it, or centred between two.
  List<Widget> _barWords(RetroDesktopThemeData t, Widget words) {
    final finish = t.titleBar.finish;
    final runs =
        active &&
        (finish == RetroDesktopTitleFinish.pinstripes ||
            finish == RetroDesktopTitleFinish.dither);
    final centred = t.titleBar.centerTitle;
    if (!runs) {
      return [Expanded(child: centred ? Center(child: words) : words)];
    }
    Widget run() => Expanded(
      child: Center(
        child: SizedBox(
          height: 12,
          width: double.infinity,
          child: _titleRun(t, active),
        ),
      ),
    );
    const gap = SizedBox(width: RetroDesktopSpacing.s4);
    return [
      if (centred) ...[run(), gap],
      Flexible(child: words),
      gap,
      run(),
    ];
  }

  // Chisel's bar: one solid band, the accent while the window is active and a
  // quiet grey while not, the title at its start and three square bevelled
  // buttons at its end: shade, zoom, then close a step apart.
  Widget _chiselBar(
    BuildContext context,
    RetroDesktopThemeData t,
    Color ink,
    TextStyle wordsStyle,
  ) {
    final c = t.colors;
    final reach = onClose != null;
    // Only a finger's reach grows the bar; on a desk the press spans the bar as it stands (as the classic bar's).
    final grows = reach && RetroDesktopReach.padsAcross(context);
    final fill = _titleFill(t, style, active);
    Widget box(int kind) => retroDesktopOwnSize(
      width: 16,
      height: 14,
      alignment: Alignment.center,
      child: RetroDesktopPixelPaint(painter: _CaptionPainter(c, kind)),
    );
    final words = TextPainter(
      text: TextSpan(
        text: retroDesktopPlainText(title) ?? '',
        style: wordsStyle,
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final height = math.max(
      grows ? RetroDesktopReach.least(context) : 22.0,
      words.height + 6,
    );
    words.dispose();
    final pixel = 1 / MediaQuery.devicePixelRatioOf(context);
    final lift =
        (_capsBelowMiddle(wordsStyle, MediaQuery.textScalerOf(context)) / pixel)
            .roundToDouble() *
        pixel;
    // A narrow window keeps its close button and some of its title: the shade
    // and zoom buttons give way first, then the icon. A folded window keeps
    // them anywhere, as Platinum's keeps its fold box: the bar alone read as a
    // wide push button.
    return LayoutBuilder(
      builder: (context, constraints) {
        final room = constraints.maxWidth - 10;
        final withIcon = icon != null && room - 18 >= 16 + 24;
        // The minimise and maximise buttons stand on a folded window alone, the close button where the window closes:
        // drawn on every window they read as controls that did nothing.
        final all = folded && room - (withIcon ? 18 : 0) >= 3 * 16 + 2 + 24;
        return _Chrome(
          child: SizedBox(
            height: height,
            child: Stack(
              children: [
                Positioned.fill(
                  child: _titleGround(
                    t,
                    active,
                    fill,
                    child: const SizedBox.expand(),
                  ),
                ),
                // The bar's whole height, so a bar grown to a finger's reach
                // keeps its title and buttons on its middle line.
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      RetroDesktopSpacing.s4,
                      0,
                      RetroDesktopSpacing.s2,
                      0,
                    ),
                    child: Row(
                      children: [
                        if (withIcon) ...[
                          retroDesktopGlyph(icon, size: 14, color: ink),
                          const SizedBox(width: RetroDesktopSpacing.s4),
                        ],
                        ..._barWords(
                          t,
                          // The capitals' middle, not the line's, on the
                          // bar's middle line with the glyph and buttons.
                          Transform.translate(
                            offset: Offset(0, -lift),
                            child: _heading(
                              RetroDesktopSlotText(
                                title,
                                style: wordsStyle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: RetroDesktopSpacing.s4),
                        if (all) ...[
                          box(2),
                          box(1),
                          const SizedBox(width: RetroDesktopSpacing.s2),
                        ],
                        if (onClose != null)
                          reach
                              ? box(0)
                              : RetroDesktopPressable(
                                  onPressed: onClose,
                                  child: box(0),
                                ),
                      ],
                    ),
                  ),
                ),
                if (reach)
                  PositionedDirectional(
                    end: 0,
                    top: 0,
                    bottom: 0,
                    width: RawTapTargets.of(context).touch.width,
                    child: RetroDesktopPressable(
                      label:
                          closeLabel ??
                          RawWidgetsLocalizations.of(context).closeButtonLabel,
                      onPressed: onClose,
                      // Focus marks the button drawn, not the padded target.
                      builder: (context, states) => Stack(
                        children: [
                          const SizedBox.expand(),
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: Padding(
                              padding: const EdgeInsetsDirectional.only(
                                end: RetroDesktopSpacing.s2,
                              ),
                              child: SizedBox(
                                width: 16,
                                height: 14,
                                child: _CloseRing(states: states),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Paints a button of a title bar in the Chisel appearance.
class _CaptionPainter extends RetroDesktopPixelPainter {
  const _CaptionPainter(this.c, this.kind);
  final RetroDesktopColors c;
  final int kind;
  @override
  void paint(RetroDesktopPixelGrid px, Size s) {
    final r = px.snap(Offset.zero & s);
    px.fill(r, c.platinum);
    retroDesktopPaintChiselRect(
      px.canvas,
      r,
      retroDesktopChiselEdge(c),
      litFromRight: px.litFromRight,
    );
    final ink = c.text;
    final cx = px.x(r.center.dx);
    final cy = px.y(r.center.dy);
    switch (kind) {
      case 0:
        for (var i = 0; i < 6; i++) {
          px.fillExact(cx - 4 + i, cy - 3 + i, cx - 2 + i, cy - 2 + i, ink);
          px.fillExact(cx + 2 - i, cy - 3 + i, cx + 4 - i, cy - 2 + i, ink);
        }
      case 1:
        final f = px.snap(
          Rect.fromCenter(center: r.center, width: 9, height: 8),
        );
        px.fillExact(f.left, f.top, f.right, f.top + 2, ink);
        px.fillExact(f.left, f.top, f.left + 1, f.bottom, ink);
        px.fillExact(f.right - 1, f.top, f.right, f.bottom, ink);
        px.fillExact(f.left, f.bottom - 1, f.right, f.bottom, ink);
      default:
        px.fillExact(cx - 3, cy + 2, cx + 3, cy + 4, ink);
    }
  }

  @override
  bool shouldRepaint(_CaptionPainter o) => o.c != c || o.kind != kind;
}

/// The shadow of a window.
List<BoxShadow> _shadows(RetroDesktopColors c, bool active) => [
  BoxShadow(
    color: c.shade.withValues(
      alpha: c.brightness == Brightness.dark
          ? (active ? .95 : .85)
          : (active ? .8 : .55),
    ),
    offset: const Offset(2, 2),
  ),
];

class _GrowBox extends RetroDesktopPixelPainter {
  const _GrowBox(this.c);
  final RetroDesktopColors c;
  @override
  void paint(RetroDesktopPixelGrid px, Size s) {
    final canvas = px.canvas;
    Path poly(List<Offset> pts) => Path()..addPolygon(pts, true);
    px.fill(const Rect.fromLTWH(4, 11, 8, 1), c.bevelLight);
    px.fill(const Rect.fromLTWH(4, 10, 8, 1), c.bevelDark);
    canvas.drawPath(
      poly(const [Offset(12, 2), Offset(12, 4), Offset(4, 12), Offset(2, 12)]),
      Paint()..color = c.bevelDark,
    );
    canvas.drawPath(
      poly(const [Offset(12, 4), Offset(12, 5), Offset(5, 12), Offset(4, 12)]),
      Paint()..color = c.bevelLight,
    );
    canvas.drawPath(
      poly(const [Offset(12, 6), Offset(12, 8), Offset(8, 12), Offset(6, 12)]),
      Paint()..color = c.bevelDark,
    );
    canvas.drawPath(
      poly(const [Offset(12, 8), Offset(12, 9), Offset(9, 12), Offset(8, 12)]),
      Paint()..color = c.bevelLight,
    );
  }

  @override
  bool shouldRepaint(_GrowBox o) => o.c != c;
}

/// Makes the text between two asterisks bold.
List<InlineSpan> _starred(String text, TextStyle strong) {
  final out = <InlineSpan>[];
  final parts = text.split('*');
  for (var i = 0; i < parts.length; i++) {
    if (parts[i].isEmpty) continue;
    out.add(TextSpan(text: parts[i], style: i.isOdd ? strong : null));
  }
  return out;
}

/// A window with a title bar: what a page is made of.
///
/// Put the windows of a page into a [RetroDesktopDesktop], which says which one is active. The content has some space
/// around it, except for a widget that fills the window, such as a `RetroDesktopWell`.
///
/// ```dart
/// RetroDesktopWindow(title: Text('Recent'), icon: Icon(RetroDesktopGlyphs.fileText), info: Text('6 of 40'), status: const [Text('Synced')], child: RetroDesktopWell(child: list))
/// ```
class RetroDesktopWindow extends StatelessWidget {
  /// A window called [title].
  const RetroDesktopWindow({
    super.key,
    required this.title,
    required this.child,
    this.icon,
    this.info,
    this.infoEnd,
    this.infoFlag,
    this.toolbar,
    this.status = const [],
    this.statusAction,
    this.padding,
    this.onClose,
    this.style,
    this.fills = false,
  });

  /// Whether [child] takes the height of the window and scrolls itself.
  final bool fills;

  /// {@macro retro_desktop.style}
  final RetroDesktopStyle? style;

  /// The title.
  final Widget title;

  /// The icon before the title.
  final Widget? icon;

  /// What is in the window.
  final Widget child;

  /// What is at the start of the line below the title bar, such as "24 items".
  final Widget? info;

  /// What is at the end of that line.
  final Widget? infoEnd;

  /// A flag in that line, before [infoEnd].
  final Widget? infoFlag;

  /// The buttons below the title bar: a `RetroDesktopToolbar`.
  final Widget? toolbar;

  /// Facts at the bottom of the window. Text between two asterisks is bold.
  final List<Widget> status;

  /// A small button at the bottom of the window.
  final Widget? statusAction;

  /// The space around [child]; null takes 12, or none for a widget that fills the window.
  final EdgeInsetsGeometry? padding;

  /// Called when the close button is pressed; null shows no such button.
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) => RetroDesktopModalWatch(builder: _build);

  Widget _build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    // A window inside a window is drawn inactive: a page can't get a second hero by nesting one. So is one under an
    // alert, a dialog or a sheet: the window in front is the active one (the stacking law).
    final active =
        (RetroDesktopWindowScope.maybeOf(context)?.active ?? false) &&
        (context.getInheritedWidgetOfExactType<_InsideWindow>() == null ||
            RetroDesktopMerge.resolve(context, kind: RetroDesktopWindow) ==
                RetroDesktopMerge.separate) &&
        !retroDesktopUnderModal(context);
    final states = <WidgetState>{if (active) WidgetState.selected};
    final flush = child is RetroDesktopFlush;
    final inset = t.density.apply(
      padding ??
          const EdgeInsets.fromLTRB(
            RetroDesktopSpacing.s12,
            RetroDesktopSpacing.s12,
            RetroDesktopSpacing.s12,
            RetroDesktopSpacing.s8,
          ),
      Directionality.of(context),
    );
    final body = flush && padding == null
        ? child
        : Padding(padding: inset, child: child);
    // Where the content is a well from edge to edge there is no keyline to
    // share: the strip and the foot keep their own 8.
    final words = flush && padding == null
        ? t.density.apply(
            const EdgeInsets.symmetric(horizontal: RetroDesktopSpacing.s8),
            Directionality.of(context),
          )
        : inset;
    final route = ModalRoute.of(context);
    final titleNamedByRoute =
        route is RawSideSheetRoute &&
        route.semanticLabel == retroDesktopPlainText(title) &&
        context.getInheritedWidgetOfExactType<_InsideWindow>() == null;
    // A group named by its title: what it holds keeps nodes of its own (a field, a line of text, a button), as in a
    // Material dialog's content, rather than one node that reads the whole window and takes a field's role.
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: retroDesktopPlainText(titleNamedByRoute ? null : title),
      child: retroDesktopSurface(
        shadows: _shadows(c, active),
        states: states,
        style: style,
        scale: RetroDesktopSurfaceScale.window,
        component: t.windowTheme.over(
          RetroDesktopStyle(
            backgroundColor: WidgetStatePropertyAll(c.platinum),
            // Activation highlights the title; the body stays on grey.
            foregroundColor: WidgetStatePropertyAll(c.text),
          ),
        ),
        padding: EdgeInsets.zero,
        child: Padding(
          padding: retroDesktopWindowFrame(t),
          child: RetroDesktopColumn(
            children: [
              _TitleBar(
                title: title,
                style: style,
                icon: icon,
                active: active,
                onClose: onClose,
              ),
              // The strip's and the foot's words stand on the content's
              // keylines.
              if (info != null || infoEnd != null || infoFlag != null)
                _InfoStrip(
                  info: info,
                  end: infoEnd,
                  flag: infoFlag,
                  inset: words,
                ),
              ?toolbar,
              RetroDesktopGrow(
                fills: fills,
                // A window's content shares its keylines (the check in ui_core's alignment.dart).
                child: _InsideWindow(child: body),
              ),
              if (status.isNotEmpty || statusAction != null)
                _Status(status: status, action: statusAction, inset: words),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('fills', value: fills, ifTrue: 'fills'))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('title', retroDesktopPlainText(title)))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(
        StringProperty('info', retroDesktopPlainText(info), defaultValue: null),
      )
      ..add(
        StringProperty(
          'infoEnd',
          retroDesktopPlainText(infoEnd),
          defaultValue: null,
        ),
      )
      ..add(
        StringProperty(
          'infoFlag',
          retroDesktopPlainText(infoFlag),
          defaultValue: null,
        ),
      )
      ..add(IterableProperty<Widget>('status', status, defaultValue: const []))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onClose', onClose));
  }
}

class _InsideWindow extends InheritedWidget {
  const _InsideWindow({required super.child});
  @override
  bool updateShouldNotify(_InsideWindow old) => false;
}

class _RulePainter extends RetroDesktopPixelPainter {
  const _RulePainter(this.dark, this.light);
  final Color dark, light;
  @override
  void paint(RetroDesktopPixelGrid px, Size s) {
    final top = px.y(0);
    px.fillExact(px.x(0), top, px.x(s.width), top + px.hair, dark);
    px.fillExact(
      px.x(0),
      top + px.hair,
      px.x(s.width),
      top + 2 * px.hair,
      light,
    );
  }

  @override
  bool shouldRepaint(_RulePainter o) => o.dark != dark || o.light != light;
}

class _InfoStrip extends StatelessWidget {
  const _InfoStrip({this.info, this.end, this.flag, required this.inset});
  final Widget? info, end, flag;

  /// The space around the content.
  final EdgeInsets inset;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: RetroDesktopSpacing.s4),
      child: RetroDesktopPixelPaint(
        painter: _RulePainter(c.bevelDark, c.bevelLight),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 22),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              inset.left,
              RetroDesktopSpacing.px,
              inset.right,
              0,
            ),
            // The count at the start and the fact at the end on one line while both fit; past that (large text
            // on a phone) the end fact steps under the count, each whole, rather than the count being cut to a
            // third of the strip ("6 docu…").
            child: LayoutBuilder(
              builder: (context, box) => Wrap(
                alignment: WrapAlignment.spaceBetween,
                // One line stands on the strip's middle, as it did in a row; two fill it.
                runAlignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: RetroDesktopSpacing.s8,
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: box.maxWidth),
                    child: RetroDesktopSlotText(
                      info ?? const Text(''),
                      style: t.textTheme.caption,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (end != null || flag != null)
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: box.maxWidth),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (flag != null) ...[
                            Flexible(
                              child: DecoratedBox(
                                decoration: ShapeDecoration(
                                  color: c.text,
                                  shape: t.shapes.full,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    RetroDesktopSpacing.s4,
                                    RetroDesktopSpacing.px,
                                    RetroDesktopSpacing.s4,
                                    0,
                                  ),
                                  child: RetroDesktopSlotText(
                                    flag!,
                                    style: t.textTheme.pixel(
                                      15,
                                      14,
                                      color: c.paper,
                                    ),
                                    maxLines: 1,
                                    softWrap: false,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: RetroDesktopSpacing.s4),
                          ],
                          if (end != null)
                            Flexible(
                              child: RetroDesktopSlotText(
                                end!,
                                style: t.textTheme.caption,
                                maxLines: 1,
                                softWrap: false,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Status extends StatelessWidget {
  const _Status({required this.status, this.action, required this.inset});
  final List<Widget> status;
  final Widget? action;

  /// The space around the content.
  final EdgeInsets inset;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    final strong = t.textTheme.caption.copyWith(
      color: c.text,
      fontWeight: FontWeight.w700,
    );
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 26),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          rtl ? inset.right : inset.left,
          4,
          4,
          0,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) => Row(
            children: [
              // The action never pushes past the bar: at large text its words
              // give way inside it.
              if (action != null)
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: math.max(
                      0,
                      constraints.maxWidth - (t.desk ? 13 : 0),
                    ),
                  ),
                  child: action,
                ),
              // The words take the room left: the grow box stands in the window's corner however few they are.
              Expanded(
                child: Row(
                  children: [
                    for (var i = 0; i < status.length; i++) ...[
                      if (i > 0 || action != null) ...[
                        const SizedBox(width: RetroDesktopSpacing.s10),
                        _StatusRule(
                          c.brightness == Brightness.dark
                              ? c.bevelLight
                              : c.bevelDark,
                        ),
                        const SizedBox(width: RetroDesktopSpacing.s10),
                      ],
                      // Each as wide as its words while they fit. Past that they give way in proportion to their words,
                      // not equally, and wrap at a space (large text): a status cut to "kept as you …" said nothing.
                      Flexible(
                        flex:
                            1000 +
                            (retroDesktopPlainText(status[i])?.length ?? 0) *
                                40,
                        // A Text's `*words*` go to full ink and bold; any other widget is laid out as given.
                        child: switch (status[i]) {
                          Text(:final data?) => Text.rich(
                            TextSpan(
                              style: t.textTheme.caption,
                              children: _starred(data, strong),
                            ),
                          ),
                          final other => RetroDesktopSlotText(
                            other,
                            style: t.textTheme.caption,
                          ),
                        },
                      ),
                    ],
                  ],
                ),
              ),
              if (t.desk)
                _Chrome(
                  child: retroDesktopOwnSize(
                    width: 13,
                    height: 13,
                    // Its ridges face the corner it drags: in right to left
                    // it stands at the bottom left, mirrored.
                    child: Transform.flip(
                      flipX: Directionality.of(context) == TextDirection.rtl,
                      child: RetroDesktopPixelPaint(painter: _GrowBox(c)),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusRule extends StatelessWidget {
  const _StatusRule(this.color);
  final Color color;
  @override
  Widget build(BuildContext context) => retroDesktopOwnSize(
    width: 1,
    height: 12,
    child: RetroDesktopPixelPaint(painter: _DownRule(color)),
  );
}

class _DownRule extends RetroDesktopPixelPainter {
  const _DownRule(this.color);
  final Color color;
  @override
  void paint(RetroDesktopPixelGrid px, Size s) =>
      px.ruleDown(0, s.height, 0, color);
  @override
  bool shouldRepaint(_DownRule o) => o.color != color;
}

/// A white panel in a window, for a list, a text or a chart.
///
/// ```dart
/// RetroDesktopWell(child: RetroDesktopList(children: rows))
/// ```
class RetroDesktopWell extends StatelessWidget implements RetroDesktopFlush {
  /// A panel around [child].
  const RetroDesktopWell({
    super.key,
    required this.child,
    this.padding,
    this.style,
  });

  /// What is in it.
  final Widget child;

  /// The space around [child]; null takes none.
  final EdgeInsetsGeometry? padding;

  /// {@macro retro_desktop.style}
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    return retroDesktopSurface(
      states: const {},
      component: t.wellTheme.over(
        RetroDesktopStyle(
          backgroundColor: WidgetStatePropertyAll(t.colors.paper),
        ),
      ),
      scale: RetroDesktopSurfaceScale.surface,
      sunken: true,
      style: style,
      padding: padding ?? EdgeInsets.zero,
      // Its rows stand on its paper, as a list box's do.
      child: RetroDesktopRowGround(color: t.colors.paper, child: child),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// A row of buttons and fields below the title bar of a window.
///
/// Put an `Expanded` around the one that takes the space left. Without one the controls wrap where there is little
/// space. With a keyboard the whole bar is one stop, and the arrow keys move in it. From a search field or a slider in
/// it, Tab goes on to the next control.
///
/// ```dart
/// RetroDesktopToolbar(children: [Expanded(child: RetroDesktopTextField(hintText: 'Search')), RetroDesktopButton(Text('New'), isDefaultAction: true, icon: Icon(RetroDesktopGlyphs.plus), onPressed: () {})])
/// ```
class RetroDesktopToolbar extends StatelessWidget {
  /// A row of [children].
  const RetroDesktopToolbar({
    super.key,
    required this.children,
    this.gap = 8,
    this.style,
    this.padding = const EdgeInsetsDirectional.fromSTEB(
      RetroDesktopSpacing.s12,
      RetroDesktopSpacing.s10,
      RetroDesktopSpacing.s8,
      RetroDesktopSpacing.s6,
    ),
    this.semanticLabel,
  });

  /// The name for a screen reader, such as "Formatting"; null for none.
  final String? semanticLabel;

  /// {@macro retro_desktop.style}
  final RetroDesktopStyle? style;

  /// The controls.
  final List<Widget> children;

  /// The space between them.
  final double gap;

  /// The space around them.
  final EdgeInsetsGeometry padding;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final spacing = gap * t.density.horizontal;
    Widget row(List<Widget> kids) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < kids.length; i++) ...[
          if (i > 0) SizedBox(width: spacing),
          kids[i],
        ],
      ],
    );
    final Widget body;
    if (children.any((c) => c is Flexible)) {
      body = row(children);
    } else {
      final at = children.indexWhere((c) => c is Spacer);
      final start = at < 0 ? children : children.sublist(0, at);
      final end = at < 0 ? const <Widget>[] : children.sublist(at + 1);
      body = Row(
        children: [
          // Chip groups: a tool's reach takes the room between the faces, so
          // the tools stand [gap] apart as drawn, on a phone too.
          Expanded(
            child: RawChipGroup(
              spacing: spacing,
              runSpacing: spacing,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: start,
            ),
          ),
          if (end.isNotEmpty) ...[
            SizedBox(width: spacing),
            RawChipGroup(
              spacing: spacing,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: end,
            ),
          ],
        ],
      );
    }
    return retroDesktopSurface(
      states: const {},
      component: t.toolbarTheme.over(
        const RetroDesktopStyle(
          backgroundColor: WidgetStatePropertyAll(Color(0x00000000)),
          side: WidgetStatePropertyAll(BorderSide.none),
        ),
      ),
      style: style,
      bevel: false,
      padding: padding,
      child: RawToolbar(semanticLabel: semanticLabel, child: body),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DoubleProperty('gap', gap, defaultValue: 8))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: const EdgeInsetsDirectional.fromSTEB(
            RetroDesktopSpacing.s12,
            RetroDesktopSpacing.s10,
            RetroDesktopSpacing.s8,
            RetroDesktopSpacing.s6,
          ),
        ),
      );
  }
}

class _ToolRulePainter extends RetroDesktopPixelPainter {
  const _ToolRulePainter(this.c);
  final RetroDesktopColors c;
  @override
  void paint(RetroDesktopPixelGrid px, Size s) =>
      px.grooveDown(0, s.height, 0, c.bevelDark, c.bevelLight);

  @override
  bool shouldRepaint(_ToolRulePainter o) => o.c != c;
}

/// A line between two groups of controls in a `RetroDesktopToolbar`.
///
/// ```dart
/// RetroDesktopToolRule()
/// ```
class RetroDesktopToolRule extends StatelessWidget {
  /// A line.
  const RetroDesktopToolRule({super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: RetroDesktopSpacing.s4),
    child: retroDesktopOwnSize(
      width: 2,
      height: 20,
      child: RetroDesktopPixelPaint(
        painter: _ToolRulePainter(RetroDesktopTheme.of(context).colors),
      ),
    ),
  );
}

/// A short text in a `RetroDesktopToolbar`. It isn't shown below a width of 1024.
///
/// ```dart
/// RetroDesktopToolNote('Synced', icon: Icon(RetroDesktopGlyphs.cloudCheck))
/// ```
class RetroDesktopToolNote extends StatelessWidget {
  /// A note that says [text].
  const RetroDesktopToolNote(this.text, {super.key, this.icon, this.content});

  /// The text.
  final String text;

  /// The icon before it.
  final Widget? icon;

  /// A widget in place of [text]. A screen reader still reads [text].
  final Widget? content;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    if (!t.desk) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: RetroDesktopSpacing.s4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            retroDesktopGlyph(icon, size: 14, color: t.colors.textSecondary),
            const SizedBox(width: RetroDesktopSpacing.s6),
          ],
          RetroDesktopSlotText(
            content ?? Text(text),
            style: t.textTheme.caption,
            maxLines: 1,
            softWrap: false,
            semanticsLabel: content == null ? null : text,
          ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('text', text))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(
        DiagnosticsProperty<Widget>('content', content, defaultValue: null),
      );
  }
}

/// An icon on the desktop for something that can be opened, such as a disk or a document.
///
/// One press selects it and a second one opens it; on a phone one press opens it.
///
/// ```dart
/// RetroDesktopDeskIcon('Documents', art: const RetroDesktopSystemMark(size: 40), selected: true, onPressed: select, onOpen: open)
/// ```
class RetroDesktopDeskIcon extends StatefulWidget {
  /// An icon called [name].
  const RetroDesktopDeskIcon(
    this.name, {
    super.key,
    required this.art,
    this.selected = false,
    this.onPressed,
    this.onOpen,
    this.focusNode,
    this.autofocus = false,
  });

  /// Its name.
  final String name;

  /// Its picture, about 48 wide and high.
  final Widget art;

  /// Whether it is selected.
  final bool selected;

  /// Called when it is selected.
  final VoidCallback? onPressed;

  /// Called when it is opened.
  final VoidCallback? onOpen;

  /// {@macro retro_desktop.ownFocusNode}
  final FocusNode? focusNode;

  /// {@macro retro_desktop.autofocus}
  final bool autofocus;

  /// The width of an icon at the text size of [context]: 84, or more for larger text.
  static double widthOf(BuildContext context) =>
      (84 * math.max(1.0, MediaQuery.textScalerOf(context).scale(12) / 12))
          .roundToDouble();

  @override
  State<RetroDesktopDeskIcon> createState() => _RetroDesktopDeskIconState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('name', name))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(ObjectFlagProperty<VoidCallback>.has('onOpen', onOpen))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

class _RetroDesktopDeskIconState extends State<RetroDesktopDeskIcon> {
  Duration? _down, _last;

  // The time is the pointer's own; a press with none (the keyboard, a screen reader) selects.
  void _press() {
    final open = widget.onOpen;
    final at = _down;
    _down = null;
    if (!RetroDesktopTheme.of(context).desk && open != null) {
      open();
      return;
    }
    final last = _last;
    final twice = at != null && last != null && at - last <= kDoubleTapTimeout;
    _last = twice ? null : at;
    if (twice && open != null) {
      open();
    } else {
      widget.onPressed?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    final lit = widget.selected;
    final width = RetroDesktopDeskIcon.widthOf(context);
    final face = SizedBox(
      width: width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          widget.art,
          const SizedBox(height: RetroDesktopSpacing.s4),
          // The plate takes the family's control shape, as a file's name does.
          DecoratedBox(
            decoration: ShapeDecoration(
              color: lit ? c.highlight : c.markLabel,
              shape: t.shapes.small.copyWith(side: BorderSide.none),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: RetroDesktopSpacing.s4,
              ),
              child: _IconName(
                widget.name,
                t.textTheme
                    .text(12, 15, weight: FontWeight.w600)
                    .copyWith(color: lit ? c.onHighlight : null),
                // The plate's room: the icon's width, less the plate's 4 a side.
                width - 2 * RetroDesktopSpacing.s4,
              ),
            ),
          ),
        ],
      ),
    );
    if (widget.onPressed == null && widget.onOpen == null) {
      return Semantics(
        label: widget.name,
        child: ExcludeSemantics(child: face),
      );
    }
    return CallbackShortcuts(
      bindings: {
        if (widget.onOpen != null) ...{
          const SingleActivator(
            LogicalKeyboardKey.enter,
            includeRepeats: false,
          ): widget.onOpen!,
          const SingleActivator(
            LogicalKeyboardKey.numpadEnter,
            includeRepeats: false,
          ): widget.onOpen!,
        },
      },
      child: Listener(
        onPointerDown: (e) => _down = e.timeStamp,
        child: RetroDesktopPressable(
          focusNode: widget.focusNode,
          autofocus: widget.autofocus,
          label: widget.name,
          selected: lit,
          onPressed: _press,
          child: face,
        ),
      ),
    );
  }
}

// A desk icon's name, whole, on at most two lines broken only between words ("Docu" over "ments" broke inside one). A
// name that can't be (a word too long for its line, or three lines of words) stands on one line cut in its middle, as
// the period's file browser cut a long name ("Quarterly…report"): never an ellipsis inside a two-line name.
class _IconName extends StatelessWidget {
  const _IconName(this.name, this.style, this.room);

  final String name;
  final TextStyle style;
  final double room;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    bool fits(String words) {
      final p = TextPainter(
        text: TextSpan(text: words, style: style),
        textDirection: direction,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final w = p.width;
      p.dispose();
      return w <= room;
    }

    final whole = name.trim();
    final lines = <String>[];
    for (final word in whole.split(RegExp(r'\s+'))) {
      if (lines.isNotEmpty && fits('${lines.last} $word')) {
        lines.last = '${lines.last} $word';
      } else {
        lines.add(word);
      }
    }
    Widget line(String words) => Text(
      words,
      style: style,
      textAlign: TextAlign.center,
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.clip,
    );
    if (lines.length <= 2 && lines.every(fits)) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [for (final words in lines) line(words)],
      );
    }
    // The most of its start and end that fit either side of the ellipsis, the start the longer by one.
    final chars = whole.characters.toList();
    String cut(int keep) =>
        '${chars.take((keep + 1) ~/ 2).join().trimRight()}…'
        '${chars.skip(chars.length - keep ~/ 2).join().trimLeft()}';
    var lo = 0, hi = chars.length - 1;
    while (lo < hi) {
      final mid = (lo + hi + 1) ~/ 2;
      if (fits(cut(mid))) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    return line(cut(lo));
  }
}

/// A window of which only the title bar is shown; a press opens what it stands for.
///
/// It isn't shown on a phone, so give the same page a way in the navigation.
///
/// ```dart
/// RetroDesktopWindowShade(title: Text('Inbox · 18 open'), icon: Icon(RetroDesktopGlyphs.inbox), onPressed: open)
/// ```
class RetroDesktopWindowShade extends StatelessWidget {
  /// A title bar that says [title].
  const RetroDesktopWindowShade({
    super.key,
    required this.title,
    this.icon,
    this.onPressed,
    this.style,
    this.focusNode,
    this.autofocus = false,
  });

  /// {@macro retro_desktop.style}
  final RetroDesktopStyle? style;

  /// The title.
  final Widget title;

  /// The icon before the title.
  final Widget? icon;

  /// {@macro retro_desktop.onPressed}
  final VoidCallback? onPressed;

  /// {@macro retro_desktop.ownFocusNode}
  final FocusNode? focusNode;

  /// {@macro retro_desktop.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    final bar = retroDesktopSurface(
      shadows: _shadows(c, false),
      states: const {},
      style: style,
      scale: RetroDesktopSurfaceScale.window,
      padding: EdgeInsets.zero,
      component: t.windowShadeTheme
          .over(t.windowTheme)
          .over(
            RetroDesktopStyle(
              backgroundColor: WidgetStatePropertyAll(c.platinum),
            ),
          ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          RetroDesktopSpacing.s4 + RetroDesktopSpacing.px,
          RetroDesktopSpacing.px,
          RetroDesktopSpacing.s4 + RetroDesktopSpacing.px,
          RetroDesktopSpacing.px,
        ),
        child: _TitleBar(
          title: title,
          style: style,
          icon: icon,
          active: false,
          strong: true,
          folded: true,
        ),
      ),
    );
    return onPressed == null
        ? bar
        : RetroDesktopPressable(
            focusNode: focusNode,
            autofocus: autofocus,
            button: true,
            label: retroDesktopPlainText(title),
            onPressed: onPressed,
            child: RetroDesktopReach(child: bar),
          );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('title', retroDesktopPlainText(title)))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

/// A message in a page with an icon and buttons, such as one that something failed.
///
/// For one that the user has to answer first, use [showRetroDesktopDialog].
///
/// ```dart
/// RetroDesktopAlert(icon: Icon(RetroDesktopGlyphs.alarmClock), title: Text('Due at 14:00'), body: Text('The next step wants a warm room.'), meta: Text('in 4 h'), actions: [RetroDesktopButton(Text('Snooze'), onPressed: () {}), RetroDesktopButton(Text('Open'), isDefaultAction: true, onPressed: () {})])
/// ```
class RetroDesktopAlert extends StatelessWidget {
  /// A message that says [title].
  const RetroDesktopAlert({
    super.key,
    required this.title,
    this.body,
    this.icon = const RetroDesktopGlyph(RawGlyph.warning),
    this.meta,
    this.actions = const [],
    this.liveRegion = true,
    this.mark,
    this.style,
    this.floating = true,
  });

  /// {@macro retro_desktop.style}
  final RetroDesktopStyle? style;

  /// Whether a screen reader reads it when it appears.
  final bool liveRegion;

  /// Whether it has a shadow, as a window has. Set it to false inside a window.
  final bool floating;

  /// A picture in place of [icon].
  final Widget? mark;

  /// The title.
  final Widget title;

  /// The text below the title.
  final Widget? body;

  /// A small text beside the buttons, such as a time.
  final Widget? meta;

  /// The icon.
  final Widget icon;

  /// The buttons.
  final List<Widget> actions;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    final ink = RetroDesktopStyle.first(
      [style, t.noticeTheme],
      (s) => s.foregroundColor,
      const {},
    );
    final words = RetroDesktopStyle.first(
      [style, t.noticeTheme],
      (s) => s.textStyle,
      const {},
    );
    return Semantics(
      container: true,
      liveRegion: liveRegion,
      child: retroDesktopSurface(
        shadows: floating ? _shadows(c, true) : null,
        states: const {},
        style: style,
        scale: RetroDesktopSurfaceScale.window,
        component: t.noticeTheme.over(
          RetroDesktopStyle(
            backgroundColor: WidgetStatePropertyAll(c.platinum),
          ),
        ),
        padding: const EdgeInsets.fromLTRB(
          RetroDesktopSpacing.s16,
          RetroDesktopSpacing.s16,
          RetroDesktopSpacing.s16,
          RetroDesktopSpacing.s12,
        ),
        child: Padding(
          padding: EdgeInsets.zero,
          child: RetroDesktopColumn(
            gap: 14,
            children: [
              LayoutBuilder(
                builder: (context, room) {
                  final titleStyle = t.textTheme.sub
                      .merge(words)
                      .copyWith(color: ink);
                  // The picture opens the box beside the title's top; once the title's first line grows taller than the
                  // picture (at a larger text size), the picture comes down to stand on its capitals' middle (left at
                  // the top, it stood above the words).
                  final down = math.max(
                    0.0,
                    retroDesktopCapsLine(context, titleStyle).middle - 20,
                  );
                  final markView = Container(
                    width: 40,
                    height: 40 + down,
                    padding: EdgeInsets.only(top: down),
                    child: ExcludeSemantics(
                      child: Center(
                        // An alert glyph opens the box with the period's picture
                        // for it (the note, the caution triangle, the stop
                        // sign); any other glyph is drawn in the box's ink.
                        child:
                            mark ??
                            switch (retroDesktopToneOfGlyph(icon, t)) {
                              final tone? => retroDesktopAlertArt(
                                t,
                                tone,
                                size:
                                    RetroDesktopStyle.first(
                                      [style, t.noticeTheme],
                                      (s) => s.iconSize,
                                      const {},
                                    ) ??
                                    32,
                              ),
                              null => retroDesktopGlyph(
                                icon,
                                size:
                                    RetroDesktopStyle.first(
                                      [style, t.noticeTheme],
                                      (s) => s.iconSize,
                                      const {},
                                    ) ??
                                    36,
                                color: ink ?? c.text,
                              ),
                            },
                      ),
                    ),
                  );
                  final textView = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      RetroDesktopSlotText(title, style: titleStyle),
                      if (body != null) ...[
                        const SizedBox(height: RetroDesktopSpacing.s4),
                        RetroDesktopSlotText(
                          body!,
                          style: t.textTheme.note
                              .merge(words)
                              .copyWith(color: ink),
                        ),
                      ],
                    ],
                  );
                  return room.maxWidth < 120
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            markView,
                            const SizedBox(height: RetroDesktopSpacing.s8),
                            textView,
                          ],
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            markView,
                            const SizedBox(width: RetroDesktopSpacing.s14),
                            Expanded(child: textView),
                          ],
                        );
                },
              ),
              if (actions.isNotEmpty || meta != null)
                RetroDesktopSplit(
                  gap: 8,
                  runGap: 8,
                  start: meta == null
                      ? const SizedBox.shrink()
                      : RetroDesktopSlotText(
                          meta!,
                          style: t.textTheme.caption.copyWith(
                            color: c.textTertiary,
                          ),
                          maxLines: 1,
                        ),
                  end: Wrap(
                    alignment: WrapAlignment.end,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: RetroDesktopSpacing.s8,
                    runSpacing: RetroDesktopSpacing.s8,
                    children: actions,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'liveRegion',
          value: liveRegion,
          ifFalse: 'liveRegion: false',
        ),
      )
      ..add(
        FlagProperty('floating', value: floating, ifFalse: 'floating: false'),
      )
      ..add(StringProperty('title', retroDesktopPlainText(title)))
      ..add(
        StringProperty('body', retroDesktopPlainText(body), defaultValue: null),
      )
      ..add(
        StringProperty('meta', retroDesktopPlainText(meta), defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<Widget>(
          'icon',
          icon,
          defaultValue: const RetroDesktopGlyph(RawGlyph.warning),
        ),
      );
  }
}

/// A column of windows on a [RetroDesktopDesktop], which is 12 columns wide.
class RetroDesktopWindowColumn {
  /// A column with [windows].
  const RetroDesktopWindowColumn({
    required this.span,
    required this.windows,
    this.under = const [],
  });

  /// How many of the 12 columns it takes.
  final int span;

  /// The windows below each other; the last one takes the height that is left.
  final List<Widget> windows;

  /// More columns below the windows, beside each other.
  final List<RetroDesktopWindowColumn> under;
}

String? _titleOf(Widget w) => switch (w) {
  final RetroDesktopWindow x => retroDesktopPlainText(x.title),
  final RetroDesktopAlert x => retroDesktopPlainText(x.title),
  final RetroDesktopWindowShade x => retroDesktopPlainText(x.title),
  _ => null,
};

/// A page of windows. On a phone they are below each other, the active one first; from 1024 wide they are in columns.
///
/// ```dart
/// RetroDesktopDesktop(active: 'Today', tiles: [RetroDesktopWindowColumn(span: 8, windows: [RetroDesktopWindow(title: Text('Today'), child: list)]), RetroDesktopWindowColumn(span: 4, windows: [RetroDesktopWindow(title: Text('Recent'), child: other)])])
/// ```
class RetroDesktopDesktop extends StatelessWidget {
  /// A desktop with the windows of [tiles].
  const RetroDesktopDesktop({
    super.key,
    this.style,
    required this.tiles,
    this.active,
    this.whole = false,
    this.marks,
    this.strip,
    this.phoneOrder = const [],
  });

  /// The columns with the windows.
  final List<RetroDesktopWindowColumn> tiles;

  /// The title of the active window; without one, or with a title that no window has, the first is active.
  final String? active;

  /// Whether a large widget in the active window, such as a [RetroDesktopBigFigure], keeps its size on a phone.
  final bool whole;

  /// Icons at the end of the desktop, such as [RetroDesktopDeskIcon]s. A phone shows them only with [whole].
  final Widget? marks;

  /// The bar at the bottom of the screen, a `RetroDesktopDeskStrip`. A phone doesn't show it.
  final Widget? strip;

  /// The titles of the windows in the order for a phone; the others follow. Without it the active window is first.
  final List<String> phoneOrder;

  /// {@macro retro_desktop.style}
  ///
  /// Doesn't use `sideColor`, `overlayColor`, `alignment`, `mouseCursor`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) => retroDesktopPartStyled(
    context,
    component: RetroDesktopTheme.of(context).desktopTheme,
    style: style,
    child: _bare(context),
  );

  Widget _bare(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final entries = <Widget>[];
    final specs = <_Spec>[];
    _Spec walk(RetroDesktopWindowColumn tile) {
      final items = <int>[];
      for (final w in tile.windows) {
        items.add(entries.length);
        entries.add(w);
      }
      final under = [for (final u in tile.under) walk(u)];
      return _Spec(tile.span, items, under);
    }

    for (final tile in tiles) {
      specs.add(walk(tile));
    }
    var chosen = -1;
    for (var i = 0; i < entries.length; i++) {
      final w = entries[i];
      if (w is RetroDesktopWindow && retroDesktopPlainText(w.title) == active) {
        chosen = i;
        break;
      }
    }
    if (chosen < 0) chosen = entries.indexWhere((w) => w is RetroDesktopWindow);
    if (chosen < 0) {
      chosen = entries.indexWhere(
        (w) => w is! RetroDesktopAlert && w is! RetroDesktopWindowShade,
      );
    }
    Widget slot(int i) => RetroDesktopWindowScope(
      active: i == chosen,
      compact: !whole,
      child: entries[i],
    );
    if (!t.desk) {
      final order = _phoneOrder(entries, specs, chosen);
      return Padding(
        padding: const EdgeInsets.fromLTRB(
          RetroDesktopSpacing.s12,
          RetroDesktopSpacing.s12,
          RetroDesktopSpacing.s12,
          RetroDesktopSpacing.s20,
        ),
        child: RetroDesktopColumn(
          gap: 12,
          children: [
            for (final i in order) slot(i),
            if (whole && marks != null) marks!,
          ],
        ),
      );
    }
    return _Tiles(
      specs: specs,
      alerts: {
        for (var i = 0; i < entries.length; i++)
          if (entries[i] is RetroDesktopAlert) i,
      },
      fixed: {
        for (var i = 0; i < entries.length; i++)
          if (entries[i] is RetroDesktopAlert ||
              entries[i] is RetroDesktopWindowShade)
            i,
      },
      active: chosen,
      hasMarks: marks != null,
      hasStrip: strip != null,
      direction: Directionality.of(context),
      children: [
        for (var i = 0; i < entries.length; i++) slot(i),
        ?marks,
        ?strip,
      ],
    );
  }

  List<int> _phoneOrder(List<Widget> entries, List<_Spec> specs, int chosen) {
    final out = <int>[];
    void add(int i) {
      if (out.contains(i) || entries[i] is RetroDesktopWindowShade) return;
      out.add(i);
    }

    for (final title in phoneOrder) {
      for (var i = 0; i < entries.length; i++) {
        if (_titleOf(entries[i]) == title) {
          add(i);
          break;
        }
      }
    }
    if (chosen >= 0) add(chosen);
    // The tile the active window stands in, then the tiles after it, then round to the first.
    bool holds(_Spec s) =>
        s.items.contains(chosen) || s.under.any((u) => holds(u));
    final from = math.max(0, specs.indexWhere(holds));
    void walk(_Spec s) {
      s.items.forEach(add);
      s.under.forEach(walk);
    }

    for (var k = 0; k < specs.length; k++) {
      walk(specs[(from + k) % specs.length]);
    }
    return out;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RetroDesktopStyle>(
        'style',
        style,
        defaultValue: null,
      ),
    );
    properties
      ..add(IterableProperty<RetroDesktopWindowColumn>('tiles', tiles))
      ..add(StringProperty('active', active, defaultValue: null))
      ..add(FlagProperty('whole', value: whole, ifTrue: 'whole'))
      ..add(
        IterableProperty<String>(
          'phoneOrder',
          phoneOrder,
          defaultValue: const [],
        ),
      );
  }
}

class _Spec {
  const _Spec(this.span, this.items, this.under);
  final int span;
  final List<int> items;
  final List<_Spec> under;
}

class _Tiles extends MultiChildRenderObjectWidget {
  const _Tiles({
    required this.specs,
    required this.alerts,
    required this.fixed,
    required this.active,
    required this.hasMarks,
    required this.hasStrip,
    required this.direction,
    required super.children,
  });
  final List<_Spec> specs;
  final Set<int> alerts, fixed;
  final int active;
  final bool hasMarks, hasStrip;
  final TextDirection direction;
  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderRetroDesktopTiles(this);
  @override
  void updateRenderObject(BuildContext context, _RenderRetroDesktopTiles o) {
    o
      .._w = this
      ..markNeedsLayout();
  }
}

class _TileData extends ContainerBoxParentData<RenderBox> {}

/// How far a message lies over the window beside it.
class _Hang {
  const _Hang(this.top, this.start, this.end);

  /// How far down it is, or up if it is negative.
  final double top;

  /// How far it is over its neighbour, and how far from the end of its column.
  final double start, end;
}

const _overSide = _Hang(72, 104, 28);
const _overAbove = _Hang(-44, 20, 12);

/// Lays out the windows of a desktop.
class _RenderRetroDesktopTiles extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _TileData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _TileData> {
  _RenderRetroDesktopTiles(this._w);
  _Tiles _w;
  static const double _gut = 24, _startPad = 24, _topPad = 24, _rail = 96;
  static const double _most = 1680, _reach = 140;
  final Set<int> _withdrawn = {};
  final Map<int, _Hang> _hanging = {};
  double _laidWidth = 0;
  late List<RenderBox> _kids;

  /// The start and the width of each column.
  List<(double, double)> _spans(List<_Spec> specs, double x, double w) {
    final sum = specs.fold<int>(0, (a, s) => a + s.span);
    final columns = math.max(sum, specs.length == 1 && sum < 12 ? 12 : sum);
    final unit = (w + _gut) / (columns == 0 ? 1 : columns);
    final out = <(double, double)>[];
    var at = 0.0;
    for (final s in specs) {
      final a = (x + at).roundToDouble();
      final b = (x + at + s.span * unit - _gut).roundToDouble();
      out.add((a, b - a));
      at += s.span * unit;
    }
    return out;
  }

  _Hang? _hangOf(_Spec s, int index, bool above, bool besides) {
    final i = s.items[index];
    if (index != 0 || !_w.alerts.contains(i) || _withdrawn.contains(i)) {
      return null;
    }
    if (above) return _overAbove;
    return besides ? _overSide : null;
  }

  /// Lays out the windows of a column and returns its height.
  double _natural(_Spec s, double w, bool above, bool besides) {
    var y = 0.0;
    for (var n = 0; n < s.items.length; n++) {
      final i = s.items[n];
      final hang = _hangOf(s, n, above, besides);
      final cw = hang == null ? w : w + hang.start - hang.end;
      _kids[i].layout(BoxConstraints.tightFor(width: cw), parentUsesSize: true);
      if (hang != null) {
        _hanging[i] = hang;
        y += hang.top;
      } else {
        _hanging.remove(i);
      }
      y += _kids[i].size.height;
      if (n < s.items.length - 1 || s.under.isNotEmpty) y += _gut;
    }
    if (s.under.isNotEmpty) {
      y += _underHeight(s, w);
    }
    return y;
  }

  double _underHeight(_Spec s, double w) {
    final spans = _spans(s.under, 0, w);
    var h = 0.0;
    for (var k = 0; k < s.under.length; k++) {
      h = math.max(h, _natural(s.under[k], spans[k].$2, true, k > 0));
    }
    return h;
  }

  void _place(_Spec s, double x, double y, double w, double height) {
    final natural = _measured(s, w);
    final slack = math.max(0.0, height - natural);
    final grower = s.under.isNotEmpty ? -1 : _growerOf(s);
    var at = y;
    for (var n = 0; n < s.items.length; n++) {
      final i = s.items[n];
      final k = _kids[i];
      final hang = _hanging[i];
      if (hang != null) at += hang.top;
      if (i == grower && slack > 0) {
        k.layout(
          BoxConstraints.tightFor(
            width: k.size.width,
            height: k.size.height + slack,
          ),
          parentUsesSize: true,
        );
      }
      final dx = hang == null ? x : x - hang.start;
      _set(k, dx, at);
      at += k.size.height;
      if (n < s.items.length - 1 || s.under.isNotEmpty) at += _gut;
    }
    if (s.under.isNotEmpty) {
      final rowH = y + height - at;
      final spans = _spans(s.under, x, w);
      for (var k = 0; k < s.under.length; k++) {
        _place(s.under[k], spans[k].$1, at, spans[k].$2, rowH);
      }
    }
  }

  /// The height of a column.
  double _measured(_Spec s, double w) {
    var y = 0.0;
    for (var n = 0; n < s.items.length; n++) {
      final i = s.items[n];
      final hang = _hanging[i];
      if (hang != null) y += hang.top;
      y += _kids[i].size.height;
      if (n < s.items.length - 1 || s.under.isNotEmpty) y += _gut;
    }
    if (s.under.isNotEmpty) {
      final spans = _spans(s.under, 0, w);
      var h = 0.0;
      for (var k = 0; k < s.under.length; k++) {
        h = math.max(h, _measured(s.under[k], spans[k].$2));
      }
      y += h;
    }
    return y;
  }

  int _growerOf(_Spec s) {
    for (final i in s.items.reversed) {
      if (!_w.fixed.contains(i)) return i;
    }
    return -1;
  }

  void _set(RenderBox k, double x, double y) {
    final rtl = _w.direction == TextDirection.rtl;
    (k.parentData as _TileData).offset = Offset(
      rtl ? _laidWidth - x - k.size.width : x,
      y,
    );
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _TileData) child.parentData = _TileData();
  }

  double _width() => constraints.hasBoundedWidth ? constraints.maxWidth : 1440;

  @override
  void performLayout() {
    _kids = getChildrenAsList();
    final count = _kids.length;
    final marks = _w.hasMarks ? _kids[count - (_w.hasStrip ? 2 : 1)] : null;
    final strip = _w.hasStrip ? _kids[count - 1] : null;
    final total = _width();
    _laidWidth = total;
    final railRoom = marks == null ? _gut : _rail + _gut;
    final grid = math.min(total - _startPad - railRoom, _most);
    _withdrawn.clear();
    var height = 0.0;
    // Under the windows: the page's foot, or the strip standing 16 lp below them and 8 above the foot.
    strip?.layout(BoxConstraints(maxWidth: total), parentUsesSize: true);
    final foot = strip == null ? 8.0 : _gut - 8 + strip.size.height + 8;
    // An overlay that would hide words withdraws to its own column; the second pass lays out what that moved.
    for (var pass = 0; pass < 6; pass++) {
      final spans = _spans(_w.specs, _startPad, grid);
      height = 0;
      for (var k = 0; k < _w.specs.length; k++) {
        height = math.max(
          height,
          _natural(_w.specs[k], spans[k].$2, false, k > 0),
        );
      }
      height = height.ceilToDouble();
      // A little short of the screen and the windows reach the strip. Far short and they stand on the desk as they are.
      final screen = constraints.minHeight - _topPad - foot;
      if (screen > height && screen - height <= _reach) height = screen;
      for (var k = 0; k < _w.specs.length; k++) {
        _place(_w.specs[k], spans[k].$1, _topPad, spans[k].$2, height);
      }
      // Reads the sizes of what lies far under it, which a layout callback may.
      var blocked = const <int>{};
      invokeLayoutCallback<BoxConstraints>((_) => blocked = _blocked());
      if (blocked.isEmpty) break;
      _withdrawn.addAll(blocked);
    }
    // The rail and the strip keep to the screen's foot however short the windows.
    var floor = math.max(height, constraints.minHeight - _topPad - foot);
    if (marks != null) {
      // Marks taller than the windows beside them make the page taller: they are never cut.
      marks.layout(
        const BoxConstraints.tightFor(width: _rail),
        parentUsesSize: true,
      );
      floor = math.max(floor, marks.size.height);
    }
    var bottom = _topPad + floor + 8;
    if (marks != null) {
      marks.layout(
        BoxConstraints.tightFor(width: _rail, height: floor),
        parentUsesSize: true,
      );
      _set(marks, total - _rail, _topPad);
    }
    if (strip != null) {
      _set(strip, 0, _topPad + floor + _gut - 8);
      bottom = _topPad + floor + _gut - 8 + strip.size.height + 8;
    }
    size = constraints.constrain(Size(total, bottom));
  }

  Set<int> _blocked() {
    final out = <int>{};
    for (final MapEntry(key: i, value: _) in _hanging.entries) {
      final a = _kids[i];
      final rect = (a.parentData as _TileData).offset & a.size;
      for (var n = 0; n < _kids.length; n++) {
        if (n == i) continue;
        final other = _kids[n];
        if (!other.hasSize) continue;
        final at = (other.parentData as _TileData).offset & other.size;
        if (!at.overlaps(rect)) continue;
        if (_holdsContent(other, rect)) {
          out.add(i);
          break;
        }
      }
    }
    return out;
  }

  bool _holdsContent(RenderObject node, Rect rect) {
    if (node is _RenderChrome) return false;
    if (node is RenderBox && node.hasSize) {
      Rect local(Rect r) =>
          MatrixUtils.transformRect(node.getTransformTo(this), r);
      if (node is RenderParagraph) {
        final length = node.text.toPlainText().length;
        for (final box in node.getBoxesForSelection(
          TextSelection(baseOffset: 0, extentOffset: length),
        )) {
          if (local(box.toRect()).overlaps(rect)) return true;
        }
        return false;
      }
      if (node is RenderEditable ||
          node is RenderImage ||
          (node is RenderRetroDesktopPixelPaint && node.child == null) ||
          (node is RenderCustomPaint &&
              node.child == null &&
              (node.painter != null || node.foregroundPainter != null))) {
        return local(Offset.zero & node.size).overlaps(rect);
      }
    }
    var found = false;
    node.visitChildren((c) {
      if (!found) found = _holdsContent(c, rect);
    });
    return found;
  }

  @override
  double computeMinIntrinsicWidth(double height) => 0;
  @override
  double computeMaxIntrinsicWidth(double height) => 0;
  @override
  double computeMinIntrinsicHeight(double width) => 0;
  @override
  double computeMaxIntrinsicHeight(double width) => 0;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.smallest;

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final kids = getChildrenAsList();
    final order = _paintOrder(kids);
    for (final k in order.reversed) {
      final d = k.parentData as _TileData;
      final hit = result.addWithPaintOffset(
        offset: d.offset,
        position: position,
        hitTest: (r, p) => k.hitTest(r, position: p),
      );
      if (hit) return true;
    }
    return false;
  }

  List<RenderBox> _paintOrder(List<RenderBox> kids) {
    final first = <RenderBox>[], last = <RenderBox>[];
    for (var i = 0; i < kids.length; i++) {
      if (i == _w.active || _w.alerts.contains(i)) continue;
      first.add(kids[i]);
    }
    if (_w.active >= 0 && _w.active < kids.length) last.add(kids[_w.active]);
    for (final i in _w.alerts) {
      if (i < kids.length) last.add(kids[i]);
    }
    return [...first, ...last];
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final k in _paintOrder(getChildrenAsList())) {
      context.paintChild(k, offset + (k.parentData as _TileData).offset);
    }
  }
}
