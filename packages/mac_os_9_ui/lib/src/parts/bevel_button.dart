import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'joint.dart';
import 'window_scope.dart';

// A face with round corners, one that is straight at its start, one at its end
// and one at both: those of buttons that are joined.
List<MacOs9Picture> _faces(List<String> rows) => [
  for (final (start, end) in const [
    (false, false),
    (true, false),
    (false, true),
    (true, true),
  ])
    MacOs9Picture([
      for (final (y, row) in rows.indexed)
        [
          start ? _straight(rows, y).substring(0, 4) : row.substring(0, 4),
          row[4],
          end ? _straight(rows, y).substring(5) : row.substring(5),
        ].join(),
    ]),
];

String _straight(List<String> rows, int y) {
  final middle = rows[4], along = rows[y][4];
  return switch (y) {
    0 || 8 => along * 9,
    1 || 7 => '${middle[0]}${along * 6}${middle.substring(7)}',
    _ => middle,
  };
}

final List<MacOs9Picture> _rest = _faces(const [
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

final List<MacOs9Picture> _pressed = _faces(const [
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

final List<MacOs9Picture> _selected = _faces(const [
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

final List<MacOs9Picture> _off = _faces(const [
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
///
/// At [joint] it meets other buttons: it is straight there, and the line
/// between two of them is drawn once.
void macOs9BevelFace(
  MacOs9Canvas canvas,
  MacOs9Colors c, {
  bool disabled = false,
  bool pressed = false,
  bool selected = false,
  MacOs9Joint joint = MacOs9Joint.none,
}) {
  final faces = disabled
      ? _off
      : pressed
      ? _pressed
      : selected
      ? _selected
      : _rest;
  canvas.stretch(
    faces[(joint.start ? 1 : 0) + (joint.end ? 2 : 0)],
    0,
    0,
    canvas.width + (joint.end ? 1 : 0),
    canvas.height,
    c,
    column: 4,
    row: 4,
  );
}

/// Draws the focus of a bevel button: about it, or inside it where it meets
/// others.
void macOs9BevelFocus(MacOs9Canvas canvas, MacOs9Colors c, MacOs9Joint joint) {
  final w = canvas.width, h = canvas.height;
  if (joint == MacOs9Joint.none) {
    macOs9FocusLines(canvas, 0, 0, w, h, c.focus);
    return;
  }
  canvas
    ..outline(2, 2, w - 4, h - 4, c.focus)
    ..outline(3, 3, w - 6, h - 6, c.focus);
}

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
    final joint = MacOs9Joint.of(context);
    final button = RawButton(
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
            (touched
                ? (left: 10, top: 2, right: 10, bottom: 2)
                : (left: 5, top: 2, right: 5, bottom: 2));
        final text = look.text(theme.textTheme.body);
        final least = touched ? macOs9TouchHeight : 20;
        return MacOs9Paint(
          minSize: look.pixelMinimumSize(grid) ?? (least, least),
          painter: (canvas) {
            final w = canvas.width, h = canvas.height;
            macOs9BevelFace(
              canvas,
              c,
              disabled: disabled,
              pressed: pressed,
              selected: isSelected ?? false,
              joint: joint,
            );
            if (look.backgroundColor case final color?) {
              canvas.rect(3, 3, w - 6, h - 6, color);
            }
            if (states.contains(WidgetState.focused)) {
              macOs9BevelFocus(canvas, c, joint);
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
    );
    // Joined ones have no room between them for it.
    return joint == MacOs9Joint.none
        ? RawTapTargetPadding(child: button)
        : button;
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
