import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../paint/canvas.dart';
import '../paint/gel.dart';
import '../paint/gels.dart';
import '../paint/ground.dart';
import '../paint/window_light.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'defaults.dart';
import 'window_drag.dart';

/// A window with a title bar, filling the space it gets.
///
/// Use it for an app or a part of one that stands on a desktop. A question about
/// what is in it belongs in a sheet, and one about the whole app in a
/// dialog.
///
/// Put several in a [Stack], each at the place that your app keeps for it. The
/// user drags one by its title bar and changes its size at its lower corner:
///
/// ```dart
/// Stack(
///   children: [
///     Positioned.fromRect(
///       rect: place,
///       child: MacOsXWindow(
///         title: const Text('Notes'),
///         place: place,
///         onPlaceChanged: (now) => setState(() => place = now),
///         child: const NoteList(),
///       ),
///     ),
///   ],
/// )
/// ```
///
/// Of its three round buttons, one without a callback has no colour; without any
/// callback there are none. A [toolbar] can be hidden with the pill at the other
/// end of the title bar.
///
/// ```dart
/// MacOsXWindow(
///   title: const Text('Notes'),
///   onClose: close,
///   onMinimize: minimize,
///   onZoom: zoom,
///   toolbar: MacOsXToolbar(items: items),
///   child: const NoteList(),
/// )
/// ```
///
/// {@category Windows}
class MacOsXWindow extends StatelessWidget {
  /// A window with [title] round [child].
  const MacOsXWindow({
    super.key,
    required this.title,
    this.icon,
    this.onClose,
    this.onMinimize,
    this.onZoom,
    this.isActive,
    this.place,
    this.onPlaceChanged,
    this.isResizable = true,
    this.minSize = const Size(160, 120),
    this.toolbar,
    this.style,
    required this.child,
  }) : assert(
         onPlaceChanged == null || place != null,
         'A window that can be moved needs its place.',
       );

  /// The title, usually a [Text].
  final Widget title;

  /// A picture before the title, 16 pixels large, such as that of the file which
  /// it shows.
  final Widget? icon;

  /// Called when the red button is pressed.
  final VoidCallback? onClose;

  /// Called when the yellow button or the title bar is pressed, the bar twice.
  final VoidCallback? onMinimize;

  /// Called when the green button is pressed, which makes the window as large as
  /// its content needs, or gives it the size it had.
  final VoidCallback? onZoom;

  /// Whether the user works in it. It loses its colours otherwise, and the desktop
  /// shows through its title bar. Null asks the route: it isn't active under a
  /// dialog.
  final bool? isActive;

  /// Where it is, the same as in the [Positioned] round it.
  final Rect? place;

  /// Called again and again with the new place while the user drags it by its title
  /// bar, or by its lower corner to change its size; null when it stays where it
  /// is.
  ///
  /// You can store a place that you limit, such as to keep the window on the
  /// screen. It meets the pointer again when that comes back.
  final ValueChanged<Rect>? onPlaceChanged;

  /// Whether the user can change its size, and not only move it.
  final bool isResizable;

  /// The smallest size that the user can give it. Leave room for its bars.
  final Size minSize;

  /// The commands below the title bar, usually a [MacOsXToolbar].
  final Widget? toolbar;

  /// Its style, over [MacOsXThemeData.windowStyle].
  ///
  /// Uses only `foregroundColor` and `textStyle`, both for the title.
  final MacOsXStyle? style;

  /// The content, on stripes.
  final Widget child;

  @override
  Widget build(BuildContext context) => MetaData(
    // A press on it never reaches a window behind it.
    behavior: HitTestBehavior.opaque,
    child: MacOsXFrame(
      title: title,
      icon: icon,
      buttons: onClose == null && onMinimize == null && onZoom == null
          ? null
          : (close: onClose, minimize: onMinimize, zoom: onZoom),
      isActive: isActive ?? ModalRoute.isCurrentOf(context) ?? true,
      place: place,
      onPlaceChanged: onPlaceChanged,
      isResizable: isResizable,
      minSize: minSize,
      toolbar: toolbar,
      layers: [style, MacOsXTheme.of(context).windowStyle],
      child: MacOsXDefaults(child: child),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        FlagProperty(
          'isActive',
          value: isActive,
          ifTrue: 'active',
          ifFalse: 'inactive',
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onClose', onClose))
      ..add(ObjectFlagProperty<VoidCallback>.has('onMinimize', onMinimize))
      ..add(ObjectFlagProperty<VoidCallback>.has('onZoom', onZoom))
      ..add(DiagnosticsProperty<Rect>('place', place, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<Rect>>.has(
          'onPlaceChanged',
          onPlaceChanged,
        ),
      )
      ..add(
        FlagProperty(
          'isResizable',
          value: isResizable,
          ifFalse: 'not resizable',
        ),
      )
      ..add(
        DiagnosticsProperty<Size>(
          'minSize',
          minSize,
          defaultValue: const Size(160, 120),
        ),
      )
      ..add(
        DiagnosticsProperty<MacOsXStyle>('style', style, defaultValue: null),
      );
  }
}

/// What the three round buttons of a window do; null for one that does nothing.
typedef MacOsXWindowButtons = ({
  VoidCallback? close,
  VoidCallback? minimize,
  VoidCallback? zoom,
});

/// The title bar, the shadow and the stripes of a window, round [child].
class MacOsXFrame extends StatefulWidget {
  /// A window with [title].
  const MacOsXFrame({
    super.key,
    this.title,
    this.icon,
    this.buttons,
    required this.isActive,
    this.place,
    this.onPlaceChanged,
    this.isResizable = false,
    this.minSize = Size.zero,
    this.toolbar,
    this.layers = const [],
    this.fills = true,
    required this.child,
  });

  /// The title; null for an empty title bar.
  final Widget? title;

  /// The picture before the title, 16 pixels large.
  final Widget? icon;

  /// The round buttons; null for none.
  final MacOsXWindowButtons? buttons;

  /// Whether the user works in it now.
  final bool isActive;

  /// As [MacOsXWindow.place]; null finds it in the stack round it.
  final Rect? place;

  /// As [MacOsXWindow.onPlaceChanged].
  final ValueChanged<Rect>? onPlaceChanged;

  /// As [MacOsXWindow.isResizable].
  final bool isResizable;

  /// As [MacOsXWindow.minSize].
  final Size minSize;

  /// What is below the title bar and can be hidden.
  final Widget? toolbar;

  /// The styles.
  final List<MacOsXStyle?> layers;

  /// Whether it is as high as it can be, and not as its content.
  final bool fills;

  /// What is below the bars.
  final Widget child;

  /// The shadow of a window the user works in.
  static const MacOsXShadow shadow = MacOsXShadow([
    (alpha: .144, down: 13.6, soft: 2.48, radius: 4.7),
    (alpha: .756, down: 6.6, soft: 3.76, radius: 13.1),
  ]);

  /// The shadow of a window behind another one.
  static const MacOsXShadow shadowBehind = MacOsXShadow([
    (alpha: .82, down: 3.12, soft: 1.69, radius: 5.2),
  ]);

  /// The height of a title bar at [context].
  static double barOf(BuildContext context, List<MacOsXStyle?> layers) {
    final scale = macOsXScaleOf(context, _wordsOf(context, layers));
    return MacOsXTheme.isTouched(context)
        ? math.max(40, 22 * scale)
        : 22 * scale;
  }

  static TextStyle _wordsOf(BuildContext context, List<MacOsXStyle?> layers) =>
      MacOsXTheme.of(context).textTheme.body
          .merge(RawStyleOf(layers, const {}).textStyle);

  /// The window round [context], or null.
  static MacOsXFrameState? maybeOf(BuildContext context) =>
      context.findAncestorStateOfType<MacOsXFrameState>();

  @override
  State<MacOsXFrame> createState() => MacOsXFrameState();
}

/// The state of a [MacOsXFrame], which a sheet hangs from.
class MacOsXFrameState extends State<MacOsXFrame> {
  bool _showsToolbar = true;
  // The sheets that hang from it.
  int _sheets = 0;
  late MacOsXWindowDrag _drag;

  void _startDrag(DragStartDetails details) => _drag = MacOsXWindowDrag(
    context.findRenderObject()! as RenderBox,
    details.globalPosition,
    place: widget.place,
  );

  void _move(DragUpdateDetails details) =>
      widget.onPlaceChanged!(_drag.moved(details.globalPosition));

  void _resize(DragUpdateDetails details) => widget.onPlaceChanged!(
    _drag.resized(
      details.globalPosition,
      isLeft: Directionality.of(context) == TextDirection.rtl,
      least: widget.minSize,
    ),
  );

  /// The height of the title bar.
  double get bar => MacOsXFrame.barOf(context, widget.layers);

  final GlobalKey _grip = GlobalKey();

  /// Where the grip at its corner is in [box], which is in it; null when it has
  /// none. A scroll bar ends above it.
  Rect? gripIn(RenderBox box) {
    final grip = _grip.currentContext?.findRenderObject();
    if (grip is! RenderBox || !grip.hasSize || !grip.attached) return null;
    return MatrixUtils.transformRect(
      box.getTransformTo(null)..invert(),
      MatrixUtils.transformRect(grip.getTransformTo(null), grip.paintBounds),
    );
  }

  /// Where it is below its title bar, in the overlay of [context].
  Rect? place(BuildContext context) {
    final box = this.context.findRenderObject();
    final overlay = Overlay.of(context).context.findRenderObject();
    if (!mounted || box is! RenderBox || !box.hasSize) return null;
    final at = box.localToGlobal(Offset.zero, ancestor: overlay);
    return Rect.fromLTRB(
      at.dx,
      at.dy + bar,
      at.dx + box.size.width,
      at.dy + box.size.height,
    );
  }

  /// Keeps the title as it is until the sheet is [closed]. What is in the window
  /// loses its colours, and it can't be closed.
  Future<void> hold(Future<Object?> closed) async {
    setState(() => _sheets++);
    await closed;
    if (mounted) setState(() => _sheets--);
  }

  @override
  Widget build(BuildContext context) {
    final MacOsXFrame(:icon, :layers, :onPlaceChanged, :title, :toolbar) =
        widget;
    final held = _sheets > 0;
    final isActive = widget.isActive || held;
    final buttons = widget.buttons == null || !held
        ? widget.buttons
        : (
            close: null,
            minimize: widget.buttons!.minimize,
            zoom: widget.buttons!.zoom,
          );
    final c = MacOsXTheme.of(context).colors;
    final look = RawStyleOf(layers, const {});
    final words = MacOsXFrame._wordsOf(context, layers);
    final scale = macOsXScaleOf(context, words);
    final line = macOsXLineOf(context, words);
    final titleBar = MacOsXPaint(
      minSize: Size(0, bar),
      painter: (canvas) {
        final width = canvas.size.width, height = canvas.size.height;
        canvas
          ..gel(
            0,
            0,
            width,
            height,
            MacOsXGelLook(
              MacOsXGels.title,
              opacity: isActive ? 1 : .75,
              cut: true,
            ),
          )
          ..rect(
            0,
            height - 1,
            width,
            1,
            canvas.either(const Color(0xFF808080), const Color(0xFF0C0C0E)),
          );
      },
      child: SizedBox(
        height: bar,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Behind the buttons, which would wait for a second press otherwise.
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              dragStartBehavior: DragStartBehavior.down,
              onPanStart: onPlaceChanged == null ? null : _startDrag,
              onPanUpdate: onPlaceChanged == null ? null : _move,
              onDoubleTap: buttons?.minimize,
            ),
            NavigationToolbar(
              middleSpacing: 6,
              leading: buttons == null
                  ? null
                  : _Buttons(buttons, scale: scale, isActive: isActive),
              middle: title == null
                  ? null
                  : IgnorePointer(
                      child: Semantics(
                        header: true,
                        child: Padding(
                          // The words stand a little above the middle.
                          padding: EdgeInsets.only(
                            bottom: math.max(0, (bar - line) / 2 - 2 * scale),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 3,
                            children: [
                              if (icon != null)
                                ExcludeSemantics(
                                  child: Opacity(
                                    opacity: isActive ? 1 : .5,
                                    child: SizedBox.square(
                                      dimension: 16 * scale,
                                      child: FittedBox(child: icon),
                                    ),
                                  ),
                                ),
                              Flexible(
                                child: macOsXLabel(
                                  title,
                                  style: words,
                                  color: macOsXInk(
                                    look.foregroundColor ?? c.text,
                                    disabled: !isActive,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
              trailing: toolbar == null
                  ? null
                  : _Pill(
                      scale: scale,
                      isActive: isActive,
                      onPressed: () =>
                          setState(() => _showsToolbar = !_showsToolbar),
                    ),
            ),
          ],
        ),
      ),
    );
    // The stripes count from the top of the window.
    final from = bar.round() % c.ground.length;
    final page = MacOsXStripes(
      colors: [...c.ground.skip(from), ...c.ground.take(from)],
      child: MacOsXWindowLight(
        isActive: isActive && !held,
        child: onPlaceChanged == null || !widget.isResizable
            ? widget.child
            : Stack(
                fit: StackFit.passthrough,
                children: [
                  widget.child,
                  PositionedDirectional(
                    end: 0,
                    bottom: 0,
                    child: _Grip(
                      key: _grip,
                      onStart: _startDrag,
                      onUpdate: _resize,
                    ),
                  ),
                ],
              ),
      ),
    );
    return MacOsXPaint(
      painter: (canvas) => canvas.shadow(
        0,
        0,
        canvas.size.width,
        canvas.size.height,
        isActive ? MacOsXFrame.shadow : MacOsXFrame.shadowBehind,
      ),
      child: Column(
        mainAxisSize: widget.fills ? MainAxisSize.max : MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          titleBar,
          if (toolbar != null)
            MacOsXWindowLight(
              isActive: isActive && !held,
              child: _Slide(isShown: _showsToolbar, child: toolbar),
            ),
          if (widget.fills) Expanded(child: page) else Flexible(child: page),
        ],
      ),
    );
  }
}

// The tool bar, which slides out from under the title bar.
class _Slide extends StatelessWidget {
  const _Slide({required this.isShown, required this.child});

  final bool isShown;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: isShown ? 1 : 0),
    duration: RawMotionPolicy.of(context).reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 250),
    curve: Curves.easeInOutSine,
    builder: (context, shown, child) => shown == 0
        ? const SizedBox()
        : ClipRect(
            child: Align(
              alignment: Alignment.bottomCenter,
              heightFactor: shown,
              child: child,
            ),
          ),
    child: child,
  );
}

enum _Sign { close, minimize, zoom }

// The three round buttons. The pointer over one of them shows the signs of all.
class _Buttons extends StatefulWidget {
  const _Buttons(this.buttons, {required this.scale, required this.isActive});

  final MacOsXWindowButtons buttons;
  final double scale;
  final bool isActive;

  @override
  State<_Buttons> createState() => _ButtonsState();
}

class _ButtonsState extends State<_Buttons> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final buttons = widget.buttons;
    return MouseRegion(
      opaque: false,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Padding(
        padding: EdgeInsetsDirectional.only(start: 4 * widget.scale),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _button(_Sign.close, buttons.close),
            _button(_Sign.minimize, buttons.minimize),
            _button(_Sign.zoom, buttons.zoom),
          ],
        ),
      ),
    );
  }

  Widget _button(_Sign sign, VoidCallback? onPressed) {
    final scale = widget.scale;
    final touched = MacOsXTheme.isTouched(context);
    return ExcludeFocus(
      child: RawButton(
        onPressed: onPressed,
        semanticLabel: switch (sign) {
          _Sign.close => RawWidgetsLocalizations.of(context).closeButtonLabel,
          _Sign.minimize => 'Minimize',
          _Sign.zoom => 'Zoom',
        },
        excludeSemantics: true,
        mouseCursor: SystemMouseCursors.basic,
        builder: (context, states, _) {
          final pressed = states.contains(WidgetState.pressed);
          // In a window behind, they have their colours under the pointer.
          final lit = widget.isActive || _hovered;
          return MacOsXPaint(
            minSize: Size(touched ? 40 : 22 * scale, touched ? 40 : 20 * scale),
            painter: (canvas) {
              final x = ((canvas.size.width - 13 * scale) / 2).roundToDouble();
              final y = touched
                  ? (canvas.size.height - 14 * scale) / 2 - scale
                  : 3 * scale;
              final gel = switch (sign) {
                _ when !lit => MacOsXGels.buttonBehind,
                _ when onPressed == null => MacOsXGels.noButton,
                _Sign.close => MacOsXGels.close,
                _Sign.minimize => MacOsXGels.minimize,
                _Sign.zoom => MacOsXGels.zoom,
              };
              canvas.gel(
                x,
                y,
                13 * scale,
                14 * scale,
                MacOsXGelLook(pressed ? gel.held : gel, scale: scale),
              );
              if (!_hovered || onPressed == null) return;
              _draw(canvas, sign, x, y);
            },
          );
        },
      ),
    );
  }

  void _draw(MacOsXCanvas canvas, _Sign sign, double x, double y) {
    final scale = widget.scale;
    const ink = Color(0x80000000);
    void bar(double left, double top, double width, double height) =>
        canvas.rect(
          x + left * scale,
          y + top * scale,
          width * scale,
          height * scale,
          ink,
        );
    switch (sign) {
      case _Sign.minimize:
        bar(3, 6, 7, 2);
      case _Sign.zoom:
        bar(3, 6, 7, 2);
        bar(5.5, 3, 2, 3);
        bar(5.5, 8, 2, 3);
      case _Sign.close:
        Offset at(double a, double b) => Offset(x + a * scale, y + b * scale);
        canvas.fill(
          Path.combine(
            PathOperation.union,
            macOsXStroke([at(3.5, 4), at(9.5, 10)], 2 * scale),
            macOsXStroke([at(9.5, 4), at(3.5, 10)], 2 * scale),
          ),
          ink,
        );
    }
  }
}

// The button that shows and hides the tool bar.
class _Pill extends StatelessWidget {
  const _Pill({
    required this.scale,
    required this.isActive,
    required this.onPressed,
  });

  final double scale;
  final bool isActive;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final touched = MacOsXTheme.isTouched(context);
    return ExcludeFocus(
      child: RawButton(
        onPressed: onPressed,
        semanticLabel: 'Toolbar',
        excludeSemantics: true,
        mouseCursor: SystemMouseCursors.basic,
        builder: (context, states, _) => MacOsXPaint(
          minSize: Size(touched ? 48 : 38 * scale, touched ? 40 : 20 * scale),
          painter: (canvas) {
            final y = touched
                ? (canvas.size.height - 10 * scale) / 2 - scale
                : 5.0;
            final gel = states.contains(WidgetState.pressed)
                ? MacOsXGels.pillPressed
                : isActive
                ? MacOsXGels.pill
                : MacOsXGels.pillBehind;
            canvas.gel(
              canvas.size.width - 28 * scale,
              y * (touched ? 1 : scale),
              18 * scale,
              10 * scale,
              MacOsXGelLook(gel, scale: scale),
            );
          },
        ),
      ),
    );
  }
}

// The corner that changes the size.
class _Grip extends StatelessWidget {
  const _Grip({super.key, required this.onStart, required this.onUpdate});

  final GestureDragStartCallback onStart;
  final GestureDragUpdateCallback onUpdate;

  @override
  Widget build(BuildContext context) {
    final touched = MacOsXTheme.isTouched(context);
    return MouseRegion(
      cursor: SystemMouseCursors.basic,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        dragStartBehavior: DragStartBehavior.down,
        onPanStart: onStart,
        onPanUpdate: onUpdate,
        child: MacOsXPaint(
          minSize: Size.square(touched ? 40 : 15),
          painter: (canvas) {
            final right = canvas.size.width, foot = canvas.size.height;
            for (final from in const [3.0, 7.0, 11.0]) {
              canvas.fill(
                macOsXStroke([
                  Offset(right - 15 + from, foot - 2),
                  Offset(right - 2, foot - 15 + from),
                ], 1),
                const Color(0xFF818181),
              );
            }
          },
        ),
      ),
    );
  }
}
