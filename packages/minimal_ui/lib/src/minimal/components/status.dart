/// Status glyphs (backlog, todo, active, done, paused, cancelled), priority
/// glyphs (urgent, high, medium, low, none) and dot badges.
library;

import '../helpers/slots.dart';
import '../component_themes.dart';

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../helpers/styled.dart';
import '../helpers/tap_band.dart';
import '../localizations.dart';
import '../theme.dart';
import 'pressable.dart';
import 'tag.dart';

/// Where a piece of work stands — the six states an issue, a habit or an
/// order moves through, each with its glyph ([MinimalStatusIcon]), its
/// default [label] and the [tone] a badge prints it in.
enum MinimalTaskStatus {
  /// Not yet planned.
  backlog('Backlog', MinimalTone.neutral),

  /// Planned, not started.
  todo('Todo', MinimalTone.neutral),

  /// Being worked on.
  active('In progress', MinimalTone.warning),

  /// Finished.
  done('Done', MinimalTone.success),

  /// Started, then put aside.
  paused('Paused', MinimalTone.neutral),

  /// Dropped.
  cancelled('Cancelled', MinimalTone.neutral);

  /// A status saying [label] in [tone].
  const MinimalTaskStatus(this.label, this.tone);

  /// The state's name, as a list or a screen reader says it.
  final String label;

  /// The tone a [MinimalStatusBadge] for this state speaks in.
  final MinimalTone tone;

  /// The state's name in the app's words at [context]
  /// ([MinimalLocalizations]): [label] unless the app translates it.
  String labelIn(BuildContext context) {
    final words = MinimalLocalizations.of(context);
    return switch (this) {
      backlog => words.taskBacklog,
      todo => words.taskTodo,
      active => words.taskActive,
      done => words.taskDone,
      paused => words.taskPaused,
      cancelled => words.taskCancelled,
    };
  }
}

/// The glyph of a [MinimalTaskStatus], painted at the icon stroke so it sits in a
/// row beside Lucide glyphs: a dashed ring for backlog, a ring for todo, a
/// half-filled ring for work in progress, a filled check for done, a ring
/// with two bars for paused and a filled cross for cancelled. The check and
/// the cross are cut out of their disc, so whatever row the glyph sits on
/// (a highlighted one, a table header) shows through them.
///
/// A screen reader hears the state's name, in the app's words
/// ([MinimalTaskStatus.labelIn]); [semanticLabel] says something else. With
/// [onPressed] the glyph is the row's quick status control (tap to mark
/// done): a checkbox that announces its label and whether it is
/// [checked], and pads its hit area to the minimum tap target.
///
/// ```dart
/// MinimalStatusIcon(MinimalTaskStatus.done, onPressed: () => toggle(habit))
/// ```
class MinimalStatusIcon extends StatelessWidget {
  /// The glyph of [status].
  const MinimalStatusIcon(
    this.status, {
    super.key,
    this.size,
    this.onPressed,
    this.semanticLabel,
    this.checked,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The status it shows.
  final MinimalTaskStatus status;

  /// Its size; null takes the style's `iconSize`, else 18.
  final double? size;

  /// The glyph's style, over `components.statusIcon`: `iconColor` its colour
  /// (the status's unless given), `iconSize` its size (`minimumSize`,
  /// `maximumSize` and `fixedSize` hold its square where [size] is null),
  /// and, with
  /// [onPressed], `shape`, `borderRadius` and `corners` the pressed overlay's
  /// outline (a circle unless given) and `tapTargetSize` its press target.
  final MinimalStyle? style;

  /// Makes the glyph a control; null leaves it a mark.
  final VoidCallback? onPressed;

  /// What a screen reader announces; null takes the state's name in the
  /// app's words ([MinimalTaskStatus.labelIn]). With
  /// [onPressed] the checked state is announced after it, so a label names the
  /// row (`Meditate`), not its state.
  final String? semanticLabel;

  /// Whether the control reads as checked; null takes `status ==
  /// MinimalTaskStatus.done`. Read only with [onPressed].
  final bool? checked;

  /// The glyph's colour in [t]: done in success (a filled disc, the fill
  /// colour), work in progress in the warning's colour (a thin ring and a half
  /// disc, which need the deeper cut to stand 3:1 off the background), the
  /// waiting states in the quiet colours.
  static Color colorOf(MinimalThemeData t, MinimalTaskStatus status) =>
      switch (status) {
        MinimalTaskStatus.backlog => t.textTertiary,
        MinimalTaskStatus.todo => t.mutedForeground,
        MinimalTaskStatus.active => t.warningText,
        MinimalTaskStatus.done => t.success,
        MinimalTaskStatus.paused => t.mutedForeground,
        MinimalTaskStatus.cancelled => t.textTertiary,
      };

  /// {@macro minimal.focusNode}
  final FocusNode? focusNode;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf([style, t.components.statusIcon], const {});
    final label = semanticLabel ?? status.labelIn(context);
    // A mark beside words grows with the reader's text, as they do.
    final glyph = SizedBox.square(
      dimension: size != null
          ? MediaQuery.textScalerOf(context).scale(size!)
          : so
                .boxSize(
                  Size.square(
                    MediaQuery.textScalerOf(context)
                        .scale(so.iconSize ?? MinimalIconSize.i18),
                  ),
                )
                .shortestSide,
      child: CustomPaint(
        painter: _StatusPainter(
          status,
          color: so.iconColor ?? colorOf(t, status),
          stroke: t.iconStroke,
        ),
      ),
    );
    final tap = onPressed;
    if (tap == null) {
      return Semantics(label: label, excludeSemantics: true, child: glyph);
    }
    return MinimalPressable(
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: tap,
      // A row's leading control: its face on the start keyline.
      tapAlignment:
          MinimalTapAlignment.maybeOf(context) ??
          AlignmentDirectional.centerStart,
      shape: so.outlineOr(t, RawCorner.full, const CircleBorder()),
      style: so.press,
      semanticLabel: label,
      checked: checked ?? status == MinimalTaskStatus.done,
      child: ExcludeSemantics(child: glyph),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<MinimalTaskStatus>('status', status))
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      )
      ..add(DiagnosticsProperty<bool>('checked', checked, defaultValue: null))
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

class _StatusPainter extends CustomPainter {
  _StatusPainter(this.status, {required this.color, required this.stroke});

  final MinimalTaskStatus status;
  final Color color;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    // The ring sits in Lucide's 24-unit grid (radius 10 of 24), so it lines
    // up with a circle glyph beside it.
    final unit = size.width / 24;
    final c = size.center(Offset.zero);
    final w = stroke * unit * 1.1;
    final r = 9.5 * unit;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;
    final fill = Paint()..color = color;
    // The check and the cross clear their disc's pixels in a layer of its
    // own: a true cut-out, not a stroke in some assumed ground colour.
    final knock = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 1.05
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..blendMode = BlendMode.clear;
    final ring = Rect.fromCircle(center: c, radius: r);

    switch (status) {
      case MinimalTaskStatus.backlog:
        // Twelve dashes with even gaps round the ring.
        const dashes = 12;
        const sweep = 2 * math.pi / dashes;
        for (var i = 0; i < dashes; i++) {
          canvas.drawArc(ring, i * sweep, sweep * 0.5, false, line);
        }
      case MinimalTaskStatus.todo:
        canvas.drawCircle(c, r, line);
      case MinimalTaskStatus.active:
        canvas.drawCircle(c, r, line);
        canvas.drawArc(
          Rect.fromCircle(center: c, radius: r - w * 1.6),
          -math.pi / 2,
          math.pi,
          true,
          fill,
        );
      case MinimalTaskStatus.done:
        canvas.saveLayer(Offset.zero & size, Paint());
        canvas.drawCircle(c, r + w / 2, fill);
        canvas.drawPath(
          Path()
            ..moveTo(c.dx - 4.2 * unit, c.dy + 0.2 * unit)
            ..lineTo(c.dx - 1.2 * unit, c.dy + 3.2 * unit)
            ..lineTo(c.dx + 4.4 * unit, c.dy - 3 * unit),
          knock,
        );
        canvas.restore();
      case MinimalTaskStatus.paused:
        canvas.drawCircle(c, r, line);
        for (final dx in <double>[-2.4, 2.4]) {
          canvas.drawLine(
            c + Offset(dx * unit, -3.4 * unit),
            c + Offset(dx * unit, 3.4 * unit),
            line,
          );
        }
      case MinimalTaskStatus.cancelled:
        canvas.saveLayer(Offset.zero & size, Paint());
        canvas.drawCircle(c, r + w / 2, fill);
        const arm = 3.4;
        canvas.drawLine(
          c + const Offset(-arm, -arm) * unit,
          c + const Offset(arm, arm) * unit,
          knock,
        );
        canvas.drawLine(
          c + const Offset(arm, -arm) * unit,
          c + const Offset(-arm, arm) * unit,
          knock,
        );
        canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_StatusPainter old) =>
      old.status != status || old.color != color || old.stroke != stroke;
}

/// How pressing a piece of work is — the five priorities an issue list
/// sorts by, each with its glyph ([MinimalPriorityIcon]) and its [label].
enum MinimalPriority {
  /// Now.
  urgent('Urgent'),

  /// Soon.
  high('High'),

  /// In its turn.
  medium('Medium'),

  /// When there is time.
  low('Low'),

  /// Not set.
  none('No priority');

  /// A priority saying [label].
  const MinimalPriority(this.label);

  /// The priority's name, as a list or a screen reader says it.
  final String label;

  /// The priority's name in the app's words at [context]
  /// ([MinimalLocalizations]): [label] unless the app translates it.
  String labelIn(BuildContext context) {
    final words = MinimalLocalizations.of(context);
    return switch (this) {
      urgent => words.priorityUrgent,
      high => words.priorityHigh,
      medium => words.priorityMedium,
      low => words.priorityLow,
      none => words.priorityNone,
    };
  }
}

/// The glyph of a [MinimalPriority], painted to sit beside a
/// [MinimalStatusIcon] in a row: three rising bars filled to the level (high
/// three, medium two, low one, the rest faint), urgent as a filled square
/// in the destructive colour with an exclamation cut out of it, and no priority
/// as three faint dashes. The bars print in the secondary colour, so priority
/// reads by shape while status keeps the colour.
///
/// With [onPressed] the glyph is the row's quick priority control (it usually
/// opens a menu of priorities) and pads its hit area to the minimum tap target. A screen
/// reader hears `High priority`.
///
/// ```dart
/// MinimalPriorityIcon(MinimalPriority.high)
/// ```
class MinimalPriorityIcon extends StatelessWidget {
  /// The glyph of [priority].
  const MinimalPriorityIcon(
    this.priority, {
    super.key,
    this.size,
    this.onPressed,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The priority it shows.
  final MinimalPriority priority;

  /// Its size; null takes the style's `iconSize`, else 16.
  final double? size;

  /// The glyph's style, over `components.priorityIcon`: `iconColor` the
  /// filled bars' colour (and urgent's square; the quiet text colour and the
  /// destructive colour unless given), `iconSize` its size (`minimumSize`,
  /// `maximumSize` and `fixedSize` hold its square where [size] is null),
  /// and, with
  /// [onPressed], `shape`, `borderRadius` and `corners` the pressed overlay's
  /// outline and `tapTargetSize` its press target.
  final MinimalStyle? style;

  /// Makes the glyph a control; null leaves it a mark.
  final VoidCallback? onPressed;

  /// {@macro minimal.focusNode}
  final FocusNode? focusNode;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf([style, t.components.priorityIcon], const {});
    final label = priority == MinimalPriority.none
        ? priority.labelIn(context)
        : MinimalLocalizations.of(context)
              .priorityNamed(priority.labelIn(context));
    // One item at its box for ui_core's keyline check: "no priority" is three
    // faint dashes whose ink it cannot find.
    final glyph = SizedBox.square(
      // A mark beside words grows with the reader's text, as they do.
      dimension: size != null
          ? MediaQuery.textScalerOf(context).scale(size!)
          : so
                .boxSize(
                  Size.square(
                    MediaQuery.textScalerOf(context)
                        .scale(so.iconSize ?? MinimalIconSize.i16),
                  ),
                )
                .shortestSide,
      child: CustomPaint(
        painter: _PriorityPainter(
          priority,
          ink:
              so.iconColor ??
              (priority == MinimalPriority.urgent
                  ? t.destructive
                  : t.mutedForeground),
          faint: t.borderStrong,
        ),
      ),
    );
    final tap = onPressed;
    if (tap == null) {
      return Semantics(label: label, excludeSemantics: true, child: glyph);
    }
    return MinimalPressable(
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: tap,
      tapAlignment:
          MinimalTapAlignment.maybeOf(context) ??
          AlignmentDirectional.centerStart,
      shape: so.outlineOr(t, RawCorner.extraSmall, t.shapes.mark),
      style: so.press,
      semanticLabel: label,
      child: ExcludeSemantics(child: glyph),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<MinimalPriority>('priority', priority))
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      )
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

class _PriorityPainter extends CustomPainter {
  _PriorityPainter(this.priority, {required this.ink, required this.faint});

  final MinimalPriority priority;
  final Color ink;
  final Color faint;

  @override
  void paint(Canvas canvas, Size size) {
    // A 16-unit grid: three 3-unit bars on 2-unit gaps, rising 6, 9, 12
    // units from the baseline 14.
    final unit = size.width / 16;
    switch (priority) {
      case MinimalPriority.urgent:
        final square = RRect.fromRectAndRadius(
          Rect.fromLTWH(1.5 * unit, 1.5 * unit, 13 * unit, 13 * unit),
          Radius.circular(3 * unit),
        );
        canvas.saveLayer(Offset.zero & size, Paint());
        canvas.drawRRect(square, Paint()..color = ink);
        final knock = Paint()..blendMode = BlendMode.clear;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(7 * unit, 4 * unit, 2 * unit, 5.5 * unit),
            Radius.circular(unit),
          ),
          knock,
        );
        canvas.drawCircle(Offset(8 * unit, 11.5 * unit), 1.1 * unit, knock);
        canvas.restore();
      case MinimalPriority.none:
        final dash = Paint()..color = faint;
        for (var i = 0; i < 3; i++) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(
                (2 + i * 4.5) * unit,
                7.25 * unit,
                3 * unit,
                1.5 * unit,
              ),
              Radius.circular(0.75 * unit),
            ),
            dash,
          );
        }
      case MinimalPriority.high ||
          MinimalPriority.medium ||
          MinimalPriority.low:
        final level = switch (priority) {
          MinimalPriority.high => 3,
          MinimalPriority.medium => 2,
          _ => 1,
        };
        for (var i = 0; i < 3; i++) {
          final height = (6 + i * 3) * unit;
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(
                (2 + i * 4.5) * unit,
                14 * unit - height,
                3 * unit,
                height,
              ),
              Radius.circular(unit),
            ),
            Paint()..color = i < level ? ink : faint,
          );
        }
    }
  }

  @override
  bool shouldRepaint(_PriorityPainter old) =>
      old.priority != priority || old.ink != ink || old.faint != faint;
}

/// A small bordered status label with a leading dot — an order's `Late`,
/// `Baking`, `Ready`. The states that need attention (success, warn,
/// danger) colour their label and tint their border; the waiting ones (neutral,
/// accent) keep the text colour and let the dot alone carry the colour, so a table
/// of badges reads by exception.
///
/// ```dart
/// MinimalStatusBadge(Text('Late'), tone: MinimalTone.warning)
/// ```
class MinimalStatusBadge extends StatelessWidget {
  /// A badge saying [label] in [tone].
  const MinimalStatusBadge(
    Widget this.label, {
    super.key,
    this.tone = MinimalTone.neutral,
    this.dot = true,
    this.style,
  }) : status = null;

  /// A badge for a [MinimalTaskStatus], in its tone, saying its name in
  /// the app's words ([MinimalTaskStatus.labelIn]).
  MinimalStatusBadge.status(
    MinimalTaskStatus this.status, {
    super.key,
    this.style,
  }) : label = null,
       tone = status.tone,
       dot = true;

  /// What it says; a [MinimalStatusBadge.status] says its [status]'s name.
  final Widget? label;

  /// The status a [MinimalStatusBadge.status] stands for.
  final MinimalTaskStatus? status;

  /// Its dot's tone.
  final MinimalTone tone;

  /// Lead with the tone's dot.
  final bool dot;

  /// The badge's style, over `components.statusBadge`: `fill` its surface (none
  /// unless given), `side` (or `edge`) its border (the hairline, tinted for the
  /// tones that need attention, unless given), `shape`, `borderRadius` and
  /// `corners` its outline, `shadows` and `depth` a lift, `padding` its
  /// space, `minimumSize`, `maximumSize` and `fixedSize` its size,
  /// `foreground` and `textStyle` the label's colour and text style, and
  /// `iconColor` and `iconSize` the dot's colour and diameter. A table
  /// measures its own badges by the look's.
  final MinimalStyle? style;

  /// The badge's dot diameter.
  static const double dotSize = 6;

  /// The space between the dot and the label.
  static const double dotGap = 5;

  /// The badge's inset round its label.
  static const EdgeInsets padding = EdgeInsets.symmetric(
    horizontal: 7,
    vertical: 2,
  );

  /// The label's register: [MinimalThemeData.caption] medium, a step down to
  /// 11/16 so a badge sits inside a 36 px compact row.
  static TextStyle labelStyleOf(MinimalThemeData t) =>
      t.caption.copyWith(fontSize: 11, height: 16 / 11).medium;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf([style, t.components.statusBadge], const {});
    final colors = t.tone(tone);
    final loud = switch (tone) {
      MinimalTone.success ||
      MinimalTone.warning ||
      MinimalTone.destructive => true,
      MinimalTone.neutral || MinimalTone.primary => false,
    };
    final dotSide = so.iconSize ?? dotSize;
    return Container(
      padding: so.paddingIn(context) ?? padding,
      constraints: so.boxConstraints(),
      decoration: minimalFrame(
        so.outlineOr(t, RawCorner.extraSmall, t.shapes.mark),
        fill: so.backgroundColor,
        side:
            so.side ??
            minimalLineSide(
              so.sideColor ??
                  (loud ? colors.indicator.withValues(alpha: 0.35) : t.border),
              t.hairline,
            ),
        shadows: so.lift(t, null),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            Container(
              width: dotSide,
              height: dotSide,
              decoration: BoxDecoration(
                color: so.iconColor ?? colors.indicator,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox.square(dimension: dotGap),
          ],
          Flexible(
            child: minimalText(
              switch (status) {
                final status? => Text(status.labelIn(context)),
                null => label!,
              },
              style: so.text(
                labelStyleOf(t),
                so.foregroundColor ?? (loud ? colors.foreground : t.foreground),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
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
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(
        EnumProperty<MinimalTaskStatus>('status', status, defaultValue: null),
      )
      ..add(
        EnumProperty<MinimalTone>(
          'tone',
          tone,
          defaultValue: MinimalTone.neutral,
        ),
      )
      ..add(FlagProperty('dot', value: dot, ifFalse: 'dot: false'))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}
