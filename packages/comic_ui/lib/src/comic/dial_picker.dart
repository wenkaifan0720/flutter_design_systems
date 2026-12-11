/// Comic's dial picker: [ComicDialPicker], a value set round an arc, its
/// figure lettered in the middle.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'knobs.dart' show ComicSpace;
import 'parts/lettering.dart' show comicDisplayFor;
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawDialDetails;

/// A value set round an arc, such as a heating's temperature: the slider's
/// inked rail bent round three quarters of a circle, filled to the slider's
/// round knob, the value lettered in the middle ([format]: "21 °C") with
/// [label] under it, and the scale's ends under the arc's.
///
/// A press on the dial moves the knob there and a drag carries it round.
/// The arrow keys step it, Page Up and Page Down by [pageStep], Home and
/// End to the ends; a screen reader hears a slider with [semanticLabel] (or
/// [label]) and the value in [format]'s words. Under the keyboard the knob
/// pops off a print of itself, as the slider's does; inside a field in error
/// the rail's rim and the value take the danger tone. Right to left the
/// scale runs the other way round.
///
/// ```dart
/// ComicDialPicker(value: degrees, min: 10, max: 30, step: 0.5, label: 'Living room', format: (v, l) => '${l.formatDecimal(v)} °C', onChanged: (v) => setState(() => degrees = v))
/// ```
class ComicDialPicker extends StatelessWidget {
  /// A dial picker at [value].
  const ComicDialPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.step = 1,
    this.pageStep,
    this.format,
    this.label,
    this.semanticLabel,
    this.size = 220,
    this.onChangeStart,
    this.onChangeEnd,
    this.focusNode,
    this.autofocus = false,
  });

  /// The value, between [min] and [max].
  final double value;

  /// Called with each new value; null turns the dial off.
  final ValueChanged<double>? onChanged;

  /// The scale's lowest value.
  final double min;

  /// The scale's highest value.
  final double max;

  /// What the arrow keys and a drag move by.
  final double step;

  /// What Page Up and Page Down move by; null: a tenth of the scale.
  final double? pageStep;

  /// The value in words, lettered in the middle and at the arc's ends and
  /// read to a screen reader; null writes the figure alone.
  final String Function(double value, RawWidgetsLocalizations words)? format;

  /// What the value is, lettered under it.
  final String? label;

  /// What the value is, for a screen reader; null: [label].
  final String? semanticLabel;

  /// The dial's side.
  final double size;

  /// Called when a drag or a key starts to change the value.
  final ValueChanged<double>? onChangeStart;

  /// Called when the value settles.
  final ValueChanged<double>? onChangeEnd;

  /// The dial's focus node; null: its own.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first shows.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final l = RawWidgetsLocalizations.of(context);
    String written(double v) => format?.call(v, l) ?? l.formatDecimal(v);
    // It stands at the start of a stretching parent, as a slider's label
    // does, never centred in it.
    return Align(
      alignment: AlignmentDirectional.topStart,
      widthFactor: 1,
      heightFactor: 1,
      child: RawDialPicker(
        value: value,
        onChanged: onChanged,
        min: min,
        max: max,
        step: step,
        pageStep: pageStep,
        format: format,
        semanticLabel: semanticLabel ?? label,
        onChangeStart: onChangeStart,
        onChangeEnd: onChangeEnd,
        focusNode: focusNode,
        autofocus: autofocus,
        builder: (context, d) {
          final states = d.states;
          final enabled = !states.contains(WidgetState.disabled);
          final error = states.contains(WidgetState.error);
          final focused = states.contains(WidgetState.focused);
          final rtl = Directionality.of(context) == TextDirection.rtl;
          // The knob, its ink, its lift and its print stay inside the dial.
          final reach = _knob / 2 + 1 + _lift + t.focus.width + _ink / 2;
          final radius = size / 2 - reach;
          final centre = Offset(size / 2, size / 2);
          final quiet = t.type.body.tabular.copyWith(color: c.textSecondary);
          // An end of the scale lettered in the dial's corner on its side,
          // under the arc's end, as a caption in a panel's corner: the dial
          // starts on its column with its words.
          Widget end(double v) {
            final x = centre + RawGaugeDetails.offsetOf(d.angleOf(v), radius);
            final left = x.dx < centre.dx;
            final width = size / 2 - ComicSpace.tight;
            return Positioned(
              left: left ? 0 : null,
              right: left ? null : 0,
              top: x.dy + _knob / 2 + ComicSpace.tight,
              width: width,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: left ? Alignment.centerLeft : Alignment.centerRight,
                child: Text(written(v), maxLines: 1, style: quiet),
              ),
            );
          }

          return SizedBox.square(
            dimension: size,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // The figures in the middle, shrinking to stay inside the arc.
                Positioned.fill(
                  child: Padding(
                    padding: EdgeInsets.all(size / 2 - radius * 0.62),
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              d.label,
                              maxLines: 1,
                              style: comicDisplayFor(d.label, t.type.section)
                                  .tabular
                                  .copyWith(
                                    color: !enabled
                                        ? c.textSecondary
                                        : error
                                        ? c.tones.danger
                                        : c.text,
                                  ),
                            ),
                            if (label case final words?)
                              Text(words, maxLines: 1, style: quiet),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                end(d.min),
                end(d.max),
                Positioned.fill(
                  child: CustomPaint(
                    painter: _DialInk(
                      details: d,
                      colors: c,
                      radius: radius,
                      rtl: rtl,
                      enabled: enabled,
                      error: error,
                      focused: focused,
                      held: states.contains(WidgetState.pressed),
                      print: t.focus.width,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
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
      ..add(DoubleProperty('step', step, defaultValue: 1.0))
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(DoubleProperty('size', size, defaultValue: 220.0))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<double>?>.has('onChanged', onChanged),
      )
      ..add(DoubleProperty('pageStep', pageStep, defaultValue: null))
      ..add(
        ObjectFlagProperty<
          String Function(double, RawWidgetsLocalizations)?
        >.has('format', format),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<double>?>.has(
          'onChangeStart',
          onChangeStart,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<double>?>.has(
          'onChangeEnd',
          onChangeEnd,
        ),
      )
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

// The knob's side at rest; it grows by 2 under the drag and the keyboard.
const double _knob = 22;

// The rail's width.
const double _rail = 8;

// The knob's inked outline and the rail's rim.
const double _ink = 2.5;
const double _rim = 2;

// How far the knob lifts off its print under the keyboard.
const double _lift = 2;

// The slider's rail bent round, filled to the value, and its knob.
class _DialInk extends CustomPainter {
  _DialInk({
    required this.details,
    required this.colors,
    required this.radius,
    required this.rtl,
    required this.enabled,
    required this.error,
    required this.focused,
    required this.held,
    required this.print,
  });

  final RawDialDetails details;
  final ComicColors colors;
  final double radius;
  final bool rtl, enabled, error, focused, held;
  final double print;

  Path _arc(Offset centre, double from, double sweep) {
    final outer = Rect.fromCircle(center: centre, radius: radius + _rail / 2);
    final inner = Rect.fromCircle(center: centre, radius: radius - _rail / 2);
    return Path()
      ..arcTo(outer, from, sweep, true)
      ..arcTo(inner, from + sweep, -sweep, false)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final d = details, c = colors;
    final centre = Offset(size.width / 2, size.height / 2);
    final paint = Paint();
    final rail = _arc(centre, d.startAngle, d.sweepAngle);
    canvas.drawPath(rail, paint..color = c.track);
    final to = d.valueAngle - d.startAngle;
    if (to.abs() > 0) {
      canvas.save();
      canvas.clipPath(rail);
      canvas.drawPath(
        _arc(centre, d.startAngle, to),
        paint..color = enabled ? c.primaryText : c.textSecondary,
      );
      canvas.restore();
    }
    canvas.drawPath(
      rail,
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = _rim
        ..color = error ? c.tones.danger : c.nightLine,
    );
    final side = held || focused ? _knob + 2 : _knob;
    final at = centre + RawGaugeDetails.offsetOf(d.valueAngle, radius);
    final rest = Rect.fromCenter(center: at, width: side, height: side);
    // Under the keyboard the knob pops off the rail, as the slider's does:
    // it lifts up and to the start off a hard print of itself.
    final endward = rtl ? -1.0 : 1.0;
    if (focused) {
      canvas.drawOval(
        rest.shift(Offset(endward * print, print)),
        paint
          ..style = PaintingStyle.fill
          ..color = c.nightLine,
      );
    }
    final knob = focused ? rest.shift(Offset(-endward * _lift, -_lift)) : rest;
    canvas.drawOval(
      knob,
      paint
        ..style = PaintingStyle.fill
        ..color = enabled ? c.caption : c.inactive,
    );
    canvas.drawOval(
      knob,
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = _ink
        ..color = c.nightLine,
    );
  }

  @override
  bool shouldRepaint(_DialInk old) =>
      old.details != details ||
      old.colors != colors ||
      old.radius != radius ||
      old.rtl != rtl ||
      old.enabled != enabled ||
      old.error != error ||
      old.focused != focused ||
      old.held != held ||
      old.print != print;
}
