/// Brutal's other ways to choose: [BrutalSlider] and [BrutalRangeSlider]
/// (a ruled track filled with text colour, square raised thumbs that press into
/// their shadows while dragged), [BrutalChip] (a ruled cell that goes text colour
/// when chosen), [BrutalRating] (cells on shared rules, a star in each) and
/// [BrutalFileDrop] (a box that takes files).
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'localizations.dart';
import 'shared/glyph_slot.dart';
import 'shared/pointer_rule.dart';
import 'shared/state_rule.dart';
import 'shared/field_frame.dart';
import 'surface.dart';
import 'theme.dart';
import 'shared/slot.dart';

/// A thumb's side.
const double _thumb = 28;

/// The track's height.
const double _track = 12;

/// The space a thumb's tap takes, and a slider's height: the finger's tap
/// minimum ([RawTapTargets.touch]) under a pointer too, so a slider stands as
/// tall in every input.
double _reachOf(BuildContext context) => RawTapTargets.of(context).touch.height;

/// A slider's width where nothing bounds it (in a row).
const double _rowWidth = 200;

/// A slider's ruled track, text colour from [start] to [end] (fractions from the
/// start edge).
class _Track extends StatelessWidget {
  const _Track({
    required this.start,
    required this.end,
    required this.enabled,
    required this.layers,
  });

  final double start;
  final double end;
  final bool enabled;
  final List<BrutalStyle?> layers;

  @override
  Widget build(BuildContext context) {
    final c = BrutalTheme.of(context).colors;
    final layered = RawStyleOf(layers, {if (!enabled) WidgetState.disabled});
    final ink =
        layered.foregroundColor ?? (enabled ? c.foreground : c.disabled);
    final rule = layered.ruleColor(c) ?? ink;
    return SizedBox(
      height: _track,
      child: BrutalSurface(
        clipBehavior: Clip.antiAlias,
        decoration: layered.form(
          BrutalSurfaceDecoration(
            fill: layered.backgroundColor ?? c.surface,
            border: rule,
            foreground: ink,
          ),
        ),
        child: LayoutBuilder(
          builder: (context, box) {
            final w = box.maxWidth;
            return Stack(
              children: [
                PositionedDirectional(
                  start: w * start,
                  width: w * (end - start).clamp(0.0, 1.0),
                  top: 0,
                  bottom: 0,
                  child: ColoredBox(color: ink),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// A slider's thumb in [states]: a square raised surface that presses home
/// into its shadow while it is dragged or pressed.
Widget _thumbFace(
  BrutalThemeData theme,
  Set<WidgetState> states,
  bool dragging,
  List<BrutalStyle?> layers,
) {
  final c = theme.colors;
  final disabled = states.contains(WidgetState.disabled);
  final pressed = dragging || states.contains(WidgetState.pressed);
  final layered = RawStyleOf(layers, {
    ...states,
    if (dragging) WidgetState.pressed,
  });
  return Center(
    child: SizedBox.square(
      dimension: _thumb,
      child: AnimatedBrutalSurface(
        decoration: layered.form(
          BrutalSurfaceDecoration(
            fill: layered.backgroundColor ?? c.surface,
            border:
                layered.ruleColor(c) ?? (disabled ? c.disabled : c.foreground),
            foreground: c.foreground,
            shadow: disabled
                ? theme.shadowColor.withValues(alpha: 0)
                : theme.shadowColor,
            travel: brutalTravel({...states, if (pressed) WidgetState.pressed}),
            focus: states.contains(WidgetState.focused)
                ? theme.focusColorOn(c.foreground)
                : c.foreground.withValues(alpha: 0),
          ),
        ),
      ),
    ),
  );
}

/// One value along a ruled track: the track text colours from its start to the
/// thumb, a square raised surface that presses into its shadow while dragged.
/// A press on the track moves the thumb there. The arrows step it, Page Up
/// and Down by a tenth, Home and End to its ends.
///
/// A null [onChanged] disables it.
///
/// Reads [style]'s `fill` (the track's and the thumb's background), `edge` (their
/// rules) and `foreground` (the run of text colour) in its states, then
/// [BrutalThemeData.sliderStyle]'s.
///
/// ```dart
/// BrutalSlider(value: volume, semanticLabel: 'Volume', onChanged: (v) => setState(() => volume = v))
/// ```
class BrutalSlider extends StatefulWidget {
  /// A slider at [value].
  const BrutalSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.onChangeEnd,
    this.semanticLabel,
    this.semanticFormatterCallback,
    this.style,
    this.mouseCursor,
  });

  /// The value.
  final double value;

  /// Called as it moves; null disables it.
  final ValueChanged<double>? onChanged;

  /// The least value.
  final double min;

  /// The most.
  final double max;

  /// How many steps it snaps to, when it snaps.
  final int? divisions;

  /// Called when a drag ends.
  final ValueChanged<double>? onChangeEnd;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// How a screen reader says a value.
  final String Function(double value)? semanticFormatterCallback;

  /// Its style, over [BrutalThemeData.sliderStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `depth`, `shadows`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final BrutalStyle? style;

  /// The cursor over the track and the thumb; a [WidgetStateMouseCursor]
  /// resolves per state (disabled, dragged), as material_ui's `Slider`
  /// resolves its own. Null: a click over the track, a grab over the
  /// thumb, grabbing over both while it is dragged and the basic arrow
  /// while it is off, as ui_core's `RawRangeSlider`.
  final MouseCursor? mouseCursor;

  @override
  State<BrutalSlider> createState() => _BrutalSliderState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min))
      ..add(DoubleProperty('max', max))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
    properties.add(
      DiagnosticsProperty<MouseCursor>(
        'mouseCursor',
        mouseCursor,
        defaultValue: null,
      ),
    );
  }
}

class _BrutalSliderState extends State<BrutalSlider> {
  bool _pressed = false;

  // One cursor from the slider's state, as ui_core's RawRangeSlider: the
  // given one at the state; else the arrow while off, grabbing while dragged
  // (over the thumb and the track alike: a quick hand is past the thumb
  // before a frame brings it), a grab over the thumb, a click elsewhere.
  MouseCursor _cursor({required bool thumb}) {
    final enabled = widget.onChanged != null;
    final given = widget.mouseCursor;
    if (given != null) {
      return WidgetStateProperty.resolveAs<MouseCursor>(given, {
        if (!enabled) WidgetState.disabled,
        if (enabled && _pressed) WidgetState.dragged,
      });
    }
    if (!enabled) return SystemMouseCursors.basic;
    if (_pressed) return SystemMouseCursors.grabbing;
    return thumb ? SystemMouseCursors.grab : SystemMouseCursors.click;
  }

  /// The value the drag last set: a drag can end before the parent has
  /// built with it.
  double? _last;

  void _setPressed(bool pressed) {
    if (_pressed != pressed) setState(() => _pressed = pressed);
  }

  @override
  void didUpdateWidget(BrutalSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.onChanged == null) {
      _pressed = false;
      _last = null;
    }
  }

  double get _fraction => widget.max == widget.min
      ? 0
      : ((widget.value - widget.min) / (widget.max - widget.min)).clamp(
          0.0,
          1.0,
        );

  double _valueAt(double dx, double width, double reach, bool rtl) {
    final usable = width - reach;
    var f = usable <= 0 ? 0.0 : ((dx - reach / 2) / usable).clamp(0.0, 1.0);
    if (rtl) f = 1 - f;
    final d = widget.divisions;
    if (d != null) f = (f * d).round() / d;
    return widget.min + f * (widget.max - widget.min);
  }

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final layers = [widget.style, theme.sliderStyle];
    final enabled = widget.onChanged != null;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final reach = _reachOf(context);
    // Its sizes hold the row it runs along.
    return RawStyleOf(layers, const {}).constrain(
      LayoutBuilder(
        builder: (context, box) {
          final width = box.hasBoundedWidth ? box.maxWidth : _rowWidth;
          final usable = width - reach;
          final left = (rtl ? 1 - _fraction : _fraction) * usable;
          void set(double dx) =>
              widget.onChanged!(_last = _valueAt(dx, width, reach, rtl));
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            // A tap moves it there and ends there, as Flutter's own.
            onTapUp: enabled
                ? (d) {
                    set(d.localPosition.dx);
                    widget.onChangeEnd?.call(_last ?? widget.value);
                    _last = null;
                  }
                : null,
            onHorizontalDragDown: enabled ? (_) => _setPressed(true) : null,
            onHorizontalDragCancel: enabled ? () => _setPressed(false) : null,
            onHorizontalDragStart: enabled
                ? (d) => set(d.localPosition.dx)
                : null,
            onHorizontalDragUpdate: enabled
                ? (d) => set(d.localPosition.dx)
                : null,
            onHorizontalDragEnd: enabled
                ? (_) {
                    _setPressed(false);
                    widget.onChangeEnd?.call(_last ?? widget.value);
                    _last = null;
                  }
                : null,
            // The whole slider is the one control the keyboard and a screen
            // reader find, as Flutter's own; the thumb is its face.
            child: RawValueHandle(
              value: widget.value.clamp(widget.min, widget.max),
              min: widget.min,
              max: widget.max,
              divisions: widget.divisions,
              dragging: _pressed,
              minimumSize: Size(width, reach),
              mouseCursor: _cursor(thumb: false),
              semanticLabel: widget.semanticLabel,
              semanticFormatterCallback: widget.semanticFormatterCallback,
              onChanged: widget.onChanged,
              onChangeEnd: widget.onChangeEnd,
              builder: (context, states) => SizedBox(
                height: reach,
                width: width,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // The track meets the column's edges; its ink runs from
                    // the start to the thumb's centre.
                    Positioned.fill(
                      child: Center(
                        child: _Track(
                          start: 0,
                          end: (reach / 2 + _fraction * usable) / width,
                          enabled: enabled,
                          layers: layers,
                        ),
                      ),
                    ),
                    Positioned(
                      left: left,
                      top: 0,
                      width: reach,
                      height: reach,
                      child: MouseRegion(
                        cursor: _cursor(thumb: true),
                        child: _thumbFace(theme, states, _pressed, layers),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A span on a [BrutalRangeSlider]'s track: its [start] and [end] values.
///
/// ```dart
/// const BrutalRangeValues(10, 40)
/// ```
@immutable
class BrutalRangeValues {
  /// The span from [start] to [end].
  const BrutalRangeValues(this.start, this.end);

  /// The lower end.
  final double start;

  /// The upper end.
  final double end;

  @override
  bool operator ==(Object other) =>
      other is BrutalRangeValues && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'BrutalRangeValues($start, $end)';
}

/// A span along a ruled track: text colour between two square thumbs, each a
/// slider of its own to the keyboard and a screen reader. The thumb moved
/// last stands on top.
///
/// Reads [style] as [BrutalSlider] does, then
/// [BrutalThemeData.sliderStyle].
///
/// ```dart
/// BrutalRangeSlider(values: const BrutalRangeValues(10, 40), min: 0, max: 60, startLabel: 'Lowest price', endLabel: 'Highest price', onChanged: (v) => setState(() => price = v))
/// ```
class BrutalRangeSlider extends StatelessWidget {
  /// A range slider over [values].
  const BrutalRangeSlider({
    super.key,
    required this.values,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.startLabel,
    this.endLabel,
    this.semanticFormatterCallback,
    this.style,
  });

  /// The span, as Flutter's `RangeSlider` takes it.
  final BrutalRangeValues values;

  /// Called as either end moves; null disables it.
  final ValueChanged<BrutalRangeValues>? onChanged;

  /// The least value.
  final double min;

  /// The most.
  final double max;

  /// How many steps it snaps to.
  final int? divisions;

  /// What a screen reader calls the lower thumb.
  final String? startLabel;

  /// What a screen reader calls the upper thumb.
  final String? endLabel;

  /// How a screen reader says a value.
  final String Function(double value)? semanticFormatterCallback;

  /// Its style, over [BrutalThemeData.sliderStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `depth`, `shadows`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final layers = [style, theme.sliderStyle];
    final reach = _reachOf(context);
    // Its sizes hold the row it runs along.
    return RawStyleOf(layers, const {}).constrain(
      RawRangeSlider(
        values: RawRangeValues(values.start, values.end),
        onChanged: onChanged == null
            ? null
            : (v) => onChanged!(BrutalRangeValues(v.start, v.end)),
        min: min,
        max: max,
        divisions: divisions,
        startLabel: startLabel,
        endLabel: endLabel,
        semanticFormatterCallback: semanticFormatterCallback,
        thumbSize: Size.square(reach),
        // The track meets the column's edges, past the thumbs' centres, as a
        // slider's does; its ink runs between the thumbs' centres.
        trackBuilder: (context, track) => LayoutBuilder(
          builder: (context, box) {
            final w = box.maxWidth;
            final full = w + reach;
            return OverflowBox(
              minWidth: full,
              maxWidth: full,
              child: _Track(
                start: (reach / 2 + track.start * w) / full,
                end: (reach / 2 + track.end * w) / full,
                enabled: track.enabled,
                layers: layers,
              ),
            );
          },
        ),
        thumbBuilder: (context, index, states) =>
            _thumbFace(theme, states, false, layers),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('start', values.start))
      ..add(DoubleProperty('end', values.end))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

/// A choice that stays on: words (and a glyph) in a ruled cell, flat; text colour
/// with paper words while [selected]. A press goes text colour too. A null
/// [onSelected] greys it. At a larger text size the cell grows with its
/// words, keeping them clear of its rules, as Material's filter chip does.
///
/// Reads [style]'s `fill` (while chosen or pressed), `foreground`, `edge`,
/// `padding`, `minimumSize` (its height), `textStyle` and `iconSize` in its
/// states, chosen among them, then [BrutalThemeData.chipStyle]'s.
///
/// ```dart
/// BrutalChip(label: Text('Free'), selected: free, onSelected: (on) => setState(() => free = on))
/// ```
class BrutalChip extends StatelessWidget {
  /// A chip reading [label].
  const BrutalChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.icon,
    this.style,
  });

  /// The text.
  final Widget label;

  /// Whether it is on.
  final bool selected;

  /// Called with the new state; null disables it.
  final ValueChanged<bool>? onSelected;

  /// A glyph before the text.
  final Widget? icon;

  /// Its style, over [BrutalThemeData.chipStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `mouseCursor`, `depth`, `shadows`,
  /// `tapTargetSize`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final BrutalStyle? style;

  /// Its height at the reader's own text size; it grows with larger text.
  static const double height = 36;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    return brutalTapTarget(
      context,
      RawStyleOf([style, theme.chipStyle], const {}),
      child: RawButton(
        mouseCursor: brutalCursor([style, theme.chipStyle]),
        onPressed: onSelected == null ? null : () => onSelected!(!selected),
        selected: selected,
        // A filter chip is a toggle button: a button that is selected.
        semanticSelected: selected,
        semanticLabel: brutalTextOf(label),
        excludeSemantics: brutalTextOf(label) != null,
        builder: (context, states, _) {
          final disabled = states.contains(WidgetState.disabled);
          final lit = selected || states.contains(WidgetState.pressed);
          final layered = RawStyleOf(
            [style, theme.chipStyle],
            {...states, if (selected) WidgetState.selected},
          );
          final words =
              layered.foregroundColor ??
              (disabled
                  ? (selected ? c.surface : c.disabled)
                  : lit
                  ? c.onColor(layered.backgroundColor ?? c.foreground)
                  : c.foreground);
          final least = layered.minimumSize?.height ?? height;
          return ConstrainedBox(
            constraints: layered.boxOf(BoxConstraints(minHeight: least)),
            child: BrutalRuledSurface(
              states: states,
              motion: BrutalTheme.of(context).motion.color,
              decoration: layered.form(
                BrutalSurfaceDecoration(
                  fill: lit
                      ? (layered.backgroundColor ??
                            (disabled ? c.disabled : c.foreground))
                      : c.surface,
                  border:
                      layered.ruleColor(c) ??
                      (disabled ? c.disabled : c.foreground),
                  foreground: words,
                  focus: states.contains(WidgetState.focused)
                      ? theme.focusColorOn(
                          lit
                              ? (layered.backgroundColor ?? c.foreground)
                              : c.surface,
                        )
                      : c.foreground.withValues(alpha: 0),
                ),
              ),
              child: Padding(
                padding:
                    layered.padding(Directionality.of(context)) ??
                    EdgeInsets.symmetric(
                      horizontal: BrutalSpacing.medium,
                      // The words' line (20) centred between the rules: as
                      // tall as [height] at 1x, taller as the words grow.
                      vertical: math.max(
                        0,
                        (least - 20 - 2 * theme.borderWidth) / 2,
                      ),
                    ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      // The glyph grows with the words beside it.
                      BrutalGlyphSlot(
                        icon!,
                        size: MediaQuery.textScalerOf(context)
                            .scale(layered.iconSize ?? 16),
                        color: words,
                      ),
                      const SizedBox(width: BrutalSpacing.small),
                    ],
                    Flexible(
                      child: brutalSlot(
                        label,
                        layered
                            .text(
                              theme.textTheme.label.copyWith(
                                fontSize: 14,
                                height: 20 / 14,
                              ),
                            )
                            .copyWith(color: words),
                        (w, s) => RawCapCenter(
                          capHeightFactor: BrutalTheme.of(context)
                              .capHeightFactor,
                          child: Text(
                            w,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: s,
                          ),
                        ),
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
              ),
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
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(
        FlagProperty('enabled', value: onSelected != null, ifFalse: 'disabled'),
      );
  }
}

/// A score out of [max]: cells on shared rules in one flat strip, a star in
/// each; the cells up to [value] are text colour with a paper star. A null
/// [onChanged] greys it.
///
/// The behaviour is ui_core's ([RawRating]): a tap sets the cell tapped,
/// a drag sweeps along the strip, and a pointer resting over it text colours the
/// cells up to it, the score it would set. It is one tab stop: Right and Up
/// raise the score, Left and Down lower it (mirrored right to left), End
/// fills it, Home or 0 clears it, a digit sets that many. A screen reader
/// hears a slider, "Your rating, 3 of 5", and steps it.
///
/// Reads [style]'s `fill` (the strip's background at rest, a highlighted cell's when
/// scored or pressed), `edge` (the rules), `foreground` (a star at rest),
/// `minimumSize` (a cell's side) and `iconSize`, then
/// [BrutalThemeData.ratingStyle]'s.
///
/// ```dart
/// BrutalRating(value: stars, semanticLabel: 'Your rating', onChanged: (v) => setState(() => stars = v))
/// ```
class BrutalRating extends StatelessWidget {
  /// A rating at [value].
  const BrutalRating({
    super.key,
    required this.value,
    required this.onChanged,
    this.max = 5,
    this.semanticLabel,
    this.style,
  });

  /// The score, 0 to [max].
  final int value;

  /// Called with the score set; null disables it.
  final ValueChanged<int>? onChanged;

  /// The most it can be.
  final int max;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Its style, over [BrutalThemeData.ratingStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `iconSize`, `depth`, `shadows`, `tapTargetSize`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final enabled = onChanged != null;
    final layers = [style, theme.ratingStyle];
    final strip = RawStyleOf(layers, {if (!enabled) WidgetState.disabled});
    final rule = strip.ruleColor(c) ?? (enabled ? c.foreground : c.disabled);
    final side = strip.squareOf(strip.minimumSize?.height ?? 40.0);
    // The strip's states, the same for every cell (the strip is one stop).
    return _FocusShownScope(
      builder: (context, shown) => Align(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: 1,
        heightFactor: 1,
        child: RawRating(
          value: value.toDouble(),
          itemCount: max,
          onChanged: enabled
              ? (to) {
                  if (to.round() != value) onChanged!(to.round());
                }
              : null,
          semanticLabel: semanticLabel,
          itemBuilder: (context, item) {
            final on = item.fill >= 0.5;
            final cell = RawStyleOf(layers, {
              ...item.states.difference(const {WidgetState.focused}),
              if (on) WidgetState.selected,
            });
            final glyph =
                cell.foregroundColor ??
                (!enabled
                    ? (on ? c.surface : c.disabled)
                    : on
                    ? c.onColor(cell.backgroundColor ?? c.foreground)
                    : c.foreground);
            // Each cell stands in its own target (40 under a finger), so a
            // lit cell is a block inside its rules.
            return brutalTapTarget(
              context,
              cell,
              child: SizedBox.square(
                dimension: side,
                child: ColoredBox(
                  color: on
                      ? (cell.backgroundColor ??
                            (enabled ? c.foreground : c.disabled))
                      : c.foreground.withValues(alpha: 0),
                  child: Center(
                    child: brutalGlyph(
                      context,
                      BrutalGlyph.rating,
                      size: cell.iconSize ?? 20,
                      color: glyph,
                    ),
                  ),
                ),
              ),
            );
          },
          // The rating takes keyboard focus as one control.
          layoutBuilder: (context, items) => BrutalSurface(
            clipBehavior: Clip.antiAlias,
            decoration: strip.form(
              BrutalSurfaceDecoration(
                fill: strip.backgroundColor ?? c.surface,
                border: rule,
                foreground: c.foreground,
                focus: shown ? c.foreground : c.foreground.withValues(alpha: 0),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (i, item) in items.indexed) ...[
                  if (i > 0)
                    SizedBox(
                      width: theme.borderWidth,
                      height: side,
                      child: ColoredBox(color: rule),
                    ),
                  item,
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
      ..add(IntProperty('value', value))
      ..add(IntProperty('max', max));
  }
}

/// A file a [BrutalFileDrop] holds.
@immutable
class BrutalFile {
  /// A file called [name], of [bytes].
  const BrutalFile({required this.name, required this.bytes, this.progress});

  /// Its name.
  final String name;

  /// Its size.
  final int bytes;

  /// How much of it has gone up, 0 to 1; null once it is up.
  final double? progress;
}

/// Where files go: a box in a dashed rule that a press opens the picker
/// from ([onChoose]), then a row for each file it holds, each with its size
/// (or how far up it is) and a button that takes it out ([onRemove]). The
/// package takes no drops itself: an app that does sets [dragging] while a
/// file is over the box, and its rule goes heavy, as under a pointer.
///
/// Reads [style]'s `fill` (the box at rest; pressed, it goes text colour), `edge`
/// (the dashed rule and each file's), `foreground`, `padding`, `textStyle`
/// (the call to action) and `iconSize` in its states, then
/// [BrutalThemeData.fileDropStyle]'s.
///
/// ```dart
/// BrutalFileDrop(labelText: 'Proof of student status', hintText: 'A photo or a PDF, up to 10 MB', files: files, onChoose: pick, onRemove: (f) => setState(() => files.remove(f)))
/// ```
class BrutalFileDrop extends StatelessWidget {
  /// A file box.
  const BrutalFileDrop({
    super.key,
    required this.onChoose,
    this.buttonLabel,
    this.files = const [],
    this.onRemove,
    this.labelText,
    this.hintText,
    this.errorText,
    this.dragging = false,
    this.style,
  });

  /// Opens the picker; null disables the box.
  final VoidCallback? onChoose;

  /// The call to action in the box: its text under the arrow, and the
  /// first words a screen reader says for the box after [labelText]; null
  /// says [BrutalLocalizations.chooseFileLabel] ("Choose a file").
  final String? buttonLabel;

  /// The files it holds.
  final List<BrutalFile> files;

  /// Takes a file out.
  final ValueChanged<BrutalFile>? onRemove;

  /// The text over the box.
  final String? labelText;

  /// What it takes, under the call to action.
  final String? hintText;

  /// What is wrong, under the box, as a text field shows it: its rule goes
  /// red and it says it is invalid. Empty, the rule alone goes red (the
  /// words stand elsewhere). A [BrutalFormField] round it does the same
  /// with its own error.
  final String? errorText;

  /// Whether a dragged file is over the box: its rule goes heavy, as under a
  /// pointer, until the file leaves or is let go. An off box stays as it is.
  final bool dragging;

  /// Its style, over [BrutalThemeData.fileDropStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `mouseCursor`, `depth`, `shadows`,
  /// `tapTargetSize`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final BrutalStyle? style;

  static const String _dot = ' · ';

  // A file's size in the reader's digits: "512 B", "48 KB", "1.4 MB"; in
  // another language in its units too (1,4 MB, 1,4 Mo).
  static String _size(BuildContext context, int bytes) {
    final words = RawWidgetsLocalizations.of(context);
    if ((Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') != 'en') {
      return words.formatFileSize(bytes, binary: true);
    }
    if (bytes < 1024) return '${words.formatDecimal(bytes)} B';
    if (bytes < 1024 * 1024) {
      return '${words.formatDecimal((bytes / 1024).round())} KB';
    }
    return '${words.formatDecimal(bytes / 1024 / 1024, fractionDigits: 1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final t = theme.textTheme;
    final layers = [style, theme.fileDropStyle];
    final rest = RawStyleOf(layers, {
      if (onChoose == null) WidgetState.disabled,
    });
    final fileRule = rest.ruleColor(c) ?? theme.ruleColor;
    final words = RawWidgetsLocalizations.of(context);
    final call = buttonLabel ?? BrutalLocalizations.of(context).chooseFileLabel;
    Widget box(BuildContext context) {
      // Its own error, or that of a field round it.
      final wrong = RawInputDecorator.isErrorOf(context);
      return RawButton(
        mouseCursor: brutalCursor(layers),
        onPressed: onChoose,
        semanticLabel: [
          labelText,
          call,
          hintText,
        ].whereType<String>().join(', '),
        excludeSemantics: true,
        isError: wrong,
        builder: (context, states, _) {
          final disabled = states.contains(WidgetState.disabled);
          final pressed = states.contains(WidgetState.pressed);
          final layered = RawStyleOf(layers, states);
          final ink =
              layered.foregroundColor ??
              (disabled
                  ? c.disabled
                  : pressed
                  ? c.paper
                  : c.foreground);
          return CustomPaint(
            painter: _DashedRule(
              color:
                  layered.ruleColor(c) ??
                  (disabled
                      ? c.disabled
                      : wrong
                      ? c.danger
                      : c.foreground),
              fill: pressed && !disabled
                  ? c.foreground
                  : (layered.backgroundColor ?? c.surface),
              focus: states.contains(WidgetState.focused)
                  ? theme.focusColorOn(
                      pressed && !disabled
                          ? c.foreground
                          : (layered.backgroundColor ?? c.surface),
                    )
                  : null,
              // Under a pointer, or a dragged file, its rule goes heavy.
              width:
                  layered.ruleWidth(theme.borderWidth) *
                  (brutalPointed(states) || (dragging && !disabled) ? 2 : 1),
            ),
            child: Padding(
              padding:
                  layered.padding(Directionality.of(context)) ??
                  const EdgeInsets.all(BrutalSpacing.large),
              child: Column(
                children: [
                  brutalGlyph(
                    context,
                    RawGlyph.upload,
                    size: layered.iconSize ?? 24,
                    color: ink,
                  ),
                  const SizedBox(height: BrutalSpacing.small),
                  Text(
                    call,
                    style: layered.text(t.label).copyWith(color: ink),
                    textAlign: TextAlign.center,
                  ),
                  if (hintText != null) ...[
                    const SizedBox(height: BrutalSpacing.tight),
                    Text(
                      hintText!,
                      style: t.secondary.copyWith(
                        color: pressed && !disabled ? c.paper : null,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (labelText != null)
          Padding(
            padding: const EdgeInsets.only(bottom: BrutalSpacing.small),
            child: ExcludeSemantics(
              child: Text(
                labelText!,
                style: t.label.copyWith(
                  fontSize: 14,
                  height: 20 / 14,
                  color: onChoose == null ? c.disabled : c.foreground,
                ),
              ),
            ),
          ),
        // Its sizes hold the drop box; its error stands under it.
        brutalErrorField(
          errorText: errorText,
          enabled: onChoose != null,
          child: rest.constrain(Builder(builder: box)),
        ),
        for (final file in files) ...[
          const SizedBox(height: BrutalSpacing.small),
          BrutalSurface(
            decoration: rest.form(
              BrutalSurfaceDecoration(
                fill: rest.backgroundColor ?? c.surface,
                border: fileRule,
                foreground: c.foreground,
              ),
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.only(
                start: BrutalSpacing.medium,
                end: BrutalSpacing.tight,
                top: BrutalSpacing.tight,
                bottom: BrutalSpacing.tight,
              ),
              child: Row(
                children: [
                  brutalGlyph(
                    context,
                    BrutalGlyph.file,
                    size: 20,
                    color: c.foreground,
                  ),
                  const SizedBox(width: BrutalSpacing.medium),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          file.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.label.copyWith(
                            fontSize: 14,
                            height: 20 / 14,
                          ),
                        ),
                        Text(
                          file.progress == null
                              ? _size(context, file.bytes)
                              // How far, then how much: "42% · 1.4 MB".
                              : '${words.formatPercent(file.progress!)}'
                                    '${BrutalFileDrop._dot}'
                                    '${_size(context, file.bytes)}',
                          style: t.secondary,
                        ),
                        if (file.progress != null) ...[
                          const SizedBox(height: BrutalSpacing.tight),
                          SizedBox(
                            height: BrutalSpacing.tight,
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: FractionallySizedBox(
                                widthFactor: file.progress!.clamp(0.0, 1.0),
                                child: ColoredBox(color: c.foreground),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (onRemove != null)
                    brutalTapTarget(
                      context,
                      rest,
                      child: RawButton(
                        mouseCursor: brutalCursor(layers),
                        onPressed: () => onRemove!(file),
                        semanticLabel:
                            '${RawWidgetsLocalizations.of(context).tagInputDeleteLabel} ${file.name}',
                        builder: (context, states, _) {
                          final pressed = states.contains(WidgetState.pressed);
                          return SizedBox.square(
                            dimension: 40,
                            child: CustomPaint(
                              foregroundPainter: brutalCellMark(
                                states,
                                focus: pressed ? c.paper : c.foreground,
                                ink: pressed ? c.paper : c.foreground,
                              ),
                              child: ColoredBox(
                                color: pressed
                                    ? c.foreground
                                    : c.foreground.withValues(alpha: 0),
                                child: brutalGlyph(
                                  context,
                                  RawGlyph.close,
                                  size: 20,
                                  color: pressed ? c.paper : c.foreground,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('files', files.length))
      ..add(
        FlagProperty('enabled', value: onChoose != null, ifFalse: 'disabled'),
      );
  }
}

/// A box filled with [fill] in a dashed square rule (8 on, 6 off), and the
/// focus rule outside it when [focus] is given.
class _DashedRule extends CustomPainter {
  _DashedRule({
    required this.color,
    required this.fill,
    required this.width,
    this.focus,
  });

  final Color color;
  final Color fill;
  final double width;
  final Color? focus;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = fill);
    final w = width;
    final paint = Paint()..color = color;
    void run(Offset from, Offset along, double length, Offset across) {
      for (var d = 0.0; d < length; d += 14) {
        final dash = (length - d).clamp(0.0, 8.0);
        final a = from + along * d;
        canvas.drawRect(
          Rect.fromPoints(a, a + along * dash + across * w),
          paint,
        );
      }
    }

    run(Offset.zero, const Offset(1, 0), size.width, const Offset(0, 1));
    run(
      Offset(0, size.height - w),
      const Offset(1, 0),
      size.width,
      const Offset(0, 1),
    );
    run(Offset.zero, const Offset(0, 1), size.height, const Offset(1, 0));
    run(
      Offset(size.width - w, 0),
      const Offset(0, 1),
      size.height,
      const Offset(1, 0),
    );
    if (focus != null) {
      const out = BrutalMetrics.focusGap + BrutalMetrics.focusWidth / 2;
      canvas.drawRect(
        rect.inflate(out),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = BrutalMetrics.focusWidth
          ..color = focus!,
      );
    }
  }

  @override
  bool shouldRepaint(_DashedRule old) =>
      old.color != color ||
      old.fill != fill ||
      old.width != width ||
      old.focus != focus;
}

/// Shows a part's focus as the last input decides (ui_core's
/// [RawFocusShown]): a key that moves the focus shows it, a tap or a click
/// that focuses the part doesn't, and the mark follows a later change of
/// input without a rebuild from above.
class _FocusShownScope extends StatefulWidget {
  const _FocusShownScope({required this.builder});

  /// Builds the part, [shown] whether its focus shows.
  final Widget Function(BuildContext context, bool shown) builder;

  @override
  State<_FocusShownScope> createState() => _FocusShownScopeState();
}

class _FocusShownScopeState extends State<_FocusShownScope> {
  bool _isShown = false;
  late final RawFocusShown _shown = RawFocusShown((on) {
    if (mounted && on != _isShown) setState(() => _isShown = on);
  });

  @override
  void dispose() {
    _shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onFocusChange: _shown.onFocusChange,
    child: widget.builder(context, _isShown),
  );
}
