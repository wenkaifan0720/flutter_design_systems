import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../parts/icon_fill.dart';
import '../../parts/windows.dart';
import '../../theme.dart';
import '../../styled.dart' show Fluent2PartContentStyle;

/// A Fluent icon that can be drawn filled. In a component it is filled while
/// that is hovered, pressed or selected, and on Windows only while it is
/// selected; [Fluent2ThemeData.iconFill] changes this. Elsewhere it is drawn as
/// given.
///
/// ```dart
/// Fluent2Button(
///   onPressed: save,
///   icon: const Fluent2Icon(Fluent2Icons.save),
///   child: const Text('Save'),
/// )
/// ```
class Fluent2Icon extends StatelessWidget {
  /// The icon [icon].
  const Fluent2Icon(
    this.icon, {
    this.filled,
    this.size,
    this.color,
    this.semanticLabel,
    super.key,
  });

  /// The regular icon.
  final IconData icon;

  /// The filled icon; Fluent's own for [icon] when null.
  final IconData? filled;

  /// The size; the [IconTheme]'s when null.
  final double? size;

  /// The colour; the [IconTheme]'s when null.
  final Color? color;

  /// The name for a screen reader; when null it is left out, which is right
  /// beside a visible label.
  final String? semanticLabel;

  /// The icon to draw when [active], with the theme's [fill].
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

/// Tells the [Fluent2Icon]s below whether their component is hovered, pressed
/// or selected. Use it for a component of your own.
///
/// ```dart
/// Fluent2IconActive(active: selected, child: icon)
/// ```
class Fluent2IconActive extends InheritedWidget {
  /// [child] in a component that is [active] or not.
  const Fluent2IconActive({
    super.key,
    required this.active,
    required super.child,
  });

  /// Whether the component is hovered, pressed or selected.
  final bool active;

  /// The nearest value, or false when there is none.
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

/// Gives [icon] its [size] and [color], and tells it whether its component is
/// [active].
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

/// Whether an icon is active in [states]: hovered or pressed, and not disabled.
/// Never so with a [theme] for Windows, where icons keep their shape under the
/// pointer.
bool fluent2IconActiveOn(Set<WidgetState> states, [Fluent2ThemeData? theme]) =>
    !(theme != null && fluent2OnWindows(theme)) &&
    !states.contains(WidgetState.disabled) &&
    (states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.pressed));
