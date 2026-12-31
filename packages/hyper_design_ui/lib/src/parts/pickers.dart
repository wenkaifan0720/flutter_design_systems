import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'choices.dart' show HyperKnob, hyperKnobOn;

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
/// HyperRulerPicker(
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
class HyperRulerPicker extends StatelessWidget {
  /// A ruler from [min] to [max] with [value] in the middle.
  const HyperRulerPicker({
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

  /// Its style, over [HyperThemeData.pickerStyle]: the mark
  /// ([RawStyle.iconColor]), the background, the numbers and the corners.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, HyperTheme.of(context).pickerStyle];
    final rest = HyperPart(context, layers, {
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
                  color: rest.isDisabled || !tick.isMajor ? c.grip : c.mark,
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
            HyperPart(context, layers, {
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

  Widget _strip(HyperPart part, Widget scale, double height) {
    final c = part.colors;
    return HyperPressable(
      minSize: Size.zero,
      child: part.surface(
        HyperFace(
          fill: part.ground.fillColor(c),
          radius: 16,
          smooth: HyperFace.soft,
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
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

/// A dial that is turned to choose a number.
///
/// ```dart
/// HyperDialPicker(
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
class HyperDialPicker extends StatelessWidget {
  /// A dial from [min] to [max], turned to [value].
  const HyperDialPicker({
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

  /// Its style, over [HyperThemeData.pickerStyle]: the knob
  /// ([RawStyle.iconColor]), the background and the numbers.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, HyperTheme.of(context).pickerStyle];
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
        context,
        HyperPart(context, layers, {
          ...details.states,
          if (onChanged == null) WidgetState.disabled,
        }),
        MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
        details,
      ),
    );
  }

  Widget _dial(
    BuildContext context,
    HyperPart part,
    TextScaler scaler,
    RawDialDetails details,
  ) {
    final c = part.colors;
    final off = part.isDisabled;
    final span = details.max - details.min;
    double angleOf(double at) =>
        details.startAngle +
        details.sweepAngle * (span == 0 ? 0 : (at - details.min) / span);
    final ring = size / 2 - _thick / 2;
    final at = details.valueAngle;
    final edge = ring - _thick / 2 - 5;
    final large = part.text(
      part.theme.textTheme.largeTitle.copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      part.ink(c.ink),
    );
    final small = part.theme.textTheme.caption.copyWith(
      color: part.ink(c.inkMuted),
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    // The number in the middle at its widest, and only the figures that stand
    // clear of it: none comes or goes as the knob turns.
    final words = RawWidgetsLocalizations.of(context);
    final number =
        [
              details.label,
              for (final value in [min, min + step, max - step, max])
                format?.call(value, words) ?? words.formatDecimal(value),
            ]
            .map((text) => _sizeOf(context, text, large))
            .reduce((a, b) => a.width > b.width ? a : b);
    final middle = Rect.fromCenter(
      center: Offset(size / 2, size / 2),
      width: math.min(number.width, 2 * edge) + 8,
      height: number.height * math.min(1, 2 * edge / number.width),
    );
    bool isClear(RawScaleTick tick) {
      final figure = _sizeOf(context, tick.label, small, scaler);
      final place = _Inside(angle: angleOf(tick.value), edge: edge);
      return !middle.overlaps(
        place.getPositionForChild(Size.square(size), figure) & figure,
      );
    }

    return SizedBox.square(
      dimension: size,
      child: HyperPressable(
        minSize: Size.zero,
        child: part.surface(
          HyperFace(fill: c.card.withValues(alpha: 0), radius: size / 2),
          rim: false,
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
                    track: part.ground.trackColor(c),
                    value: off ? c.fade(part.accent) : part.accent,
                  ),
                ),
              ),
              Positioned(
                left: size / 2 + math.cos(at) * ring - _thick / 2,
                top: size / 2 + math.sin(at) * ring - _thick / 2,
                width: _thick,
                height: _thick,
                child: Center(
                  child: HyperKnob(
                    grown:
                        !off &&
                        (part.isOver ||
                            part.states.contains(WidgetState.dragged)),
                    color: (part.look.iconColor ?? hyperKnobOn(part))
                        .withValues(alpha: off ? 0.8 : 1),
                  ),
                ),
              ),
              if (size >= 150)
                for (final tick in details.ticks)
                  if (isClear(tick))
                    Positioned.fill(
                      child: CustomSingleChildLayout(
                        delegate: _Inside(
                          angle: angleOf(tick.value),
                          edge: edge,
                        ),
                        child: Text(
                          tick.label,
                          maxLines: 1,
                          softWrap: false,
                          textScaler: scaler,
                          style: small,
                        ),
                      ),
                    ),
              Center(
                child: SizedBox(
                  width: 2 * edge,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: SizedBox(
                      width: number.width,
                      child: Text(
                        details.label,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.visible,
                        textAlign: TextAlign.center,
                        style: large,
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

  // As thick as a slider.
  static const double _thick = 28;

  static Size _sizeOf(
    BuildContext context,
    String text,
    TextStyle style, [
    TextScaler? scaler,
  ]) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: Directionality.of(context),
      textScaler: scaler ?? MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final size = painter.size;
    painter.dispose();
    return size;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: 0.0))
      ..add(DoubleProperty('max', max, defaultValue: 100.0))
      ..add(DoubleProperty('size', size, defaultValue: 180.0))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

// A figure inside the ring: its box stands as far out along [angle] as it can
// with its farthest corner inside [edge].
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
      ..strokeWidth = HyperDialPicker._thick;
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

/// A wheel of a [HyperWheelPicker]: how many rows it has and the text of each.
///
/// {@category Inputs}
typedef HyperWheelColumn = RawPickerColumn;

/// Wheels beside each other that are turned to choose a value, such as hours
/// and minutes.
///
/// ```dart
/// HyperWheelPicker(
///   semanticLabel: 'Remind me after',
///   columns: [
///     HyperWheelColumn(itemCount: 24, itemLabel: (index) => '$index h'),
///     HyperWheelColumn(itemCount: 60, itemLabel: (index) => '$index min'),
///   ],
///   selection: selection,
///   onChanged: (next) => setState(() => selection = next),
/// )
/// ```
///
/// {@category Inputs}
class HyperWheelPicker extends StatelessWidget {
  /// The wheels [columns], turned to [selection].
  const HyperWheelPicker({
    super.key,
    required this.columns,
    required this.selection,
    required this.onChanged,
    this.semanticLabel,
    this.headings,
    this.separators,
    this.visibleItemCount = 5,
    this.isLarge = false,
    this.autofocus = false,
    this.style,
  });

  /// The wheels.
  final List<HyperWheelColumn> columns;

  /// The index of the chosen row of each wheel.
  final List<int> selection;

  /// Called with the chosen rows when a wheel stops; null disables it.
  final ValueChanged<List<int>>? onChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The labels above the wheels, one for each, such as "H" and "M".
  final List<String>? headings;

  /// What is between two wheels, such as a colon: one less than there are
  /// wheels, and null for nothing.
  final List<String?>? separators;

  /// How many rows of a wheel are visible.
  final int visibleItemCount;

  /// Whether the numbers are as large as those of an alarm clock.
  final bool isLarge;

  /// Whether the first wheel takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [HyperThemeData.pickerStyle]: the text.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, HyperTheme.of(context).pickerStyle];
    final rest = HyperPart(context, layers, {
      if (onChanged == null) WidgetState.disabled,
    });
    final c = rest.colors;
    final type = rest.theme.textTheme;
    // Figures are large, and words small enough to be read whole.
    final text = _light(type.display, isLarge ? 55.5 : 39);
    final words = type.largeTitle.copyWith(
      fontSize: isLarge ? 30 : 26,
      height: 1.2,
    );
    final isWords = [
      for (final column in columns)
        column.itemCount > 0 && !_figure.hasMatch(column.itemLabel(0)),
    ];
    // A wheel keeps its rows whole, so past 130 % its figures stay as they are.
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3);
    final row = math.max(
      isLarge ? 55.0 : 45.5,
      scaler.scale(text.fontSize!) * text.height! + 0.5,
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
      itemBuilder: (context, item) => _WheelRow(
        index: item.index,
        row: row,
        loop: columns[item.column].looping
            ? columns[item.column].itemCount
            : null,
        blurs: isLarge && !rest.isStrong,
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              item.label,
              maxLines: 1,
              textScaler: scaler,
              style: rest.text(
                isWords[item.column] ? words : text,
                item.enabled ? rest.ink(c.ink) : c.inkOff,
              ),
            ),
          ),
        ),
      ),
      columnBuilder: (context, details, wheel) => _wheel(
        HyperPart(context, layers, {
          ...details.states,
          if (onChanged == null) WidgetState.disabled,
        }),
        wheel,
        row,
      ),
      layoutBuilder: (context, list) {
        final heads = headings;
        final wheels = Row(
          children: [
            for (final (i, wheel) in list.indexed) ...[
              if (i > 0)
                SizedBox(
                  width: 0,
                  child: switch (separators?.elementAtOrNull(i - 1)) {
                    final mark? => ExcludeSemantics(
                      child: OverflowBox(
                        maxWidth: double.infinity,
                        fit: OverflowBoxFit.deferToChild,
                        child: Text(
                          mark,
                          textScaler: scaler,
                          style: rest.text(
                            type.largeTitle.copyWith(
                              fontSize: text.fontSize! * 0.8,
                              // Its dots stand in the middle of the figures.
                              height: 0.94,
                            ),
                            rest.ink(c.ink),
                          ),
                        ),
                      ),
                    ),
                    null => null,
                  },
                ),
              Expanded(child: wheel),
            ],
          ],
        );
        if (heads == null) return wheels;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: Row(
                children: [
                  for (final head in heads)
                    Expanded(
                      child: Text(
                        head,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        style: type.control.copyWith(color: rest.ink(c.ink)),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 2),
            wheels,
          ],
        );
      },
    );
  }

  // One or two digits, in any script.
  static final RegExp _figure = RegExp(r'^\p{Nd}{1,2}$', unicode: true);

  // Large and thin.
  static TextStyle _light(TextStyle own, double size) => own.copyWith(
    fontSize: size,
    height: 1,
    letterSpacing: 0,
    fontWeight: FontWeight.w300,
    fontVariations: own.fontVariations == null
        ? null
        : const [FontVariation.weight(340)],
  );

  Widget _wheel(HyperPart part, Widget wheel, double row) => Stack(
    alignment: Alignment.center,
    children: [
      _WheelFade(
        row: row,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: wheel,
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: IgnorePointer(
          child: part.surface(
            HyperFace(
              fill: part.colors.card.withValues(alpha: 0),
              radius: 14,
              smooth: HyperFace.soft,
              lineGap: -2.5,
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
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

// A row of a wheel: full size in the middle, smaller the further it is away.
class _WheelRow extends StatelessWidget {
  const _WheelRow({
    required this.index,
    required this.row,
    required this.loop,
    required this.blurs,
    required this.child,
  });

  final int index;
  final double row;

  // How many rows go round, null when the wheel has ends.
  final int? loop;

  // Whether the rows that are almost gone are blurred too.
  final bool blurs;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final position = Scrollable.of(context).position;
    return AnimatedBuilder(
      animation: position,
      builder: (context, child) {
        var away = position.hasPixels ? position.pixels / row - index : 0.0;
        if (loop case final rows?) away -= (away / rows).round() * rows;
        final far = away.abs();
        final size = Transform.scale(
          scale: math.max(1 - 0.115 * far, 0.7),
          child: child,
        );
        if (!blurs) return size;
        final sigma = 2.4 * (far - 1.1).clamp(0.0, 0.9) / 0.9;
        return ImageFiltered(
          enabled: sigma > 0.05,
          imageFilter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
          child: size,
        );
      },
      child: child,
    );
  }
}

// Only the row in the middle is in full ink; its neighbours are faint and the
// ones after them almost gone. A row changes on its way through.
class _WheelFade extends StatelessWidget {
  const _WheelFade({required this.row, required this.child});

  final double row;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final strong = MediaQuery.maybeHighContrastOf(context) ?? false;
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (rect) {
        final share = rect.height <= 0 ? 0.0 : row / rect.height;
        double at(double rows) => (0.5 + rows * share).clamp(0.0, 1.0);
        Color dim(double opacity) =>
            const Color(0xFF000000).withValues(alpha: opacity);
        final next = strong ? 0.7 : 0.26, far = strong ? 0.55 : 0.17;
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
            at(-3),
            at(-2.1),
            at(-1.2),
            at(-0.72),
            at(-0.42),
            at(0.42),
            at(0.72),
            at(1.2),
            at(2.1),
            at(3),
          ],
        ).createShader(rect);
      },
      child: child,
    );
  }
}
