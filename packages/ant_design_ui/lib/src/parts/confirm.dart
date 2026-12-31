import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/colors.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'spin.dart';
import 'swap.dart';
import 'work_mark.dart';

export 'package:ui_core/ui_core.dart'
    show RawConfirmCallback, RawConfirmErrorCallback;

/// A slider that confirms an action when it is moved to the end, such as a
/// payment.
///
/// [onConfirm] can return a `Future`: the slider then shows that it works, and
/// that it is done or has failed. To use it again, give it a new key.
///
/// ```dart
/// AntSlideToConfirm(
///   label: r'Slide to pay $48.00',
///   doneLabel: 'Paid',
///   onConfirm: () async {},
/// )
/// ```
///
/// {@category Actions}
class AntSlideToConfirm extends StatelessWidget {
  /// A slider with [label].
  const AntSlideToConfirm({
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

  /// The label, which says what sliding does.
  final String label;

  /// Called at the end; null disables it. It can't be used again while the
  /// `Future` runs.
  final RawConfirmCallback? onConfirm;

  /// The label while [onConfirm] runs; "Working" in the app's language when
  /// null.
  final String? workingLabel;

  /// The label when it is done; "Done" in the app's language when null.
  final String? doneLabel;

  /// The icon on the handle; an arrow when null.
  final Widget? icon;

  /// Whether the action is destructive, such as deleting. It is then red.
  final bool isDestructiveAction;

  /// Called with the error when [onConfirm] fails; when null, Flutter reports
  /// it.
  final RawConfirmErrorCallback? onError;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [AntThemeData.confirmStyle]. `backgroundColor`,
  /// `iconColor` and `iconSize` are for the handle.
  ///
  /// Doesn't use `borderRadius`, `padding`, `minimumSize` and `mouseCursor`.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, const [], const {});
    final line = part.type.base.fontSize! * part.type.base.height!;
    final height =
        (part.isMobile ? 48.0 : part.metrics.controlHeightLarge) +
        MediaQuery.textScalerOf(context).scale(line) -
        line;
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
    final part = AntPart(
      context,
      [style, AntTheme.of(context).confirmStyle],
      {...details.states, if (failed) WidgetState.error},
    );
    final c = part.colors;
    final hue = isDestructiveAction || failed
        ? c.error
        : details.state == RawWorkState.done
        ? c.success
        : c.primary;
    final words = _wordsOf(part, failed: failed);
    final armed = details.isArmed;
    final atEnd = settled || armed && details.progress > 0.5;
    final knob = height;
    final radius = Radius.circular(part.corners.base);
    return LayoutBuilder(
      builder: (context, box) {
        final at = (box.maxWidth - height) * details.progress;
        // In the middle, clear of the knob at both ends; words longer than that
        // take the room up to the end the knob isn't at.
        final clear = height + 4;
        final start = clear + (armed && !atEnd ? at : 0);
        final long =
            _width(context, details.label, words) +
                (failed ? _signRoom(context) : 0) >
            box.maxWidth - 2 * start;
        return AntSurface(
          face: part.rimmed(
            AntFace(
              fill: Color.alphaBlend(c.fillTertiary, c.container),
              line: part.look.sideColor ?? (failed ? hue.base : c.border),
              radius: part.corners.base,
              focus: part.isFocused,
            ),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (!part.isDisabled)
                  PositionedDirectional(
                    start: 0,
                    top: 0,
                    bottom: 0,
                    width: at + height,
                    // It comes up as the knob sets off.
                    child: Opacity(
                      opacity: (details.progress * 5).clamp(0.0, 1.0),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.all(radius),
                          color: hue.bg,
                          border: Border.all(color: hue.base),
                        ),
                      ),
                    ),
                  ),
                // The knob goes over them.
                IgnorePointer(
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: !long
                          ? clear
                          : atEnd
                          ? 16
                          : start,
                      end: long && !atEnd && !armed ? 16 : clear,
                      top: 6,
                      bottom: 6,
                    ),
                    child: _Words(
                      details.label,
                      style: words,
                      sign: failed
                          ? const AntIcon(AntIcons.exclamationCircleFilled)
                          : null,
                    ),
                  ),
                ),
                if (armed)
                  PositionedDirectional(
                    end: 0,
                    width: knob,
                    height: knob,
                    child: AntSurface(
                      face: AntFace(
                        line: c.primary.base,
                        dashed: true,
                        radius: part.corners.base,
                      ),
                      child: Center(
                        child: AntIcon(
                          AntIcons.checkOutlined,
                          size: 16,
                          color: c.primary.base,
                        ),
                      ),
                    ),
                  ),
                PositionedDirectional(
                  start: at,
                  width: knob,
                  height: knob,
                  child: _knob(context, part, details, hue),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _knob(
    BuildContext context,
    AntPart part,
    RawConfirmDetails details,
    AntTone hue,
  ) {
    final c = part.colors;
    final state = details.state;
    final done = state == RawWorkState.done;
    final active =
        part.isHovered || part.isPressed || details.progress > 0 && !done;
    final own = part.look.backgroundColor;
    final full = own != null || done;
    final ink = part.iconInk(
      part.isDisabled
          ? c.textQuaternary
          : full
          ? c.onSolid
          : active
          ? hue.base
          : c.textSecondary,
    );
    return AntSurface(
      face: AntFace(
        fill: part.isDisabled
            ? Color.alphaBlend(c.fillTertiary, c.container)
            : own ?? (done ? hue.base : c.elevated),
        line: part.isDisabled || !active && !full ? c.border : hue.base,
        radius: part.corners.base,
        shadows: part.isDisabled
            ? const []
            : AntElevation.low.shadows(isDark: c.isDark),
      ),
      child: Center(
        child: IconTheme.merge(
          data: IconThemeData(color: ink, size: part.look.iconSize ?? 16),
          child: state == RawWorkState.working
              ? const ExcludeSemantics(child: AntLoadingIcon())
              : AntSwap<bool>(
                  value: done,
                  builder: (context, done) => done
                      ? const AntIcon(AntIcons.checkOutlined)
                      : icon ??
                            AntIcon(
                              part.direction == TextDirection.ltr
                                  ? AntIcons.doubleRightOutlined
                                  : AntIcons.doubleLeftOutlined,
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
      ..add(ObjectFlagProperty<Object>.has('onConfirm', onConfirm))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

/// A button that confirms an action when it is held down for a moment, such as
/// deleting.
///
/// [onConfirm] can return a `Future`: the button then shows that it works, and
/// that it is done or has failed. To use it again, give it a new key.
///
/// ```dart
/// AntHoldToConfirm(
///   label: 'Hold to delete',
///   isDestructiveAction: true,
///   onConfirm: () async {},
/// )
/// ```
///
/// {@category Actions}
class AntHoldToConfirm extends StatelessWidget {
  /// A button with [label].
  const AntHoldToConfirm({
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

  /// The label, which says what holding does.
  final String label;

  /// Called when it was held long enough; null disables it. It can't be used
  /// again while the `Future` runs.
  final RawConfirmCallback? onConfirm;

  /// How long it must be held.
  final Duration duration;

  /// The label while [onConfirm] runs; "Working" in the app's language when
  /// null.
  final String? workingLabel;

  /// The label when it is done; "Done" in the app's language when null.
  final String? doneLabel;

  /// An icon before the label; null for none.
  final Widget? icon;

  /// Whether the action is destructive, such as deleting. It is then red.
  final bool isDestructiveAction;

  /// Called with the error when [onConfirm] fails; when null, Flutter reports
  /// it.
  final RawConfirmErrorCallback? onError;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [AntThemeData.confirmStyle].
  ///
  /// Doesn't use `iconSize` and `mouseCursor`.
  final AntStyle? style;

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
    builder: (context, details) => AntPressable(child: _draw(context, details)),
  );

  Widget _draw(BuildContext context, RawConfirmDetails details) {
    final state = details.state;
    final failed = state == RawWorkState.failed;
    final part = AntPart(
      context,
      [style, AntTheme.of(context).confirmStyle],
      {...details.states, if (failed) WidgetState.error},
    );
    final c = part.colors;
    final hue = isDestructiveAction || failed
        ? c.error
        : details.state == RawWorkState.done
        ? c.success
        : c.primary;
    final words = _wordsOf(part, failed: failed, danger: isDestructiveAction);
    final sign = switch (state) {
      RawWorkState.waiting => icon,
      _ => AntWorkMark(state: state, semanticLabel: ''),
    };
    final least = part.look.minimumSize;
    return part.surface(
      AntFace(
        fill: part.isDisabled
            ? Color.alphaBlend(c.fillTertiary, c.container)
            : c.container,
        line: part.isDisabled
            ? c.border
            : failed || isDestructiveAction
            ? (part.isHovered ? hue.hover : hue.base)
            : part.isHovered || part.isPressed
            ? hue.hover
            : c.border,
        radius: part.radius,
      ),
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: state == RawWorkState.waiting ? 1 : 0),
        duration: RawMotion.durationOf(
          const RawMotion.timed(duration: antMid),
          mode: RawMotionScope.of(context),
        ),
        builder: (context, held, child) => Stack(
          alignment: Alignment.center,
          children: [
            // Inside the line on its edge.
            Positioned.fill(
              left: 1,
              top: 1,
              right: 1,
              bottom: 1,
              child: _held(
                details.progress * held,
                hue.bgHover,
                math.max(0, part.radius - 1),
              ),
            ),
            child!,
          ],
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: least?.width ?? 0,
            minHeight: least?.height ?? part.height,
          ),
          child: Padding(
            padding: part.padding(
              EdgeInsets.symmetric(horizontal: part.metrics.base, vertical: 4),
            ),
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
                    sign: const SizedBox(width: 14),
                  ),
                ),
                _Words(
                  details.label,
                  style: words,
                  sign: sign,
                  icon: part.look.iconColor,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // The part of the button the hold has come over.
  Widget _held(double share, Color fill, double radius) {
    if (share <= 0) return const SizedBox.shrink();
    return RawClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: FractionallySizedBox(
          widthFactor: share.clamp(0.0, 1.0),
          heightFactor: 1,
          child: ColoredBox(color: fill),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(ObjectFlagProperty<Object>.has('onConfirm', onConfirm))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

TextStyle _wordsOf(AntPart part, {required bool failed, bool danger = false}) =>
    part.text(
      part.type.base,
      part.ink(
        part.isDisabled
            ? part.colors.textQuaternary
            : failed || danger
            ? part.colors.error.base
            : part.colors.text,
      ),
    );

// What the sign of a failed step takes beside the words.
double _signRoom(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(14) + 8;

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
    final words = RawWholeLetters(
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
          data: IconThemeData(color: icon ?? style.color, size: 14),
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
