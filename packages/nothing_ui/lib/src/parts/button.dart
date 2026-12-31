import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'dots.dart';
import 'ground.dart';

enum _Kind { outlined, primary, accent, soft, text }

/// A button. Use [NothingButton.primary] once on a page, for its main action,
/// and [NothingButton.text] for a quieter one. [NothingButton.accent] is for
/// the one thing that matters most, such as starting a timer.
///
/// ```dart
/// NothingButton.primary(
///   icon: const NothingIcon(NothingIcons.add),
///   onPressed: addTask,
///   child: const Text('New task'),
/// )
/// ```
///
/// {@category Actions}
class NothingButton extends StatelessWidget {
  /// A button with an outline.
  const NothingButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.loading = false,
    this.expand = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
  }) : _kind = _Kind.outlined;

  /// The main button of a page, which is filled.
  const NothingButton.primary({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.loading = false,
    this.expand = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
  }) : _kind = _Kind.primary;

  /// A button in the accent colour, for the one thing that matters most.
  const NothingButton.accent({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.loading = false,
    this.expand = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
  }) : _kind = _Kind.accent;

  /// A grey button without an outline, for a dialog with buttons below each
  /// other.
  const NothingButton.soft({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.loading = false,
    this.expand = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
  }) : _kind = _Kind.soft;

  /// A button without a background until it is used.
  const NothingButton.text({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.loading = false,
    this.expand = false,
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

  /// Whether it is as wide as its space, and a little higher, as in a dialog
  /// with buttons below each other.
  final bool expand;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The name for a screen reader; null reads the label.
  final String? semanticLabel;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its style, over [NothingThemeData.buttonStyle]: the background, the
  /// outline, the text, the icon, the corners, the space inside, the smallest
  /// size and the mouse cursor.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final base = NothingTheme.of(context).buttonStyle;
    final layers = [
      style,
      _kind == _Kind.text ? nothingBoxlessStyle(base) : base,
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
      mouseCursor: NothingPart.cursor(layers, enabled: press != null),
      builder: (context, states, _) => NothingPressable(
        child: _pill(
          NothingPart(context, layers, states),
          onCard: NothingGround.isCard(context),
        ),
      ),
    );
  }

  Widget _pill(NothingPart part, {required bool onCard}) {
    final c = part.colors;
    final solid = _kind == _Kind.primary || _kind == _Kind.accent;
    final ink = part.ink(switch (_kind) {
      _Kind.primary => isDestructiveAction ? const Color(0xFFFFFFFF) : c.onMain,
      _Kind.accent => c.onAccent,
      // On a grey disc the red goes further still, or it can't be read.
      _Kind.soft when isDestructiveAction && c.isDark => Color.lerp(
        part.dangerText,
        c.ink,
        0.4,
      )!,
      _ => isDestructiveAction ? part.dangerText : c.ink,
    }, solid: solid);
    final height = expand ? part.wideHeight : part.height;
    final least = part.look.minimumSize;
    final style = part.text(
      expand
          ? part.type.label.copyWith(
              fontSize:
                  part.type.label.fontSize! + (part.isCompact ? 0.5 : 1.4),
            )
          : part.type.label,
      ink,
    );
    final size = part.look.iconSize ?? 20;
    final dots = SizedBox.square(
      dimension: size,
      child: Center(child: NothingDotsAtWork(color: ink)),
    );
    final glyph = loading && icon != null ? dots : icon;
    final words = loading && icon == null
        // The words keep their room, so that the button keeps its width.
        ? Stack(
            alignment: Alignment.center,
            children: [
              Opacity(opacity: 0, child: child),
              dots,
            ],
          )
        : child;
    return part.surface(
      NothingFace(
        fill: switch (_kind) {
          _Kind.primary => part.overSolid(
            isDestructiveAction ? part.danger : c.main,
          ),
          _Kind.accent =>
            part.isOver
                ? Color.lerp(c.accent, const Color(0xFFFFFFFF), 0.22)!
                : c.accent,
          _Kind.soft => part.over(c.isDark || onCard ? c.disc : c.card),
          _ => part.veil,
        },
        line: _kind == _Kind.outlined ? c.rim : null,
        radius: part.corners.control,
      ),
      shrink: expand ? 0.97 : 0.9,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: least?.width ?? height,
          minHeight: least?.height ?? height,
        ),
        child: Padding(
          padding: part.padding(
            EdgeInsetsDirectional.fromSTEB(glyph == null ? 17 : 13, 6, 17, 6),
          ),
          child: Center(
            widthFactor: expand ? null : 1,
            heightFactor: 1,
            child: nothingWords(
              glyph == null
                  ? words
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        glyph,
                        const SizedBox(width: 8),
                        Flexible(child: words),
                      ],
                    ),
              style: style,
              icon: part.iconInk(ink, solid: true),
              iconSize: size,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<_Kind>('kind', _kind))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(FlagProperty('loading', value: loading, ifTrue: 'loading'))
      ..add(FlagProperty('expand', value: expand, ifTrue: 'expand'))
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      )
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

/// A round button with an icon. With [isSelected] it can be on or off.
///
/// Use [NothingIconButton.primary] for a main action, such as sending,
/// [NothingIconButton.accent] for the one thing that matters most, and
/// [NothingIconButton.plain] in a bar or a row.
///
/// ```dart
/// NothingIconButton(
///   icon: const NothingIcon(NothingIcons.edit),
///   semanticLabel: 'Edit',
///   onPressed: edit,
/// )
/// ```
///
/// {@category Actions}
class NothingIconButton extends StatelessWidget {
  /// A round grey button.
  const NothingIconButton({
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
  }) : _kind = _Kind.outlined;

  /// A main button, which is filled.
  const NothingIconButton.primary({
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

  /// A button in the accent colour, for the one thing that matters most.
  const NothingIconButton.accent({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.loading = false,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  }) : _kind = _Kind.accent,
       isSelected = null;

  /// A button without a background until it is used.
  const NothingIconButton.plain({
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

  /// Its style, over [NothingThemeData.iconButtonStyle]: the background, the
  /// outline, the icon and its size, the corners, the smallest size and the
  /// mouse cursor.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final base = NothingTheme.of(context).iconButtonStyle;
    final layers = [
      style,
      _kind == _Kind.text ? nothingBoxlessStyle(base) : base,
    ];
    final press = onPressed;
    return RawButton(
      onPressed: press == null ? null : (loading ? () {} : press),
      selected: isSelected ?? false,
      semanticSelected: isSelected,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      semanticValue: loading
          ? RawWidgetsLocalizations.of(context).loadingLabel
          : null,
      statesController: statesController,
      mouseCursor: NothingPart.cursor(layers, enabled: press != null),
      builder: (context, states, _) => NothingPressable(
        child: _disc(
          NothingPart(context, layers, states),
          onCard: NothingGround.isCard(context),
        ),
      ),
    );
  }

  Widget _disc(NothingPart part, {required bool onCard}) {
    final c = part.colors;
    // On the page it is a small card, on a card a disc.
    final rest = onCard ? c.disc : c.card;
    final on = isSelected ?? false;
    final fill = switch (_kind) {
      _Kind.accent =>
        part.isOver
            ? Color.lerp(c.accent, const Color(0xFFFFFFFF), 0.22)!
            : c.accent,
      _ when on || _kind == _Kind.primary => part.overSolid(c.main),
      _Kind.text => part.veil,
      _ =>
        part.isPressed
            ? Color.lerp(rest, c.ink, 0.16)!
            : part.isHovered
            ? Color.lerp(rest, c.ink, 0.08)!
            : rest,
    };
    final size = part.look.minimumSize ?? Size.square(part.height);
    return part.surface(
      NothingFace(fill: fill, radius: part.corners.control),
      shrink: 0.9,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: size.width,
          minHeight: size.height,
        ),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: NothingTurn(
            part: part,
            on: on,
            builder: (context, part, on) {
              final solid =
                  on || _kind == _Kind.primary || _kind == _Kind.accent;
              final ink = part.iconInk(switch (_kind) {
                _Kind.accent => c.onAccent,
                _ => solid ? c.onMain : c.ink,
              }, solid: solid);
              return loading
                  ? NothingDotsAtWork(color: ink)
                  : IconTheme.merge(
                      data: IconThemeData(
                        color: ink,
                        size: part.look.iconSize ?? part.iconSize,
                      ),
                      // A letter in place of an icon.
                      child: DefaultTextStyle.merge(
                        style: TextStyle(color: ink),
                        child: icon,
                      ),
                    );
            },
          ),
        ),
      ),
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
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}
