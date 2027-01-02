import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'plate.dart';

/// A choice of a [Win95SegmentedControl] or a [Win95ToggleGroup].
///
/// {@category Choices}
@immutable
class Win95Segment<T> {
  /// A choice with a [label], an [icon] or both.
  const Win95Segment({
    required this.value,
    required this.label,
    this.icon,
    this.showsLabel = true,
    this.semanticLabel,
    this.enabled = true,
  });

  /// What it stands for.
  final T value;

  /// Its name.
  final String label;

  /// A picture before the name, 16 pixels wide.
  final Widget? icon;

  /// Whether the name is shown. Without it there is the [icon] alone.
  final bool showsLabel;

  /// What a screen reader says; null for the [label].
  final String? semanticLabel;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A few choices side by side, as joined buttons, of which one stays pressed.
///
/// ```dart
/// Win95SegmentedControl<String>(
///   semanticLabel: 'Period',
///   segments: const [
///     Win95Segment(value: 'week', label: 'Week'),
///     Win95Segment(value: 'month', label: 'Month'),
///   ],
///   value: period,
///   onChanged: (next) => setState(() => period = next),
/// )
/// ```
///
/// For more than five choices use a [Win95Select].
///
/// {@category Choices}
class Win95SegmentedControl<T> extends StatelessWidget {
  /// Lets the user choose one of [segments].
  const Win95SegmentedControl({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.expand = false,
    this.semanticLabel,
    this.style,
  });

  /// The choices.
  final List<Win95Segment<T>> segments;

  /// The one that is chosen.
  final T value;

  /// Called with the new choice. Null switches the control off.
  final ValueChanged<T>? onChanged;

  /// Whether the choices share the whole width.
  final bool expand;

  /// What is chosen here, for screen readers.
  final String? semanticLabel;

  /// Its style, over [Win95ThemeData.segmentedControlStyle].
  final Win95Style? style;

  @override
  Widget build(BuildContext context) => _Segments<T>(
    segments: segments,
    selected: {value},
    onSelectionChanged: switch (onChanged) {
      null => null,
      final change => (next) => change(next.single),
    },
    expand: expand,
    semanticLabel: semanticLabel,
    style: style,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

/// Joined buttons that stay pressed, each on its own or one at a time.
///
/// ```dart
/// Win95ToggleGroup<String>(
///   semanticLabel: 'Style',
///   options: const [
///     Win95Segment(value: 'bold', label: 'Bold'),
///     Win95Segment(value: 'italic', label: 'Italic'),
///   ],
///   selected: styles,
///   onSelectionChanged: (next) => setState(() => styles = next),
/// )
/// ```
///
/// {@category Choices}
class Win95ToggleGroup<T> extends StatelessWidget {
  /// Turns [options] on and off.
  const Win95ToggleGroup({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelectionChanged,
    this.multiSelectionEnabled = true,
    this.emptySelectionAllowed = true,
    this.expand = false,
    this.semanticLabel,
    this.style,
  });

  /// The buttons.
  final List<Win95Segment<T>> options;

  /// Those that are pressed.
  final Set<T> selected;

  /// Called with those that are pressed now. Null switches the buttons off.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// Whether more than one can be pressed.
  final bool multiSelectionEnabled;

  /// Whether the last one can be let go.
  final bool emptySelectionAllowed;

  /// Whether the buttons share the whole width.
  final bool expand;

  /// What the buttons are for, for screen readers.
  final String? semanticLabel;

  /// Its style, over [Win95ThemeData.segmentedControlStyle].
  final Win95Style? style;

  @override
  Widget build(BuildContext context) => _Segments<T>(
    segments: options,
    selected: selected,
    onSelectionChanged: onSelectionChanged,
    multiSelectionEnabled: multiSelectionEnabled,
    emptySelectionAllowed: emptySelectionAllowed,
    expand: expand,
    semanticLabel: semanticLabel,
    style: style,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('selected', selected))
      ..add(
        FlagProperty(
          'enabled',
          value: onSelectionChanged != null,
          ifFalse: 'disabled',
        ),
      );
  }
}

class _Segments<T> extends StatelessWidget {
  const _Segments({
    required this.segments,
    required this.selected,
    required this.onSelectionChanged,
    this.multiSelectionEnabled = false,
    this.emptySelectionAllowed = false,
    required this.expand,
    required this.semanticLabel,
    required this.style,
  });

  final List<Win95Segment<T>> segments;
  final Set<T> selected;
  final ValueChanged<Set<T>>? onSelectionChanged;
  final bool multiSelectionEnabled, emptySelectionAllowed, expand;
  final String? semanticLabel;
  final Win95Style? style;

  int _indexOf(T value) => segments.indexWhere((one) => one.value == value);

  @override
  Widget build(BuildContext context) {
    final layers = [style, Win95Theme.of(context).segmentedControlStyle];
    return RawTapTargetPadding(
      mergeSemantics: false,
      child: RawSegmentedButton<T>(
        options: [for (final segment in segments) segment.value],
        selected: selected,
        onSelectionChanged: onSelectionChanged,
        multiSelectionEnabled: multiSelectionEnabled,
        emptySelectionAllowed: emptySelectionAllowed,
        isEnabled: (value) => segments[_indexOf(value)].enabled,
        labelOf: (value) {
          final segment = segments[_indexOf(value)];
          return segment.semanticLabel ?? segment.label;
        },
        semanticLabel: semanticLabel,
        minimumSize: Size.zero,
        mouseCursor: win95Cursor(layers),
        layoutBuilder: (context, items) => IntrinsicHeight(
          child: Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, item) in items.indexed)
                expand
                    ? Expanded(child: item)
                    // A long label gets more of the room than a short one.
                    : Flexible(
                        flex: win95SegmentWidth(context, segments[i], style),
                        child: item,
                      ),
            ],
          ),
        ),
        itemBuilder: (context, value, states) =>
            _face(context, segments[_indexOf(value)], layers, states),
      ),
    );
  }

  Widget _face(
    BuildContext context,
    Win95Segment<T> segment,
    List<Win95Style?> layers,
    Set<WidgetState> states,
  ) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final look = Win95StyleOf(layers, states);
    final disabled = states.contains(WidgetState.disabled);
    final text = look.text(theme.textTheme.body);
    final room = _roomIn(context, look, expand: expand);
    final least = _leastOf(context);
    final words = win95Label(
      context,
      Text(segment.label),
      style: text,
      color: look.foregroundColor ?? (disabled ? c.disabledText : c.text),
      textAlign: TextAlign.center,
      alignment: Alignment.center,
    );
    final icon = switch (segment.icon) {
      null => null,
      final icon => win95Icon(
        context,
        icon,
        times: win95TimesOf(context, text),
        disabled: disabled,
        color: look.foregroundColor,
      ),
    };
    return Win95Plate(
      states: states,
      isOn: states.contains(WidgetState.selected),
      color: look.backgroundColor,
      minSize: look.pixelMinimumSize(grid) ?? (least, least),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          grid.size(room.left),
          grid.size(room.top),
          grid.size(room.right),
          grid.size(room.bottom),
        ),
        child: icon == null
            ? words
            : !segment.showsLabel
            ? icon
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  icon,
                  SizedBox(width: grid.size(6)),
                  Flexible(child: words),
                ],
              ),
      ),
    );
  }
}

Win95Insets _roomIn(
  BuildContext context,
  Win95StyleOf look, {
  bool expand = false,
}) {
  // A label in the middle of a share of the width has room beside it already, and
  // needs all of it when it is long.
  final side = expand
      ? 6
      : Win95Theme.isTouched(context)
      ? 13
      : 10;
  return look.pixelPadding(Win95Grid.of(context), Directionality.of(context)) ??
      (left: side, top: 2, right: side, bottom: 2);
}

int _leastOf(BuildContext context) => Win95Theme.isTouched(context) ? 40 : 23;

/// How many pixels [segment] takes with its whole label.
int win95SegmentWidth(
  BuildContext context,
  Win95Segment<Object?> segment, [
  Win95Style? style,
]) {
  final theme = Win95Theme.of(context);
  final look = Win95StyleOf([style, theme.segmentedControlStyle], const {});
  final text = look.text(theme.textTheme.body);
  final room = _roomIn(context, look);
  final icon = segment.icon == null ? 0 : 16 * win95TimesOf(context, text);
  final words = segment.icon == null || segment.showsLabel
      ? win95WidthOf(context, segment.label, text)
      : 0;
  return math.max(
    look.pixelMinimumSize(Win95Grid.of(context))?.$1 ?? _leastOf(context),
    room.left + icon + (icon > 0 && words > 0 ? 6 : 0) + words + room.right,
  );
}
