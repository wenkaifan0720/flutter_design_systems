import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/outline.dart';
import '../face/surface.dart';
import '../icons/icons.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart' show OneTurning;
import 'common.dart';
import 'whole_words.dart';
import 'work_mark.dart';

export 'package:ui_core/ui_core.dart'
    show RawConfirmCallback, RawConfirmErrorCallback;

// A slide's height, the room left round its disc at rest, and the least width
// of a button that is held.
const double _track = 56, _rim = 4, _holdWidth = 164;

/// A knob to slide to the end, for a step that must not happen by accident,
/// such as paying. With a keyboard, the arrow keys and End move it and Enter
/// confirms.
///
/// If [onConfirm] returns a Future, it shows that it is working, and then that
/// it is done or has failed. Give it a new key to start again.
///
/// ```dart
/// OneSlideToConfirm(
///   label: r'Slide to pay $48.00',
///   doneLabel: 'Paid',
///   onConfirm: () async {},
/// )
/// ```
///
/// {@category Actions}
class OneSlideToConfirm extends StatelessWidget {
  /// A slider called [label] that calls [onConfirm] at its end.
  const OneSlideToConfirm({
    super.key,
    required this.label,
    required this.onConfirm,
    this.workingLabel,
    this.doneLabel,
    this.icon,
    this.isDestructiveAction = false,
    this.onError,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The label, for what sliding does.
  final String label;

  /// Called at the end; null disables it. While its Future is running, it can't
  /// be used again.
  final RawConfirmCallback? onConfirm;

  /// The label while [onConfirm] is running; null is "Working".
  final String? workingLabel;

  /// The label when it is done; null is "Done".
  final String? doneLabel;

  /// The icon on the knob; null shows an arrow.
  final Widget? icon;

  /// Whether it deletes something: it is red.
  final bool isDestructiveAction;

  /// Called with the error if [onConfirm] fails; null reports it to Flutter.
  final RawConfirmErrorCallback? onError;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [OneThemeData.confirmStyle]: the track
  /// ([OneStyle.backgroundColor]), the icon on the knob ([OneStyle.iconColor])
  /// and its size, the text and the corners.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final height = _track + MediaQuery.textScalerOf(context).scale(22) - 22;
    return RawSlideToConfirm(
      label: label,
      workingLabel: workingLabel,
      doneLabel: doneLabel,
      onConfirm: onConfirm,
      onError: onError,
      focusNode: focusNode,
      autofocus: autofocus,
      thumbExtent: height,
      builder: (context, details) => _draw(context, details, height),
    );
  }

  Widget _draw(BuildContext context, RawConfirmDetails details, double height) {
    final failed = details.state == RawWorkState.failed;
    final settled = _isSettled(details);
    final part = OnePart(
      context,
      [style, OneTheme.of(context).confirmStyle],
      {...details.states, if (failed) WidgetState.error},
    );
    final c = part.colors;
    final words = _wordsOf(part, failed: failed);
    final armed = details.isArmed;
    final way = settled ? 1.0 : details.progress;
    final atEnd = settled || armed && way > 0.5;
    final disc = isDestructiveAction ? c.danger : part.accent;
    final given = part.look.borderRadius?.resolve(part.direction).topLeft.x;
    final round = given ?? (part.feel.corners == 0 ? 0.0 : height);
    return LayoutBuilder(
      builder: (context, box) {
        final at = (box.maxWidth - height) * way;
        // In the middle, clear of the disc and of the ring; words longer than
        // that take the ring's room, and the disc goes over it.
        final clear = height + 4;
        final start = clear + (armed && !atEnd ? at : 0);
        final width =
            _width(context, details.label, words) +
            (failed ? _signRoom(context) : 0);
        final long = width > box.maxWidth - 2 * start;
        return part.surface(
          OneFace(fill: part.ground.fillColor(c), radius: round),
          washes: false,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // What the disc has come over.
                PositionedDirectional(
                  start: 0,
                  top: 0,
                  bottom: 0,
                  width: height + at,
                  child: OneSprung(
                    value: way > 0 || part.isPressed ? 1 : 0,
                    motion: OneMotion.color,
                    effects: true,
                    builder: (context, shown, _) => OneSurface(
                      feel: part.feel,
                      face: OneFace(
                        fill: disc.withValues(
                          alpha:
                              (c.isDark ? 0.34 : 0.2) * shown.clamp(0.0, 1.0),
                        ),
                        radius: round,
                      ),
                    ),
                  ),
                ),
                if (!settled && !(long && !armed))
                  PositionedDirectional(
                    end: 0,
                    width: height,
                    height: height,
                    child: _goal(part, armed: armed, disc: disc, round: round),
                  ),
                IgnorePointer(
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: !long
                          ? clear
                          : atEnd
                          ? 20
                          : start,
                      end: long && !atEnd && !armed ? 20 : clear,
                      top: 8,
                      bottom: 8,
                    ),
                    child: Opacity(
                      opacity: settled || armed ? 1 : 1 - 0.7 * way,
                      child: _Words(
                        details.label,
                        style: words,
                        sign: failed ? const OneIcon(OneIcons.error) : null,
                      ),
                    ),
                  ),
                ),
                PositionedDirectional(
                  start: at,
                  child: _disc(
                    context,
                    part,
                    details,
                    height: height,
                    round: round,
                    fill: disc,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // The ring at the end, into which the disc goes; a disc itself once a press on
  // it confirms.
  Widget _goal(
    OnePart part, {
    required bool armed,
    required Color disc,
    required double round,
  }) {
    final c = part.colors;
    return Padding(
      padding: const EdgeInsets.all(_rim),
      child: OneSurface(
        feel: part.feel,
        face: OneFace(
          fill: armed ? disc : disc.withValues(alpha: 0),
          radius: math.max(0, round - _rim),
          edge: armed ? disc : c.off.withValues(alpha: 0.6),
          edgeWidth: 1.2,
        ),
        child: Center(
          child: armed
              ? OneIcon(
                  OneIcons.check,
                  size: part.look.iconSize ?? 24,
                  weight: 2.2,
                  color: _onDisc(part),
                )
              : null,
        ),
      ),
    );
  }

  Color _onDisc(OnePart part) =>
      part.look.iconColor ??
      (isDestructiveAction ? part.colors.onAccent : part.onAccent);

  Widget _disc(
    BuildContext context,
    OnePart part,
    RawConfirmDetails details, {
    required double height,
    required double round,
    required Color fill,
  }) {
    final c = part.colors;
    final ink = _onDisc(part);
    final size = part.look.iconSize ?? 24;
    return SizedBox.square(
      dimension: height,
      child: Padding(
        padding: const EdgeInsets.all(_rim),
        child: OneSurface(
          states: details.states,
          feel: part.feel,
          face: OneFace(
            fill: part.isDisabled ? c.fade(fill) : fill,
            radius: math.max(0, round - _rim),
          ),
          child: Center(
            child: AnimatedSwitcher(
              duration: RawMotion.durationOf(
                const RawMotion.timed(duration: Duration(milliseconds: 160)),
                mode: RawMotionScope.of(context),
              ),
              child: KeyedSubtree(
                key: ValueKey(
                  _isSettled(details) ? details.state : RawWorkState.waiting,
                ),
                child: switch (details.state) {
                  RawWorkState.working => OneTurning(
                    color: ink,
                    size: size - 2,
                  ),
                  RawWorkState.done => OneIcon(
                    OneIcons.check,
                    size: size,
                    weight: 2.2,
                    color: ink,
                  ),
                  _ => IconTheme.merge(
                    data: IconThemeData(color: ink, size: size),
                    child: icon ?? const OneIcon(OneIcons.forward, weight: 2),
                  ),
                },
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
      ..add(StringProperty('label', label))
      ..add(ObjectFlagProperty<RawConfirmCallback>.has('onConfirm', onConfirm))
      ..add(StringProperty('workingLabel', workingLabel, defaultValue: null))
      ..add(StringProperty('doneLabel', doneLabel, defaultValue: null))
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      )
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

bool _isSettled(RawConfirmDetails details) =>
    details.state == RawWorkState.working || details.state == RawWorkState.done;

/// A button to hold, for a step that must not happen by accident, such as
/// deleting. Enter and Space can be held too.
///
/// If [onConfirm] returns a Future, it shows that it is working, and then that
/// it is done or has failed. Give it a new key to start again.
///
/// ```dart
/// OneHoldToConfirm(
///   label: 'Hold to delete',
///   isDestructiveAction: true,
///   onConfirm: () async {},
/// )
/// ```
///
/// {@category Actions}
class OneHoldToConfirm extends StatelessWidget {
  /// A button called [label] that calls [onConfirm] when it was held long
  /// enough.
  const OneHoldToConfirm({
    super.key,
    required this.label,
    required this.onConfirm,
    this.duration = const Duration(milliseconds: 1100),
    this.workingLabel,
    this.doneLabel,
    this.icon,
    this.isDestructiveAction = false,
    this.onError,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The label, for what holding does.
  final String label;

  /// Called after [duration]; null disables it. While its Future is running, it
  /// can't be used again.
  final RawConfirmCallback? onConfirm;

  /// How long it must be held.
  final Duration duration;

  /// The label while [onConfirm] is running; null is "Working".
  final String? workingLabel;

  /// The label when it is done; null is "Done".
  final String? doneLabel;

  /// The icon before the label.
  final Widget? icon;

  /// Whether it deletes something: it is red.
  final bool isDestructiveAction;

  /// Called with the error if [onConfirm] fails; null reports it to Flutter.
  final RawConfirmErrorCallback? onError;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [OneThemeData.confirmStyle]: the background, the outline,
  /// the text, the icon, the corners, the space inside and the smallest size.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) => RawHoldToConfirm(
    label: label,
    workingLabel: workingLabel,
    doneLabel: doneLabel,
    duration: duration,
    onConfirm: onConfirm,
    onError: onError,
    focusNode: focusNode,
    autofocus: autofocus,
    builder: (context, details) => OnePressable(child: _draw(context, details)),
  );

  Widget _draw(BuildContext context, RawConfirmDetails details) {
    final state = details.state;
    final failed = state == RawWorkState.failed;
    final part = OnePart(
      context,
      [style, OneTheme.of(context).confirmStyle],
      {...details.states, if (failed) WidgetState.error},
    );
    final c = part.colors;
    final words = _wordsOf(part, failed: failed, danger: isDestructiveAction);
    final sign = switch (state) {
      RawWorkState.waiting => icon,
      _ => OneWorkMark(
        state: state,
        size: 18,
        semanticLabel: '',
        style: isDestructiveAction
            ? OneStyle(backgroundColor: WidgetStatePropertyAll(c.danger))
            : null,
      ),
    };
    final least = part.look.minimumSize;
    final face = OneFace(fill: part.ground.fillColor(c), radius: 100);
    final drawn = part.face(face);
    Widget content(TextStyle words, Widget? sign, Color? icon) =>
        ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: least?.width ?? _holdWidth,
            minHeight: least?.height ?? part.height(50),
          ),
          child: Padding(
            padding: part.padding(
              const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              // As wide as the words at rest, so that a word of help in their
              // place moves nothing beside the button.
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Visibility.maintain(
                    visible: false,
                    child: _Words(
                      label,
                      style: words,
                      sign: this.icon == null
                          ? null
                          : const SizedBox(width: 18),
                    ),
                  ),
                  _Words(details.label, style: words, sign: sign, icon: icon),
                ],
              ),
            ),
          ),
        );
    final fill = isDestructiveAction ? c.danger : part.accent;
    final onFill = isDestructiveAction ? c.onAccent : part.onAccent;
    return part.surface(
      face,
      child: Stack(
        children: [
          content(words, sign, part.look.iconColor),
          // Where the hold has come over it, it is a main button.
          if (details.progress > 0)
            Positioned.fill(
              child: ClipRect(
                clipper: _HeldPart(details.progress, part.direction),
                child: OneSprung(
                  value: state == RawWorkState.waiting ? 1 : 0,
                  motion: OneMotion.color,
                  effects: true,
                  builder: (context, held, child) =>
                      Opacity(opacity: held.clamp(0, 1), child: child),
                  child: CustomPaint(
                    painter: _FillPainter(fill, drawn.radius, drawn.smooth),
                    child: content(
                      words.copyWith(color: onFill),
                      state == RawWorkState.waiting
                          ? icon
                          : const SizedBox(width: 18),
                      onFill,
                    ),
                  ),
                ),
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
      ..add(StringProperty('label', label))
      ..add(ObjectFlagProperty<RawConfirmCallback>.has('onConfirm', onConfirm))
      ..add(
        DiagnosticsProperty<Duration>(
          'duration',
          duration,
          defaultValue: const Duration(milliseconds: 1100),
        ),
      )
      ..add(StringProperty('workingLabel', workingLabel, defaultValue: null))
      ..add(StringProperty('doneLabel', doneLabel, defaultValue: null))
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      )
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

// The part of a button the hold has come over, with a straight end, as a wide
// slider's.
class _HeldPart extends CustomClipper<Rect> {
  const _HeldPart(this.share, this.direction);

  final double share;
  final TextDirection direction;

  @override
  Rect getClip(Size size) {
    final width = size.width * share.clamp(0.0, 1.0);
    return Rect.fromLTWH(
      direction == TextDirection.ltr ? 0 : size.width - width,
      0,
      width,
      size.height,
    );
  }

  @override
  bool shouldReclip(_HeldPart old) =>
      share != old.share || direction != old.direction;
}

// A button's outline in one colour.
class _FillPainter extends CustomPainter {
  const _FillPainter(this.color, this.radius, this.smooth);

  final Color color;
  final double radius, smooth;

  @override
  void paint(Canvas canvas, Size size) => OneOutline(
    Offset.zero & size,
    radius,
    smooth: smooth,
  ).draw(canvas, Paint()..color = color);

  @override
  bool shouldRepaint(_FillPainter old) =>
      color != old.color || radius != old.radius || smooth != old.smooth;
}

TextStyle _wordsOf(OnePart part, {required bool failed, bool danger = false}) =>
    part.text(
      part.theme.textTheme.label,
      part.isDisabled
          ? part.colors.inkOff
          : failed
          ? part.colors.danger
          : part.ink(danger ? part.colors.danger : part.colors.ink),
    );

// What the sign of a failed step takes beside the words.
double _signRoom(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(18) + 8;

double _width(BuildContext context, String text, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

// The words after their sign, on as many lines as large text takes.
class _Words extends StatelessWidget {
  const _Words(this.text, {required this.style, this.sign, this.icon});

  final String text;
  final TextStyle style;
  final Widget? sign;
  final Color? icon;

  @override
  Widget build(BuildContext context) {
    final words = OneWholeWords(
      child: Text(
        text,
        textAlign: TextAlign.center,
        textWidthBasis: TextWidthBasis.longestLine,
        style: style,
      ),
    );
    return ExcludeSemantics(
      child: switch (sign) {
        null => words,
        final sign => IconTheme.merge(
          data: IconThemeData(color: icon ?? style.color, size: 18),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              sign,
              const SizedBox(width: 8),
              Flexible(child: words),
            ],
          ),
        ),
      },
    );
  }
}
