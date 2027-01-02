import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'divider.dart';

// The height of a button on a tool bar.
const int _buttonHeight = 22;

/// A line with the most used commands, between two engraved lines below the
/// menus of a [Win95Window].
///
/// Tab reaches it once, and the arrow keys move between its buttons. What
/// doesn't fit goes on in another line.
///
/// ```dart
/// Win95Toolbar(
///   semanticLabel: 'Tasks',
///   children: [
///     Win95ToolButton(
///       icon: const NewSign(),
///       onPressed: add,
///       child: const Text('New Task'),
///     ),
///     const Win95Divider(axis: Axis.vertical),
///     Win95ToolButton(icon: const FindSign(), onPressed: find, semanticLabel: 'Find'),
///   ],
/// )
/// ```
///
/// {@category Windows}
class Win95Toolbar extends StatelessWidget {
  /// A tool bar with [children].
  const Win95Toolbar({
    super.key,
    required this.children,
    this.semanticLabel,
    this.style,
  });

  /// Its controls, usually [Win95ToolButton]s, with a vertical [Win95Divider]
  /// between two groups.
  final List<Widget> children;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [Win95ThemeData.toolbarStyle].
  ///
  /// Uses only `backgroundColor`.
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final look = Win95StyleOf([style, theme.toolbarStyle], const {});
    final height = win95RowHeight(context, _buttonHeight);
    return Win95Paint(
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        canvas
          ..rect(0, 0, w, h, look.backgroundColor ?? c.face)
          ..rect(0, 0, w, 1, c.shadow)
          ..rect(0, 1, w, 1, c.light)
          ..rect(0, h - 4, w, 1, c.shadow)
          ..rect(0, h - 3, w, 1, c.light)
          // The handle at the start.
          ..rect(4, 4, 1, h - 11, c.light)
          ..rect(6, 4, 1, h - 11, c.shadow);
      },
      child: win95Padding(
        context,
        RawToolbar(
          semanticLabel: semanticLabel,
          child: RawWrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final child in children)
                if (child is Win95Divider && child.axis == Axis.vertical)
                  SizedBox(
                    height: grid.size(height),
                    child: win95Padding(
                      context,
                      child,
                      start: 1,
                      top: 1,
                      end: 3,
                      bottom: 1,
                    ),
                  )
                else
                  child,
            ],
          ),
        ),
        start: 12,
        top: 4,
        bottom: 7,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}

/// A flat button with a picture, for a [Win95Toolbar]. Its edge shows only under
/// the pointer.
///
/// With [isSelected] it stays pressed while it is true, as for bold text.
///
/// ```dart
/// Win95ToolButton(
///   icon: const BoldSign(),
///   isSelected: bold,
///   onPressed: () => setState(() => bold = !bold),
///   semanticLabel: 'Bold',
/// )
/// ```
///
/// {@category Windows}
class Win95ToolButton extends StatelessWidget {
  /// A button with [icon] and, beside it, [child].
  const Win95ToolButton({
    super.key,
    this.icon,
    required this.onPressed,
    this.isSelected,
    this.semanticLabel,
    this.focusNode,
    this.statesController,
    this.style,
    this.child,
  }) : assert(
         icon != null || child != null,
         'A tool button needs an icon or a child.',
       ),
       assert(
         child != null || semanticLabel != null,
         'A tool button without words needs a semanticLabel.',
       );

  /// A picture, 16 pixels large.
  final Widget? icon;

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  /// Whether it is switched on; null for a command that can't be.
  final bool? isSelected;

  /// The name for a screen reader; null uses the [child].
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Holds its states, for you to listen to; null creates one.
  final WidgetStatesController? statesController;

  /// Its style, over [Win95ThemeData.toolbarStyle].
  ///
  /// Uses only `foregroundColor`, `textStyle` and `mouseCursor`.
  final Win95Style? style;

  /// Its label, usually a [Text].
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final layers = [style, theme.toolbarStyle];
    final open = Win95Opened.of(context);
    return RawButton(
      onPressed: onPressed,
      selected: isSelected ?? false,
      semanticSelected: isSelected,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      statesController: statesController,
      mouseCursor: win95Cursor(layers),
      child: child,
      builder: (context, states, words) {
        final look = Win95StyleOf(layers, states);
        final disabled = states.contains(WidgetState.disabled);
        final pressed = states.contains(WidgetState.pressed);
        final on = (isSelected ?? false) || open;
        final text = look.text(theme.textTheme.body);
        final times = win95TimesOf(context, text);
        final line = win95LineOf(context, text);
        final height = win95RowHeight(
          context,
          math.max(_buttonHeight * times, line + 6),
        );
        final row = Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (icon != null)
              win95Padding(
                context,
                win95Icon(context, icon!, times: times, disabled: disabled),
                top: (height - 16 * times) ~/ 2,
              ),
            if (words != null)
              win95Padding(
                context,
                win95Label(
                  context,
                  words,
                  style: text,
                  color: disabled
                      ? c.disabledText
                      : look.foregroundColor ?? c.text,
                ),
                start: icon == null ? 2 : 4,
                top: (height - line) ~/ 2,
                end: 4,
              ),
          ],
        );
        return Win95Paint(
          painter: (canvas) {
            final w = canvas.width, h = canvas.height;
            if (on) {
              win95StaysPressed(canvas, c);
            } else if (pressed) {
              canvas.edge(Win95Edge.status, c);
            } else if (states.contains(WidgetState.hovered)) {
              canvas.edge(Win95Edge.tool, c);
            }
            if (states.contains(WidgetState.focused)) {
              canvas.dots(2, 2, w - 4, h - 4, c.text);
            }
          },
          child: SizedBox(
            height: grid.size(height),
            child: win95Padding(
              context,
              pressed || on ? win95Shift(context, 1, 1, row) : row,
              start: 4,
              end: 4,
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
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      )
      ..add(
        FlagProperty(
          'isSelected',
          value: isSelected,
          ifTrue: 'on',
          ifFalse: 'off',
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
