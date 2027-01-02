import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../grid/dot_origin.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'avatar.dart';
import 'common.dart';

/// Rows below each other in a sunk field, with a line between them, such as the
/// tasks on a phone's page.
///
/// It doesn't scroll; put a long one into a scroll view. To choose one of many
/// short lines in a window, use a [Win95ListBox].
///
/// ```dart
/// Win95List(
///   children: [
///     for (final task in tasks)
///       Win95ListTile(
///         title: Text(task.name),
///         description: Text(task.project),
///         onPressed: () => open(task),
///       ),
///   ],
/// )
/// ```
///
/// {@category Lists}
class Win95List extends StatelessWidget {
  /// A list of [children].
  const Win95List({
    super.key,
    required this.children,
    this.semanticLabel,
    this.style,
  });

  /// The rows, usually [Win95ListTile]s.
  final List<Widget> children;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [Win95ThemeData.listStyle].
  ///
  /// Uses only `backgroundColor`.
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final look = Win95StyleOf([style, theme.listStyle], const {});
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: Win95Paint(
        painter: (canvas) => canvas
          ..rect(
            0,
            0,
            canvas.width,
            canvas.height,
            look.backgroundColor ?? c.field,
          )
          ..edge(Win95Edge.field, c),
        child: Padding(
          padding: EdgeInsets.all(Win95Grid.of(context).size(2)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, child) in children.indexed) ...[
                if (i > 0)
                  Win95Paint(
                    minSize: (0, 1),
                    painter: (canvas) =>
                        canvas.rect(0, 0, canvas.width, 1, c.divider),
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
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}

/// A row of a [Win95List], with a title, a description and something before or
/// after them.
///
/// With [onSelectedChanged] it has a checkbox. A press on the row checks it too,
/// unless the row has [onPressed].
///
/// ```dart
/// Win95ListTile(
///   title: const Text('Hang the signs'),
///   description: const Text('Open studio'),
///   isSelected: done,
///   onSelectedChanged: (value) => setState(() => done = value),
///   onPressed: openTask,
/// )
/// ```
///
/// {@category Lists}
class Win95ListTile extends StatelessWidget {
  /// A row with [title].
  const Win95ListTile({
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

  /// Its style, over [Win95ThemeData.listTileStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `textStyle`,
  /// `padding`, `minimumSize` and `mouseCursor`.
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, Win95Theme.of(context).listTileStyle];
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
    return Builder(
      builder: (control) => RawButton(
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
        mouseCursor: win95Cursor(layers),
        builder: (context, states, _) => Win95DotOrigin(
          control: control,
          child: _row(context, layers, states),
        ),
      ),
    );
  }

  Widget _row(
    BuildContext context,
    List<Win95Style?> layers,
    Set<WidgetState> states,
  ) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final touched = Win95Theme.isTouched(context);
    final choose = onSelectedChanged;
    final disabled = states.contains(WidgetState.disabled);
    // Under the finger it has the colour of a command in a menu.
    final lit =
        !disabled &&
        (states.contains(WidgetState.pressed) || isSelected && choose == null);
    final look = Win95StyleOf(layers, states);
    final ink = disabled
        ? c.disabledText
        : look.foregroundColor ?? (lit ? c.onSelection : c.fieldText);
    final more = disabled || lit ? ink : c.secondaryText;
    final times = win95TimesOf(context, look.text(theme.textTheme.body));
    final box = win95TickBoxSize(context);
    final boxRoom = touched ? math.max(40, box * times + 18) : box * times + 9;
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
      child: Row(
        children: [
          if (choose != null) SizedBox(width: grid.size(boxRoom - side)),
          if (leading != null)
            win95Padding(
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
                win95Label(
                  context,
                  title,
                  style: look.text(theme.textTheme.body),
                  color: ink,
                  maxLines: null,
                ),
                if (description != null)
                  win95Padding(
                    context,
                    win95Label(
                      context,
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
            win95Padding(
              context,
              win95Label(
                context,
                trailing!,
                style: theme.textTheme.caption,
                color: more,
              ),
              start: 8,
              top: trailing is Win95Avatar && touched ? 3 : 0,
              bottom: trailing is Win95Avatar && touched ? 3 : 0,
            ),
        ],
      ),
    );
    final face = Win95Paint(
      minSize: look.pixelMinimumSize(grid) ?? (0, touched ? 45 : 18),
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        final ground = look.backgroundColor ?? (lit ? c.selection : null);
        if (ground != null) canvas.rect(0, 0, w, h, ground);
        if (states.contains(WidgetState.focused)) {
          lit
              ? canvas.dots(0, 0, w, h, c.darkShadow, c.focusOnSelection)
              : canvas.dots(0, 0, w, h, c.fieldText);
        }
      },
      child: row,
    );
    if (choose == null) return face;
    final mark = Win95Align(
      alignment: AlignmentDirectional.centerStart,
      child: win95Padding(
        context,
        Win95GridScope(
          grid: times == 1 ? grid : grid.enlarged(times),
          child: Win95Paint(
            size: (box, box),
            painter: (canvas) => win95TickBox(
              canvas,
              c,
              size: box,
              checked: isSelected,
              surface: disabled ? c.face : null,
              tick: disabled ? c.disabledText : null,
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
              ? IgnorePointer(child: mark)
              : RawButton(
                  role: RawButtonRole.checkbox,
                  onPressed: enabled ? () => choose(!isSelected) : null,
                  checked: isSelected,
                  mouseCursor: win95Cursor([theme.checkboxStyle]),
                  builder: (context, states, _) => Win95Paint(
                    painter: (canvas) {
                      if (!states.contains(WidgetState.focused)) return;
                      canvas.dots(
                        2,
                        2,
                        canvas.width - 4,
                        canvas.height - 4,
                        ink,
                      );
                    },
                    child: mark,
                  ),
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
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
