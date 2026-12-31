import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/corners.dart';
import '../../parts/paint.dart';
import '../../parts/spring.dart';
import '../../parts/style_slots.dart';
import '../../theme.dart';

/// A switch for a setting that changes at once, with a label.
///
/// For an answer in a form, use a [CivicCheckbox].
///
/// ```dart
/// CivicSwitch(
///   value: largerText,
///   onChanged: (value) => setState(() => largerText = value),
///   labelText: 'Larger text',
///   helperText: 'Makes the words on every page bigger.',
/// )
/// ```
class CivicSwitch extends StatelessWidget {
  /// A switch.
  const CivicSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.helperText,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// Whether it is on.
  final bool value;

  /// Called with the new value; null disables it.
  final ValueChanged<bool>? onChanged;

  /// The label; without one, name the switch with a `Semantics` widget.
  final String? labelText;

  /// The help text under the label.
  final String? helperText;

  /// {@macro civic.focusNode}
  final FocusNode? focusNode;

  /// {@macro civic.autofocus}
  final bool autofocus;

  /// Its style, over [CivicThemeData.switchStyle].
  ///
  /// Doesn't use `edge`, `iconSize` and `shadows`.
  final CivicStyle? style;

  /// The size of the switch, without its label.
  static const Size trackSize = Size(60, 36);

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final change = onChanged;
    final label = labelText;
    final helper = helperText;
    return RawButton(
      onPressed: change == null ? null : () => change(!value),
      focusNode: focusNode,
      autofocus: autofocus,
      role: RawButtonRole.toggleSwitch,
      checked: value,
      semanticLabel: label,
      semanticHint: helper,
      excludeSemantics: true,
      mouseCursor: change == null
          ? SystemMouseCursors.basic
          : SystemMouseCursors.click,
      builder: (context, states, _) {
        final so = RawStyleOf([style, t.switchStyle], states);
        final disabled = states.contains(WidgetState.disabled);
        final focused = states.contains(WidgetState.focused);
        final ink =
            so.foregroundColor ?? (disabled ? t.textDisabled : t.textPrimary);
        // An app's size and outline as given, the knob concentric in it; else
        // the corners a check's box has, the knob's in its size.
        final size = civicAskedSize(so, trackSize);
        final given = civicGivesOutline(so);
        final outline = civicFieldOutline(t, so, most: size.height / 4);
        final direction = Directionality.of(context);
        final track = RawSwitchDrag(
          value: value,
          onChanged: change,
          builder: (context, thumb) => CivicSpringValue(
            value: focused ? 1 : 0,
            role: CivicMotionRole.focus,
            effects: true,
            builder: (context, focus, _) => CivicSpringValue(
              value: thumb.position,
              role: CivicMotionRole.state,
              motion: thumb.isHeld ? RawMotion.none : null,
              builder: (context, on, _) => CustomPaint(
                size: size,
                painter: CivicWellPainter(
                  fill: civicPointerFill(
                    Color.lerp(
                      disabled ? t.disabledFill : t.background,
                      disabled ? t.rule : (so.backgroundColor ?? t.action),
                      on.clamp(0, 1),
                    )!,
                    Color.lerp(t.textPrimary, t.onAction, on.clamp(0, 1))!,
                    states,
                  ),
                  stateSide: civicSignalSide(t, so),
                  edgeColor: disabled
                      ? t.rule
                      : Color.lerp(
                          so.side?.color ?? t.border,
                          so.backgroundColor ?? t.action,
                          on.clamp(0, 1),
                        )!,
                  edge: so.side?.width ?? CivicMetrics.edge,
                  focus: focus,
                  focusColor: t.focus,
                  focusEdgeColor: t.border,
                  shape: outline,
                  textDirection: direction,
                ),
                foregroundPainter: _KnobPainter(
                  on: on,
                  // The knob turns over half way, whole: it never stands grey
                  // between its two inks.
                  knob: on < 0.5
                      ? (disabled ? t.textDisabled : t.textPrimary)
                      : (disabled ? t.disabledFill : t.onAction),
                  tick: disabled ? t.rule : (so.backgroundColor ?? t.action),
                  cross: disabled ? t.disabledFill : t.background,
                  direction: direction,
                  outline: outline,
                  concentric: given,
                ),
              ),
            ),
          ),
        );
        final floor = RawTapTargets.of(context).sizeOn();
        if (label == null) {
          // An app's track smaller than the floor keeps the floor's room to
          // a tap.
          return civicAsksSize(so)
              ? ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: floor.width,
                    minHeight: floor.height,
                  ),
                  child: Center(widthFactor: 1, heightFactor: 1, child: track),
                )
              : track;
        }
        return ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: math.max(t.controlHeight, floor.height),
          ),
          child: Padding(
            padding:
                so.padding(direction) ??
                const EdgeInsets.symmetric(vertical: CivicSpacing.s8),
            child: Row(
              spacing: CivicSpacing.s16,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        label,
                        style: text.body
                            .merge(so.textStyle)
                            .copyWith(color: ink),
                      ),
                      if (helper != null)
                        Padding(
                          padding: const EdgeInsets.only(top: CivicSpacing.s4),
                          child: Text(helper, style: text.caption),
                        ),
                    ],
                  ),
                ),
                track,
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('value', value: value, ifTrue: 'on', ifFalse: 'off'))
      ..add(ObjectFlagProperty<ValueChanged<bool>>.has('onChanged', onChanged))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

class _KnobPainter extends CustomPainter {
  _KnobPainter({
    required this.on,
    required this.knob,
    required this.tick,
    required this.cross,
    required this.direction,
    this.outline,
    this.concentric = false,
  });

  final double on;
  final Color knob;
  final Color tick;
  final Color cross;
  final TextDirection direction;

  // The track's outline, which the knob takes: [concentric], or smaller by as
  // much as it is lower.
  final OutlinedBorder? outline;
  final bool concentric;

  // Civic's track is 36 tall with its knob 8 in; an app's track keeps the
  // knob's share.
  static const double _inset = 8;
  static const double _height = 36;

  @override
  void paint(Canvas canvas, Size size) {
    final inset = size.height == _height
        ? _inset
        : _inset * size.height / _height;
    final side = size.height - 2 * inset;
    final travel = size.width - 2 * inset - side;
    final along = travel * on;
    final x = direction == TextDirection.rtl
        ? size.width - inset - side - along
        : inset + along;
    final r = Rect.fromLTWH(x, inset, side, side);
    if (outline case final shape?) {
      final own = concentric
          ? civicInset(shape, inset, direction)
          : shape.scale(side / size.height);
      canvas.drawPath(
        own.getOuterPath(r, textDirection: direction),
        Paint()..color = knob,
      );
    } else {
      canvas.drawRect(r, Paint()..color = knob);
    }
    if (on >= 0.5) {
      final c = r.center;
      final path = Path()
        ..moveTo(c.dx - 6, c.dy)
        ..lineTo(c.dx - 2, c.dy + 4)
        ..lineTo(c.dx + 6, c.dy - 5);
      canvas.drawPath(
        path,
        Paint()
          ..color = tick
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.square,
      );
    }
    if (on < 0.5) {
      final c = r.center;
      const arm = 4.5;
      canvas.drawPath(
        Path()
          ..moveTo(c.dx - arm, c.dy - arm)
          ..lineTo(c.dx + arm, c.dy + arm)
          ..moveTo(c.dx + arm, c.dy - arm)
          ..lineTo(c.dx - arm, c.dy + arm),
        Paint()
          ..color = cross
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.square,
      );
    }
  }

  @override
  bool shouldRepaint(_KnobPainter old) =>
      old.on != on ||
      old.knob != knob ||
      old.tick != tick ||
      old.cross != cross ||
      old.direction != direction ||
      old.outline != outline ||
      old.concentric != concentric;
}
