/// Sketch's buttons.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'icons.dart';
import 'parts/styled.dart';
import 'parts/words.dart';
import 'pencil.dart';
import 'theme.dart';

enum _Kind { plain, primary, text }

/// A button. [SketchButton.primary] is for the main action of a screen, and
/// [SketchButton.text], without an outline, for less important ones.
///
/// Set [isDestructiveAction] for an action that destroys something: the button
/// is then red and has a bin as its icon.
///
/// ```dart
/// SketchButton.primary(onPressed: save, child: const Text('Save'))
/// ```
///
/// {@category Forms}
class SketchButton extends StatelessWidget {
  /// A button with an outline, for any action that isn't the main one.
  const SketchButton({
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
  }) : _kind = _Kind.plain;

  /// A button filled with the accent colour, for the main action of a screen.
  const SketchButton.primary({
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

  /// A button without an outline, for less important actions, such as in a row
  /// or a toast.
  const SketchButton.text({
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
  }) : _kind = _Kind.text;

  final _Kind _kind;

  /// Whether it is drawn as far as its own edge. [SketchButton.text] isn't: it
  /// has free space round its label.
  @internal
  bool get isDrawnRound => _kind != _Kind.text;

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  /// The label, usually a [Text].
  final Widget child;

  /// An icon before the label; a bin by default with [isDestructiveAction].
  final Widget? icon;

  /// Whether the action destroys something, such as deleting; the button then
  /// has the danger colour.
  final bool isDestructiveAction;

  /// Whether the button is lower, 36 instead of 44, for a row or a card.
  final bool small;

  /// Whether it fills the available width.
  final bool expand;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The name for a screen reader, if the label isn't enough.
  final String? semanticLabel;

  /// The style; it overrides [SketchThemeData.buttonStyle],
  /// [SketchThemeData.primaryButtonStyle] and
  /// [SketchThemeData.textButtonStyle]. Which one depends on the kind of
  /// button.
  ///
  /// Also uses `alignment` and `tapTargetSize`.
  final SketchStyle? style;

  RawStyle? _themed(SketchThemeData theme) => switch (_kind) {
    _Kind.plain => theme.buttonStyle,
    _Kind.primary => theme.primaryButtonStyle,
    _Kind.text => theme.textButtonStyle,
  };

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    return RawButton(
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      mouseCursor: sketchCursor([style, _themed(theme)]),
      builder: (context, states, _) => _face(context, theme, states),
    );
  }

  Widget _face(
    BuildContext context,
    SketchThemeData theme,
    Set<WidgetState> states,
  ) {
    final c = theme.colors;
    final off = states.contains(WidgetState.disabled);
    final pressed = states.contains(WidgetState.pressed);
    final hovered = states.contains(WidgetState.hovered);
    final focused = states.contains(WidgetState.focused);
    final layered = RawStyleOf([style, _themed(theme)], states);
    final danger = isDestructiveAction;
    final ink = switch (_kind) {
      _Kind.primary => danger ? c.danger : c.accent,
      _Kind.plain || _Kind.text => danger ? c.danger : c.accent,
    };
    final (
      Color? fill,
      Color? edge,
      Color words,
      double emphasis,
    ) = switch (_kind) {
      _ when off => (
        _kind == _Kind.text ? null : c.disabledFill,
        _kind == _Kind.text ? null : c.disabledLine,
        c.disabledText,
        0.0,
      ),
      _Kind.primary => (
        pressed
            ? (danger ? c.dangerPressed : c.accentPressed)
            : hovered
            ? (danger ? c.dangerHovered : c.accentHovered)
            : ink,
        ink,
        danger ? c.onDanger : c.onAccent,
        1.0,
      ),
      _Kind.plain => (
        c.surface,
        danger ? SketchColors.mix(c.danger, 0.7, c.surface) : c.pencil,
        danger ? c.danger : c.text,
        0.0,
      ),
      _Kind.text => (null, null, ink, 0.0),
    };
    final wash =
        layered.overlayColor?.resolve(states) ??
        (off || _kind == _Kind.primary
            ? null
            : pressed
            ? c.pressOverlay
            : hovered
            ? c.hoverOverlay
            : null);
    final height = sketchGrownHeight(
      context,
      layered.minimumSize?.height ??
          (small
              ? theme.density.height(
                  SketchMetrics.of(context).smallButtonHeight,
                  least: 32,
                )
              : theme.controlHeight),
    );
    final pad =
        layered.padding(Directionality.of(context)) ??
        EdgeInsets.symmetric(
          horizontal:
              (_kind == _Kind.text
                  ? SketchSpacing.medium - 2
                  : (small ? 14 : 18)) +
              theme.density.paddingDelta / 2,
          vertical: SketchMetrics.of(context).labelInset,
        );
    final fg = layered.foregroundColor ?? words;
    final label = theme.textTheme.label
        .copyWith(
          fontSize: small ? theme.textTheme.label.fontSize! * 0.92 : null,
        )
        .merge(layered.textStyle)
        .copyWith(color: fg);
    final seed = sketchSeed(
      child is Text ? (child as Text).data : semanticLabel,
    );
    final glyph =
        (icon == null ? null : sketchIconSlot(icon!)) ??
        (danger ? sketchGlyph(context, SketchGlyph.delete) : null);
    // The scribble runs under the glyph and the words, clear of the box's
    // foot: on the ink's fill in the words' colour, on a key that removes
    // in the danger ink.
    final face = SketchScribble(
      shown: focused,
      seed: seed,
      gap: 0.5,
      band: 3,
      color: _kind == _Kind.primary && !off
          ? fg
          : danger && !off
          ? c.danger
          : null,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (glyph != null) ...[
            IconTheme.merge(
              data: IconThemeData(
                color: layered.iconColor ?? fg,
                size: layered.iconSize ?? (small ? 16 : 18),
              ),
              child: glyph,
            ),
            const SizedBox(width: SketchSpacing.small),
          ],
          Flexible(
            child: RawCapCenter(
              capHeightFactor: theme.textTheme.handCapHeightFactor,
              child: DefaultTextStyle(
                style: label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                child: child,
              ),
            ),
          ),
        ],
      ),
    );
    final box = Size(64, height);
    final at = layered.alignment;
    final framed = ConstrainedBox(
      constraints: sketchConstraints(
        layered,
        minHeight: height,
        minWidth: _kind == _Kind.text ? 40 : 64,
      ),
      child: sketchLayers(
        layered,
        states,
        SketchFrame(
          seed: seed,
          spring:
              sketchSpring(layered) ??
              (pressed
                  ? SketchMotion.of(context).pressSpring
                  : SketchMotion.of(context).releaseSpring),
          decoration: sketchDecoration(
            theme,
            layered,
            SketchDecoration(
              fill: fill,
              edge: edge,
              stroke: theme.stroke,
              emphasis: emphasis,
              overlay: wash,
              radii: theme.radiiFor(const RawCorners.all(RawCorner.small), box),
            ),
            corners: const RawCorners.all(RawCorner.small),
            size: box,
          ),
          child: Padding(
            padding: pad,
            child: at == null
                ? Center(
                    widthFactor: expand ? null : 1,
                    heightFactor: 1,
                    child: face,
                  )
                : Align(
                    alignment: at,
                    widthFactor: expand ? null : 1,
                    heightFactor: 1,
                    child: face,
                  ),
          ),
        ),
      ),
    );
    return layered.tapTargetSize == null
        ? RawTapTargetPadding(child: framed)
        : sketchTarget(layered, framed);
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
      );
  }
}

/// A button with only an icon. With [selected], it is a button that can be on
/// or off.
///
/// ```dart
/// SketchIconButton(icon: const SketchIcon(SketchIcons.share2), semanticLabel: 'Share', onPressed: share)
/// ```
///
/// {@category Forms}
class SketchIconButton extends StatelessWidget {
  /// A button with [icon].
  const SketchIconButton({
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

  /// The name for a screen reader.
  final String semanticLabel;

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  /// Whether it is on; null for a button that can't be on or off.
  final bool? selected;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The style; it overrides [SketchThemeData.iconButtonStyle]. Doesn't use
  /// `padding` and `textStyle`. The width and height are 40 by default.
  ///
  /// Also uses `tapTargetSize`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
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
      mouseCursor: sketchCursor([style, theme.iconButtonStyle]),
      builder: (context, states, _) {
        final layered = RawStyleOf([style, theme.iconButtonStyle], states);
        final off = states.contains(WidgetState.disabled);
        final on = selected ?? false;
        final side = layered.minimumSize?.shortestSide ?? 40.0;
        final face = layered.fixedSize == null && layered.maximumSize == null
            ? Size.square(side)
            : sketchControlSize(layered, Size.square(side));
        final fg =
            layered.foregroundColor ??
            (off
                ? c.disabledText
                : on
                ? c.accent
                : c.text);
        final wash =
            layered.overlayColor?.resolve(states) ??
            (off
                ? null
                : states.contains(WidgetState.pressed)
                ? c.pressOverlay
                : states.contains(WidgetState.hovered)
                ? c.hoverOverlay
                : null);
        final key = SizedBox.fromSize(
          size: face,
          child: sketchLayers(
            layered,
            states,
            SketchFrame(
              seed: sketchSeed(semanticLabel),
              spring: sketchSpring(layered),
              decoration: sketchDecoration(
                theme,
                layered,
                SketchDecoration(
                  round: true,
                  fill: on ? SketchColors.mix(c.accent, 0.12, c.surface) : null,
                  edge: on ? c.accent : null,
                  stroke: theme.stroke,
                  overlay: wash,
                ),
                corners: const RawCorners.all(RawCorner.full),
                size: face,
              ),
              // Focus: a short pencil zigzag under the glyph, inside the
              // face, on a chosen key's filled circle too: centred and
              // shorter than the glyph, clear of it and of the face's line.
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconTheme.merge(
                      data: IconThemeData(
                        color: layered.iconColor ?? fg,
                        size: layered.iconSize ?? 20,
                      ),
                      child: sketchIconSlot(icon),
                    ),
                    SketchScribble(
                      shown: states.contains(WidgetState.focused),
                      seed: sketchSeed(semanticLabel),
                      gap: 2,
                      band: 2.6,
                      child: const SizedBox(width: 12),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        return layered.tapTargetSize == null
            ? RawTapTargetPadding(child: key)
            : sketchTarget(layered, key);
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
