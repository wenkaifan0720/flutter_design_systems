import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/metrics.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'glide_row.dart';

/// An option of an [AntSegmented], with a label, an icon or both.
///
/// {@category Inputs}
@immutable
class AntSegment<T> {
  /// An option with [label] that stands for [value].
  const AntSegment({
    required this.value,
    required this.label,
    this.icon,
    this.showLabel = true,
    this.enabled = true,
  });

  /// The value it stands for.
  final T value;

  /// The label. When only the [icon] is shown, it is the name for a screen
  /// reader.
  final String label;

  /// An icon before the label.
  final Widget? icon;

  /// Whether the label is shown beside the [icon].
  final bool showLabel;

  /// Whether it can be selected.
  final bool enabled;
}

/// A few options side by side, of which one is selected, such as a day, a week
/// or a month.
///
/// ```dart
/// AntSegmented<Span>(
///   segments: const [
///     AntSegment(value: Span.day, label: 'Day'),
///     AntSegment(value: Span.week, label: 'Week'),
///   ],
///   value: span,
///   onChanged: (next) => setState(() => span = next),
/// )
/// ```
///
/// {@category Inputs}
class AntSegmented<T> extends StatelessWidget {
  /// A control with [segments].
  const AntSegmented({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.size = AntSize.middle,
    this.block = false,
    this.semanticLabel,
    this.style,
  });

  /// The options, in order.
  final List<AntSegment<T>> segments;

  /// The selected value; null for none.
  final T value;

  /// Called with the new value; null disables it.
  final ValueChanged<T>? onChanged;

  /// The size on a desktop.
  final AntSize size;

  /// Whether they share the whole width.
  final bool block;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [AntThemeData.segmentedStyle]. For [WidgetState.selected],
  /// the background, the border, the corners and the shadows are those of the
  /// selected option, else of the whole control.
  ///
  /// Doesn't use `padding` and `minimumSize`.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AntTheme.of(context).segmentedStyle];
    final change = onChanged;
    final index = segments.indexWhere((segment) => segment.value == value);
    final part = AntPart(context, layers, const {}, size: size);
    final c = part.colors;
    final chosen = AntPart(context, layers, const {WidgetState.selected});
    final byValue = {for (final segment in segments) segment.value: segment};
    final radius = part.isMobile ? part.corners.xs : part.radius;
    // The pieces stand inside the line.
    final room = math.max(2.0, part.rimWidth ?? 0);
    return RawSegmentedButton<T>(
      options: [for (final segment in segments) segment.value],
      selected: {if (index >= 0) value},
      onSelectionChanged: change == null
          ? null
          : (next) {
              if (next.isNotEmpty) change(next.first);
            },
      isEnabled: (v) => byValue[v]!.enabled,
      labelOf: (v) => byValue[v]!.label,
      semanticLabel: semanticLabel,
      minimumSize: Size.zero,
      mouseCursor: AntPart.cursor(layers, enabled: change != null),
      itemBuilder: (context, v, states) => _Segment<T>(
        segment: byValue[v]!,
        states: states,
        layers: layers,
        size: size,
        room: room,
      ),
      layoutBuilder: (context, items) => AntSurface(
        face: part.rimmed(
          AntFace(
            fill:
                part.look.backgroundColor ??
                (part.isMobile ? c.fillTertiary : c.layout),
            line: part.look.sideColor,
            radius: radius,
            corners: part.look.borderRadius?.resolve(part.direction),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(room),
          child: AntGlideRow(
            index: index,
            expand: block,
            piece: AntSurface(
              face: chosen.rimmed(
                AntFace(
                  fill:
                      chosen.look.backgroundColor ??
                      (part.isMobile
                          ? c.container
                          : c.isDark
                          ? c.fillSecondary
                          : c.elevated),
                  line: chosen.look.sideColor,
                  radius: antThumbRadius(part),
                  corners: chosen.look.borderRadius?.resolve(part.direction),
                  shadows:
                      (part.isMobile ? AntElevation.thumb : AntElevation.low)
                          .shadows(isDark: c.isDark),
                ),
              ),
            ),
            children: items,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('segments', segments.length))
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(EnumProperty<AntSize>('size', size))
      ..add(FlagProperty('block', value: block, ifTrue: 'block'))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

/// The radius of the selected option.
double antThumbRadius(AntPart part) => part.isMobile
    ? part.corners.xs
    : switch (part.size) {
        AntSize.small => part.corners.xs,
        AntSize.middle => part.corners.sm,
        AntSize.large => part.corners.base,
      };

class _Segment<T> extends StatelessWidget {
  const _Segment({
    required this.segment,
    required this.states,
    required this.layers,
    required this.size,
    required this.room,
  });

  final AntSegment<T> segment;
  final Set<WidgetState> states;
  final List<AntStyle?> layers;
  final AntSize size;
  final double room;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, [antInnerStyle(layers)], states, size: size);
    final c = part.colors;
    final phone = part.isMobile;
    final over = part.isHovered && !part.isSelected && !part.isDisabled;
    final held = part.isPressed && !part.isSelected && !part.isDisabled;
    final ink = part.ink(
      part.isDisabled
          ? (phone ? c.textTertiary : c.textQuaternary)
          : part.isSelected || over && !phone
          ? c.text
          : c.textSecondary,
    );
    final icon = segment.icon;
    final words = segment.showLabel || icon == null;
    return part.surface(
      AntFace(
        fill: phone
            ? c.fill.withValues(alpha: 0)
            : held
            ? c.fill
            : c.fillSecondary.withValues(alpha: over ? null : 0),
        radius: antThumbRadius(part),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: phone ? 32 - 2 * room : part.height - 2 * room,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: phone || part.size != AntSize.small ? 11 : 7,
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: AntWords(
              style: part.text(
                phone
                    ? part.type.small
                    : part.words.copyWith(
                        height: (part.height - 2 * room) / part.em,
                      ),
                ink,
              ),
              icon: part.iconInk(ink),
              iconSize: part.look.iconSize,
              textAlign: TextAlign.center,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: phone ? 6 : part.metrics.sm / 2,
                children: [
                  ?icon,
                  if (words)
                    Flexible(
                      child: ExcludeSemantics(child: Text(segment.label)),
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
