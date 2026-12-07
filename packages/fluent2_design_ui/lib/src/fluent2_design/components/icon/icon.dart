import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../parts/icon_fill.dart';
import '../../theme.dart';
import '../../styled.dart' show Fluent2PartContentStyle;

/// A Fluent glyph in a part's icon slot: [icon], the regular design, and
/// its filled twin ([filled], or Fluent's own twin of [icon]) where the
/// part asks for it. A part that fills its icon when hovered, pressed or
/// chosen says so through [Fluent2IconActive]; the theme's
/// [Fluent2ThemeData.iconFill] decides what that means (by default the
/// filled twin while active). Outside such a part it draws [icon].
///
/// Drawn in the [IconTheme]'s size and colour unless [size] or [color] is
/// given, so a part's slot sets them as it set its own icons. Any other
/// widget in an icon slot is drawn as given.
///
/// ```dart
/// Fluent2Button(
///   onPressed: save,
///   icon: const Fluent2Icon(Fluent2Icons.save),
///   child: const Text('Save'),
/// )
/// ```
class Fluent2Icon extends StatelessWidget {
  /// [icon], filling to [filled] (or Fluent's twin) where its part asks.
  const Fluent2Icon(
    this.icon, {
    this.filled,
    this.size,
    this.color,
    this.semanticLabel,
    super.key,
  });

  /// The regular design.
  final IconData icon;

  /// The filled design; Fluent's own twin of [icon] when null.
  final IconData? filled;

  /// The glyph's size; the [IconTheme]'s when null.
  final double? size;

  /// The glyph's colour; the [IconTheme]'s when null.
  final Color? color;

  /// What a screen reader says; nothing when null, as most icons in a
  /// labelled part.
  final String? semanticLabel;

  /// The design drawn for [active] under [fill].
  IconData designFor(bool active, Fluent2IconFill fill) {
    final twin = filled;
    if (twin == null) return fluent2FillWhen(icon, active, fill);
    return switch (fill) {
      Fluent2IconFill.never => icon,
      Fluent2IconFill.always => twin,
      Fluent2IconFill.interactive => active ? twin : icon,
    };
  }

  @override
  Widget build(BuildContext context) {
    final fill =
        Fluent2Theme.maybeOf(context)?.iconFill ?? Fluent2IconFill.interactive;
    return Icon(
      designFor(Fluent2IconActive.of(context), fill),
      size: size,
      color: color,
      semanticLabel: semanticLabel,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IconDataProperty('icon', icon))
      ..add(DiagnosticsProperty<IconData>('filled', filled, defaultValue: null))
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// Whether the part around a [Fluent2Icon] is active (hovered, pressed or
/// chosen), as the part says. A part of an app's own wraps its icon slot in
/// one to fill a [Fluent2Icon] as Fluent's parts do.
///
/// ```dart
/// Fluent2IconActive(active: selected, child: icon)
/// ```
class Fluent2IconActive extends InheritedWidget {
  /// [child] in a part that is [active] or not.
  const Fluent2IconActive({
    super.key,
    required this.active,
    required super.child,
  });

  /// Whether the part is hovered, pressed or chosen.
  final bool active;

  /// The nearest part's say, or false outside any part.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Fluent2IconActive>()?.active ??
      false;

  @override
  bool updateShouldNotify(Fluent2IconActive oldWidget) =>
      active != oldWidget.active;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(FlagProperty('active', value: active, ifTrue: 'active'));
  }
}

/// A part's icon slot: [icon] in [size] and [color] (an [IconTheme] over
/// it, so an app's own widget takes them as an `Icon` would), in a part
/// that is [active] or not ([Fluent2IconActive]).
Widget fluent2IconSlot(
  Widget icon, {
  double? size,
  Color? color,
  bool active = false,
}) => _IconSlot(icon: icon, size: size, color: color, active: active);

class _IconSlot extends StatelessWidget {
  const _IconSlot({
    required this.icon,
    this.size,
    this.color,
    required this.active,
  });

  final Widget icon;
  final double? size;
  final Color? color;
  final bool active;

  @override
  Widget build(BuildContext context) {
    // What the part's style asks of its icons over the part's own.
    final asked = Fluent2PartContentStyle.maybeOf(context);
    return IconTheme.merge(
      data: IconThemeData(
        size: asked?.iconSize ?? size,
        color: asked?.iconColor ?? color,
      ),
      child: Fluent2IconActive(active: active, child: icon),
    );
  }
}

/// Whether a part in [states] is active for its icon: hovered or pressed,
/// and not disabled (as [fluent2FillOn] reads them).
bool fluent2IconActiveOn(Set<WidgetState> states) =>
    !states.contains(WidgetState.disabled) &&
    (states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.pressed));
