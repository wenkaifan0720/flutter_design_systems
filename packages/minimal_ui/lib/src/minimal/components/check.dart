import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../helpers/field.dart' show MinimalFieldErrorScope;
import '../helpers/styled.dart';
import '../helpers/tap_band.dart';
import '../theme.dart';
import 'pressable.dart';
import '../helpers/pointer_tint.dart';

/// Minimal's checkbox: a 16 px square with small corners that fills with
/// the accent and a drawn tick when [value] is true — a checklist item, an
/// agreement, a row picked for a bulk action. (A task's status glyph — the
/// dashed ring, the half, the filled check — is `MinimalStatusIcon`'s job.)
///
/// It is not [MinimalSwitch]: a switch applies a setting the moment it moves;
/// a check records a choice or a fact. The fill and the tick cross in
/// [MinimalMotion.fast] with no bounce and no scale.
///
/// A null [onChanged] disables it, as Flutter's `Checkbox`: it dims and
/// swallows taps. A tick that is a picture rather than a control (a row
/// that is itself the control, a finished line's tick) is a
/// [MinimalCheckMark]. Give a check that stands without words a [semanticLabel].
/// The hit area pads out to the minimum tap target.
///
/// [style] dresses one check, `components.checkbox` every one, resolved
/// with [WidgetState.selected] when ticked: fill, foreground (the tick),
/// edge or side, overlay and shape (else `shapes.mark`, scaled with
/// [size]). `t.borderWidth` is its edge.
///
/// ```dart
/// MinimalCheckbox(value: done, semanticLabel: 'Meditate', onChanged: (v) => setState(() => done = v))
/// ```
class MinimalCheckbox extends StatelessWidget {
  /// A checkbox showing [value].
  const MinimalCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.size = 16,
    this.semanticLabel,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.invalid = false,
    this.mixed = false,
  });

  /// Whether it is checked.
  final bool value;

  /// Whether it shows mixed instead of [value]: a dash on the filled square,
  /// heard as mixed. A "Select all" over a set some of whose boxes are
  /// checked shows it; a press then hands [onChanged] `!value`.
  final bool mixed;

  /// Reports the new value; null disables the check.
  final ValueChanged<bool>? onChanged;

  /// The square's side; 16 in rows and forms, 20 for a lone agreement.
  final double size;

  /// What is being checked, announced (never printed).
  ///
  /// Leave it null inside a [MinimalFormField]: the field's label names the
  /// control, and a second name would be read twice.
  final String? semanticLabel;

  /// This check's style, over `components.checkbox`.
  /// It reads `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize` and `tapTargetSize`.
  final MinimalStyle? style;

  /// Its focus node, for a caller that moves focus to it (the first
  /// agreement still to tick); null keeps one of its own.
  final FocusNode? focusNode;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  /// Whether its value is wrong (shadcn/ui's `aria-invalid`): its border in
  /// the destructive colour, its focus ring too, and heard as invalid. A
  /// checkbox takes no message of its own; a [MinimalFormField] round it
  /// says what is wrong, and marks it wrong as this does.
  final bool invalid;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final onChanged = this.onChanged;
    final wrong = invalid || MinimalFieldErrorScope.of(context);
    final layers = <MinimalStyle?>[style, t.components.checkbox];
    final rest = RawStyleOf(layers, const {});
    final box = rest.boxSize(Size.square(size));
    return MinimalStillUnderPointer(
      child: MinimalPressable(
        onPressed: onChanged == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                onChanged(!value);
              },
        enabled: onChanged != null,
        shape: _outline(t, rest, box),
        // A bare mark stands on its start keyline, its target growing
        // toward the end (a list row's trailing slot says the end).
        tapAlignment:
            MinimalTapAlignment.maybeOf(context) ??
            AlignmentDirectional.centerStart,
        style: rest.press,
        semanticLabel: semanticLabel,
        checked: value && !mixed,
        mixed: mixed,
        focusNode: focusNode,
        autofocus: autofocus,
        invalid: wrong,
        builder: (context, states) => _CheckFace(
          value: value || mixed,
          mixed: mixed,
          box: box,
          layers: layers,
          states: {...states, if (value || mixed) WidgetState.selected},
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool>('value', value))
      ..add(ObjectFlagProperty<ValueChanged<bool>>.has('onChanged', onChanged))
      ..add(DoubleProperty('size', size, defaultValue: 16))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(FlagProperty('invalid', value: invalid, ifTrue: 'invalid'))
      ..add(FlagProperty('mixed', value: mixed, ifTrue: 'mixed'));
  }
}

/// A checkbox's square and tick as a picture, not a control: a row that is
/// itself the control (a picker's option, a bulk-select row) shows its
/// state with one, and so does a finished line's tick. It renders at full
/// colour, takes no press and no focus, and lets taps through to what holds
/// it; [semanticLabel] announces it. It wears `components.checkbox` as
/// [MinimalCheckbox] does, so the two read as one part.
///
/// ```dart
/// MinimalCheckMark(value: picked)
/// ```
class MinimalCheckMark extends StatelessWidget {
  /// A check mark showing [value].
  const MinimalCheckMark({
    super.key,
    required this.value,
    this.size = 16,
    this.semanticLabel,
    this.style,
  });

  /// Whether it is ticked.
  final bool value;

  /// The square's side.
  final double size;

  /// What it marks, announced (never printed).
  final String? semanticLabel;

  /// This mark's style, over `components.checkbox`.
  /// It reads `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize` and `fixedSize`.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final layers = <MinimalStyle?>[style, t.components.checkbox];
    return Semantics(
      checked: value,
      label: semanticLabel,
      child: _CheckFace(
        value: value,
        box: RawStyleOf(layers, const {}).boxSize(Size.square(size)),
        layers: layers,
        states: {if (value) WidgetState.selected},
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool>('value', value))
      ..add(DoubleProperty('size', size, defaultValue: 16))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// The square's outline in [box]: a layer's `shape` or `borderRadius` as
/// given; else its `corners` (or the own `shapes.mark`) scaled with the
/// square's shorter side, as drawn at 16.
OutlinedBorder _outline(MinimalThemeData t, RawStyleOf so, Size box) =>
    so.shape ??
    so.radiusOutline(t) ??
    minimalScaled(
      minimalCornersOutline(t, so.corners, RawCorner.extraSmall),
      box.shortestSide / 16,
    );

/// The square and its tick for [states]; the fill and the tick cross in
/// [MinimalMotion.fast].
class _CheckFace extends StatelessWidget {
  const _CheckFace({
    required this.value,
    this.mixed = false,
    required this.box,
    required this.layers,
    required this.states,
  });

  final bool value;
  final bool mixed;
  final Size box;
  final List<MinimalStyle?> layers;
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final duration = MinimalMotion.of(context).fast;
    final so = RawStyleOf(layers, states);
    return AnimatedContainer(
      duration: duration,
      curve: MinimalMotion.of(context).curve,
      width: box.width,
      height: box.height,
      decoration: minimalFrame(
        _outline(t, so, box),
        fill: so.backgroundColor ?? (value ? t.primary : t.card),
        // The edge keeps its width in both states so the square never
        // changes size as it fills. Idle, it is the control edge (3:1 on
        // every ground), never a hairline an empty box would vanish into.
        side: so.borderSide(
          states.contains(WidgetState.error)
              ? t.destructive
              : value
              ? t.primary
              : t.input,
          t.borderWidth,
        ),
      ),
      child: AnimatedOpacity(
        opacity: value ? 1 : 0,
        duration: duration,
        curve: MinimalMotion.of(context).curve,
        child: CustomPaint(
          painter: _TickPainter(
            so.foregroundColor ?? t.primaryForeground,
            t.iconStroke,
            mixed: mixed,
          ),
          size: box,
        ),
      ),
    );
  }
}

/// The tick, drawn rather than borrowed so its corner lands where the square
/// needs it at any [MinimalCheckbox.size], stroked at the theme's icon weight.
class _TickPainter extends CustomPainter {
  const _TickPainter(this.color, this.stroke, {this.mixed = false});

  final Color color;
  final double stroke;

  // A dash across the middle (Lucide's minus) instead of the tick.
  final bool mixed;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = mixed
        ? (Path()
            ..moveTo(w * 0.3, h * 0.5)
            ..lineTo(w * 0.7, h * 0.5))
        : (Path()
            ..moveTo(w * 0.26, h * 0.52)
            ..lineTo(w * 0.43, h * 0.68)
            ..lineTo(w * 0.75, h * 0.34));
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        // Lucide's 1.75 stroke is drawn on a 24 grid; a 16 px square wants
        // it at about that weight, so it scales with the side.
        ..strokeWidth = stroke * w / 14
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_TickPainter old) =>
      old.color != color || old.stroke != stroke || old.mixed != mixed;
}
