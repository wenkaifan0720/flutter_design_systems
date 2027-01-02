import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../paint/canvas.dart';
import '../paint/gel.dart';
import '../paint/gels.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// One of the segments of a [MacOsXSegmentedControl].
///
/// {@category Controls}
@immutable
class MacOsXSegment<T> {
  /// A segment for [value] that shows [child].
  const MacOsXSegment({
    required this.value,
    required this.child,
    this.semanticLabel,
    this.enabled = true,
  });

  /// What is chosen with it.
  final T value;

  /// A sign, such as [MacOsXIcons.listView] in a [MacOsXIcon], or a [Text].
  final Widget child;

  /// The name for a screen reader, which a sign needs.
  final String? semanticLabel;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A few segments side by side of which one is chosen, such as the views of a
/// list.
///
/// ```dart
/// MacOsXSegmentedControl<Layout>(
///   segments: const [
///     MacOsXSegment(
///       value: Layout.pictures,
///       semanticLabel: 'Pictures',
///       child: MacOsXIcon(MacOsXIcons.pictureView),
///     ),
///     MacOsXSegment(
///       value: Layout.list,
///       semanticLabel: 'List',
///       child: MacOsXIcon(MacOsXIcons.listView),
///     ),
///   ],
///   selected: layout,
///   onChanged: (next) => setState(() => layout = next),
/// )
/// ```
///
/// {@category Controls}
class MacOsXSegmentedControl<T> extends StatelessWidget {
  /// A row of [segments].
  const MacOsXSegmentedControl({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
    this.semanticLabel,
    this.style,
  });

  /// The segments, in order.
  final List<MacOsXSegment<T>> segments;

  /// The chosen one; null for none.
  final T? selected;

  /// Called with the value of a pressed segment; null disables all.
  final ValueChanged<T>? onChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [MacOsXThemeData.segmentedStyle].
  ///
  /// Uses only `foregroundColor`, `padding`, `textStyle` and `mouseCursor`.
  final MacOsXStyle? style;

  // How dark the line between two segments is, from the top.
  static const List<int> _line = [
    ...[77, 38, 31, 43, 54, 73, 83, 83, 79, 70, 68],
    ...[60, 50, 48, 48, 33, 33, 33, 33, 33, 0],
  ];

  @override
  Widget build(BuildContext context) {
    final theme = MacOsXTheme.of(context);
    final layers = [style, theme.segmentedStyle];
    final touched = MacOsXTheme.isTouched(context);
    return RawSegmentedButton<MacOsXSegment<T>>(
      semanticLabel: semanticLabel,
      options: segments,
      selected: {
        for (final segment in segments)
          if (segment.value == selected) segment,
      },
      onSelectionChanged: onChanged == null
          ? null
          : (chosen) => onChanged!(chosen.single.value),
      isEnabled: (segment) => segment.enabled,
      labelOf: segments.every((segment) => segment.semanticLabel != null)
          ? (segment) => segment.semanticLabel!
          : null,
      minimumSize: touched ? const Size(40, 40) : Size.zero,
      mouseCursor: macOsXCursor(layers),
      itemBuilder: (context, segment, states) {
        final look = RawStyleOf(layers, states);
        final text = theme.textTheme.body.merge(look.textStyle);
        final scale = macOsXScaleOf(context, text);
        final chosen = states.contains(WidgetState.selected);
        final disabled = states.contains(WidgetState.disabled);
        final first = segment == segments.first,
            last = segment == segments.last;
        final opacity = disabled ? .5 : 1.0;
        return MacOsXPaint(
          minSize: Size(
            touched ? 40 : (first || last ? 23 : 24) * scale,
            21 * scale,
          ),
          painter: (canvas) {
            final width = canvas.size.width, height = canvas.size.height;
            // All of them are one gel, and each draws its part of it.
            final before = first ? 0.0 : 40 * scale;
            final after = last ? 0.0 : 40 * scale;
            final gel = states.contains(WidgetState.pressed)
                ? MacOsXGels.segmentPressed
                : chosen
                ? MacOsXGels.segmentChosen
                : MacOsXGels.segments;
            canvas.gel(
              -before,
              0,
              before + width + after,
              height,
              MacOsXGelLook(
                gel,
                scale: scale,
                opacity: opacity,
                from: first ? 0 : before,
                to: last ? double.infinity : before + width,
              ),
            );
            if (!first) {
              canvas.rows(0, 0, 1, [
                for (final dark in _line) Color.fromARGB(dark, 0, 0, 0),
              ], height: scale);
            }
            if (states.contains(WidgetState.focused)) {
              canvas.ring(
                0,
                0,
                width,
                height,
                MacOsXRing(theme.colors.focus, radius: 4, scale: scale),
              );
            }
          },
          child: Padding(
            padding:
                look.padding(Directionality.of(context)) ??
                EdgeInsets.symmetric(
                  horizontal: segment.child is Text ? 10 * scale : 0,
                ),
            child: MacOsXMiddle(
              child: macOsXLabel(
                segment.child is Text || scale == 1
                    ? segment.child
                    : SizedBox.square(
                        dimension: 16 * scale,
                        child: FittedBox(child: segment.child),
                      ),
                style: text,
                color: macOsXInk(
                  look.foregroundColor ?? theme.colors.text,
                  disabled: disabled,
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
      ..add(IntProperty('segments', segments.length))
      ..add(DiagnosticsProperty<T>('selected', selected))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}
