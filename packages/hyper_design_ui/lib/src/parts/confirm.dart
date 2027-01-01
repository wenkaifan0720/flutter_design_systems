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
import 'common.dart';
import 'whole_words.dart';
import 'work_mark.dart';

export 'package:ui_core/ui_core.dart'
    show RawConfirmCallback, RawConfirmErrorCallback;

// A slide's height, the room left round its knob at rest, and the least width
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
/// HyperSlideToConfirm(
///   label: r'Slide to pay $48.00',
///   doneLabel: 'Paid',
///   onConfirm: () async {},
/// )
/// ```
///
/// {@category Actions}
class HyperSlideToConfirm extends StatelessWidget {
  /// A slider called [label] that calls [onConfirm] at its end.
  const HyperSlideToConfirm({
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

  /// The icon at the end, to which the knob is moved; null shows a check mark.
  final Widget? icon;

  /// Whether it deletes something: its icons are red.
  final bool isDestructiveAction;

  /// Called with the error if [onConfirm] fails; null reports it to Flutter.
  final RawConfirmErrorCallback? onError;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [HyperThemeData.confirmStyle]: the track
  /// ([HyperStyle.backgroundColor]), the arrows on the knob
  /// ([HyperStyle.iconColor]), the size of the icons, the text and the corners.
  final HyperStyle? style;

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
    final settled =
        details.state == RawWorkState.working ||
        details.state == RawWorkState.done;
    final part = HyperPart(
      context,
      [style, HyperTheme.of(context).confirmStyle],
      {...details.states, if (failed) WidgetState.error},
    );
    final c = part.colors;
    final words = _wordsOf(part, failed: failed);
    final armed = details.isArmed;
    final way = details.progress.clamp(0.0, 1.0);
    final atEnd = settled || armed && way > 0.5;
    final round = part.look.borderRadius?.resolve(part.direction).topLeft.x;
    return LayoutBuilder(
      builder: (context, box) {
        final at = (box.maxWidth - height) * details.progress;
        // In the middle, clear of the knob and of the sign; words longer than
        // that take the sign's room, and the knob goes over it as well.
        final clear = height + 4;
        final start = clear + (armed && !atEnd ? at : 0);
        final width =
            _width(context, details.label, words) +
            (failed ? _signRoom(context) : 0);
        final long = width > box.maxWidth - 2 * start;
        final dots = !long && (box.maxWidth - width) / 2 > height + 50;
        return part.surface(
          HyperFace(
            fill: part.ground.buttonColor(c),
            radius: round ?? 100,
            edge: c.isDark ? c.wash.withValues(alpha: 0.12) : null,
            edgeWidth: c.isDark ? 0.8 : 0,
          ),
          washes: false,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (!settled && !(long && !armed))
                  PositionedDirectional(
                    end: 0,
                    width: height,
                    height: height,
                    child: _goal(part, armed: armed, way: way, round: round),
                  ),
                // What is said steps back as the knob comes to the end.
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
                      opacity: settled || armed ? 1 : 1 - 0.75 * way,
                      child: _Words(
                        details.label,
                        style: words,
                        sign: failed ? const HyperIcon(HyperIcons.error) : null,
                      ),
                    ),
                  ),
                ),
                PositionedDirectional(
                  start: at,
                  child: _knob(
                    context,
                    part,
                    details,
                    height: height,
                    round: round,
                    dots: dots && !armed,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // The sign the knob is slid to; a white disc while a press on it confirms.
  Widget _goal(
    HyperPart part, {
    required bool armed,
    required double way,
    required double? round,
  }) {
    final c = part.colors;
    final red = isDestructiveAction ? c.danger : null;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(_rim),
        child: HyperSurface(
          feel: part.feel,
          face: HyperFace(
            fill: c.knob,
            radius: _inner(part, round),
            opacity: armed ? 1 : 0,
          ),
          child: Center(
            child: IconTheme.merge(
              data: IconThemeData(
                color: part.isDisabled
                    ? c.inkOff
                    : armed
                    ? red ?? part.accent
                    : red ?? Color.lerp(c.inkMuted, c.ink, way),
                size: part.look.iconSize ?? 22,
              ),
              child: icon ?? const HyperIcon(HyperIcons.check, weight: 2),
            ),
          ),
        ),
      ),
    );
  }

  // As high as its track while it is held; at rest three dots go before it.
  Widget _knob(
    BuildContext context,
    HyperPart part,
    RawConfirmDetails details, {
    required double height,
    required double? round,
    required bool dots,
  }) {
    final c = part.colors;
    final settled =
        details.state == RawWorkState.working ||
        details.state == RawWorkState.done;
    final sign = isDestructiveAction ? c.danger : part.accent;
    final knob = AnimatedSwitcher(
      duration: RawMotion.durationOf(
        const RawMotion.timed(duration: Duration(milliseconds: 160)),
        mode: RawMotionScope.of(context),
      ),
      child: settled
          ? HyperWorkMark(
              key: const ValueKey(true),
              state: details.state,
              size: part.look.iconSize ?? 24,
              semanticLabel: '',
              style: HyperStyle(backgroundColor: WidgetStatePropertyAll(sign)),
            )
          : _Arrows(
              color: part.isDisabled ? c.inkOff : part.look.iconColor ?? sign,
              size: part.look.iconSize ?? 22,
            ),
    );
    return HyperSprung(
      value: settled || part.isDisabled
          ? 0
          : part.isPressed
          ? 1
          : part.isHovered
          ? 0.4
          : 0,
      motion: HyperMotion.grow,
      builder: (context, held, child) => Stack(
        clipBehavior: Clip.none,
        children: [
          SizedBox.square(
            dimension: height,
            child: Padding(
              padding: EdgeInsets.all((_rim * (1 - held)).clamp(0, _rim)),
              child: child,
            ),
          ),
          if (dots)
            PositionedDirectional(
              start: height + 9,
              top: 0,
              bottom: 0,
              child: _Dots(
                color: part.isDisabled ? c.inkOff : c.ink,
                shown: ((1 - held) * (1 - 6 * details.progress)).clamp(0, 1),
              ),
            ),
        ],
      ),
      child: HyperSurface(
        feel: part.feel,
        face: HyperFace(
          fill: c.knob.withValues(alpha: part.isDisabled ? 0.85 : 1),
          radius: _inner(part, round),
        ),
        child: Center(child: knob),
      ),
    );
  }

  static double _inner(HyperPart part, double? round) => round != null
      ? (round - _rim).clamp(0, double.infinity)
      : part.feel.corners == 0
      ? 0
      : 100;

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
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

// Two arrows close together, the way the knob goes.
class _Arrows extends StatelessWidget {
  const _Arrows({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(size);
    final arrow = HyperIcon(
      HyperIcons.chevronEnd,
      color: color,
      size: scale,
      weight: 2.4,
      applyTextScaling: false,
    );
    return SizedBox(
      width: scale * 1.36,
      height: scale,
      child: Stack(
        children: [
          PositionedDirectional(start: 0, child: arrow),
          PositionedDirectional(end: 0, child: arrow),
        ],
      ),
    );
  }
}

// Three dots that lead from the knob to the end, each fainter than the last.
class _Dots extends StatelessWidget {
  const _Dots({required this.color, required this.shown});

  final Color color;
  final double shown;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final share in const [0.6, 0.38, 0.18])
        Padding(
          padding: const EdgeInsetsDirectional.only(end: 7),
          child: SizedBox.square(
            dimension: 4,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withValues(alpha: color.a * share * shown),
              ),
            ),
          ),
        ),
    ],
  );
}

/// A button to hold, for a step that must not happen by accident, such as
/// deleting. Enter and Space can be held too.
///
/// If [onConfirm] returns a Future, it shows that it is working, and then that
/// it is done or has failed. Give it a new key to start again.
///
/// ```dart
/// HyperHoldToConfirm(
///   label: 'Hold to delete',
///   isDestructiveAction: true,
///   onConfirm: () async {},
/// )
/// ```
///
/// {@category Actions}
class HyperHoldToConfirm extends StatelessWidget {
  /// A button called [label] that calls [onConfirm] when it was held long
  /// enough.
  const HyperHoldToConfirm({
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

  /// Its style, over [HyperThemeData.confirmStyle]: the background, the
  /// outline, the text, the icon, the corners, the space inside and the
  /// smallest size.
  final HyperStyle? style;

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
    builder: (context, details) =>
        HyperPressable(child: _draw(context, details)),
  );

  Widget _draw(BuildContext context, RawConfirmDetails details) {
    final state = details.state;
    final failed = state == RawWorkState.failed;
    final part = HyperPart(
      context,
      [style, HyperTheme.of(context).confirmStyle],
      {...details.states, if (failed) WidgetState.error},
    );
    final c = part.colors;
    final words = _wordsOf(part, failed: failed, danger: isDestructiveAction);
    final sign = switch (state) {
      RawWorkState.waiting => icon,
      _ => HyperWorkMark(
        state: state,
        size: 18,
        semanticLabel: '',
        style: isDestructiveAction
            ? HyperStyle(backgroundColor: WidgetStatePropertyAll(c.danger))
            : null,
      ),
    };
    final least = part.look.minimumSize;
    final face = HyperFace(
      fill: part.ground.buttonColor(c),
      radius: 16,
      smooth: HyperFace.soft,
    );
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
                child: HyperSprung(
                  value: state == RawWorkState.waiting ? 1 : 0,
                  motion: HyperMotion.color,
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
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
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
  void paint(Canvas canvas, Size size) => HyperOutline(
    Offset.zero & size,
    radius,
    smooth: smooth,
  ).draw(canvas, Paint()..color = color);

  @override
  bool shouldRepaint(_FillPainter old) =>
      color != old.color || radius != old.radius || smooth != old.smooth;
}

TextStyle _wordsOf(
  HyperPart part, {
  required bool failed,
  bool danger = false,
}) => part.text(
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
    final words = HyperWholeWords(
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
