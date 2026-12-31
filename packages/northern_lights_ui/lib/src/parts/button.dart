import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../light/lights.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'in_field.dart';

enum _Kind { neutral, primary, text }

/// The light of a main button.
const AuroraFlare auroraPrimaryFlare = AuroraFlare(
  width: 0.74,
  height: 19,
  followsPointer: true,
);

/// A button. Use [AuroraButton.primary] once on a page, for its main action,
/// and [AuroraButton.text] for a quieter one.
///
/// ```dart
/// AuroraButton.primary(
///   icon: const AuroraIcon(AuroraIcons.add),
///   onPressed: addTask,
///   child: const Text('New task'),
/// )
/// ```
///
/// {@category Actions}
class AuroraButton extends StatelessWidget {
  /// A grey button.
  const AuroraButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.loading = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
  }) : _kind = _Kind.neutral;

  /// The main button of a page, with light at its lower edge.
  const AuroraButton.primary({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.loading = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
  }) : _kind = _Kind.primary;

  /// A button without a background until it is used.
  const AuroraButton.text({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.loading = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
  }) : _kind = _Kind.text;

  final _Kind _kind;

  /// Whether it has a background, which is not so for [AuroraButton.text].
  @internal
  bool get isDrawnRound => _kind != _Kind.text;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// Called on a long press.
  final VoidCallback? onLongPress;

  /// The label.
  final Widget child;

  /// The icon before the label.
  final Widget? icon;

  /// Whether it deletes something: the label or, on a main button, the light is
  /// red.
  final bool isDestructiveAction;

  /// Whether the action is still running; presses are then ignored. The button
  /// keeps its width and the focus.
  final bool loading;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The name for a screen reader; null reads the label.
  final String? semanticLabel;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its style, over [AuroraThemeData.buttonStyle]: the light, the background,
  /// the text, the icon, the corners, the space inside, the smallest size and
  /// the mouse cursor.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = AuroraTheme.of(context);
    final base = theme.buttonStyle;
    final layers = [
      style,
      _kind == _Kind.text ? auroraBoxlessStyle(base) : base,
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
      mouseCursor: AuroraPart.cursor(layers, enabled: press != null),
      builder: (context, states, _) {
        final part = AuroraPart(context, layers, states);
        final c = part.colors;
        final solid =
            _kind == _Kind.primary && part.isPlain && !part.isDisabled;
        final ink = part.ink(
          solid
              ? c.onInk
              : isDestructiveAction && _kind != _Kind.primary
              ? part.danger
              : c.ink,
        );
        final least = part.look.minimumSize;
        final height = AuroraInField.heightOf(context, part.height);
        final glyph = icon;
        return AuroraPressable(
          child: part.surface(
            _face(part),
            busy: loading,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: least?.width ?? height,
                minHeight: least?.height ?? height,
              ),
              child: Padding(
                // In a field its text needs no space above it.
                padding: part.padding(
                  EdgeInsets.symmetric(
                    horizontal: 17,
                    vertical: AuroraInField.isRound(context) ? 0 : 9,
                  ),
                ),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: auroraWords(
                    glyph == null
                        ? child
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              glyph,
                              const SizedBox(width: 8),
                              Flexible(child: child),
                            ],
                          ),
                    style: part.text(theme.textTheme.label, ink),
                    icon: part.iconInk(ink),
                    iconSize: part.look.iconSize ?? 16,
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

  AuroraFace _face(AuroraPart part) {
    switch (_kind) {
      case _Kind.primary:
        return auroraPrimaryFace(
          part,
          auroraPrimaryFlare,
          lights: isDestructiveAction ? AuroraLights.danger : null,
          solid: isDestructiveAction ? part.danger : null,
        );
      case _Kind.neutral || _Kind.text:
        final bare = _kind == _Kind.text && !part.isOver && !part.isFocused;
        return AuroraFace(
          fill: auroraRaised(part),
          hairline: auroraRaisedEdge(part),
          radius: auroraRound,
          opacity: bare && !loading ? 0 : 1,
          lights: isDestructiveAction ? AuroraLights.danger : null,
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
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      )
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

/// The surface of a main button. Without light it is filled with [solid], or
/// with the text colour.
AuroraFace auroraPrimaryFace(
  AuroraPart part,
  AuroraFlare flare, {
  AuroraLights? lights,
  Color? solid,
}) {
  final c = part.colors;
  if (!part.isPlain) {
    return AuroraFace(
      fill: c.lit,
      hairline: 0.10,
      radius: auroraRound,
      flare: flare,
      lights: lights,
    );
  }
  if (part.isDisabled) return AuroraFace(fill: c.raised, radius: auroraRound);
  final toward = part.isPressed
      ? 0.24
      : part.isHovered
      ? 0.12
      : 0.0;
  return AuroraFace(
    fill: Color.lerp(solid ?? c.ink, c.ground, toward)!,
    hairline: 0,
    radius: auroraRound,
  );
}

/// How much the outline of a raised surface differs from it.
double auroraRaisedEdge(AuroraPart part) => part.colors.isDark ? 0.055 : 0.12;

/// The grey of a raised surface in the states of [part].
Color auroraRaised(AuroraPart part) {
  final c = part.colors;
  if (part.isPlain && part.isPressed && !part.isDisabled) return c.chosen;
  return part.isOver ? part.raisedOver : c.raised;
}

/// A round button with an icon. With [isSelected] it can be on or off.
///
/// Use [AuroraIconButton.primary] for a main action, such as sending, and
/// [AuroraIconButton.plain] in a bar or a row.
///
/// ```dart
/// AuroraIconButton(
///   icon: const AuroraIcon(AuroraIcons.edit),
///   semanticLabel: 'Edit',
///   onPressed: edit,
/// )
/// ```
///
/// {@category Actions}
class AuroraIconButton extends StatelessWidget {
  /// A round grey button.
  const AuroraIconButton({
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

  /// A main button, with light at its lower edge.
  const AuroraIconButton.primary({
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
  const AuroraIconButton.plain({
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

  /// Its style, over [AuroraThemeData.iconButtonStyle]: the light, the
  /// background, the icon and its size, the corners, the smallest size and the
  /// mouse cursor.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = AuroraTheme.of(context);
    final base = theme.iconButtonStyle;
    final layers = [
      style,
      _kind == _Kind.text ? auroraBoxlessStyle(base) : base,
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
      mouseCursor: AuroraPart.cursor(layers, enabled: press != null),
      builder: (context, states, _) {
        final part = AuroraPart(context, layers, states);
        final c = part.colors;
        final solid =
            _kind == _Kind.primary && part.isPlain && !part.isDisabled;
        final bare =
            _kind == _Kind.text &&
            !on &&
            !loading &&
            !part.isOver &&
            !part.isFocused;
        final AuroraFace face;
        if (_kind == _Kind.primary) {
          face = auroraPrimaryFace(
            part,
            auroraPrimaryFlare.copyWith(width: 0.9, height: 20),
          );
        } else if (on) {
          face = part.isPlain
              ? AuroraFace(
                  fill: part.isOver ? c.chosenOver : c.chosen,
                  hairline: 0.14,
                  radius: auroraRound,
                )
              : AuroraFace(
                  fill: part.isOver ? part.raisedOver : c.raised,
                  hairline: 0.10,
                  radius: auroraRound,
                  flare: const AuroraFlare(
                    strength: 0.8,
                    width: 0.9,
                    height: 17,
                  ),
                );
        } else {
          face = AuroraFace(
            fill: auroraRaised(part),
            hairline: auroraRaisedEdge(part),
            radius: auroraRound,
            opacity: bare ? 0 : 1,
          );
        }
        final ink = part.iconInk(
          solid
              ? c.onInk
              : _kind == _Kind.text && !on && !part.isOver
              ? c.inkMuted
              : c.ink,
        );
        final size =
            part.look.minimumSize ??
            Size.square(AuroraInField.heightOf(context, part.height));
        return AuroraPressable(
          child: part.surface(
            face,
            busy: loading,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: size.width,
                minHeight: size.height,
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: IconTheme.merge(
                  data: IconThemeData(
                    color: ink,
                    size: part.look.iconSize ?? 18,
                  ),
                  child: icon,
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

/// Whether [child] is a button with a border or a background: at the end of a
/// field it is then as far from the end as from the top. Not exported.
bool auroraHasFace(Widget? child) => switch (child) {
  AuroraButton(:final _kind) ||
  AuroraIconButton(:final _kind) => _kind != _Kind.text,
  _ => false,
};
