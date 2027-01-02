import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../grid/dot_origin.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'card.dart';
import 'common.dart';
import 'looks.dart';
import 'panel_looks.dart';

/// Rows below each other in a blue box, with a line between them, such as the
/// tasks on a phone's page.
///
/// In a [WinXpCard], which gives it a title, it has no box of its own. It
/// doesn't scroll; put a long one into a scroll view. To choose one of many short
/// lines in a window, use a [WinXpListBox].
///
/// ```dart
/// WinXpList(
///   children: [
///     for (final task in tasks)
///       WinXpListTile(
///         title: Text(task.name),
///         description: Text(task.project),
///         onPressed: () => open(task),
///       ),
///   ],
/// )
/// ```
///
/// {@category Lists}
class WinXpList extends StatelessWidget {
  /// A list of [children].
  const WinXpList({
    super.key,
    required this.children,
    this.semanticLabel,
    this.style,
  });

  /// The rows, usually [WinXpListTile]s.
  final List<Widget> children;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [WinXpThemeData.cardStyle].
  ///
  /// Uses only `backgroundColor`.
  final WinXpStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final look = WinXpStyleOf([style, theme.cardStyle], const {});
    final (dark, light) = winXpRowLines(c);
    final onCard = WinXpOnCard.of(context);
    final side = onCard ? 0 : 10;
    final rows = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, child) in children.indexed) ...[
          if (i > 0)
            WinXpPaint(
              minSize: const (0, 2),
              painter: (canvas) => canvas
                ..rect(side, 0, canvas.width - 2 * side, 1, dark)
                ..rect(side, 1, canvas.width - 2 * side, 1, light),
            ),
          child,
        ],
      ],
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: onCard
          ? rows
          : WinXpPaint(
              painter: (canvas) => canvas.surface(
                winXpBoxLook(c, surface: look.backgroundColor),
              ),
              child: Padding(
                // The rows end before its round corners.
                padding: EdgeInsets.symmetric(
                  horizontal: WinXpGrid.of(context).size(1),
                  vertical: WinXpGrid.of(context).size(4),
                ),
                child: rows,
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
        DiagnosticsProperty<WinXpStyle>('style', style, defaultValue: null),
      );
  }
}

/// A row of a [WinXpList], with a title, a description and something before or
/// after them.
///
/// With [onSelectedChanged] it has a checkbox. A press on the row checks it too,
/// unless the row has [onPressed].
///
/// ```dart
/// WinXpListTile(
///   title: const Text('Hang the signs'),
///   description: const Text('Open studio'),
///   isSelected: done,
///   onSelectedChanged: (value) => setState(() => done = value),
///   onPressed: openTask,
/// )
/// ```
///
/// {@category Lists}
class WinXpListTile extends StatelessWidget {
  /// A row with [title].
  const WinXpListTile({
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
  /// without it the row has the colour of what is chosen.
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

  /// Its style, over [WinXpThemeData.listTileStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `textStyle`,
  /// `padding`, `minimumSize` and `mouseCursor`.
  final WinXpStyle? style;

  // The size of its checkbox.
  static const int _box = 13;

  @override
  Widget build(BuildContext context) {
    final layers = [style, WinXpTheme.of(context).listTileStyle];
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
        mouseCursor: winXpCursor(layers),
        builder: (context, states, _) => WinXpDotOrigin(
          control: control,
          child: _row(context, layers, states),
        ),
      ),
    );
  }

  Widget _row(
    BuildContext context,
    List<WinXpStyle?> layers,
    Set<WidgetState> states,
  ) {
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final grid = WinXpGrid.of(context);
    final touched = WinXpTheme.isTouched(context);
    final choose = onSelectedChanged;
    final disabled = states.contains(WidgetState.disabled);
    // Under the finger it has the colour of a command in a menu.
    final lit =
        !disabled &&
        (states.contains(WidgetState.pressed) || isSelected && choose == null);
    final look = WinXpStyleOf(layers, states);
    final ink = disabled
        ? c.disabledText
        : look.foregroundColor ?? (lit ? c.onSelection : c.text);
    final more = disabled || lit ? ink : c.secondaryText;
    // On a card its text begins where that of the card does.
    final onCard = WinXpOnCard.of(context);
    final times = winXpTimesOf(context, look.text(theme.textTheme.body));
    final box = _box * times;
    final side = onCard
        ? 0
        : touched
        ? 12
        : 8;
    final boxRoom = side + box + (touched ? 14 : 7);
    final room =
        look.pixelPadding(grid, Directionality.of(context)) ??
        (
          left: side,
          top: touched ? 7 : 4,
          right: side,
          bottom: touched ? 7 : 4,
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
            winXpPadding(
              context,
              ConstrainedBox(
                constraints: BoxConstraints(minWidth: grid.size(16)),
                child: leading,
              ),
              end: touched ? 12 : 7,
            ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                winXpLabel(
                  context,
                  title,
                  style: look.text(theme.textTheme.body),
                  color: ink,
                  maxLines: null,
                ),
                if (description != null)
                  winXpPadding(
                    context,
                    winXpLabel(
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
            winXpPadding(
              context,
              winXpLabel(
                context,
                trailing!,
                style: theme.textTheme.caption,
                color: more,
              ),
              start: 8,
            ),
        ],
      ),
    );
    final face = WinXpPaint(
      minSize: look.pixelMinimumSize(grid) ?? (0, touched ? 46 : 22),
      painter: (canvas) {
        // A little wider than the text on a card.
        final out = onCard ? 4 : 0;
        final w = canvas.width + 2 * out, h = canvas.height;
        final ground = look.backgroundColor ?? (lit ? c.selection : null);
        if (ground != null) canvas.rect(-out, 0, w, h, ground);
        if (!states.contains(WidgetState.focused)) return;
        final dot = winXpDotOn(ground ?? c.sidebarBox);
        canvas.dots(-out, 0, w, h, (_, _) => dot);
      },
      child: row,
    );
    if (choose == null) return face;
    final mark = WinXpAlign(
      alignment: AlignmentDirectional.centerStart,
      child: winXpPadding(
        context,
        WinXpGridScope(
          grid: times == 1 ? grid : grid.enlarged(times),
          child: WinXpPaint(
            size: const (_box, _box),
            painter: (canvas) {
              canvas.surface(winXpTickBoxLook(c, disabled: disabled));
              if (isSelected) {
                canvas.surface(
                  winXpTickSign(disabled ? c.disabledLine : c.mark),
                  directional: false,
                );
              }
            },
          ),
        ),
        start: side,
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
                  mouseCursor: winXpCursor([theme.checkboxStyle]),
                  builder: (context, states, _) => WinXpPaint(
                    painter: (canvas) {
                      if (!states.contains(WidgetState.focused)) return;
                      canvas.dots(
                        side - 2,
                        (canvas.height - box) ~/ 2 - 2,
                        box + 4,
                        box + 4,
                        (_, _) => ink,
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
        DiagnosticsProperty<WinXpStyle>('style', style, defaultValue: null),
      );
  }
}
