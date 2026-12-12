/// Cyberdeck's choices: a cut [CyberdeckCheckbox] (and
/// [CyberdeckCheckboxGroup]), a diamond
/// [CyberdeckRadio] (and [CyberdeckRadioGroup]), a cut [CyberdeckSwitch]
/// whose thumb carries grip ticks, a [CyberdeckChip] that inverts when
/// chosen, and a [CyberdeckSegmentedButton] whose chosen cell is an inverted
/// block that slides; with the rows a switch or a checkbox ends.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cut.dart';
import 'error_field.dart';
import 'frame.dart';
import 'group_radio.dart';
import 'inputs.dart' show CyberdeckFormField;
import 'label.dart';
import 'theme.dart';

// How much a small toggle shrinks under a press.
const double _pressScale = 0.9;

// A choice's body fades as one surface. Paint a supplied rim separately so its
// explicit disabled colour can print at full strength.
Widget _choiceFade(
  Set<WidgetState> states,
  RawStyleOf style,
  OutlinedBorder border,
  Color edge,
  double width,
  Duration duration,
  Curve curve,
  Widget face,
) {
  final disabled = states.contains(WidgetState.disabled);
  final faded = AnimatedOpacity(
    opacity: disabled ? cyberdeckDisabledOpacity : 1,
    duration: duration,
    curve: curve,
    child: face,
  );
  if (style.side == null && style.sideColor == null) return faded;
  final rim = (style.side ?? BorderSide(width: width)).copyWith(color: edge);
  return Stack(
    fit: StackFit.passthrough,
    children: [
      faded,
      if (disabled)
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: ShapeDecoration(shape: border.copyWith(side: rim)),
            ),
          ),
        ),
    ],
  );
}

Widget _small(
  BuildContext context,
  Set<WidgetState> states,
  RawStyleOf style,
  OutlinedBorder border,
  Color edge,
  double width,
  Widget face,
) {
  final span = CyberdeckMotion.of(context).state;
  final duration = RawMotion.durationOf(span), curve = RawMotion.curveOf(span);
  return AnimatedScale(
    scale: states.contains(WidgetState.pressed) ? _pressScale : 1,
    duration: duration,
    curve: curve,
    child: _choiceFade(
      states,
      style,
      border,
      edge,
      width,
      duration,
      curve,
      face,
    ),
  );
}

/// A checkbox: a 22 px block with its corners cut. Checked, it fills with
/// the fill text colour and carries a square-capped tick; [tristate] adds a dash
/// for a mixed value. The keyboard's focus puts pips on two opposite
/// corners. Reads [CyberdeckThemeData.checkboxStyle] (`fill`, `edge`,
/// `foreground` for the tick, `shape`).
///
/// ```dart
/// CyberdeckCheckbox(value: lent, onChanged: (v) => setState(() => lent = v!), semanticLabel: 'Lent out')
/// ```
class CyberdeckCheckbox extends StatelessWidget {
  /// A checkbox showing [value].
  const CyberdeckCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.tristate = false,
    this.isError = false,
    this.semanticLabel,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
  }) : assert(tristate || value != null);

  /// Whether it is checked; null for a mixed value when [tristate].
  final bool? value;

  /// Called with the next value; null turns it off.
  final ValueChanged<bool?>? onChanged;

  /// Whether a press passes through a mixed value.
  final bool tristate;

  /// Whether it is in error: its line in the danger text colour.
  final bool isError;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Overrides, over [CyberdeckThemeData.checkboxStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `mouseCursor`, `depth`, `shadows`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final CyberdeckStyle? style;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Whether it takes focus when it first appears.
  final bool autofocus;

  /// Its states, to read them or hold one on.
  final WidgetStatesController? statesController;

  bool? get _next => switch (value) {
    false => true,
    true => tristate ? null : false,
    null => false,
  };

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    return RawButton(
      mouseCursor: cyberdeckCursor([
        style,
        CyberdeckTheme.of(context).checkboxStyle,
      ]),
      onPressed: change == null ? null : () => change(_next),
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      checked: value ?? false,
      mixed: tristate && value == null,
      // Its own error, or that of a field round it.
      isError: isError || RawInputDecorator.isErrorOf(context),
      statesController: statesController,
      builder: (context, states, _) => RawTapTargetPadding(
        child: cyberdeckAround(
          CyberdeckCheckIndicator(value: value, states: states, style: style),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool?>('value', value))
      ..add(FlagProperty('tristate', value: tristate, ifTrue: 'tristate'));
  }
}

/// Checkboxes for one question, under one label: a [CyberdeckFormField]'s
/// [labelText] over a box per one of [options], each beside its words with
/// the whole row one target, and the help or the error under them. The
/// set's value is one [Set]. [selectAllLabel] adds a box over the options,
/// a dash while only some are checked, the options set in under it.
/// [direction] [Axis.horizontal] lays them along a row, wrapping.
///
/// Each box is its own Tab stop and Space checks it. The label names the
/// group to a screen reader and the error (else the help) is its hint; in
/// error each box's line turns the danger colour and says it is invalid. A
/// null [onChanged] disables them.
///
/// Reads [style] as [CyberdeckCheckbox] does, over
/// [CyberdeckThemeData.checkboxStyle]; its `textStyle` is the words'.
///
/// ```dart
/// CyberdeckCheckboxGroup<String>(labelText: 'Formats', options: const ['Print', 'Audio'], labelOf: (v) => v, value: formats, onChanged: (next) => setState(() => formats = next))
/// ```
class CyberdeckCheckboxGroup<T> extends StatelessWidget {
  /// A checkbox per one of [options], under one label.
  const CyberdeckCheckboxGroup({
    super.key,
    required this.options,
    required this.labelOf,
    this.value,
    this.initialValue = const {},
    this.onChanged,
    this.isEnabled,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.selectAllLabel,
    this.direction = Axis.vertical,
    this.style,
  });

  /// The options, in order.
  final List<T> options;

  /// Each option's words, beside its box, which a screen reader says too.
  final String Function(T value) labelOf;

  /// The checked options, the caller's; null: its own, from [initialValue].
  final Set<T>? value;

  /// The options checked at first while [value] is null.
  final Set<T> initialValue;

  /// Called with the checked options after a press; null disables the
  /// group.
  final ValueChanged<Set<T>>? onChanged;

  /// Whether one option can be changed; all can when null. One that can't
  /// keeps its state, also under the select-all box's press.
  final bool Function(T value)? isEnabled;

  /// The question the boxes answer, over them.
  final String? labelText;

  /// Help under the boxes.
  final String? helperText;

  /// What is wrong, under the boxes in the danger colour; null while the
  /// answer is fine.
  final String? errorText;

  /// Whether it must be answered.
  final bool required;

  /// The words of a box over the options that checks or clears them all;
  /// null: none.
  final String? selectAllLabel;

  /// Down the page (the default) or along a row.
  final Axis direction;

  /// Overrides for the boxes, over [CyberdeckThemeData.checkboxStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `mouseCursor`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) => CyberdeckFormField(
    labelText: labelText,
    helperText: helperText,
    errorText: errorText,
    required: required,
    enabled: onChanged != null,
    child: RawCheckboxGroup<T>(
      options: options,
      value: value,
      initialValue: initialValue,
      onChanged: onChanged,
      isEnabled: isEnabled,
      builder: (context, group) {
        final rows = [
          for (final item in group.items)
            _GroupCheckRow(
              key: ObjectKey(item.value),
              label: labelOf(item.value),
              value: item.checked,
              onChanged: item.onChanged,
              style: style,
            ),
        ];
        final list = direction == Axis.vertical
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: rows,
              )
            : Wrap(spacing: CyberdeckSpacing.regular, children: rows);
        final all = selectAllLabel;
        if (all == null) return list;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _GroupCheckRow(
              label: all,
              value: group.allChecked,
              onChanged: group.onAllChanged,
              style: style,
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: CyberdeckSpacing.large,
              ),
              child: list,
            ),
          ],
        );
      },
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('options', options))
      ..add(
        ObjectFlagProperty<String Function(T value)>.has('labelOf', labelOf),
      )
      ..add(IterableProperty<T>('value', value, defaultValue: null))
      ..add(
        IterableProperty<T>(
          'initialValue',
          initialValue,
          defaultValue: const {},
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>?>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<bool Function(T value)?>.has('isEnabled', isEnabled),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(
        StringProperty('selectAllLabel', selectAllLabel, defaultValue: null),
      )
      ..add(
        EnumProperty<Axis>('direction', direction, defaultValue: Axis.vertical),
      )
      ..add(
        DiagnosticsProperty<CyberdeckStyle>('style', style, defaultValue: null),
      );
  }
}

// One row of a CyberdeckCheckboxGroup: the box beside its words, the whole
// row one checkbox that takes the tap, the focus and Space.
class _GroupCheckRow extends StatelessWidget {
  const _GroupCheckRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.style,
  });

  final String label;
  final bool? value;
  final ValueChanged<bool>? onChanged;
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final change = onChanged;
    final own = RawStyleOf([style, theme.checkboxStyle], const {}).textStyle;
    return RawButton(
      mouseCursor: cyberdeckCursor([style, theme.checkboxStyle]),
      // Mixed goes to checked.
      onPressed: change == null ? null : () => change(value != true),
      role: RawButtonRole.checkbox,
      checked: value ?? false,
      mixed: value == null,
      isError: RawInputDecorator.isErrorOf(context),
      semanticLabel: label,
      excludeSemantics: true,
      builder: (context, states, _) => ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: CyberdeckMetrics.controlHeight,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            cyberdeckAround(
              CyberdeckCheckIndicator(
                value: value,
                states: states,
                style: style,
              ),
            ),
            const SizedBox(width: CyberdeckSpacing.small),
            Flexible(
              child: Text(
                label,
                style: cyberdeckTextOf(
                  theme.textTheme.body.copyWith(
                    color: states.contains(WidgetState.disabled)
                        ? theme.colors.textFaint
                        : theme.colors.text,
                  ),
                  own,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A checkbox's surface for [states], for a row that is a checkbox (a list
/// row, a table's row) to draw at its end.
class CyberdeckCheckIndicator extends StatelessWidget {
  /// The surface of a checkbox showing [value].
  const CyberdeckCheckIndicator({
    super.key,
    required this.value,
    required this.states,
    this.style,
  });

  /// Checked, unchecked or mixed (null).
  final bool? value;

  /// The states it is drawn in.
  final Set<WidgetState> states;

  /// Overrides, over [CyberdeckThemeData.checkboxStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `depth`, `shadows`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.checkboxStyle], states);
    final on = value != false;
    final base = on ? c.fill : c.well;
    final error = states.contains(WidgetState.error);
    final hovered = states.contains(WidgetState.hovered);
    final pressed = states.contains(WidgetState.pressed);
    final (:border, :defaultCut) = cyberdeckCut(
      theme,
      RawCorner.extraSmall,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    final fill =
        layered.backgroundColor ??
        cyberdeckStateFill(
          layered,
          states,
          rest: base,
          stated: pressed
              ? (on
                    ? cyberdeckMix(
                        base,
                        const Color(0xFF000000),
                        base.computeLuminance() > 0.25 ? 0.12 : 0.18,
                      )
                    : cyberdeckOver(base, c.text, 0.18))
              : hovered
              ? cyberdeckOver(base, on ? c.onFill : c.text, 0.09)
              : base,
        );
    final edge = cyberdeckStateEdge(
      layered,
      (error
          ? c.danger
          : pressed
          ? (on ? c.focus : c.line)
          : (on ? c.fillEdge : c.edge)),
    );
    final mark = layered.foregroundColor ?? c.onFill;
    final duration = RawMotion.durationOf(
      CyberdeckMotion.of(context, own: layered.motion).toggle,
    );
    final curve = RawMotion.curveOf(
      CyberdeckMotion.of(context, own: layered.motion).toggle,
    );
    final dir = Directionality.of(context);
    final clampInk = error
        ? c.danger
        : (pressed ? c.line : cyberdeckRailColor(c));
    final rimWidth =
        layered.side?.width ??
        (pressed
            ? theme.stroke * 1.75
            : (error || on ? theme.stroke * 1.5 : theme.stroke * 1.25));
    final separateRim =
        states.contains(WidgetState.disabled) &&
        (layered.side != null || layered.sideColor != null);
    return CyberdeckPips(
      shown: states.contains(WidgetState.focused),
      color: c.focus,
      border: border,
      spec: CyberdeckPipSpec.checkbox(defaultCut),
      child: _small(
        context,
        states,
        layered,
        border,
        edge,
        rimWidth,
        SizedBox.fromSize(
          size: cyberdeckIndicatorSize(
            layered,
            Size.square(
              layered.minimumSize?.shortestSide ?? CyberdeckMetrics.checkbox,
            ),
          ),
          child: CyberdeckSurface(
            style: layered,
            border: border,
            fill: fill,
            edge: separateRim ? const Color(0x00000000) : edge,
            width: rimWidth,
            foreground: mark,
            duration: duration,
            curve: curve,
            builder: (context, fg) => CustomPaint(
              foregroundPainter: on
                  ? null
                  : CyberdeckCornerClampsPainter(
                      border: border,
                      color: clampInk,
                      direction: dir,
                      strokeWidth: 1.75,
                      wing: 1.5,
                      inset: 0.75,
                    ),
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: on ? 1 : 0),
                duration: duration,
                curve: curve,
                builder: (context, t, _) => CustomPaint(
                  painter: _TickPainter(
                    color: fg,
                    coreColor: error ? c.danger : c.edge,
                    progress: t,
                    mixed: value == null,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TickPainter extends CustomPainter {
  const _TickPainter({
    required this.color,
    required this.coreColor,
    required this.progress,
    required this.mixed,
  });

  final Color color;
  final Color coreColor;
  final double progress;
  final bool mixed;

  @override
  void paint(Canvas canvas, Size size) {
    // On a face the app draws oblong, the tick keeps its square, centred.
    final square = size.shortestSide;
    final s = square / CyberdeckMetrics.checkbox;
    if (size.width != size.height) {
      canvas.translate((size.width - square) / 2, (size.height - square) / 2);
    }
    if (progress < 0.5) {
      // Tiny armed center diamond in the unchecked well so it never reads as a plain box.
      paintCyberdeckDiamond(
        canvas,
        Offset(square / 2, square / 2),
        2.1 * s,
        Paint()
          ..color = coreColor.withValues(
            alpha: coreColor.a * (1 - progress * 2),
          ),
      );
    }
    if (progress <= 0) return;
    final paint = Paint()
      ..color = color.withValues(alpha: color.a * progress)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.4 * s
      ..strokeCap = StrokeCap.square
      ..strokeJoin = StrokeJoin.miter;
    if (mixed) {
      canvas.drawLine(Offset(6 * s, 11 * s), Offset(16 * s, 11 * s), paint);
      return;
    }
    canvas.drawPath(
      Path()
        ..moveTo(5.8 * s, 11.4 * s)
        ..lineTo(9.4 * s, 15 * s)
        ..lineTo(16.4 * s, 7.4 * s),
      paint,
    );
  }

  @override
  bool shouldRepaint(_TickPainter old) =>
      old.color != color ||
      old.coreColor != coreColor ||
      old.progress != progress ||
      old.mixed != mixed;
}

/// A radio: a diamond, a 24 px box's corners cut to its middle. Chosen, its
/// line takes the fill text colour and a smaller diamond stands in it. The
/// keyboard's focus puts four pips round it, one facing each side. Reads
/// [CyberdeckThemeData.radioStyle] (`fill`, `edge`, `foreground` for the
/// stone). Its diamond has fixed corners, outside the theme's corner freedom.
///
/// Most screens want [CyberdeckRadioGroup], whose radios are one Tab stop
/// that the arrows move through; this one stands alone, a button that
/// chooses [value].
///
/// ```dart
/// CyberdeckRadio<String>(value: 'paper', groupValue: format, onChanged: setFormat, semanticLabel: 'Paper')
/// ```
class CyberdeckRadio<T> extends StatelessWidget {
  /// A radio for [value].
  const CyberdeckRadio({
    super.key,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    this.semanticLabel,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
  });

  /// What choosing it chooses.
  final T value;

  /// The chosen value.
  final T? groupValue;

  /// Called with [value] when it is chosen; null turns it off.
  final ValueChanged<T>? onChanged;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Overrides, over [CyberdeckThemeData.radioStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `mouseCursor`, `depth`, `shadows`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final CyberdeckStyle? style;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Whether it takes focus when it first appears.
  final bool autofocus;

  /// Its states, to read them or hold one on.
  final WidgetStatesController? statesController;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    final chosen = value == groupValue;
    return RawButton(
      mouseCursor: cyberdeckCursor([
        style,
        CyberdeckTheme.of(context).radioStyle,
      ]),
      onPressed: change == null ? null : () => change(value),
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      checked: chosen,
      role: RawButtonRole.radio,
      selected: chosen,
      statesController: statesController,
      builder: (context, states, _) => RawTapTargetPadding(
        child: cyberdeckAround(
          CyberdeckRadioIndicator(states: states, style: style),
        ),
      ),
    );
  }
}

/// A radio's surface for [states] (chosen when they hold
/// [WidgetState.selected]), for a row that is a radio to draw.
class CyberdeckRadioIndicator extends StatelessWidget {
  /// A radio's surface.
  const CyberdeckRadioIndicator({super.key, required this.states, this.style});

  /// The states it is drawn in.
  final Set<WidgetState> states;

  /// Overrides, over [CyberdeckThemeData.radioStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `depth`, `shadows`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.radioStyle], states);
    final on = states.contains(WidgetState.selected);
    final night = c.brightness == Brightness.dark;
    final hovered = states.contains(WidgetState.hovered);
    final pressed = states.contains(WidgetState.pressed);
    final error = states.contains(WidgetState.error);
    final box = layered.minimumSize?.shortestSide ?? CyberdeckMetrics.radio;
    // The diamond unless the style gives a shape or corners.
    final cut = layered.shape == null && layered.corners == null
        ? null
        : cyberdeckCut(
            theme,
            RawCorner.small,
            corners: layered.corners,
            shape: layered.shape,
            borderRadius: layered.borderRadius,
          );
    final OutlinedBorder border = cut?.border ?? const CyberdeckDiamondBorder();
    final fill =
        layered.backgroundColor ??
        cyberdeckStateFill(
          layered,
          states,
          rest: c.well,
          stated: pressed
              ? cyberdeckOver(c.well, c.text, 0.2)
              : hovered
              ? cyberdeckOver(c.well, c.text, 0.09)
              : c.well,
        );
    final edge = cyberdeckStateEdge(
      layered,
      // In error the rim takes the danger colour, as the checkbox's does.
      (error
          ? c.danger
          : pressed || hovered && !on
          ? c.line
          : on
          ? (night ? c.fill : c.fillEdge)
          : c.edge),
    );
    final stone = layered.foregroundColor ?? (night ? c.fill : c.fillEdge);
    final duration = RawMotion.durationOf(
      CyberdeckMotion.of(context, own: layered.motion).toggle,
    );
    final curve = RawMotion.curveOf(
      CyberdeckMotion.of(context, own: layered.motion).toggle,
    );
    final rimWidth =
        layered.side?.width ??
        (pressed
            ? theme.stroke * 2.25
            : (on ? theme.stroke * 2 : theme.stroke * 1.5));
    final separateRim =
        states.contains(WidgetState.disabled) &&
        (layered.side != null || layered.sideColor != null);
    return CyberdeckPips(
      shown: states.contains(WidgetState.focused),
      color: c.focus,
      border: border,
      // A cut face takes its marks outside, as every cut part does.
      spec: cut == null
          ? CyberdeckPipSpec.radio
          : CyberdeckPipSpec.cut(cut.defaultCut),
      child: _small(
        context,
        states,
        layered,
        border,
        edge,
        rimWidth,
        SizedBox.fromSize(
          size: cyberdeckIndicatorSize(layered, Size.square(box)),
          child: CyberdeckSurface(
            style: layered,
            border: border,
            fill: fill,
            edge: separateRim ? const Color(0x00000000) : edge,
            width: rimWidth,
            foreground: stone,
            duration: duration,
            curve: curve,
            builder: (context, fg) => CustomPaint(
              painter: _RadioReticlePainter(
                color: pressed ? c.line : (on ? cyberdeckRailColor(c) : c.edge),
                selected: on,
              ),
              child: Center(
                child: AnimatedScale(
                  scale: on ? 1 : 0,
                  duration: duration,
                  curve: curve,
                  child: SizedBox.square(
                    dimension: 10,
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        color: fg,
                        shape: const RawCornerBorder(
                          style: RawCornerStyle.bevel,
                          borderRadius: BorderRadius.all(Radius.circular(5)),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A group of radios, each a diamond with its text beside it. Tab reaches
/// the group once, at its choice; the arrows choose the next or the
/// previous. A screen reader hears each row as a radio named by its text.
/// Built on Flutter's `RadioGroup`.
///
/// ```dart
/// CyberdeckRadioGroup<String>(options: const ['Paper', 'Ebook', 'Audio'], groupValue: format, labelOf: (f) => f, onChanged: setFormat)
/// ```
class CyberdeckRadioGroup<T> extends StatelessWidget {
  /// A group over [options].
  const CyberdeckRadioGroup({
    super.key,
    required this.options,
    required this.groupValue,
    required this.labelOf,
    required this.onChanged,
    this.itemBuilder,
    this.isEnabled,
    this.secondaryOf,
    this.direction = Axis.vertical,
    this.semanticLabel,
    this.errorText,
    this.style,
  });

  /// The choices.
  final List<T> options;

  /// The chosen one.
  final T? groupValue;

  /// A choice's words: what a screen reader says and, without
  /// [itemBuilder], what the row shows.
  final String Function(T value) labelOf;

  /// Builds a choice's content beside its radio in its states; [labelOf]'s
  /// words in the body style when null.
  final Widget Function(BuildContext context, T value, Set<WidgetState> states)?
  itemBuilder;

  /// Called with a new choice; null turns the group off.
  final ValueChanged<T>? onChanged;

  /// Whether a choice can be chosen.
  final bool Function(T value)? isEnabled;

  /// What shows after an option's words, as `RadioListTile.secondary` does
  /// (a palette's [CyberdeckPaletteSwatch]); null, or null for an option,
  /// shows nothing. A screen reader hears the text alone.
  ///
  /// ```dart
  /// CyberdeckRadioGroup<RawNamedPalette>(
  ///   options: [CyberdeckThemeData.defaultPalette, ownPalette],
  ///   groupValue: palette,
  ///   labelOf: (p) => p.label,
  ///   secondaryOf: (p) => CyberdeckPaletteSwatch(palette: p),
  ///   onChanged: setPalette,
  /// )
  /// ```
  final Widget? Function(T value)? secondaryOf;

  /// A column of choices, or a row that wraps.
  final Axis direction;

  /// The group's name, for a screen reader.
  final String? semanticLabel;

  /// What is wrong, under the group; it draws each radio in error and each
  /// says it is invalid. A [CyberdeckFormField] in error round it does the
  /// same.
  final String? errorText;

  /// Overrides for the radios, over [CyberdeckThemeData.radioStyle]:
  /// `textStyle` is the text's.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final change = onChanged;
    final radios = RawStyleOf([style, theme.radioStyle], const {});
    final own = radios.textStyle;
    // Each row's padding, the style's when it gives one.
    final pad = radios.padding(Directionality.of(context));
    // In a data frame the rows carry its inset: the radio's edge, not its
    // 40 dp target, stands on it.
    final inset = CyberdeckDataFrameScope.insetOf(context);
    final framed = inset > 0 && direction == Axis.vertical;
    final rows = [
      for (final option in options)
        CyberdeckGroupRadio<T>(
          key: ObjectKey(option),
          value: option,
          enabled: change != null && (isEnabled?.call(option) ?? true),
          label: labelOf(option),
          builder: (context, states) {
            final off = states.contains(WidgetState.disabled);
            final row = ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Row(
                mainAxisSize: direction == Axis.vertical
                    ? MainAxisSize.max
                    : MainAxisSize.min,
                children: [
                  cyberdeckAround(
                    CyberdeckRadioIndicator(states: states, style: style),
                  ),
                  const SizedBox(width: CyberdeckSpacing.tight),
                  Flexible(
                    child: DefaultTextStyle.merge(
                      style: cyberdeckTextOf(
                        theme.textTheme.body.copyWith(
                          color: off
                              ? theme.colors.textFaint
                              : theme.colors.text,
                        ),
                        own,
                      ),
                      child:
                          itemBuilder?.call(context, option, states) ??
                          Text(labelOf(option)),
                    ),
                  ),
                  // Right after the words, not at the row's far end.
                  if (secondaryOf?.call(option) case final secondary?) ...[
                    const SizedBox(width: CyberdeckSpacing.small),
                    ExcludeSemantics(child: secondary),
                  ],
                  if (direction == Axis.horizontal)
                    const SizedBox(width: CyberdeckSpacing.regular),
                ],
              ),
            );
            if (pad != null) return Padding(padding: pad, child: row);
            return framed
                ? Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: math.max(
                        0,
                        inset - (40 - CyberdeckMetrics.radio) / 2,
                      ),
                      end: inset,
                    ),
                    child: row,
                  )
                : row;
          },
        ),
    ];
    final group = CyberdeckGroupRadios<T>(
      value: groupValue,
      onChanged: (v) {
        if (v != null) change?.call(v);
      },
      semanticLabel: semanticLabel,
      child: direction == Axis.vertical
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: rows,
            )
          : Wrap(children: rows),
    );
    // Each radio says the error; the group keeps its own node.
    return cyberdeckErrorField(
      errorText: errorText,
      enabled: change != null,
      mergeSemantics: false,
      child: group,
    );
  }
}

/// A switch: a cut track 54 by 28 holding a cut thumb with three grip
/// ticks. On, the track fills with the fill text colour and the thumb takes its
/// words' text colour, its grip the fill's; the thumb slides in 90 ms. The
/// keyboard's focus puts pips on the track's corners. Reads
/// [CyberdeckThemeData.switchStyle] (`fill` for the track, `foreground` for
/// the thumb, `edge`).
///
/// ```dart
/// CyberdeckSwitch(value: sync, onChanged: (v) => setState(() => sync = v), semanticLabel: 'Sync')
/// ```
class CyberdeckSwitch extends StatelessWidget {
  /// A switch showing [value].
  const CyberdeckSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
  });

  /// Whether it is on.
  final bool value;

  /// Called with the new value; null turns it off.
  final ValueChanged<bool>? onChanged;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Overrides, over [CyberdeckThemeData.switchStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `mouseCursor`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final CyberdeckStyle? style;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Whether it takes focus when it first appears.
  final bool autofocus;

  /// Its states, to read them or hold one on.
  final WidgetStatesController? statesController;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    return RawButton(
      mouseCursor: cyberdeckCursor([
        style,
        CyberdeckTheme.of(context).switchStyle,
      ]),
      onPressed: change == null ? null : () => change(!value),
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      role: RawButtonRole.toggleSwitch,
      checked: value,
      selected: value,
      statesController: statesController,
      builder: (context, states, _) => RawTapTargetPadding(
        child: CyberdeckSwitchIndicator(states: states, style: style),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(FlagProperty('value', value: value, ifTrue: 'on'));
  }
}

/// A switch's surface for [states] (on when they hold [WidgetState.selected]),
/// for a row that is a switch to draw at its end.
class CyberdeckSwitchIndicator extends StatelessWidget {
  /// A switch's surface.
  const CyberdeckSwitchIndicator({super.key, required this.states, this.style});

  /// The states it is drawn in.
  final Set<WidgetState> states;

  /// Overrides, over [CyberdeckThemeData.switchStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `depth`, `shadows`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.switchStyle], states);
    final on = states.contains(WidgetState.selected);
    final hovered = states.contains(WidgetState.hovered);
    final pressed = states.contains(WidgetState.pressed);
    final (border: track, :defaultCut) = cyberdeckCut(
      theme,
      RawCorner.small,
      cut: 7,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    // The thumb's corners follow the track's: its style, and its cut as
    // the theme's step sizes it.
    final thumbBorder = RawCornerBorder(
      style: theme.shapeScheme.corners.style,
      borderRadius: BorderRadius.all(
        Radius.circular(cyberdeckScaledCut(theme, RawCorner.small, 5)),
      ),
    );
    final base = on ? c.fill : c.well;
    final fill =
        layered.backgroundColor ??
        cyberdeckStateFill(
          layered,
          states,
          rest: base,
          stated: pressed
              ? (on
                    ? cyberdeckMix(
                        base,
                        const Color(0xFF000000),
                        base.computeLuminance() > 0.25 ? 0.12 : 0.18,
                      )
                    : cyberdeckOver(base, c.text, 0.18))
              : hovered
              ? cyberdeckOver(base, on ? c.onFill : c.text, 0.09)
              : base,
        );
    final edge = cyberdeckStateEdge(
      layered,
      (pressed ? (on ? c.focus : c.line) : (on ? c.fillEdge : c.edge)),
    );
    final thumb =
        layered.foregroundColor ??
        (on ? c.onFill : (pressed ? c.text : c.textMuted));
    final desiredGrip = on ? c.fill : c.well;
    final trackSize = cyberdeckIndicatorSize(
      layered,
      layered.minimumSize ?? CyberdeckMetrics.switchTrack,
    );
    final duration = RawMotion.durationOf(
      CyberdeckMotion.of(context, own: layered.motion).toggle,
    );
    final curve = RawMotion.curveOf(
      CyberdeckMotion.of(context, own: layered.motion).toggle,
    );
    final rimWidth = layered.side?.width ?? theme.stroke * 1.5;
    final separateRim =
        states.contains(WidgetState.disabled) &&
        (layered.side != null || layered.sideColor != null);
    return CyberdeckPips(
      shown: states.contains(WidgetState.focused),
      color: c.focus,
      border: track,
      spec: CyberdeckPipSpec.cut(defaultCut),
      child: _choiceFade(
        states,
        layered,
        track,
        edge,
        rimWidth,
        duration,
        curve,
        SizedBox.fromSize(
          size: trackSize,
          child: CyberdeckSurface(
            style: layered,
            border: track,
            fill: fill,
            edge: separateRim ? const Color(0x00000000) : edge,
            width: rimWidth,
            foreground: thumb,
            duration: duration,
            curve: curve,
            builder: (context, fg) => CustomPaint(
              painter: _SwitchTrackGlyphsPainter(
                on: on,
                onInk: c.onFill,
                offInk: c.edge,
                direction: Directionality.of(context),
              ),
              foregroundPainter: on
                  ? null
                  : CyberdeckCornerClampsPainter(
                      border: track,
                      color: cyberdeckRailColor(c),
                      direction: Directionality.of(context),
                      strokeWidth: 2,
                      wing: 2.5,
                      inset: 0.75,
                    ),
              child: Padding(
                padding:
                    layered.padding(Directionality.of(context)) ??
                    const EdgeInsets.all(CyberdeckMetrics.inset),
                child: AnimatedAlign(
                  alignment: on
                      ? AlignmentDirectional.centerEnd
                      : AlignmentDirectional.centerStart,
                  duration: duration,
                  curve: curve,
                  child: AnimatedScale(
                    scale: states.contains(WidgetState.pressed) ? 0.92 : 1,
                    duration: RawMotion.durationOf(
                      CyberdeckMotion.of(context, own: layered.motion).state,
                    ),
                    curve: RawMotion.curveOf(
                      CyberdeckMotion.of(context, own: layered.motion).state,
                    ),
                    child: SizedBox.fromSize(
                      // The thumb keeps its share of the track's height.
                      size:
                          CyberdeckMetrics.switchThumb *
                          (trackSize.height /
                              CyberdeckMetrics.switchTrack.height),
                      child: DecoratedBox(
                        decoration: ShapeDecoration(
                          color: fg,
                          shape: thumbBorder,
                        ),
                        child: CustomPaint(painter: _GripPainter(desiredGrip)),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GripPainter extends CustomPainter {
  const _GripPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    // Drawn for the 24 by 20 thumb; a thumb the app sizes scales them.
    final sx = size.width / CyberdeckMetrics.switchThumb.width;
    final sy = size.height / CyberdeckMetrics.switchThumb.height;
    final top = (size.height - 10 * sy) / 2;
    for (final x in const [7.0, 11.0, 15.0]) {
      canvas.drawRect(Rect.fromLTWH(x * sx, top, 1.5 * sx, 10 * sy), paint);
    }
  }

  @override
  bool shouldRepaint(_GripPainter old) => old.color != color;
}

/// A row that is a switch: its [title] (and [subtitle]) and a switch at its
/// end, the whole row taking the press, as Material's SwitchListTile. A screen
/// reader hears one switch named by the row's words.
///
/// ```dart
/// CyberdeckSwitchListTile(title: const Text('Sync to the cloud'), value: sync, onChanged: (v) => setState(() => sync = v))
/// ```
class CyberdeckSwitchListTile extends StatelessWidget {
  /// A switch row reading [title].
  const CyberdeckSwitchListTile({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.leading,
    this.contentPadding,
    this.style,
  });

  /// Overrides for the row, over [CyberdeckThemeData.listTileStyle]: its
  /// fill, `overlay` by state, minimum size, padding and words. The switch
  /// reads [CyberdeckThemeData.switchStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `overlay`, `padding`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`, `iconSize`,
  /// `mouseCursor` and `motion`.
  final CyberdeckStyle? style;

  /// The row's words, usually a [Text]: the switch's name. Drawn in the row's
  /// strong body style.
  final Widget title;

  /// A supporting line under [title], usually a [Text], in the secondary surface.
  final Widget? subtitle;

  /// A glyph at its start.
  final Widget? leading;

  /// The row's padding. Null keeps 8 above and below its text and, in a
  /// `CyberdeckDataFrame`, a list row's 16 in from both sides, clear of the
  /// frame's corner clamps; elsewhere, as among a form's fields, its text
  /// stand on the labels' edge and its control on the fields' end. As
  /// Material's `ListTile.contentPadding`.
  final EdgeInsetsGeometry? contentPadding;

  /// Whether it is on.
  final bool value;

  /// Called with the new value; null turns the row off.
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    return RawButton(
      mouseCursor: cyberdeckCursor([
        style,
        CyberdeckTheme.of(context).listTileStyle,
      ]),
      onPressed: change == null ? null : () => change(!value),
      role: RawButtonRole.toggleSwitch,
      checked: value,
      selected: value,
      builder: (context, states, _) => _ToggleRow(
        states: states,
        title: title,
        subtitle: subtitle,
        leading: leading,
        contentPadding: contentPadding,
        style: style,
        control: CyberdeckSwitchIndicator(states: states),
      ),
    );
  }
}

/// A row that is a checkbox: its [title] (and [subtitle]) and a checkbox at
/// its end, the whole row taking the press, as Material's CheckboxListTile. A
/// screen reader hears one checkbox named by the row's words.
///
/// ```dart
/// CyberdeckCheckboxListTile(title: const Text('Lent out'), value: lent, onChanged: (v) => setState(() => lent = v!))
/// ```
class CyberdeckCheckboxListTile extends StatelessWidget {
  /// A checkbox row reading [title].
  const CyberdeckCheckboxListTile({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.leading,
    this.contentPadding,
    this.style,
  });

  /// Overrides for the row, over [CyberdeckThemeData.listTileStyle]: its
  /// fill, `overlay` by state, minimum size, padding and words. The
  /// checkbox reads [CyberdeckThemeData.checkboxStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `overlay`, `padding`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`, `iconSize`,
  /// `mouseCursor` and `motion`.
  final CyberdeckStyle? style;

  /// The row's words, usually a [Text]: the checkbox's name. Drawn in the
  /// row's strong body style.
  final Widget title;

  /// A supporting line under [title], usually a [Text], in the secondary surface.
  final Widget? subtitle;

  /// A glyph at its start.
  final Widget? leading;

  /// The row's padding. Null keeps 8 above and below its text and, in a
  /// `CyberdeckDataFrame`, a list row's 16 in from both sides, clear of the
  /// frame's corner clamps; elsewhere, as among a form's fields, its text
  /// stand on the labels' edge and its control on the fields' end. As
  /// Material's `ListTile.contentPadding`.
  final EdgeInsetsGeometry? contentPadding;

  /// Whether it is checked.
  final bool value;

  /// Called with the new value; null turns the row off.
  final ValueChanged<bool?>? onChanged;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    return RawButton(
      mouseCursor: cyberdeckCursor([
        style,
        CyberdeckTheme.of(context).listTileStyle,
      ]),
      onPressed: change == null ? null : () => change(!value),
      checked: value,
      builder: (context, states, _) => _ToggleRow(
        states: states,
        title: title,
        subtitle: subtitle,
        leading: leading,
        contentPadding: contentPadding,
        style: style,
        control: CyberdeckCheckIndicator(value: value, states: states),
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.states,
    required this.title,
    required this.subtitle,
    required this.leading,
    required this.contentPadding,
    required this.control,
    this.style,
  });

  final Set<WidgetState> states;
  final Widget title;
  final Widget? subtitle;
  final Widget? leading;
  final EdgeInsetsGeometry? contentPadding;
  final Widget control;
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.listTileStyle], states);
    final off = states.contains(WidgetState.disabled);
    final hovered = states.contains(WidgetState.hovered);
    final rest = layered.backgroundColor ?? c.text.withValues(alpha: 0);
    return AnimatedContainer(
      duration: RawMotion.durationOf(
        CyberdeckMotion.of(context, own: layered.motion).state,
      ),
      curve: RawMotion.curveOf(
        CyberdeckMotion.of(context, own: layered.motion).state,
      ),
      constraints: cyberdeckConstraints(
        layered,
        minHeight: CyberdeckMetrics.rowHeight,
      ),
      color: cyberdeckStateFill(
        layered,
        states,
        rest: rest,
        stated: hovered
            ? Color.alphaBlend(c.text.withValues(alpha: 0.05), rest)
            : rest,
      ),
      padding:
          contentPadding ??
          layered.padding(Directionality.of(context)) ??
          EdgeInsets.symmetric(
            horizontal: CyberdeckDataFrameScope.insetOf(context),
            vertical: CyberdeckSpacing.small,
          ),
      child: Row(
        children: [
          if (leading != null) ...[
            IconTheme.merge(
              data: IconThemeData(
                color: layered.iconColor ?? (off ? c.textFaint : c.textMuted),
                size: layered.iconSize,
              ),
              child: leading!,
            ),
            const SizedBox(width: CyberdeckSpacing.medium),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                DefaultTextStyle.merge(
                  style: cyberdeckTextOf(
                    theme.textTheme.bodyStrong.copyWith(
                      color: off
                          ? c.textFaint
                          : layered.foregroundColor ?? c.text,
                    ),
                    layered.textStyle,
                  ),
                  child: title,
                ),
                if (subtitle != null)
                  DefaultTextStyle.merge(
                    style: theme.textTheme.secondary.copyWith(
                      color: off ? c.textFaint : c.textMuted,
                    ),
                    child: subtitle!,
                  ),
              ],
            ),
          ),
          const SizedBox(width: CyberdeckSpacing.medium),
          control,
        ],
      ),
    );
  }
}

/// A chip: a 32 high cut block in the line's outline that, when [selected],
/// is marked as [CyberdeckThemeData.selection] says (inverted into the fill
/// text colour by default). A filter or a choice among few. Its tap target is the
/// theme's touch target. Reads [CyberdeckThemeData.chipStyle].
///
/// ```dart
/// CyberdeckChip(label: const Text('Unread'), selected: unread, onSelected: (v) => setState(() => unread = v))
/// ```
class CyberdeckChip extends StatelessWidget {
  /// A chip reading [label].
  const CyberdeckChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onSelected,
    this.icon,
    this.style,
    this.focusNode,
    this.statesController,
  });

  /// Its text: usually a `Text`, set in capitals.
  final Widget label;

  /// Whether it is chosen.
  final bool selected;

  /// Called with the new choice; null turns it off.
  final ValueChanged<bool>? onSelected;

  /// A glyph before the text.
  final Widget? icon;

  /// Overrides, over [CyberdeckThemeData.chipStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `mouseCursor`,
  /// `depth`, `shadows`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final CyberdeckStyle? style;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Its states, to read them or hold one on.
  final WidgetStatesController? statesController;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final change = onSelected;
    return RawButton(
      mouseCursor: cyberdeckCursor([style, theme.chipStyle]),
      onPressed: change == null ? null : () => change(!selected),
      focusNode: focusNode,
      selected: selected,
      semanticSelected: selected,
      statesController: statesController,
      builder: (context, states, _) {
        final layered = RawStyleOf([style, theme.chipStyle], states);
        final chosen = states.contains(WidgetState.selected);
        final mark = cyberdeckMarkOf(theme, chosen);
        final on = chosen && mark == null;
        final surface = cyberdeckMarkedFill(theme, mark != null, c.surface);
        final hovered = states.contains(WidgetState.hovered);
        final pressed = states.contains(WidgetState.pressed);
        final off = states.contains(WidgetState.disabled);
        final (:border, :defaultCut) = cyberdeckCut(
          theme,
          RawCorner.small,
          corners: layered.corners,
          shape: layered.shape,
          borderRadius: layered.borderRadius,
        );
        final dir = Directionality.of(context);
        final fill = on
            ? (pressed
                  ? cyberdeckMix(
                      c.fill,
                      const Color(0xFF000000),
                      c.fill.computeLuminance() > 0.25 ? 0.10 : 0.18,
                    )
                  : (hovered
                        ? cyberdeckMix(
                            c.fill,
                            const Color(0xFFFFFFFF),
                            c.fill.computeLuminance() > 0.25 ? 0.10 : 0.08,
                          )
                        : c.fill))
            : (pressed
                  // A press inverts, as an outlined button's does.
                  ? c.focus
                  : (off
                        ? c.disabled
                        : (hovered
                              ? cyberdeckOver(surface, c.line, 0.12)
                              : surface)));
        final pressedOnFocus = c.onFocus;
        return RawTapTargetPadding(
          child: CyberdeckPips(
            shown: states.contains(WidgetState.focused),
            color: c.focus,
            border: border,
            spec: CyberdeckPipSpec.cut(defaultCut),
            child: AnimatedSlide(
              offset: Offset(0, pressed ? 2 / CyberdeckMetrics.chipHeight : 0),
              duration: RawMotion.durationOf(
                CyberdeckMotion.of(context, own: layered.motion).state,
              ),
              curve: RawMotion.curveOf(
                CyberdeckMotion.of(context, own: layered.motion).state,
              ),
              child: ConstrainedBox(
                constraints: cyberdeckConstraints(
                  layered,
                  minHeight: CyberdeckMetrics.chipHeight,
                ),
                child: CyberdeckSurface(
                  style: layered,
                  border: border,
                  fill:
                      layered.backgroundColor ??
                      cyberdeckStateFill(
                        layered,
                        states,
                        rest: on ? c.fill : surface,
                        stated: fill,
                      ),
                  edge: cyberdeckStateEdge(
                    layered,
                    (off
                        ? c.background.withValues(alpha: 0)
                        : (on ? c.fillEdge : (pressed ? c.focus : c.edge))),
                  ),
                  width: off
                      ? 0
                      : layered.side?.width ??
                            (on ? theme.stroke * 1.5 : theme.stroke),
                  foreground:
                      layered.foregroundColor ??
                      (off
                          ? c.textFaint
                          : (on
                                ? c.onFill
                                : (pressed ? pressedOnFocus : c.text))),
                  duration: RawMotion.durationOf(
                    CyberdeckMotion.of(context, own: layered.motion).state,
                  ),
                  curve: RawMotion.curveOf(
                    CyberdeckMotion.of(context, own: layered.motion).state,
                  ),
                  builder: (context, fg) => CustomPaint(
                    foregroundPainter: off
                        ? CyberdeckDashedBevelPainter(
                            border: border,
                            color: cyberdeckStateEdge(
                              layered,
                              c.textFaint,
                              background: on ? c.background : null,
                            ),
                            strokeWidth: layered.side?.style == BorderStyle.none
                                ? 0
                                : layered.side?.width ?? 1,
                            direction: dir,
                          )
                        : (on
                              ? CyberdeckSideNotchesPainter(
                                  color: fg,
                                  depth: 2.5,
                                  height: 6,
                                  inset: 1,
                                )
                              : mark ??
                                    CyberdeckCornerClampsPainter(
                                      border: border,
                                      color: pressed
                                          ? fg
                                          : cyberdeckRailColor(c),
                                      direction: dir,
                                      strokeWidth: 2,
                                      wing: 3,
                                      inset: 0.75,
                                    )),
                    child: Padding(
                      padding:
                          layered.padding(dir) ??
                          const EdgeInsets.symmetric(
                            horizontal: CyberdeckSpacing.medium,
                          ),
                      child: Center(
                        widthFactor: 1,
                        heightFactor: 1,
                        child: CyberdeckLabel(
                          iconColor: layered.iconColor,
                          color: fg,
                          style: theme.textTheme.labelSmall.merge(
                            layered.textStyle,
                          ),
                          icon:
                              icon ??
                              ExcludeSemantics(
                                child: CustomPaint(
                                  size: const Size.square(7),
                                  painter: _ChipDiamondPainter(
                                    filled: chosen || pressed,
                                    color: on || pressed || off
                                        ? fg
                                        : cyberdeckRailColor(c),
                                  ),
                                ),
                              ),
                          iconSize: layered.iconSize ?? 16,
                          gap: 6,
                          child: label,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// One choice of a [CyberdeckSegmentedButton].
@immutable
class CyberdeckSegment<T> {
  /// A choice standing for [value], reading [label].
  const CyberdeckSegment({
    required this.value,
    required this.label,
    this.icon,
    this.enabled = true,
    this.semanticLabel,
  });

  /// What choosing it chooses.
  final T value;

  /// Its text: a [Text] is set in capitals; any other widget is laid out as
  /// given.
  final Widget label;

  /// What a screen reader calls it: [label]'s words when null.
  final String? semanticLabel;

  /// A glyph before the text.
  final Widget? icon;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A segmented control: a cut frame of equal cells, the chosen one marked as
/// [CyberdeckThemeData.selection] says (by default an inverted block in the
/// fill text colour) that slides to a new choice in 110 ms. One Tab stop; the arrows
/// choose. Reads [CyberdeckThemeData.segmentedButtonStyle]: `fill`, `edge`
/// and `side` are the frame's, `foreground` and `textStyle` the text's,
/// `minimumSize`'s height the control's.
///
/// It carries no label of its own: in a form, put it in a
/// `CyberdeckFormField` (`CyberdeckFormField(labelText: 'Status', child: ...)`)
/// so its label stands as a text field's does.
///
/// ```dart
/// CyberdeckSegmentedButton<String>(segments: const [CyberdeckSegment(value: 'all', label: Text('All')), CyberdeckSegment(value: 'unread', label: Text('Unread'))], value: filter, onChanged: setFilter)
/// ```
class CyberdeckSegmentedButton<T> extends StatelessWidget {
  /// A control over [segments].
  const CyberdeckSegmentedButton({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.style,
  });

  /// The choices, two to five.
  final List<CyberdeckSegment<T>> segments;

  /// The chosen value.
  final T value;

  /// Called with a new choice; null turns the control off.
  final ValueChanged<T>? onChanged;

  /// The control's name, for a screen reader.
  final String? semanticLabel;

  /// Overrides, over [CyberdeckThemeData.segmentedButtonStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize` and `motion`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final change = onChanged;
    final layered = RawStyleOf(
      [style, theme.segmentedButtonStyle],
      {if (change == null) WidgetState.disabled},
    );
    final pad =
        layered.padding(Directionality.of(context)) ??
        const EdgeInsets.symmetric(horizontal: CyberdeckSpacing.tight);
    // A shape the app gives outlines the frame; the cells run concentric
    // inside it, its radius less their inset.
    final frame = cyberdeckBorder(
      theme,
      RawCorner.medium,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    final mark = cyberdeckMarkOf(theme, true);
    final cell = cyberdeckShaped(layered)
        ? cyberdeckInset(
            frame,
            pad.add(
              const EdgeInsets.symmetric(vertical: CyberdeckMetrics.inset),
            ),
          )
        : cyberdeckCut(theme, RawCorner.small, cut: 7).border;
    final n = segments.length;
    final index = segments.indexWhere((s) => s.value == value);
    final x = n <= 1 || index < 0 ? -1.0 : -1 + 2 * index / (n - 1);
    final duration = RawMotion.durationOf(
      CyberdeckMotion.of(context, own: layered.motion).strip,
    );
    final curve = RawMotion.curveOf(
      CyberdeckMotion.of(context, own: layered.motion).strip,
    );
    final height = cyberdeckIndicatorSize(
      layered,
      Size(
        0,
        cyberdeckGrownHeight(
          context,
          layered.minimumSize?.height ?? theme.controlHeight,
        ),
      ),
    ).height;
    return cyberdeckTarget(
      layered,
      CyberdeckGroupRadios<T>(
        value: value,
        onChanged: (v) {
          if (v != null) change?.call(v);
        },
        semanticLabel: semanticLabel,
        child: SizedBox(
          height: height,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: layered.backgroundColor ?? c.well,
              shape: frame.copyWith(
                side: cyberdeckStateSide(layered, c.edge, theme.stroke),
              ),
            ),
            child: Padding(
              // Horizontal tight (4 px) keeps outer segment focus pips strictly
              // inside the outer track frame with zero clamp collision.
              padding: pad,
              child: Stack(
                children: [
                  if (index >= 0)
                    Positioned.fill(
                      top: CyberdeckMetrics.inset,
                      bottom: CyberdeckMetrics.inset,
                      child: AnimatedAlign(
                        alignment: AlignmentDirectional(x, 0),
                        duration: duration,
                        curve: curve,
                        child: FractionallySizedBox(
                          widthFactor: 1 / n,
                          heightFactor: 1,
                          child: mark != null
                              ? DecoratedBox(
                                  decoration: ShapeDecoration(
                                    color: cyberdeckMarkedFill(
                                      theme,
                                      true,
                                      c.well.withValues(alpha: 0),
                                    ),
                                    shape: cell,
                                  ),
                                  child: CustomPaint(painter: mark),
                                )
                              : DecoratedBox(
                                  decoration: ShapeDecoration(
                                    color: change == null ? c.disabled : c.fill,
                                    shape: cell.copyWith(
                                      side:
                                          c.brightness == Brightness.light &&
                                              change != null
                                          ? BorderSide(
                                              color: c.fillEdge,
                                              width: theme.stroke * 1.25,
                                            )
                                          : BorderSide.none,
                                    ),
                                  ),
                                  child: change == null
                                      ? null
                                      : CustomPaint(
                                          painter: CyberdeckSideNotchesPainter(
                                            color: c.onFill,
                                            depth: 2.5,
                                            height: 6,
                                            inset: 1,
                                          ),
                                        ),
                                ),
                        ),
                      ),
                    ),
                  Row(
                    children: [
                      for (final (i, s) in segments.indexed)
                        Expanded(
                          child: CyberdeckGroupRadio<T>(
                            key: ObjectKey(s.value),
                            value: s.value,
                            enabled: change != null && s.enabled,
                            label:
                                s.semanticLabel ??
                                cyberdeckSemanticLabelOf(s.label) ??
                                '',
                            builder: (context, states) {
                              final chosen = i == index;
                              final on = chosen && mark == null;
                              final off = states.contains(WidgetState.disabled);
                              final hovered = states.contains(
                                WidgetState.hovered,
                              );
                              final pressed = states.contains(
                                WidgetState.pressed,
                              );
                              final fg = off && !on
                                  ? c.textFaint
                                  : on
                                  ? (change == null ? c.textFaint : c.onFill)
                                  : pressed
                                  ? c.lineText
                                  : layered.foregroundColor ?? c.text;
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: CyberdeckMetrics.inset,
                                ),
                                child: CyberdeckPips(
                                  shown: states.contains(WidgetState.focused),
                                  color: c.focus,
                                  border: cell,
                                  spec: CyberdeckPipSpec.tab,
                                  child: DecoratedBox(
                                    decoration: ShapeDecoration(
                                      color: cyberdeckOverlay(
                                        layered.at(states),
                                        states,
                                        hovered && !on
                                            ? c.text.withValues(alpha: 0.09)
                                            : c.text.withValues(alpha: 0),
                                      ),
                                      shape: off
                                          ? cyberdeckAppBorder(
                                              cell,
                                              layered.at(states),
                                              theme.stroke,
                                            )
                                          : cell,
                                    ),
                                    child: Center(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: CyberdeckSpacing.small,
                                        ),
                                        child: CyberdeckLabel(
                                          iconColor: layered.iconColor,
                                          color: fg,
                                          style: cyberdeckTextOf(
                                            theme.textTheme.labelSmall,
                                            layered.textStyle,
                                          ),
                                          icon: s.icon,
                                          iconSize: layered.iconSize ?? 16,
                                          gap: 6,
                                          child: s.label,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RadioReticlePainter extends CustomPainter {
  const _RadioReticlePainter({required this.color, required this.selected});

  final Color color;
  final bool selected;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.square;
    // Four tiny symmetric cardinal reticle ticks inside the diamond vertices.
    const t = 2.4;
    canvas
      ..drawLine(Offset(cx, 2.2), Offset(cx, 2.2 + t), paint)
      ..drawLine(
        Offset(cx, size.height - 2.2),
        Offset(cx, size.height - 2.2 - t),
        paint,
      )
      ..drawLine(Offset(2.2, cy), Offset(2.2 + t, cy), paint)
      ..drawLine(
        Offset(size.width - 2.2, cy),
        Offset(size.width - 2.2 - t, cy),
        paint,
      );
    if (!selected) {
      paintCyberdeckDiamond(
        canvas,
        Offset(cx, cy),
        1.8,
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_RadioReticlePainter old) =>
      old.color != color || old.selected != selected;
}

class _SwitchTrackGlyphsPainter extends CustomPainter {
  const _SwitchTrackGlyphsPainter({
    required this.on,
    required this.onInk,
    required this.offInk,
    required this.direction,
  });

  final bool on;
  final Color onInk;
  final Color offInk;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final rtl = direction == TextDirection.rtl;
    final cy = size.height / 2;
    final startX = rtl ? size.width - 13.5 : 13.5;
    final endX = rtl ? 13.5 : size.width - 13.5;
    if (on) {
      // Crisp hardware power-bar "I" in the open start half.
      canvas.drawRect(
        Rect.fromCenter(center: Offset(startX, cy), width: 2, height: 10),
        Paint()..color = onInk,
      );
    } else {
      // Crisp hollow diamond "◇" in the open end half.
      paintCyberdeckDiamond(
        canvas,
        Offset(endX, cy),
        3.5,
        Paint()
          ..color = offInk
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
  }

  @override
  bool shouldRepaint(_SwitchTrackGlyphsPainter old) =>
      old.on != on ||
      old.onInk != onInk ||
      old.offInk != offInk ||
      old.direction != direction;
}

class _ChipDiamondPainter extends CustomPainter {
  const _ChipDiamondPainter({required this.filled, required this.color});

  final bool filled;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = filled ? PaintingStyle.fill : PaintingStyle.stroke
      ..strokeWidth = 1.5;
    paintCyberdeckDiamond(
      canvas,
      Offset(size.width / 2, size.height / 2),
      filled ? 3.2 : 2.8,
      paint,
    );
  }

  @override
  bool shouldRepaint(_ChipDiamondPainter old) =>
      old.filled != filled || old.color != color;
}

/// A palette as a settings choice shows it: a small cut plate holding the
/// palette's text colours in dark mode or in light mode (the fill text colour first and widest, then the
/// line and the mark), edged and ruled in the text colour of the text around it, so
/// every text colour shows on any background those words read on: a screen in dark mode or
/// in light mode, a chosen row's fill block. Sized for a radio group's
/// [CyberdeckRadioGroup.secondaryOf], a menu row or a segment ([size], 40 by
/// 16). Silent to a screen reader: the row names the palette.
///
/// ```dart
/// CyberdeckRadioGroup<RawNamedPalette>(options: [CyberdeckThemeData.defaultPalette, ownPalette], groupValue: palette, labelOf: (p) => p.label, secondaryOf: (p) => CyberdeckPaletteSwatch(palette: p), onChanged: (p) => setState(() => palette = p))
/// ```
class CyberdeckPaletteSwatch extends StatelessWidget {
  /// A swatch of [palette]'s text colours.
  const CyberdeckPaletteSwatch({
    super.key,
    required this.palette,
    this.brightness,
    this.style,
  });

  /// Overrides: `edge` or `side` is the outline and the rules between
  /// text colours, `shape` and `corners` the outline's, `minimumSize` its size.
  ///
  /// `textStyle` doesn't apply: a swatch shows no words; its edge takes the text colour
  /// of the text beside it.
  ///
  /// Reads only `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `minimumSize`, `maximumSize` and `fixedSize`.
  final CyberdeckStyle? style;

  /// The palette shown.
  final RawNamedPalette palette;

  /// Which surface of [palette] to show; null for the theme's (the one the app
  /// shows now).
  final Brightness? brightness;

  /// The swatch's size: 40 by 16, a line of a row's words high.
  static const Size size = Size(40, 16);

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final inks = palette.swatchesFor(brightness ?? c.brightness);
    final layered = RawStyleOf([style], const {});
    final edge =
        layered.side?.color ??
        layered.sideColor ??
        DefaultTextStyle.of(context).style.color ??
        c.text;
    final border = cyberdeckBorder(
      theme,
      RawCorner.extraSmall,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    final rule = layered.side?.width ?? theme.stroke;
    return ExcludeSemantics(
      child: SizedBox.fromSize(
        size: cyberdeckIndicatorSize(layered, layered.minimumSize ?? size),
        child: ClipPath(
          clipper: ShapeBorderClipper(
            shape: border,
            textDirection: Directionality.of(context),
          ),
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: ShapeDecoration(
              shape: border.copyWith(
                side: BorderSide(color: edge, width: rule),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, ink) in inks.indexed) ...[
                  if (i > 0)
                    SizedBox(
                      width: rule,
                      child: ColoredBox(color: edge),
                    ),
                  Expanded(
                    flex: i == 0 ? 2 : 1,
                    child: ColoredBox(color: ink),
                  ),
                ],
              ],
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
      ..add(StringProperty('palette', palette.id))
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      );
  }
}
