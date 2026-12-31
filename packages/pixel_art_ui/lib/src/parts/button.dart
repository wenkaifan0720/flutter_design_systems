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
import 'in_field.dart';

enum _Kind { key, primary, text }

/// A button.
///
/// [PixelButton.primary] is for the main action of a page and
/// [PixelButton.text] for the least important ones.
///
/// ```dart
/// PixelButton.primary(onPressed: save, child: const Text('Save'))
/// ```
///
/// {@category Buttons}
class PixelButton extends StatelessWidget {
  /// A button with [child].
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

  /// A button in the fill colour, for the main action of a page.
  ///
  /// With [isDestructiveAction] it is in the danger colour, for the button that
  /// confirms it.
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

  /// A button without a surface, for the least important actions.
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

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// Called on a long press.
  final VoidCallback? onLongPress;

  /// The label, usually a [Text].
  final Widget child;

  /// An icon before the label, usually a [PixelIcon].
  final Widget? icon;

  /// Whether the action destroys something. The button then has the danger
  /// colour.
  final bool isDestructiveAction;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The name for a screen reader; the label when null.
  final String? semanticLabel;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [PixelThemeData.buttonStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `iconColor`, `sideColor`,
  /// `corners`, `padding`, `minimumSize`, `textStyle`, `depth`, `mouseCursor`
  /// and `slots`.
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
    final effects = look.relief(theme.relief);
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
    final given =
        look.artPadding(grid, Directionality.of(context)) ??
        pixelRoom(theme, (left: 7, top: 3, right: 7, bottom: 3));
    // In a field it has only as much space above and below its text as the
    // field has room for.
    final line = pixelLineArt(context, look.text(theme.textTheme.label));
    final spare =
        PixelInField.heightOf(context, line + given.top + given.bottom) - line;
    final top = math.max(0, math.min(given.top, spare ~/ 2));
    final room = (
      left: given.left,
      top: top,
      right: given.right,
      bottom: math.max(0, math.min(given.bottom, spare - top)),
    );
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

/// A square button with an icon.
///
/// With [isSelected] it switches something on and off.
///
/// ```dart
/// PixelIconButton(icon: const PixelIcon(PixelIcons.search), semanticLabel: 'Search', onPressed: openSearch)
/// ```
///
/// {@category Buttons}
class PixelIconButton extends StatelessWidget {
  /// A button with [icon].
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

  /// The icon, usually a [PixelIcon].
  final Widget icon;

  /// The name for a screen reader.
  final String semanticLabel;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// Whether it is on, for a button that switches something on and off; null
  /// for any other.
  final bool? isSelected;

  /// Whether it has no surface of its own until the pointer is on it or it is
  /// pressed, such as in a bar.
  final bool flat;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [PixelThemeData.iconButtonStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `iconColor`, `sideColor`,
  /// `corners`, `depth`, `mouseCursor` and `slots`, and `textStyle` for its
  /// size.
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
      semanticSelected: isSelected,
      selected: isSelected ?? false,
      statesController: statesController,
      mouseCursor: pixelPressCursor(layers),
      builder: (context, states, _) {
        final selected = isSelected ?? false;
        final state = pixelKeyState(states, latched: selected);
        final look = PixelStyleOf(layers, states);
        final ramp = look.ramp(c.key);
        final band = look.band(look.relief(theme.relief).band);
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
        final face = PixelInField.heightOf(
          context,
          pixelKeyFace(context, theme, look.text(theme.textTheme.label)),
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
                  effects: look.relief(theme.relief),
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

/// Whether [child] is a button with a border or a background: at the end of a
/// field it is then as far from the end as from the top. Not exported.
bool pixelHasFace(Widget? child) => switch (child) {
  PixelButton(:final _kind) => _kind != _Kind.text,
  PixelIconButton(:final flat) => !flat,
  _ => false,
};
