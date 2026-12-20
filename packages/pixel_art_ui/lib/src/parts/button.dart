import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/shape.dart';
import '../icons/icons.dart';
import '../theme/materials.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'focus.dart';

enum _Kind { key, primary, text }

/// A button drawn as a key: a face on a front band, its bevel lit from the
/// top start; a press sinks it into its band. Focus is the corner brackets.
///
/// [PixelButton] is a key in the palette's key colour, [PixelButton.primary]
/// the screen's main action in the fill colour, [PixelButton.text] words
/// alone that a dither washes under on hover and press.
///
/// ```dart
/// PixelButton.primary(onPressed: save, child: const Text('Save'))
/// ```
///
/// {@category Buttons}
class PixelButton extends StatelessWidget {
  /// A key in the key colour: a secondary action.
  const PixelButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
  }) : _kind = _Kind.key;

  /// A key in the fill colour: the screen's main action. With
  /// [isDestructiveAction], the danger key that confirms a loss.
  const PixelButton.primary({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
  }) : _kind = _Kind.primary;

  /// Words in the link colour with no key: the least of a screen's actions.
  const PixelButton.text({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
  }) : _kind = _Kind.text;

  final _Kind _kind;

  /// Called when pressed; null turns the button off.
  final VoidCallback? onPressed;

  /// Called when held.
  final VoidCallback? onLongPress;

  /// The label: usually a [Text], set in the label face.
  final Widget child;

  /// A glyph before the label: usually a [PixelIcon].
  final Widget? icon;

  /// Whether the action destroys something: the danger colour.
  final bool isDestructiveAction;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Whether it takes focus when it first appears.
  final bool autofocus;

  /// What a screen reader says, when the label is not enough.
  final String? semanticLabel;

  /// Its states, to read them or hold one on (as a state sheet does).
  final WidgetStatesController? statesController;

  /// Overrides, over [PixelThemeData.buttonStyle], for each state: the face
  /// (`backgroundColor`, or a whole `PixelStyleSlots.ramp`), the label and
  /// glyph (`foregroundColor`, `iconColor`, `textStyle`), the outline
  /// (`sideColor`), the corners (`corners`), the room inside (`padding`,
  /// 7 by 3 art pixels of its own), the least size (`minimumSize`), the
  /// front band (`depth`) and the cursor (`mouseCursor`).
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `iconColor`,
  /// `sideColor`, `corners`, `padding`, `minimumSize`, `textStyle`,
  /// `depth`, `mouseCursor` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final layers = [style, theme.buttonStyle];
    return RawButton(
      onPressed: onPressed,
      onLongPress: onLongPress,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      statesController: statesController,
      mouseCursor: pixelPressCursor(layers),
      // The face where it is drawn, the target round it at least the reach
      // a finger or a pointer needs.
      builder: (context, states, _) => RawTapTargetPadding(
        child: _ButtonFace(
          kind: _kind,
          states: states,
          theme: theme,
          look: PixelStyleOf(layers, states),
          destructive: isDestructiveAction,
          icon: icon,
          child: child,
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
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      );
  }
}

class _ButtonFace extends StatelessWidget {
  const _ButtonFace({
    required this.kind,
    required this.states,
    required this.theme,
    required this.look,
    required this.destructive,
    required this.icon,
    required this.child,
  });

  final _Kind kind;
  final Set<WidgetState> states;
  final PixelThemeData theme;
  final PixelStyleOf look;
  final bool destructive;
  final Widget? icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final grid = PixelGrid.of(context);
    final c = theme.colors;
    final effects = theme.effects;
    final state = pixelKeyState(states);
    final disabled = state == PixelKeyState.disabled;
    final pressed = state == PixelKeyState.pressed;
    final band = kind == _Kind.text ? effects.band : look.band(effects.band);
    final sink = kind == _Kind.text ? 0 : (pressed ? band : 0);
    final ramp = look.ramp(switch (kind) {
      _Kind.primary => destructive ? c.danger : c.fill,
      _ => c.key,
    });
    final ink = disabled
        ? c.textFaint
        : look.words(switch (kind) {
            _Kind.text => destructive ? c.dangerText : c.linkText,
            _Kind.key when destructive => c.dangerText,
            _ => ramp.onFace,
          });
    final glyphInk = disabled ? ink : look.glyph(ink);
    final room =
        look.artPadding(grid, Directionality.of(context)) ??
        (left: 7, top: 3, right: 7, bottom: 3);
    final u = grid.unit;
    final glyph = icon;
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (glyph != null) ...[
          IconTheme.merge(
            data: IconThemeData(color: glyphInk),
            child: glyph,
          ),
          const PixelGapX(3),
        ],
        Flexible(
          child: pixelLabel(
            child,
            style: look.text(theme.textTheme.label),
            color: ink,
          ),
        ),
      ],
    );
    return PixelFocusMark(
      shown: states.contains(WidgetState.focused),
      child: PixelPaint(
        minSize: look.artMinimumSize(grid) ?? (24, 0),
        painter: (canvas) {
          final corner = look.cornerSteps(
            PixelCorners.medium,
            height: canvas.height - band,
          );
          if (kind == _Kind.text) {
            if (state == PixelKeyState.hover || pressed) {
              final s = PixelShape.box(
                canvas.width,
                canvas.height - band,
                corner,
              );
              canvas.ditherShape(s, ramp.shade, pressed ? 8 : 4);
            }
            return;
          }
          canvas.key(
            ramp,
            colors: c,
            effects: effects,
            state: state,
            corner: corner,
            front: band,
          );
        },
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            room.left * u,
            (room.top + sink) * u,
            room.right * u,
            (room.bottom + band - sink) * u,
          ),
          // A key stretched wider than its words (a sheet's Cancel) keeps
          // them in its middle.
          child: Center(widthFactor: 1, heightFactor: 1, child: content),
        ),
      ),
    );
  }
}

/// A square key holding a glyph: a top bar's back and its actions. With
/// [isSelected] it stays latched half down, its glyph in the fill colour.
///
/// ```dart
/// PixelIconButton(icon: const PixelIcon(PixelIcons.search), semanticLabel: 'Search', onPressed: openSearch)
/// ```
///
/// {@category Buttons}
class PixelIconButton extends StatelessWidget {
  /// A key with [icon].
  const PixelIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.isSelected,
    this.flat = false,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  });

  /// The glyph: usually a [PixelIcon].
  final Widget icon;

  /// What a screen reader calls it.
  final String semanticLabel;

  /// Called when pressed; null turns it off.
  final VoidCallback? onPressed;

  /// Whether it is a toggle that is on; null when it is no toggle.
  final bool? isSelected;

  /// Whether it shows no key at rest or off (a bar's quiet action): only a
  /// pointer, a press or a latch raises its key.
  final bool flat;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Whether it takes focus when it first appears.
  final bool autofocus;

  /// Its states, to read them or hold one on.
  final WidgetStatesController? statesController;

  /// Overrides, over [PixelThemeData.iconButtonStyle], for each state: the
  /// key (`backgroundColor`, or a whole `PixelStyleSlots.ramp`), the glyph
  /// (`iconColor`, `foregroundColor`), the outline (`sideColor`), the
  /// corners (`corners`), the front band (`depth`) and the cursor
  /// (`mouseCursor`).
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `iconColor`,
  /// `sideColor`, `corners`, `depth`, `mouseCursor` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.iconButtonStyle];
    return RawButton(
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      selected: isSelected ?? false,
      statesController: statesController,
      mouseCursor: pixelPressCursor(layers),
      builder: (context, states, _) {
        final selected = isSelected ?? false;
        final state = pixelKeyState(states, latched: selected);
        final look = PixelStyleOf(layers, states);
        final ramp = look.ramp(c.key);
        final band = look.band(theme.effects.band);
        final sink = switch (state) {
          PixelKeyState.pressed => band,
          PixelKeyState.latched => band ~/ 2,
          _ => 0,
        };
        // A flat key at rest is its glyph alone: on a fill it takes the
        // fill's ink, as the words beside it do.
        final onFill = flat && state == PixelKeyState.rest
            ? PixelOnFill.inkOf(context)
            : null;
        final ink = state == PixelKeyState.disabled
            ? c.textFaint
            : look.glyph(onFill ?? (selected ? c.fill.shade : c.text));
        // As tall as a text key beside it: a script whose lines stand taller
        // (Arabic, Thai) or large text grows both alike.
        final face = math.max(
          18,
          pixelLineArt(context, look.text(theme.textTheme.label)) + 6,
        );
        return RawTapTargetPadding(
          child: PixelFocusMark(
            shown: states.contains(WidgetState.focused),
            child: PixelPaint(
              size: (face, face + band),
              painter: (canvas) {
                // A flat key shows its plate only under a pointer, a press or
                // a latch: off, it is its glyph alone, faded.
                if (flat &&
                    (state == PixelKeyState.rest ||
                        state == PixelKeyState.disabled)) {
                  return;
                }
                canvas.key(
                  ramp,
                  colors: c,
                  effects: theme.effects,
                  corner: look.cornerSteps(PixelCorners.small, height: face),
                  state: state,
                  front: band,
                );
              },
              child: Padding(
                padding: EdgeInsets.only(
                  top: PixelGrid.of(context).art((face - 12) ~/ 2 + sink),
                ),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: IconTheme.merge(
                    data: IconThemeData(color: ink),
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
      ..add(
        DiagnosticsProperty<bool?>(
          'isSelected',
          isSelected,
          defaultValue: null,
        ),
      );
  }
}
