import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'bevel_button.dart';
import 'common.dart';
import 'joint.dart';
import 'window_scope.dart';

/// A button that a row shows when the user swipes it aside.
///
/// {@category Lists}
typedef MacOs9SwipeAction = RawSwipeAction;

/// Opens and closes [MacOs9SwipeActions] from elsewhere.
///
/// {@category Lists}
typedef MacOs9SwipeActionsController = RawSwipeActionsController;

/// A row that the user swipes aside for its buttons, such as Delete. A screen
/// reader and a right click offer them as well.
///
/// ```dart
/// MacOs9SwipeActions(
///   endActions: [
///     MacOs9SwipeAction(
///       label: 'Delete',
///       isDestructiveAction: true,
///       onPressed: delete,
///     ),
///   ],
///   child: MacOs9ListTile(title: Text(task.title)),
/// )
/// ```
///
/// {@category Lists}
class MacOs9SwipeActions extends StatelessWidget {
  /// Creates a row with buttons behind it.
  const MacOs9SwipeActions({
    super.key,
    required this.child,
    this.startActions = const [],
    this.endActions = const [],
    this.fullSwipe = true,
    this.initiallyOpen = false,
    this.controller,
    this.onOpenChanged,
    this.style,
  });

  /// The row.
  final Widget child;

  /// The buttons at the start of the row.
  final List<MacOs9SwipeAction> startActions;

  /// The buttons at the end of the row.
  final List<MacOs9SwipeAction> endActions;

  /// Whether a swipe over the whole row presses the outermost button.
  final bool fullSwipe;

  /// Whether the buttons at the end show at first.
  final bool initiallyOpen;

  /// Opens and closes the row from elsewhere.
  final MacOs9SwipeActionsController? controller;

  /// Called when the buttons show or hide.
  final ValueChanged<bool>? onOpenChanged;

  /// How it differs from the theme's [MacOs9ThemeData.swipeActionsStyle].
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final words = macOs9SmallTitle(context);
    final widest = [
      for (final action in [...startActions, ...endActions])
        action.labelWidget == null
            ? macOs9WidthOf(context, action.label, words)
            : 0,
    ].fold<int>(0, math.max);
    return RawSwipeActions(
      startActions: startActions,
      endActions: endActions,
      fullSwipe: fullSwipe,
      initiallyOpen: initiallyOpen,
      controller: controller,
      onOpenChanged: onOpenChanged,
      actionExtent: grid.size(math.min(150, math.max(66, widest + 22))),
      motion: const RawMotion.timed(duration: Duration(milliseconds: 150)),
      actionBuilder: (context, action, details) {
        final states = macOs9Shown(context, details.states);
        final pressed = states.contains(WidgetState.pressed) || details.armed;
        final look = MacOs9StyleOf([style, theme.swipeActionsStyle], states);
        final ink =
            look.foregroundColor ??
            (pressed
                ? c.onPressed
                : action.isDestructiveAction
                ? c.error
                : c.text);
        final joint = MacOs9Joint.at(details.index, details.count);
        return MacOs9Paint(
          painter: (canvas) {
            macOs9BevelFace(canvas, c, pressed: pressed, joint: joint);
            if (look.backgroundColor case final color?) {
              canvas.rect(3, 3, canvas.width - 6, canvas.height - 6, color);
            }
          },
          child: Padding(
            padding: EdgeInsetsDirectional.only(end: details.underlap),
            child: LayoutBuilder(
              builder: (context, room) {
                final times = macOs9TimesOf(context, words);
                final line = macOs9LineOf(context, words);
                final whole = room.maxWidth >= grid.size(widest + 8);
                final hasSign =
                    room.maxWidth >= grid.size(24 * times) &&
                    room.maxHeight >= grid.size(16 * times + line);
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (action.leading case final sign?)
                        if (hasSign)
                          DefaultTextStyle.merge(
                            style: TextStyle(color: ink),
                            child: macOs9Icon(context, sign, times: times),
                          ),
                      if (whole || action.labelWidget != null)
                        macOs9Label(
                          action.labelWidget ?? Text(action.label),
                          style: words,
                          color: ink,
                          textAlign: TextAlign.center,
                          alignment: Alignment.center,
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('startActions', startActions.length, defaultValue: 0))
      ..add(IntProperty('endActions', endActions.length, defaultValue: 0))
      ..add(
        FlagProperty('fullSwipe', value: fullSwipe, ifFalse: 'no full swipe'),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}
