import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/fonts.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'window_looks.dart';

// How high the bar is.
const int _height = 30;

int _heightOf(BuildContext context, TextStyle words) => winXpRowHeight(
  context,
  math.max(
    _height * winXpTimesOf(context, words),
    winXpLineOf(context, words) + 12,
  ),
);

/// The blue bar at the foot of the screen: a start button, a button for each
/// window and, at the end, the time.
///
/// ```dart
/// WinXpTaskbar(
///   start: WinXpStartButton(
///     onPressed: openMenu,
///     child: const Text('start'),
///   ),
///   trailing: const Text('10:58'),
///   children: [
///     WinXpTaskButton(
///       isActive: true,
///       onPressed: showTasks,
///       child: const Text('Tasks'),
///     ),
///   ],
/// )
/// ```
///
/// {@category Windows}
class WinXpTaskbar extends StatelessWidget {
  /// A bar with [children], the buttons of the windows.
  const WinXpTaskbar({
    super.key,
    this.start,
    this.children = const [],
    this.trailing,
    this.semanticLabel,
    this.style,
  });

  /// The button at the start, usually a [WinXpStartButton].
  final Widget? start;

  /// The buttons of the windows, usually [WinXpTaskButton]s. They get
  /// narrower when there are many.
  final List<Widget> children;

  /// What stands at the end, usually the time in a [Text].
  final Widget? trailing;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [WinXpThemeData.taskbarStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`.
  final WinXpStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final grid = WinXpGrid.of(context);
    final look = WinXpStyleOf([style, theme.taskbarStyle], const {});
    final words = look.text(theme.textTheme.body);
    final bar = winXpTaskbarLook(c, surface: look.backgroundColor);
    final tray = winXpTrayLook(c);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      // A press beside its buttons isn't one on what lies under it.
      child: MetaData(
        behavior: HitTestBehavior.opaque,
        child: WinXpPaint(
          painter: (canvas) => canvas.surface(bar),
          child: SizedBox(
            height: grid.size(_heightOf(context, words)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ?start,
                Expanded(
                  child: winXpPadding(
                    context,
                    RawToolbar(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final child in children) Flexible(child: child),
                        ],
                      ),
                    ),
                    start: start == null ? 2 : 8,
                    end: 4,
                  ),
                ),
                if (trailing != null)
                  WinXpPaint(
                    painter: (canvas) => canvas.surface(tray),
                    child: winXpPadding(
                      context,
                      WinXpAlign(
                        child: winXpLabel(
                          context,
                          trailing!,
                          style: words,
                          color: look.foregroundColor ?? c.onTitle,
                        ),
                      ),
                      start: 10,
                      end: 14,
                    ),
                  ),
              ],
            ),
          ),
        ),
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

/// The large green button at the start of a [WinXpTaskbar], which usually
/// opens a menu: put it in the builder of a [WinXpMenu], and it stays
/// pressed while the menu is open.
///
/// ```dart
/// WinXpStartButton(onPressed: openMenu, child: const Text('start'))
/// ```
///
/// {@category Windows}
class WinXpStartButton extends StatefulWidget {
  /// A button with [child], and [icon] before it.
  const WinXpStartButton({
    super.key,
    this.icon,
    required this.onPressed,
    this.semanticLabel,
    this.focusNode,
    this.style,
    required this.child,
  });

  /// A picture, 20 pixels large.
  final Widget? icon;

  /// Called when it is pressed; null disables it.
  ///
  /// The button of a [WinXpStartMenu] calls it as the mouse goes down, and
  /// for a finger when it is lifted.
  final VoidCallback? onPressed;

  /// The name for a screen reader; null uses the words.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style, over [WinXpThemeData.taskbarStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `textStyle` and
  /// `mouseCursor`.
  final WinXpStyle? style;

  /// Its word, usually a [Text].
  final Widget child;

  static const TextStyle _word = TextStyle(
    fontFamily: 'packages/$winXpFontPackage/$winXpStartFamily',
    fontFamilyFallback: [rawKeySignsFamily],
    fontSize: 16.5,
    fontWeight: FontWeight.w700,
    fontStyle: FontStyle.italic,
    height: 1.2,
    leadingDistribution: TextLeadingDistribution.even,
    letterSpacing: -.3,
    decoration: TextDecoration.none,
  );

  @override
  State<WinXpStartButton> createState() => _WinXpStartButtonState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<WinXpStyle>('style', style, defaultValue: null),
      );
  }
}

class _WinXpStartButtonState extends State<WinXpStartButton> {
  // Whether the mouse that is held has opened or closed the menu already.
  bool _pressUsed = false;

  // The mouse opens the menu as it goes down. A finger waits, since it may be
  // about to scroll.
  void _down(PointerDownEvent event) {
    _pressUsed =
        widget.onPressed != null &&
        event.kind == PointerDeviceKind.mouse &&
        event.buttons == kPrimaryButton;
    if (!_pressUsed) return;
    // A text field lets go of the focus later in this event.
    scheduleMicrotask(() {
      if (mounted) widget.onPressed?.call();
    });
  }

  // The button's own press comes with this event, too.
  void _up(PointerUpEvent event) => scheduleMicrotask(() => _pressUsed = false);

  @override
  Widget build(BuildContext context) {
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final grid = WinXpGrid.of(context);
    final opened = WinXpOpened.maybeOf(context);
    final open = opened ?? false;
    final onPressed = widget.onPressed;
    final times = winXpTimesOf(context, theme.textTheme.body);
    final dot = grid.devicePixels.toDouble();
    final button = RawButton(
      onPressed: onPressed == null
          ? null
          : () {
              if (!_pressUsed) onPressed();
            },
      semanticLabel: widget.semanticLabel,
      focusNode: widget.focusNode,
      mouseCursor: winXpCursor([widget.style, theme.taskbarStyle]),
      child: widget.child,
      builder: (context, states, child) {
        final look = WinXpStyleOf([widget.style], states);
        final pressed = states.contains(WidgetState.pressed) || open;
        final surface = winXpStartLook(
          c,
          hovered: states.contains(WidgetState.hovered),
          pressed: pressed,
          surface: look.backgroundColor,
        );
        final words = look
            .text(
              WinXpStartButton._word.apply(
                fontSizeFactor: times * grid.unit,
                letterSpacingFactor: times * grid.unit,
              ),
            )
            .copyWith(
              shadows: [
                Shadow(
                  color: const Color(0xB01E3808),
                  offset: Offset(dot, dot),
                  blurRadius: 1.5 * dot,
                ),
              ],
            );
        final row = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.icon != null)
              winXpPadding(
                context,
                winXpIcon(
                  context,
                  widget.icon!,
                  times: times,
                  size: 20,
                  color: look.foregroundColor ?? c.onTitle,
                ),
                end: 4,
              ),
            winXpLabel(
              context,
              child!,
              style: words,
              color: look.foregroundColor ?? c.onTitle,
            ),
          ],
        );
        return WinXpFocusDots(
          focused: states.contains(WidgetState.focused),
          builder: (context, dots) => WinXpPaint(
            painter: (canvas) {
              canvas.surface(surface);
              if (!dots) return;
              canvas.dots(
                5,
                5,
                canvas.width - 14,
                canvas.height - 10,
                (_, _) => c.onTitle,
              );
            },
            child: winXpPadding(
              context,
              WinXpAlign(child: pressed ? winXpShift(context, 1, 1, row) : row),
              start: 10,
              end: 26,
              bottom: 1,
            ),
          ),
        );
      },
    );
    // A button without a menu waits until it is let go, as any other.
    return opened == null
        ? button
        : Listener(onPointerDown: _down, onPointerUp: _up, child: button);
  }
}

/// The button of a window on a [WinXpTaskbar], pressed in for the window in
/// front. It is at most 160 pixels wide.
///
/// ```dart
/// WinXpTaskButton(
///   isActive: true,
///   onPressed: showTasks,
///   child: const Text('Tasks'),
/// )
/// ```
///
/// {@category Windows}
class WinXpTaskButton extends StatelessWidget {
  /// A button with [child], and [icon] before it.
  const WinXpTaskButton({
    super.key,
    this.icon,
    this.isActive = false,
    required this.onPressed,
    this.semanticLabel,
    this.focusNode,
    this.style,
    required this.child,
  });

  /// The picture of the window, 16 pixels large.
  final Widget? icon;

  /// Whether its window is the one in front.
  final bool isActive;

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  /// The name for a screen reader; null uses the words.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style, over [WinXpThemeData.taskbarStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `textStyle` and
  /// `mouseCursor`.
  final WinXpStyle? style;

  /// The title of the window, usually a [Text].
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final grid = WinXpGrid.of(context);
    final layers = [style, theme.taskbarStyle];
    return RawButton(
      onPressed: onPressed,
      selected: isActive,
      semanticSelected: isActive,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      mouseCursor: winXpCursor(layers),
      child: child,
      builder: (context, states, child) {
        final look = WinXpStyleOf(layers, states);
        final words = look.text(theme.textTheme.body);
        final times = winXpTimesOf(context, words);
        final surface = winXpTaskLook(
          c,
          isActive: isActive,
          hovered: states.contains(WidgetState.hovered),
          pressed: states.contains(WidgetState.pressed),
          surface: look.backgroundColor,
        );
        final room = _heightOf(context, words);
        final high = room - 5 * times;
        final isIn = isActive || states.contains(WidgetState.pressed);
        final shift = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
        return WinXpFocusDots(
          focused: states.contains(WidgetState.focused),
          builder: (context, dots) => WinXpPaint(
            painter: (canvas) {
              final area = (x: 0, y: 3 * times, w: canvas.width, h: high);
              canvas.surface(surface, area: area);
              if (!dots) return;
              canvas.dots(
                3,
                area.y + 3,
                area.w - 6,
                area.h - 6,
                (_, _) => c.onTitle,
              );
            },
            child: SizedBox(
              width: grid.size(160 * times),
              child: winXpPadding(
                context,
                winXpShift(
                  context,
                  isIn ? shift : 0,
                  isIn ? 1 : 0,
                  Row(
                    children: [
                      if (icon != null)
                        winXpPadding(
                          context,
                          winXpIcon(
                            context,
                            icon!,
                            times: times,
                            color: look.foregroundColor ?? c.onTitle,
                          ),
                          end: 4,
                        ),
                      Expanded(
                        child: WinXpAlign(
                          alignment: AlignmentDirectional.centerStart,
                          child: winXpLabel(
                            context,
                            child!,
                            style: words,
                            color: look.foregroundColor ?? c.onTitle,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                start: 9,
                top: 2 * times,
                end: 6,
                bottom: times,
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
      ..add(FlagProperty('isActive', value: isActive, ifTrue: 'in front'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<WinXpStyle>('style', style, defaultValue: null),
      );
  }
}
