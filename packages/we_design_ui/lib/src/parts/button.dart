import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'foot.dart';
import 'ring.dart';

/// The size of a [WeButton].
///
/// {@category Actions}
enum WeButtonSize {
  /// 48 tall, for the button of a page or a sheet. On a computer 40.
  large,

  /// 40 tall. On a computer 36.
  medium,

  /// 32 tall, for a button in a row or a card. On a computer 28.
  small,

  /// 28 tall, for a button beside small text. On a computer 24.
  mini;

  double _height(WePart part) => switch (this) {
    large => part.height,
    medium => part.isDesktop ? 36 : 40,
    small => part.smallHeight,
    mini => part.isDesktop ? 24 : 28,
  };

  double get _side => index < 2 ? 24 : 12;

  double _room(WePart part) => switch (this) {
    large => part.isDesktop ? 10 : 12,
    medium => part.isDesktop ? 8 : 10,
    small => part.smallRoom,
    mini => part.isDesktop ? 3 : 4,
  };
}

enum _Kind { plain, primary, text }

/// A button with a label. It is grey; use [WeButton.primary] for the main
/// button, and [WeButton.text] for one without a background.
///
/// A large or medium one isn't as wide as the page, unless you set [expand].
///
/// In a [WeDialog] it is a cell at the bottom, whatever its [size].
///
/// ```dart
/// WeButton.primary(
///   onPressed: save,
///   child: const Text('Save'),
/// )
/// ```
///
/// {@category Actions}
class WeButton extends StatelessWidget {
  /// A grey button.
  const WeButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.loading = false,
    this.size = WeButtonSize.large,
    this.expand = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
  }) : _kind = _Kind.plain;

  /// A green button, for the main button of a page.
  const WeButton.primary({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.loading = false,
    this.size = WeButtonSize.large,
    this.expand = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
  }) : _kind = _Kind.primary;

  /// A button without a background, in the colour of a link.
  const WeButton.text({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.loading = false,
    this.size = WeButtonSize.large,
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

  /// The text.
  final Widget child;

  /// An icon before the label.
  final Widget? icon;

  /// Whether it deletes something. It is then red.
  final bool isDestructiveAction;

  /// Whether it is busy: it shows a spinner, and a press does nothing.
  final bool loading;

  /// The size.
  final WeButtonSize size;

  /// Whether it takes all the width there is. Without it, a large or medium one
  /// is at most 280 wide.
  final bool expand;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The name for a screen reader; the label when null.
  final String? semanticLabel;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [WeThemeData.buttonStyle].
  ///
  /// [WeButton.text] takes `side` and `shadows` only from here, not from the
  /// theme.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final base = WeTheme.of(context).buttonStyle;
    final layers = [style, _kind == _Kind.text ? weBoxlessStyle(base) : base];
    final press = onPressed;
    final button = RawButton(
      onPressed: press == null ? null : (loading ? () {} : press),
      onLongPress: loading ? null : onLongPress,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      semanticValue: loading
          ? RawWidgetsLocalizations.of(context).loadingLabel
          : null,
      statesController: statesController,
      mouseCursor: WePart.cursor(layers, enabled: press != null),
      builder: (context, states, _) =>
          WePressable(child: _face(context, WePart(context, layers, states))),
    );
    // At the foot of a dialog it fills its cell.
    if (WeFootScope.maybeOf(context)?.cells ?? false) return button;
    // In a column that stretches it keeps its own width, in the middle.
    return expand
        ? button
        : Align(widthFactor: 1, heightFactor: 1, child: button);
  }

  Widget _face(BuildContext context, WePart part) {
    final foot = WeFootScope.maybeOf(context);
    if (foot?.cells ?? false) return _cell(part);
    final c = part.colors;
    final primary = _kind == _Kind.primary;
    final off = part.isDisabled;
    final ink = part.ink(switch (_kind) {
      _Kind.primary => c.onAccent,
      _ when isDestructiveAction => c.danger,
      _Kind.plain => c.ink,
      _Kind.text => c.link,
    });
    final large = size.index < 2;
    final least = part.look.minimumSize;
    final type = part.type;
    final own = size == WeButtonSize.large ? type.label : type.smallLabel;
    final ring = WeRing(
      size: large ? 20 : 16,
      color: primary ? ink : c.inkMuted,
    );
    Widget words = child;
    if (loading && icon == null && !large) {
      // The words keep their room, so that a small button keeps its width.
      words = Stack(
        alignment: Alignment.center,
        children: [
          Opacity(opacity: 0, alwaysIncludeSemantics: true, child: child),
          ring,
        ],
      );
    } else if (loading || icon != null) {
      words = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (loading) ring else icon!,
          SizedBox(width: large && !loading ? 8 : 4),
          Flexible(child: child),
        ],
      );
    }
    final width =
        least?.width ??
        (large && _kind != _Kind.text
            // Beside another at the foot of a sheet it is narrower.
            ? (foot == null ? 184.0 : 136.0)
            : size._height(part));
    final mask = loading
        ? null
        : _kind == _Kind.text
        ? part.veil
        : part.mask;
    return part.surface(
      WeFace(
        fill: switch (_kind) {
          _Kind.text => const Color(0x00000000),
          _ when off => c.fill,
          _Kind.primary => isDestructiveAction ? c.danger : c.accent,
          _Kind.plain => c.fill,
        },
        veil: mask,
        radius: switch (size) {
          WeButtonSize.small => part.corners.small,
          WeButtonSize.mini => part.corners.tag,
          _ => part.corners.control,
        },
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: width,
          maxWidth: expand || !large ? double.infinity : math.max(280, width),
          minHeight: least?.height ?? size._height(part),
        ),
        child: Padding(
          padding: part.padding(
            EdgeInsets.symmetric(
              horizontal: size._side,
              vertical: size._room(part),
            ),
          ),
          child: Center(
            widthFactor: expand ? null : 1,
            heightFactor: 1,
            // In a place lower than the button, a bar, the room round the words
            // gives way and not the words.
            child: OverflowBox(
              maxHeight: double.infinity,
              fit: OverflowBoxFit.deferToChild,
              child: weWords(
                words,
                style: part.text(own, ink),
                icon: part.iconInk(ink),
                iconSize: part.look.iconSize ?? (large ? 20 : 16),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Words in a cell at the foot of a dialog.
  Widget _cell(WePart part) {
    final c = part.colors;
    final ink =
        part.look.foregroundColor ??
        (part.isDisabled
            ? c.inkFaint
            : isDestructiveAction
            ? c.danger
            : _kind == _Kind.primary
            ? c.link
            : c.inkHalf);
    return part.surface(
      WeFace(veil: loading ? null : part.veil, radius: 0, focusGap: -4),
      rim: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight:
              part.look.minimumSize?.height ?? (part.isDesktop ? 52 : 64),
        ),
        child: Padding(
          padding: part.padding(
            const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
          ),
          child: Center(
            heightFactor: 1,
            child: weWords(
              loading || icon != null
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 8,
                      children: [
                        if (loading)
                          WeRing(size: 20, color: c.inkMuted)
                        else
                          icon!,
                        Flexible(child: child),
                      ],
                    )
                  : child,
              style: part.text(part.type.label, ink),
              icon: part.iconInk(ink),
              iconSize: part.look.iconSize ?? 20,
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
      ..add(EnumProperty<WeButtonSize>('size', size))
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
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

enum _IconKind { plain, filled, primary }

/// A button that is only an icon.
///
/// With [isSelected] it is a button that is on or off.
///
/// ```dart
/// WeIconButton(
///   icon: const WeIcon(WeIcons.more),
///   semanticLabel: 'More',
///   onPressed: showActions,
/// )
/// ```
///
/// {@category Actions}
class WeIconButton extends StatelessWidget {
  /// A button without a background.
  const WeIconButton({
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
  }) : _kind = _IconKind.plain;

  /// A button with a grey background.
  const WeIconButton.filled({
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
  }) : _kind = _IconKind.filled;

  /// A green button, for the main button of a page.
  const WeIconButton.primary({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.loading = false,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  }) : _kind = _IconKind.primary,
       isSelected = null;

  final _IconKind _kind;

  /// The icon.
  final Widget icon;

  /// The name for a screen reader.
  final String semanticLabel;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// Whether it is on, for a button that is on or off; null for another one.
  final bool? isSelected;

  /// Whether it is busy: it shows a spinner, and a press does nothing.
  final bool loading;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [WeThemeData.iconButtonStyle].
  ///
  /// Doesn't use `textStyle` and `padding`, and [WeIconButton.new] takes `side`
  /// and `shadows` only from here, not from the theme.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final base = WeTheme.of(context).iconButtonStyle;
    final layers = [
      style,
      _kind == _IconKind.plain ? weBoxlessStyle(base) : base,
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
      mouseCursor: WePart.cursor(layers, enabled: press != null),
      builder: (context, states, _) =>
          WePressable(child: _square(WePart(context, layers, states))),
    );
  }

  Widget _square(WePart part) {
    final c = part.colors;
    final plain = _kind == _IconKind.plain;
    final primary = _kind == _IconKind.primary;
    var ink = part.iconInk(
      primary
          ? c.onAccent
          : isSelected ?? false
          ? c.accent
          : c.ink,
    );
    if (plain && part.isPressed && !part.isDisabled) {
      ink = ink.withValues(alpha: ink.a / 2);
    }
    final size = part.look.minimumSize ?? Size.square(part.isDesktop ? 32 : 40);
    final glyph = part.look.iconSize ?? part.iconSize;
    return part.surface(
      WeFace(
        fill: plain
            ? const Color(0x00000000)
            : primary && !part.isDisabled
            ? c.accent
            : c.fill,
        veil: primary
            ? part.mask
            : plain && part.isPressed
            ? null
            : part.veil,
        radius: part.corners.control,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: size.width,
          minHeight: size.height,
        ),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: loading
              ? WeRing(size: 20, color: primary ? ink : c.inkMuted)
              : IconTheme.merge(
                  data: IconThemeData(color: ink, size: glyph),
                  // A letter for an icon is in its colour too.
                  child: DefaultTextStyle.merge(
                    style: TextStyle(color: ink),
                    child: icon,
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
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<bool>('isSelected', isSelected, defaultValue: null),
      )
      ..add(FlagProperty('loading', value: loading, ifTrue: 'loading'))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}
