import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

enum _Kind { neutral, primary, text }

/// The size of a [HyperButton].
///
/// {@category Actions}
enum HyperButtonSize {
  /// 50 high, for the buttons at the bottom of a page, a form or a dialog.
  large(50, 20, 58, 16, 20),

  /// 36 high, for a button at the top of a page.
  medium(36, 19, 82, 18, 20),

  /// 32 high, for a button in a row.
  small(32, 14, 0, 16, 18);

  const HyperButtonSize(
    this.height,
    this._room,
    this._least,
    this._radius,
    this._icon,
  );

  /// Its height in the standard density.
  final double height;

  final double _room, _least, _radius, _icon;
}

/// A button. Use [HyperButton.primary] once on a page, for its main action, and
/// [HyperButton.text] for a quieter one. While it is [loading] it can't be
/// pressed.
///
/// ```dart
/// HyperButton.primary(
///   icon: const HyperIcon(HyperIcons.add),
///   onPressed: addTask,
///   child: const Text('New task'),
/// )
/// ```
///
/// {@category Actions}
class HyperButton extends StatelessWidget {
  /// A grey button.
  const HyperButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.loading = false,
    this.size = HyperButtonSize.large,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
  }) : _kind = _Kind.neutral;

  /// The main button of a page, in the accent colour.
  const HyperButton.primary({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.loading = false,
    this.size = HyperButtonSize.large,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
  }) : _kind = _Kind.primary;

  /// A button without a background until it is used.
  const HyperButton.text({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.loading = false,
    this.size = HyperButtonSize.large,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
  }) : _kind = _Kind.text;

  final _Kind _kind;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// Called on a long press.
  final VoidCallback? onLongPress;

  /// The label.
  final Widget child;

  /// The icon before the label.
  final Widget? icon;

  /// Whether it deletes something: the label or, on a main button, the
  /// background is red.
  final bool isDestructiveAction;

  /// Whether the action is still running; presses are then ignored. The button
  /// keeps its width and the focus.
  final bool loading;

  /// Its size.
  final HyperButtonSize size;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The name for a screen reader; null reads the label.
  final String? semanticLabel;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its style, over [HyperThemeData.buttonStyle]: the background, the outline,
  /// the text, the icon, the corners, the space inside, the smallest size and
  /// the mouse cursor.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HyperTheme.of(context);
    final layers = [
      style,
      _kind == _Kind.text
          ? hyperBoxlessStyle(theme.buttonStyle)
          : theme.buttonStyle,
    ];
    final press = onPressed;
    return RawButton(
      onPressed: press == null ? null : (loading ? () {} : press),
      onLongPress: loading ? null : onLongPress,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      semanticValue: loading
          ? RawWidgetsLocalizations.of(context).loadingLabel
          : null,
      statesController: statesController,
      mouseCursor: HyperPart.cursor(layers, enabled: press != null),
      builder: (context, states, _) {
        final part = HyperPart(context, layers, states);
        final c = part.colors;
        final red = isDestructiveAction && _kind != _Kind.primary;
        final Color ink;
        switch (_kind) {
          case _Kind.primary:
            ink = part.isDisabled
                ? part.onAccent.withValues(alpha: c.isDark ? 0.35 : 0.85)
                : part.look.foregroundColor ?? part.onAccent;
          case _Kind.neutral:
            ink = part.ink(red ? c.danger : c.buttonInk);
          case _Kind.text:
            ink = part.ink(red ? c.danger : part.accent);
        }
        final least = part.look.minimumSize;
        final height = part.height(size.height);
        final type = size == HyperButtonSize.small
            ? theme.textTheme.control
            : theme.textTheme.label;
        final glyph = loading && icon != null
            ? HyperTurning(color: ink, size: size._icon)
            : icon;
        Widget words = glyph == null
            ? child
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  glyph,
                  const SizedBox(width: 8),
                  Flexible(child: child),
                ],
              );
        if (loading && icon == null) {
          // The words keep their room, so the button keeps its width.
          words = Stack(
            alignment: Alignment.center,
            children: [
              Opacity(opacity: 0, alwaysIncludeSemantics: true, child: words),
              HyperTurning(color: ink, size: size._icon),
            ],
          );
        }
        return HyperPressable(
          child: part.surface(
            HyperToolbarScope.faceOf(context, _face(part)),
            wash: _kind == _Kind.primary ? const Color(0xFF000000) : null,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth:
                    least?.width ?? (_kind == _Kind.text ? 0 : size._least),
                minHeight: least?.height ?? height,
              ),
              child: Padding(
                padding: part.padding(
                  EdgeInsets.symmetric(
                    horizontal: _kind == _Kind.text
                        ? size._room * 0.6
                        : size._room,
                    vertical: 5,
                  ),
                ),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: hyperWords(
                    words,
                    style: part.text(type, ink).copyWith(color: ink),
                    icon: part.look.iconColor ?? ink,
                    iconSize: part.look.iconSize ?? size._icon,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  HyperFace _face(HyperPart part) {
    final c = part.colors;
    final radius = size._radius;
    final smooth = size == HyperButtonSize.large ? HyperFace.soft : 0.0;
    switch (_kind) {
      case _Kind.primary:
        return hyperAccentFace(
          part,
          radius: radius,
          smooth: smooth,
          color: isDestructiveAction ? c.danger : null,
        );
      case _Kind.neutral:
        return HyperFace(
          fill: part.ground.buttonColor(c),
          radius: radius,
          smooth: smooth,
        );
      case _Kind.text:
        return HyperFace(
          fill: c.card.withValues(alpha: 0),
          radius: radius,
          smooth: smooth,
        );
    }
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<_Kind>('kind', _kind))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(FlagProperty('loading', value: loading, ifTrue: 'loading'))
      ..add(EnumProperty<HyperButtonSize>('size', size))
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      )
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

/// The surface of what is on or of a main button: in the accent colour, or in
/// [color].
HyperFace hyperAccentFace(
  HyperPart part, {
  required double radius,
  double smooth = 0,
  Color? color,
}) {
  final fill = color ?? part.accent;
  return HyperFace(
    fill: part.isDisabled ? part.colors.fade(fill) : fill,
    radius: radius,
    smooth: smooth,
  );
}

/// A round button with an icon. With [isSelected] it can be on or off. Use
/// [HyperIconButton.primary] for a main action, such as sending, and
/// [HyperIconButton.plain] in a bar or a row.
///
/// ```dart
/// HyperIconButton(
///   icon: const HyperIcon(HyperIcons.edit),
///   semanticLabel: 'Edit',
///   onPressed: edit,
/// )
/// ```
///
/// {@category Actions}
class HyperIconButton extends StatelessWidget {
  /// A round grey button.
  const HyperIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.isSelected,
    this.loading = false,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  }) : _kind = _Kind.neutral;

  /// A main button, in the accent colour.
  const HyperIconButton.primary({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.loading = false,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  }) : _kind = _Kind.primary,
       isSelected = null;

  /// A button without a background until it is used.
  const HyperIconButton.plain({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.isSelected,
    this.loading = false,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  }) : _kind = _Kind.text;

  final _Kind _kind;

  /// The icon.
  final Widget icon;

  /// The name for a screen reader.
  final String semanticLabel;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// Whether it is on; null for a button that is never on or off.
  final bool? isSelected;

  /// Whether the action is still running; presses are then ignored.
  final bool loading;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its style, over [HyperThemeData.iconButtonStyle]: the background, the
  /// outline, the icon and its size, the corners, the smallest size and the
  /// mouse cursor.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HyperTheme.of(context);
    final layers = [
      style,
      _kind == _Kind.text
          ? hyperBoxlessStyle(theme.iconButtonStyle)
          : theme.iconButtonStyle,
    ];
    final press = onPressed;
    final on = isSelected ?? false;
    return RawButton(
      onPressed: press == null ? null : (loading ? () {} : press),
      selected: on,
      semanticSelected: isSelected,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      semanticValue: loading
          ? RawWidgetsLocalizations.of(context).loadingLabel
          : null,
      statesController: statesController,
      mouseCursor: HyperPart.cursor(layers, enabled: press != null),
      builder: (context, states, _) {
        final part = HyperPart(context, layers, states);
        final c = part.colors;
        final bar = HyperBarScope.maybeOf(context);
        final HyperFace face;
        final Color ink;
        if (_kind == _Kind.primary || on) {
          face = hyperAccentFace(part, radius: 100);
          ink = part.isDisabled
              ? part.onAccent.withValues(alpha: c.isDark ? 0.35 : 0.85)
              : part.look.iconColor ??
                    part.look.foregroundColor ??
                    part.onAccent;
        } else if (_kind == _Kind.neutral) {
          face = HyperFace(fill: part.ground.buttonColor(c), radius: 100);
          ink = part.iconInk(c.ink);
        } else {
          // In the bar of a page that has scrolled it is a disc of glass.
          face = bar == null
              ? HyperFace(fill: c.raised.withValues(alpha: 0), radius: 100)
              : HyperFace(
                  fill: c.raised,
                  edge: part.flatEdge,
                  edgeWidth: part.flatEdge == null ? 0 : 1,
                  material: HyperMaterial.glass,
                  radius: 100,
                  opacity: bar ? 1 : 0,
                  lift: HyperLift.low,
                );
          ink = part.iconInk(c.ink);
        }
        final size =
            part.look.minimumSize ??
            Size.square(_kind == _Kind.neutral ? part.height(40) : 44);
        return HyperPressable(
          child: part.surface(
            HyperToolbarScope.faceOf(context, face),
            wash: _kind == _Kind.primary || on ? const Color(0xFF000000) : null,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: size.width,
                minHeight: size.height,
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: loading
                    ? HyperTurning(color: ink)
                    : IconTheme.merge(
                        data: IconThemeData(
                          color: ink,
                          size: part.look.iconSize ?? 24,
                        ),
                        // A letter for an icon is in its colour too.
                        child: DefaultTextStyle.merge(
                          style: TextStyle(color: ink),
                          child: icon,
                        ),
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
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<bool>('isSelected', isSelected, defaultValue: null),
      )
      ..add(FlagProperty('loading', value: loading, ifTrue: 'loading'))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

/// Tells the buttons in a bar whether the page has scrolled below it.
class HyperBarScope extends InheritedWidget {
  /// Tells [child].
  const HyperBarScope({super.key, required this.isOver, required super.child});

  /// Whether the page has scrolled below it.
  final bool isOver;

  /// The same for the bar around [context]; null outside of a bar.
  static bool? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HyperBarScope>()?.isOver;

  @override
  bool updateShouldNotify(HyperBarScope old) => isOver != old.isOver;
}

/// A ring that turns, for work that goes on in a button.
class HyperTurning extends StatelessWidget {
  /// A ring in [color], [size] wide.
  const HyperTurning({super.key, required this.color, this.size = 20});

  /// Its colour.
  final Color color;

  /// Its width.
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: RawLoopBuilder(
      time: const Duration(milliseconds: 800),
      across: size,
      running: RawMotionScope.of(context) == RawMotionMode.full,
      builder: (context, turn, _) =>
          CustomPaint(painter: _RingPainter(turn, color)),
    ),
  );
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.turn, this.color);

  final double turn;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.center(Offset.zero);
    final unit = size.width / 20;
    final ink = Paint()..color = color.withValues(alpha: color.a * 0.9);
    canvas
      ..drawCircle(
        middle,
        9 * unit,
        ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2 * unit,
      )
      ..drawCircle(
        middle + Offset.fromDirection((turn - 0.25) * 2 * math.pi, 6 * unit),
        2 * unit,
        ink..style = PaintingStyle.fill,
      );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.turn != turn || color != old.color;
}
