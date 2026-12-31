import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/arc.dart';
import '../light/face.dart';
import '../light/lights.dart';
import '../light/surface.dart';
import '../light/touch.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

bool _held(Set<WidgetState> states) =>
    states.contains(WidgetState.pressed) ||
    states.contains(WidgetState.dragged);

// Fades [child] out towards the ends of [axis], by [length] at each, of which
// the share [empty] shows nothing.
class _Faded extends StatelessWidget {
  const _Faded({
    required this.length,
    required this.axis,
    this.empty = 0,
    required this.child,
  });

  final double Function(double whole) length;
  final Axis axis;
  final double empty;
  final Widget child;

  @override
  Widget build(BuildContext context) => ShaderMask(
    blendMode: BlendMode.dstIn,
    shaderCallback: (rect) {
      final along = axis == Axis.horizontal;
      final whole = along ? rect.width : rect.height;
      final share = whole <= 0 ? 0.0 : (length(whole) / whole).clamp(0.0, 0.5);
      const full = Color(0xFF000000);
      const clear = Color(0x00000000);
      return RawLinearGradient(
        begin: along ? Alignment.centerLeft : Alignment.topCenter,
        end: along ? Alignment.centerRight : Alignment.bottomCenter,
        colors: const [clear, clear, full, full, clear, clear],
        stops: [0, share * empty, share, 1 - share, 1 - share * empty, 1],
      ).createShader(rect);
    },
    child: child,
  );
}

/// A ruler that is dragged to choose a number, such as a weight or a height.
///
/// ```dart
/// AuroraRulerPicker(
///   value: weight,
///   min: 40,
///   max: 140,
///   step: 0.5,
///   semanticLabel: 'Weight',
///   onChanged: (next) => setState(() => weight = next),
/// )
/// ```
///
/// {@category Inputs}
class AuroraRulerPicker extends StatelessWidget {
  /// A ruler from [min] to [max] with [value] in the middle.
  const AuroraRulerPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.step = 1,
    this.majorEvery = 10,
    this.format,
    this.semanticLabel,
    this.onChangeStart,
    this.onChangeEnd,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The number.
  final double value;

  /// Called with the new number while it changes; null disables it.
  final ValueChanged<double>? onChanged;

  /// The lowest number.
  final double min;

  /// The highest number.
  final double max;

  /// The distance between two marks.
  final double step;

  /// After how many marks there is a long one with its number.
  final int majorEvery;

  /// Writes a number, such as "62.5 kg".
  final String Function(double value, RawWidgetsLocalizations localizations)?
  format;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Called when a drag starts.
  final ValueChanged<double>? onChangeStart;

  /// Called when a drag ends.
  final ValueChanged<double>? onChangeEnd;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [AuroraThemeData.pickerStyle]: the light while it is
  /// dragged, the background, the numbers and the corners.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AuroraTheme.of(context).pickerStyle];
    final rest = AuroraPart(context, layers, {
      if (onChanged == null) WidgetState.disabled,
    });
    final c = rest.colors;
    final figures = rest.theme.textTheme.caption.copyWith(
      color: rest.ink(c.inkMuted),
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final height = 40 + MediaQuery.textScalerOf(context).scale(12) * 1.4;
    return RawRulerPicker(
      value: value,
      onChanged: onChanged,
      min: min,
      max: max,
      step: step,
      majorEvery: majorEvery,
      spacing: 10,
      format: format,
      semanticLabel: semanticLabel,
      onChangeStart: onChangeStart,
      onChangeEnd: onChangeEnd,
      focusNode: focusNode,
      autofocus: autofocus,
      tickBuilder: (context, tick) => SizedBox(
        height: height,
        child: Column(
          children: [
            const SizedBox(height: 9),
            SizedBox(
              width: 1,
              height: tick.isMajor ? 18 : 9,
              child: ColoredBox(
                color: rest.isDisabled || !tick.isMajor ? c.inkOff : c.inkMuted,
              ),
            ),
            if (tick.isMajor) ...[
              const SizedBox(height: 5),
              OverflowBox(
                maxWidth: double.infinity,
                fit: OverflowBoxFit.deferToChild,
                child: Text(tick.label, style: figures, maxLines: 1),
              ),
            ],
          ],
        ),
      ),
      builder: (context, details, scale) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            details.label,
            style: rest.text(
              rest.theme.textTheme.title.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              rest.ink(c.ink),
            ),
          ),
          const SizedBox(height: 10),
          _strip(
            AuroraPart(context, layers, {
              ...details.states,
              if (onChanged == null) WidgetState.disabled,
            }),
            scale,
            height,
          ),
        ],
      ),
    );
  }

  Widget _strip(AuroraPart part, Widget scale, double height) {
    final c = part.colors;
    final held = _held(part.states) && !part.isDisabled;
    return AuroraTouch(
      child: AuroraSurface(
        states: part.states,
        effects: part.effects,
        face: part.face(
          AuroraFace(
            fill: c.well,
            hairline: held && part.isPlain ? 0.3 : 0.11,
            radius: 13,
            line: part.isFocused ? 1 : 0,
            flare: held && !part.isPlain
                ? const AuroraFlare(width: 0.6, maxWidth: 220)
                : null,
          ),
        ),
        child: SizedBox(
          height: height,
          child: Stack(
            children: [
              Positioned.fill(
                child: _Faded(
                  axis: Axis.horizontal,
                  length: (whole) => math.min(80, whole / 4),
                  // No figure is seen cut in two at the ends.
                  empty: 0.3,
                  child: scale,
                ),
              ),
              Align(
                alignment: Alignment.topCenter,
                child: IgnorePointer(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: part.isDisabled
                            ? c.knob
                            : part.look.iconColor ?? c.ink,
                        borderRadius: BorderRadius.circular(1),
                      ),
                      child: const SizedBox(width: 2, height: 26),
                    ),
                  ),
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
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: 0.0))
      ..add(DoubleProperty('max', max, defaultValue: 100.0))
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

/// A dial that is turned to choose a number.
///
/// ```dart
/// AuroraDialPicker(
///   value: warmth,
///   min: 16,
///   max: 28,
///   step: 0.5,
///   semanticLabel: 'Warmth',
///   format: (value, words) => '${value.toStringAsFixed(1)}°',
///   onChanged: (next) => setState(() => warmth = next),
/// )
/// ```
///
/// {@category Inputs}
class AuroraDialPicker extends StatelessWidget {
  /// A dial from [min] to [max], turned to [value].
  const AuroraDialPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.step = 1,
    this.tickCount = 5,
    this.size = 180,
    this.format,
    this.semanticLabel,
    this.onChangeStart,
    this.onChangeEnd,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The number.
  final double value;

  /// Called with the new number while it changes; null disables it.
  final ValueChanged<double>? onChanged;

  /// The lowest number.
  final double min;

  /// The highest number.
  final double max;

  /// The distance between two values.
  final double step;

  /// How many numbers are around it. A dial smaller than 150 has none.
  final int tickCount;

  /// Its width.
  final double size;

  /// Writes a number, such as "21.5°".
  final String Function(double value, RawWidgetsLocalizations localizations)?
  format;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Called when a drag starts.
  final ValueChanged<double>? onChangeStart;

  /// Called when a drag ends.
  final ValueChanged<double>? onChangeEnd;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [AuroraThemeData.pickerStyle]: the light while it is
  /// dragged, the background and the numbers.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AuroraTheme.of(context).pickerStyle];
    return RawDialPicker(
      value: value,
      onChanged: onChanged,
      min: min,
      max: max,
      step: step,
      tickCount: tickCount,
      format: format,
      semanticLabel: semanticLabel,
      onChangeStart: onChangeStart,
      onChangeEnd: onChangeEnd,
      focusNode: focusNode,
      autofocus: autofocus,
      builder: (context, details) => _dial(
        AuroraPart(context, layers, {
          ...details.states,
          if (onChanged == null) WidgetState.disabled,
        }),
        MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
        details,
      ),
    );
  }

  Widget _dial(AuroraPart part, TextScaler scaler, RawDialDetails details) {
    final c = part.colors;
    final off = part.isDisabled;
    final held = _held(part.states) && !off;
    final span = details.max - details.min;
    double angleOf(double at) =>
        details.startAngle +
        details.sweepAngle * (span == 0 ? 0 : (at - details.min) / span);
    final ring = size / 2 - 14;
    final figures = part.theme.textTheme.caption.copyWith(
      color: part.ink(c.inkMuted),
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final ticks = size >= 150 ? details.ticks : const <RawScaleTick>[];
    // The value has the room that the figures leave.
    var widest = 0.0;
    final painter = TextPainter(
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    );
    for (final tick in ticks) {
      painter
        ..text = TextSpan(text: tick.label, style: figures)
        ..layout();
      widest = math.max(widest, painter.width);
    }
    painter.dispose();
    final room = 2 * (ring - 9 - widest - (ticks.isEmpty ? 0 : 6));
    return SizedBox.square(
      dimension: size,
      child: AuroraTouch(
        child: AuroraSurface(
          states: part.states,
          effects: part.effects,
          face: part.face(
            AuroraFace(
              fill: c.raised,
              hairline: held && part.isPlain ? 0.3 : 0.09,
              radius: size / 2,
              line: part.isFocused ? 1 : 0,
              flare: held && !part.isPlain
                  ? const AuroraFlare(width: 0.8, height: 40)
                  : null,
            ),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _DialPainter(
                    start: details.startAngle,
                    sweep: details.sweepAngle,
                    at: details.valueAngle,
                    radius: ring,
                    track: Color.lerp(c.track, c.value, 0.25)!,
                    lights: part.theme.lights,
                    light: off ? 0 : part.effects.light!.clamp(0.0, 1.0),
                    value: off
                        ? c.knob
                        : part.isPlain
                        ? c.ink
                        : c.value,
                    knob: off ? c.knob : part.look.iconColor ?? c.ink,
                  ),
                ),
              ),
              for (final tick in ticks)
                _figure(
                  figures,
                  scaler,
                  tick.label,
                  angleOf(tick.value),
                  ring - 9,
                ),
              Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: math.max(0, room)),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      details.label,
                      style: part.text(
                        part.theme.textTheme.title.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                        part.ink(c.ink),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // A figure inside the ring: its box stands as far out along [angle] as it
  // can with its farthest corner inside [edge].
  Widget _figure(
    TextStyle style,
    TextScaler scaler,
    String label,
    double angle,
    double edge,
  ) => Positioned.fill(
    child: CustomSingleChildLayout(
      delegate: _Inside(angle: angle, edge: edge),
      child: Text(
        label,
        maxLines: 1,
        softWrap: false,
        textScaler: scaler,
        style: style,
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: 0.0))
      ..add(DoubleProperty('max', max, defaultValue: 100.0))
      ..add(DoubleProperty('size', size, defaultValue: 180.0))
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

class _Inside extends SingleChildLayoutDelegate {
  const _Inside({required this.angle, required this.edge});

  final double angle, edge;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size child) {
    final x = math.cos(angle), y = math.sin(angle);
    final reach = (x * child.width / 2).abs() + (y * child.height / 2).abs();
    final corner =
        (child.width * child.width + child.height * child.height) / 4;
    final out =
        math.sqrt(math.max(0, reach * reach - corner + edge * edge)) - reach;
    return Offset(
      size.width / 2 + x * out - child.width / 2,
      size.height / 2 + y * out - child.height / 2,
    );
  }

  @override
  bool shouldRelayout(_Inside old) => old.angle != angle || old.edge != edge;
}

class _DialPainter extends CustomPainter {
  const _DialPainter({
    required this.start,
    required this.sweep,
    required this.at,
    required this.radius,
    required this.track,
    required this.value,
    required this.knob,
    required this.lights,
    required this.light,
  });

  final AuroraLights lights;
  final double start, sweep, at, radius, light;
  final Color track, value, knob;

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.center(Offset.zero);
    final box = Rect.fromCircle(center: middle, radius: radius);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 4;
    canvas
      ..drawArc(box, start, sweep, false, line..color = track)
      ..drawArc(box, start, at - start, false, line..color = value);
    auroraPaintArcLight(
      canvas,
      box,
      start: start,
      length: at - start,
      width: 4,
      lights: lights,
      strength: light,
    );
    canvas.drawCircle(
      middle + Offset(math.cos(at), math.sin(at)) * radius,
      8,
      Paint()..color = knob,
    );
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.start != start ||
      old.sweep != sweep ||
      old.at != at ||
      old.radius != radius ||
      old.track != track ||
      old.value != value ||
      old.lights != lights ||
      old.light != light ||
      old.knob != knob;
}

/// A wheel of an [AuroraWheelPicker]: how many rows it has and the text of
/// each.
///
/// {@category Inputs}
typedef AuroraWheelColumn = RawPickerColumn;

/// Wheels beside each other that are turned to choose a value, such as hours
/// and minutes.
///
/// ```dart
/// AuroraWheelPicker(
///   semanticLabel: 'Remind me after',
///   columns: [
///     AuroraWheelColumn(itemCount: 24, itemLabel: (index) => '$index h'),
///     AuroraWheelColumn(itemCount: 60, itemLabel: (index) => '$index min'),
///   ],
///   selection: selection,
///   onChanged: (next) => setState(() => selection = next),
/// )
/// ```
///
/// {@category Inputs}
class AuroraWheelPicker extends StatelessWidget {
  /// The wheels [columns], turned to [selection].
  const AuroraWheelPicker({
    super.key,
    required this.columns,
    required this.selection,
    required this.onChanged,
    this.semanticLabel,
    this.visibleItemCount = 5,
    this.autofocus = false,
    this.style,
  });

  /// The wheels.
  final List<AuroraWheelColumn> columns;

  /// The index of the chosen row of each wheel.
  final List<int> selection;

  /// Called with the chosen rows when a wheel stops; null disables it.
  final ValueChanged<List<int>>? onChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// How many rows of a wheel are visible.
  final int visibleItemCount;

  /// Whether the first wheel takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [AuroraThemeData.pickerStyle]: the light of the wheel that
  /// is turned, the background of the chosen row and the text.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AuroraTheme.of(context).pickerStyle];
    final rest = AuroraPart(context, layers, {
      if (onChanged == null) WidgetState.disabled,
    });
    final c = rest.colors;
    final row = math.max(
      38.0,
      MediaQuery.textScalerOf(context).scale(15) * 1.4 + 14,
    );
    return RawPicker(
      columns: (_) => columns,
      selection: selection,
      onChanged: onChanged,
      itemExtent: row,
      visibleItemCount: visibleItemCount,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      itemBuilder: (context, item) => Center(
        child: Text(
          item.label,
          maxLines: 1,
          style: rest.text(
            rest.theme.textTheme.body.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
            rest.isDisabled || !item.enabled
                ? c.inkOff
                : item.selected
                ? c.ink
                : c.inkMuted,
          ),
        ),
      ),
      columnBuilder: (context, details, wheel) => _wheel(
        AuroraPart(context, layers, {
          ...details.states,
          if (onChanged == null) WidgetState.disabled,
        }),
        wheel,
        row,
      ),
      layoutBuilder: (context, list) => Row(
        spacing: 6,
        children: [for (final wheel in list) Expanded(child: wheel)],
      ),
    );
  }

  Widget _wheel(AuroraPart part, Widget wheel, double row) {
    final c = part.colors;
    final held = _held(part.states) && !part.isDisabled;
    return Stack(
      alignment: Alignment.center,
      children: [
        AuroraSurface(
          states: part.states,
          effects: part.effects,
          face: part.face(
            AuroraFace(
              fill: held && part.isPlain ? c.chosen : c.raised,
              radius: 11,
              line: part.isFocused ? 1 : 0,
              flare: held && !part.isPlain
                  ? const AuroraFlare(width: 0.9, height: 18)
                  : null,
            ),
            rim: false,
          ),
          child: SizedBox(height: row, width: double.infinity),
        ),
        // The rows go away towards the wheel's top and bottom.
        _Faded(
          axis: Axis.vertical,
          length: (whole) => math.max(0, (whole - row) / 2 - row * 0.3),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: wheel,
          ),
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('columns', columns.length))
      ..add(IterableProperty<int>('selection', selection))
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}
