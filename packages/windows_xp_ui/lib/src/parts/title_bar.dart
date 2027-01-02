import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'window_looks.dart';

/// A small button at the end of the title bar of a [WinXpWindow] or a
/// [WinXpDialog]: blue, and red when it closes the window.
///
/// It never takes the keyboard's focus.
///
/// ```dart
/// WinXpTitleButton.close(onPressed: close)
/// ```
///
/// {@category Windows}
class WinXpTitleButton extends StatelessWidget {
  /// Hides the window.
  const WinXpTitleButton.minimize({
    super.key,
    required this.onPressed,
    this.semanticLabel,
  }) : _sign = WinXpTitleSign.minimize;

  /// Makes the window as large as the screen.
  const WinXpTitleButton.maximize({
    super.key,
    required this.onPressed,
    this.semanticLabel,
  }) : _sign = WinXpTitleSign.maximize;

  /// Gives a maximized window the size it had.
  const WinXpTitleButton.restore({
    super.key,
    required this.onPressed,
    this.semanticLabel,
  }) : _sign = WinXpTitleSign.restore;

  /// Explains what is in the window.
  const WinXpTitleButton.help({
    super.key,
    required this.onPressed,
    this.semanticLabel,
  }) : _sign = WinXpTitleSign.help;

  /// Closes the window.
  const WinXpTitleButton.close({
    super.key,
    required this.onPressed,
    this.semanticLabel,
  }) : _sign = WinXpTitleSign.close;

  final WinXpTitleSign _sign;

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  /// The name for a screen reader; null is "Close", "Minimize" and so on. Only
  /// "Close" is translated.
  final String? semanticLabel;

  /// The width and the height, in pixels.
  static const int _size = 21;

  @override
  Widget build(BuildContext context) {
    final theme = WinXpTheme.of(context);
    final times = winXpTimesOf(context, theme.textTheme.body);
    final isActive = WinXpActiveWindow.of(context);
    return ExcludeFocus(
      child: RawButton(
        onPressed: onPressed,
        semanticLabel:
            semanticLabel ??
            switch (_sign) {
              WinXpTitleSign.close => RawWidgetsLocalizations.of(
                context,
              ).closeButtonLabel,
              WinXpTitleSign.minimize => 'Minimize',
              WinXpTitleSign.maximize => 'Maximize',
              WinXpTitleSign.restore => 'Restore',
              WinXpTitleSign.help => 'Help',
            },
        excludeSemantics: true,
        mouseCursor: SystemMouseCursors.basic,
        builder: (context, states, _) {
          final surface = winXpTitleBoxLook(
            theme.colors,
            sign: _sign,
            isActive: isActive,
            hovered: states.contains(WidgetState.hovered),
            pressed: states.contains(WidgetState.pressed),
            disabled: states.contains(WidgetState.disabled),
          );
          return WinXpPaint(
            size: (_size * times, _size * times),
            painter: (canvas) => canvas.surface(
              surface,
              area: (x: 0, y: 0, w: _size, h: _size),
              times: times,
              directional: _sign != WinXpTitleSign.help,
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
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// The edge and the title bar of a window, round [child].
class WinXpFrame extends StatefulWidget {
  /// A window with [title].
  const WinXpFrame({
    super.key,
    required this.title,
    this.icon,
    this.buttons = const [],
    required this.isActive,
    this.isDialog = false,
    this.layers = const [],
    this.placeOf,
    this.onPlaceChanged,
    this.minSize,
    this.hasGrip = false,
    required this.child,
  });

  /// The title.
  final Widget title;

  /// The picture before the title, 16 pixels large.
  final Widget? icon;

  /// The buttons at the end of the title bar.
  final List<WinXpTitleButton> buttons;

  /// Whether the user works in it now.
  final bool isActive;

  /// Whether it is a dialog, whose edge is a little thinner. The title is then
  /// the name of the page for a screen reader.
  final bool isDialog;

  /// The styles.
  final List<WinXpStyle?> layers;

  /// Where it is; called when the user begins to drag it.
  final ValueGetter<Rect>? placeOf;

  /// Called with the new place while the user drags it; null when it stays where
  /// it is.
  final ValueChanged<Rect>? onPlaceChanged;

  /// How small the user can make it; null when it has one size.
  final Size? minSize;

  /// Whether its bottom corner at the end is larger to the pointer, for the dots of
  /// a status bar.
  final bool hasGrip;

  /// What is below the title bar.
  final Widget child;

  @override
  State<WinXpFrame> createState() => _WinXpFrameState();
}

class _WinXpFrameState extends State<WinXpFrame> {
  // Where the window and the pointer were when it was pressed. Everything counts
  // from there: several moves can come in one frame, and a window that stops at
  // its smallest size or at an edge comes back under the pointer.
  Rect _place = Rect.zero;
  Offset _from = Offset.zero;

  void _press(DragStartDetails details) {
    _place = widget.placeOf!();
    _from = details.localPosition;
  }

  // Moves the sides that [x] and [y] name: -1 the left or the top one, 1 the right
  // or the bottom one. Without a side it moves the window.
  void _drag(DragUpdateDetails details, {int x = 0, int y = 0}) {
    final grid = WinXpGrid.of(context);
    final by = details.localPosition - _from;
    final dx = grid.round(by.dx) * grid.unit,
        dy = grid.round(by.dy) * grid.unit;
    final at = _place;
    final least = widget.minSize ?? at.size;
    final width = math.min(least.width, at.width);
    final height = math.min(least.height, at.height);
    widget.onPlaceChanged?.call(
      x == 0 && y == 0
          ? at.translate(dx, dy)
          : Rect.fromLTRB(
              x < 0 ? math.min(at.left + dx, at.right - width) : at.left,
              y < 0 ? math.min(at.top + dy, at.bottom - height) : at.top,
              x > 0 ? math.max(at.right + dx, at.left + width) : at.right,
              y > 0 ? math.max(at.bottom + dy, at.top + height) : at.bottom,
            ),
    );
  }

  static MouseCursor _cursor(int x, int y) => x == 0
      ? SystemMouseCursors.resizeUpDown
      : y == 0
      ? SystemMouseCursors.resizeLeftRight
      : x == y
      ? SystemMouseCursors.resizeUpLeftDownRight
      : SystemMouseCursors.resizeUpRightDownLeft;

  // The sides and the corners, for a mouse as thin as the edge that is drawn. A
  // finger has the corner at the end of the status bar.
  Iterable<Widget> _edges(int touch) sync* {
    final grid = WinXpGrid.of(context);
    final edge = grid.size(4), corner = grid.size(16);
    Widget zone(
      int x,
      int y, {
      double? left,
      double? top,
      double? right,
      double? bottom,
      double? width,
      double? height,
    }) => Positioned(
      left: left,
      top: top,
      right: right,
      bottom: bottom,
      width: width,
      height: height,
      child: MouseRegion(
        cursor: _cursor(x, y),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          dragStartBehavior: DragStartBehavior.down,
          onPanStart: _press,
          onPanUpdate: (details) => _drag(details, x: x, y: y),
        ),
      ),
    );
    if (widget.hasGrip) {
      final isRtl = Directionality.of(context) == TextDirection.rtl;
      final size = grid.size(math.max(16, touch));
      yield zone(
        isRtl ? -1 : 1,
        1,
        left: isRtl ? 0 : null,
        right: isRtl ? null : 0,
        bottom: 0,
        width: size,
        height: size,
      );
    }
    if (touch > 0) return;
    yield zone(-1, 0, left: 0, top: corner, bottom: corner, width: edge);
    yield zone(1, 0, right: 0, top: corner, bottom: corner, width: edge);
    yield zone(0, -1, left: corner, right: corner, top: 0, height: edge);
    yield zone(0, 1, left: corner, right: corner, bottom: 0, height: edge);
    for (final x in const [-1, 1]) {
      for (final y in const [-1, 1]) {
        for (final (width, height) in [(corner, edge), (edge, corner)]) {
          yield zone(
            x,
            y,
            left: x < 0 ? 0 : null,
            right: x > 0 ? 0 : null,
            top: y < 0 ? 0 : null,
            bottom: y > 0 ? 0 : null,
            width: width,
            height: height,
          );
        }
      }
    }
  }

  // A double click on the title is a press on the maximize button.
  VoidCallback? get _doubleTap {
    for (final button in widget.buttons) {
      if (button._sign == WinXpTitleSign.maximize ||
          button._sign == WinXpTitleSign.restore) {
        return button.onPressed;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final WinXpFrame(
      :title,
      :icon,
      :buttons,
      :isActive,
      :isDialog,
      :layers,
      :child,
    ) = widget;
    final moves = widget.onPlaceChanged != null;
    final resizes = moves && widget.minSize != null;
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final grid = WinXpGrid.of(context);
    final look = WinXpStyleOf(layers, const {});
    final shadow = grid.devicePixels.toDouble();
    final words = look
        .text(theme.textTheme.windowTitle)
        .copyWith(
          shadows: isActive
              ? [
                  Shadow(
                    color: winXpTitleShadow(c),
                    offset: Offset(shadow, shadow),
                  ),
                ]
              : null,
        );
    final times = winXpTimesOf(context, theme.textTheme.body);
    final line = winXpLineOf(context, words);
    final touch = grid.ceil(RawTapTargets.of(context).sizeOn().height);
    final edge = isDialog ? 3 : 4;
    final small = isDialog ? 29 : 30;
    final height = math.max(
      (touch > 0 ? small + 8 : small) * times,
      line + small - 16,
    );
    final side = (isDialog ? 5 : 6) * times;
    final box = WinXpTitleButton._size * times;
    final above = touch > 0 ? (height - box) ~/ 2 : side;
    final each = math.max(touch, box + 2 * times);
    final top = winXpTitleLook(c, isActive: isActive);
    final frame = winXpFrameLook(
      c,
      isActive: isActive,
      isDialog: isDialog,
      face: look.backgroundColor ?? c.face,
    );
    final bar = Semantics(
      header: true,
      namesRoute: isDialog ? true : null,
      child: SizedBox(
        height: grid.size(height),
        width: double.infinity,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (icon != null)
              winXpPadding(
                context,
                ExcludeSemantics(
                  child: winXpIcon(
                    context,
                    icon,
                    times: times,
                    color: isActive ? c.onTitle : c.onInactiveTitle,
                  ),
                ),
                start: 6,
                top: (height - 16 * times) ~/ 2,
              ),
            Expanded(
              child: winXpPadding(
                context,
                winXpLabel(
                  context,
                  title,
                  style: words,
                  color: isActive ? c.onTitle : c.onInactiveTitle,
                  alignment: AlignmentDirectional.topStart,
                ),
                start: icon == null ? 6 : 4,
                top: (height - line + 4) ~/ 2,
                end: 2 + side + buttons.length * each,
              ),
            ),
          ],
        ),
      ),
    );
    return WinXpActiveWindow(
      isActive: isActive,
      isResizable: resizes,
      child: WinXpPaint(
        painter: (canvas) => canvas
          ..surface(top, area: (x: 0, y: 0, w: canvas.width, h: height))
          ..surface(
            frame,
            area: (x: 0, y: height, w: canvas.width, h: canvas.height - height),
          ),
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            winXpPadding(
              context,
              child,
              start: edge,
              top: height,
              end: edge,
              bottom: edge,
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                dragStartBehavior: DragStartBehavior.down,
                onPanStart: moves ? _press : null,
                onPanUpdate: moves ? _drag : null,
                onDoubleTap: _doubleTap,
                child: bar,
              ),
            ),
            PositionedDirectional(
              top: 0,
              end: 0,
              child: winXpPadding(
                context,
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final button in buttons)
                      _ButtonRoom(
                        width: each,
                        height: math.max(touch, height),
                        top: above,
                        child: button,
                      ),
                  ],
                ),
                end: side,
              ),
            ),
            if (resizes) ..._edges(touch),
          ],
        ),
      ),
    );
  }
}

/// Whether the user works in the window round a widget now.
class WinXpActiveWindow extends InheritedWidget {
  /// Tells [child] whether its window is active.
  const WinXpActiveWindow({
    super.key,
    required this.isActive,
    this.isResizable = false,
    required super.child,
  });

  /// Whether it is the one the user works in.
  final bool isActive;

  /// Whether the user can change its size.
  final bool isResizable;

  /// Whether the window round [context] is active; true without one.
  static bool of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<WinXpActiveWindow>()
          ?.isActive ??
      true;

  /// Whether the window round [context] can change its size; false without one.
  static bool isResizableOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<WinXpActiveWindow>()
          ?.isResizable ??
      false;

  @override
  bool updateShouldNotify(WinXpActiveWindow oldWidget) =>
      isActive != oldWidget.isActive || isResizable != oldWidget.isResizable;
}

// The space of a title button, which is larger for a finger.
class _ButtonRoom extends StatelessWidget {
  const _ButtonRoom({
    required this.width,
    required this.height,
    required this.top,
    required this.child,
  });

  final int width, height, top;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final grid = WinXpGrid.of(context);
    return RawTapTargetPadding(
      minSize: Size(grid.size(width), grid.size(height)),
      alignment: AlignmentDirectional.topEnd,
      child: winXpPadding(context, child, top: top),
    );
  }
}
