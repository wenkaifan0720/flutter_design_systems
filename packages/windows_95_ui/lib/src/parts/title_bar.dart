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
import 'unroll.dart';
import 'window.dart';
import 'window_drag.dart';

// The picture on a title button.
enum _Sign { minimize, maximize, restore, help, close }

final Map<_Sign, (int, int, Win95Bitmap)> _signs = {
  _Sign.minimize: (4, 9, Win95Bitmap(const ['######', '######'])),
  _Sign.maximize: (
    3,
    2,
    Win95Bitmap(const [
      '#########',
      '#########',
      '#.......#',
      '#.......#',
      '#.......#',
      '#.......#',
      '#.......#',
      '#.......#',
      '#########',
    ]),
  ),
  _Sign.restore: (
    3,
    2,
    Win95Bitmap(const [
      '..######',
      '..######',
      '..#....#',
      '######.#',
      '######.#',
      '#....###',
      '#....#..',
      '#....#..',
      '######..',
    ]),
  ),
  _Sign.help: (
    5,
    2,
    Win95Bitmap(const [
      '.####.',
      '##..##',
      '##..##',
      '...##.',
      '..##..',
      '..##..',
      '......',
      '..##..',
      '..##..',
    ]),
  ),
  _Sign.close: (
    4,
    3,
    Win95Bitmap(const [
      '##....##',
      '.##..##.',
      '..####..',
      '...##...',
      '..####..',
      '.##..##.',
      '##....##',
    ]),
  ),
};

/// A small button at the end of the title bar of a [Win95Window] or a
/// [Win95Dialog].
///
/// It never takes the keyboard's focus.
///
/// ```dart
/// Win95TitleButton.close(onPressed: close)
/// ```
///
/// {@category Windows}
class Win95TitleButton extends StatelessWidget {
  /// Hides the window.
  const Win95TitleButton.minimize({
    super.key,
    required this.onPressed,
    this.semanticLabel,
  }) : _sign = _Sign.minimize;

  /// Makes the window as large as the screen.
  const Win95TitleButton.maximize({
    super.key,
    required this.onPressed,
    this.semanticLabel,
  }) : _sign = _Sign.maximize;

  /// Gives a maximized window the size it had.
  const Win95TitleButton.restore({
    super.key,
    required this.onPressed,
    this.semanticLabel,
  }) : _sign = _Sign.restore;

  /// Explains what is in the window.
  const Win95TitleButton.help({
    super.key,
    required this.onPressed,
    this.semanticLabel,
  }) : _sign = _Sign.help;

  /// Closes the window.
  const Win95TitleButton.close({
    super.key,
    required this.onPressed,
    this.semanticLabel,
  }) : _sign = _Sign.close;

  final _Sign _sign;

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  /// The name for a screen reader; null is "Close", "Minimize" and so on. Only
  /// "Close" is translated.
  final String? semanticLabel;

  /// The width and height, in pixels.
  static const (int, int) _size = (16, 14);

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final times = win95TimesOf(context, theme.textTheme.title);
    final (x, y, sign) = _signs[_sign]!;
    return ExcludeFocus(
      child: RawButton(
        onPressed: onPressed,
        semanticLabel:
            semanticLabel ??
            switch (_sign) {
              _Sign.close => RawWidgetsLocalizations.of(
                context,
              ).closeButtonLabel,
              _Sign.minimize => 'Minimize',
              _Sign.maximize => 'Maximize',
              _Sign.restore => 'Restore',
              _Sign.help => 'Help',
            },
        excludeSemantics: true,
        mouseCursor: SystemMouseCursors.basic,
        builder: (context, states, _) {
          final disabled = states.contains(WidgetState.disabled);
          final pressed = states.contains(WidgetState.pressed);
          return Win95Paint(
            size: (_size.$1 * times, _size.$2 * times),
            painter: (canvas) {
              final w = canvas.width, h = canvas.height;
              canvas.rect(0, 0, w, h, c.face);
              if (pressed) {
                canvas.edge(Win95Edge.pressed, c);
              } else {
                canvas.edge(Win95Edge.button, c);
              }
              final by = pressed ? 1 : 0;
              void draw(int by, Color color) => canvas.bitmap(
                sign,
                x * times + by,
                y * times + by,
                color,
                times: times,
              );
              if (disabled) draw(1, c.cut);
              draw(by, disabled ? c.disabledText : c.text);
            },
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
class Win95Frame extends StatefulWidget {
  /// A window with [title].
  const Win95Frame({
    super.key,
    required this.title,
    this.icon,
    this.buttons = const [],
    required this.isActive,
    required this.border,
    this.layers = const [],
    this.namesRoute = false,
    this.place,
    this.onPlaceChanged,
    this.isResizable = false,
    this.minSize = Size.zero,
    required this.child,
  });

  /// The title.
  final Widget title;

  /// The picture before the title, 16 pixels large.
  final Widget? icon;

  /// The buttons at the end of the title bar.
  final List<Win95TitleButton> buttons;

  /// Whether the user works in it now.
  final bool isActive;

  /// How wide its edge is, in pixels.
  final int border;

  /// The styles.
  final List<Win95Style?> layers;

  /// Whether the title is the name of the page for a screen reader.
  final bool namesRoute;

  /// As [Win95Window.place]; null finds it in the stack round it.
  final Rect? place;

  /// As [Win95Window.onPlaceChanged].
  final ValueChanged<Rect>? onPlaceChanged;

  /// As [Win95Window.isResizable].
  final bool isResizable;

  /// As [Win95Window.minSize].
  final Size minSize;

  /// What is below the title bar.
  final Widget child;

  @override
  State<Win95Frame> createState() => Win95FrameState();
}

/// The state of a [Win95Frame], which its [Win95WindowHandle]s drag.
class Win95FrameState extends State<Win95Frame> {
  final OverlayPortalController _outline = OverlayPortalController(
    debugLabel: 'Win95Frame outline',
  );
  Win95WindowDrag? _drag;

  void _start(DragStartDetails details, [Win95WindowEdge? edge]) {
    final grid = Win95Grid.of(context);
    final Win95Frame(:minSize) = widget;
    setState(
      () => _drag = Win95WindowDrag(
        context.findRenderObject()! as RenderBox,
        details.globalPosition,
        grid: grid,
        edge: edge,
        place: widget.place,
        least: Size(grid.size(minSize.width), grid.size(minSize.height)),
      ),
    );
    _outline.show();
  }

  void _update(DragUpdateDetails details) =>
      setState(() => _drag!.follow(details.globalPosition));

  void _end(DragEndDetails details) {
    _outline.hide();
    final drag = _drag!;
    if (!drag.hasMoved) return;
    widget.onPlaceChanged?.call(drag.place);
  }

  // A double click on the title is a press on the maximize button.
  VoidCallback? get _doubleTap {
    for (final button in widget.buttons) {
      if (button._sign == _Sign.maximize || button._sign == _Sign.restore) {
        return button.onPressed;
      }
    }
    return null;
  }

  // How many pixels the buttons take at the end of the title bar, up to the
  // first one.
  static int _room(List<Win95TitleButton> buttons, int times, int touch) {
    var room = 0;
    for (final button in buttons) {
      room += math.max(touch, (16 + _gap(button)) * times);
    }
    return room;
  }

  // The space after a button: the close button and the one before it stand
  // alone.
  static int _gap(Win95TitleButton button) =>
      button._sign == _Sign.minimize ? 0 : 2;

  @override
  Widget build(BuildContext context) {
    final Win95Frame(
      :title,
      :icon,
      :buttons,
      :isActive,
      :border,
      :layers,
      :onPlaceChanged,
    ) = widget;
    final moves = onPlaceChanged != null;
    final resizes = moves && widget.isResizable;
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final look = Win95StyleOf(layers, const {});
    final words = look.text(theme.textTheme.title);
    final times = win95TimesOf(context, words);
    final line = win95LineOf(context, words);
    final touch = grid.ceil(RawTapTargets.of(context).sizeOn().height);
    final height = math.max((touch > 0 ? 26 : 18) * times, line + 5);
    final above = (height - 14 * times) ~/ 2;
    final room = _room(buttons, times, touch);
    final bar = Semantics(
      header: true,
      namesRoute: widget.namesRoute ? true : null,
      child: Win95Paint(
        painter: (canvas) => win95TitleGround(
          canvas,
          isActive ? c.title : c.inactiveTitle,
          switch ((win95IsLate(context), isActive)) {
            (true, true) => c.titleEnd,
            (true, false) => c.inactiveTitleEnd,
            (false, true) => c.title,
            (false, false) => c.inactiveTitle,
          },
          canvas.width - 18 * times * buttons.length,
        ),
        child: SizedBox(
          height: grid.size(height),
          width: double.infinity,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (icon != null)
                win95Padding(
                  context,
                  ExcludeSemantics(
                    child: win95Icon(context, icon, times: times),
                  ),
                  start: touch > 0 ? 5 : 2,
                  top: (height - 16 * times) ~/ 2,
                ),
              Expanded(
                child: win95Padding(
                  context,
                  win95Label(
                    context,
                    title,
                    style: words,
                    color: isActive ? c.onTitle : c.onInactiveTitle,
                    alignment: AlignmentDirectional.topStart,
                  ),
                  start: touch > 0 ? 6 : 2,
                  top: (height - line - 1) ~/ 2,
                  end: 2 + room,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    final moving = !moves
        ? bar
        : OverlayPortal(
            controller: _outline,
            overlayChildBuilder: _buildOutline,
            child: bar,
          );
    final content = Padding(
      padding: EdgeInsets.all(grid.size(border)),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          if (resizes)
            // Its content never lets a press through to the edges.
            const Positioned.fill(
              child: MetaData(behavior: HitTestBehavior.opaque),
            ),
          win95Padding(
            context,
            Win95ActiveWindow(
              isActive: isActive,
              resizes: resizes ? this : null,
              child: widget.child,
            ),
            top: height + 1,
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              dragStartBehavior: DragStartBehavior.down,
              onPanStart: moves ? _start : null,
              onPanUpdate: moves ? _update : null,
              onPanEnd: moves ? _end : null,
              onPanCancel: moves ? _outline.hide : null,
              onDoubleTap: _doubleTap,
              child: moving,
            ),
          ),
          PositionedDirectional(
            top: 0,
            end: 0,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final button in buttons)
                  _ButtonRoom(
                    width: math.max(touch, (16 + _gap(button)) * times),
                    height: math.max(touch, height),
                    top: above,
                    end: _gap(button) * times,
                    child: button,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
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
          ..edge(Win95Edge.window, c);
      },
      child: !resizes
          ? content
          : Stack(
              fit: StackFit.passthrough,
              children: [
                ...Win95WindowHandle._round(this, grid),
                // In front of the corners, which are larger than the edges.
                content,
              ],
            ),
    );
  }

  // The frame that follows the pointer while the window stays.
  Widget _buildOutline(BuildContext context) {
    final overlay =
        Overlay.of(this.context).context.findRenderObject()! as RenderBox;
    final drag = _drag!;
    return Positioned.fill(
      // The pointer keeps its shape wherever it goes.
      child: MouseRegion(
        cursor: Win95WindowHandle.cursorOf(drag.edge),
        child: Stack(
          children: [
            Positioned.fromRect(
              rect: drag.placeIn(overlay),
              child: Win95GridScope(
                grid: Win95Grid.of(this.context),
                child: Win95Paint(
                  painter: (canvas) {
                    // The opposite of what is behind it, to be seen on everything.
                    canvas.canvas.saveLayer(
                      null,
                      Paint()..blendMode = BlendMode.difference,
                    );
                    final w = canvas.width, h = canvas.height;
                    const white = Color(0xFFFFFFFF);
                    if (widget.border < 4) {
                      canvas.dots(0, 0, w, h, white);
                    } else {
                      const clear = Color(0x00000000);
                      canvas
                        ..chequer(0, 0, w, 4, white, clear)
                        ..chequer(0, h - 4, w, 4, white, clear)
                        ..chequer(0, 4, 4, h - 8, white, clear)
                        ..chequer(w - 4, 4, 4, h - 8, white, clear);
                    }
                    canvas.canvas.restore();
                  },
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A part of a window that changes its size: an edge, a corner or the grip of a
/// status bar.
class Win95WindowHandle extends StatelessWidget {
  /// Changes the size of [window] at [edge].
  const Win95WindowHandle(this.window, this.edge, {super.key});

  /// The window.
  final Win95FrameState window;

  /// The edges that follow the pointer.
  final Win95WindowEdge edge;

  /// The pointer over an [edge], or over a title bar without one.
  static MouseCursor cursorOf(Win95WindowEdge? edge) => switch (edge) {
    null => SystemMouseCursors.basic,
    (x: 0, y: _) => SystemMouseCursors.resizeUpDown,
    (x: _, y: 0) => SystemMouseCursors.resizeLeftRight,
    (:final x, :final y) when x == y =>
      SystemMouseCursors.resizeUpLeftDownRight,
    _ => SystemMouseCursors.resizeUpRightDownLeft,
  };

  // All round a window, the corners over the edges.
  static List<Widget> _round(Win95FrameState window, Win95Grid grid) {
    final side = grid.size(window.widget.border), corner = grid.size(22);
    return [
      for (final x in const [-1, 1])
        Positioned(
          left: x < 0 ? 0 : null,
          right: x > 0 ? 0 : null,
          top: 0,
          bottom: 0,
          width: side,
          child: Win95WindowHandle(window, (x: x, y: 0)),
        ),
      for (final y in const [-1, 1]) ...[
        Positioned(
          left: 0,
          right: 0,
          top: y < 0 ? 0 : null,
          bottom: y > 0 ? 0 : null,
          height: side,
          child: Win95WindowHandle(window, (x: 0, y: y)),
        ),
        for (final x in const [-1, 1])
          Positioned(
            left: x < 0 ? 0 : null,
            right: x > 0 ? 0 : null,
            top: y < 0 ? 0 : null,
            bottom: y > 0 ? 0 : null,
            width: corner,
            height: corner,
            child: Win95WindowHandle(window, (x: x, y: y)),
          ),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) => MouseRegion(
    cursor: cursorOf(edge),
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      dragStartBehavior: DragStartBehavior.down,
      onPanStart: (details) => window._start(details, edge),
      onPanUpdate: window._update,
      onPanEnd: window._end,
      onPanCancel: window._outline.hide,
    ),
  );
}

/// Whether the user works in the window round a widget now.
class Win95ActiveWindow extends InheritedWidget {
  /// Tells [child] whether its window is active.
  const Win95ActiveWindow({
    super.key,
    required this.isActive,
    this.resizes,
    required super.child,
  });

  /// Whether it is the one the user works in.
  final bool isActive;

  /// The window, when the user can change its size.
  final Win95FrameState? resizes;

  /// Whether the window round [context] is active; true without one.
  static bool of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<Win95ActiveWindow>()
          ?.isActive ??
      true;

  /// The window round [context] when the user can change its size, or null.
  static Win95FrameState? resizesOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Win95ActiveWindow>()?.resizes;

  @override
  bool updateShouldNotify(Win95ActiveWindow oldWidget) =>
      isActive != oldWidget.isActive || resizes != oldWidget.resizes;
}

// The space of a title button, which is larger for a finger.
class _ButtonRoom extends StatelessWidget {
  const _ButtonRoom({
    required this.width,
    required this.height,
    required this.top,
    required this.end,
    required this.child,
  });

  final int width, height, top, end;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final grid = Win95Grid.of(context);
    return RawTapTargetPadding(
      minSize: Size(grid.size(width), grid.size(height)),
      alignment: AlignmentDirectional.topEnd,
      child: win95Padding(context, child, top: top, end: end),
    );
  }
}

/// Fills a title bar [from] one colour [to] the other, which begins [end] pixels
/// from the start, with the steps of a display of whole colours.
void win95TitleGround(Win95Canvas canvas, Color from, Color to, int end) {
  int channel(double a, double b, int x) {
    final start = (a * 255).round(), last = (b * 255).round();
    if (x > end || end <= 0) return last;
    final step = ((last - start) * 0x10000 / (end + 1)).floor();
    return (start + x * step / 0x10000).floor();
  }

  Color at(int x) => Color.fromARGB(
    255,
    channel(from.r, to.r, x),
    channel(from.g, to.g, x),
    channel(from.b, to.b, x),
  );
  var first = 0, color = at(0);
  for (var x = 1; x <= canvas.width; x++) {
    final next = x == canvas.width ? null : at(x);
    if (next == color) continue;
    canvas.rect(first, 0, x - first, canvas.height, color);
    if (next == null) return;
    (first, color) = (x, next);
  }
}
