import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'equal_row.dart';
import 'held_width.dart';

/// An option of a [WeSegmentedButton].
///
/// {@category Inputs}
@immutable
class WeSegment<T> {
  /// An option with [value] and [label].
  const WeSegment({
    required this.value,
    required this.label,
    this.icon,
    this.semanticLabel,
    this.enabled = true,
  });

  /// The value.
  final T value;

  /// The label.
  final String label;

  /// An icon before the label.
  final Widget? icon;

  /// What a screen reader reads instead of the text.
  final String? semanticLabel;

  /// Whether it can be selected.
  final bool enabled;
}

/// A few options beside each other, of which one is selected.
///
/// For more than one, use a [WeToggleGroup]; for many options, a [WeSelect].
///
/// ```dart
/// WeSegmentedButton<int>(
///   segments: const [
///     WeSegment(value: 1, label: 'Monday'),
///     WeSegment(value: 7, label: 'Sunday'),
///   ],
///   value: first,
///   semanticLabel: 'Week starts on',
///   onChanged: (value) => setState(() => first = value),
/// )
/// ```
///
/// {@category Inputs}
class WeSegmentedButton<T> extends StatelessWidget {
  /// A button with [segments].
  const WeSegmentedButton({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.expand = false,
    this.semanticLabel,
    this.style,
  });

  /// The options, in order.
  final List<WeSegment<T>> segments;

  /// The selected value; null for none.
  final T? value;

  /// Called with the new value; null disables it.
  final ValueChanged<T>? onChanged;

  /// Whether it fills the width. It is then higher too.
  final bool expand;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [WeThemeData.segmentedStyle]. It can differ for
  /// [WidgetState.selected].
  ///
  /// Uses all but `minimumSize`.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).segmentedStyle];
    final change = onChanged;
    final byValue = {for (final s in segments) s.value: s};
    final chosen = segments.indexWhere((s) => s.value == value);
    final off = change == null;
    return RawSegmentedButton<T>(
      options: [for (final s in segments) s.value],
      selected: {if (chosen >= 0) segments[chosen].value},
      onSelectionChanged: change == null
          ? null
          : (next) {
              if (next.isNotEmpty) change(next.first);
            },
      isEnabled: (v) => byValue[v]!.enabled,
      labelOf: (v) => byValue[v]!.semanticLabel ?? byValue[v]!.label,
      semanticLabel: semanticLabel,
      minimumSize: Size.zero,
      mouseCursor: WePart.cursor(layers, enabled: !off),
      layoutBuilder: (context, items) => weTray(
        context,
        WePart(context, layers, {if (off) WidgetState.disabled}),
        expanded: expand,
        children: items,
      ),
      itemBuilder: (context, v, states) {
        final segment = byValue[v]!;
        return weTrayPiece(
          WePart(context, layers, states),
          on: states.contains(WidgetState.selected),
          expanded: expand,
          label: segment.label,
          icon: segment.icon,
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(IntProperty('segments', segments.length))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

/// The box behind several options or buttons.
Widget weTray(
  BuildContext context,
  WePart part, {
  required List<Widget> children,
  required bool expanded,
  bool iconsOnly = false,
}) {
  final corners =
      part.look.borderRadius?.resolve(part.direction) ??
      BorderRadius.circular(
        expanded ? part.corners.control : part.corners.small,
      );
  final off = part.isDisabled;
  return Opacity(
    opacity: off ? weOffShare : 1,
    child: WeReach(
      child: WeSurface(
        face: part.rimmed(
          WeFace(
            fill: part.look.backgroundColor ?? part.colors.fill,
            corners: corners,
          ),
        ),
        child: RawClipRRect(
          borderRadius: corners,
          child: WeEqualRow(
            expand: expanded,
            line: part.look.sideColor ?? part.colors.line,
            least: RawTapTargets.of(context).sizeOn().height,
            wide: iconsOnly ? 44 : 72,
            children: children,
          ),
        ),
      ),
    ),
  );
}

/// An option or a button in that box, with [label], [icon] or both.
Widget weTrayPiece(
  WePart part, {
  required bool on,
  required bool expanded,
  required String label,
  required Widget? icon,
  bool iconOnly = false,
  bool acts = false,
}) {
  final c = part.colors;
  final alone = iconOnly && icon != null;
  final ink =
      part.look.foregroundColor ?? (part.isDisabled && !on ? c.inkOff : c.ink);
  final own = expanded ? part.type.heading : part.type.secondary;
  final words = WeHeldWidth(
    label: label,
    heavier: part.text(own.copyWith(fontWeight: FontWeight.w500), ink),
    child: Text(label, textAlign: TextAlign.center),
  );
  return WeSurface(
    face: WeFace(
      fill: on ? part.look.backgroundColor ?? c.line : const Color(0x00000000),
      // No tone under a pointer over a choice: such choices have none.
      veil: !on && (acts || part.isPressed) ? part.veil : null,
      radius: expanded ? part.corners.control : part.corners.small,
      corners: BorderRadius.zero,
      focus: part.isFocused,
      focusGap: -4,
    ),
    child: ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: !expanded
            ? part.smallHeight
            : part.isDesktop
            ? 36
            : 40,
        minWidth: 44,
      ),
      child: Padding(
        padding: alone
            ? EdgeInsets.zero
            : part.padding(
                EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: expanded ? 8 : part.smallRoom,
                ),
              ),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: weWords(
            icon == null
                ? words
                : alone
                ? icon
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      icon,
                      const SizedBox(width: 6),
                      Flexible(child: words),
                    ],
                  ),
            style: part.text(
              own.copyWith(fontWeight: on ? FontWeight.w500 : FontWeight.w400),
              ink,
            ),
            icon: part.iconInk(ink),
            iconSize: part.look.iconSize ?? 20,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    ),
  );
}
