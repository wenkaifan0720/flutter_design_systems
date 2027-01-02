import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/row.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'avatar.dart';
import 'choices.dart';
import 'common.dart';

/// Rows below each other in a black frame, with a line between them, such as the
/// tasks on a phone's page.
///
/// It doesn't scroll; put a long one into a scroll view. To choose one of many
/// short lines in a window, use a [MacOs9ListBox].
///
/// ```dart
/// MacOs9List(
///   children: [
///     for (final task in tasks)
///       MacOs9ListTile(
///         title: Text(task.name),
///         description: Text(task.project),
///         onPressed: () => open(task),
///       ),
///   ],
/// )
/// ```
///
/// {@category Lists}
class MacOs9List extends StatelessWidget {
  /// A list of [children].
  const MacOs9List({
    super.key,
    required this.children,
    this.semanticLabel,
    this.style,
  });

  /// The rows, usually [MacOs9ListTile]s.
  final List<Widget> children;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [MacOs9ThemeData.listStyle].
  ///
  /// Uses only `backgroundColor`.
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final look = MacOs9StyleOf([style, theme.listStyle], const {});
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: MacOs9Paint(
        painter: (canvas) =>
            macOs9ListFrame(canvas, c, ground: look.backgroundColor ?? c.list),
        child: Padding(
          padding: EdgeInsets.all(MacOs9Grid.of(context).size(2)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, child) in children.indexed) ...[
                if (i > 0)
                  MacOs9Paint(
                    minSize: (0, 1),
                    painter: (canvas) =>
                        canvas.rect(0, 0, canvas.width, 1, c.shades[11]),
                  ),
                child,
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('children', children.length))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}

/// Draws the black frame of a list with its light and its shade, and [ground] in
/// it, over the whole of [canvas].
void macOs9ListFrame(MacOs9Canvas canvas, MacOs9Colors c, {Color? ground}) {
  final w = canvas.width, h = canvas.height;
  canvas
    ..rect(0, 0, w - 1, h - 1, c.shades[8])
    ..rect(1, 1, w - 1, h - 1, c.shades[15])
    ..rect(1, 1, w - 2, h - 2, c.shades[0])
    ..rect(2, 2, w - 4, h - 4, ground ?? c.list);
}

/// A row of a [MacOs9List], with a title, a description and something before or
/// after them.
///
/// With [onSelectedChanged] it has a checkbox. A press on the row checks it too,
/// unless the row has [onPressed].
///
/// ```dart
/// MacOs9ListTile(
///   title: const Text('Hang the signs'),
///   description: const Text('Open studio'),
///   isSelected: done,
///   onSelectedChanged: (value) => setState(() => done = value),
///   onPressed: openTask,
/// )
/// ```
///
/// {@category Lists}
class MacOs9ListTile extends StatelessWidget {
  /// A row with [title].
  const MacOs9ListTile({
    super.key,
    required this.title,
    this.description,
    this.leading,
    this.trailing,
    this.onPressed,
    this.onLongPress,
    this.isSelected = false,
    this.onSelectedChanged,
    this.enabled = true,
    this.semanticLabel,
    this.focusNode,
    this.statesController,
    this.style,
  });

  /// The title.
  final Widget title;

  /// A second line below the title.
  final Widget? description;

  /// Something before the title, such as an icon or a picture of a person.
  final Widget? leading;

  /// Something at the end, such as a text or a button.
  final Widget? trailing;

  /// Called when pressed; null for a row that only shows something.
  final VoidCallback? onPressed;

  /// Called on a long press.
  final VoidCallback? onLongPress;

  /// Whether it is selected. With [onSelectedChanged] its checkbox is checked;
  /// without it the row has the colour of a selection.
  final bool isSelected;

  /// Called with the new value of the checkbox; null shows no checkbox.
  final ValueChanged<bool>? onSelectedChanged;

  /// Whether it can be used.
  final bool enabled;

  /// The name for a screen reader; the texts when null.
  final String? semanticLabel;

  /// The focus node of a row that can be pressed; null creates one.
  final FocusNode? focusNode;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [MacOs9ThemeData.listTileStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `textStyle`,
  /// `padding`, `minimumSize` and `mouseCursor`.
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, MacOs9Theme.of(context).listTileStyle];
    final choose = onSelectedChanged;
    final chooses = choose != null && onPressed == null;
    final press = onPressed ?? (chooses ? () => choose(!isSelected) : null);
    if (press == null && onLongPress == null) {
      return MergeSemantics(
        child: _row(context, layers, {
          if (isSelected) WidgetState.selected,
          if (!enabled) WidgetState.disabled,
        }),
      );
    }
    // What can be pressed on it is reached apart from it.
    final apart = trailing != null || choose != null && !chooses;
    return RawButton(
      onPressed: enabled ? press ?? () {} : null,
      onLongPress: enabled ? onLongPress : null,
      role: chooses ? RawButtonRole.checkbox : RawButtonRole.button,
      checked: chooses ? isSelected : null,
      selected: isSelected,
      semanticSelected: choose == null && isSelected ? true : null,
      semanticLabel: semanticLabel,
      mergeSemantics: !apart,
      focusNode: focusNode,
      statesController: statesController,
      mouseCursor: macOs9Cursor(layers),
      builder: (context, states, _) => _row(context, layers, states),
    );
  }

  Widget _row(
    BuildContext context,
    List<MacOs9Style?> layers,
    Set<WidgetState> states,
  ) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final touched = MacOs9Theme.isTouched(context);
    final choose = onSelectedChanged;
    final disabled = states.contains(WidgetState.disabled);
    // Under the finger it has the colour of a chosen row.
    final lit =
        !disabled &&
        (states.contains(WidgetState.pressed) || isSelected && choose == null);
    final look = MacOs9StyleOf(layers, states);
    final ink = disabled ? c.disabledText : look.foregroundColor ?? c.text;
    final more = disabled || lit ? ink : c.secondaryText;
    final words = look.text(theme.textTheme.list);
    final times = macOs9TimesOf(context, words);
    final box = macOs9BoxSizeOf(context);
    final boxRoom = touched ? math.max(38, box * times + 21) : box * times + 10;
    final side = touched ? 8 : 4;
    final room =
        look.pixelPadding(grid, Directionality.of(context)) ??
        (
          left: side,
          top: touched ? 5 : 2,
          right: side,
          bottom: touched ? 4 : 2,
        );
    final row = Padding(
      padding: EdgeInsets.fromLTRB(
        grid.size(room.left),
        grid.size(room.top),
        grid.size(room.right),
        grid.size(room.bottom),
      ),
      child: MacOs9Row(
        children: [
          if (choose != null) SizedBox(width: grid.size(boxRoom - side)),
          if (leading != null)
            macOs9Padding(
              context,
              ConstrainedBox(
                constraints: BoxConstraints(minWidth: grid.size(16)),
                child: leading,
              ),
              top: touched ? 3 : 0,
              end: touched ? 8 : 6,
              bottom: touched ? 3 : 0,
            ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                macOs9Label(title, style: words, color: ink, maxLines: null),
                if (description != null)
                  macOs9Padding(
                    context,
                    macOs9Label(
                      description!,
                      style: theme.textTheme.caption,
                      color: more,
                      maxLines: null,
                    ),
                    top: 1,
                  ),
              ],
            ),
          ),
          if (trailing != null)
            macOs9Padding(
              context,
              macOs9Label(
                trailing!,
                style: theme.textTheme.caption,
                color: more,
              ),
              start: 8,
              top: trailing is MacOs9Avatar && touched ? 3 : 0,
              bottom: trailing is MacOs9Avatar && touched ? 3 : 0,
            ),
        ],
      ),
    );
    final face = MacOs9Paint(
      minSize: look.pixelMinimumSize(grid) ?? (0, touched ? 47 : 18),
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        final ground = look.backgroundColor ?? (lit ? c.selection : null);
        if (ground != null) canvas.rect(0, 0, w, h, ground);
        if (states.contains(WidgetState.focused)) {
          canvas
            ..outline(0, 0, w, h, c.focus)
            ..outline(1, 1, w - 2, h - 2, c.focus);
        }
      },
      child: row,
    );
    if (choose == null) return face;
    Widget mark(Set<WidgetState> states) => MacOs9Align(
      alignment: AlignmentDirectional.centerStart,
      child: macOs9Padding(
        context,
        MacOs9GridScope(
          grid: times == 1 ? grid : grid.enlarged(times),
          child: MacOs9Paint(
            size: (box, box),
            painter: (canvas) => macOs9CheckboxFace(
              canvas,
              0,
              0,
              c,
              onPressed == null
                  ? states.difference(const {WidgetState.focused})
                  : states,
              size: box,
              checked: isSelected,
            ),
          ),
        ),
        start: touched ? 10 : 4,
      ),
    );
    return Stack(
      fit: StackFit.passthrough,
      children: [
        face,
        PositionedDirectional(
          start: 0,
          top: 0,
          bottom: 0,
          width: grid.size(boxRoom),
          child: onPressed == null
              ? IgnorePointer(child: mark(states))
              : RawButton(
                  role: RawButtonRole.checkbox,
                  onPressed: enabled ? () => choose(!isSelected) : null,
                  checked: isSelected,
                  mouseCursor: macOs9Cursor([theme.checkboxStyle]),
                  builder: (context, states, _) => mark(states),
                ),
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('isSelected', value: isSelected, ifTrue: 'selected'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}
