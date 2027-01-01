import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/ground.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'in_field.dart';
import 'screen.dart' show OneScreen;

enum _Kind { neutral, primary, text }

/// The size of a [OneButton].
///
/// {@category Actions}
enum OneButtonSize {
  /// 53 high, for a button at the bottom of a page, as in [OneFootButtons].
  large(53, 24, 160, 20, 17),

  /// 40 high, for a button on a page or a card.
  medium(40, 20, 92, 18, 15.2),

  /// 32 high, for a button in a row.
  small(32, 16, 0, 16, 14.6);

  const OneButtonSize(
    this.height,
    this._room,
    this._least,
    this._icon,
    this._words,
  );

  /// Its height in the standard density.
  final double height;

  final double _room, _least, _icon, _words;
}

/// The text size of a button of [size].
double oneButtonWords(OneButtonSize size) => size._words;

/// A button. Use [OneButton.primary] once on a page, for its main action, and
/// [OneButton.text] for a quieter one. While it is [loading] it can't be
/// pressed.
///
/// At the bottom of a dialog all buttons are only their labels.
///
/// ```dart
/// OneButton.primary(
///   icon: const OneIcon(OneIcons.add),
///   onPressed: addTask,
///   child: const Text('New task'),
/// )
/// ```
///
/// {@category Actions}
class OneButton extends StatelessWidget {
  /// A grey button.
  const OneButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.loading = false,
    this.size = OneButtonSize.medium,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
  }) : _kind = _Kind.neutral;

  /// The main button of a page, in the accent colour.
  const OneButton.primary({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.loading = false,
    this.size = OneButtonSize.medium,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
  }) : _kind = _Kind.primary;

  /// A button without a background until it is used.
  const OneButton.text({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.loading = false,
    this.size = OneButtonSize.medium,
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
  final OneButtonSize size;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The name for a screen reader; null reads the label.
  final String? semanticLabel;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its style, over [OneThemeData.buttonStyle]: the background, the outline,
  /// the text, the icon, the corners, the space inside, the smallest size and
  /// the mouse cursor.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = OneTheme.of(context);
    // At a dialog's foot every button is one of words alone.
    final isBoxless =
        _kind == _Kind.text || OneFootScope.maybeOf(context) != null;
    final layers = [
      style,
      isBoxless ? oneBoxlessStyle(theme.buttonStyle) : theme.buttonStyle,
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
      mouseCursor: OnePart.cursor(layers, enabled: press != null),
      builder: (context, states, _) {
        final part = OnePart(context, layers, states);
        final c = part.colors;
        // Over the foot of a page it is large, and on a soft colour, where it is
        // white, a little less so.
        final foots = OneAtFoot.of(context);
        final white = foots && OneGround.of(context) == OneGroundKind.glow;
        final size = !foots
            ? this.size
            : white
            ? OneButtonSize.medium
            : OneButtonSize.large;
        final scope = OneFootScope.maybeOf(context);
        final foot = scope != null;
        final floats = scope?.floats ?? false;
        final kind = foot ? _Kind.text : _kind;
        final red = isDestructiveAction && kind != _Kind.primary;
        final Color ink = switch (kind) {
          _Kind.primary =>
            part.isDisabled
                ? part.onAccent.withValues(alpha: c.isDark ? 0.4 : 0.85)
                : part.look.foregroundColor ?? part.onAccent,
          _Kind.neutral => part.ink(red ? c.danger : c.ink),
          _Kind.text => part.ink(red ? c.danger : c.ink),
        };
        final least = part.look.minimumSize;
        final height = OneInField.heightOf(
          context,
          part.height(
            floats
                ? 52
                : foot || white
                ? 44
                : size.height,
          ),
        );
        final type = theme.textTheme.label.copyWith(
          fontSize: floats
              ? 17.3
              : foot
              ? 17.5
              : size._words,
          height: foot ? 22 / 17.5 : null,
        );
        final room = floats
            ? 25.0
            : foot
            ? 12.0
            : size._room;
        final glyph = loading && icon != null
            ? OneTurning(color: ink, size: size._icon)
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
              OneTurning(color: ink, size: size._icon),
            ],
          );
        }
        return OnePressable(
          child: part.surface(
            _face(context, part, kind),
            sinks: true,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth:
                    least?.width ??
                    (floats
                        ? 97
                        : kind == _Kind.text
                        ? 0
                        : size._least),
                minHeight: least?.height ?? height,
              ),
              child: Padding(
                padding: part.padding(
                  EdgeInsets.symmetric(
                    horizontal: kind == _Kind.text && !foot ? room * 0.7 : room,
                    vertical: 5,
                  ),
                ),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: oneWords(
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

  OneFace _face(BuildContext context, OnePart part, _Kind kind) {
    final c = part.colors;
    // Over the foot of a page a button floats.
    final foot = OneAtFoot.of(context);
    final lift = OneAtFoot.isAloneAt(context) && !part.isDisabled
        ? OneLift.low
        : OneLift.none;
    if (kind == _Kind.primary) {
      return oneAccentFace(
        part,
        color: isDestructiveAction ? c.danger : null,
      ).copyWith(lift: lift);
    }
    if (kind == _Kind.text) {
      return OneFace(
        fill: part.ground.fillColor(c).withValues(alpha: 0),
        radius: 100,
      );
    }
    if (foot) {
      // On a page with a soft colour it is as white as the cards.
      final white = part.ground == OneGroundKind.glow;
      return OneFace(
        fill: white ? c.bar : c.fill,
        radius: 100,
        edge: white ? null : c.outline,
        edgeWidth: white ? 0 : 0.7,
        lift: white ? OneLift.none : lift,
      );
    }
    final fill = part.ground.fillColor(c);
    return OneFace(
      fill: part.isDisabled ? part.faded(fill) : fill,
      radius: 100,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<_Kind>('kind', _kind))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(FlagProperty('loading', value: loading, ifTrue: 'loading'))
      ..add(EnumProperty<OneButtonSize>('size', size))
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      )
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

/// One or two buttons above the bottom of a page, for [OneScreen.foot].
///
/// ```dart
/// OneScreen(
///   foot: OneFootButtons(
///     children: [
///       OneButton(onPressed: cancel, child: const Text('Cancel')),
///       OneButton.primary(onPressed: next, child: const Text('Next')),
///     ],
///   ),
///   slivers: form,
/// )
/// ```
///
/// {@category Actions}
class OneFootButtons extends StatelessWidget {
  /// [children] beside each other.
  const OneFootButtons({super.key, required this.children});

  /// The buttons, the main one last. They are [OneButtonSize.large] here.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final alone = children.length == 1;
    final white = OneGround.of(context) == OneGroundKind.glow;
    return OneAtFoot(
      isAlone: alone,
      child: Padding(
        // They stand a little higher than a bar or a field does.
        padding: EdgeInsets.fromLTRB(
          alone ? 0 : (white ? 14 : 9.5),
          0,
          alone ? 0 : (white ? 14 : 9.5),
          17,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: 201,
            maxWidth: alone ? double.infinity : 200.0 * children.length + 9,
          ),
          child: alone
              ? IntrinsicWidth(child: children.single)
              : Row(
                  spacing: white ? 8 : 9,
                  children: [
                    for (final child in children) Expanded(child: child),
                  ],
                ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('children', children.length));
  }
}

/// The surface of what is on or of a main button: in the accent colour, or in
/// [color].
OneFace oneAccentFace(
  OnePart part, {
  double radius = 100,
  double smooth = 0,
  Color? color,
}) {
  final fill = color ?? part.accent;
  return OneFace(
    fill: part.isDisabled ? part.colors.fade(fill) : fill,
    radius: radius,
    smooth: smooth,
  );
}

/// A round button with an icon. With [isSelected] it can be on or off. Use
/// [OneIconButton.primary] for a main action, such as sending, and
/// [OneIconButton.plain] in a bar or a row.
///
/// ```dart
/// OneIconButton(
///   icon: const OneIcon(OneIcons.edit),
///   semanticLabel: 'Edit',
///   onPressed: edit,
/// )
/// ```
///
/// {@category Actions}
class OneIconButton extends StatelessWidget {
  /// A round grey button.
  const OneIconButton({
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
  const OneIconButton.primary({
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
  const OneIconButton.plain({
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

  /// Its style, over [OneThemeData.iconButtonStyle]: the background, the
  /// outline, the icon and its size, the corners, the smallest size and the
  /// mouse cursor.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = OneTheme.of(context);
    final layers = [
      style,
      _kind == _Kind.text
          ? oneBoxlessStyle(theme.iconButtonStyle)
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
      mouseCursor: OnePart.cursor(layers, enabled: press != null),
      builder: (context, states, _) {
        final part = OnePart(context, layers, states);
        final c = part.colors;
        final bar = OneBarScope.maybeOf(context);
        final OneFace face;
        final Color ink;
        if (_kind == _Kind.primary || on) {
          face = oneAccentFace(part);
          ink = part.isDisabled
              ? part.onAccent.withValues(alpha: c.isDark ? 0.4 : 0.85)
              : part.look.iconColor ??
                    part.look.foregroundColor ??
                    part.onAccent;
        } else {
          final fill = part.ground.fillColor(c);
          face = OneFace(
            fill: _kind == _Kind.text
                ? fill.withValues(alpha: 0)
                : part.isDisabled
                ? part.faded(fill)
                : fill,
            radius: 100,
            lineGap: _kind == _Kind.text ? -1 : 2,
          );
          ink = part.iconInk(c.ink);
        }
        // The icon grows with the text, and the button keeps its room around it.
        final glyph = part.look.iconSize ?? 22;
        final larger = math.max(
          0.0,
          MediaQuery.textScalerOf(context)
                  .clamp(maxScaleFactor: bar == null ? double.infinity : 1.3)
                  .scale(glyph) -
              glyph,
        );
        final own = Size.square(
          OneInField.heightOf(context, part.height(40) + larger),
        );
        final size = part.look.minimumSize ?? own;
        final button = part.surface(
          face,
          sinks: true,
          foreground: ink,
          builder: (context, ink) => ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: size.width,
              minHeight: size.height,
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: loading
                  ? OneTurning(color: ink)
                  : IconTheme.merge(
                      data: IconThemeData(color: ink, size: glyph),
                      // A letter in place of an icon.
                      child: DefaultTextStyle.merge(
                        style: TextStyle(color: ink),
                        child: icon,
                      ),
                    ),
            ),
          ),
        );
        if (bar == null) return OnePressable(child: button);
        // In a bar the buttons of one face stand closer than they are wide.
        return SizedBox(
          width: bar.alone ? 48 : 36,
          height: 48,
          child: OverflowBox(
            minWidth: 0,
            minHeight: 0,
            maxWidth: 48,
            maxHeight: 48,
            // They keep apart from one another in large text.
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: button,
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
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

/// Tells the buttons in the bar of a page that they share a background.
class OneBarScope extends InheritedWidget {
  /// Tells [child].
  const OneBarScope({super.key, required this.alone, required super.child});

  /// Whether there is only one button on the background.
  final bool alone;

  /// The one around [context], or null.
  static OneBarScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OneBarScope>();

  @override
  bool updateShouldNotify(OneBarScope old) => alone != old.alone;
}

/// Tells the buttons at the bottom of a dialog or on a toolbar above the page
/// to be only their labels.
class OneFootScope extends InheritedWidget {
  /// Tells [child].
  const OneFootScope({super.key, this.floats = false, required super.child});

  /// Whether it is a toolbar above the page.
  final bool floats;

  /// The one around [context], or null.
  static OneFootScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OneFootScope>();

  @override
  bool updateShouldNotify(OneFootScope old) => floats != old.floats;
}

/// Dots that turn, for work that goes on in a button.
class OneTurning extends StatelessWidget {
  /// Dots in [color], on a circle that fits into [size].
  const OneTurning({super.key, required this.color, this.lead, this.size = 18});

  /// Their colour.
  final Color color;

  /// The colour of the first dot; null takes [color].
  final Color? lead;

  /// The width of the circle.
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: RawLoopBuilder(
      time: const Duration(milliseconds: 1060),
      running: RawMotionScope.of(context) == RawMotionMode.full,
      across: size,
      builder: (context, turn, _) =>
          CustomPaint(painter: _DotsPainter(turn, color, lead ?? color)),
    ),
  );
}

class _DotsPainter extends CustomPainter {
  const _DotsPainter(this.turn, this.color, this.lead);

  final double turn;
  final Color color, lead;

  static const Curve _way = Cubic(0.36, 0.05, 0.3, 1);

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.center(Offset.zero);
    final way = turn * 2 * math.pi;
    // Nearest to the middle while the first is at the left; out and back in,
    // each on the same curve.
    final half = _way.transform(turn * 2 % 1);
    final far = size.width * (0.17 + 0.228 * (turn < 0.5 ? half : 1 - half));
    for (var i = 3; i >= 0; i--) {
      final at = math.pi + way - i * math.pi / 2;
      canvas.drawCircle(
        middle + Offset(math.cos(at), math.sin(at)) * far,
        size.width * 0.101,
        Paint()..color = i == 0 ? lead : color,
      );
    }
  }

  @override
  bool shouldRepaint(_DotsPainter old) =>
      old.turn != turn || color != old.color || lead != old.lead;
}
