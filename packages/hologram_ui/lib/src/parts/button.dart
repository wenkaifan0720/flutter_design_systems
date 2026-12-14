import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/colors.dart';
import '../theme/theme.dart';
import 'common.dart';

enum _Kind { standard, primary, text }

/// A button: a lit edge over a faint plane, its words solid above the light.
///
/// [HologramButton.primary] is the screen's main action, the densest light
/// (by day a vivid body with dark words); [HologramButton.text] has no light
/// at rest, only on
/// hover, press and focus. A destructive action ([isDestructiveAction])
/// speaks in danger. A press sends one scan pulse up from the emitter; the
/// keyboard's focus burns the button's bottom edge into a bar.
///
/// ```dart
/// HologramButton.primary(onPressed: save, child: const Text('Save'))
/// ```
///
/// {@category Parts}
class HologramButton extends StatelessWidget {
  /// A standard button: a control's light.
  const HologramButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
  }) : _kind = _Kind.standard;

  /// The screen's main action.
  const HologramButton.primary({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
  }) : _kind = _Kind.primary;

  /// A quiet action: light only on hover, press and focus.
  const HologramButton.text({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
  }) : _kind = _Kind.text;

  final _Kind _kind;

  /// Called on a tap or Enter; null disables the button.
  final VoidCallback? onPressed;

  /// Called on a long press.
  final VoidCallback? onLongPress;

  /// The words.
  final Widget child;

  /// A glyph before the words.
  final Widget? icon;

  /// Whether the action destroys something: its light speaks in danger.
  final bool isDestructiveAction;

  /// This button's style over the theme's: `sideColor` (the light's
  /// colour), `foregroundColor` (the words), `iconColor`, `textStyle`,
  /// `padding`, `minimumSize`, `borderRadius`, `mouseCursor`.
  final RawStyle? style;

  /// The focus node.
  final FocusNode? focusNode;

  /// Whether it takes focus first.
  final bool autofocus;

  /// What a screen reader says in place of the words.
  final String? semanticLabel;

  /// Drives the button's states from outside.
  final WidgetStatesController? statesController;

  RawStyle? _themed(HologramThemeData theme) => switch (_kind) {
    _Kind.standard => theme.buttonStyle,
    _Kind.primary => theme.primaryButtonStyle,
    _Kind.text => theme.textButtonStyle,
  };

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final layers = [style, _themed(theme)];
    return RawButton(
      mouseCursor: hologramCursor(layers),
      onPressed: onPressed,
      onLongPress: onLongPress,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      statesController: statesController,
      builder: (context, states, _) {
        final look = RawStyleOf(layers, states);
        final c = theme.colors;
        final tone = isDestructiveAction ? HologramTone.danger : null;
        final primary = _kind == _Kind.primary;
        final rest = switch (_kind) {
          _Kind.primary => c.isNight ? c.ink : c.onSolid,
          _Kind.standard => c.ink,
          _Kind.text => isDestructiveAction ? c.danger : c.light,
        };
        final words =
            look.foregroundColor ??
            hologramWords(
              theme,
              states,
              primary && !c.isNight && states.contains(WidgetState.disabled)
                  ? c.inkFaint
                  : rest,
            );
        final dir = Directionality.of(context);
        final padding =
            look.padding(dir) ??
            // The vertical room lets a key grow with large text, so its
            // words never touch its edge.
            EdgeInsets.symmetric(
              horizontal: _kind == _Kind.text ? 12 : 18,
              vertical: 6,
            );
        final min = look.minimumSize;
        return RawTapTargetPadding(
          child: HologramSurface(
            kind: switch (_kind) {
              _Kind.standard => HologramSurfaceKind.control,
              _Kind.primary => HologramSurfaceKind.primary,
              _Kind.text => HologramSurfaceKind.quiet,
            },
            states: states,
            tone: tone,
            color: look.sideColor,
            radius: hologramRadiusOf(look, theme.controlRadius),
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: min?.width ?? 64),
              child: RawControlBox(
                minHeight: min?.height ?? theme.controlHeight,
                child: Padding(
                  padding: padding,
                  child: HologramLabel(
                    label: child,
                    icon: icon,
                    color: words,
                    iconColor: look.iconColor,
                    style: theme.textTheme.label.merge(look.textStyle),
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
      ..add(EnumProperty<_Kind>('kind', _kind))
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      )
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      );
  }
}

/// A button of one glyph: no light at rest, a round of light on hover,
/// press and focus; [selected] keeps it lit (a toggle).
///
/// ```dart
/// HologramIconButton(icon: const Icon(LucideIcons.search), semanticLabel: 'Search', onPressed: search)
/// ```
///
/// {@category Parts}
class HologramIconButton extends StatelessWidget {
  /// A button of [icon], named [semanticLabel] for a screen reader.
  const HologramIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.selected,
    this.outlined = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
  });

  /// The glyph.
  final Widget icon;

  /// What a screen reader says.
  final String semanticLabel;

  /// Called on a tap; null disables it.
  final VoidCallback? onPressed;

  /// Whether it is on, for a toggle; null when it is not one.
  final bool? selected;

  /// Whether it shows a control's edge at rest.
  final bool outlined;

  /// This button's style over the theme's.
  final RawStyle? style;

  /// The focus node.
  final FocusNode? focusNode;

  /// Whether it takes focus first.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final layers = [style, theme.iconButtonStyle];
    final on = selected;
    return RawButton(
      mouseCursor: hologramCursor(layers),
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      selected: on ?? false,
      semanticSelected: on,
      builder: (context, states, _) {
        final look = RawStyleOf(layers, states);
        final c = theme.colors;
        final glyph =
            look.iconColor ??
            look.foregroundColor ??
            hologramWords(theme, states, (on ?? false) ? c.ink : c.inkMuted);
        final size = look.iconSize ?? hologramGlyphSize(context, 20);
        // The key grows with its glyph at large text.
        final side = math.max(
          look.minimumSize?.height ?? theme.controlHeight,
          size + 16,
        );
        return RawTapTargetPadding(
          child: HologramSurface(
            kind: outlined
                ? HologramSurfaceKind.control
                : HologramSurfaceKind.segment,
            states: states,
            color: look.sideColor,
            radius: hologramRadiusOf(look, side / 2),
            child: SizedBox.square(
              dimension: side,
              child: Center(
                child: IconTheme.merge(
                  data: IconThemeData(color: glyph, size: size),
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
      ..add(
        DiagnosticsProperty<bool>('selected', selected, defaultValue: null),
      );
  }
}
