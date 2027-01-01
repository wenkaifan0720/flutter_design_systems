/// Carbon's buttons: primary, secondary, tertiary and ghost, and the icon
/// button.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'icons.dart';
import 'layer.dart';
import 'parts/styled.dart';
import 'parts/words.dart';
import 'theme.dart';

enum _Kind { secondary, primary, tertiary, ghost }

// A kind's colours in one state.
typedef _Face = ({Color? fill, Color? edge, Color words, Color icon});

_Face _faceOf(
  CarbonColors c,
  _Kind kind, {
  required bool danger,
  required bool off,
  required bool hovered,
  required bool pressed,
  required bool focused,
}) {
  if (off) {
    return switch (kind) {
      _Kind.ghost => (
        fill: null,
        edge: null,
        words: c.textDisabled,
        icon: c.iconDisabled,
      ),
      _Kind.tertiary when !danger => (
        fill: null,
        edge: c.buttonDisabled,
        words: c.textDisabled,
        icon: c.iconDisabled,
      ),
      _Kind.tertiary || _Kind.secondary when danger => (
        fill: null,
        edge: c.buttonDisabled,
        words: c.textDisabled,
        icon: c.iconDisabled,
      ),
      _ => (
        fill: c.buttonDisabled,
        edge: null,
        words: c.textOnColorDisabled,
        icon: c.iconOnColorDisabled,
      ),
    };
  }
  if (danger) {
    return switch (kind) {
      _Kind.primary => (
        fill: pressed
            ? c.buttonDangerActive
            : hovered
            ? c.buttonDangerHover
            : c.buttonDangerPrimary,
        edge: null,
        words: c.textOnColor,
        icon: c.iconOnColor,
      ),
      _Kind.ghost => (
        fill: pressed
            ? c.buttonDangerActive
            : hovered
            ? c.buttonDangerHover
            : null,
        edge: null,
        words: pressed || hovered ? c.textOnColor : c.buttonDangerSecondary,
        icon: pressed || hovered ? c.iconOnColor : c.buttonDangerSecondary,
      ),
      // Carbon's danger--tertiary, for a secondary or a tertiary danger.
      _ => (
        fill: pressed
            ? c.buttonDangerActive
            : hovered || focused
            ? c.buttonDangerHover
            : null,
        edge: pressed || hovered || focused ? null : c.buttonDangerSecondary,
        words: pressed || hovered || focused
            ? c.textOnColor
            : c.buttonDangerSecondary,
        icon: pressed || hovered || focused
            ? c.iconOnColor
            : c.buttonDangerSecondary,
      ),
    };
  }
  return switch (kind) {
    _Kind.primary => (
      fill: pressed
          ? c.buttonPrimaryActive
          : hovered
          ? c.buttonPrimaryHover
          : c.buttonPrimary,
      edge: null,
      words: c.textOnColor,
      icon: c.iconOnColor,
    ),
    _Kind.secondary => (
      fill: pressed
          ? c.buttonSecondaryActive
          : hovered
          ? c.buttonSecondaryHover
          : c.buttonSecondary,
      edge: null,
      words: c.textOnColor,
      icon: c.iconOnColor,
    ),
    _Kind.tertiary => (
      fill: pressed
          ? c.buttonTertiaryActive
          : hovered
          ? c.buttonTertiaryHover
          : focused
          ? c.buttonTertiary
          : null,
      edge: pressed || hovered || focused ? null : c.buttonTertiary,
      words: pressed || hovered || focused ? c.textInverse : c.buttonTertiary,
      icon: pressed || hovered || focused ? c.iconInverse : c.buttonTertiary,
    ),
    _Kind.ghost => (
      fill: pressed
          ? c.backgroundActive
          : hovered
          ? c.backgroundHover
          : null,
      edge: null,
      words: pressed || hovered ? c.linkPrimaryHover : c.linkPrimary,
      icon: c.iconPrimary,
    ),
  };
}

/// A button with a label and an optional [icon].
///
/// Use one [CarbonButton.primary] for the main action on a screen, this one
/// (Carbon's secondary) beside it, and [CarbonButton.tertiary] or
/// [CarbonButton.text] for the rest.
///
/// ```dart
/// CarbonButton.primary(onPressed: save, child: const Text('Save'))
/// ```
///
/// {@category Forms}
class CarbonButton extends StatelessWidget {
  /// Carbon's secondary button, for an action beside the main one.
  const CarbonButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.icon,
    this.isDestructiveAction = false,
    this.small = false,
    this.expand = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.style,
  }) : _kind = _Kind.secondary;

  /// Carbon's primary button, for the main action on a screen.
  const CarbonButton.primary({
    super.key,
    required this.onPressed,
    required this.child,
    this.icon,
    this.isDestructiveAction = false,
    this.small = false,
    this.expand = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.style,
  }) : _kind = _Kind.primary;

  /// Carbon's tertiary button, which has only a border: for a third action, or
  /// one that stands alone.
  const CarbonButton.tertiary({
    super.key,
    required this.onPressed,
    required this.child,
    this.icon,
    this.isDestructiveAction = false,
    this.small = false,
    this.expand = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.style,
  }) : _kind = _Kind.tertiary;

  /// Carbon's ghost button, which is only text: for a small action in a row, a
  /// toolbar or a notification.
  const CarbonButton.text({
    super.key,
    required this.onPressed,
    required this.child,
    this.icon,
    this.isDestructiveAction = false,
    this.small = false,
    this.expand = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.style,
  }) : _kind = _Kind.ghost;

  final _Kind _kind;

  /// Called when pressed; null disables the button.
  final VoidCallback? onPressed;

  /// The label, usually a [Text].
  final Widget child;

  /// An icon at its end, usually a [CarbonIcon]; on [CarbonButton.text] right after the
  /// label.
  final Widget? icon;

  /// Whether it deletes something: it is red. A secondary one then has only a
  /// border, as a tertiary one.
  final bool isDestructiveAction;

  /// Whether it is 32 high in place of 48.
  final bool small;

  /// Whether it fills the width. Otherwise it is at most 320 wide.
  final bool expand;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The name for a screen reader; null uses the label.
  final String? semanticLabel;

  /// Its style, over the theme's for its kind:
  /// [CarbonThemeData.primaryButtonStyle], [CarbonThemeData.textButtonStyle],
  /// or [CarbonThemeData.buttonStyle] for a secondary and a tertiary one.
  ///
  /// Also uses `mouseCursor`, `motion`, `backgroundBuilder`,
  /// `foregroundBuilder`, `alignment` and `tapTargetSize`.
  final CarbonStyle? style;

  RawStyle? _themed(CarbonThemeData theme) => switch (_kind) {
    _Kind.secondary || _Kind.tertiary => theme.buttonStyle,
    _Kind.primary => theme.primaryButtonStyle,
    _Kind.ghost => theme.textButtonStyle,
  };

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    return RawButton(
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      mouseCursor: carbonCursor([style, _themed(theme)]),
      builder: (context, states, _) => _build(context, theme, states),
    );
  }

  Widget _build(
    BuildContext context,
    CarbonThemeData theme,
    Set<WidgetState> states,
  ) {
    final off = states.contains(WidgetState.disabled);
    final focused = states.contains(WidgetState.focused) && !off;
    final layered = RawStyleOf([style, _themed(theme)], states);
    final look = _faceOf(
      theme.colors,
      _kind,
      danger: isDestructiveAction,
      off: off,
      hovered: states.contains(WidgetState.hovered),
      pressed: states.contains(WidgetState.pressed),
      focused: focused,
    );
    final own =
        layered.minimumSize?.height ??
        (small
            ? CarbonMetrics.of(context).smallButtonHeight
            : theme.controlHeight);
    final height = carbonGrownHeight(context, own);
    final ghost = _kind == _Kind.ghost;
    // Carbon: 16 at the start, 64 at the end (room for the icon) on every
    // kind but ghost, 16 on ghost; the 1 px border counts in both. Above and
    // below, Carbon's padding-block (11 on lg, 7 on md, 3 on sm), so larger
    // text grows the key rather than meeting its edge.
    final block = math.max(3.0, (own - 18) / 2 - 4);
    final pad =
        layered.padding(Directionality.of(context)) ??
        EdgeInsetsDirectional.only(
          start: CarbonSpacing.spacing05,
          end: ghost
              ? CarbonSpacing.spacing05
              : CarbonSpacing.spacing05 * 3 + 16,
          top: block,
          bottom: block,
        );
    final fg = layered.foregroundColor ?? look.words;
    final label = theme.textTheme.bodyCompact01
        .merge(layered.textStyle)
        .copyWith(color: fg);
    final glyph = icon == null
        ? null
        : IconTheme.merge(
            data: IconThemeData(
              color: layered.iconColor ?? look.icon,
              size: layered.iconSize ?? 16,
            ),
            child: carbonIconSlot(icon!),
          );
    final words = DefaultTextStyle(
      style: label,
      textAlign: TextAlign.start,
      child: child,
    );
    final face = ghost && glyph != null
        ? Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            children: [
              Flexible(child: words),
              const SizedBox(width: CarbonSpacing.spacing03),
              glyph,
            ],
          )
        : words;
    final box = Size(64, height);
    final framed = ConstrainedBox(
      constraints: carbonConstraints(
        layered,
        minHeight: height,
        maxWidth: expand ? double.infinity : carbonRem(context, 320),
      ),
      child: carbonLayers(
        layered,
        states,
        CarbonFocusBorder(
          shown: focused,
          filled: true,
          child: CarbonFrame(
            spring: carbonSpring(layered),
            decoration: carbonStyledDecoration(
              theme,
              layered,
              CarbonDecoration(
                fill: look.fill,
                edge: look.edge,
                stroke: theme.stroke,
                overlayColor: layered.overlayColor?.resolve(states),
                radii: theme.radiiFor(
                  const RawCorners.all(RawCorner.small),
                  box,
                ),
              ),
              corners: const RawCorners.all(RawCorner.small),
              size: box,
            ),
            child: Stack(
              // The face where the style puts it: a modal's foot keys hold
              // their words at the top (Carbon's `align-items: baseline`).
              alignment: layered.alignment ?? AlignmentDirectional.centerStart,
              children: [
                Padding(
                  padding: pad,
                  child: Align(
                    alignment:
                        layered.alignment ?? AlignmentDirectional.centerStart,
                    widthFactor: expand ? null : 1,
                    heightFactor: 1,
                    child: face,
                  ),
                ),
                if (glyph != null && !ghost)
                  PositionedDirectional(
                    end: CarbonSpacing.spacing05,
                    top: 0,
                    bottom: 0,
                    child: Center(child: glyph),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    return layered.tapTargetSize == null
        ? RawTapTargetPadding(child: framed)
        : carbonTarget(layered, framed);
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
          'destructive',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      )
      ..add(FlagProperty('small', value: small, ifTrue: 'small'));
  }
}

/// A square button with an icon, Carbon's ghost button. With [selected] it
/// switches something on and off, as `IconButton.isSelected` does.
///
/// ```dart
/// CarbonIconButton(icon: const CarbonIcon(CarbonIcons.share), semanticLabel: 'Share', onPressed: share)
/// ```
///
/// {@category Forms}
class CarbonIconButton extends StatelessWidget {
  /// A button with [icon].
  const CarbonIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.selected,
    this.focusNode,
    this.style,
  });

  /// The icon.
  final Widget icon;

  /// What the button does, as its name for a screen reader.
  final String semanticLabel;

  /// Called when pressed; null disables the button.
  final VoidCallback? onPressed;

  /// Whether a button that switches something is on; null when it isn't one.
  final bool? selected;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style, over [CarbonThemeData.iconButtonStyle].
  ///
  /// Doesn't use `padding` and `textStyle`. Also uses `mouseCursor`, `motion`,
  /// `backgroundBuilder`, `foregroundBuilder` and `tapTargetSize`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      focusNode: focusNode,
      selected: selected ?? false,
      role: selected != null
          ? RawButtonRole.toggleSwitch
          : RawButtonRole.button,
      checked: selected,
      semanticLabel: semanticLabel,
      excludeSemantics: true,
      mouseCursor: carbonCursor([style, theme.iconButtonStyle]),
      builder: (context, states, _) {
        final layered = RawStyleOf([style, theme.iconButtonStyle], states);
        final off = states.contains(WidgetState.disabled);
        final on = (selected ?? false) && !off;
        final focused = states.contains(WidgetState.focused) && !off;
        final side = layered.minimumSize?.shortestSide ?? theme.controlHeight;
        final face = layered.fixedSize == null && layered.maximumSize == null
            ? Size.square(side)
            : carbonIndicatorSize(layered, Size.square(side));
        final fg =
            layered.foregroundColor ?? (off ? c.iconDisabled : c.iconPrimary);
        final pressed = states.contains(WidgetState.pressed);
        final hovered = states.contains(WidgetState.hovered);
        final fill = off
            ? null
            : pressed
            ? c.backgroundActive
            : hovered
            ? (on ? c.backgroundSelectedHover : c.backgroundHover)
            : on
            ? c.backgroundSelected
            : null;
        final ground = layered.backgroundColor ?? fill;
        final key = SizedBox.fromSize(
          size: face,
          child: carbonLayers(
            layered,
            states,
            CarbonFocusBorder(
              shown: focused,
              // On a fill the ring doesn't stand out from, a line in the
              // background's colour within it, as in a filled button.
              filled:
                  ground != null &&
                  ground.a == 1 &&
                  RawPalette.contrastRatio(theme.colors.focus, ground) < 3,
              child: CarbonFrame(
                spring: carbonSpring(layered),
                decoration: carbonStyledDecoration(
                  theme,
                  layered,
                  CarbonDecoration(
                    fill: fill,
                    overlayColor: layered.overlayColor?.resolve(states),
                    radii: theme.radiiFor(
                      const RawCorners.all(RawCorner.small),
                      face,
                    ),
                  ),
                  corners: const RawCorners.all(RawCorner.small),
                  size: face,
                ),
                child: Center(
                  child: IconTheme.merge(
                    data: IconThemeData(
                      color: layered.iconColor ?? fg,
                      size: layered.iconSize ?? 16,
                    ),
                    child: carbonIconSlot(icon),
                  ),
                ),
              ),
            ),
          ),
        );
        return layered.tapTargetSize == null
            ? RawTapTargetPadding(child: key)
            : carbonTarget(layered, key);
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(
        FlagProperty(
          'selected',
          value: selected,
          ifTrue: 'selected',
          defaultValue: null,
        ),
      );
  }
}
