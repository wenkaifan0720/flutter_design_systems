import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid.dart';
import '../primitives/box.dart';
import '../primitives/control.dart';
import '../style.dart';
import '../theme.dart';

export 'package:ui_core/ui_core.dart' show RawWorkState;

/// A small mark that says how far some work is, such as an upload: waiting,
/// going on, paused, done, failed or in need of an answer.
///
/// ```dart
/// const TermWorkMark(state: RawWorkState.working)
/// ```
class TermWorkMark extends StatelessWidget {
  /// A mark for [state].
  const TermWorkMark({
    super.key,
    required this.state,
    this.semanticLabel,
    this.style,
  });

  /// Whether the work waits, runs, needs the user, is paused, is done or has
  /// failed.
  final RawWorkState state;

  /// The name for a screen reader; null reads the [state], and an empty text
  /// makes it skip the mark.
  final String? semanticLabel;

  /// Its style, over [TermComponentThemes.workMark].
  ///
  /// Uses only `foregroundColor` and `motion`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final own = RawStyleOf([
      style,
      TermTheme.of(context).components.workMark,
    ], const {});
    final spinner = theme.spinner;
    return RawWorkMark(
      state: state,
      semanticLabel: semanticLabel,
      turnTime: spinner.interval * spinner.frames.length,
      motion:
          style?.motion ??
          TermTheme.of(context).components.workMark?.motion ??
          (rawReduceMotionOf(context)
              ? RawMotion.none
              : RawMotion.timed(
                  duration: theme.motion.screen,
                  curve: Curves.linear,
                )),
      builder: (context, details) => CustomPaint(
        size: Size(grid.cellWidth, grid.lineHeight),
        painter: _WorkMarkPainter(
          details,
          theme: theme,
          grid: grid,
          color: own.foregroundColor,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<RawWorkState>('state', state))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<TermStyle>('style', style, defaultValue: null));
  }
}

class _WorkMarkPainter extends CustomPainter {
  _WorkMarkPainter(
    this.details, {
    required this.theme,
    required this.grid,
    required this.color,
  }) : super(repaint: details.repaint);

  final RawWorkMarkDetails details;
  final TermThemeData theme;
  final TermGrid grid;

  /// The colour of the mark; null takes that of the state.
  final Color? color;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = Offset.zero & size;
    final state = details.state;
    // The cursor is on the cell until the new glyph is written.
    if (details.shareOf(state) < 1) {
      canvas.drawRect(cell, Paint()..color = theme.cursorColor);
      return;
    }
    final glyphs = theme.glyphs;
    final ink =
        color ??
        switch (state) {
          RawWorkState.waiting => theme.dim,
          RawWorkState.working || RawWorkState.needsYou => theme.accent,
          RawWorkState.paused => theme.foreground,
          RawWorkState.done => theme.success,
          RawWorkState.failed => theme.danger,
        };
    void write(String glyph, Color ink) => termPaintGlyphCell(
      canvas,
      cell,
      glyph,
      ink,
      grid,
      style: termGridStyle(theme.boldStyle, grid),
    );
    switch (state) {
      case RawWorkState.waiting:
        write(glyphs.hollow, ink);
      case RawWorkState.working:
        final frames = theme.spinner.frames;
        final frame = (details.turn * frames.length).floor() % frames.length;
        write(frames[frame], ink);
      case RawWorkState.paused:
        final stroke = termStrokeWidth(theme, grid) * 2;
        for (final x in const [0.3, 0.7]) {
          canvas.drawRect(
            Rect.fromCenter(
              center: Offset(size.width * x, size.height / 2),
              width: stroke,
              height: grid.fontSize * 0.7,
            ),
            Paint()..color = ink,
          );
        }
      case RawWorkState.done:
        write(glyphs.check, ink);
      case RawWorkState.failed:
        write(glyphs.cross, ink);
      case RawWorkState.needsYou:
        canvas.drawRect(cell, Paint()..color = ink);
        write(
          details.questionMark,
          color == null ? theme.onAccent : theme.background,
        );
    }
  }

  @override
  bool shouldRepaint(_WorkMarkPainter old) => true;
}
