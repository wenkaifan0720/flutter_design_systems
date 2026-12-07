/// What a terminal says while it works and when it is done: the braille
/// spinner, the block progress bar, the blinking caret and the toast.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../cursor.dart';
import '../glyphs.dart';
import '../grid.dart';
import '../primitives/box.dart';
import '../progress_glyphs.dart';
import '../primitives/control.dart';
import '../primitives/spring.dart';
import '../primitives/style_slots.dart';
import '../style.dart';
import '../theme.dart';
import 'button.dart';
import 'key_hint.dart';
import 'pane.dart';

/// What a message means, each with its glyph so it reads without colour:
/// `i`, `✓`, `!`, `✗`.
enum TermTone {
  /// Plain news, dim `·`.
  neutral,

  /// Worth knowing, `i` in the info text colour.
  info,

  /// Done and well, `✓` in green.
  success,

  /// Look at it, `!` in yellow.
  warning,

  /// Failed, `✗` in red.
  error;

  /// The glyph written before the text, from [glyphs]: a dot, `i`, a
  /// check, `!` or a cross by default.
  String glyphOf(TermGlyphs glyphs) => switch (this) {
    neutral => glyphs.dot,
    info => glyphs.info,
    success => glyphs.check,
    warning => glyphs.warning,
    error => glyphs.cross,
  };

  /// The tone's colour in [theme].
  Color colorIn(TermThemeData theme) => switch (this) {
    neutral => theme.dim,
    info => theme.info,
    success => theme.success,
    warning => theme.warning,
    error => theme.danger,
  };
}

/// A spinner, one cell, stepping through the theme's [TermSpinnerFrames]: by
/// default braille, `⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏`, a frame every 80 ms, painted rather than
/// drawn from the font so every platform shows the same dots. It holds still
/// under Reduce Motion. A screen reader hears
/// [semanticLabel] (the localized "loading" when null), never the dots.
///
/// ```dart
/// const TermSpinner()
/// ```
class TermSpinner extends StatelessWidget {
  /// A spinner.
  const TermSpinner({super.key, this.color, this.semanticLabel, this.style});

  /// Overrides, over the theme's [TermComponentThemes.spinner]:
  /// `foreground` (the dots), under [color]. Its size slots size the
  /// spinner's cell. `textStyle` doesn't apply: each frame is fit to its
  /// cell.
  ///
  /// Reads only `foreground`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `alignment`.
  final TermStyle? style;

  /// The dots' colour; null: the accent.
  final Color? color;

  /// What a screen reader hears.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final rest = RawStyleOf([style, theme.components.spinner], const {});
    final grid = context.termGrid;
    return termSized(
      rest,
      Semantics(
        label:
            semanticLabel ?? RawWidgetsLocalizations.of(context).loadingLabel,
        child: ExcludeSemantics(
          child: TermStepper(
            period: theme.spinner.interval,
            builder: (context, step) => CustomPaint(
              size: Size(grid.cellWidth, grid.lineHeight),
              painter: _SpinnerFrame(
                grid: grid,
                glyph: theme.spinner.frames[step % theme.spinner.frames.length],
                style: theme.textStyle,
                color:
                    color ??
                    RawStyleOf([
                      style,
                      theme.components.spinner,
                    ], const {}).foregroundColor ??
                    theme.accent,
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
    properties.add(
      StringProperty('semanticLabel', semanticLabel, defaultValue: null),
    );
  }
}

/// A progress bar of block glyphs, [cols] cells wide, filled in eighths of
/// a cell (`█▉▊▋▌▍▎▏`), with the percentage after it. [value] null is a
/// three-cell block that steps back and forth. A screen reader hears the
/// percentage as its value.
///
/// ```dart
/// const TermProgressBar(value: 0.42, cols: 20)
/// ```
class TermProgressBar extends StatelessWidget {
  /// A bar at [value].
  const TermProgressBar({
    super.key,
    required this.value,
    this.cols = 20,
    this.showPercent = true,
    this.color,
    this.semanticLabel,
    this.style,
  });

  /// Overrides, over the theme's [TermComponentThemes.progress]: `fill` (the
  /// blocks, under [color]) and `edge` (the dots of the cells left).
  ///
  /// Reads only `fill`, `edge`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `alignment` and `textStyle`.
  final TermStyle? style;

  /// 0 to 1, or null while the amount is unknown.
  final double? value;

  /// Preferred track width in cells. The track shortens to leave the percentage visible.
  final int cols;

  /// Whether the percentage is written after it.
  final bool showPercent;

  /// The bar's colour; null: the accent.
  final Color? color;

  /// What a screen reader calls it.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final direction = Directionality.of(context);
    final own = RawStyleOf([style, theme.components.progress], const {});
    final ink = color ?? own.backgroundColor ?? theme.accent;
    final track = own.sideColor ?? theme.rule;
    final v = value;
    final percent = v == null ? null : '${(v.clamp(0, 1) * 100).round()}%';
    return termSized(
      own,
      Semantics(
        label: semanticLabel,
        value: percent,
        child: ExcludeSemantics(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final withPercent = showPercent && percent != null;
              final available = constraints.maxWidth.isFinite
                  ? grid.colsIn(constraints.maxWidth)
                  : cols + 5;
              final count = (available - (withPercent ? 5 : 0)).clamp(0, cols);
              if (count == 0 && withPercent) {
                return Text(
                  percent,
                  style: theme.dimStyle.merge(own.textStyle),
                );
              }
              final Widget bar;
              if (v == null) {
                bar = TermStepper(
                  period: theme.spinner.interval * 1.5,
                  builder: (context, step) {
                    final span = count - 3;
                    final at = span <= 0
                        ? 0
                        : (step % (span * 2) < span
                              ? step % span
                              : span - step % span);
                    return CustomPaint(
                      size: Size(grid.cols(count), grid.lineHeight),
                      painter: _Bounce(
                        grid: grid,
                        at: at,
                        color: ink,
                        track: track,
                        direction: direction,
                        glyphs: theme.bars,
                        style: theme.textStyle.merge(own.textStyle),
                      ),
                    );
                  },
                );
              } else {
                bar = TermSpring(
                  target: v.clamp(0, 1).toDouble(),
                  token: context.termTheme.motion.move,
                  spatial: true,
                  builder: (context, t, _) => CustomPaint(
                    size: Size(grid.cols(count), grid.lineHeight),
                    painter: TermBlocksPainter(
                      grid: grid,
                      value: t.clamp(0, 1),
                      color: ink,
                      track: track,
                      textDirection: direction,
                      glyphs: theme.bars,
                      glyphStyle: theme.textStyle,
                    ),
                  ),
                );
              }
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  bar,
                  if (withPercent) ...[
                    SizedBox(width: grid.cellWidth),
                    SizedBox(
                      width: grid.cols(4),
                      child: Text(
                        percent,
                        style: theme.dimStyle.merge(own.textStyle),
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(IntProperty('cols', cols));
  }
}

class _Bounce extends CustomPainter {
  const _Bounce({
    required this.grid,
    required this.at,
    required this.color,
    required this.track,
    required this.direction,
    required this.glyphs,
    required this.style,
  });

  final TermGrid grid;
  final int at;
  final Color color;
  final Color track;
  final TextDirection direction;
  final TermBarGlyphs glyphs;
  final TextStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    if (!glyphs.isPainted) {
      termPaintBarGlyphs(
        canvas,
        size,
        grid,
        glyphs,
        color: color,
        track: track,
        style: style,
        rtl: direction == TextDirection.rtl,
        lit: (at, 3),
      );
      return;
    }
    final cw = grid.cellWidth;
    final h = grid.fontSize;
    final top = (size.height - h) / 2;
    // A dot in every cell the blocks are not in, as the bar draws its rest.
    final cells = (size.width / cw + 1e-6).floor();
    final blockWidth = grid.cols(cells.clamp(0, 3));
    final dot = Paint()..color = track;
    final radius = grid.fontSize / 15 * 1.5;
    for (var i = 0; i < cells; i++) {
      if (i >= at && i < at + 3) continue;
      final cx = cw * i + cw / 2;
      canvas.drawCircle(
        Offset(
          direction == TextDirection.rtl ? size.width - cx : cx,
          size.height / 2,
        ),
        radius,
        dot,
      );
    }
    var x = at * cw;
    if (direction == TextDirection.rtl) x = size.width - x - blockWidth;
    canvas.drawRect(
      Rect.fromLTWH(x, top, blockWidth, h),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_Bounce old) =>
      old.at != at ||
      old.color != color ||
      old.track != track ||
      old.direction != direction ||
      old.glyphs != glyphs ||
      old.style != style;
}

class _SpinnerFrame extends CustomPainter {
  const _SpinnerFrame({
    required this.grid,
    required this.glyph,
    required this.color,
    required this.style,
  });

  final TermGrid grid;
  final String glyph;
  final Color color;
  final TextStyle style;

  @override
  void paint(Canvas canvas, Size size) => termPaintGlyphCell(
    canvas,
    Offset.zero & size,
    glyph,
    color,
    grid,
    style: style,
  );

  @override
  bool shouldRepaint(_SpinnerFrame old) =>
      old.glyph != glyph ||
      old.color != color ||
      old.grid != grid ||
      old.style != style;
}

/// The caret after a prompt that waits for input, in the theme's
/// [TermCursor]: by default a block a cell wide, blinking at the terminal's
/// half-second. It stays lit under Reduce Motion. A screen reader skips it.
///
/// ```dart
/// const TermCaret()
/// ```
class TermCaret extends StatelessWidget {
  /// The theme's cursor.
  const TermCaret({super.key, this.color, this.style});

  /// Its text colour; null: its style's `fill`, else the theme's
  /// [TermThemeData.cursorColor].
  final Color? color;

  /// Overrides, over the theme's [TermComponentThemes.caret]: `fill` (its
  /// text colour, under [color]), its size slots (the mark's box; a cell by a line
  /// by default, the mark the surface's height in it) and `shape`,
  /// `borderRadius`, `corners` and `side` (a block's outline and line).
  ///
  /// Reads only `fill`, `side`, `shape`, `borderRadius`, `corners`,
  /// `minimumSize`, `maximumSize` and `fixedSize`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final cursor = theme.cursor;
    final own = RawStyleOf([style, theme.components.caret], const {});
    final ink = color ?? own.backgroundColor ?? theme.cursorColor;
    final box = termControlSize(own, Size(grid.cellWidth, grid.lineHeight));
    // An app's size is the mark's own; Terminal's is the face's height in a
    // line.
    final face = termSizes(own) ? box : Size(box.width, grid.fontSize * 1.25);
    final side = termSideGiven(own);
    final outline =
        termOutlineOf(own) ??
        (side == null ? null : const RoundedRectangleBorder());
    Widget mark(bool on) => SizedBox(
      width: box.width,
      height: box.height,
      child: Center(
        child: cursor.shape == TermCursorShape.block
            ? outline == null
                  ? Container(
                      width: face.width,
                      height: face.height,
                      color: on ? ink : null,
                    )
                  : SizedBox.fromSize(
                      size: face,
                      child: DecoratedBox(
                        decoration: ShapeDecoration(
                          color: on ? ink : const Color(0x00000000),
                          shape: outline.copyWith(
                            side: side ?? BorderSide.none,
                          ),
                        ),
                      ),
                    )
            : CustomPaint(
                size: face,
                painter: on
                    ? _CaretMark(
                        shape: cursor.shape,
                        color: ink,
                        width: termCursorMarkWidth(theme, grid),
                        rtl:
                            Directionality.maybeOf(context) ==
                            TextDirection.rtl,
                      )
                    : null,
              ),
      ),
    );
    return ExcludeSemantics(
      child: cursor.steady
          ? mark(true)
          : TermStepper(
              period: cursor.blink ?? context.termTheme.motion.caretHalfPeriod,
              builder: (context, step) => mark(step.isEven),
            ),
    );
  }
}

class _CaretMark extends CustomPainter {
  const _CaretMark({
    required this.shape,
    required this.color,
    required this.width,
    required this.rtl,
  });

  final TermCursorShape shape;
  final Color color;
  final double width;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) => termPaintCursorShape(
    canvas,
    Offset.zero & size,
    shape,
    Paint()..color = color,
    width: width,
    rtl: rtl,
  );

  @override
  bool shouldRepaint(_CaretMark old) =>
      old.shape != shape ||
      old.color != color ||
      old.width != width ||
      old.rtl != rtl;
}

/// Hosts Terminal's toasts over [child] (`TermApp` and [TermHost] put one
/// above the navigator) for [showTermToast].
///
/// A toast is a raised pane over the foot of the screen: the tone's glyph,
/// the message, the action as a bracketed button, and `esc` to dismiss
/// (F6 moves the keyboard's focus to it and back). It rises a line as it
/// enters.
///
/// ```dart
/// showTermToast(
///   context,
///   message: 'deployed atlas-api to staging',
///   tone: TermTone.success,
/// );
/// ```
class TermToaster extends StatelessWidget {
  /// Toasts over [child].
  const TermToaster({super.key, required this.child});

  /// The app.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final grid = context.termGrid;
    return RawToaster(
      padding: EdgeInsets.fromLTRB(
        grid.cellWidth,
        grid.lineHeight,
        grid.cellWidth,
        grid.lineHeight,
      ),
      constraints: BoxConstraints(maxWidth: grid.cols(64)),
      toastBuilder: (context, details) => TermToast(details: details),
      child: child,
    );
  }
}

/// Shows a toast reading [message] in [tone] under the nearest [TermToaster],
/// with an action when [actionLabel] and [onAction] are given; it goes after
/// [duration], never under 4 s, or under 10 s with an action, so it can be
/// read and reached (null: when it is dismissed). The handle dismisses it
/// early.
///
/// ```dart
/// showTermToast(context, message: 'saved', tone: TermTone.success)
/// ```
RawToastController showTermToast(
  BuildContext context, {
  required String message,
  String? title,
  TermTone tone = TermTone.neutral,
  String? actionLabel,
  VoidCallback? onAction,
  Duration? duration = const Duration(seconds: 4),
}) => RawToaster.of(context).show(
  RawToast(
    message: message,
    title: title,
    actionLabel: actionLabel,
    onAction: onAction,
    duration: switch (duration) {
      null => null,
      final d when actionLabel != null && d < _toastWithAction =>
        _toastWithAction,
      final d when d < _toastLeast => _toastLeast,
      final d => d,
    },
    data: tone,
  ),
);

// The least a toast stays: one to read, one with an action to reach.
const Duration _toastLeast = Duration(seconds: 4);
const Duration _toastWithAction = Duration(seconds: 10);

/// One toast's surface, as [TermToaster] paints it from [details].
class TermToast extends StatelessWidget {
  /// The surface of [details]' toast.
  const TermToast({super.key, required this.details, this.style});

  /// Overrides, over the theme's [TermComponentThemes.toast]: `fill` (the
  /// background), `foreground` (the title) and `edge` (the box lines).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `alignment`, `textStyle` and `shadows`.
  final TermStyle? style;

  /// What the toaster says about the toast.
  final RawToastDetails details;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final toast = details.toast;
    final layered = TermStyle.layered([style, theme.components.toast]);
    final tone = toast.data is TermTone
        ? toast.data! as TermTone
        : TermTone.neutral;
    return AnimatedBuilder(
      animation: details.animation,
      builder: (context, child) {
        // Up where it stays, fading in and out; it never travels.
        final t = details.animation.value;
        return Opacity(opacity: t.clamp(0.0, 1.0), child: child);
      },
      child: TermPane(
        title: toast.title == null ? null : Text(toast.title!),
        footer: termKeysShown(context) ? const Text('esc') : null,
        raised: true,
        focused: details.focused,
        style: layered,
        child: Row(
          children: [
            ExcludeSemantics(
              child: Text(
                tone.glyphOf(context.termGlyphs),
                style: theme.boldStyle.copyWith(color: tone.colorIn(theme)),
              ),
            ),
            SizedBox(width: grid.cellWidth),
            Expanded(child: Text(toast.message)),
            if (details.runAction != null && toast.actionLabel != null) ...[
              SizedBox(width: grid.cellWidth),
              TermButton(
                label: Text(toast.actionLabel!),
                onPressed: details.runAction,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
