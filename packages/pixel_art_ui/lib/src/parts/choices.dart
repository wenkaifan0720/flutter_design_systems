import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/motion.dart';
import '../grid/shape.dart';
import '../theme/colors.dart';
import '../theme/materials.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'focus.dart';

final PixelBitmap _check = PixelBitmap(const [
  '......#',
  '.....##',
  '#...##.',
  '##.##..',
  '.###...',
  '..#....',
]);

MouseCursor _cursor() => WidgetStateMouseCursor.resolveWith(
  (states) => states.contains(WidgetState.disabled)
      ? SystemMouseCursors.basic
      : SystemMouseCursors.click,
);

void _bevel(
  PixelCanvas canvas,
  PixelShape s,
  PixelRamp r,
  PixelEffects effects, {
  int dx = 0,
  int dy = 0,
  bool sunk = false,
}) {
  if (!effects.bevels) return;
  final (light, shade) = s.erode().bevel(rtl: canvas.rtl);
  canvas.runs(light, sunk ? r.band : r.light, dx: dx, dy: dy);
  if (!sunk) canvas.runs(shade, r.shade, dx: dx, dy: dy);
}

/// A check box: an empty well, or a key in the fill colour with a pixel
/// check (a bar when mixed). In error its edge is the danger colour.
///
/// ```dart
/// PixelCheckbox(value: done, onChanged: (v) => setState(() => done = v!))
/// ```
///
/// {@category Choices}
class PixelCheckbox extends StatelessWidget {
  /// A check box showing [value].
  const PixelCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.tristate = false,
    this.isError = false,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
  }) : assert(tristate || value != null);

  /// Whether it is checked; null for mixed when [tristate].
  final bool? value;

  /// Called with the next value; null turns it off.
  final ValueChanged<bool?>? onChanged;

  /// Whether a press passes through mixed.
  final bool tristate;

  /// Whether it is in error.
  final bool isError;

  /// What a screen reader calls it.
  final String? semanticLabel;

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
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final change = onChanged;
    return RawButton(
      role: RawButtonRole.checkbox,
      onPressed: change == null ? null : () => change(_next),
      checked: value ?? false,
      mixed: tristate && value == null,
      isError: isError,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      statesController: statesController,
      mouseCursor: _cursor(),
      builder: (context, states, _) {
        final disabled = states.contains(WidgetState.disabled);
        final hovered = states.contains(WidgetState.hovered);
        final pressed = states.contains(WidgetState.pressed);
        final error = isError || states.contains(WidgetState.error);
        final on = value != false;
        return PixelFocusMark(
          shown: states.contains(WidgetState.focused),
          child: PixelPaint(
            size: (10, 10),
            painter: (canvas) {
              if (on && !disabled) {
                final s = PixelShape.box(10, 10, PixelCorners.small);
                final r = error ? c.danger : c.fill;
                canvas.shape(
                  s,
                  pressed
                      ? r.shade
                      : hovered
                      ? Color.lerp(r.face, r.light, 0.5)!
                      : r.face,
                );
                _bevel(canvas, s, r, theme.effects, sunk: pressed);
                canvas.runs(s.outline(), r.edge);
                if (value == null) {
                  canvas.rect(2, 4, 6, 2, r.onFace);
                } else {
                  canvas.bitmap(_check, 2, 2, r.onFace);
                }
                return;
              }
              canvas.well(
                colors: c,
                effects: theme.effects,
                corner: PixelCorners.small,
                hovered: hovered,
                disabled: disabled,
                error: error,
                fill: pressed ? c.well.band : null,
              );
              if (on) {
                if (value == null) {
                  canvas.rect(2, 4, 6, 2, c.textFaint);
                } else {
                  canvas.bitmap(_check, 2, 2, c.textFaint);
                }
              }
            },
          ),
        );
      },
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

/// A radio button: a round well, a pixel gem in the fill colour when chosen.
///
/// ```dart
/// PixelRadio<String>(value: 'week', groupValue: span, onChanged: (v) => setState(() => span = v!))
/// ```
///
/// {@category Choices}
class PixelRadio<T> extends StatelessWidget {
  /// The radio for [value] in a group showing [groupValue].
  const PixelRadio({
    super.key,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
  });

  /// The value it stands for.
  final T value;

  /// The group's value.
  final T? groupValue;

  /// Called with [value] when chosen; null turns it off.
  final ValueChanged<T?>? onChanged;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Whether it takes focus when it first appears.
  final bool autofocus;

  /// Its states, to read them or hold one on.
  final WidgetStatesController? statesController;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final change = onChanged;
    final chosen = value == groupValue;
    return RawButton(
      role: RawButtonRole.radio,
      onPressed: change == null ? null : () => change(value),
      checked: chosen,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      statesController: statesController,
      mouseCursor: _cursor(),
      builder: (context, states, _) {
        final disabled = states.contains(WidgetState.disabled);
        final error = states.contains(WidgetState.error);
        return PixelFocusMark(
          shown: states.contains(WidgetState.focused),
          child: PixelPaint(
            size: (10, 10),
            painter: (canvas) {
              canvas.well(
                colors: c,
                effects: theme.effects,
                corner: PixelCorners.large,
                hovered: states.contains(WidgetState.hovered),
                disabled: disabled,
                error: error,
                fill: states.contains(WidgetState.pressed) ? c.well.band : null,
              );
              if (!chosen) return;
              final r = error ? c.danger : c.fill;
              canvas.shape(
                PixelShape.box(4, 4, PixelCorners.small),
                disabled ? c.textFaint : r.face,
                dx: 3,
                dy: 3,
              );
              if (!disabled && theme.effects.bevels) {
                canvas
                  ..startRect(4, 3, 1, 1, r.light)
                  ..startRect(3, 4, 1, 1, r.light);
              }
            },
          ),
        );
      },
    );
  }
}

/// A switch: a track (a well when off, the fill colour when on) and a round
/// thumb that steps across it in four frames.
///
/// ```dart
/// PixelSwitch(value: reminders, onChanged: (v) => setState(() => reminders = v))
/// ```
///
/// {@category Choices}
class PixelSwitch extends StatelessWidget {
  /// A switch showing [value].
  const PixelSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
  });

  /// Whether it is on.
  final bool value;

  /// Called with the next value; null turns it off.
  final ValueChanged<bool>? onChanged;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Whether it takes focus when it first appears.
  final bool autofocus;

  /// Its states, to read them or hold one on.
  final WidgetStatesController? statesController;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final change = onChanged;
    return RawButton(
      role: RawButtonRole.toggleSwitch,
      onPressed: change == null ? null : () => change(!value),
      checked: value,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      statesController: statesController,
      mouseCursor: _cursor(),
      builder: (context, states, _) => PixelFocusMark(
        shown: states.contains(WidgetState.focused),
        child: PixelFrames(
          value: value,
          frames: 4,
          motion: theme.motion,
          builder: (context, frame) =>
              PixelSwitchFace(frame: frame, states: states),
        ),
      ),
    );
  }
}

/// A switch drawn at [frame] of its travel (0 off, 4 on) in [states]: for
/// motion strips and parts of an app's own.
///
/// {@category Choices}
class PixelSwitchFace extends StatelessWidget {
  /// The switch at [frame].
  const PixelSwitchFace({
    super.key,
    required this.frame,
    this.states = const {},
  });

  /// Its travel, 0 (off) to 4 (on).
  final int frame;

  /// The states it is drawn in.
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final effects = theme.effects;
    final disabled = states.contains(WidgetState.disabled);
    final hovered = states.contains(WidgetState.hovered);
    final pressed = states.contains(WidgetState.pressed);
    final on = frame >= 2;
    const tw = 22, th = 12;
    return PixelPaint(
      size: (tw, th),
      painter: (canvas) {
        if (on && !disabled) {
          final s = PixelShape.box(tw, th, PixelCorners.large);
          canvas.shape(
            s,
            hovered ? Color.lerp(c.fill.face, c.fill.light, 0.5)! : c.fill.face,
          );
          if (effects.bevels) {
            final (light, shade) = s.erode().bevel(rtl: canvas.rtl);
            canvas
              ..runs(light, c.fill.band)
              ..runs(shade, c.fill.light);
          }
          canvas.runs(s.outline(), c.fill.edge);
        } else {
          canvas.well(
            colors: c,
            effects: effects,
            corner: PixelCorners.large,
            hovered: hovered,
            disabled: disabled,
          );
        }
        const steps = [1, 4, 6, 9, 11];
        final x = steps[frame.clamp(0, 4)];
        final tx = canvas.rtl ? tw - x - 10 : x;
        final thumb = PixelShape.box(10, 10, PixelCorners.large);
        final r = c.surface;
        final face = disabled
            ? c.well.face
            : pressed
            ? r.shade
            : (c.isDark ? const Color(0xFFF4F4FF) : r.light);
        canvas.shape(thumb, face, dx: tx, dy: 1);
        if (effects.bevels && !disabled) {
          final (light, shade) = thumb.erode().bevel(rtl: canvas.rtl);
          canvas
            ..runs(light, const Color(0xFFFFFFFF), dx: tx, dy: 1)
            ..runs(
              shade,
              c.isDark ? const Color(0xFFB8BCE0) : c.well.band,
              dx: tx,
              dy: 1,
            );
        }
        canvas.runs(
          thumb.outline(),
          disabled ? c.textFaint : (on ? c.fill.edge : c.well.edge),
          dx: tx,
          dy: 1,
        );
      },
    );
  }
}

/// A chip: a small key with its words; chosen, it turns the fill colour with
/// a pixel check before the words.
///
/// ```dart
/// PixelChip(label: const Text('Fiction'), selected: fiction, onSelected: (v) => setState(() => fiction = v))
/// ```
///
/// {@category Choices}
class PixelChip extends StatelessWidget {
  /// A chip reading [label].
  const PixelChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onSelected,
    this.icon,
    this.enabled = true,
    this.focusNode,
    this.statesController,
  });

  /// Its words: usually a [Text].
  final Widget label;

  /// Whether it is chosen.
  final bool selected;

  /// Called with the next choice; null shows it as a plain tag.
  final ValueChanged<bool>? onSelected;

  /// A glyph before the words when not chosen.
  final Widget? icon;

  /// Whether it can be pressed; a chip turned off is dithered back.
  final bool enabled;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Its states, to read them or hold one on.
  final WidgetStatesController? statesController;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final change = onSelected;
    return RawButton(
      onPressed: change == null || !enabled ? null : () => change(!selected),
      selected: selected,
      semanticSelected: change == null ? null : selected,
      focusNode: focusNode,
      statesController: statesController,
      mouseCursor: _cursor(),
      builder: (context, states, _) {
        final disabled = !enabled;
        final hovered = states.contains(WidgetState.hovered);
        final pressed = states.contains(WidgetState.pressed);
        final r = selected ? c.fill : c.key;
        final ink = disabled ? c.textFaint : r.onFace;
        final u = PixelGrid.of(context).unit;
        final glyph = icon;
        return PixelFocusMark(
          shown: states.contains(WidgetState.focused),
          child: PixelPaint(
            painter: (canvas) {
              final s = PixelShape.box(
                canvas.width,
                canvas.height,
                PixelCorners.small,
              );
              if (disabled) {
                canvas
                  ..shape(s, c.well.face)
                  ..ditherShape(s, c.background, 8)
                  ..runs(s.outline(), c.textFaint);
                return;
              }
              canvas.shape(
                s,
                pressed
                    ? r.shade
                    : hovered
                    ? Color.lerp(r.face, r.light, 0.5)!
                    : r.face,
              );
              _bevel(canvas, s, r, theme.effects, sunk: pressed);
              canvas.runs(s.outline(), r.edge);
            },
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                4 * u,
                2 * u,
                5 * u,
                2 * u,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (selected) ...[
                    PixelPaint(
                      size: (7, 6),
                      painter: (canvas) => canvas.bitmap(_check, 0, 0, ink),
                    ),
                    const PixelGapX(2),
                  ] else if (glyph != null) ...[
                    IconTheme.merge(
                      data: IconThemeData(color: ink),
                      child: glyph,
                    ),
                    const PixelGapX(2),
                  ],
                  Flexible(
                    child: pixelLabel(
                      label,
                      style: theme.textTheme.label,
                      color: ink,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      FlagProperty('selected', value: selected, ifTrue: 'selected'),
    );
  }
}
