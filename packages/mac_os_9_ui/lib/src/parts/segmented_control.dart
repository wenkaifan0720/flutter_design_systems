import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/row.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'bevel_button.dart';
import 'common.dart';
import 'joint.dart';
import 'window_scope.dart';

/// A choice of a [MacOs9SegmentedControl] or a [MacOs9ToggleGroup].
///
/// {@category Choices}
@immutable
class MacOs9Segment<T> {
  /// A choice with a [label], an [icon] or both.
  const MacOs9Segment({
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
/// MacOs9SegmentedControl<String>(
///   semanticLabel: 'Period',
///   segments: const [
///     MacOs9Segment(value: 'week', label: 'Week'),
///     MacOs9Segment(value: 'month', label: 'Month'),
///   ],
///   value: period,
///   onChanged: (next) => setState(() => period = next),
/// )
/// ```
///
/// For more than five choices use a [MacOs9Select].
///
/// {@category Choices}
class MacOs9SegmentedControl<T> extends StatelessWidget {
  /// Lets the user choose one of [segments].
  const MacOs9SegmentedControl({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.expand = false,
    this.semanticLabel,
    this.style,
  });

  /// The choices.
  final List<MacOs9Segment<T>> segments;

  /// The one that is chosen.
  final T value;

  /// Called with the new choice. Null switches the control off.
  final ValueChanged<T>? onChanged;

  /// Whether the choices share the whole width.
  final bool expand;

  /// What is chosen here, for screen readers.
  final String? semanticLabel;

  /// Its style, over [MacOs9ThemeData.segmentedControlStyle].
  final MacOs9Style? style;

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
/// MacOs9ToggleGroup<String>(
///   semanticLabel: 'Style',
///   options: const [
///     MacOs9Segment(value: 'bold', label: 'Bold'),
///     MacOs9Segment(value: 'italic', label: 'Italic'),
///   ],
///   selected: styles,
///   onSelectionChanged: (next) => setState(() => styles = next),
/// )
/// ```
///
/// {@category Choices}
class MacOs9ToggleGroup<T> extends StatelessWidget {
  /// Turns [options] on and off.
  const MacOs9ToggleGroup({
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
  final List<MacOs9Segment<T>> options;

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

  /// Its style, over [MacOs9ThemeData.segmentedControlStyle].
  final MacOs9Style? style;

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

  final List<MacOs9Segment<T>> segments;
  final Set<T> selected;
  final ValueChanged<Set<T>>? onSelectionChanged;
  final bool multiSelectionEnabled, emptySelectionAllowed, expand;
  final String? semanticLabel;
  final MacOs9Style? style;

  int _indexOf(T value) => segments.indexWhere((one) => one.value == value);

  @override
  Widget build(BuildContext context) {
    final layers = [style, MacOs9Theme.of(context).segmentedControlStyle];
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
        mouseCursor: macOs9Cursor(layers),
        layoutBuilder: (context, items) =>
            MacOs9JoinedRow(expand: expand, children: items),
        itemBuilder: (context, value, states) => _face(
          context,
          segments[_indexOf(value)],
          MacOs9Joint.at(_indexOf(value), segments.length),
          layers,
          macOs9Shown(context, states),
        ),
      ),
    );
  }

  Widget _face(
    BuildContext context,
    MacOs9Segment<T> segment,
    MacOs9Joint joint,
    List<MacOs9Style?> layers,
    Set<WidgetState> states,
  ) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final look = MacOs9StyleOf(layers, states);
    final touched = MacOs9Theme.isTouched(context);
    final disabled = states.contains(WidgetState.disabled);
    final pressed = states.contains(WidgetState.pressed);
    final text = look.text(theme.textTheme.body);
    final side = touched ? 13 : 9;
    final room =
        look.pixelPadding(grid, Directionality.of(context)) ??
        (left: side, top: 2, right: side, bottom: 2);
    final least = touched ? macOs9TouchHeight : 20;
    final words = macOs9Label(
      Text(segment.label),
      style: text,
      color:
          look.foregroundColor ??
          (disabled
              ? c.disabledText
              : pressed
              ? c.onPressed
              : c.text),
      textAlign: TextAlign.center,
      alignment: Alignment.center,
    );
    final icon = switch (segment.icon) {
      null => null,
      final icon => macOs9Icon(
        context,
        icon,
        times: macOs9TimesOf(context, text),
        disabled: disabled,
      ),
    };
    return MacOs9Paint(
      minSize: look.pixelMinimumSize(grid) ?? (least, least),
      painter: (canvas) {
        macOs9BevelFace(
          canvas,
          c,
          disabled: disabled,
          pressed: pressed,
          selected: states.contains(WidgetState.selected),
          joint: joint,
        );
        if (look.backgroundColor case final color?) {
          canvas.rect(3, 3, canvas.width - 6, canvas.height - 6, color);
        }
        if (states.contains(WidgetState.focused)) {
          macOs9BevelFocus(canvas, c, joint);
        }
      },
      child: MacOs9Align(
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
              : MacOs9Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    icon,
                    SizedBox(width: grid.size(6)),
                    Flexible(child: words),
                  ],
                ),
        ),
      ),
    );
  }
}

/// How wide a segment with [label] and no icon is, in pixels.
int macOs9SegmentWidth(BuildContext context, String label) {
  final theme = MacOs9Theme.of(context);
  final words = MacOs9StyleOf([
    theme.segmentedControlStyle,
  ], const {}).text(theme.textTheme.body);
  return macOs9WidthOf(context, label, words) +
      2 * (MacOs9Theme.isTouched(context) ? 13 : 9);
}
