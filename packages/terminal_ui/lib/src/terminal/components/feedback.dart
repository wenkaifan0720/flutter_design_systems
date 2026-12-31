/// Spinners, progress bars, the cursor and toasts.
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

/// What a message or a mark means. Each has its own colour and character.
enum TermTone {
  /// Nothing special, `·`.
  neutral,

  /// Information, `i`.
  info,

  /// Success, `✓`.
  success,

  /// A warning, `!`.
  warning,

  /// An error, `✗`.
  error;

  /// Its character in [glyphs].
  String glyphOf(TermGlyphs glyphs) => switch (this) {
    neutral => glyphs.dot,
    info => glyphs.info,
    success => glyphs.check,
    warning => glyphs.warning,
    error => glyphs.cross,
  };

  /// Its colour in [theme].
  Color colorIn(TermThemeData theme) => switch (this) {
    neutral => theme.dim,
    info => theme.info,
    success => theme.success,
    warning => theme.warning,
    error => theme.danger,
  };
}

/// A small animation for something that is loading, one character wide.
///
/// ```dart
/// const TermSpinner()
/// ```
class TermSpinner extends StatelessWidget {
  /// A spinner.
  const TermSpinner({super.key, this.color, this.semanticLabel, this.style});

  /// Its style, over [TermComponentThemes.spinner].
  ///
  /// Uses only `foregroundColor`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `alignment`.
  final TermStyle? style;

  /// Its colour; null takes the accent colour.
  final Color? color;

  /// The name for a screen reader; null says "loading" in the app's language.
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
                style: _signs(context, theme, null),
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

/// A bar that shows how far something is, with a percentage after it.
///
/// ```dart
/// const TermProgressBar(value: 0.42, cols: 20)
/// ```
class TermProgressBar extends StatelessWidget {
  /// A bar filled to [value].
  const TermProgressBar({
    super.key,
    required this.value,
    this.cols = 20,
    this.showPercent = true,
    this.color,
    this.semanticLabel,
    this.style,
  });

  /// Its style, over [TermComponentThemes.progress]. `backgroundColor` is what
  /// is done, `sideColor` the dots of the rest.
  ///
  /// Uses only `backgroundColor`, `sideColor`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment` and `textStyle`.
  final TermStyle? style;

  /// How far it is, from 0 to 1; null when that isn't known.
  final double? value;

  /// The width of the bar in cells, if there is room.
  final int cols;

  /// Whether the percentage is shown.
  final bool showPercent;

  /// The colour of the bar; null takes the accent colour.
  final Color? color;

  /// What is going on, as the name for a screen reader.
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
    final percent = v == null
        ? null
        : RawWidgetsLocalizations.of(context)
              .formatPercent(v.clamp(0, 1).toDouble());
    return termSized(
      own,
      RawProgressSemantics(
        semanticLabel: semanticLabel,
        value: v,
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
                        style: _signs(context, theme, own.textStyle),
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

// The text signs are painted in: a line of the grid, which grows with the
// reader's text; a size the app gives grows as much.
TextStyle _signs(BuildContext context, TermThemeData theme, TextStyle? own) {
  final size = own?.fontSize;
  final style = termGridStyle(theme.textStyle, context.termGrid).merge(own);
  return size == null
      ? style
      : style.copyWith(fontSize: MediaQuery.textScalerOf(context).scale(size));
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

/// A blinking cursor, as after a prompt. It is only a picture; text fields have
/// their own.
///
/// ```dart
/// const TermCaret()
/// ```
class TermCaret extends StatelessWidget {
  /// A cursor.
  const TermCaret({super.key, this.color, this.style});

  /// Its colour; null takes [TermThemeData.cursorColor].
  final Color? color;

  /// Its style, over [TermComponentThemes.caret].
  ///
  /// Doesn't use `foregroundColor`, `sideColor`, `padding`, `alignment`,
  /// `textStyle` and `mouseCursor`.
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

/// What toasts are shown in. [TermApp] and [TermHost] have one already.
///
/// ```dart
/// showTermToast(
///   context,
///   message: 'deployed atlas-api to staging',
///   tone: TermTone.success,
/// );
/// ```
class TermToaster extends StatelessWidget {
  /// Shows toasts over [child].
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

/// Shows a toast with [message], and a button if [actionLabel] and [onAction]
/// are given.
///
/// It closes after [duration], but never before 4 seconds, or 10 seconds with a
/// button; null keeps it open. The result can close it earlier.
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

/// A toast, as a [TermToaster] draws it. To show one, use [showTermToast].
class TermToast extends StatelessWidget {
  /// The toast of [details].
  const TermToast({super.key, required this.details, this.style});

  /// Its style, over [TermComponentThemes.toast]. `sideColor` is the colour of
  /// the frame.
  ///
  /// Doesn't use `mouseCursor`. Also uses `shadows`.
  final TermStyle? style;

  /// What the [TermToaster] knows about it.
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
