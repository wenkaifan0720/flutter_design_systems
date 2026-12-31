/// Checkboxes, radio buttons, switches, chips, tags, segmented buttons and
/// tabs.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'corners.dart';
import 'border.dart';
import 'group_radio.dart';
import 'paint.dart';
import 'plate.dart';
import 'states.dart';
import 'text_field.dart' show LacquerField;
import 'tracking.dart';
import 'theme.dart';

const Color _clear = Color(0x00000000);

/// A checkbox without a label. For a row with one, see
/// [LacquerCheckboxListTile].
///
/// ```dart
/// LacquerCheckbox(value: done, onChanged: (v) => setState(() => done = v!), semanticLabel: 'Finished')
/// ```
class LacquerCheckbox extends StatelessWidget {
  /// A checkbox that is checked when [value] is true.
  const LacquerCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.tristate = false,
    this.semanticLabel,
    this.focusNode,
    this.style,
    this.isError = false,
  });

  /// Whether it is checked. With [tristate], null is partly checked.
  final bool? value;

  /// Called with the new value; null disables it.
  final ValueChanged<bool?>? onChanged;

  /// Whether it can be partly checked too, with the value null.
  final bool tristate;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Its style, over [LacquerThemeData.checkboxStyle], then
  /// [LacquerThemeData.toggleStyle].
  ///
  /// Doesn't use `foregroundColor`, `padding`, `textStyle` and `iconSize`. Also
  /// uses `iconColor` and `sideColor`.
  final LacquerStyle? style;

  /// Whether its value is wrong; it then has the colour of errors.
  ///
  /// For an error text, put a [LacquerField] round it.
  final bool isError;

  bool? get _next => switch (value) {
    false => true,
    true => tristate ? null : false,
    null => false,
  };

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    return RawButton(
      onPressed: change == null ? null : () => change(_next),
      focusNode: focusNode,
      role: RawButtonRole.checkbox,
      checked: value ?? false,
      mixed: value == null,
      semanticLabel: semanticLabel,
      excludeSemantics: true,
      isError: isError || RawInputDecorator.isErrorOf(context),
      builder: (context, states, _) => RawTapTargetPadding(
        child: LacquerCheckIndicator(
          states: states,
          value: value,
          style: style,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool?>('value', value))
      ..add(FlagProperty('isError', value: isError, ifTrue: 'error'));
  }
}

/// The box of a checkbox alone, for a component of your own.
class LacquerCheckIndicator extends StatelessWidget {
  /// A box that shows [value] for [states].
  const LacquerCheckIndicator({
    super.key,
    required this.states,
    required this.value,
    this.style,
  });

  /// The states of the control.
  final Set<WidgetState> states;

  /// Whether it is checked; null is partly checked.
  final bool? value;

  /// Its style, as [LacquerCheckbox.style].
  ///
  /// Doesn't use `foregroundColor`, `padding`, `textStyle` and `iconSize`. Also
  /// uses `iconColor` and `sideColor`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final on = value != false;
    return LacquerStateSprings(
      states: states,
      selected: on,
      builder: (context, v, _) {
        final c = theme.colors;
        final off = states.contains(WidgetState.disabled);
        final dir = Directionality.of(context);
        final layered = RawStyleOf(
          [style, theme.checkboxStyle, theme.toggleStyle],
          {...states, if (on) WidgetState.selected},
        );
        final given =
            layered.shape != null ||
            layered.borderRadius != null ||
            layered.corners != null;
        return SizedBox.fromSize(
          size: lacquerSizeOf(layered, Size.square(theme.metrics.checkbox)),
          child: CustomPaint(
            painter: _CheckPainter(
              colors: c,
              v: v,
              off: off,
              mixed: value == null,
              // The theme's corner, to 5: rounder, a box reads as a radio.
              radius: math.min(theme.shapeScheme.corners.extraSmall, 5),
              outline: given
                  ? lacquerShape(
                      theme,
                      RawCorner.extraSmall,
                      corners: layered.corners,
                      shape: layered.shape,
                      borderRadius: layered.borderRadius,
                    )
                  : null,
              side: lacquerStateSide(layered, theme),
              stroke: theme.stroke,
              edge: _errorEdge(layered, theme) ?? layered.sideColor,
              well: layered.backgroundColor,
              mark: layered.iconColor,
              direction: dir,
              trim: theme.trim,
              sheen: theme.ornament.polish,
            ),
          ),
        );
      },
    );
  }
}

// In error (not off) a choice's bezel takes the danger lacquer, as a field's
// border does (lacquerStateSide), or the colour its style gives at the error
// state; null otherwise.
Color? _errorEdge(RawStyleOf style, LacquerThemeData theme) {
  final states = style.states;
  if (!states.contains(WidgetState.error) ||
      states.contains(WidgetState.disabled)) {
    return null;
  }
  final edge = style.sideColor;
  final rest = style.at({...states}..remove(WidgetState.error));
  if (edge != null && edge != rest.sideColor) return edge;
  return theme.colors.danger;
}

// A choice's well is small: under the pointer its lift goes half as far again
// as a plate's ([lacquerPlateOverlay]'s 8%), to read on a few pixels.
Color _smallLift(Color foreground, LacquerStateValues v) =>
    foreground.withValues(alpha: 0.05 * v.hover * (1 - v.press));

class _CheckPainter extends CustomPainter {
  const _CheckPainter({
    required this.trim,
    required this.sheen,
    required this.colors,
    required this.v,
    required this.off,
    required this.mixed,
    required this.radius,
    required this.stroke,
    required this.edge,
    required this.direction,
    this.outline,
    this.side,
    this.well,
    this.mark,
  });

  final LacquerColors colors;
  final LacquerStateValues v;
  final bool off;
  final bool mixed;
  final double radius;

  /// The outline from the style; null uses [radius] at all four corners.
  final ShapeBorder? outline;

  /// The border from the style, in place of [edge] and [stroke].
  final BorderSide? side;
  final double stroke;
  final Color? edge;
  final Color? well;
  final Color? mark;
  final TextDirection direction;
  final LacquerTrim trim;

  /// How much a press shines, as [LacquerOrnament.polish].
  final double sheen;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final box = (Offset.zero & size).shift(Offset(0, v.press));
    final t = v.select.clamp(0.0, 1.0);
    final s = side;
    final rimWidth = s == null
        ? stroke
        : s.style == BorderStyle.none
        ? 0.0
        : s.width;
    final rim = s != null
        ? s.color
        : off
        ? Color.lerp(c.background, c.text, 0.14)!
        : edge ?? Color.lerp(c.metal, c.metalDark, t)!;
    // A round outline (Lacquer's own, a rounded rectangle, a stadium) is an
    // RRect; any other a path. The well sits concentric inside the rim.
    final shape = outline;
    final rr = shape == null
        ? RRect.fromRectAndRadius(box, Radius.circular(radius))
        : lacquerIsRound(shape)
        ? lacquerCornerRadii(shape, box, direction: direction).toRRect(box)
        : null;
    final inner = rr?.deflate(rimWidth);
    final innerPath = inner != null
        ? (Path()..addRRect(inner))
        : lacquerInside(shape!, box, rimWidth, textDirection: direction);
    void face(Paint paint) => rr != null
        ? canvas.drawRRect(rr, paint)
        : canvas.drawPath(
            shape!.getOuterPath(box, textDirection: direction),
            paint,
          );
    void well(Paint paint) => inner != null
        ? canvas.drawRRect(inner, paint)
        : canvas.drawPath(innerPath, paint);
    if (rimWidth > 0) face(Paint()..color = rim);
    well(Paint()..color = this.well ?? (off ? c.disabled : c.sunk));
    if (!off && t > 0) {
      lacquerPaintBrass(canvas, innerPath, c, t: t);
    }
    if (off && t > 0) {
      well(Paint()..color = c.textDisabled.withValues(alpha: 0.4 * t));
    }
    final lift = lacquerPlateOverlay(v, c.text, metal: c.metal, sheen: sheen);
    if (!off) {
      well(Paint()..color = lift);
      well(Paint()..color = _smallLift(c.text, v));
    }
    lacquerPaintTrim(
      canvas,
      box,
      trim,
      off
          ? c.textDisabled.withValues(alpha: 0.5)
          : Color.lerp(c.metal, c.inlayOnMetal, t)!,
      shape: LacquerTrimShape.pins,
      radius: radius,
      outline: shape,
      direction: direction,
      stroke: stroke,
    );
    lacquerPaintCheck(
      canvas,
      box,
      mark ?? (off ? c.background : const Color(0xFF1A120A)),
      t,
      mixed: mixed,
    );
    // Keyboard focus: the end lines inlaid in the face, brass on the well;
    // on brass, cut through to the well beneath (dark in dark mode, pale in
    // light mode), so they show on brass in every light.
    if (!off) {
      lacquerPaintEndLines(
        canvas,
        box,
        Color.lerp(c.accent, c.sunk, t)!,
        v.focus,
        inset: 3.5,
        reach: 0.4,
      );
    }
  }

  @override
  bool shouldRepaint(_CheckPainter old) =>
      old.colors != colors ||
      old.trim != trim ||
      old.sheen != sheen ||
      old.v.hover != v.hover ||
      old.v.press != v.press ||
      old.v.focus != v.focus ||
      old.v.select != v.select ||
      old.off != off ||
      old.mixed != mixed ||
      old.radius != radius ||
      old.outline != outline ||
      old.side != side ||
      old.edge != edge ||
      old.well != well ||
      old.mark != mark;
}

/// A radio button without a label. For a group with labels, see
/// [LacquerRadioGroup].
///
/// ```dart
/// LacquerRadio<String>(value: 'a4', groupValue: paper, onChanged: setPaper, semanticLabel: 'A4')
/// ```
class LacquerRadio<T> extends StatelessWidget {
  /// A radio button for [value].
  const LacquerRadio({
    super.key,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    this.semanticLabel,
    this.focusNode,
    this.style,
    this.isError = false,
  });

  /// The value it stands for.
  final T value;

  /// The chosen value of the group.
  final T? groupValue;

  /// Called with [value] when chosen; null disables the button.
  final ValueChanged<T>? onChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Its style, over [LacquerThemeData.radioStyle], then
  /// [LacquerThemeData.toggleStyle].
  ///
  /// Doesn't use `foregroundColor`, `padding`, `textStyle` and `iconSize`. Also
  /// uses `sideColor`.
  final LacquerStyle? style;

  /// Whether the choice is wrong; it then has the colour of errors.
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final chosen = value == groupValue;
    return RawButton(
      onPressed: onChanged == null ? null : () => onChanged!(value),
      focusNode: focusNode,
      role: RawButtonRole.radio,
      checked: chosen,
      semanticLabel: semanticLabel,
      excludeSemantics: true,
      isError: isError || RawInputDecorator.isErrorOf(context),
      builder: (context, states, _) => RawTapTargetPadding(
        child: LacquerRadioIndicator(
          states: states,
          chosen: chosen,
          style: style,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(DiagnosticsProperty<T?>('groupValue', groupValue))
      ..add(FlagProperty('isError', value: isError, ifTrue: 'error'))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

/// The circle of a radio button alone, for a component of your own.
class LacquerRadioIndicator extends StatelessWidget {
  /// A circle for [states].
  const LacquerRadioIndicator({
    super.key,
    required this.states,
    required this.chosen,
    this.style,
  });

  /// The states of the control.
  final Set<WidgetState> states;

  /// Whether it is chosen.
  final bool chosen;

  /// Its style, as [LacquerRadio.style].
  ///
  /// Doesn't use `foregroundColor`, `padding`, `textStyle` and `iconSize`. Also
  /// uses `sideColor`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final layered = RawStyleOf(
      [style, theme.radioStyle, theme.toggleStyle],
      {...states, if (chosen) WidgetState.selected},
    );
    return LacquerStateSprings(
      states: states,
      selected: chosen,
      builder: (context, v, _) => SizedBox.fromSize(
        size: lacquerSizeOf(layered, Size.square(theme.metrics.radio)),
        child: CustomPaint(
          painter: _RadioPainter(
            colors: theme.colors,
            v: v,
            edge: _errorEdge(layered, theme) ?? layered.sideColor,
            well: layered.backgroundColor,
            side: lacquerStateSide(layered, theme),
            // A disc unless the style gives an outline.
            outline:
                layered.shape != null ||
                    layered.borderRadius != null ||
                    layered.corners != null
                ? lacquerShape(
                    theme,
                    RawCorner.full,
                    corners: layered.corners,
                    shape: layered.shape,
                    borderRadius: layered.borderRadius,
                  )
                : null,
            off: states.contains(WidgetState.disabled),
            direction: Directionality.of(context),
            trim: theme.trim,
            sheen: theme.ornament.polish,
          ),
        ),
      ),
    );
  }
}

class _RadioPainter extends CustomPainter {
  const _RadioPainter({
    required this.colors,
    required this.v,
    required this.off,
    required this.direction,
    required this.trim,
    required this.sheen,
    this.edge,
    this.well,
    this.side,
    this.outline,
  });

  final LacquerColors colors;
  final LacquerStateValues v;
  final bool off;
  final TextDirection direction;
  final LacquerTrim trim;
  final Color? edge;
  final Color? well;

  /// The border from the style, in place of [edge].
  final BorderSide? side;

  /// The outline from the style; a circle when null.
  final ShapeBorder? outline;

  /// How much a press shines, as [LacquerOrnament.polish].
  final double sheen;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final box = (Offset.zero & size).shift(Offset(0, v.press));
    final r = size.shortestSide / 2;
    final s = side;
    final bezel = s == null
        ? 1.5
        : s.style == BorderStyle.none
        ? 0.0
        : s.width;
    final rim =
        s?.color ??
        edge ??
        (off ? Color.lerp(c.background, c.text, 0.14)! : c.metal);
    final shape = outline;
    // The well concentric inside the bezel, whatever the outline.
    final inner = shape == null
        ? null
        : lacquerInside(shape, box, bezel, textDirection: direction);
    void face(Paint paint) => shape == null
        ? canvas.drawCircle(box.center, r, paint)
        : canvas.drawPath(
            shape.getOuterPath(box, textDirection: direction),
            paint,
          );
    void sunk(Paint paint) => inner == null
        ? canvas.drawCircle(box.center, r - bezel, paint)
        : canvas.drawPath(inner, paint);
    if (bezel > 0) face(Paint()..color = rim);
    sunk(Paint()..color = well ?? (off ? c.disabled : c.sunk));
    if (!off) {
      sunk(
        Paint()
          ..color = lacquerPlateOverlay(
            v,
            c.text,
            metal: c.metal,
            sheen: sheen,
          ),
      );
      sunk(Paint()..color = _smallLift(c.text, v));
    }
    final t = v.select.clamp(0.0, 1.0);
    lacquerPaintTrim(
      canvas,
      box,
      trim,
      off ? c.textDisabled.withValues(alpha: 0.5) : c.metal,
      shape: shape == null ? LacquerTrimShape.circle : LacquerTrimShape.pins,
      outline: shape,
      direction: direction,
    );
    if (off) {
      if (t > 0) {
        canvas.drawCircle(box.center, 5 * t, Paint()..color = c.textDisabled);
      }
      return;
    }
    lacquerPaintCabochon(canvas, box.center, 6, c, t: t, direction: direction);
    // Keyboard focus: the end lines inlaid in the well either side of the
    // stone, brass on the sunk lacquer.
    // Each line on a pixel's middle, so its brass reads whole.
    lacquerPaintEndLines(
      canvas,
      Rect.fromCenter(center: box.center, width: 2 * 7.5, height: 2 * r),
      c.accent,
      v.focus,
      inset: 0,
      stroke: 1.25,
      reach: 0.4,
    );
  }

  @override
  bool shouldRepaint(_RadioPainter old) =>
      old.colors != colors ||
      old.v.hover != v.hover ||
      old.v.press != v.press ||
      old.v.focus != v.focus ||
      old.v.select != v.select ||
      old.off != off ||
      old.trim != trim ||
      old.sheen != sheen ||
      old.edge != edge ||
      old.well != well ||
      old.side != side ||
      old.outline != outline ||
      old.direction != direction;
}

/// Radio buttons with labels, of which one can be chosen. It is one Tab stop,
/// and the arrow keys choose.
///
/// ```dart
/// LacquerRadioGroup<String>(options: const ['Title', 'Author'], groupValue: sort, labelOf: (s) => s, onChanged: setSort)
/// ```
class LacquerRadioGroup<T> extends StatelessWidget {
  /// A group with a radio button for each of [options].
  const LacquerRadioGroup({
    super.key,
    required this.options,
    required this.groupValue,
    required this.labelOf,
    required this.onChanged,
    this.isEnabled,
    this.direction = Axis.vertical,
    this.semanticLabel,
    this.secondaryOf,
    this.style,
    this.errorText,
  });

  /// The options, in order.
  final List<T> options;

  /// The chosen one.
  final T? groupValue;

  /// The label of an option.
  final String Function(T value) labelOf;

  /// Builds something at the end of an option, such as a
  /// [LacquerPaletteSwatch]; null for an option without one.
  ///
  /// It can't be pressed by itself, and a screen reader skips it.
  ///
  /// ```dart
  /// LacquerRadioGroup<RawNamedPalette>(
  ///   options: [LacquerThemeData.defaultPalette, ownPalette],
  ///   groupValue: palette,
  ///   labelOf: (p) => p.label,
  ///   secondaryOf: (p) => LacquerPaletteSwatch(palette: p),
  ///   onChanged: (p) => palette = p,
  /// )
  /// ```
  final Widget? Function(T value)? secondaryOf;

  /// Called with the option that is chosen; null disables all of them.
  final ValueChanged<T>? onChanged;

  /// Whether an option can be chosen; null means that all can.
  final bool Function(T value)? isEnabled;

  /// Whether the options are below each other or side by side.
  final Axis direction;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [LacquerThemeData.radioStyle], then
  /// [LacquerThemeData.toggleStyle].
  ///
  /// Its sizes are those of a radio button, not of the group. Doesn't use
  /// `padding` and `iconSize`. Also uses `sideColor`.
  final LacquerStyle? style;

  /// The error text under it; null when there is no error. In a [LacquerField],
  /// set the error of the field instead.
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final errorText = this.errorText;
    if (errorText == null) return _group(context);
    // The field writes the message and marks the choices inside it; each
    // choice keeps its own node.
    return LacquerField(
      errorText: errorText,
      enabled: onChanged != null,
      mergeSemantics: false,
      child: Builder(builder: _group),
    );
  }

  Widget _group(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final change = onChanged;
    final rows = [
      for (final option in options)
        LacquerGroupRadio<T>(
          key: ObjectKey(option),
          value: option,
          enabled: change != null && (isEnabled?.call(option) ?? true),
          label: labelOf(option),
          builder: (context, states) {
            final off = states.contains(WidgetState.disabled);
            final chosen = option == groupValue;
            final layered = RawStyleOf(
              [style, theme.radioStyle, theme.toggleStyle],
              {...states, if (chosen) WidgetState.selected},
            );
            final secondary = secondaryOf?.call(option);
            final words = Text(
              labelOf(option),
              style: theme.textTheme.body
                  .copyWith(
                    color:
                        layered.foregroundColor ??
                        (off ? c.textDisabled : c.text),
                  )
                  .merge(layered.textStyle),
            );
            final column = direction == Axis.vertical;
            return ConstrainedBox(
              // The row grows round its radio; the style sizes the radio.
              constraints: const BoxConstraints(minHeight: 44),
              child: Row(
                mainAxisSize: column ? MainAxisSize.max : MainAxisSize.min,
                children: [
                  LacquerRadioIndicator(
                    states: states,
                    chosen: chosen,
                    style: style,
                  ),
                  const SizedBox(width: LacquerSpacing.medium),
                  // In a column the words take the row and the secondary
                  // stands at its end; in a wrapping row it follows them.
                  if (secondary != null && column)
                    Expanded(child: words)
                  else
                    Flexible(child: words),
                  if (secondary != null) ...[
                    const SizedBox(width: LacquerSpacing.medium),
                    secondary,
                  ],
                ],
              ),
            );
          },
        ),
    ];
    return LacquerGroupRadios<T>(
      value: groupValue,
      semanticLabel: semanticLabel,
      onChanged: (v) {
        if (v != null) change?.call(v);
      },
      child: direction == Axis.vertical
          // As tall as its rows wherever it stands: a dialog or a sheet
          // holding it keeps to them instead of filling the window.
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: rows,
            )
          : Wrap(spacing: LacquerSpacing.large, children: rows),
    );
  }
}

/// A switch without a label. For a row with one, see [LacquerSwitchListTile].
///
/// ```dart
/// LacquerSwitch(value: remind, onChanged: (v) => setState(() => remind = v), semanticLabel: 'Remind me')
/// ```
class LacquerSwitch extends StatelessWidget {
  /// A switch.
  const LacquerSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.focusNode,
    this.style,
  });

  /// Whether it is on.
  final bool value;

  /// Called with the new value; null disables it.
  final ValueChanged<bool>? onChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Its style, over [LacquerThemeData.switchStyle], then
  /// [LacquerThemeData.toggleStyle].
  ///
  /// Doesn't use `backgroundColor`, `foregroundColor`, `padding`, `textStyle`
  /// and `iconSize`. Also uses `sideColor`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onChanged == null ? null : () => onChanged!(!value),
    focusNode: focusNode,
    role: RawButtonRole.toggleSwitch,
    checked: value,
    semanticLabel: semanticLabel,
    excludeSemantics: true,
    builder: (context, states, _) => RawTapTargetPadding(
      child: LacquerSwitchIndicator(
        states: states,
        value: value,
        style: style,
        onChanged: onChanged,
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(FlagProperty('value', value: value, ifTrue: 'on'));
  }
}

/// A switch alone, for a component of your own.
class LacquerSwitchIndicator extends StatelessWidget {
  /// A switch that is on when [value] is true.
  const LacquerSwitchIndicator({
    super.key,
    required this.states,
    required this.value,
    this.style,
    this.onChanged,
  });

  /// The states of the control.
  final Set<WidgetState> states;

  /// Whether it is on.
  final bool value;

  /// Its style, as [LacquerSwitch.style].
  ///
  /// Doesn't use `backgroundColor`, `foregroundColor`, `padding`, `textStyle`
  /// and `iconSize`. Also uses `sideColor`.
  final LacquerStyle? style;

  /// Called with the new value when a finger or a mouse pushes the knob to the
  /// other side. Null when it can't be pushed.
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final layered = RawStyleOf(
      [style, theme.switchStyle, theme.toggleStyle],
      {...states, if (value) WidgetState.selected},
    );
    final own = theme.metrics.switchTrack;
    final track = lacquerSizeOf(layered, own);
    // The knob and its stops keep their share of the track's height.
    final scale = track.height / own.height;
    return RawSwitchDrag(
      value: value,
      onChanged: onChanged,
      travel:
          track.width -
          (theme.metrics.knob + 2 * theme.metrics.knobStop) * scale,
      builder: (context, thumb) => LacquerStateSprings(
        states: states,
        selected: thumb.isOn,
        thumb: thumb,
        builder: (context, v, _) => SizedBox.fromSize(
          size: track,
          child: CustomPaint(
            painter: _SwitchPainter(
              colors: theme.colors,
              v: v,
              off: states.contains(WidgetState.disabled),
              direction: Directionality.of(context),
              trim: theme.trim,
              sheen: theme.ornament.polish,
              grain: theme.ornament.grain,
              knob: theme.metrics.knob * scale,
              knobStop: theme.metrics.knobStop * scale,
              edge: layered.sideColor,
              side: lacquerStateSide(layered, theme, fade: 0.18),
              // A capsule unless the style gives an outline.
              outline:
                  layered.shape != null ||
                      layered.borderRadius != null ||
                      layered.corners != null
                  ? lacquerShape(
                      theme,
                      RawCorner.full,
                      corners: layered.corners,
                      shape: layered.shape,
                      borderRadius: layered.borderRadius,
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}

class _SwitchPainter extends CustomPainter {
  const _SwitchPainter({
    this.edge,
    this.side,
    this.outline,
    required this.colors,
    required this.v,
    required this.off,
    required this.direction,
    required this.trim,
    required this.sheen,
    required this.grain,
    required this.knob,
    required this.knobStop,
  });

  final LacquerColors colors;
  final LacquerStateValues v;
  final bool off;

  /// The size of the knob, as [LacquerMetrics.knob].
  final double knob;

  /// The space at the ends, as [LacquerMetrics.knobStop].
  final double knobStop;
  final TextDirection direction;
  final LacquerTrim trim;

  /// How much a press shines, as [LacquerOrnament.polish].
  final double sheen;

  /// The material, as [LacquerOrnament.grain].
  final LacquerGrain grain;

  /// The colour of the border; the theme's metal colour when null.
  final Color? edge;

  /// The border from the style, in place of [edge].
  final BorderSide? side;

  /// The outline from the style; round ends when null.
  final ShapeBorder? outline;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final track = (Offset.zero & size).shift(Offset(0, v.press));
    final t = v.select;
    final on = t.clamp(0.0, 1.0);
    final s = side;
    final rimWidth = s == null
        ? 1.5
        : s.style == BorderStyle.none
        ? 0.0
        : s.width;
    final rim = s != null
        ? s.color
        : off
        ? Color.lerp(c.background, c.text, 0.18)!
        : edge ?? c.metal;
    // The track's face inside its rim: [inner] its box (round inside a
    // round outline; clipped to any other's concentric path).
    void body(RRect inner) {
      if (off) {
        canvas.drawRRect(inner, Paint()..color = c.disabled);
      } else {
        // Ebony while off, shagreen coming up over it as it turns on.
        lacquerPaintEbony(canvas, inner, c, grain: grain);
        lacquerPaintShagreen(canvas, inner, c, t: on, grain: grain);
        // The track is ebony in light mode as in dark mode: its lift goes
        // toward the light words lacquer carries (the page's dark text on ebony
        // showed nothing in light mode).
        canvas.drawRRect(
          inner,
          Paint()
            ..color = lacquerPlateOverlay(
              v,
              c.onLacquer,
              metal: c.metal,
              sheen: sheen,
            ),
        );
      }
    }

    final shape = outline;
    final rr = shape == null
        ? RRect.fromRectAndRadius(track, Radius.circular(track.height / 2))
        : lacquerIsRound(shape)
        ? lacquerCornerRadii(shape, track, direction: direction).toRRect(track)
        : null;
    if (rr != null) {
      if (rimWidth > 0) canvas.drawRRect(rr, Paint()..color = rim);
      body(rr.deflate(rimWidth));
    } else {
      if (rimWidth > 0) {
        canvas.drawPath(
          shape!.getOuterPath(track, textDirection: direction),
          Paint()..color = rim,
        );
      }
      canvas
        ..save()
        ..clipPath(
          lacquerInside(shape!, track, rimWidth, textDirection: direction),
        );
      body(RRect.fromRectAndRadius(track.deflate(rimWidth), Radius.zero));
      canvas.restore();
    }
    // The clasp: brass on ebony; on shagreen, where brass would fade into
    // the green, an ebony inlay.
    lacquerPaintTrim(
      canvas,
      track,
      trim,
      off
          ? c.textDisabled.withValues(alpha: 0.5)
          : (on > 0.5 ? c.ebony : c.metal),
      shape: LacquerTrimShape.capsule,
      outline: shape,
      direction: direction,
    );
    final stop = knobStop;
    final r = knob / 2;
    final ltr = direction == TextDirection.ltr;
    final startX = ltr ? track.left + stop + r : track.right - stop - r;
    final endX = ltr ? track.right - stop - r : track.left + stop + r;
    final x = startX + (endX - startX) * t;
    final cy = track.center.dy;
    // Keyboard focus: the knob's slot lit along the free reach of the
    // track (the side the knob is not on), brass on ebony, an ebony inlay
    // on shagreen.
    if (!off && v.focus > 0.01) {
      final towardEnd = t < 0.5;
      final from = x + (towardEnd == ltr ? 1 : -1) * (r + 4);
      final far = towardEnd
          ? (ltr ? track.right - stop - 4 : track.left + stop + 4)
          : (ltr ? track.left + stop + 4 : track.right - stop - 4);
      final slot = Rect.fromLTRB(
        math.min(from, far),
        cy - 1,
        math.max(from, far),
        cy + 1,
      );
      if (slot.width > 4) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(slot, const Radius.circular(1)),
          Paint()
            ..color = (on > 0.5 ? c.ebony : c.metal).withValues(
              alpha: math.min(1, v.focus * 1.6),
            ),
        );
      }
    }
    // A disabled knob fades with its track, in light mode as in dark mode.
    if (off) {
      canvas.saveLayer(null, Paint()..color = const Color(0x73000000));
    }
    lacquerPaintKnob(
      canvas,
      Offset(x, cy),
      r,
      c,
      off: off ? 1 : 0,
      direction: direction,
    );
    if (off) canvas.restore();
    // Under the pointer the knob's brass polishes, as a key's lacquer lifts:
    // its glint spreads over the turnings.
    final polish = v.hover * (1 - v.press);
    if (!off && polish > 0) {
      final glint = Offset(x + (ltr ? -1 : 1) * r * 0.28, cy - r * 0.36);
      canvas.drawCircle(
        Offset(x, cy),
        r - 1,
        Paint()
          ..shader = RawGradient.radial(glint, r * 1.6, [
            const Color(0xFFFFFFFF).withValues(alpha: 0.5 * polish),
            const Color(0x00FFFFFF),
          ]),
      );
    }
  }

  @override
  bool shouldRepaint(_SwitchPainter old) =>
      old.colors != colors ||
      old.edge != edge ||
      old.trim != trim ||
      old.sheen != sheen ||
      old.grain != grain ||
      old.v.hover != v.hover ||
      old.v.press != v.press ||
      old.v.focus != v.focus ||
      old.v.select != v.select ||
      old.off != off ||
      old.knob != knob ||
      old.knobStop != knobStop ||
      old.side != side ||
      old.outline != outline ||
      old.direction != direction;
}

/// A row with a title and a switch at its end. Pressing anywhere on the row
/// turns it on or off.
///
/// In a form, use a [contentPadding] of zero, so that it lines up with the
/// fields.
///
/// ```dart
/// LacquerSwitchListTile(title: const Text('Borrowed from the library'), value: borrowed, onChanged: (v) => setState(() => borrowed = v))
/// ```
class LacquerSwitchListTile extends StatelessWidget {
  /// A row that says [title], with a switch.
  const LacquerSwitchListTile({
    super.key,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
    this.contentPadding,
    this.style,
  });

  /// The title, usually a [Text].
  final Widget title;

  /// A second line below the title.
  final Widget? subtitle;

  /// Whether it is on.
  final bool value;

  /// Called with the new value; null disables it.
  final ValueChanged<bool>? onChanged;

  /// The space around its content; when null, that of [style], or else 8 above
  /// and below and 14 at the sides.
  final EdgeInsetsGeometry? contentPadding;

  /// Its style, over [LacquerThemeData.switchStyle], then
  /// [LacquerThemeData.toggleStyle].
  ///
  /// `foregroundColor` and `textStyle` are for the title, `padding` for the
  /// row. Doesn't use `backgroundColor` and `iconSize`. Also uses `sideColor`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onChanged == null ? null : () => onChanged!(!value),
    role: RawButtonRole.toggleSwitch,
    checked: value,
    builder: (context, states, _) => _ToggleRow(
      title: title,
      subtitle: subtitle,
      states: states,
      padding: contentPadding,
      layers: [
        style,
        LacquerTheme.of(context).switchStyle,
        LacquerTheme.of(context).toggleStyle,
      ],
      face: LacquerSwitchIndicator(
        states: states,
        value: value,
        style: style,
        onChanged: onChanged,
      ),
    ),
  );
}

/// A row with a title and a checkbox at its end. Pressing anywhere on the row
/// checks or unchecks it.
///
/// In a form, use a [contentPadding] of zero, so that it lines up with the
/// fields.
///
/// ```dart
/// LacquerCheckboxListTile(title: const Text('Count audiobooks as read'), value: audio, onChanged: (v) => setState(() => audio = v))
/// ```
class LacquerCheckboxListTile extends StatelessWidget {
  /// A row that says [title], with a checkbox.
  const LacquerCheckboxListTile({
    super.key,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
    this.contentPadding,
    this.style,
    this.mixed = false,
    this.isError = false,
  });

  /// Whether it is shown as partly checked in place of [value], such as for
  /// "Select all" when only some are selected.
  ///
  /// A press still calls [onChanged] with the opposite of [value].
  final bool mixed;

  /// Whether its value is wrong; the checkbox then has the colour of errors.
  final bool isError;

  /// The title, usually a [Text].
  final Widget title;

  /// A second line below the title.
  final Widget? subtitle;

  /// Whether it is checked.
  final bool value;

  /// Called with the new value; null disables it.
  final ValueChanged<bool>? onChanged;

  /// The space around its content; when null, that of [style], or else 8 above
  /// and below and 14 at the sides.
  final EdgeInsetsGeometry? contentPadding;

  /// Its style, over [LacquerThemeData.checkboxStyle], then
  /// [LacquerThemeData.toggleStyle].
  ///
  /// `foregroundColor` and `textStyle` are for the title, `padding` for the
  /// row. Doesn't use `iconSize`. Also uses `iconColor` and `sideColor`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onChanged == null ? null : () => onChanged!(!value),
    role: RawButtonRole.checkbox,
    checked: value && !mixed,
    mixed: mixed,
    isError: isError || RawInputDecorator.isErrorOf(context),
    builder: (context, states, _) => _ToggleRow(
      title: title,
      subtitle: subtitle,
      states: states,
      padding: contentPadding,
      layers: [
        style,
        LacquerTheme.of(context).checkboxStyle,
        LacquerTheme.of(context).toggleStyle,
      ],
      face: LacquerCheckIndicator(
        states: states,
        value: mixed ? null : value,
        style: style,
      ),
    ),
  );
}

// A switch's or a checkbox's row: the words at its start in the body's
// weight, the face at its end, 14 in from both ends as a list row's are
// unless [padding] says otherwise.
class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.title,
    required this.subtitle,
    required this.states,
    required this.face,
    required this.layers,
    this.padding,
  });

  final Widget title;
  final Widget? subtitle;
  final Set<WidgetState> states;
  final Widget face;
  final List<LacquerStyle?> layers;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final off = states.contains(WidgetState.disabled);
    final layered = RawStyleOf(layers, states);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding:
            padding ??
            layered.padding(Directionality.of(context)) ??
            const EdgeInsets.symmetric(
              vertical: LacquerSpacing.small,
              horizontal: 14,
            ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  DefaultTextStyle.merge(
                    style: theme.textTheme.body
                        .copyWith(
                          color:
                              layered.foregroundColor ??
                              (off ? c.textDisabled : c.text),
                        )
                        .merge(layered.textStyle),
                    child: title,
                  ),
                  if (subtitle case final subtitle?)
                    DefaultTextStyle.merge(
                      style: theme.textTheme.secondary,
                      child: subtitle,
                    ),
                ],
              ),
            ),
            const SizedBox(width: LacquerSpacing.regular),
            face,
          ],
        ),
      ),
    );
  }
}

/// A chip that is on or off, such as for a filter. Put several in a
/// [LacquerChipGroup].
///
/// ```dart
/// LacquerChip(label: const Text('Fiction'), selected: fiction, onSelected: (v) => setState(() => fiction = v))
/// ```
class LacquerChip extends StatelessWidget {
  /// A chip with [label].
  const LacquerChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.icon,
    this.focusNode,
    this.style,
  });

  /// The label.
  final Widget label;

  /// Whether it is on.
  final bool selected;

  /// Called with the new value; null disables it.
  final ValueChanged<bool>? onSelected;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// An icon before the label.
  final Widget? icon;

  /// Its style, over [LacquerThemeData.chipStyle].
  ///
  /// Doesn't use `backgroundColor`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    return RawButton(
      focusNode: focusNode,
      onPressed: onSelected == null ? null : () => onSelected!(!selected),
      selected: selected,
      semanticSelected: selected,
      semanticLabel: lacquerTextOf(label),
      excludeSemantics: lacquerTextOf(label) != null,
      // A chip's face is 32 high, so its target is the touch floor under a
      // pointer too: a filter is a finger's control wherever it stands.
      builder: (context, states, _) => RawTapTargetPadding(
        minSize: RawTapTargets.of(context).touch,
        child: LacquerStateSprings(
          states: states,
          selected: selected,
          builder: (context, v, _) {
            final layered = RawStyleOf([style, theme.chipStyle], states);
            final plate = lacquerSelectionPlate(
              theme,
              v,
              off: states.contains(WidgetState.disabled),
              shape: lacquerShape(
                theme,
                RawCorner.small,
                corners: layered.corners,
                shape: layered.shape,
                borderRadius: layered.borderRadius,
              ),
              side: lacquerStateSide(layered, theme),
            );
            return Transform.translate(
              offset: Offset(0, v.press),
              child: CustomPaint(
                painter: LacquerPlatePainter(
                  plate.plate,
                  Directionality.of(context),
                ),
                child: ConstrainedBox(
                  constraints: lacquerConstraints(
                    layered,
                    minHeight: lacquerGrownHeight(
                      context,
                      theme.metrics.chipHeight,
                    ),
                    minWidth: 48,
                  ),
                  child: Padding(
                    padding:
                        layered.padding(Directionality.of(context)) ??
                        const EdgeInsets.symmetric(horizontal: 18),
                    child: LacquerLabel(
                      icon: icon,
                      iconSize: layered.iconSize ?? 15,
                      style: theme.textTheme.body
                          .copyWith(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            letterSpacing: lacquerTracking(context, 0.3),
                            color: layered.foregroundColor ?? plate.ink,
                          )
                          .merge(layered.textStyle),
                      child: label,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// The background and the text colour of something that can be selected: a
/// chip, or a segment with [lacquer].
({LacquerPlate plate, Color ink}) lacquerSelectionPlate(
  LacquerThemeData theme,
  LacquerStateValues v, {
  required bool off,
  required ShapeBorder shape,
  BorderSide? side,
  bool bordered = true,
  bool lacquer = false,
}) {
  final c = theme.colors;
  final t = v.select.clamp(0.0, 1.0);
  if (off) {
    return (
      plate: LacquerPlate(
        shape: shape,
        colors: c,
        side: side,
        fill: t > 0.5 ? Color.lerp(c.background, c.text, 0.12) : c.background,
        edge: bordered ? Color.lerp(c.background, c.text, 0.14)! : _clear,
        stroke: theme.stroke,
        trim: bordered ? theme.trim : null,
        trimColor: Color.lerp(c.background, c.text, 0.22)!,
        trimShape: LacquerTrimShape.pins,
      ),
      ink: c.textDisabled,
    );
  }
  final rest = c.brightness == Brightness.dark ? c.background : c.raised;
  if (lacquer) {
    final ink = RawPalette.lerpForeground(
      c.text,
      c.onLacquer,
      t,
      onA: rest,
      onB: c.lacquer,
    );
    return (
      plate: LacquerPlate(
        shape: shape,
        colors: c,
        side: side,
        fill: Color.lerp(rest, c.lacquer, t),
        edge: bordered ? Color.lerp(c.lineStrong, c.metal, t)! : _clear,
        stroke: theme.stroke,
        // The chosen one keeps its face under a pointer: polished, it would
        // read as switched off right after the press that chose it.
        overlay: lacquerPlateOverlay(
          LacquerStateValues(
            hover: v.hover * (1 - t),
            press: v.press,
            focus: v.focus,
            select: v.select,
          ),
          ink,
          metal: c.metal,
          sheen: theme.ornament.polish,
        ),
        lines: Color.lerp(c.accent, c.onLacquer, t)!,
        linesT: v.focus,
        linesInset: 6,
        trim: theme.trim,
        // On a strip of segments only the chosen plaque wears the pins.
        trimColor: bordered
            ? Color.lerp(c.metal, c.lineOnLacquer, t)!
            : c.lineOnLacquer.withValues(alpha: t),
        trimShape: LacquerTrimShape.pins,
      ),
      ink: ink,
    );
  }
  final ink = RawPalette.lerpForeground(
    c.text,
    c.onMetal,
    t,
    onA: rest,
    onB: c.metal,
  );
  return (
    plate: LacquerPlate(
      shape: shape,
      colors: c,
      side: side,
      fill: rest,
      brass: t,
      edge: bordered
          ? Color.lerp(
              c.lineStrong,
              Color.lerp(const Color(0xFF000000), c.metal, 0.7)!,
              t,
            )!
          : _clear,
      stroke: theme.stroke,
      overlay: lacquerPlateOverlay(
        v,
        ink,
        metal: c.metal,
        brass: t,
        sheen: theme.ornament.polish,
      ),
      lines: Color.lerp(c.accent, c.onMetal, t)!,
      linesT: v.focus,
      linesInset: 6,
      trim: theme.trim,
      trimColor: bordered
          ? Color.lerp(c.metal, c.inlayOnMetal, t)!
          : c.inlayOnMetal.withValues(alpha: c.inlayOnMetal.a * t),
      trimShape: LacquerTrimShape.pins,
    ),
    ink: ink,
  );
}

/// Chips or tags side by side, 8 apart. Those that don't fit go on in another
/// row.
///
/// ```dart
/// LacquerChipGroup(children: [for (final s in shelves) LacquerChip(label: s, selected: s == shelf, onSelected: (_) => pick(s))])
/// ```
class LacquerChipGroup extends StatelessWidget {
  /// A group of [children].
  const LacquerChipGroup({super.key, required this.children});

  /// The chips.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => RawChipGroup(
    spacing: LacquerSpacing.small,
    runSpacing: LacquerSpacing.small,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: children,
  );
}

/// A small label for a fact about something, such as its status. It can't be
/// pressed.
///
/// ```dart
/// const LacquerTag(Text('Reading'), tone: LacquerTone.info)
/// ```
class LacquerTag extends StatelessWidget {
  /// A tag labelled [label].
  const LacquerTag(
    this.label, {
    super.key,
    this.tone = LacquerTone.neutral,
    this.icon,
    this.style,
  });

  /// Its text.
  final Widget label;

  /// What it means, which decides its colour.
  final LacquerTone tone;

  /// An icon before the label; a small diamond when null.
  final Widget? icon;

  /// Its style, over [LacquerThemeData.tagStyle].
  ///
  /// Also uses `sideColor`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.tagStyle], const {});
    final ink =
        layered.foregroundColor ??
        switch (tone) {
          LacquerTone.neutral => c.textMuted,
          LacquerTone.info => c.info,
          LacquerTone.success => c.success,
          LacquerTone.warning =>
            c.brightness == Brightness.dark ? c.accent : c.warning,
          LacquerTone.danger => c.danger,
        };
    // Brass is the only line: the tone shows in the pip and the words.
    final side = layered.side;
    final rim = side?.color ?? layered.sideColor ?? c.lineStrong;
    final dir = Directionality.of(context);
    final given =
        layered.shape != null ||
        layered.borderRadius != null ||
        layered.corners != null;
    return lacquerSized(
      layered,
      CustomPaint(
        painter: _CartouchePainter(
          rim,
          layered.backgroundColor ?? c.background,
          side == null
              ? theme.stroke
              : side.style == BorderStyle.none
              ? 0
              : side.width,
          c.metal,
          most: theme.shapeScheme.corners.fullMaxRadius ?? double.infinity,
          outline: given
              ? lacquerShape(
                  theme,
                  RawCorner.small,
                  corners: layered.corners,
                  shape: layered.shape,
                  borderRadius: layered.borderRadius,
                )
              : null,
          direction: dir,
        ),
        child: Padding(
          padding:
              layered.padding(dir) ??
              const EdgeInsets.symmetric(horizontal: 13, vertical: 3),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child: switch (icon) {
                  final glyph? => IconTheme.merge(
                    data: IconThemeData(
                      size: layered.iconSize ?? 12,
                      color: ink,
                    ),
                    child: glyph,
                  ),
                  null => CustomPaint(
                    size: const Size.square(6),
                    painter: _PipPainter(ink),
                  ),
                },
              ),
              const SizedBox(width: 6),
              Flexible(
                child: lacquerText(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.body
                      .copyWith(
                        fontSize: 12.5,
                        height: 1.3,
                        fontWeight: FontWeight.w500,
                        letterSpacing: lacquerTracking(context, 0.5),
                        color: ink,
                      )
                      .merge(layered.textStyle),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CartouchePainter extends CustomPainter {
  const _CartouchePainter(
    this.rim,
    this.fill,
    this.stroke,
    this.pins, {
    required this.most,
    this.outline,
    this.direction = TextDirection.ltr,
  });

  final Color rim;
  final Color fill;
  final double stroke;
  final Color pins;

  /// The most that its ends are cut.
  final double most;

  /// The outline from the style; null draws pointed ends.
  final ShapeBorder? outline;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    if (outline case final shape?) {
      // The style's outline: its face, and the rim on its edge.
      final box = Offset.zero & size;
      canvas.drawPath(
        shape.getOuterPath(box, textDirection: direction),
        Paint()..color = fill,
      );
      if (stroke > 0) {
        canvas.drawPath(
          lacquerInside(shape, box, stroke / 2, textDirection: direction),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = stroke
            ..color = rim,
        );
      }
      return;
    }
    final r = (Offset.zero & size).deflate(stroke / 2);
    // Two cuts meet in a point at each end; shorter ones leave a straight edge
    // between them.
    final half = r.height / 2, cut = math.min(half, most);
    final tip = half.clamp(0.0, 8.0) * (half == 0 ? 0 : cut / half);
    final path = Path()
      ..moveTo(r.left, r.top + cut)
      ..lineTo(r.left + tip, r.top)
      ..lineTo(r.right - tip, r.top)
      ..lineTo(r.right, r.top + cut);
    if (cut < half) path.lineTo(r.right, r.bottom - cut);
    path
      ..lineTo(r.right - tip, r.bottom)
      ..lineTo(r.left + tip, r.bottom);
    if (cut < half) path.lineTo(r.left, r.bottom - cut);
    path.close();
    canvas.drawPath(path, Paint()..color = fill);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = rim,
    );
    // A pin at each of its two points, at either level: a tag is small, and
    // its words fill the straight reach between them.
    final pin = Paint()..color = pins;
    for (final x in [r.left + 3.5, r.right - 3.5]) {
      canvas.drawCircle(Offset(x, r.center.dy), 1, pin);
    }
  }

  @override
  bool shouldRepaint(_CartouchePainter old) =>
      old.rim != rim ||
      old.fill != fill ||
      old.stroke != stroke ||
      old.pins != pins ||
      old.most != most ||
      old.outline != outline ||
      old.direction != direction;
}

class _PipPainter extends CustomPainter {
  const _PipPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    lacquerLozengePath(size.center(Offset.zero), size),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_PipPainter old) => old.color != color;
}

/// An option of a [LacquerSegmentedButton] or a [LacquerTabBar].
@immutable
class LacquerSegment<T> {
  /// An option with [label] that stands for [value].
  const LacquerSegment({
    required this.value,
    required this.label,
    this.icon,
    this.semanticLabel,
  });

  /// What it stands for.
  final T value;

  /// Its text.
  final Widget label;

  /// An icon before the label.
  final Widget? icon;

  /// The name for a screen reader; the label when null.
  final String? semanticLabel;
}

/// Buttons side by side, of which one is chosen.
///
/// They are one Tab stop, and the arrow keys choose. Those that don't fit go on
/// in another row.
///
/// ```dart
/// LacquerSegmentedButton<ThemeMode>(segments: const [LacquerSegment(value: ThemeMode.dark, label: Text('Night')), LacquerSegment(value: ThemeMode.light, label: Text('Day'))], value: mode, onChanged: setMode)
/// ```
class LacquerSegmentedButton<T> extends StatelessWidget {
  /// Buttons for [segments], of which the one for [value] is chosen.
  const LacquerSegmentedButton({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.expand = false,
    this.style,
  });

  /// The options, in order.
  final List<LacquerSegment<T>> segments;

  /// The chosen one.
  final T value;

  /// Called with the value the user chose; null disables it.
  final ValueChanged<T>? onChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether it fills the available width.
  final bool expand;

  /// Its style, over [LacquerThemeData.tabStyle].
  ///
  /// `backgroundColor` is that of the chosen button. Also uses `sideColor`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final change = onChanged;
    final styles = [style, theme.tabStyle];
    final look = RawStyleOf(styles, {if (change == null) WidgetState.disabled});
    final side = lacquerStateSide(look, theme);
    final shape = lacquerShape(
      theme,
      RawCorner.small,
      corners: look.corners,
      shape: look.shape,
      borderRadius: look.borderRadius,
    );
    final chosenFill = RawStyleOf(styles, const {
      WidgetState.selected,
    }).backgroundColor;
    final plateTheme = chosenFill == null
        ? theme
        : theme.copyWith(colors: c.copyWith(lacquer: chosenFill));
    return RawSegmentedButton<T>(
      options: [for (final s in segments) s.value],
      selected: {value},
      semanticLabel: semanticLabel,
      // Words a screen reader can say for each segment; any other widget
      // speaks for itself.
      labelOf:
          segments.every(
            (s) => (s.semanticLabel ?? lacquerTextOf(s.label)) != null,
          )
          ? (v) {
              final s = segments.firstWhere((s) => s.value == v);
              return s.semanticLabel ?? lacquerTextOf(s.label)!;
            }
          : null,
      onSelectionChanged: change == null ? null : (next) => change(next.first),
      minimumSize: const Size(48, 40),
      // Unless it fills its row, the frame holds its segments and no more,
      // however wide the row it stands in. Each segment keeps its words
      // whole: where they do not fit side by side (large text on a phone)
      // they wrap onto as few runs as hold them, balanced (two and two, not
      // three and one), each run the row's whole width; never cut short.
      layoutBuilder: (context, items) => Align(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: expand ? null : 1,
        child: CustomPaint(
          foregroundPainter: _SegmentRims(
            shape: shape,
            rim:
                side?.color ??
                (change == null
                    ? Color.lerp(c.background, c.text, 0.14)!
                    : look.sideColor ?? c.lineStrong),
            line: c.line,
            count: items.length,
            stroke: switch (side) {
              null => theme.stroke,
              final s when s.style == BorderStyle.none => 0,
              final s => s.width,
            },
            direction: Directionality.of(context),
          ),
          child: ClipPath(
            clipper: ShapeBorderClipper(
              shape: shape,
              textDirection: Directionality.of(context),
            ),
            child: _SegmentRuns(
              expand: expand,
              textDirection: Directionality.of(context),
              chosen: segments.indexWhere((s) => s.value == value),
              seam: c.line,
              stroke: theme.stroke,
              children: items,
            ),
          ),
        ),
      ),
      itemBuilder: (context, value, states) {
        final s = segments.firstWhere((s) => s.value == value);
        return LacquerStateSprings(
          states: states,
          selected: value == this.value,
          builder: (context, v, _) {
            final layered = RawStyleOf(styles, {
              ...states,
              if (value == this.value) WidgetState.selected,
            });
            final plate = lacquerSelectionPlate(
              plateTheme,
              // It stands where tabs do: a mouse lays nothing under a name.
              LacquerStateValues(
                hover: 0,
                press: v.press,
                focus: v.focus,
                select: v.select,
              ),
              off: states.contains(WidgetState.disabled),
              shape: const RoundedRectangleBorder(),
              bordered: false,
              lacquer: true,
            );
            return lacquerTarget(
              layered,
              CustomPaint(
                painter: LacquerPlatePainter(
                  plate.plate,
                  Directionality.of(context),
                ),
                child: ConstrainedBox(
                  constraints: lacquerConstraints(
                    layered,
                    minHeight: lacquerGrownHeight(context, 40),
                    minWidth: 48,
                  ),
                  child: Padding(
                    padding:
                        layered.padding(Directionality.of(context)) ??
                        const EdgeInsets.symmetric(horizontal: 16),
                    child: Center(
                      child: LacquerLabel(
                        icon: s.icon,
                        iconSize: layered.iconSize ?? 15,
                        style: theme.textTheme.body
                            .copyWith(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                              letterSpacing: lacquerTracking(context, 0.3),
                              color: layered.foregroundColor ?? plate.ink,
                            )
                            .merge(layered.textStyle),
                        child: s.label,
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

// Segments side by side at their own widths (sharing the width alike when
// [expand]ed and each fits its share), wrapping onto more runs where they do
// not all fit; each run as tall as its tallest segment. A hairline of [seam]
// stands between two neighbours in a run where neither is the [chosen] one,
// whose plaque is its own edge: without it, two plain segments read as one
// ("Low Normal").
class _SegmentRuns extends MultiChildRenderObjectWidget {
  const _SegmentRuns({
    required this.expand,
    required this.textDirection,
    required this.chosen,
    required this.seam,
    required this.stroke,
    required super.children,
  });

  final bool expand;
  final TextDirection textDirection;
  final int chosen;
  final Color seam;
  final double stroke;

  @override
  _RenderSegmentRuns createRenderObject(BuildContext context) =>
      _RenderSegmentRuns(expand, textDirection)
        .._chosen = chosen
        .._seam = seam
        .._stroke = stroke;

  @override
  void updateRenderObject(BuildContext context, _RenderSegmentRuns r) => r
    ..expand = expand
    ..textDirection = textDirection
    ..chosen = chosen
    ..seam = seam
    ..stroke = stroke;
}

class _SegmentData extends ContainerBoxParentData<RenderBox> {}

class _RenderSegmentRuns extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _SegmentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _SegmentData> {
  _RenderSegmentRuns(this._expand, this._textDirection);

  bool _expand;
  set expand(bool v) {
    if (v == _expand) return;
    _expand = v;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection v) {
    if (v == _textDirection) return;
    _textDirection = v;
    markNeedsLayout();
  }

  int _chosen = -1;
  set chosen(int v) {
    if (v == _chosen) return;
    _chosen = v;
    markNeedsPaint();
  }

  Color _seam = const Color(0x00000000);
  set seam(Color v) {
    if (v == _seam) return;
    _seam = v;
    markNeedsPaint();
  }

  double _stroke = 0;
  set stroke(double v) {
    if (v == _stroke) return;
    _stroke = v;
    markNeedsPaint();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _SegmentData) child.parentData = _SegmentData();
  }

  List<RenderBox> get _kids {
    final out = <RenderBox>[];
    var child = firstChild;
    while (child != null) {
      out.add(child);
      child = childAfter(child);
    }
    return out;
  }

  // The runs for [width]: each child's width and its run, and each run's
  // height; with [place], the children laid out and placed.
  Size _runs(double width, {bool place = false}) {
    final kids = _kids;
    if (kids.isEmpty) return Size.zero;
    final own = [
      for (final k in kids)
        math.min(k.getMaxIntrinsicWidth(double.infinity).ceilToDouble(), width),
    ];
    final all = own.fold(0.0, (s, w) => s + w);
    final runs =
        all <= width || (_expand && own.reduce(math.max) * kids.length <= width)
        ? [
            [for (var i = 0; i < kids.length; i++) i],
          ]
        : _balancedRuns(own, width);
    // Wrapped, each run takes the whole width, as one that fills its row.
    final fill = _expand || runs.length > 1;
    final widths = List<double>.filled(kids.length, 0);
    for (final run in runs) {
      final sum = run.fold(0.0, (s, i) => s + own[i]);
      final big = run.fold(0.0, (m, i) => math.max(m, own[i]));
      final equal = fill && big * run.length <= width;
      for (final i in run) {
        widths[i] = equal
            ? width / run.length
            : own[i] + (fill ? (width - sum) / run.length : 0);
      }
    }
    final heights = [
      for (final run in runs)
        run.fold(
          0.0,
          (m, i) => math.max(m, kids[i].getMinIntrinsicHeight(widths[i])),
        ),
    ];
    final widest = runs.fold(
      0.0,
      (m, run) => math.max(m, run.fold(0.0, (s, i) => s + widths[i])),
    );
    final frame = fill ? width : widest;
    if (place) {
      var y = 0.0;
      for (final (r, run) in runs.indexed) {
        // Right to left, each run stands from the frame's right edge.
        var x = _textDirection == TextDirection.ltr ? 0.0 : frame;
        for (final i in run) {
          kids[i].layout(
            BoxConstraints.tightFor(width: widths[i], height: heights[r]),
            parentUsesSize: true,
          );
          if (_textDirection == TextDirection.rtl) x -= widths[i];
          (kids[i].parentData! as _SegmentData).offset = Offset(x, y);
          if (_textDirection == TextDirection.ltr) x += widths[i];
        }
        y += heights[r];
      }
    }
    return Size(frame, heights.fold(0.0, (s, h) => s + h));
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _kids.fold(0.0, (m, k) => math.max(m, k.getMinIntrinsicWidth(height)));

  // Rounded up as [_runs] rounds each: a fraction less, and the last segment
  // would go to a run of its own.
  @override
  double computeMaxIntrinsicWidth(double height) => _kids.fold(
    0.0,
    (s, k) => s + k.getMaxIntrinsicWidth(height).ceilToDouble(),
  );

  @override
  double computeMinIntrinsicHeight(double width) => _runs(width).height;

  @override
  double computeMaxIntrinsicHeight(double width) => _runs(width).height;

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      constraints.constrain(_runs(constraints.maxWidth));

  @override
  void performLayout() {
    final width = constraints.maxWidth.isFinite
        ? constraints.maxWidth
        : computeMaxIntrinsicWidth(double.infinity);
    size = constraints.constrain(_runs(width, place: true));
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) {
    defaultPaint(context, offset);
    if (_stroke <= 0) return;
    final kids = _kids;
    final paint = Paint()..color = _seam;
    for (var i = 1; i < kids.length; i++) {
      if (i == _chosen || i - 1 == _chosen) continue;
      final a = kids[i - 1].parentData! as _SegmentData;
      final b = kids[i].parentData! as _SegmentData;
      // A new run starts on the next line: no seam across the wrap.
      if (a.offset.dy != b.offset.dy) continue;
      final x = _textDirection == TextDirection.ltr ? b.offset.dx : a.offset.dx;
      context.canvas.drawRect(
        Rect.fromLTWH(
          offset.dx + x - _stroke / 2,
          offset.dy + b.offset.dy,
          _stroke,
          kids[i].size.height,
        ),
        paint,
      );
    }
  }
}

// The fewest runs that hold segments [own] wide in [width], their counts as
// even as they go and the longer runs first: four take two and two, not
// three and one; five take three and two.
List<List<int>> _balancedRuns(List<double> own, double width) {
  final n = own.length;
  for (var rows = 2; rows < n; rows++) {
    final runs = <List<int>>[];
    var at = 0;
    for (var r = 0; r < rows; r++) {
      final count = n ~/ rows + (r < n % rows ? 1 : 0);
      runs.add([for (var i = at; i < at + count; i++) i]);
      at += count;
    }
    if (runs.every((run) => run.fold(0.0, (s, i) => s + own[i]) <= width)) {
      return runs;
    }
  }
  return [
    for (var i = 0; i < n; i++) [i],
  ];
}

class _SegmentRims extends CustomPainter {
  const _SegmentRims({
    required this.shape,
    required this.rim,
    required this.line,
    required this.count,
    required this.stroke,
    required this.direction,
  });

  final ShapeBorder shape;
  final Color rim;
  final Color line;
  final int count;
  final double stroke;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    if (stroke <= 0) return;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    canvas.drawPath(
      shape.getOuterPath(rect, textDirection: direction),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = rim,
    );
  }

  @override
  bool shouldRepaint(_SegmentRims old) =>
      old.shape != shape ||
      old.rim != rim ||
      old.line != line ||
      old.count != count ||
      old.stroke != stroke ||
      old.direction != direction;
}

/// Tabs, of which one is selected.
///
/// They are one Tab stop with the arrow keys between them. Tabs that don't fit
/// scroll.
///
/// ```dart
/// LacquerTabBar<String>(tabs: const [LacquerSegment(value: 'all', label: Text('All')), LacquerSegment(value: 'reading', label: Text('Reading'))], value: tab, onChanged: setTab)
/// ```
class LacquerTabBar<T> extends StatefulWidget {
  /// A row of [tabs].
  const LacquerTabBar({
    super.key,
    required this.tabs,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.style,
  }) : assert(tabs.length >= 2);

  /// The tabs, in order.
  final List<LacquerSegment<T>> tabs;

  /// The value of the selected tab.
  final T value;

  /// Called with the value of the tab the user chose; null disables it.
  final ValueChanged<T>? onChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [LacquerThemeData.tabStyle].
  ///
  /// `backgroundColor` is that of the selected tab. Also uses `sideColor`.
  final LacquerStyle? style;

  @override
  State<LacquerTabBar<T>> createState() => _LacquerTabBarState<T>();
}

class _LacquerTabBarState<T> extends State<LacquerTabBar<T>>
    with TickerProviderStateMixin {
  late RawTabController _controller = _make();

  int get _index {
    final i = widget.tabs.indexWhere((t) => t.value == widget.value);
    return i < 0 ? 0 : i;
  }

  RawTabController _make() => RawTabController(
    motion: RawMotion.spring(
      dampingRatio: LacquerMotion.of(context).batonSpring.dampingRatio,
      stiffness: LacquerMotion.of(context).batonSpring.stiffness,
    ),
    length: widget.tabs.length,
    initialIndex: _index,
    vsync: this,
  )..addListener(_chosen);

  void _chosen() {
    final i = _controller.index;
    if (i != _index) widget.onChanged?.call(widget.tabs[i].value);
  }

  @override
  void didUpdateWidget(LacquerTabBar<T> old) {
    super.didUpdateWidget(old);
    if (widget.tabs.length != _controller.length) {
      final was = _controller..removeListener(_chosen);
      _controller = _make();
      WidgetsBinding.instance.addPostFrameCallback((_) => was.dispose());
    } else if (_index != _controller.index) {
      _controller.animateTo(_index);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final styles = [widget.style, theme.tabStyle];
    final bar = RawTabBar(
      controller: _controller,
      semanticLabel: widget.semanticLabel,
      isScrollable: true,
      tabs: [
        for (final s in widget.tabs)
          RawTab(
            label: s.semanticLabel ?? lacquerTextOf(s.label) ?? '',
            enabled: widget.onChanged != null,
          ),
      ],
      // The chosen tab's plaque of lacquer, sliding to the next one.
      indicatorBuilder: (context, details) {
        final chosen = RawStyleOf(styles, const {WidgetState.selected});
        final fill = chosen.backgroundColor ?? c.lacquer;
        final radius = theme.shapeScheme.corners.extraSmall;
        // The plaque in the style's outline when it gives one.
        final outline =
            chosen.shape != null ||
                chosen.borderRadius != null ||
                chosen.corners != null
            ? lacquerShape(
                theme,
                RawCorner.extraSmall,
                corners: chosen.corners,
                shape: chosen.shape,
                borderRadius: chosen.borderRadius,
              )
            : null;
        // Open at its foot, it stands on the bar's rule: 7 under the bar's
        // top, its foot on the rule's top edge, square there.
        return Padding(
          padding: EdgeInsets.only(top: 7, bottom: theme.stroke),
          child: DecoratedBox(
            decoration: outline == null
                ? BoxDecoration(
                    color: fill,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(radius),
                    ),
                  )
                : ShapeDecoration(color: fill, shape: outline),
            // The plaque's filet arch, in light brass on the lacquer.
            child: CustomPaint(
              painter: LacquerTrimPainter(
                theme.trim,
                c.lineOnLacquer,
                shape: LacquerTrimShape.arch,
                radius: radius,
                outline: outline,
                direction: Directionality.of(context),
                stroke: theme.stroke,
              ),
            ),
          ),
        );
      },
      indicatorPosition: DecorationPosition.background,
      tabBuilder: (context, tab, details) {
        final s = widget.tabs[details.index];
        final chosen = details.index == _controller.index;
        // How much of this tab the plaque covers as it slides, and from
        // which end: it comes from, and leaves toward, the tab on that side.
        final covered = details.selection;
        final fromStart = _controller.animation.value <= details.index;
        return LacquerStateSprings(
          states: details.states,
          selected: chosen,
          builder: (context, v, _) {
            final off = details.states.contains(WidgetState.disabled);
            final layered = RawStyleOf(styles, {
              ...details.states,
              if (chosen) WidgetState.selected,
            });
            final bare = RawStyleOf(
              styles,
              details.states.difference({WidgetState.selected}),
            );
            final plaque = RawStyleOf(styles, {
              ...details.states,
              WidgetState.selected,
            });
            final rest = Color.lerp(c.textMuted, c.text, v.hover)!;
            // The words off the plaque and on it: each keeps its own
            // colour whole, so they read on both as the plaque slides under.
            final ink = off
                ? c.textDisabled
                : bare.foregroundColor ?? Color.lerp(rest, c.accent, v.press)!;
            final onPlaque = off
                ? c.textDisabled
                : plaque.foregroundColor ?? c.onLacquer;
            final direction = Directionality.of(context);
            return RawTapTargetPadding(
              child: ConstrainedBox(
                constraints: lacquerConstraints(layered, minHeight: 48),
                child: CustomPaint(
                  // A press shades the place where the plaque stands, or would.
                  // Under a mouse the words alone answer.
                  painter: _TabPolish(
                    off
                        ? const Color(0x00000000)
                        : lacquerPlateOverlay(
                            LacquerStateValues(
                              hover: 0,
                              press: v.press,
                              focus: v.focus,
                              select: v.select,
                            ),
                            Color.lerp(c.text, c.onLacquer, covered)!,
                            metal: c.metal,
                            sheen: theme.ornament.polish,
                          ),
                    theme.shapeScheme.corners.extraSmall,
                    theme.stroke,
                  ),
                  // Keyboard focus: the end lines inlaid inside the tab's
                  // ends, nothing behind its words; on the plaque they take
                  // its words' light colour, brass on lacquer barely showing.
                  foregroundPainter: _TabLines(
                    Color.lerp(
                      c.accent,
                      c.onLacquer,
                      v.select.clamp(0.0, 1.0),
                    )!,
                    v.focus,
                  ),
                  child: _SplitInk(
                    covered: covered,
                    fromLeft: fromStart == (direction == TextDirection.ltr),
                    on: onPlaque,
                    off: ink,
                    child: Padding(
                      padding:
                          layered.padding(direction) ??
                          const EdgeInsets.fromLTRB(18, 10, 18, 10),
                      // A press sinks the words a pixel, as a key's do.
                      child: Transform.translate(
                        offset: Offset(0, off ? 0 : v.press),
                        child: LacquerLabel(
                          icon: s.icon,
                          iconSize: layered.iconSize ?? 16,
                          style: theme.textTheme.body
                              .copyWith(
                                fontSize: 14.5,
                                color: covered >= 1 ? onPlaque : ink,
                              )
                              .merge(layered.textStyle),
                          child: s.label,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
    final rest = RawStyleOf(styles, {
      if (widget.onChanged == null) WidgetState.disabled,
    });
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom:
              lacquerStateSide(rest, theme) ??
              BorderSide(color: rest.sideColor ?? c.metal, width: theme.stroke),
        ),
      ),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        heightFactor: 1,
        child: bar,
      ),
    );
  }
}

// A tab's shade under a press, where the chosen tab's plaque stands (7 inside the
// tab's top, its foot on the rule [stroke] wide).
class _TabPolish extends CustomPainter {
  const _TabPolish(this.color, this.radius, this.stroke);

  final Color color;
  final double radius;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    if (color.a == 0) return;
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTRB(0, 7, size.width, size.height - stroke),
        topLeft: Radius.circular(radius),
        topRight: Radius.circular(radius),
      ),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_TabPolish old) =>
      old.color != color || old.radius != radius || old.stroke != stroke;
}

// A tab's words while the plaque slides under them: [on] over the part the
// plaque covers ([covered] of the tab's width, from its left or its right),
// [off] over the rest, split at the plaque's edge. At rest (all or none of it
// covered) the child paints as it is.
class _SplitInk extends SingleChildRenderObjectWidget {
  const _SplitInk({
    required this.covered,
    required this.fromLeft,
    required this.on,
    required this.off,
    super.child,
  });

  final double covered;
  final bool fromLeft;
  final Color on;
  final Color off;

  @override
  _RenderSplitInk createRenderObject(BuildContext context) =>
      _RenderSplitInk(covered, fromLeft, on, off);

  @override
  void updateRenderObject(BuildContext context, _RenderSplitInk renderObject) {
    renderObject
      ..covered = covered
      ..fromLeft = fromLeft
      ..on = on
      ..off = off;
  }
}

class _RenderSplitInk extends RenderProxyBox {
  _RenderSplitInk(this._covered, this._fromLeft, this._on, this._off);

  double _covered;
  set covered(double value) {
    if (value == _covered) return;
    final was = _splits;
    _covered = value;
    if (was != _splits) markNeedsCompositingBitsUpdate();
    markNeedsPaint();
  }

  bool _fromLeft;
  set fromLeft(bool value) {
    if (value == _fromLeft) return;
    _fromLeft = value;
    markNeedsPaint();
  }

  Color _on;
  set on(Color value) {
    if (value == _on) return;
    _on = value;
    markNeedsPaint();
  }

  Color _off;
  set off(Color value) {
    if (value == _off) return;
    _off = value;
    markNeedsPaint();
  }

  bool get _splits => _covered > 0 && _covered < 1;

  @override
  bool get alwaysNeedsCompositing => child != null && _splits;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null || !_splits) {
      layer = null;
      super.paint(context, offset);
      return;
    }
    final at = _fromLeft ? _covered : 1 - _covered;
    final mask = (layer as ShaderMaskLayer?) ?? ShaderMaskLayer();
    mask
      ..shader = RawLinearGradient(
        colors: _fromLeft ? [_on, _on, _off, _off] : [_off, _off, _on, _on],
        stops: [0, at, at, 1],
      ).createShader(Offset.zero & size)
      ..maskRect = offset & size
      ..blendMode = BlendMode.srcIn;
    layer = mask;
    context.pushLayer(mask, super.paint, offset);
  }
}

class _TabLines extends CustomPainter {
  const _TabLines(this.color, this.t);

  final Color color;
  final double t;

  @override
  void paint(Canvas canvas, Size size) => lacquerPaintEndLines(
    canvas,
    Rect.fromLTRB(0, 10, size.width, size.height - 10),
    color,
    t,
    inset: 7,
  );

  @override
  bool shouldRepaint(_TabLines old) => old.color != color || old.t != t;
}

/// The colours of a palette side by side, for a setting where people choose
/// one.
///
/// It fits at the end of a row, as with [LacquerRadioGroup.secondaryOf]. A
/// screen reader skips it, so give the row a label.
///
/// ```dart
/// LacquerRadioGroup<RawNamedPalette>(options: [LacquerThemeData.defaultPalette, ownPalette], groupValue: palette, labelOf: (p) => p.label, secondaryOf: (p) => LacquerPaletteSwatch(palette: p), onChanged: (p) => setState(() => palette = p))
/// ```
class LacquerPaletteSwatch extends StatelessWidget {
  /// The squares of [palette].
  const LacquerPaletteSwatch({
    super.key,
    required this.palette,
    this.brightness,
    this.style,
  });

  /// The palette.
  final RawNamedPalette palette;

  /// Whether it shows the colours of light or of dark mode; null follows the
  /// theme.
  final Brightness? brightness;

  /// Its style. The theme has none for it.
  ///
  /// Uses only `sideColor`, `side`, `shape`, `borderRadius`, `corners`,
  /// `minimumSize`, `maximumSize` and `fixedSize`.
  final LacquerStyle? style;

  /// Its size, unless the style sets another.
  static const Size size = Size(40, 16);

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([style], const {});
    final inks = palette.swatchesFor(brightness ?? c.brightness);
    final stroke = theme.stroke;
    final shape = lacquerShape(
      theme,
      RawCorner.extraSmall,
      side: BorderSide(color: c.lineStrong, width: stroke),
      styleSide: look.side,
      corners: look.corners,
      shape: look.shape,
      borderRadius: look.borderRadius,
    );
    return ExcludeSemantics(
      child: SizedBox.fromSize(
        size: lacquerSizeOf(look, size),
        child: ClipPath(
          clipper: ShapeBorderClipper(
            shape: shape,
            textDirection: Directionality.of(context),
          ),
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: ShapeDecoration(shape: shape),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, ink) in inks.indexed) ...[
                  if (i > 0)
                    SizedBox(
                      width: stroke,
                      child: ColoredBox(color: look.sideColor ?? c.metal),
                    ),
                  Expanded(child: ColoredBox(color: ink)),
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
      )
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}
