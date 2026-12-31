import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'slider.dart' show OneRingKnob;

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
/// OneRulerPicker(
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
class OneRulerPicker extends StatelessWidget {
  /// A ruler from [min] to [max] with [value] in the middle.
  const OneRulerPicker({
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

  /// Its style, over [OneThemeData.pickerStyle]: the mark
  /// ([RawStyle.iconColor]), the background, the numbers and the corners.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, OneTheme.of(context).pickerStyle];
    final rest = OnePart(context, layers, {
      if (onChanged == null) WidgetState.disabled,
    });
    final c = rest.colors;
    final figures = rest.theme.textTheme.caption.copyWith(
      color: rest.ink(c.inkMuted),
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final height = 48 + MediaQuery.textScalerOf(context).scale(12.3) * 1.4;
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
            const SizedBox(height: 14),
            SizedBox(
              width: 1.5,
              height: tick.isMajor ? 18 : 10,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: rest.isDisabled || !tick.isMajor ? c.grip : c.inkMuted,
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
            ),
            if (tick.isMajor) ...[
              const SizedBox(height: 6),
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
              rest.theme.textTheme.largeTitle.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              rest.ink(c.ink),
            ),
          ),
          const SizedBox(height: 10),
          _strip(
            OnePart(context, layers, {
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

  Widget _strip(OnePart part, Widget scale, double height) {
    final c = part.colors;
    return OnePressable(
      minSize: Size.zero,
      child: part.surface(
        OneFace(
          fill: part.ground.fillColor(c),
          radius: 16,
          smooth: OneFace.running,
        ),
        washes: false,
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
                    padding: const EdgeInsets.only(top: 9),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: part.isDisabled
                            ? c.inkOff
                            : part.look.iconColor ?? part.accent,
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: const SizedBox(width: 4, height: 28),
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
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

/// A dial that is turned to choose a number.
///
/// ```dart
/// OneDialPicker(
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
class OneDialPicker extends StatelessWidget {
  /// A dial from [min] to [max], turned to [value].
  const OneDialPicker({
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

  /// Its style, over [OneThemeData.pickerStyle]: the knob
  /// ([RawStyle.iconColor]), the background and the numbers.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, OneTheme.of(context).pickerStyle];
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
        OnePart(context, layers, {
          ...details.states,
          if (onChanged == null) WidgetState.disabled,
        }),
        MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
        details,
      ),
    );
  }

  Widget _dial(OnePart part, TextScaler scaler, RawDialDetails details) {
    final c = part.colors;
    final off = part.isDisabled;
    final span = details.max - details.min;
    double angleOf(double at) =>
        details.startAngle +
        details.sweepAngle * (span == 0 ? 0 : (at - details.min) / span);
    final ring = size / 2 - _thick / 2;
    final at = details.valueAngle;
    final ticks = size < 150 ? const <RawScaleTick>[] : details.ticks;
    return SizedBox.square(
      dimension: size,
      child: OnePressable(
        minSize: Size.zero,
        child: part.surface(
          OneFace(fill: c.card.withValues(alpha: 0), radius: size / 2),
          rim: false,
          // The knob has the line of focus.
          ring: false,
          washes: false,
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _DialPainter(
                    start: details.startAngle,
                    sweep: details.sweepAngle,
                    at: at,
                    radius: ring,
                    track: c.track,
                    value: off ? c.fade(part.accent) : part.accent,
                  ),
                ),
              ),
              Positioned(
                left: size / 2 + math.cos(at) * ring - _thick / 2,
                top: size / 2 + math.sin(at) * ring - _thick / 2,
                width: _thick,
                height: _thick,
                child: Center(child: OneRingKnob(part: part)),
              ),
              Positioned.fill(
                child: CustomMultiChildLayout(
                  delegate: _DialWords(
                    angles: [for (final tick in ticks) angleOf(tick.value)],
                    edge: ring - _thick / 2 - 5,
                  ),
                  children: [
                    for (final (i, tick) in ticks.indexed)
                      LayoutId(id: i, child: _figure(part, scaler, tick.label)),
                    LayoutId(
                      id: _DialWords.value,
                      child: Text(
                        details.label,
                        style: part.text(
                          part.theme.textTheme.largeTitle.copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                          part.ink(c.ink),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // As thick as a slider.
  static const double _thick = 14;

  Widget _figure(OnePart part, TextScaler scaler, String label) => Text(
    label,
    maxLines: 1,
    softWrap: false,
    textScaler: scaler,
    style: part.theme.textTheme.caption.copyWith(
      color: part.ink(part.colors.inkMuted),
      fontFeatures: const [FontFeature.tabularFigures()],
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
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

// The figures inside a dial's ring and its value among them.
class _DialWords extends MultiChildLayoutDelegate {
  _DialWords({required this.angles, required this.edge});

  static const Object value = 'value';

  final List<double> angles;
  final double edge;

  @override
  void performLayout(Size size) {
    final middle = size.height / 2;
    var over = 0.0, under = size.height;
    for (final (i, angle) in angles.indexed) {
      final child = layoutChild(i, BoxConstraints.loose(size));
      final at = _place(size, child, angle);
      positionChild(i, at);
      if (at.dy + child.height <= middle) {
        over = math.max(over, at.dy + child.height);
      } else if (at.dy >= middle) {
        under = math.min(under, at.dy);
      }
    }
    // The value stands in the middle, or between the figures over and under the
    // middle where it would touch them there.
    final words = layoutChild(value, BoxConstraints.loose(size));
    final half = words.height / 2;
    final clear = middle - half - over >= 4 && under - middle - half >= 4;
    positionChild(
      value,
      Offset(
        (size.width - words.width) / 2,
        (clear ? middle : (over + under) / 2) - half,
      ),
    );
  }

  // As far out along [angle] as the box can stand with its farthest corner
  // inside [edge].
  Offset _place(Size size, Size child, double angle) {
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
  bool shouldRelayout(_DialWords old) =>
      !listEquals(old.angles, angles) || old.edge != edge;
}

class _DialPainter extends CustomPainter {
  const _DialPainter({
    required this.start,
    required this.sweep,
    required this.at,
    required this.radius,
    required this.track,
    required this.value,
  });

  final double start, sweep, at, radius;
  final Color track, value;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: radius,
    );
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = OneDialPicker._thick;
    canvas
      ..drawArc(box, start, sweep, false, line..color = track)
      ..drawArc(box, start, at - start, false, line..color = value);
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.start != start ||
      old.sweep != sweep ||
      old.at != at ||
      old.radius != radius ||
      old.track != track ||
      old.value != value;
}

/// A wheel of a [OneWheelPicker]: how many rows it has and the text of each.
///
/// {@category Inputs}
typedef OneWheelColumn = RawPickerColumn;

/// Wheels beside each other that are turned to choose a value, such as hours
/// and minutes.
///
/// ```dart
/// OneWheelPicker(
///   semanticLabel: 'Remind me after',
///   columns: [
///     OneWheelColumn(itemCount: 24, itemLabel: (index) => '$index h'),
///     OneWheelColumn(itemCount: 60, itemLabel: (index) => '$index min'),
///   ],
///   selection: selection,
///   onChanged: (next) => setState(() => selection = next),
/// )
/// ```
///
/// {@category Inputs}
class OneWheelPicker extends StatelessWidget {
  /// The wheels [columns], turned to [selection].
  const OneWheelPicker({
    super.key,
    required this.columns,
    required this.selection,
    required this.onChanged,
    this.semanticLabel,
    this.visibleItemCount = 5,
    this.isLarge = false,
    this.separator,
    this.autofocus = false,
    this.style,
  });

  /// The wheels.
  final List<OneWheelColumn> columns;

  /// The index of the chosen row of each wheel.
  final List<int> selection;

  /// Called with the chosen rows when a wheel stops; null disables it.
  final ValueChanged<List<int>>? onChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// How many rows of a wheel are visible.
  final int visibleItemCount;

  /// Whether the numbers are as large as those of an alarm clock, for a page of
  /// their own.
  final bool isLarge;

  /// What is between two wheels, such as ":" between hours and minutes, for
  /// each column but the last; null for nothing.
  final String? Function(int column)? separator;

  /// Whether the first wheel takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [OneThemeData.pickerStyle]: the text.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, OneTheme.of(context).pickerStyle];
    final rest = OnePart(context, layers, {
      if (onChanged == null) WidgetState.disabled,
    });
    final c = rest.colors;
    final text = isLarge
        ? rest.theme.textTheme.display.copyWith(fontSize: 48, height: 1.2)
        : rest.theme.textTheme.largeTitle.copyWith(fontSize: 30, height: 1.2);
    // A wheel keeps its rows whole, so past 130 % its figures stay as they are.
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3);
    final row = math.max(
      isLarge ? 85.0 : 54.7,
      scaler.scale(text.fontSize!) * 1.2 + 6,
    );
    return RawPicker(
      columns: (_) => columns,
      selection: selection,
      onChanged: onChanged,
      itemExtent: row,
      visibleItemCount: visibleItemCount,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      // Flat: the rows go straight up and down.
      diameterRatio: 100,
      perspective: 0.0001,
      squeeze: 1,
      itemBuilder: (context, item) {
        final face = oneWeight(text, item.selected ? 600 : 400);
        return Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              item.label,
              maxLines: 1,
              textScaler: scaler,
              // The wheel gives the colour: here only how much of it.
              style: rest.text(
                face.copyWith(
                  // Words beside figures are smaller than they are.
                  fontSize: _figure.hasMatch(item.label)
                      ? null
                      : text.fontSize! * (isLarge ? 0.65 : 0.8),
                ),
                c.ink.withValues(alpha: item.enabled ? 1 : 0.4),
              ),
            ),
          ),
        );
      },
      columnBuilder: (context, details, wheel) => _wheel(
        OnePart(context, layers, {
          ...details.states,
          if (onChanged == null) WidgetState.disabled,
        }),
        wheel,
        row,
      ),
      layoutBuilder: (context, list) => Row(
        children: [
          for (final (i, wheel) in list.indexed) ...[
            if (i > 0)
              if (separator?.call(i - 1) case final between?)
                ExcludeSemantics(
                  child: SizedBox(
                    width: 0,
                    height: row,
                    child: OverflowBox(
                      maxWidth: row,
                      child: Center(
                        child: Text(
                          between,
                          textScaler: scaler,
                          style: rest.text(text, rest.ink(c.ink)),
                        ),
                      ),
                    ),
                  ),
                ),
            Expanded(child: wheel),
          ],
        ],
      ),
    );
  }

  static final RegExp _figure = RegExp(r'\p{N}', unicode: true);

  Widget _wheel(OnePart part, Widget wheel, double row) => Stack(
    alignment: Alignment.center,
    children: [
      _Turning(
        builder: (context, turns, child) => _WheelFade(
          row: row,
          color: Color.lerp(
            part.ink(part.colors.ink),
            part.accentInk,
            turns.clamp(0.0, 1.0),
          )!,
          child: child!,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: wheel,
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: IgnorePointer(
          child: part.surface(
            OneFace(
              fill: part.colors.card.withValues(alpha: 0),
              radius: 14,
              smooth: OneFace.running,
              lineGap: -3,
            ),
            rim: false,
            washes: false,
            child: SizedBox(height: row - 2, width: double.infinity),
          ),
        ),
      ),
    ],
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('columns', columns.length))
      ..add(IterableProperty<int>('selection', selection))
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

// Whether a wheel turns, from 0 to 1: under a finger and until it stands.
class _Turning extends StatefulWidget {
  const _Turning({required this.builder, required this.child});

  final ValueWidgetBuilder<double> builder;
  final Widget child;

  @override
  State<_Turning> createState() => _TurningState();
}

class _TurningState extends State<_Turning> {
  bool _turns = false;

  void _set(bool turns) {
    if (turns == _turns) return;
    _turns = turns;
    // A wheel may be set while it is laid out.
    if (WidgetsBinding.instance.schedulerPhase == SchedulerPhase.idle) {
      setState(() {});
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollNotification>(
        onNotification: (note) {
          if (note is ScrollUpdateNotification) _set(true);
          if (note is ScrollEndNotification) _set(false);
          return false;
        },
        child: OneSprung(
          value: _turns ? 1 : 0,
          motion: _turns ? OneMotion.pressIn : OneMotion.pressOut,
          effects: true,
          builder: widget.builder,
          child: widget.child,
        ),
      );
}

// Gives the figures their [color]. Only the row in the middle has all of it;
// its neighbours are faint and the ones after them almost gone. A row changes
// on its way through.
class _WheelFade extends StatelessWidget {
  const _WheelFade({
    required this.row,
    required this.color,
    required this.child,
  });

  final double row;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final strong = MediaQuery.maybeHighContrastOf(context) ?? false;
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (rect) {
        final share = rect.height <= 0 ? 0.0 : row / rect.height;
        double at(double rows) => (0.5 + rows * share).clamp(0.0, 1.0);
        Color dim(double opacity) => color.withValues(alpha: color.a * opacity);
        final next = strong ? 0.7 : 0.26, far = strong ? 0.55 : 0.07;
        return RawLinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            dim(0),
            dim(far),
            dim(next),
            dim(next),
            dim(1),
            dim(1),
            dim(next),
            dim(next),
            dim(far),
            dim(0),
          ],
          stops: [
            at(-2.6),
            at(-1.7),
            at(-1.2),
            at(-0.72),
            at(-0.42),
            at(0.42),
            at(0.72),
            at(1.2),
            at(1.7),
            at(2.6),
          ],
        ).createShader(rect);
      },
      child: child,
    );
  }
}
