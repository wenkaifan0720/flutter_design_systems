/// Sketch's choices: a box drawn round a pencil tick, a circle round an
/// inked dot, a pill whose track hatches when on, a row of segments whose
/// chosen one is drawn twice in the ink, chips, and tabs whose chosen one
/// is underlined twice. Focus after a key: the scribble under the words
/// (a segment's, a chip's, a tab's, a labelled control's), or a light hatch
/// inside a small control's face.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'internal/group_radio.dart';
import 'internal/spring.dart';
import 'internal/state_wash.dart';
import 'pencil.dart';
import 'effects.dart';
import 'theme.dart';

/// One option of a [SketchSegmentedButton] or a [SketchTabBar]: its
/// [value], its handwritten [label] and an optional [icon].
///
/// ```dart
/// const SketchSegment(value: 'reading', label: 'Reading')
/// ```
@immutable
class SketchSegment<T> {
  /// An option.
  const SketchSegment({
    required this.value,
    required this.label,
    this.icon,
    this.semanticLabel,
  });

  /// What choosing it chooses.
  final T value;

  /// Its words.
  final String label;

  /// A glyph before its words.
  final IconData? icon;

  /// Its name for a screen reader, when its words are not.
  final String? semanticLabel;
}

Color? _wash(SketchColors c, Set<WidgetState> states) =>
    states.contains(WidgetState.disabled)
    ? null
    : states.contains(WidgetState.pressed)
    ? c.pressWash
    : states.contains(WidgetState.hovered)
    ? c.hoverWash
    : null;

// A pencil tick (or a dash for mixed), drawn on as it appears.
class _Tick extends StatelessWidget {
  const _Tick({
    required this.value,
    required this.color,
    required this.seed,
    this.halo,
  });

  final bool? value;
  final Color color;
  final int seed;
  final Color? halo;

  @override
  Widget build(BuildContext context) {
    // Without draw-on (SketchEffects.drawOn) the tick appears whole.
    if (!SketchTheme.of(context).effects.drawOn) {
      return CustomPaint(
        painter: _TickPainter(
          t: value == false ? 0 : 1,
          mixed: value == null,
          color: color,
          halo: halo,
          seed: seed,
        ),
      );
    }
    return SketchSpringValue(
      value: value == false ? 0 : 1,
      spring: SketchMotion.scribble,
      builder: (context, t, _) => CustomPaint(
        painter: _TickPainter(
          t: t.clamp(0.0, 1.0),
          mixed: value == null,
          color: color,
          halo: halo,
          seed: seed,
        ),
      ),
    );
  }
}

class _TickPainter extends CustomPainter {
  const _TickPainter({
    required this.t,
    required this.mixed,
    required this.color,
    required this.seed,
    this.halo,
  });

  final double t;
  final bool mixed;
  final Color color;
  final int seed;

  // The box's fill, two pixels either side of the tick, under it.
  final Color? halo;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0.001) return;
    final s = size.shortestSide / 20;
    final r = SketchRandom(seed);
    final p = Path();
    if (mixed) {
      SketchPencil.stroke(
        p,
        r,
        Offset(5 * s, 10 * s),
        Offset(15 * s, 10 * s),
        0.5,
        0,
      );
    } else {
      final a = Offset(4.5 * s, 10.5 * s);
      final b = Offset(8.5 * s, 14.5 * s);
      final e = Offset(15.5 * s, 5.5 * s);
      p
        ..moveTo(a.dx, a.dy)
        ..quadraticBezierTo(
          (a.dx + b.dx) / 2 + 0.4 * r.next(),
          (a.dy + b.dy) / 2,
          b.dx,
          b.dy,
        )
        ..quadraticBezierTo(
          (b.dx + e.dx) / 2 - 0.6 * r.next(),
          (b.dy + e.dy) / 2 + 0.6,
          e.dx,
          e.dy,
        );
    }
    final drawn = SketchPencil.drawn(p, t);
    final under = halo;
    if (under != null) {
      canvas.drawPath(
        drawn,
        Paint()
          ..color = under
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2 * s + 4
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
    canvas.drawPath(
      drawn,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2 * s
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_TickPainter old) =>
      old.t != t ||
      old.mixed != mixed ||
      old.color != color ||
      old.halo != halo ||
      old.seed != seed;
}

/// A checkbox: a small box drawn round a pencil tick, filled with the ink
/// when ticked. [value] null is mixed (with [tristate]). [isError] draws
/// the box in the danger ink, twice. With a [label] the words stand beside it and
/// the row is the target: the box stands on the row's start edge, where a
/// field's box and its label start in a column of fields, its wash reaching
/// past it outward. Focus after a key: the pencil zigzag under the
/// [label]; without one, a light hatch inside the box.
///
/// ```dart
/// SketchCheckbox(value: lent, onChanged: (v) => setState(() => lent = v!), label: const Text('Lent to a friend'))
/// ```
class SketchCheckbox extends StatelessWidget {
  /// A checkbox.
  const SketchCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.tristate = false,
    this.isError = false,
    this.label,
    this.semanticLabel,
    this.focusNode,
    this.style,
  });

  /// Ticked, not, or (with [tristate]) null for mixed.
  final bool? value;

  /// Called with the next value; null turns it off.
  final ValueChanged<bool?>? onChanged;

  /// Whether null (mixed) is one of its values.
  final bool tristate;

  /// Whether its value is wrong.
  final bool isError;

  /// Its words, beside the box at its end; the row is the target and a
  /// screen reader reads them as its name.
  final Widget? label;

  /// What a screen reader calls it; [label]'s words when null.
  final String? semanticLabel;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Overrides, over [SketchThemeData.toggleStyle]: [RawStyle.fill] and
  /// [RawStyle.edge] the box's, [RawStyle.corners] its corners' steps.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final change = onChanged;
    final words = label;
    return RawButton(
      mergeSemantics: words != null,
      onPressed: change == null
          ? null
          : () => change(switch (value) {
              false => true,
              true => tristate ? null : false,
              null => false,
            }),
      focusNode: focusNode,
      checked: value ?? false,
      mixed: value == null,
      isError: isError,
      semanticLabel: semanticLabel,
      builder: (context, states, _) {
        final layered = RawStyleOf([style, theme.toggleStyle], states);
        final off = states.contains(WidgetState.disabled);
        final on = value != false;
        final ink = isError ? c.danger : c.accent;
        final focused = states.contains(WidgetState.focused);
        final fill =
            layered.fill ??
            (off
                ? c.disabledFill
                : on
                ? ink
                : c.sunk);
        // The hatch shows focus inside a box with no words beside it.
        final hatched = focused && words == null;
        final box = RawTapTargetPadding(
          child: SizedBox.square(
            dimension: 40,
            child: SketchStateWash(
              wash: _wash(c, states),
              child: Center(
                child: SizedBox.square(
                  dimension: SketchMetrics.checkSide,
                  child: SketchFrame(
                    seed: sketchSeed('check$semanticLabel'),
                    ink: SketchInk(
                      fill: fill,
                      edge:
                          layered.edge ??
                          (off
                              ? c.inkFaint
                              : on || isError
                              ? ink
                              : c.pencil),
                      focus: !hatched
                          ? null
                          : on
                          ? (isError ? c.onDanger : c.onAccent)
                          : ink,
                      // Wrong: the box in the danger ink, twice.
                      emphasis: isError && !off ? 1 : 0,
                      stroke: theme.stroke,
                      radii: theme.radiiFor(
                        const RawCorners.all(RawCorner.extraSmall),
                        const Size.square(SketchMetrics.checkSide),
                        override: layered.corners,
                      ),
                    ),
                    child: _Tick(
                      value: value,
                      color: off
                          ? c.inkDisabled
                          : (isError ? c.onDanger : c.onAccent),
                      // Over the hatch the tick stands on a halo of the
                      // box's fill, so no stroke of the hatch runs into it.
                      halo: hatched ? fill : null,
                      seed: sketchSeed(semanticLabel),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        if (words == null) return box;
        return ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _OnKeyline(child: box),
              const SizedBox(width: _keylineGap),
              Flexible(
                child: SketchScribble(
                  shown: focused,
                  child: RawCapCenter(
                    capHeightFactor: theme.textTheme.handCapHeightFactor,
                    child: DefaultTextStyle.merge(
                      style: theme.textTheme.label.copyWith(
                        color: off ? c.inkDisabled : c.ink,
                      ),
                      child: words,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool>('value', value, ifNull: 'mixed'))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

// The gap between a small control's box on the keyline and its words: the
// words stand where they stood from the box when its 40 px face was laid
// out whole (14 from its edge).
const double _keylineGap =
    SketchSpacing.tight +
    (SketchMetrics.stateWash - SketchMetrics.checkSide) / 2;

// A small control's 40 px face beside its words, laid out as wide as its
// drawn box, so the box stands on the row's start edge (a column's keyline,
// where a field's box and label start); the wash round it reaches past the
// edge outward and the row is the target.
class _OnKeyline extends StatelessWidget {
  const _OnKeyline({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: SketchMetrics.checkSide,
    child: OverflowBox(
      minWidth: 0,
      maxWidth: double.infinity,
      fit: OverflowBoxFit.deferToChild,
      child: child,
    ),
  );
}

/// A radio's face for [states]: a circle drawn round, an inked dot drawn
/// in when chosen; after a key, with [showsFocus], a light hatch inside the
/// circle under the dot. What [SketchRadioGroup] draws beside each
/// option's words, whose zigzag shows the focus there instead.
class SketchRadioFace extends StatelessWidget {
  /// The face.
  const SketchRadioFace({
    super.key,
    required this.states,
    this.seed = 0x4ad1,
    this.showsFocus = true,
  });

  /// The radio's states.
  final Set<WidgetState> states;

  /// The seed its lines are drawn from.
  final int seed;

  /// Whether the face shows the keyboard's focus; false where words beside
  /// it show it.
  final bool showsFocus;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final off = states.contains(WidgetState.disabled);
    final on = states.contains(WidgetState.selected);
    final fill = off ? c.disabledFill : c.sunk;
    final hatched = showsFocus && states.contains(WidgetState.focused);
    return SizedBox.square(
      dimension: 40,
      child: SketchStateWash(
        wash: _wash(c, states),
        child: Center(
          child: SizedBox.square(
            dimension: SketchMetrics.checkSide,
            child: SketchFrame(
              seed: seed,
              ink: SketchInk(
                round: true,
                fill: fill,
                edge: off
                    ? c.inkFaint
                    : on
                    ? c.accent
                    : c.pencil,
                focus: hatched ? c.accent : null,
                stroke: theme.stroke,
              ),
              child: Center(
                child: SketchSpringValue(
                  value: on ? 1 : 0,
                  spring: SketchMotion.state,
                  builder: (context, t, _) {
                    final dot = SizedBox.square(
                      dimension: 10 * t.clamp(0.0, 1.0),
                      child: t <= 0.01
                          ? null
                          : SketchFrame(
                              seed: seed ^ 0x3c,
                              ink: SketchInk(
                                round: true,
                                fill: off ? c.inkDisabled : c.accent,
                                edge: off ? c.inkDisabled : c.accent,
                                stroke: 1.2,
                              ),
                            ),
                    );
                    if (!hatched || t <= 0.01) return dot;
                    // Over the hatch the dot stands on a halo of the
                    // face's fill, so no stroke of the hatch runs into it.
                    return DecoratedBox(
                      decoration: ShapeDecoration(
                        shape: const CircleBorder(),
                        color: fill,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(2.5),
                        child: dot,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A group of radios, one per option, each a circle drawn round an inked
/// dot beside its handwritten words, the row its target; one Tab stop,
/// the arrows choose (Flutter's `RadioGroup`). Each circle stands on the
/// row's start edge, where a field's box and its label start in a column of
/// fields. [secondaryOf] puts a widget after an option's words (a palette's
/// swatches), as `RadioListTile.secondary` does.
///
/// ```dart
/// SketchRadioGroup<String>(options: const ['Paper', 'Ebook', 'Audio'], groupValue: format, labelOf: (v) => v, onChanged: setFormat)
/// ```
class SketchRadioGroup<T> extends StatelessWidget {
  /// A group of radios.
  const SketchRadioGroup({
    super.key,
    required this.options,
    required this.groupValue,
    required this.labelOf,
    required this.onChanged,
    this.isEnabled,
    this.direction = Axis.vertical,
    this.semanticLabel,
    this.secondaryOf,
  });

  /// The options, in order.
  final List<T> options;

  /// The chosen one, or null.
  final T? groupValue;

  /// Each option's words.
  final String Function(T value) labelOf;

  /// What shows after an option's words, as `RadioListTile.secondary` does
  /// (a palette's swatches); null, or a null return, shows nothing. It only
  /// shows: a screen reader hears the words.
  final Widget? Function(T value)? secondaryOf;

  /// Called with a new choice; null turns the group off.
  final ValueChanged<T>? onChanged;

  /// Whether one option can be chosen; all can when null.
  final bool Function(T value)? isEnabled;

  /// Down the page or along a row.
  final Axis direction;

  /// What a screen reader calls the group.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final change = onChanged;
    final rows = [
      for (final option in options)
        SketchGroupRadio<T>(
          key: ObjectKey(option),
          value: option,
          enabled: change != null && (isEnabled?.call(option) ?? true),
          label: labelOf(option),
          builder: (context, states) {
            final off = states.contains(WidgetState.disabled);
            final secondary = secondaryOf?.call(option);
            return ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Row(
                mainAxisSize: direction == Axis.vertical
                    ? MainAxisSize.max
                    : MainAxisSize.min,
                children: [
                  _OnKeyline(
                    child: SketchRadioFace(
                      states: states,
                      seed: sketchSeed(labelOf(option)),
                      showsFocus: false,
                    ),
                  ),
                  const SizedBox(width: _keylineGap),
                  Flexible(
                    child: SketchScribble(
                      shown: states.contains(WidgetState.focused),
                      child: RawCapCenter(
                        capHeightFactor: theme.textTheme.handCapHeightFactor,
                        child: Text(
                          labelOf(option),
                          style: theme.textTheme.label.copyWith(
                            color: off ? c.inkDisabled : c.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (secondary != null) ...[
                    const SizedBox(width: SketchSpacing.small),
                    secondary,
                  ],
                ],
              ),
            );
          },
        ),
    ];
    return SketchGroupRadios<T>(
      value: groupValue,
      onChanged: (choice) {
        if (choice != null) change?.call(choice);
      },
      semanticLabel: semanticLabel,
      child: direction == Axis.vertical
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: rows,
            )
          : Wrap(spacing: SketchSpacing.large, children: rows),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('options', options))
      ..add(DiagnosticsProperty<T>('groupValue', groupValue));
  }
}

/// A switch: a pill drawn round a round thumb that slides to the end; on,
/// the pill is drawn in the ink and its track hatched, the thumb filled.
/// The thumb off sits in the pill's end, concentric with it. Focus after a
/// key: a light hatch inside the thumb.
///
/// ```dart
/// SketchSwitch(value: reminders, onChanged: (v) => setState(() => reminders = v), semanticLabel: 'Reminders')
/// ```
class SketchSwitch extends StatelessWidget {
  /// A switch.
  const SketchSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.focusNode,
    this.style,
  });

  /// On or off.
  final bool value;

  /// Called with the next value; null turns it off.
  final ValueChanged<bool>? onChanged;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Overrides, over [SketchThemeData.toggleStyle]: [RawStyle.fill] and
  /// [RawStyle.edge] the pill's.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    return RawButton(
      onPressed: change == null ? null : () => change(!value),
      focusNode: focusNode,
      toggled: value,
      semanticLabel: semanticLabel,
      builder: (context, states, _) => RawTapTargetPadding(
        child: SketchSwitchFace(
          states: states,
          value: value,
          seed: sketchSeed(semanticLabel),
          style: style,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('value', value: value, ifTrue: 'on', ifFalse: 'off'))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

/// A switch's face for [states], on when [value]: what [SketchSwitch] and
/// a settings row draw. With [showsFocus], a light hatch inside the thumb
/// after a key; a settings row underlines its words instead.
class SketchSwitchFace extends StatelessWidget {
  /// The face.
  const SketchSwitchFace({
    super.key,
    required this.states,
    required this.value,
    this.seed = 0x5317,
    this.style,
    this.showsFocus = true,
  });

  /// The switch's states.
  final Set<WidgetState> states;

  /// On or off.
  final bool value;

  /// The seed its lines are drawn from.
  final int seed;

  /// Overrides, over [SketchThemeData.toggleStyle].
  final SketchStyle? style;

  /// Whether the face shows the keyboard's focus; false where words beside
  /// it show it.
  final bool showsFocus;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.toggleStyle], states);
    final off = states.contains(WidgetState.disabled);
    const size = SketchMetrics.switchSize;
    const thumb = SketchMetrics.switchThumb;
    final inset =
        (SketchMetrics.switchSize.height - SketchMetrics.switchThumb) / 2;
    return SizedBox(
      width: size.width,
      height: math.max(size.height, 40),
      child: SketchSpringValue(
        value: value ? 1 : 0,
        spring: SketchMotion.state,
        builder: (context, t, _) => Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: size.width,
              height: size.height,
              child: SketchFrame(
                seed: seed,
                ink: SketchInk(
                  round: true,
                  fill:
                      layered.fill ??
                      (off
                          ? c.disabledFill
                          : value
                          ? c.surface
                          : c.sunk),
                  edge:
                      layered.edge ??
                      (off
                          ? c.inkFaint
                          : value
                          ? c.accent
                          : c.pencil),
                  hatch: value && !off
                      ? c.accent.withValues(alpha: c.accent.a * 0.75)
                      : null,
                  stroke: theme.stroke,
                ),
              ),
            ),
            PositionedDirectional(
              // From the pill's start end (off) to its far end (on).
              start:
                  inset + (size.width - thumb - 2 * inset) * t.clamp(0.0, 1.0),
              width: thumb,
              height: thumb,
              child: SketchStateWash(
                wash: _wash(c, states),
                child: SketchFrame(
                  seed: seed ^ 0x77,
                  ink: SketchInk(
                    round: true,
                    fill: off
                        ? c.disabledFill
                        : value
                        ? c.accent
                        : c.raised,
                    edge: off
                        ? c.inkFaint
                        : value
                        ? c.accent
                        : c.pencil,
                    focus: showsFocus && states.contains(WidgetState.focused)
                        ? (value ? c.onAccent : c.accent)
                        : null,
                    stroke: theme.stroke,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// One segment's face: its words (and a glyph) in a cell of the row's one
// box; chosen, the cell is tinted and a pencil tick stands before the words
// (as Material's check), in place of the glyph.
Widget _segmentFace(
  SketchThemeData theme,
  Set<WidgetState> states,
  SketchSegment<Object?> s,
  SketchStyle? style,
) {
  final c = theme.colors;
  final layered = RawStyleOf([style, theme.segmentedStyle], states);
  final on = states.contains(WidgetState.selected);
  final off = states.contains(WidgetState.disabled);
  final words = off
      ? c.inkDisabled
      : on
      ? c.ink
      : c.inkMuted;
  // A chosen cell keeps its tint and takes the pointer's wash over it.
  final chosen = on
      ? (layered.fill ??
            (off ? c.disabledFill : SketchColors.mix(c.accent, 0.14, c.sunk)))
      : null;
  final wash = _wash(c, states);
  final tint = chosen == null
      ? wash
      : wash == null
      ? chosen
      : Color.alphaBlend(wash, chosen);
  return ConstrainedBox(
    constraints: BoxConstraints(minHeight: _segmentHeight(theme)),
    child: ColoredBox(
      color: tint ?? const Color(0x00000000),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: math.max(
            SketchSpacing.tight,
            SketchSpacing.small + theme.density.paddingDelta / 2,
          ),
          vertical: SketchMetrics.labelInset,
        ),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          // The scribble runs under the glyph and the words, clear of the
          // box's foot.
          child: SketchScribble(
            shown: states.contains(WidgetState.focused),
            seed: sketchSeed(s.label),
            gap: 0.5,
            band: 3,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (on)
                  SizedBox.square(
                    dimension: 16,
                    child: _Tick(
                      value: true,
                      color: layered.edge ?? (off ? c.inkDisabled : c.accent),
                      seed: sketchSeed('seg${s.label}'),
                    ),
                  )
                else if (s.icon != null)
                  Icon(s.icon, size: 16, color: words),
                if (on || s.icon != null) const SizedBox(width: 6),
                Flexible(
                  child: RawCapCenter(
                    capHeightFactor: theme.textTheme.handCapHeightFactor,
                    child: Text(
                      s.label,
                      style: theme.textTheme.label
                          .copyWith(
                            fontSize: theme.textTheme.label.fontSize! * 0.94,
                          )
                          .merge(layered.textStyle)
                          .copyWith(color: layered.foreground ?? words),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

// A segment's height: 40 (the touch floor) at the standard density; a
// looser one gives it more, a tighter one never less.
double _segmentHeight(SketchThemeData theme) => theme.density.height(
  SketchMetrics.segmentedHeight,
  least: SketchMetrics.segmentedHeight,
);

/// A segmented row: one box drawn on paper pressed in, its segments side
/// by side between straight dividers; the chosen one tinted with the ink,
/// a pencil tick before its words. One choice by
/// default (radios: one Tab stop, the arrows choose); several with
/// [multiSelectionEnabled]. When the segments' words don't fit side by
/// side (200% text, a narrow column) they stack, each the full width, and
/// keep every word.
///
/// ```dart
/// SketchSegmentedButton<String>(segments: const [SketchSegment(value: 'day', label: 'Day'), SketchSegment(value: 'night', label: 'Night')], selected: {mode}, onSelectionChanged: (s) => setMode(s.first))
/// ```
class SketchSegmentedButton<T> extends StatelessWidget {
  /// A segmented row.
  const SketchSegmentedButton({
    super.key,
    required this.segments,
    required this.selected,
    required this.onSelectionChanged,
    this.multiSelectionEnabled = false,
    this.emptySelectionAllowed = false,
    this.expand = true,
    this.semanticLabel,
    this.style,
  }) : assert(segments.length >= 2);

  /// The segments, in order.
  final List<SketchSegment<T>> segments;

  /// The chosen values.
  final Set<T> selected;

  /// Called with the new choice; null turns the row off.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// Whether several can be chosen.
  final bool multiSelectionEnabled;

  /// Whether none may be.
  final bool emptySelectionAllowed;

  /// Whether the segments share the width they are given; when their words
  /// don't fit side by side they stack whatever this says.
  final bool expand;

  /// What a screen reader calls the row.
  final String? semanticLabel;

  /// Overrides, over [SketchThemeData.segmentedStyle], for the chosen
  /// segment's box and every segment's words; [RawStyle.corners] gives the
  /// row's box and each segment's corners their steps (one per corner).
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    SketchSegment<T> of(T v) => segments.firstWhere((s) => s.value == v);
    final off = onSelectionChanged == null;
    final outer = theme.radiiFor(
      const RawCorners.all(RawCorner.medium),
      const Size(200, 40),
      override: RawStyleOf([style, theme.segmentedStyle], const {}).corners,
    );
    // The cells stand just inside the one drawn box, clipped to its
    // corners, so a chosen cell's tint never covers the line.
    final inset = theme.stroke / 2 + 1;
    Radius less(Radius r) => Radius.circular(math.max(0, r.x - inset));
    final inner = BorderRadiusDirectional.only(
      topStart: less(outer.topStart),
      topEnd: less(outer.topEnd),
      bottomStart: less(outer.bottomStart),
      bottomEnd: less(outer.bottomEnd),
    );
    Widget layout(BuildContext context, List<Widget> keys) => SketchFrame(
      seed: sketchSeed(segments.map((s) => s.label).join()),
      ink: SketchInk(
        fill: c.sunk,
        edge: off ? c.inkFaint : c.pencil,
        stroke: theme.stroke,
        radii: outer,
      ),
      child: Padding(
        padding: EdgeInsets.all(inset),
        child: ClipRRect(
          borderRadius: inner,
          child: _Segments(
            expand: expand,
            textDirection: Directionality.of(context),
            divider: off ? c.inkFaint : c.pencil,
            children: keys,
          ),
        ),
      ),
    );
    final options = [for (final s in segments) s.value];
    if (multiSelectionEnabled) {
      return RawSegmentedButton<T>(
        options: options,
        selected: selected,
        onSelectionChanged: onSelectionChanged,
        multiSelectionEnabled: true,
        emptySelectionAllowed: emptySelectionAllowed,
        labelOf: (v) => of(v).semanticLabel ?? of(v).label,
        semanticLabel: semanticLabel,
        minimumSize: Size.zero,
        layoutBuilder: layout,
        itemBuilder: (context, v, states) =>
            _segmentFace(theme, states, of(v), style),
      );
    }
    final change = onSelectionChanged;
    final chosen = selected.isEmpty ? null : selected.first;
    return SketchGroupRadios<T>(
      value: chosen,
      onChanged: (v) {
        if (v != null) {
          change?.call({v});
        } else if (emptySelectionAllowed) {
          change?.call(<T>{});
        }
      },
      semanticLabel: semanticLabel,
      child: Builder(
        builder: (context) => layout(context, [
          for (final v in options)
            SketchGroupRadio<T>(
              key: ObjectKey(v),
              value: v,
              enabled: change != null,
              toggleable: emptySelectionAllowed,
              label: of(v).semanticLabel ?? of(v).label,
              builder: (context, states) =>
                  _segmentFace(theme, states, of(v), style),
            ),
        ]),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('selected', selected))
      ..add(IntProperty('segments', segments.length));
  }
}

// Segments side by side when their words fit, sharing the width with
// [expand] (equal shares when the widest fits that way); stacked, each the
// full width, when they don't. Never cut. A straight [divider] stands
// between each two, inset from the box's line.
class _Segments extends MultiChildRenderObjectWidget {
  const _Segments({
    required this.expand,
    required this.textDirection,
    required this.divider,
    required super.children,
  });

  final bool expand;
  final TextDirection textDirection;
  final Color divider;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSegments(expand, textDirection, divider);

  @override
  void updateRenderObject(BuildContext context, _RenderSegments r) => r
    ..expand = expand
    ..textDirection = textDirection
    ..divider = divider;
}

class _SegmentData extends ContainerBoxParentData<RenderBox> {}

class _RenderSegments extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _SegmentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _SegmentData> {
  _RenderSegments(this._expand, this._textDirection, this._divider);

  Color _divider;
  set divider(Color v) {
    if (v == _divider) return;
    _divider = v;
    markNeedsPaint();
  }

  // Whether the last layout stacked the segments.
  bool _stacked = false;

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

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _SegmentData) child.parentData = _SegmentData();
  }

  List<RenderBox> get _kids => [
    for (var c = firstChild; c != null; c = childAfter(c)) c,
  ];

  // Each segment's width side by side within [max], or null to stack.
  List<double>? _widths(double max) {
    final kids = _kids;
    if (kids.isEmpty) return const [];
    final want = [
      for (final k in kids) k.getMaxIntrinsicWidth(double.infinity),
    ];
    final sum = want.fold<double>(0, (a, b) => a + b);
    if (sum > max + 0.01) return null;
    if (!_expand || !max.isFinite) return want;
    final widest = want.reduce(math.max);
    if (widest * kids.length <= max) {
      return [for (final _ in kids) max / kids.length];
    }
    final spare = (max - sum) / kids.length;
    return [for (final w in want) w + spare];
  }

  // Lays the segments out (or measures them, [dry]) and returns the size;
  // places them when not dry.
  Size _run(BoxConstraints constraints, {required bool dry}) {
    final kids = _kids;
    if (kids.isEmpty) return constraints.smallest;
    Size sizeOf(RenderBox k, BoxConstraints c) {
      if (dry) return k.getDryLayout(c);
      k.layout(c, parentUsesSize: true);
      return k.size;
    }

    final max = constraints.maxWidth;
    final widths = _widths(max);
    if (widths != null) {
      var height = 0.0;
      for (var i = 0; i < kids.length; i++) {
        height = math.max(
          height,
          sizeOf(kids[i], BoxConstraints.tightFor(width: widths[i])).height,
        );
      }
      final total = widths.fold<double>(0, (a, b) => a + b);
      final width = _expand && max.isFinite ? max : total;
      var x = 0.0;
      for (var i = 0; i < kids.length; i++) {
        sizeOf(
          kids[i],
          BoxConstraints.tightFor(width: widths[i], height: height),
        );
        if (!dry) {
          final dx = _textDirection == TextDirection.rtl
              ? width - x - widths[i]
              : x;
          (kids[i].parentData! as _SegmentData).offset = Offset(dx, 0);
        }
        x += widths[i];
      }
      return constraints.constrain(Size(width, height));
    }
    var y = 0.0;
    for (final k in kids) {
      final h = sizeOf(k, BoxConstraints.tightFor(width: max)).height;
      if (!dry) (k.parentData! as _SegmentData).offset = Offset(0, y);
      y += h;
    }
    return constraints.constrain(Size(max, y));
  }

  @override
  void performLayout() {
    size = _run(constraints, dry: false);
    _stacked = _widths(constraints.maxWidth) == null;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _run(constraints, dry: true);

  @override
  double computeMinIntrinsicWidth(double height) => _kids.fold(
    0,
    (a, k) => math.max(a, k.getMinIntrinsicWidth(double.infinity)),
  );

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _kids.fold(0, (a, k) => a + k.getMaxIntrinsicWidth(double.infinity));

  @override
  double computeMinIntrinsicHeight(double width) =>
      _run(BoxConstraints(maxWidth: width), dry: true).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) {
    defaultPaint(context, offset);
    final kids = _kids;
    if (kids.length < 2) return;
    const inset = 7.0;
    final line = Paint()
      ..color = _divider
      ..strokeWidth = 1;
    for (final k in kids.skip(1)) {
      final at = (k.parentData! as _SegmentData).offset;
      if (_stacked) {
        final y = offset.dy + at.dy;
        context.canvas.drawLine(
          Offset(offset.dx + inset, y),
          Offset(offset.dx + size.width - inset, y),
          line,
        );
      } else {
        final x =
            offset.dx +
            (_textDirection == TextDirection.rtl
                ? at.dx + k.size.width
                : at.dx);
        context.canvas.drawLine(
          Offset(x, offset.dy + inset),
          Offset(x, offset.dy + size.height - inset),
          line,
        );
      }
    }
  }
}

/// A chip: handwritten words in a small box, for a filter. Chosen, it is
/// drawn round in the ink, twice, with a pencil tick before its words. An
/// [avatar] (a swatch, a face) stands before the words, chosen or not.
///
/// ```dart
/// SketchChip(label: 'Unread', selected: unread, onSelected: (v) => setState(() => unread = v))
/// ```
class SketchChip extends StatelessWidget {
  /// A filter chip.
  const SketchChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.icon,
    this.avatar,
    this.style,
  });

  /// Its words.
  final String label;

  /// Whether it is chosen.
  final bool selected;

  /// Called with the next value; null turns it off.
  final ValueChanged<bool>? onSelected;

  /// A glyph before its words, when not chosen.
  final IconData? icon;

  /// A small picture before its words (a palette's swatch), chosen or not;
  /// about 14 across.
  final Widget? avatar;

  /// Overrides, over [SketchThemeData.chipStyle]; [RawStyle.corners] gives
  /// each corner its step.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final change = onSelected;
    return RawButton(
      onPressed: change == null ? null : () => change(!selected),
      selected: selected,
      semanticSelected: selected,
      semanticLabel: label,
      excludeSemantics: true,
      builder: (context, states, _) {
        final layered = RawStyleOf([style, theme.chipStyle], states);
        final off = states.contains(WidgetState.disabled);
        final words = off
            ? c.inkDisabled
            : selected
            ? c.ink
            : c.inkMuted;
        final lead = avatar;
        return RawTapTargetPadding(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: theme.density.height(
                SketchMetrics.chipHeight,
                least: 34,
              ),
            ),
            child: SketchFrame(
              seed: sketchSeed('chip$label'),
              ink: SketchInk(
                fill:
                    layered.fill ??
                    (selected
                        ? SketchColors.mix(c.accent, 0.1, c.surface)
                        : c.surface),
                edge:
                    layered.edge ??
                    (off
                        ? c.inkFaint
                        : selected
                        ? c.accent
                        : c.pencil),
                emphasis: selected && !off ? 1 : 0,
                stroke: theme.stroke,
                wash: _wash(c, states),
                radii: theme.radiiFor(
                  const RawCorners.all(RawCorner.small),
                  const Size(64, 34),
                  override: layered.corners,
                ),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: math.max(
                    SketchSpacing.small,
                    SketchSpacing.medium + theme.density.paddingDelta / 2,
                  ),
                  vertical: SketchMetrics.labelInset,
                ),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  // The scribble runs under the tick, the swatch and the
                  // words, clear of the box's foot.
                  child: SketchScribble(
                    shown: states.contains(WidgetState.focused),
                    seed: sketchSeed(label),
                    gap: 0.5,
                    band: 3,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (selected)
                          SizedBox.square(
                            dimension: 16,
                            child: _Tick(
                              value: true,
                              color: off ? c.inkDisabled : c.accent,
                              seed: sketchSeed(label),
                            ),
                          )
                        else if (icon != null && lead == null)
                          Icon(icon, size: 16, color: words),
                        if (selected || (icon != null && lead == null))
                          const SizedBox(width: 6),
                        if (lead != null) ...[lead, const SizedBox(width: 6)],
                        // One line, as Material's chip: a label wider than
                        // its line fades at the line's end, heard whole.
                        Flexible(
                          child: RawCapCenter(
                            capHeightFactor:
                                theme.textTheme.handCapHeightFactor,
                            child: Text(
                              label,
                              maxLines: 1,
                              softWrap: false,
                              overflow: TextOverflow.fade,
                              style: theme.textTheme.label
                                  .copyWith(
                                    fontSize:
                                        theme.textTheme.label.fontSize! * 0.92,
                                  )
                                  .merge(layered.textStyle)
                                  .copyWith(color: layered.foreground ?? words),
                            ),
                          ),
                        ),
                      ],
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

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'));
  }
}

// The chosen tab's mark: two smooth strokes in the ink under it, never
// zigzagged, so it never reads as focus.
class _DoubleRulePainter extends CustomPainter {
  const _DoubleRulePainter({
    required this.t,
    required this.color,
    required this.seed,
    required this.effects,
  });

  final double t;
  final Color color;
  final int seed;
  final SketchEffects effects;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0.01) return;
    final r = SketchRandom(seed);
    final h = size.height;
    final p = Path();
    SketchPencil.stroke(
      p,
      r,
      Offset(6, h - 2.9),
      Offset(size.width - 6, h - 2.9),
      1.4 * effects.line,
      2 * effects.past,
    );
    SketchPencil.stroke(
      p,
      r,
      Offset(9, h - 0.8),
      Offset(size.width - 4, h - 1.2),
      1.6 * effects.line,
      2 * effects.past,
    );
    canvas.drawPath(
      p,
      Paint()
        ..color = color.withValues(alpha: color.a * t.clamp(0.0, 1.0))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_DoubleRulePainter old) =>
      old.t != t ||
      old.color != color ||
      old.seed != seed ||
      old.effects != effects;
}

/// Tabs: handwritten words in a row over a straight hairline; the chosen
/// tab underlined twice in the ink. Focus after a key scribbles a zigzag
/// under a tab's words, apart from the double rule.
///
/// ```dart
/// SketchTabBar<String>(tabs: const [SketchSegment(value: 'notes', label: 'Notes'), SketchSegment(value: 'quotes', label: 'Quotes')], value: tab, onChanged: setTab)
/// ```
class SketchTabBar<T> extends StatefulWidget {
  /// A row of tabs.
  const SketchTabBar({
    super.key,
    required this.tabs,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.style,
  }) : assert(tabs.length >= 2);

  /// The tabs, in order.
  final List<SketchSegment<T>> tabs;

  /// The chosen tab's value.
  final T value;

  /// Called with a newly chosen tab's value; null turns the row off.
  final ValueChanged<T>? onChanged;

  /// What a screen reader calls the row.
  final String? semanticLabel;

  /// Overrides, over [SketchThemeData.tabStyle]: [RawStyle.foreground] the
  /// words, [RawStyle.edge] the double rule.
  final SketchStyle? style;

  @override
  State<SketchTabBar<T>> createState() => _SketchTabBarState<T>();
}

class _SketchTabBarState<T> extends State<SketchTabBar<T>>
    with TickerProviderStateMixin {
  late RawTabController _controller = _make();

  int get _index =>
      math.max(0, widget.tabs.indexWhere((t) => t.value == widget.value));

  RawTabController _make() => RawTabController(
    length: widget.tabs.length,
    initialIndex: _index,
    vsync: this,
    dampingRatio: SketchMotion.state.dampingRatio,
    stiffness: SketchMotion.state.stiffness,
  )..addListener(_chosen);

  void _chosen() {
    final i = _controller.index;
    if (i != _index) widget.onChanged?.call(widget.tabs[i].value);
  }

  @override
  void didUpdateWidget(SketchTabBar<T> old) {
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
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final bar = RawTabBar(
      controller: _controller,
      semanticLabel: widget.semanticLabel,
      isScrollable: true,
      tabs: [
        for (final s in widget.tabs)
          RawTab(
            label: s.semanticLabel ?? s.label,
            enabled: widget.onChanged != null,
          ),
      ],
      tabBuilder: (context, tab, details) {
        final s = widget.tabs[details.index];
        final states = details.states;
        final layered = RawStyleOf([widget.style, theme.tabStyle], states);
        final on = details.index == _index;
        final off = states.contains(WidgetState.disabled);
        final words =
            layered.foreground ??
            (off
                ? c.inkDisabled
                : on
                ? c.ink
                : c.inkMuted);
        // The tab's face is its cell over the rule, which only the chosen
        // tab's rule draws: marked, so the checks centre on the cell.
        return RawKeylineFace(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: SketchMetrics.tabHeight,
            ),
            child: SketchSpringValue(
              value: on ? 1 : 0,
              spring: SketchMotion.state,
              builder: (context, t, child) => CustomPaint(
                foregroundPainter: _DoubleRulePainter(
                  t: t,
                  color: layered.edge ?? (off ? c.inkFaint : c.accent),
                  seed: sketchSeed('tab${s.label}'),
                  effects: theme.effects,
                ),
                child: child,
              ),
              child: ColoredBox(
                color: _wash(c, states) ?? const Color(0x00000000),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: math.max(
                      SketchSpacing.small,
                      14 + theme.density.paddingDelta / 2,
                    ),
                    vertical: SketchMetrics.labelInset,
                  ),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    // The scribble runs under the glyph and the words, above
                    // the chosen tab's double rule.
                    child: SketchScribble(
                      shown: states.contains(WidgetState.focused),
                      seed: sketchSeed(s.label),
                      gap: 0.5,
                      band: 3,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (s.icon != null) ...[
                            Icon(s.icon, size: 18, color: words),
                            const SizedBox(width: 6),
                          ],
                          RawCapCenter(
                            capHeightFactor:
                                theme.textTheme.handCapHeightFactor,
                            child: Text(
                              s.label,
                              maxLines: 1,
                              style: theme.textTheme.label
                                  .merge(layered.textStyle)
                                  .copyWith(color: words),
                            ),
                          ),
                        ],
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
    // A straight hairline under the row: the hand draws the frames, not
    // the rules between data.
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.hairline)),
      ),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        heightFactor: 1,
        child: bar,
      ),
    );
  }
}
