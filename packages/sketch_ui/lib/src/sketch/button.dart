/// Sketch's keys: a key is a box drawn round its handwritten text. The
/// main action is filled with the colour and drawn twice; a loss to confirm
/// is filled with the danger colour, drawn twice; every other action is a
/// pencil box on the paper, or text alone.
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

/// A key: [child] (its text, an icon beside them with [icon]) in a box
/// drawn on the paper. [SketchButton.primary] is the main action, filled
/// with the colour and drawn twice; [SketchButton.text] is text alone. With
/// [isDestructiveAction] it confirms a loss: in the danger colour, as the
/// primary filled with it, and with the bin glyph before its text (unless
/// [icon] gives another), so Remove never looks like Save. Focus after a
/// key scribbles a zigzag under its text.
///
/// ```dart
/// SketchButton.primary(onPressed: save, child: const Text('Save'))
/// ```
///
/// {@category Forms}
class SketchButton extends StatelessWidget {
  /// A key drawn on the paper: any action that is not the main one.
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

  /// The screen's main action: filled with the colour, drawn twice.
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

  /// Words alone, in the accent: a quiet action in a row or a toast.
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

  /// Called on a press; null turns the key off.
  final VoidCallback? onPressed;

  /// Its text.
  final Widget child;

  /// A glyph before its text; the bin by default with
  /// [isDestructiveAction].
  final Widget? icon;

  /// Whether it confirms a loss: in the danger colour, the bin before its text.
  final bool isDestructiveAction;

  /// A small key (36 high) for a row or a card's foot.
  final bool small;

  /// Whether it takes the width it is given.
  final bool expand;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its name for a screen reader, when its text is not.
  final String? semanticLabel;

  /// Overrides, over the theme's style for its kind
  /// ([SketchThemeData.buttonStyle], [SketchThemeData.primaryButtonStyle],
  /// [SketchThemeData.textButtonStyle]), for its state: its paper
  /// ([RawStyle.backgroundColor]), its line ([RawStyle.side], else [RawStyle.sideColor]),
  /// its outline ([RawStyle.shape], [RawStyle.borderRadius] or
  /// [RawStyle.corners], each corner's step), [RawStyle.shadows], its overlay
  /// ([RawStyle.overlayColor]), its text ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]) and glyph ([RawStyle.iconColor],
  /// [RawStyle.iconSize]), its space ([RawStyle.padding]), its size
  /// ([RawStyle.minimumSize], [RawStyle.maximumSize], [RawStyle.fixedSize]),
  /// where its surface stands in it ([RawStyle.alignment]), its target
  /// ([RawStyle.tapTargetSize], never under a finger's), its pointer
  /// ([RawStyle.mouseCursor]), the spring it presses on ([RawStyle.motion])
  /// and what stands under and over it ([RawStyle.backgroundBuilder],
  /// [RawStyle.foregroundBuilder]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `shadows`, `tapTargetSize`, `motion`, `backgroundBuilder`
  /// and `foregroundBuilder`.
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

/// A glyph alone as a key: no line at rest, an overlay under a pointer or a
/// finger, and a short pencil zigzag under the glyph after a key. With [selected] it
/// is drawn round in the accent, held down.
///
/// ```dart
/// SketchIconButton(icon: const SketchIcon(SketchIcons.share2), semanticLabel: 'Share', onPressed: share)
/// ```
///
/// {@category Forms}
class SketchIconButton extends StatelessWidget {
  /// A glyph key.
  const SketchIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.selected,
    this.focusNode,
    this.style,
  });

  /// The glyph.
  final Widget icon;

  /// What a screen reader calls it.
  final String semanticLabel;

  /// Called on a press; null turns it off.
  final VoidCallback? onPressed;

  /// Whether it is held down (a toggle), or null when it is not a toggle.
  final bool? selected;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Overrides, over [SketchThemeData.iconButtonStyle], for its state
  /// (selected while held down): its paper ([RawStyle.backgroundColor]), its line
  /// ([RawStyle.side], else [RawStyle.sideColor]), its outline (a circle unless
  /// [RawStyle.shape], [RawStyle.borderRadius] or [RawStyle.corners] give
  /// another), [RawStyle.shadows], its overlay ([RawStyle.overlayColor]), the
  /// glyph's colour ([RawStyle.iconColor], else [RawStyle.foregroundColor]) and
  /// size ([RawStyle.iconSize]), its side ([RawStyle.minimumSize]'s
  /// shortest, 40 of its own; [RawStyle.fixedSize], [RawStyle.maximumSize]),
  /// its target ([RawStyle.tapTargetSize], never under a finger's), its
  /// pointer ([RawStyle.mouseCursor]), its spring ([RawStyle.motion]) and
  /// what stands under and over it ([RawStyle.backgroundBuilder],
  /// [RawStyle.foregroundBuilder]). `padding` and `textStyle` don't apply:
  /// a glyph stands alone in its circle.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `iconSize`, `mouseCursor`, `shadows`, `tapTargetSize`,
  /// `motion`, `backgroundBuilder` and `foregroundBuilder`.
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
