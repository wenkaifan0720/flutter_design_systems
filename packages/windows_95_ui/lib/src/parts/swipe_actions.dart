import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A button that a row shows when the user swipes it aside.
///
/// {@category Lists}
typedef Win95SwipeAction = RawSwipeAction;

/// Opens and closes [Win95SwipeActions] from elsewhere.
///
/// {@category Lists}
typedef Win95SwipeActionsController = RawSwipeActionsController;

/// A row that the user swipes aside for its buttons, such as Delete. A screen
/// reader and a right click offer them as well.
///
/// ```dart
/// Win95SwipeActions(
///   endActions: [
///     Win95SwipeAction(
///       label: 'Delete',
///       isDestructiveAction: true,
///       onPressed: delete,
///     ),
///   ],
///   child: Win95ListTile(title: Text(task.title)),
/// )
/// ```
///
/// {@category Lists}
class Win95SwipeActions extends StatelessWidget {
  /// Creates a row with buttons behind it.
  const Win95SwipeActions({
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
  final List<Win95SwipeAction> startActions;

  /// The buttons at the end of the row.
  final List<Win95SwipeAction> endActions;

  /// Whether a swipe over the whole row presses the outermost button.
  final bool fullSwipe;

  /// Whether the buttons at the end show at first.
  final bool initiallyOpen;

  /// Opens and closes the row from elsewhere.
  final Win95SwipeActionsController? controller;

  /// Called when the buttons show or hide.
  final ValueChanged<bool>? onOpenChanged;

  /// How it differs from the theme's [Win95ThemeData.swipeActionsStyle].
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final words = theme.textTheme.caption.copyWith(fontWeight: FontWeight.w700);
    final widest = [
      for (final action in [...startActions, ...endActions])
        action.labelWidget == null
            ? win95WidthOf(context, action.label, words)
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
        final states = details.states;
        final pressed = states.contains(WidgetState.pressed) || details.armed;
        final look = Win95StyleOf([style, theme.swipeActionsStyle], states);
        final ink =
            look.foregroundColor ??
            (pressed
                ? c.text
                : action.isDestructiveAction
                ? c.error
                : c.text);
        return Win95Paint(
          painter: (canvas) {
            canvas
              ..rect(
                0,
                0,
                canvas.width,
                canvas.height,
                look.backgroundColor ?? c.face,
              )
              ..edge(pressed ? Win95Edge.pressed : Win95Edge.button, c);
          },
          child: Padding(
            padding: EdgeInsetsDirectional.only(end: details.underlap),
            child: LayoutBuilder(
              builder: (context, room) {
                final times = win95TimesOf(context, words);
                final line = win95LineOf(context, words);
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
                            child: win95Icon(context, sign, times: times),
                          ),
                      if (whole || action.labelWidget != null)
                        win95Label(
                          context,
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
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
