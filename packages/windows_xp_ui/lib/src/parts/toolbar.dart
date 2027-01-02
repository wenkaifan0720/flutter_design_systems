import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'divider.dart';
import 'looks.dart';

// The height of a button on a tool bar.
const int _buttonHeight = 30;

/// A line with the most used commands, below the menus of a window.
///
/// Tab reaches it once, and the arrow keys move between its buttons. What
/// doesn't fit goes on in another line.
///
/// ```dart
/// WinXpToolbar(
///   semanticLabel: 'Tasks',
///   children: [
///     WinXpToolButton(
///       icon: const NewSign(),
///       onPressed: add,
///       child: const Text('New Task'),
///     ),
///     const WinXpDivider(axis: Axis.vertical),
///     WinXpToolButton(icon: const FindSign(), onPressed: find, semanticLabel: 'Find'),
///   ],
/// )
/// ```
///
/// {@category Windows}
class WinXpToolbar extends StatelessWidget {
  /// A tool bar with [children].
  const WinXpToolbar({
    super.key,
    required this.children,
    this.semanticLabel,
    this.style,
  });

  /// Its controls, usually [WinXpToolButton]s, with a vertical [WinXpDivider]
  /// between two groups.
  final List<Widget> children;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [WinXpThemeData.toolbarStyle].
  ///
  /// Uses only `backgroundColor`.
  final WinXpStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final look = WinXpStyleOf([style, theme.toolbarStyle], const {});
    final height = winXpRowHeight(context, _buttonHeight);
    final ground = look.backgroundColor;
    return WinXpPaint(
      painter: (canvas) => ground == null
          ? canvas.surface(winXpToolbarLook(c))
          : canvas.rect(0, 0, canvas.width, canvas.height, ground),
      child: winXpPadding(
        context,
        RawToolbar(
          semanticLabel: semanticLabel,
          child: RawWrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final child in children)
                if (child is WinXpDivider && child.axis == Axis.vertical)
                  WinXpPaint(
                    size: (7, height),
                    // Nearly as high as the bar.
                    painter: (canvas) => canvas.rect(
                      3,
                      -2,
                      1,
                      canvas.height + 3,
                      winXpToolLine(c),
                    ),
                  )
                else
                  child,
            ],
          ),
        ),
        start: 4,
        top: 4,
        end: 4,
        bottom: 4,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<WinXpStyle>('style', style, defaultValue: null),
      );
  }
}

/// A flat button with a picture, for a [WinXpToolbar]. Its edge shows only
/// under the pointer.
///
/// With [isSelected] it stays pressed while it is true, as for bold text.
///
/// ```dart
/// WinXpToolButton(
///   icon: const BoldSign(),
///   isSelected: bold,
///   onPressed: () => setState(() => bold = !bold),
///   semanticLabel: 'Bold',
/// )
/// ```
///
/// {@category Windows}
class WinXpToolButton extends StatelessWidget {
  /// A button with [icon] and, beside it, [child].
  const WinXpToolButton({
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

  /// A picture, 16 or 24 pixels large.
  final Widget? icon;

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  /// Whether it is switched on; null for a command that can't be.
  final bool? isSelected;

  /// The name for a screen reader; null uses the words.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Holds its states, for you to listen to; null creates one.
  final WidgetStatesController? statesController;

  /// Its style, over [WinXpThemeData.toolbarStyle].
  ///
  /// Uses only `backgroundColor` for a button that is switched on or under the
  /// pointer, `foregroundColor`, `textStyle` and `mouseCursor`.
  final WinXpStyle? style;

  /// Its words, usually a [Text].
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final grid = WinXpGrid.of(context);
    final layers = [style, theme.toolbarStyle];
    final open = WinXpOpened.of(context);
    return RawButton(
      onPressed: onPressed,
      selected: isSelected ?? false,
      semanticSelected: isSelected,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      statesController: statesController,
      mouseCursor: winXpCursor(layers),
      child: child,
      builder: (context, states, words) {
        final look = WinXpStyleOf(layers, states);
        final disabled = states.contains(WidgetState.disabled);
        // It stays pressed while its menu is open.
        final pressed = states.contains(WidgetState.pressed) || open;
        final on = isSelected ?? false;
        final text = look.text(theme.textTheme.body);
        final times = winXpTimesOf(context, text);
        final line = winXpLineOf(context, text);
        final height = winXpRowHeight(
          context,
          math.max(_buttonHeight * times, line + 6),
        );
        final row = Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (icon != null)
              WinXpAlign(
                child: winXpIcon(
                  context,
                  icon!,
                  times: times,
                  size: null,
                  disabled: disabled,
                ),
              ),
            if (words != null)
              WinXpAlign(
                child: winXpPadding(
                  context,
                  winXpLabel(
                    context,
                    words,
                    style: text,
                    color: disabled
                        ? c.disabledText
                        : look.foregroundColor ?? c.text,
                  ),
                  start: icon == null ? 2 : 3,
                  top: 1,
                  end: icon == null ? 2 : 4,
                ),
              ),
          ],
        );
        return WinXpFocusDots(
          focused: states.contains(WidgetState.focused),
          builder: (context, dots) => WinXpPaint(
            painter: (canvas) {
              if (on || pressed || states.contains(WidgetState.hovered)) {
                canvas.surface(
                  winXpToolLook(
                    c,
                    chosen: on,
                    pressed: pressed,
                    // Of the button, as the theme's is the bar's.
                    surface: style?.backgroundColor?.resolve(states),
                  ),
                );
              }
              if (!dots) return;
              final dot = winXpDotOn(c.face);
              final w = canvas.width, h = canvas.height;
              canvas.dots(2, 2, w - 4, h - 4, (_, _) => dot);
            },
            child: SizedBox(
              height: grid.size(height),
              child: winXpPadding(
                context,
                pressed ? winXpShift(context, 1, 1, row) : row,
                start: 4,
                end: 4,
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
        DiagnosticsProperty<WinXpStyle>('style', style, defaultValue: null),
      );
  }
}
