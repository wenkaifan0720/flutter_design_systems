import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'faint.dart';
import 'glass.dart';
import 'ring.dart';
import 'run.dart';
import 'sizes.dart';
import 'tones.dart';

// The ring when clear: the tertiary label, as a link's chevron in a list.
const _ring = Tones(
  Color(0x4D3C3C43),
  Color(0x4DEBEBF5),
  Color(0xB33C3C43),
  Color(0x8CEBEBF5),
);

// Held down: the ring and the disc take some of the ink, as a row of a list does.
const _held = Tones(
  Color(0x1F000000),
  Color(0x29FFFFFF),
  Color(0x29000000),
  Color(0x33FFFFFF),
);

/// How a [GlassCheckCircle] shows that it is checked.
enum GlassCheckCircleStyle {
  /// A disc of the accent with a white checkmark, as iOS marks a row chosen while a list is edited (Mail, Files): for choosing rows.
  selection,

  /// A ring of the accent round a dot of it, as Reminders marks a task done: for completing things. A done row's words go to the secondary
  /// label, as Reminders' do.
  completion,
}

/// A round check: a grey ring when clear; when checked, as its [style] says, a disc in the accent colour with a white checkmark, as iOS
/// marks a row chosen while a list is edited, or a ring and a dot of the accent, as Reminders marks a task done.
///
/// The circle is 22 points across at the usual size of text and grows with it; a tap anywhere in its 44-point square, or Space, turns it.
/// As it is checked the disc grows out of its middle and the checkmark comes with it, at once with less motion. With [onChanged] null it
/// can't be used and is faint. A screen reader hears a checkbox named [semanticLabel].
///
/// ```dart
/// GlassListRow(
///   leading: GlassCheckCircle(value: done, onChanged: (next) => setState(() => done = next), semanticLabel: 'Done'),
///   title: const Text('Proof the studio map'),
/// )
/// ```
class GlassCheckCircle extends StatelessWidget {
  /// Creates a round check.
  const GlassCheckCircle({
    super.key,
    required this.value,
    required this.onChanged,
    this.style = GlassCheckCircleStyle.selection,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.brightness,
  });

  /// Whether it is checked.
  final bool value;

  /// Called with the new value when it is tapped. Null: it can't be used.
  final ValueChanged<bool>? onChanged;

  /// How it shows that it is checked: chosen, or done.
  final GlassCheckCircleStyle style;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// How wide the circle is at the usual size of text, in points; 17 where the parts have a Mac's sizes ([GlassDevice]).
  static const diameter = 22.0;

  // Apple's circle against the size of body text: in step with it up to 23 points (22 at 17); at the accessibility sizes, 28 to 53 points of
  // body text, a step of its own at each.
  static const _large = [
    (23.0, 22.0 * 23 / 17),
    (28.0, 28.4),
    (33.0, 33.3),
    (40.0, 32.0),
    (47.0, 37.6),
    (53.0, 41.8),
  ];

  // How wide the circle is beside body text [body] points high.
  static double _acrossFor(double body) {
    if (body <= _large.first.$1) return diameter * body / 17;
    for (var i = 1; i < _large.length; i++) {
      final (b0, d0) = _large[i - 1];
      final (b1, d1) = _large[i];
      if (body <= b1) return d0 + (d1 - d0) * (body - b0) / (b1 - b0);
    }
    return _large.last.$2;
  }

  // The room for the keyboard's ring round the disc, in points.
  static const _clear = 4.0;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged, sizes = Sizes.of(context);
    final size = CheckFace.acrossOf(context);
    return RawButton(
      onPressed: onChanged == null ? null : () => onChanged(!value),
      role: RawButtonRole.checkbox,
      checked: value,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      builder: (context, states, _) => Faint(
        off: onChanged == null,
        child: RawTapTargetPadding(
          minSize: Size.square(sizes.checkRoom),
          child: SizedBox.square(
            dimension: size + 2 * _clear,
            // The ring lies round the disc, clear of it: drawn on the disc it would vanish into the accent.
            child: Ring(
              shown: states.contains(WidgetState.focused),
              lap: _clear,
              child: Padding(
                padding: const EdgeInsets.all(_clear),
                child: CheckFace(
                  value: value,
                  style: style,
                  held: states.contains(WidgetState.pressed),
                  brightness: brightness,
                ),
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
      ..add(
        FlagProperty(
          'value',
          value: value,
          ifTrue: 'checked',
          ifFalse: 'clear',
        ),
      )
      ..add(
        EnumProperty(
          'style',
          style,
          defaultValue: GlassCheckCircleStyle.selection,
        ),
      )
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// The circle of a [GlassCheckCircle] alone, for a row that is itself what one taps. Not exported.
class CheckFace extends StatelessWidget {
  /// Draws it checked or clear.
  const CheckFace({
    super.key,
    required this.value,
    this.style = GlassCheckCircleStyle.selection,
    this.held = false,
    this.onAccent = false,
    this.brightness,
  });

  /// Whether it is checked.
  final bool value;

  /// How it shows that it is checked.
  final GlassCheckCircleStyle style;

  /// Whether it is held down.
  final bool held;

  /// Whether it lies on the accent: checked it is white there, its checkmark in the accent.
  final bool onAccent;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// How wide it is at [context]'s size of text.
  static double acrossOf(BuildContext context) =>
      GlassCheckCircle._acrossFor(MediaQuery.textScalerOf(context).scale(17)) *
      Sizes.of(context).check /
      GlassCheckCircle.diameter;

  @override
  Widget build(BuildContext context) => TonesChange(
    brightness: brightness,
    builder: (context, dark, strong) => Eased(
      to: value ? 1 : 0,
      seconds: Moves.of(context) == Moves.none ? 0 : .2,
      curve: Curves.easeOut,
      builder: (context, on, _) => CustomPaint(
        size: Size.square(acrossOf(context)),
        painter: _CirclePainter(
          on: on,
          done: style == GlassCheckCircleStyle.completion,
          ring: _ring.at(dark, strong),
          fill: onAccent ? _white : controlTone(context, dark, strong),
          check: onAccent ? controlTone(context, dark, strong) : _white,
          held: held ? _held.at(dark, strong) : null,
        ),
      ),
    ),
  );
}

const _white = Color(0xFFFFFFFF);

class _CirclePainter extends CustomPainter {
  const _CirclePainter({
    required this.on,
    required this.done,
    required this.ring,
    required this.fill,
    required this.check,
    this.held,
  });

  // From 0 (clear) to 1 (checked).
  final double on;
  // Reminders' ring and dot, rather than a disc and a checkmark.
  final bool done;
  final Color ring, fill, check;
  final Color? held;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width, middle = size.center(Offset.zero), r = s / 2;
    final disc = clampDouble(on, 0, 1);
    if (done) {
      // Measured from Reminders at 22 points: a ring 1.8 wide, grey turning to the accent, round a dot 15.3 across that grows from the middle.
      final line = .082 * s;
      canvas.drawCircle(
        middle,
        r - line / 2,
        Paint()
          ..color = Color.lerp(ring, fill, disc)!
          ..style = PaintingStyle.stroke
          ..strokeWidth = line,
      );
      if (disc > 0) {
        canvas.drawCircle(middle, .348 * s * disc, Paint()..color = fill);
      }
      if (held case final held?) {
        canvas.drawCircle(middle, r, Paint()..color = held);
      }
      return;
    }
    final line = s / 14.7;
    if (disc < 1) {
      canvas.drawCircle(
        middle,
        r - line / 2,
        Paint()
          ..color = ring
          ..style = PaintingStyle.stroke
          ..strokeWidth = line,
      );
    }
    if (disc > 0) canvas.drawCircle(middle, r * disc, Paint()..color = fill);
    if (held case final held?) {
      canvas.drawCircle(middle, r, Paint()..color = held);
    }
    final mark = clampDouble((on - .35) / .65, 0, 1);
    if (mark == 0) return;
    // The checkmark of a list's chosen row, white, measured on UIKit's and SwiftUI's (iOS 27.2); drawn the same way round in either reading
    // direction.
    final path = Path()
      ..moveTo(middle.dx - .202 * s, middle.dy + .037 * s)
      ..lineTo(middle.dx - .055 * s, middle.dy + .212 * s)
      ..lineTo(middle.dx + .197 * s, middle.dy - .182 * s);
    canvas.drawPath(
      path,
      Paint()
        ..color = check.withValues(alpha: check.a * mark)
        ..style = PaintingStyle.stroke
        ..strokeWidth = .068 * s
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_CirclePainter old) =>
      old.on != on ||
      old.done != done ||
      old.ring != ring ||
      old.fill != fill ||
      old.check != check ||
      old.held != held;
}
