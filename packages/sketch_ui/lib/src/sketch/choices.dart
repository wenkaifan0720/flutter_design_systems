/// Sketch's choices: a box drawn round a pencil tick, a circle round an
/// inked dot, a pill whose track hatches when on, a row of segments whose
/// chosen one is drawn twice in the accent, chips, and tabs whose chosen one
/// is underlined twice. Focus after a key: the scribble under the text
/// (a segment's, a chip's, a tab's, a labelled control's), or a light hatch
/// inside a small control's surface.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/choice_faces.dart';
import 'parts/group_radio.dart';
import 'parts/hand_clip.dart';
import 'parts/ink_layers.dart';
import 'parts/spring.dart';
import 'parts/state_wash.dart';
import 'parts/styled.dart';
import 'pencil.dart';
import 'effects.dart';
import 'text_field.dart';
import 'parts/words.dart';
import 'theme.dart';

/// One option of a [SketchSegmentedButton] or a [SketchTabBar]: its
/// [value], its handwritten [label] and an optional [icon].
///
/// ```dart
/// const SketchSegment(value: 'reading', label: 'Reading')
/// ```
///
/// {@category Forms}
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

  /// Its text.
  final String label;

  /// A glyph before its text.
  final Widget? icon;

  /// Its name for a screen reader, when its text is not.
  final String? semanticLabel;
}

/// A checkbox: a small box drawn round a pencil tick, filled with the colour
/// when ticked. [value] null is mixed (with [tristate]). [isError] draws
/// the box in the danger colour, twice. With a [label] the text stands beside it and
/// the row is the target: the box stands on the row's start edge, where a
/// field's box and its label start in a column of fields, its overlay reaching
/// past it outward. Focus after a key: the pencil zigzag under the
/// [label]; without one, a light hatch inside the box.
///
/// ```dart
/// SketchCheckbox(value: lent, onChanged: (v) => setState(() => lent = v!), label: const Text('Lent to a friend'))
/// ```
///
/// {@category Forms}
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

  /// Its text, beside the box at its end; the row is the target and a
  /// screen reader reads them as its name.
  final Widget? label;

  /// What a screen reader calls it; [label]'s text when null.
  final String? semanticLabel;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Overrides, over [SketchThemeData.checkboxStyle] (then
  /// [SketchThemeData.toggleStyle]), for its state (selected while ticked
  /// or mixed): the box's paper ([RawStyle.backgroundColor]), line ([RawStyle.side],
  /// else [RawStyle.sideColor]), outline ([RawStyle.shape],
  /// [RawStyle.borderRadius] or [RawStyle.corners], each corner's step),
  /// [RawStyle.shadows] and size ([RawStyle.fixedSize], at most
  /// [RawStyle.maximumSize]); the overlay round it ([RawStyle.overlayColor]); the
  /// tick's colour and side ([RawStyle.iconColor], [RawStyle.iconSize]) and
  /// the spring it is drawn on with ([RawStyle.motion]); the text
  /// ([RawStyle.foregroundColor], [RawStyle.textStyle]); the row's space
  /// ([RawStyle.padding]) and least height ([RawStyle.minimumSize], 44 of
  /// its own); its target ([RawStyle.tapTargetSize]), its pointer
  /// ([RawStyle.mouseCursor]) and what stands under and over the box
  /// ([RawStyle.backgroundBuilder], [RawStyle.foregroundBuilder]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `mouseCursor`,
  /// `shadows`, `tapTargetSize`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final change = onChanged;
    final words = label;
    final layers = [style, theme.checkboxStyle, theme.toggleStyle];
    // Its own error, or the field's round it.
    final isError = this.isError || RawInputDecorator.isErrorOf(context);
    return RawButton(
      mouseCursor: sketchCursor(layers),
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
        final given = {...states, if (value != false) WidgetState.selected};
        final layered = RawStyleOf(layers, given);
        final off = states.contains(WidgetState.disabled);
        final on = value != false;
        final ink = isError ? c.danger : c.accent;
        final focused = states.contains(WidgetState.focused);
        final own = Size.square(SketchMetrics.of(context).checkSide);
        final side = sketchControlSize(layered, own, least: false);
        // The hatch shows focus inside a box with no words beside it.
        final hatched = focused && words == null;
        final frame = sketchDecoration(
          theme,
          layered,
          SketchDecoration(
            fill: off
                ? c.disabledFill
                : on
                ? ink
                : c.sunk,
            edge: off
                ? c.disabledLine
                : on || isError
                ? ink
                : c.pencil,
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
              own,
            ),
          ),
          corners: const RawCorners.all(RawCorner.extraSmall),
          size: side,
        );
        final tick = SketchChoiceTick(
          value: value,
          color: off
              ? c.disabledText
              : layered.iconColor ?? (isError ? c.onDanger : c.onAccent),
          // Over the hatch the tick stands on a halo of the
          // box's fill, so no stroke of the hatch runs into it.
          halo: hatched ? frame.fill : null,
          seed: sketchSeed(semanticLabel),
          spring: sketchSpring(layered),
        );
        final tickSide = layered.iconSize;
        final face = SizedBox.square(
          dimension: math.max(40.0, side.longestSide),
          child: SketchStateLayer(
            color:
                layered.overlayColor?.resolve(given) ??
                sketchChoiceOverlay(c, states),
            child: Center(
              child: SizedBox.fromSize(
                size: side,
                child: sketchLayers(
                  layered,
                  given,
                  SketchFrame(
                    seed: sketchSeed('check$semanticLabel'),
                    decoration: frame,
                    child: tickSide == null
                        ? tick
                        : Center(
                            child: SizedBox.square(
                              dimension: tickSide,
                              child: tick,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),
        );
        final box = layered.tapTargetSize == null
            ? RawTapTargetPadding(child: face)
            : sketchTarget(layered, face);
        if (words == null) return box;
        final room = layered.padding(Directionality.of(context));
        final row = ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: layered.minimumSize?.height ?? 44,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SketchOnKeyline(child: box),
              SizedBox(width: _keylineGap(SketchMetrics.of(context))),
              Flexible(
                child: SketchScribble(
                  shown: focused,
                  child: RawCapCenter(
                    capHeightFactor: theme.textTheme.handCapHeightFactor,
                    child: DefaultTextStyle.merge(
                      style: theme.textTheme.label
                          .merge(layered.textStyle)
                          .copyWith(
                            color: off
                                ? c.disabledText
                                : layered.foregroundColor ?? c.text,
                          ),
                      child: words,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
        return room == null ? row : Padding(padding: room, child: row);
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
double _keylineGap(SketchMetrics m) =>
    SketchSpacing.tight + (m.stateLayerSize - m.checkSide) / 2;

/// A group of radios, one per option, each a circle drawn round an inked
/// dot beside its handwritten text, the row its target; one Tab stop,
/// the arrows choose (Flutter's `RadioGroup`). Each circle stands on the
/// row's start edge, where a field's box and its label start in a column of
/// fields. [secondaryOf] puts a widget after an option's text (a palette's
/// swatches), as `RadioListTile.secondary` does.
///
/// ```dart
/// SketchRadioGroup<String>(options: const ['Paper', 'Ebook', 'Audio'], groupValue: format, labelOf: (v) => v, onChanged: setFormat)
/// ```
///
/// {@category Forms}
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
    this.errorText,
    this.error,
    this.style,
  });

  /// The options, in order.
  final List<T> options;

  /// The chosen one, or null.
  final T? groupValue;

  /// Each option's text.
  final String Function(T value) labelOf;

  /// What shows after an option's text, as `RadioListTile.secondary` does
  /// (a palette's [SketchPaletteSwatch]); null, or a null return, shows nothing. It only
  /// shows: a screen reader hears the text.
  final Widget? Function(T value)? secondaryOf;

  /// Called with a new choice; null turns the group off.
  final ValueChanged<T>? onChanged;

  /// Whether one option can be chosen; all can when null.
  final bool Function(T value)? isEnabled;

  /// Down the page or along a row.
  final Axis direction;

  /// What a screen reader calls the group.
  final String? semanticLabel;

  /// What is wrong, under the group as under a text field; every circle is
  /// drawn in the danger colour, twice, and each radio is heard as invalid.
  /// An empty string marks it wrong without text.
  final String? errorText;

  /// What is wrong, under the group, in place of [errorText]; given, the
  /// group is wrong.
  final Widget? error;

  /// Overrides, over [SketchThemeData.radioStyle], for each option's state
  /// (selected for the chosen one, hovered, pressed, focused, disabled):
  /// its circle's paper ([RawStyle.backgroundColor]), line ([RawStyle.side], else
  /// [RawStyle.sideColor]), outline ([RawStyle.shape], [RawStyle.borderRadius]
  /// or [RawStyle.corners]), [RawStyle.shadows] and size
  /// ([RawStyle.fixedSize]); the overlay under it ([RawStyle.overlayColor]); the
  /// dot's colour and side ([RawStyle.iconColor], [RawStyle.iconSize]) and its
  /// spring ([RawStyle.motion]); the text ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]); each row's space ([RawStyle.padding]) and least
  /// height ([RawStyle.minimumSize], 44 of its own).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `shadows` and
  /// `motion`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final change = onChanged;
    final layers = [style, theme.radioStyle];
    final rows = [
      for (final option in options)
        SketchGroupRadio<T>(
          key: ObjectKey(option),
          value: option,
          enabled: change != null && (isEnabled?.call(option) ?? true),
          label: labelOf(option),
          builder: (context, given) {
            // The group's error, or a field's round it.
            final wrong = RawInputDecorator.isErrorOf(context);
            final states = {...given, if (wrong) WidgetState.error};
            final off = states.contains(WidgetState.disabled);
            final secondary = secondaryOf?.call(option);
            final layered = RawStyleOf(layers, states);
            final room = layered.padding(Directionality.of(context));
            final row = ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: layered.minimumSize?.height ?? 44,
              ),
              child: Row(
                mainAxisSize: direction == Axis.vertical
                    ? MainAxisSize.max
                    : MainAxisSize.min,
                children: [
                  SketchOnKeyline(
                    child: SketchRadioIndicator(
                      states: states,
                      seed: sketchSeed(labelOf(option)),
                      showsFocus: false,
                      style: layered,
                    ),
                  ),
                  SizedBox(width: _keylineGap(SketchMetrics.of(context))),
                  Flexible(
                    child: SketchScribble(
                      shown: states.contains(WidgetState.focused),
                      child: RawCapCenter(
                        capHeightFactor: theme.textTheme.handCapHeightFactor,
                        child: Text(
                          labelOf(option),
                          style: theme.textTheme.label
                              .merge(layered.textStyle)
                              .copyWith(
                                color: off
                                    ? c.disabledText
                                    : layered.foregroundColor ?? c.text,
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
            return room == null ? row : Padding(padding: room, child: row);
          },
        ),
    ];
    final group = SketchGroupRadios<T>(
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
    // In error the group stands in a field that says what is wrong under it.
    if (errorText == null && error == null) return group;
    return SketchField(
      errorText: errorText,
      error: error,
      enabled: change != null,
      mergeSemantics: false,
      child: group,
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
/// the pill is drawn in the accent and its track hatched, the thumb filled.
/// The thumb off sits in the pill's end, concentric with it. Focus after a
/// key: a light hatch inside the thumb.
///
/// ```dart
/// SketchSwitch(value: reminders, onChanged: (v) => setState(() => reminders = v), semanticLabel: 'Reminders')
/// ```
///
/// {@category Forms}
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

  /// Overrides, over [SketchThemeData.switchStyle] (then
  /// [SketchThemeData.toggleStyle]), for its state (selected while on), as
  /// [SketchSwitchIndicator.style] reads them; and its target
  /// ([RawStyle.tapTargetSize]) and pointer ([RawStyle.mouseCursor]).
  /// `foreground`, `textStyle` and `padding` don't apply: a switch has no
  /// text of its own.
  ///
  /// Reads only `fill`, `iconColor`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `iconSize`, `mouseCursor`, `shadows`, `tapTargetSize`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    final theme = SketchTheme.of(context);
    final layers = [style, theme.switchStyle, theme.toggleStyle];
    return RawButton(
      onPressed: change == null ? null : () => change(!value),
      focusNode: focusNode,
      role: RawButtonRole.toggleSwitch,
      checked: value,
      semanticLabel: semanticLabel,
      mouseCursor: sketchCursor(layers),
      builder: (context, states, _) {
        final face = SketchSwitchIndicator(
          states: states,
          value: value,
          seed: sketchSeed(semanticLabel),
          style: style,
        );
        final layered = RawStyleOf(layers, {
          ...states,
          if (value) WidgetState.selected,
        });
        return layered.tapTargetSize == null
            ? RawTapTargetPadding(child: face)
            : sketchTarget(layered, face);
      },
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

// One segment's face: its words (and a glyph) in a cell of the row's one
// box; chosen, the cell is tinted and a pencil tick stands before the words
// (as Material's check), in place of the glyph.
Widget _segmentFace(
  BuildContext context,
  SketchThemeData theme,
  Set<WidgetState> states,
  SketchSegment<Object?> s,
  SketchStyle? style,
) {
  final c = theme.colors;
  final layered = RawStyleOf([style, theme.segmentedStyle], states);
  final glyph = layered.iconSize ?? 16;
  final on = states.contains(WidgetState.selected);
  final off = states.contains(WidgetState.disabled);
  final words = off
      ? c.disabledText
      : on
      ? c.text
      : c.textMuted;
  // A chosen cell keeps its tint and takes the pointer's wash over it.
  final chosen = on
      ? (layered.backgroundColor ??
            (off ? c.disabledFill : SketchColors.mix(c.accent, 0.14, c.sunk)))
      : null;
  final wash =
      layered.overlayColor?.resolve(states) ?? sketchChoiceOverlay(c, states);
  final tint = chosen == null
      ? wash
      : wash == null
      ? chosen
      : Color.alphaBlend(wash, chosen);
  return ConstrainedBox(
    constraints: sketchConstraints(layered, minHeight: _segmentHeight(theme)),
    child: SketchHandHighlight(
      color: tint,
      seed: sketchSeed('seg${s.label}'),
      // Under the row's hand clip above and below.
      bleed: const EdgeInsets.symmetric(vertical: 3),
      child: Padding(
        padding: sketchPadding(
          layered,
          context,
          EdgeInsets.symmetric(
            horizontal: math.max(
              SketchSpacing.tight,
              SketchSpacing.small + theme.density.paddingDelta / 2,
            ),
            vertical: theme.metrics.labelInset,
          ),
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
                    dimension: glyph,
                    child: SketchChoiceTick(
                      value: true,
                      color: off
                          ? c.disabledText
                          : layered.iconColor ?? c.accent,
                      seed: sketchSeed('seg${s.label}'),
                      spring: sketchSpring(layered),
                    ),
                  )
                else if (s.icon != null)
                  sketchIconAt(
                    s.icon!,
                    size: glyph,
                    color: off ? words : layered.iconColor ?? words,
                  ),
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
                          .copyWith(color: layered.foregroundColor ?? words),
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
  theme.metrics.segmentedHeight,
  least: theme.metrics.segmentedHeight,
);

/// A segmented row: one box drawn on paper pressed in, its segments side
/// by side between hand dividers; the chosen one tinted with the colour,
/// a pencil tick before its text. One choice by
/// default (radios: one Tab stop, the arrows choose); several with
/// [multiSelectionEnabled]. When the segments' text doesn't fit side by
/// side (200% text, a narrow column) they stack, each the full width, and
/// keep every word.
///
/// ```dart
/// SketchSegmentedButton<String>(segments: const [SketchSegment(value: 'day', label: 'Day'), SketchSegment(value: 'night', label: 'Night')], selected: {mode}, onSelectionChanged: (s) => setMode(s.first))
/// ```
///
/// {@category Forms}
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

  /// Whether the segments share the width they are given; when their text
  /// doesn't fit side by side they stack whatever this says.
  final bool expand;

  /// What a screen reader calls the row.
  final String? semanticLabel;

  /// Overrides, over [SketchThemeData.segmentedStyle]. The row's box, for
  /// no state (disabled when the row is off): its paper ([RawStyle.backgroundColor]),
  /// its line and the dividers ([RawStyle.side], else [RawStyle.sideColor]), its
  /// outline ([RawStyle.shape], [RawStyle.borderRadius] or
  /// [RawStyle.corners], each corner's step; the cells' corners run with it)
  /// and [RawStyle.shadows]. Each segment, for its state: a chosen one's
  /// tint ([RawStyle.backgroundColor], selected), the overlay ([RawStyle.overlayColor]), the
  /// text ([RawStyle.foregroundColor], [RawStyle.textStyle]), the tick and glyph
  /// ([RawStyle.iconColor], [RawStyle.iconSize]) and the tick's spring
  /// ([RawStyle.motion]), its space ([RawStyle.padding]) and its size
  /// ([RawStyle.minimumSize], [RawStyle.maximumSize], [RawStyle.fixedSize]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `shadows` and
  /// `motion`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    SketchSegment<T> of(T v) => segments.firstWhere((s) => s.value == v);
    final off = onSelectionChanged == null;
    final row = RawStyleOf(
      [style, theme.segmentedStyle],
      {if (off) WidgetState.disabled},
    );
    const box = Size(200, 40);
    final ink = sketchDecoration(
      theme,
      row,
      SketchDecoration(
        fill: c.sunk,
        edge: off ? c.disabledLine : c.pencil,
        stroke: theme.stroke,
        radii: theme.radiiFor(const RawCorners.all(RawCorner.medium), box),
      ),
      corners: const RawCorners.all(RawCorner.medium),
      size: box,
    );
    final pen = row.side;
    final divider = pen?.style == BorderStyle.none
        ? const Color(0x00000000)
        : sketchLineColor(row, off ? c.disabledLine : c.pencil)!;
    // The cells fill the one drawn box (a tap anywhere in it reaches a
    // cell), their paint cut by hand just inside its line, so a chosen
    // cell's tint never covers the line and its edge is never ruled.
    final inset = ink.stroke / 2 + 1;
    Widget layout(BuildContext context, List<Widget> keys) {
      final outer = ink.radii.resolve(Directionality.of(context));
      Radius less(Radius r) => Radius.circular(math.max(0, r.x - inset));
      return SketchFrame(
        seed: sketchSeed(segments.map((s) => s.label).join()),
        decoration: ink,
        child: SketchHandClip(
          seed: sketchSeed(segments.map((s) => s.label).join()) ^ 0x636c,
          radii: BorderRadius.only(
            topLeft: less(outer.topLeft),
            topRight: less(outer.topRight),
            bottomLeft: less(outer.bottomLeft),
            bottomRight: less(outer.bottomRight),
          ),
          inset: inset,
          child: _Segments(
            expand: expand,
            textDirection: Directionality.of(context),
            divider: divider,
            roughness: theme.effects.line,
            children: keys,
          ),
        ),
      );
    }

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
            _segmentFace(context, theme, states, of(v), style),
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
                  _segmentFace(context, theme, states, of(v), style),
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
// full width, when they don't. Never cut. A hand [divider] stands
// between each two, inset from the box's line.
class _Segments extends MultiChildRenderObjectWidget {
  const _Segments({
    required this.expand,
    required this.textDirection,
    required this.divider,
    required this.roughness,
    required super.children,
  });

  final bool expand;
  final TextDirection textDirection;
  final Color divider;
  final double roughness;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSegments(expand, textDirection, divider, roughness);

  @override
  void updateRenderObject(BuildContext context, _RenderSegments r) => r
    ..expand = expand
    ..textDirection = textDirection
    ..divider = divider
    ..roughness = roughness;
}

class _SegmentData extends ContainerBoxParentData<RenderBox> {}

class _RenderSegments extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _SegmentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _SegmentData> {
  _RenderSegments(
    this._expand,
    this._textDirection,
    this._divider,
    this._roughness,
  );

  Color _divider;
  set divider(Color v) {
    if (v == _divider) return;
    _divider = v;
    markNeedsPaint();
  }

  double _roughness;
  set roughness(double v) {
    if (v == _roughness) return;
    _roughness = v;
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
    const inset = 9.0;
    final line = Paint()
      ..color = _divider
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1;
    final wobble = 1.2 * _roughness;
    for (final (i, k) in kids.skip(1).indexed) {
      final at = (k.parentData! as _SegmentData).offset;
      final p = Path();
      if (_stacked) {
        final y = offset.dy + at.dy;
        SketchPencil.stroke(
          p,
          SketchRandom(0x7367 + i),
          Offset(offset.dx + inset, y),
          Offset(offset.dx + size.width - inset, y),
          wobble,
          0,
        );
        context.canvas.drawPath(p, line);
      } else {
        final x =
            offset.dx +
            (_textDirection == TextDirection.rtl
                ? at.dx + k.size.width
                : at.dx);
        SketchPencil.stroke(
          p,
          SketchRandom(0x7367 + i),
          Offset(x, offset.dy + inset),
          Offset(x, offset.dy + size.height - inset),
          wobble,
          0,
        );
        context.canvas.drawPath(p, line);
      }
    }
  }
}

/// A chip: handwritten text in a small box, for a filter. Chosen, it is
/// drawn round in the accent, twice, with a pencil tick before its text. An
/// [avatar] (a swatch, a face) stands before the text, chosen or not.
///
/// ```dart
/// SketchChip(label: const Text('Unread'), selected: unread, onSelected: (v) => setState(() => unread = v))
/// ```
///
/// {@category Forms}
class SketchChip extends StatelessWidget {
  /// A filter chip.
  const SketchChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.icon,
    this.avatar,
    this.semanticLabel,
    this.style,
  });

  /// Its text, in the hand on one line (a [Text] takes the label style and
  /// fades at the line's end).
  final Widget label;

  /// Its name to a screen reader; null: [label]'s text.
  final String? semanticLabel;

  /// Whether it is chosen.
  final bool selected;

  /// Called with the next value; null turns it off.
  final ValueChanged<bool>? onSelected;

  /// A glyph before its text, when not chosen.
  final Widget? icon;

  /// A small picture before its text (a palette's swatch), chosen or not;
  /// about 14 across.
  final Widget? avatar;

  /// Overrides, over [SketchThemeData.chipStyle], for its state (selected
  /// while chosen): its paper ([RawStyle.backgroundColor]), its line ([RawStyle.side],
  /// else [RawStyle.sideColor]), its outline ([RawStyle.shape],
  /// [RawStyle.borderRadius] or [RawStyle.corners], each corner's step),
  /// [RawStyle.shadows], its overlay ([RawStyle.overlayColor]), its text
  /// ([RawStyle.foregroundColor], [RawStyle.textStyle]), the tick and glyph
  /// ([RawStyle.iconColor], [RawStyle.iconSize]) and the tick's spring
  /// ([RawStyle.motion]), its space ([RawStyle.padding]), its size
  /// ([RawStyle.minimumSize], [RawStyle.maximumSize], [RawStyle.fixedSize]),
  /// its target ([RawStyle.tapTargetSize]), its pointer
  /// ([RawStyle.mouseCursor]) and what stands under and over it
  /// ([RawStyle.backgroundBuilder], [RawStyle.foregroundBuilder]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `mouseCursor`,
  /// `shadows`, `tapTargetSize`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final change = onSelected;
    final said = sketchStringOf(label);
    return RawButton(
      onPressed: change == null ? null : () => change(!selected),
      selected: selected,
      semanticSelected: selected,
      semanticLabel: semanticLabel ?? said,
      excludeSemantics: true,
      mouseCursor: sketchCursor([style, theme.chipStyle]),
      builder: (context, states, _) {
        final layered = RawStyleOf([style, theme.chipStyle], states);
        final off = states.contains(WidgetState.disabled);
        final words = off
            ? c.disabledText
            : selected
            ? c.text
            : c.textMuted;
        final glyph = off ? null : layered.iconColor;
        final lead = avatar;
        const box = Size(64, 34);
        final chip = ConstrainedBox(
          constraints: sketchConstraints(
            layered,
            minHeight: theme.density.height(
              SketchMetrics.of(context).chipHeight,
              least: 34,
            ),
          ),
          child: sketchLayers(
            layered,
            states,
            SketchFrame(
              seed: sketchSeed('chip$said'),
              decoration: sketchDecoration(
                theme,
                layered,
                SketchDecoration(
                  fill: selected
                      ? SketchColors.mix(c.accent, 0.1, c.surface)
                      : c.surface,
                  edge: off
                      ? c.disabledLine
                      : selected
                      ? c.accent
                      : c.pencil,
                  emphasis: selected && !off ? 1 : 0,
                  stroke: theme.stroke,
                  overlay:
                      layered.overlayColor?.resolve(states) ??
                      sketchChoiceOverlay(c, states),
                  radii: theme.radiiFor(
                    const RawCorners.all(RawCorner.small),
                    box,
                  ),
                ),
                corners: const RawCorners.all(RawCorner.small),
                size: box,
              ),
              child: Padding(
                padding: sketchPadding(
                  layered,
                  context,
                  EdgeInsets.symmetric(
                    horizontal: math.max(
                      SketchSpacing.small,
                      SketchSpacing.medium + theme.density.paddingDelta / 2,
                    ),
                    vertical: SketchMetrics.of(context).labelInset,
                  ),
                ),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  // The scribble runs under the tick, the swatch and the
                  // words, clear of the box's foot.
                  child: SketchScribble(
                    shown: states.contains(WidgetState.focused),
                    seed: sketchSeed(said),
                    gap: 0.5,
                    band: 3,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (selected)
                          SizedBox.square(
                            dimension: layered.iconSize ?? 16,
                            child: SketchChoiceTick(
                              value: true,
                              color: off ? c.disabledText : glyph ?? c.accent,
                              seed: sketchSeed(said),
                              spring: sketchSpring(layered),
                            ),
                          )
                        else if (icon != null && lead == null)
                          sketchIconAt(
                            icon!,
                            size: layered.iconSize ?? 16,
                            color: glyph ?? words,
                          ),
                        if (selected || (icon != null && lead == null))
                          const SizedBox(width: 6),
                        if (lead != null) ...[lead, const SizedBox(width: 6)],
                        // One line, as Material's chip: a label wider than
                        // its line fades at the line's end, heard whole.
                        Flexible(
                          child: RawCapCenter(
                            capHeightFactor:
                                theme.textTheme.handCapHeightFactor,
                            child: sketchSlotText(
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
                                  .copyWith(
                                    color: layered.foregroundColor ?? words,
                                  ),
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
        return layered.tapTargetSize == null
            ? RawTapTargetPadding(child: chip)
            : sketchTarget(layered, chip);
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', sketchStringOf(label)))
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
    this.width = 2.2,
  });

  final double t;
  final Color color;
  final int seed;
  final SketchEffects effects;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0.01) return;
    final h = size.height;
    final first = Path();
    // The second stroke is the first one again, a little lower and on: the
    // two overlap all along, so they read as one heavy marker stroke and
    // the rule under them never shows between.
    SketchPencil.stroke(
      first,
      SketchRandom(seed),
      Offset(6, h - 2.7),
      Offset(size.width - 7, h - 2.7),
      1.4 * effects.line,
      2 * effects.past,
    );
    final p = Path()
      ..addPath(first, Offset.zero)
      ..addPath(first, const Offset(1.5, 1.6));
    canvas.drawPath(
      p,
      Paint()
        ..color = color.withValues(alpha: color.a * t.clamp(0.0, 1.0))
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_DoubleRulePainter old) =>
      old.t != t ||
      old.color != color ||
      old.seed != seed ||
      old.effects != effects ||
      old.width != width;
}

/// Tabs: handwritten text in a row over a hand hairline; the chosen
/// tab underlined twice in the accent. Focus after a key scribbles a zigzag
/// under a tab's text, apart from the double rule.
///
/// ```dart
/// SketchTabBar<String>(tabs: const [SketchSegment(value: 'notes', label: 'Notes'), SketchSegment(value: 'quotes', label: 'Quotes')], value: tab, onChanged: setTab)
/// ```
///
/// {@category Shell and navigation}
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

  /// Overrides, over [SketchThemeData.tabStyle], for each tab's state
  /// (selected for the chosen one): its text ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]) and glyph ([RawStyle.iconColor],
  /// [RawStyle.iconSize]), the double rule under the chosen one
  /// ([RawStyle.side], else [RawStyle.sideColor]; the side's width its weight),
  /// its overlay ([RawStyle.overlayColor]), its space ([RawStyle.padding]), its size
  /// ([RawStyle.minimumSize], [RawStyle.maximumSize], [RawStyle.fixedSize])
  /// and the spring the rule comes on with ([RawStyle.motion]). `fill`,
  /// `shape`, `borderRadius`, `corners` and `shadows` don't apply: a
  /// tab is text over the row's hairline, with no box of its own.
  ///
  /// Reads only `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`,
  /// `iconSize` and `motion`.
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
    motion: RawMotion.spring(
      dampingRatio: SketchMotion.of(context).stateSpring.dampingRatio,
      stiffness: SketchMotion.of(context).stateSpring.stiffness,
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
      scrollInsets: EdgeInsets.zero,
      tabs: [
        for (final s in widget.tabs)
          RawTab(
            label: s.semanticLabel ?? s.label,
            enabled: widget.onChanged != null,
          ),
      ],
      tabBuilder: (context, tab, details) {
        final s = widget.tabs[details.index];
        final on = details.index == _index;
        final states = {...details.states, if (on) WidgetState.selected};
        final layered = RawStyleOf([widget.style, theme.tabStyle], states);
        final off = states.contains(WidgetState.disabled);
        final pen = layered.side;
        final words =
            layered.foregroundColor ??
            (off
                ? c.disabledText
                : on
                ? c.text
                : c.textMuted);
        // The tab's face is its cell over the rule, which only the chosen
        // tab's rule draws: marked, so the checks centre on the cell.
        return ConstrainedBox(
          constraints: sketchConstraints(
            layered,
            minHeight: SketchMetrics.of(context).tabHeight,
          ),
          child: SketchSpringValue(
            value: on ? 1 : 0,
            spring:
                sketchSpring(layered) ?? SketchMotion.of(context).stateSpring,
            builder: (context, t, child) => CustomPaint(
              foregroundPainter: _DoubleRulePainter(
                t: t,
                color: pen?.style == BorderStyle.none
                    ? const Color(0x00000000)
                    : pen?.color ??
                          layered.sideColor ??
                          (off ? c.disabledLine : c.accent),
                width: pen?.width ?? 2.2,
                seed: sketchSeed('tab${s.label}'),
                effects: theme.effects,
              ),
              child: child,
            ),
            child: SketchHandHighlight(
              color:
                  layered.overlayColor?.resolve(states) ??
                  sketchChoiceOverlay(c, states),
              seed: sketchSeed('tabwash${s.label}'),
              child: Padding(
                padding: sketchPadding(
                  layered,
                  context,
                  EdgeInsets.symmetric(
                    horizontal: math.max(
                      SketchSpacing.small,
                      14 + theme.density.paddingDelta / 2,
                    ),
                    vertical: SketchMetrics.of(context).labelInset,
                  ),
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
                          sketchIconAt(
                            s.icon!,
                            size: layered.iconSize ?? 18,
                            color: off ? words : layered.iconColor ?? words,
                          ),
                          const SizedBox(width: 6),
                        ],
                        Flexible(
                          child: RawCapCenter(
                            capHeightFactor:
                                theme.textTheme.handCapHeightFactor,
                            child: Text(
                              s.label,
                              textDirection: RawTabBar.labelDirectionOf(
                                context,
                                s.label,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.label
                                  .merge(layered.textStyle)
                                  .copyWith(color: words),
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
    // A hand hairline under the row, painted before the tabs so the chosen
    // tab's mark covers it.
    return Stack(
      children: [
        Positioned.fill(
          child: SketchRule(
            color: c.hairline,
            width: 1,
            seed: 0x7462,
            child: const SizedBox.expand(),
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          child: bar,
        ),
      ],
    );
  }
}

/// A palette as a settings choice shows it: three small circles drawn in
/// pencil, its accent, its pencil and its paper in light or dark mode, each
/// edged in the theme's [SketchColors.pencil] so the paper's circle shows on
/// the paper too. Sized for a radio group's [SketchRadioGroup.secondaryOf],
/// a menu row or a segment ([size], 56 by 16). Silent to a screen reader:
/// the row names the palette.
///
/// ```dart
/// SketchRadioGroup<RawNamedPalette>(options: palettes, groupValue: palette, labelOf: (p) => p.label, secondaryOf: (p) => SketchPaletteSwatch(palette: p), onChanged: (p) => setState(() => palette = p))
/// ```
///
/// {@category Forms}
class SketchPaletteSwatch extends StatelessWidget {
  /// A swatch of [palette]'s colours.
  const SketchPaletteSwatch({
    super.key,
    required this.palette,
    this.brightness,
    this.style,
  });

  /// The palette shown.
  final RawNamedPalette palette;

  /// Which appearance of [palette] to show; null for the theme's (the one the app
  /// shows now).
  final Brightness? brightness;

  /// A circle's diameter: 16.
  static const double circle = 16;

  /// The swatch's size: three circles [SketchSpacing.tight] apart, 56 by 16.
  static const Size size = Size(3 * circle + 2 * SketchSpacing.tight, circle);

  /// Overrides, over [SketchThemeData.swatchStyle]: each circle's line
  /// ([RawStyle.side], else [RawStyle.sideColor]), its outline ([RawStyle.shape],
  /// [RawStyle.borderRadius] or [RawStyle.corners]), [RawStyle.shadows] and
  /// its diameter ([RawStyle.iconSize], [circle] of its own). `fill`
  /// doesn't apply: the circles are the palette's colours. `minimumSize`,
  /// `maximumSize` and `fixedSize` don't apply: the swatch is three circles
  /// of [RawStyle.iconSize] across.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `iconSize` and `shadows`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final inks = palette.swatchesFor(brightness ?? c.brightness).take(3);
    final layered = RawStyleOf([style, theme.swatchStyle], const {});
    final side = layered.iconSize ?? circle;
    return ExcludeSemantics(
      child: SizedBox.fromSize(
        size: Size(3 * side + 2 * SketchSpacing.tight, side),
        child: Row(
          children: [
            for (final (i, ink) in inks.indexed) ...[
              if (i > 0) const SizedBox(width: SketchSpacing.tight),
              SizedBox.square(
                dimension: side,
                child: SketchFrame(
                  seed: ink.toARGB32(),
                  decoration: sketchDecoration(
                    theme,
                    layered,
                    SketchDecoration(
                      round: true,
                      fill: ink,
                      edge: c.pencil,
                      stroke: 1.2,
                    ),
                    corners: const RawCorners.all(RawCorner.full),
                    size: Size.square(side),
                  ).copyWith(fill: ink),
                ),
              ),
            ],
          ],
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
