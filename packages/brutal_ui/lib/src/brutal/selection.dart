/// [BrutalSlider], [BrutalRangeSlider], [BrutalChip], [BrutalRating] and [BrutalFileDrop].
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

/// The size of a knob.
const double _thumb = 28;

/// The height of the track.
const double _track = 12;

/// The height of a slider and the tap target of its knob, which is that for a finger also with the pointer.
double _reachOf(BuildContext context) => RawTapTargets.of(context).touch.height;

/// The width of a slider where there is no limit, as in a row.
const double _rowWidth = 200;

/// The track of a slider, filled from [start] to [end].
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

/// The knob of a slider, which moves into its shadow while it is dragged.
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

/// A slider for one value.
///
/// A tap on the track moves the knob there. The arrow keys change the value by a step, Page Up and Page Down by a
/// tenth, and Home and End go to the ends.
///
/// ```dart
/// BrutalSlider(value: volume, semanticLabel: 'Volume', onChanged: (v) => setState(() => volume = v))
/// ```
class BrutalSlider extends StatefulWidget {
  /// A slider that shows [value].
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

  /// Called with each new value; null disables the slider.
  final ValueChanged<double>? onChanged;

  /// The least value.
  final double min;

  /// The greatest value.
  final double max;

  /// The number of steps; null for any value.
  final int? divisions;

  /// Called when the user lets go.
  final ValueChanged<double>? onChangeEnd;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Writes a value for a screen reader.
  final String Function(double value)? semanticFormatterCallback;

  /// Its style, over [BrutalThemeData.sliderStyle].
  ///
  /// Uses `backgroundColor` and `sideColor` for the track and the knob, and `foregroundColor` for the filled part.
  /// Doesn't use `padding` and `textStyle`.
  final BrutalStyle? style;

  /// The mouse cursor, which can depend on the state as a [WidgetStateMouseCursor]; null uses a pointing hand on the
  /// track, an open hand on the knob and a closed one while it is dragged.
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

  /// The last value of the drag, which can end before the app has shown it.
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
          return RawDragEscape<double>(
            value: widget.value,
            onEscape: enabled
                ? (before) => widget.onChanged!(_last = before)
                : null,
            child: GestureDetector(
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
            ),
          );
        },
      ),
    );
  }
}

/// The two values of a [BrutalRangeSlider].
///
/// ```dart
/// const BrutalRangeValues(10, 40)
/// ```
@immutable
class BrutalRangeValues {
  /// The values [start] and [end].
  const BrutalRangeValues(this.start, this.end);

  /// The lower value.
  final double start;

  /// The higher value.
  final double end;

  @override
  bool operator ==(Object other) =>
      other is BrutalRangeValues && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'BrutalRangeValues($start, $end)';
}

/// A slider with two knobs for a range of values. Each knob has its own keyboard focus and its own name for a screen
/// reader.
///
/// ```dart
/// BrutalRangeSlider(values: const BrutalRangeValues(10, 40), min: 0, max: 60, startLabel: 'Lowest price', endLabel: 'Highest price', onChanged: (v) => setState(() => price = v))
/// ```
class BrutalRangeSlider extends StatelessWidget {
  /// A slider that shows [values].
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

  /// The two values.
  final BrutalRangeValues values;

  /// Called with the new values when one of them changes; null disables the slider.
  final ValueChanged<BrutalRangeValues>? onChanged;

  /// The least value.
  final double min;

  /// The greatest value.
  final double max;

  /// The number of steps; null for any value.
  final int? divisions;

  /// The name of the lower knob for a screen reader.
  final String? startLabel;

  /// The name of the higher knob for a screen reader.
  final String? endLabel;

  /// Writes a value for a screen reader.
  final String Function(double value)? semanticFormatterCallback;

  /// Its style, over [BrutalThemeData.sliderStyle].
  ///
  /// Doesn't use `padding` and `textStyle`.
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

/// A small button that stays on, as for a filter. While it is [selected] or pressed, its colours are turned over. It
/// grows with the user's text size.
///
/// ```dart
/// BrutalChip(label: Text('Free'), selected: free, onSelected: (on) => setState(() => free = on))
/// ```
class BrutalChip extends StatelessWidget {
  /// A chip with a [label].
  const BrutalChip({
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

  /// Called with the new state; null disables the chip.
  final ValueChanged<bool>? onSelected;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// An icon before the label.
  final Widget? icon;

  /// Its style, over [BrutalThemeData.chipStyle].
  ///
  /// Uses `backgroundColor` while it is on or pressed, `foregroundColor`, `sideColor`, `padding`, the height of
  /// `minimumSize`, `textStyle`, `iconSize`, `mouseCursor` and `tapTargetSize`.
  final BrutalStyle? style;

  /// The height at the normal text size.
  static const double height = 36;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    return brutalTapTarget(
      context,
      RawStyleOf([style, theme.chipStyle], const {}),
      child: RawButton(
        focusNode: focusNode,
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
    properties.add(
      DiagnosticsProperty<FocusNode>(
        'focusNode',
        focusNode,
        defaultValue: null,
      ),
    );
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(
        FlagProperty('enabled', value: onSelected != null, ifFalse: 'disabled'),
      );
  }
}

/// A rating in stars, out of [max].
///
/// A tap on a star sets the rating, and a drag changes it. With the keyboard, the arrow keys change it, End fills it,
/// Home or 0 clears it, and a digit sets it.
///
/// ```dart
/// BrutalRating(value: stars, semanticLabel: 'Your rating', onChanged: (v) => setState(() => stars = v))
/// ```
class BrutalRating extends StatelessWidget {
  /// A rating that shows [value].
  const BrutalRating({
    super.key,
    required this.value,
    required this.onChanged,
    this.max = 5,
    this.semanticLabel,
    this.style,
  });

  /// The rating, 0 to [max].
  final int value;

  /// Called with the new rating; null disables it.
  final ValueChanged<int>? onChanged;

  /// The greatest rating.
  final int max;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [BrutalThemeData.ratingStyle].
  ///
  /// Uses `backgroundColor` and `foregroundColor` for a star in its state, `sideColor`, `minimumSize` for the size of a
  /// cell, `iconSize` and `tapTargetSize`. Doesn't use `padding` and `textStyle`.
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

/// A file of a [BrutalFileDrop].
@immutable
class BrutalFile {
  /// A file with a [name] and its size in [bytes].
  const BrutalFile({required this.name, required this.bytes, this.progress});

  /// The name.
  final String name;

  /// The size.
  final int bytes;

  /// How much of the file is uploaded, 0 to 1; null when it is done.
  final double? progress;
}

/// A box to add files, with a row for each file below it. A tap calls [onChoose], and a button in each row removes the
/// file.
///
/// The package doesn't take dropped files itself. An app that does sets [dragging] while a file is over the box.
///
/// ```dart
/// BrutalFileDrop(labelText: 'Proof of student status', hintText: 'A photo or a PDF, up to 10 MB', files: files, onChoose: pick, onRemove: (f) => setState(() => files.remove(f)))
/// ```
class BrutalFileDrop extends StatelessWidget {
  /// A box to add files.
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

  /// Called on a tap, to choose files; null disables the box.
  final VoidCallback? onChoose;

  /// The label in the box; null uses [BrutalLocalizations.chooseFileLabel].
  final String? buttonLabel;

  /// The files.
  final List<BrutalFile> files;

  /// Called with a file that the user removes; null shows no button.
  final ValueChanged<BrutalFile>? onRemove;

  /// The label above the box.
  final String? labelText;

  /// Which files can be added, below the label in the box.
  final String? hintText;

  /// The error text below the box, with a red border. An empty one shows only the border. In a [BrutalFormField] it
  /// also shows the error of that one.
  final String? errorText;

  /// Whether a file is being dragged over the box. Its border is then thicker, unless the box is disabled.
  final bool dragging;

  /// The style of the box, over [BrutalThemeData.fileDropStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `sideColor` for its border and that of each file, `padding`,
  /// `textStyle` for the label, `iconSize`, `mouseCursor` and `tapTargetSize`.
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
                            child: BrutalCellMark(
                              states,
                              focus: pressed ? c.paper : c.foreground,
                              ink: pressed ? c.paper : c.foreground,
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

/// Draws a box in the colour [fill] with a dashed border, and a border for the keyboard focus outside it with [focus].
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

/// Shows the focus of a component only while the user uses the keyboard ([RawFocusShown]).
class _FocusShownScope extends StatefulWidget {
  const _FocusShownScope({required this.builder});

  /// Builds the component; [shown] says whether to show the focus.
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
