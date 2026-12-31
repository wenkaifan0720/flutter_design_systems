/// Icons for a status and a priority, and a status label.
library;

import '../helpers/slots.dart';
import '../component_themes.dart';

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../helpers/styled.dart';
import '../helpers/tap_band.dart';
import '../helpers/timed.dart';
import '../localizations.dart';
import '../theme.dart';
import 'pressable.dart';
import 'tag.dart';

/// How far a task is, with its name and its colour. A [MinimalStatusIcon] or a
/// [MinimalStatusBadge.status] shows it.
enum MinimalTaskStatus {
  /// Not planned yet.
  backlog('Backlog', MinimalTone.neutral),

  /// Planned, but not started.
  todo('Todo', MinimalTone.neutral),

  /// Being worked on.
  active('In progress', MinimalTone.warning),

  /// Finished.
  done('Done', MinimalTone.success),

  /// Started, then stopped for a while.
  paused('Paused', MinimalTone.neutral),

  /// Given up.
  cancelled('Cancelled', MinimalTone.neutral);

  /// A status called [label], in the colour of [tone].
  const MinimalTaskStatus(this.label, this.tone);

  /// The name in English.
  final String label;

  /// What it means, which gives a [MinimalStatusBadge] its colour.
  final MinimalTone tone;

  /// The name in the app's language.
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

/// The icon of a task's status. With [onPressed] it is a checkbox, to finish
/// the task from its row.
///
/// [MinimalStatusIcon.work] is for work that runs by itself, such as an upload.
///
/// ```dart
/// MinimalStatusIcon(MinimalTaskStatus.done, onPressed: () => toggle(habit))
/// ```
class MinimalStatusIcon extends StatelessWidget {
  /// The icon of [status].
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
  }) : work = null;

  /// The icon of work that runs by itself: it waits, runs, is paused, done or
  /// failed, or needs the reader.
  ///
  /// Give it an empty [semanticLabel] when a text beside it says the same.
  ///
  /// ```dart
  /// const MinimalStatusIcon.work(RawWorkState.working)
  /// ```
  const MinimalStatusIcon.work(
    RawWorkState this.work, {
    super.key,
    this.size,
    this.semanticLabel,
    this.style,
  }) : status = work == RawWorkState.done
           ? MinimalTaskStatus.done
           : work == RawWorkState.failed
           ? MinimalTaskStatus.cancelled
           : work == RawWorkState.paused
           ? MinimalTaskStatus.paused
           : work == RawWorkState.waiting
           ? MinimalTaskStatus.todo
           : MinimalTaskStatus.active,
       onPressed = null,
       checked = null,
       focusNode = null,
       autofocus = false;

  /// The status it shows; with [work], the one closest to it.
  final MinimalTaskStatus status;

  /// How far the work is; null for the icon of a [status].
  final RawWorkState? work;

  /// Its width and height, which grow with the reader's text size; null uses
  /// the style's, or 18.
  final double? size;

  /// Its style, over [MinimalComponentThemes.statusIcon]. The shape is the one
  /// a press fills.
  ///
  /// Uses only `iconColor`, `iconSize`, `shape`, `borderRadius`, `corners`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `overlayColor`, `tapTargetSize`
  /// and, with [work], `motion`.
  final MinimalStyle? style;

  /// Called when pressed; null for an icon that can't be pressed.
  final VoidCallback? onPressed;

  /// The name for a screen reader; null says the status. With [onPressed], give
  /// the name of the task: whether it is checked is said after it.
  final String? semanticLabel;

  /// Whether it is checked, with [onPressed]. When null,
  /// [MinimalTaskStatus.done] is checked.
  final bool? checked;

  /// The colour of [status] in the theme [t].
  static Color colorOf(MinimalThemeData t, MinimalTaskStatus status) =>
      switch (status) {
        MinimalTaskStatus.backlog => t.textTertiary,
        MinimalTaskStatus.todo => t.mutedForeground,
        MinimalTaskStatus.active => t.warningText,
        MinimalTaskStatus.done => t.success,
        MinimalTaskStatus.paused => t.mutedForeground,
        MinimalTaskStatus.cancelled => t.textTertiary,
      };

  /// The colour of [work] in the theme [t].
  static Color colorOfWork(MinimalThemeData t, RawWorkState work) =>
      switch (work) {
        RawWorkState.waiting || RawWorkState.paused => t.mutedForeground,
        RawWorkState.working => t.warningText,
        RawWorkState.needsYou => t.primary,
        RawWorkState.done => t.success,
        RawWorkState.failed => t.destructive,
      };

  /// {@macro minimal.focusNode}
  final FocusNode? focusNode;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf([style, t.components.statusIcon], const {});
    // A mark beside words grows with the reader's text, as they do.
    final side = size != null
        ? MediaQuery.textScalerOf(context).scale(size!)
        : so
              .boxSize(
                Size.square(
                  MediaQuery.textScalerOf(context)
                      .scale(so.iconSize ?? MinimalIconSize.i18),
                ),
              )
              .shortestSide;
    if (work case final work?) {
      return RawWorkMark(
        state: work,
        semanticLabel: semanticLabel,
        motion:
            style?.motion ??
            t.components.statusIcon?.motion ??
            minimalTimed(t, t.motion.slow),
        turnTime: const Duration(milliseconds: 1600),
        builder: (context, details) => CustomPaint(
          size: Size.square(side),
          painter: _WorkPainter(
            details,
            colorOf: (state) => so.iconColor ?? colorOfWork(t, state),
            stroke: t.iconStroke,
            sign: t.body.semibold,
          ),
        ),
      );
    }
    final label = semanticLabel ?? status.labelIn(context);
    final glyph = SizedBox.square(
      dimension: side,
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
      ..add(EnumProperty<RawWorkState>('work', work, defaultValue: null))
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

/// Draws the icon of work, and the change from one to the next.
class _WorkPainter extends CustomPainter {
  _WorkPainter(
    this.details, {
    required this.colorOf,
    required this.stroke,
    required this.sign,
  }) : super(repaint: details.repaint);

  final RawWorkMarkDetails details;
  final Color Function(RawWorkState state) colorOf;
  final double stroke;

  /// The text style of the question mark.
  final TextStyle sign;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / 24;
    final c = size.center(Offset.zero);
    final w = stroke * unit * 1.1;
    final r = 9.5 * unit;
    double share(RawWorkState state) => details.shareOf(state).clamp(0.0, 1.0);
    Paint line(Color color) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round
      ..color = color;

    // The ring of the three states without a full disc.
    var ringed = 0.0;
    Color? color;
    for (final state in const [
      RawWorkState.waiting,
      RawWorkState.working,
      RawWorkState.paused,
    ]) {
      final there = share(state);
      if (there == 0) continue;
      ringed += there;
      final own = colorOf(state);
      color = color == null ? own : Color.lerp(color, own, there / ringed);
    }
    if (color != null) {
      canvas.drawCircle(
        c,
        r,
        line(color.withValues(alpha: color.a * math.min(1, ringed))),
      );
    }

    final working = share(RawWorkState.working);
    if (working > 0) {
      final own = colorOf(RawWorkState.working);
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r - w * 1.6),
        (details.turn * 2 - 0.5) * math.pi,
        math.pi,
        true,
        Paint()..color = own.withValues(alpha: own.a * working),
      );
    }
    final paused = share(RawWorkState.paused);
    if (paused > 0) {
      final own = colorOf(RawWorkState.paused);
      final bar = line(own.withValues(alpha: own.a * paused));
      for (final dx in const [-2.8, 2.8]) {
        canvas.drawLine(
          c + Offset(dx, -4) * unit,
          c + Offset(dx, 4) * unit,
          bar,
        );
      }
    }

    for (final state in const [
      RawWorkState.needsYou,
      RawWorkState.done,
      RawWorkState.failed,
    ]) {
      final there = share(state);
      if (there == 0) continue;
      canvas.saveLayer(
        Offset.zero & size,
        Paint()..color = Color.fromRGBO(0, 0, 0, there),
      );
      canvas.drawCircle(c, r + w / 2, Paint()..color = colorOf(state));
      final cut = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 1.05
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..blendMode = BlendMode.clear;
      switch (state) {
        case RawWorkState.done:
          canvas.drawPath(_check(c, unit), cut);
        case RawWorkState.failed:
          canvas.drawPath(_cross(c, unit), cut);
        default:
          final mark = TextPainter(
            text: TextSpan(
              text: details.questionMark,
              style: TextStyle(
                fontFamily: sign.fontFamily,
                fontFamilyFallback: sign.fontFamilyFallback,
                fontWeight: sign.fontWeight,
                fontSize: 15 * unit,
                height: 1,
                leadingDistribution: TextLeadingDistribution.even,
                foreground: Paint()..blendMode = BlendMode.dstOut,
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout();
          mark.paint(canvas, c - mark.size.center(Offset.zero));
          mark.dispose();
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_WorkPainter old) => true;
}

/// The check mark and the cross, around [c].
Path _check(Offset c, double unit) => Path()
  ..moveTo(c.dx - 4.2 * unit, c.dy + 0.2 * unit)
  ..lineTo(c.dx - 1.2 * unit, c.dy + 3.2 * unit)
  ..lineTo(c.dx + 4.4 * unit, c.dy - 3 * unit);

Path _cross(Offset c, double unit) => Path()
  ..moveTo(c.dx - 3.4 * unit, c.dy - 3.4 * unit)
  ..lineTo(c.dx + 3.4 * unit, c.dy + 3.4 * unit)
  ..moveTo(c.dx + 3.4 * unit, c.dy - 3.4 * unit)
  ..lineTo(c.dx - 3.4 * unit, c.dy + 3.4 * unit);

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
        canvas.drawPath(_check(c, unit), knock);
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
        canvas.drawPath(_cross(c, unit), knock);
        canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_StatusPainter old) =>
      old.status != status || old.color != color || old.stroke != stroke;
}

/// How urgent a task is, with its name. A [MinimalPriorityIcon] shows it.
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

  /// A priority called [label].
  const MinimalPriority(this.label);

  /// The name in English.
  final String label;

  /// The name in the app's language.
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

/// The icon of a task's priority. With [onPressed] it is a button, usually for
/// a menu of priorities.
///
/// ```dart
/// MinimalPriorityIcon(MinimalPriority.high)
/// ```
class MinimalPriorityIcon extends StatelessWidget {
  /// The icon of [priority].
  const MinimalPriorityIcon(
    this.priority, {
    super.key,
    this.size,
    this.onPressed,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The priority.
  final MinimalPriority priority;

  /// Its width and height, which grow with the reader's text size; null uses
  /// the style's, or 16.
  final double? size;

  /// Its style, over [MinimalComponentThemes.priorityIcon]. The shape is the
  /// one a press fills.
  ///
  /// Uses only `iconColor`, `iconSize`, `shape`, `borderRadius`, `corners`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `overlayColor` and
  /// `tapTargetSize`.
  final MinimalStyle? style;

  /// Called when pressed; null for an icon that can't be pressed.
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

/// A small label with a dot, for a status such as "Late" or "Ready".
///
/// ```dart
/// MinimalStatusBadge(Text('Late'), tone: MinimalTone.warning)
/// ```
class MinimalStatusBadge extends StatelessWidget {
  /// A badge labelled [label].
  const MinimalStatusBadge(
    Widget this.label, {
    super.key,
    this.tone = MinimalTone.neutral,
    this.dot = true,
    this.style,
  }) : status = null;

  /// A badge with the name and the colour of [status].
  MinimalStatusBadge.status(
    MinimalTaskStatus this.status, {
    super.key,
    this.style,
  }) : label = null,
       tone = status.tone,
       dot = true;

  /// The label; null with [MinimalStatusBadge.status].
  final Widget? label;

  /// The status of a [MinimalStatusBadge.status].
  final MinimalTaskStatus? status;

  /// What it means, which gives it its colour.
  final MinimalTone tone;

  /// Whether it has a dot.
  final bool dot;

  /// Its style, over [MinimalComponentThemes.statusBadge]. `iconColor` and
  /// `iconSize` are the dot's.
  ///
  /// Doesn't use `overlayColor` and `tapTargetSize`. Also uses `iconColor`.
  final MinimalStyle? style;

  /// The width and height of the dot.
  static const double dotSize = 6;

  /// The gap between the dot and the label.
  static const double dotGap = 5;

  /// The padding when the style gives none.
  static const EdgeInsets padding = EdgeInsets.symmetric(
    horizontal: 7,
    vertical: 2,
  );

  /// The text style of the label in the theme [t].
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
