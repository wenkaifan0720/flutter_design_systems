import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'window_scope.dart';

final MacOs9Picture _rest = MacOs9Picture(const [
  '..66666..',
  '.6cfffc3.',
  '6cfcccc93',
  '6fccccc93',
  '6fccccc93',
  '6fccccc93',
  '6cccccc93',
  '.3c99993.',
  '..33333..',
]);

final MacOs9Picture _pressed = MacOs9Picture(const [
  '..22222..',
  '.2444442.',
  '245555572',
  '245666782',
  '245666782',
  '245666782',
  '256777782',
  '.2788882.',
  '..22222..',
]);

final MacOs9Picture _selected = MacOs9Picture(const [
  '..33333..',
  '.3777773.',
  '378888893',
  '378999a93',
  '378999a93',
  '378999a93',
  '3899999c3',
  '.39cccc3.',
  '..33333..',
]);

final MacOs9Picture _off = MacOs9Picture(const [
  '..88888..',
  '.8ddddd8.',
  '8ddddddd8',
  '8ddddddd8',
  '8ddddddd8',
  '8ddddddd8',
  '8ddddddd8',
  '.8ddddd8.',
  '..88888..',
]);

/// Draws a bevel button over the whole of [canvas].
void macOs9BevelFace(
  MacOs9Canvas canvas,
  MacOs9Colors c, {
  bool disabled = false,
  bool pressed = false,
  bool selected = false,
}) => canvas.stretch(
  disabled
      ? _off
      : pressed
      ? _pressed
      : selected
      ? _selected
      : _rest,
  0,
  0,
  canvas.width,
  canvas.height,
  c,
  column: 4,
  row: 4,
);

/// A button with a small edge for a picture or a short word, as in a row of
/// tools. With [isSelected] it stays down until it is pressed again.
///
/// ```dart
/// MacOs9BevelButton(
///   isSelected: bold,
///   semanticLabel: 'Bold',
///   onPressed: () => setState(() => bold = !bold),
///   child: const Text('B'),
/// )
/// ```
///
/// {@category Buttons}
class MacOs9BevelButton extends StatelessWidget {
  /// A button with [child] on it.
  const MacOs9BevelButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.isSelected,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  });

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  /// A picture or a short text.
  final Widget child;

  /// Whether it is down, for a button that stays so; null for one that doesn't.
  final bool? isSelected;

  /// The name for a screen reader, in place of the text.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [MacOs9ThemeData.bevelButtonStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `padding`,
  /// `minimumSize`, `textStyle` and `mouseCursor`.
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final layers = [style, theme.bevelButtonStyle];
    final touched = MacOs9Theme.isTouched(context);
    return RawTapTargetPadding(
      child: RawButton(
        onPressed: onPressed,
        semanticSelected: isSelected,
        semanticLabel: semanticLabel,
        excludeSemantics: semanticLabel != null,
        focusNode: focusNode,
        autofocus: autofocus,
        statesController: statesController,
        mouseCursor: macOs9Cursor(layers),
        builder: (context, own, _) {
          final states = {
            ...macOs9Shown(context, own),
            if (isSelected ?? false) WidgetState.selected,
          };
          final look = MacOs9StyleOf(layers, states);
          final disabled = states.contains(WidgetState.disabled);
          final pressed = states.contains(WidgetState.pressed);
          final room =
              look.pixelPadding(grid, Directionality.of(context)) ??
              (left: 5, top: 2, right: 5, bottom: 2);
          final text = look.text(theme.textTheme.body);
          final least = touched ? macOs9TouchHeight : 20;
          return MacOs9Paint(
            minSize: look.pixelMinimumSize(grid) ?? (least, least),
            painter: (canvas) {
              final w = canvas.width, h = canvas.height;
              if (states.contains(WidgetState.focused)) {
                macOs9FocusLines(canvas, 0, 0, w, h, c.focus);
              }
              macOs9BevelFace(
                canvas,
                c,
                disabled: disabled,
                pressed: pressed,
                selected: isSelected ?? false,
              );
              if (look.backgroundColor case final color?) {
                canvas.rect(3, 3, w - 6, h - 6, color);
              }
            },
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                grid.size(room.left),
                grid.size(room.top),
                grid.size(room.right),
                grid.size(room.bottom),
              ),
              child: macOs9Label(
                child,
                style: text,
                color:
                    look.foregroundColor ??
                    (disabled
                        ? c.disabledText
                        : pressed
                        ? c.onPressed
                        : c.text),
                textAlign: TextAlign.center,
                alignment: Alignment.center,
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      )
      ..add(FlagProperty('isSelected', value: isSelected, ifTrue: 'selected'));
  }
}
