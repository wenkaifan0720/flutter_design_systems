/// Sketch's keys: a key is a box drawn round its handwritten words. The
/// main action is filled with the ink and drawn twice; a loss to confirm
/// is filled with the danger ink, drawn twice; every other action is a
/// pencil box on the paper, or words alone.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'icons.dart';
import 'pencil.dart';
import 'theme.dart';

enum _Kind { plain, primary, text }

/// A key: [child] (its words, an icon beside them with [icon]) in a box
/// drawn on the paper. [SketchButton.primary] is the main action, filled
/// with the ink and drawn twice; [SketchButton.text] is words alone. With
/// [isDestructiveAction] it confirms a loss: in the danger ink, as the
/// primary filled with it, and with the bin glyph before its words (unless
/// [icon] gives another), so Remove never looks like Save. Focus after a
/// key scribbles a zigzag under its words.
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

  /// The screen's main action: filled with the ink, drawn twice.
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

  /// Words alone, in the ink: a quiet action in a row or a toast.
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

  /// Its words.
  final Widget child;

  /// A glyph before its words; the bin by default with
  /// [isDestructiveAction].
  final Widget? icon;

  /// Whether it confirms a loss: in the danger ink, the bin before its words.
  final bool isDestructiveAction;

  /// A small key (36 high) for a row or a card's foot.
  final bool small;

  /// Whether it takes the width it is given.
  final bool expand;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its name for a screen reader, when its words are not.
  final String? semanticLabel;

  /// Overrides, over the theme's style for its kind: [RawStyle.fill] the
  /// paper inside, [RawStyle.edge] the line, [RawStyle.foreground] the
  /// words, [RawStyle.padding], [RawStyle.minimumSize], [RawStyle.textStyle],
  /// [RawStyle.corners] each corner's step (one per corner).
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    return RawButton(
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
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
    final themed = switch (_kind) {
      _Kind.plain => theme.buttonStyle,
      _Kind.primary => theme.primaryButtonStyle,
      _Kind.text => theme.textButtonStyle,
    };
    final layered = RawStyleOf([style, themed], states);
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
        _kind == _Kind.text ? null : c.inkFaint,
        c.inkDisabled,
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
        danger ? c.danger : c.ink,
        0.0,
      ),
      _Kind.text => (null, null, ink, 0.0),
    };
    final wash = off || _kind == _Kind.primary
        ? null
        : pressed
        ? c.pressWash
        : hovered
        ? c.hoverWash
        : null;
    final height =
        layered.minimumSize?.height ??
        (small
            ? theme.density.height(SketchMetrics.smallButtonHeight, least: 32)
            : theme.controlHeight);
    final pad =
        layered.padding(Directionality.of(context)) ??
        EdgeInsets.symmetric(
          horizontal:
              (_kind == _Kind.text
                  ? SketchSpacing.medium - 2
                  : (small ? 14 : 18)) +
              theme.density.paddingDelta / 2,
          vertical: SketchMetrics.labelInset,
        );
    final fg = layered.foreground ?? words;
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
        icon ?? (danger ? const SketchIcon(LucideIcons.trash2) : null);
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
                color: fg,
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
    final corners = theme.radiiFor(
      const RawCorners.all(RawCorner.small),
      Size(64, height),
      override: layered.corners,
    );
    return RawTapTargetPadding(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: height,
          minWidth:
              layered.minimumSize?.width ?? (_kind == _Kind.text ? 40 : 64),
        ),
        child: SketchFrame(
          seed: seed,
          spring: pressed ? SketchMotion.press : SketchMotion.release,
          ink: SketchInk(
            fill: layered.fill ?? fill,
            edge: layered.edge ?? edge,
            stroke: theme.stroke,
            emphasis: emphasis,
            wash: wash,
            radii: corners,
          ),
          child: Padding(
            padding: pad,
            child: Center(
              widthFactor: expand ? null : 1,
              heightFactor: 1,
              child: face,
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

/// A glyph alone as a key: no line at rest, a wash under a pointer or a
/// finger, and a short pencil zigzag under the glyph after a key. With [selected] it
/// is drawn round in the ink, held down.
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

  /// Overrides, over [SketchThemeData.iconButtonStyle]: [RawStyle.foreground]
  /// the glyph's colour, [RawStyle.minimumSize] its side, [RawStyle.iconSize].
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      focusNode: focusNode,
      selected: selected ?? false,
      toggled: selected,
      semanticLabel: semanticLabel,
      excludeSemantics: true,
      builder: (context, states, _) {
        final layered = RawStyleOf([style, theme.iconButtonStyle], states);
        final off = states.contains(WidgetState.disabled);
        final on = selected ?? false;
        final side = layered.minimumSize?.shortestSide ?? 40.0;
        final fg =
            layered.foreground ??
            (off
                ? c.inkDisabled
                : on
                ? c.accent
                : c.ink);
        final wash = off
            ? null
            : states.contains(WidgetState.pressed)
            ? c.pressWash
            : states.contains(WidgetState.hovered)
            ? c.hoverWash
            : null;
        return RawTapTargetPadding(
          child: SizedBox.square(
            dimension: side,
            child: SketchFrame(
              seed: sketchSeed(semanticLabel),
              ink: SketchInk(
                round: true,
                fill: on ? SketchColors.mix(c.accent, 0.12, c.surface) : null,
                edge: on ? c.accent : null,
                stroke: theme.stroke,
                wash: wash,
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
                        color: fg,
                        size: layered.iconSize ?? 20,
                      ),
                      child: icon,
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
