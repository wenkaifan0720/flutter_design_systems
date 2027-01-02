import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'outlines.dart';
import 'title_layout.dart';
import 'window_scope.dart';

/// What a [MacOs9Frame] stands round.
enum MacOs9FrameKind {
  /// A window with a frame on all sides.
  window,

  /// A dialog, whose content reaches to its sides.
  dialog,

  /// A dialog with a red frame.
  alert,
}

/// The frame and the title bar of a window, a dialog or an alert, with the shadow
/// of 1 pixel.
class MacOs9Frame extends StatefulWidget {
  /// The frame round [child].
  const MacOs9Frame({
    super.key,
    this.kind = MacOs9FrameKind.window,
    this.title,
    this.icon,
    this.isActive = true,
    this.onClose,
    this.onZoom,
    this.zoomLabel,
    this.isCollapsed = false,
    this.onCollapsedChanged,
    this.namesRoute = false,
    this.isCard = false,
    this.placeOf,
    this.onPlaceChanged,
    this.minSize,
    this.layers = const [],
    required this.child,
  });

  /// What it is round.
  final MacOs9FrameKind kind;

  /// The title.
  final Widget? title;

  /// The picture before the title, 16 pixels large.
  final Widget? icon;

  /// Whether the user works in it now.
  final bool isActive;

  /// As [MacOs9Window.onClose].
  final VoidCallback? onClose;

  /// As [MacOs9Window.onZoom].
  final VoidCallback? onZoom;

  /// As [MacOs9Window.zoomLabel].
  final String? zoomLabel;

  /// As [MacOs9Window.isCollapsed].
  final bool isCollapsed;

  /// As [MacOs9Window.onCollapsedChanged].
  final ValueChanged<bool>? onCollapsedChanged;

  /// Whether the title is the name of the page for a screen reader.
  final bool namesRoute;

  /// Whether it stands in a page, with more room for its title.
  final bool isCard;

  /// Where the window is, asked as the user begins to drag it.
  final ValueGetter<Rect>? placeOf;

  /// As [MacOs9Window.onPlaceChanged].
  final ValueChanged<Rect>? onPlaceChanged;

  /// As [MacOs9Window.minSize]; null when the user can't change the size.
  final Size? minSize;

  /// The styles.
  final List<MacOs9Style?> layers;

  /// What is below the title.
  final Widget child;

  @override
  State<MacOs9Frame> createState() => _MacOs9FrameState();
}

class _MacOs9FrameState extends State<MacOs9Frame> {
  final OverlayPortalController _outline = OverlayPortalController(
    debugLabel: 'MacOs9Frame outline',
  );

  // What the pointer does, where it began, and how far it went.
  bool _resizes = false;
  Offset _from = Offset.zero, _by = Offset.zero;

  // The height of the title, in pixels.
  int _title = 22;

  void _start(Offset from, {required bool resizes}) {
    setState(() {
      _resizes = resizes;
      _from = from;
      _by = Offset.zero;
    });
    _outline.show();
  }

  void _update(DragUpdateDetails details) =>
      setState(() => _by = details.localPosition - _from);

  void _cancel() {
    if (_outline.isShowing) _outline.hide();
  }

  void _end(DragEndDetails details) {
    _cancel();
    final place = widget.placeOf!();
    final to = _outlineOf(place);
    if (to != place) widget.onPlaceChanged?.call(to);
  }

  // Where the outline of a window at [place] is now, in whole pixels.
  Rect _outlineOf(Rect place) {
    final grid = MacOs9Grid.of(context);
    double whole(double extent) => grid.round(extent) * grid.unit;
    final by = Offset(whole(_by.dx), whole(_by.dy));
    if (!_resizes) return place.shift(by);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final least = widget.minSize!;
    final width = math.max(
      grid.size(grid.ceil(least.width)),
      place.width + by.dx * (isRtl ? -1 : 1),
    );
    return Rect.fromLTWH(
      isRtl ? place.right - width : place.left,
      place.top,
      width,
      math.max(
        grid.size(math.max(grid.ceil(least.height), _title + 30)),
        place.height + by.dy,
      ),
    );
  }

  Widget _buildOutline(BuildContext context) {
    final window = this.context.findRenderObject()! as RenderBox;
    final overlay =
        Overlay.of(this.context).context.findRenderObject()! as RenderBox;
    final grid = MacOs9Grid.of(this.context);
    final to = _outlineOf(
      window.localToGlobal(Offset.zero, ancestor: overlay) & window.size,
    );
    return _resizes
        ? MacOs9Outlines.lines(to, grid: grid, title: _title)
        : MacOs9Outlines.bands([to], grid: grid);
  }

  @override
  Widget build(BuildContext context) {
    final MacOs9Frame(
      :kind,
      :isActive,
      :isCollapsed,
      :onClose,
      :onZoom,
      :onCollapsedChanged,
    ) = widget;
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final look = MacOs9StyleOf(widget.layers, {
      if (!isActive) WidgetState.disabled,
    });
    final words = look.text(theme.textTheme.body);
    final times = macOs9TimesOf(context, words);
    final line = macOs9LineOf(context, words);
    final touched = MacOs9Theme.isTouched(context);
    final target = grid.ceil(RawTapTargets.of(context).sizeOn().width);
    final closes = onClose != null && isActive;
    final boxes = [
      if (onZoom != null && isActive)
        MacOs9TitleBox.zoom(
          onPressed: onZoom,
          times: times,
          label: widget.zoomLabel,
        ),
      if (onCollapsedChanged != null && isActive)
        MacOs9TitleBox.collapse(
          onPressed: () => onCollapsedChanged(!isCollapsed),
          isCollapsed: isCollapsed,
          times: times,
        ),
    ];
    final title = math.max(
      math.max(22, line + 6),
      widget.isCard || touched && (closes || boxes.isNotEmpty) ? 30 : 0,
    );
    _title = title;
    final box = 13 * times, above = (title - 1 - box) ~/ 2;
    // From one box to the next.
    final step = math.max(target, box + 3);
    final isWindow = kind == MacOs9FrameKind.window;
    final moves = widget.onPlaceChanged != null;
    final resizes = moves && widget.minSize != null && !isCollapsed && isWindow;

    Widget bar = CustomMultiChildLayout(
      delegate: MacOs9TitleLayout(
        grid: grid,
        textDirection: Directionality.of(context),
        start: closes ? box + 8 : 5,
        end: boxes.isEmpty ? 5 : 4 + step * (boxes.length - 1) + box + 4,
        gap: widget.isCard ? const (8, 8) : const (3, 2),
        icon: widget.icon == null ? 0 : 16 * times,
      ),
      children: [
        if (isActive)
          for (final side in const [MacOs9TitleSlot.start, MacOs9TitleSlot.end])
            LayoutId(
              id: side,
              child: MacOs9Paint(
                painter: (canvas) => macOs9Stripes(
                  canvas,
                  title,
                  light: c.shades[15],
                  dark: kind == MacOs9FrameKind.alert
                      ? c.alert.dark
                      : c.shades[7],
                ),
              ),
            ),
        if (widget.icon case final icon?)
          LayoutId(
            id: MacOs9TitleSlot.icon,
            child: ExcludeSemantics(
              child: Opacity(opacity: isActive ? 1 : .5, child: icon),
            ),
          ),
        if (widget.title case final name?)
          LayoutId(
            id: MacOs9TitleSlot.title,
            child: macOs9Label(
              name,
              style: words,
              color:
                  look.foregroundColor ?? (isActive ? c.text : c.disabledText),
            ),
          ),
      ],
    );
    if (moves) {
      bar = OverlayPortal(
        controller: _outline,
        overlayChildBuilder: _buildOutline,
        child: bar,
      );
    }

    final place = switch (kind) {
      MacOs9FrameKind.window => (start: 6, top: title, end: 7, bottom: 7),
      _ => (start: 3, top: title + 2, end: 4, bottom: 4),
    };
    final frame = MacOs9Paint(
      painter: (canvas) {
        final ground = look.backgroundColor ?? c.face;
        _paintFrame(
          canvas,
          c,
          kind,
          title,
          isActive: isActive,
          isCollapsed: isCollapsed,
          ground: ground,
        );
      },
      foregroundPainter: resizes
          ? (canvas) => _paintGrowBox(canvas, c, isActive: isActive)
          : null,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          if (isCollapsed)
            SizedBox(height: grid.size(title + 1), width: double.infinity),
          // The content keeps its state while it is hidden.
          Offstage(
            key: const ValueKey('content'),
            offstage: isCollapsed,
            child: TickerMode(
              enabled: !isCollapsed,
              child: ExcludeFocus(
                excluding: isCollapsed,
                child: macOs9Padding(
                  context,
                  MacOs9WindowScope(
                    isActive: isActive,
                    hasGrowBox: resizes,
                    child: DefaultTextStyle.merge(
                      style: TextStyle(
                        color: isActive ? c.text : c.disabledText,
                      ),
                      // A window shows nothing beyond its frame.
                      child: ClipRect(child: widget.child),
                    ),
                  ),
                  start: place.start,
                  top: place.top,
                  end: place.end,
                  bottom: place.bottom,
                ),
              ),
            ),
          ),
          PositionedDirectional(
            top: 0,
            start: 0,
            end: grid.unit,
            height: grid.size(title),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              dragStartBehavior: DragStartBehavior.down,
              // With a mouse the outline is there as soon as it is pressed.
              onPanDown: !moves || touched
                  ? null
                  : (details) => _start(details.localPosition, resizes: false),
              onPanStart: !moves
                  ? null
                  : (details) => _start(details.localPosition, resizes: false),
              onPanUpdate: moves ? _update : null,
              onPanEnd: moves ? _end : null,
              onPanCancel: moves ? _cancel : null,
              onDoubleTap: onCollapsedChanged == null
                  ? null
                  : () => onCollapsedChanged(!isCollapsed),
              child: Semantics(
                header: widget.title != null,
                namesRoute: widget.namesRoute && widget.title != null
                    ? true
                    : null,
                child: bar,
              ),
            ),
          ),
          if (closes)
            PositionedDirectional(
              top: 0,
              start: 0,
              child: RawTapTargetPadding(
                alignment: AlignmentDirectional.topStart,
                child: macOs9Padding(
                  context,
                  MacOs9TitleBox.close(onPressed: onClose, times: times),
                  start: 4,
                  top: above,
                ),
              ),
            ),
          for (final (i, button) in boxes.reversed.indexed)
            PositionedDirectional(
              top: 0,
              end: grid.size(1 + i * step),
              child: RawTapTargetPadding(
                alignment: AlignmentDirectional.topEnd,
                child: macOs9Padding(context, button, top: above, end: 4),
              ),
            ),
          if (resizes)
            PositionedDirectional(
              end: grid.unit,
              bottom: grid.unit,
              width: grid.size(math.max(20, target)),
              height: grid.size(math.max(20, target)),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                dragStartBehavior: DragStartBehavior.down,
                onPanDown: touched
                    ? null
                    : (details) => _start(details.localPosition, resizes: true),
                onPanStart: (details) =>
                    _start(details.localPosition, resizes: true),
                onPanUpdate: _update,
                onPanEnd: _end,
                onPanCancel: _cancel,
              ),
            ),
        ],
      ),
    );
    return _Room(isCollapsed: isCollapsed, child: frame);
  }
}

// The space of the window. A collapsed one is only as high as its title.
class _Room extends SingleChildRenderObjectWidget {
  const _Room({required this.isCollapsed, required super.child});

  final bool isCollapsed;

  @override
  _RenderRoom createRenderObject(BuildContext context) =>
      _RenderRoom(isCollapsed);

  @override
  void updateRenderObject(BuildContext context, _RenderRoom renderObject) =>
      renderObject.isCollapsed = isCollapsed;
}

class _RenderRoom extends RenderProxyBox {
  _RenderRoom(this._isCollapsed);

  bool _isCollapsed;
  set isCollapsed(bool value) {
    if (value == _isCollapsed) return;
    _isCollapsed = value;
    markNeedsLayout();
  }

  BoxConstraints _inner(BoxConstraints constraints) =>
      _isCollapsed ? constraints.copyWith(minHeight: 0) : constraints;

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      constraints.constrain(child!.getDryLayout(_inner(constraints)));

  @override
  void performLayout() {
    child!.layout(_inner(constraints), parentUsesSize: true);
    size = constraints.constrain(child!.size);
  }
}

void _paintFrame(
  MacOs9Canvas canvas,
  MacOs9Colors c,
  MacOs9FrameKind kind,
  int title, {
  required bool isActive,
  required bool isCollapsed,
  required Color ground,
}) {
  final s = c.shades;
  // Without the shadow.
  final w = canvas.width - 1, h = canvas.height - 1;
  // The last line of the title.
  final t = title - 1;
  final isWindow = kind == MacOs9FrameKind.window;
  if (!isActive) {
    canvas
      ..rect(1, 1, w, h, s[5])
      ..rect(0, 0, w, h, s[5])
      ..rect(1, 1, w - 2, h - 2, c.face);
    if (isCollapsed) return;
    if (isWindow) {
      canvas
        ..rect(5, t, w - 10, h - t - 5, s[5])
        ..rect(6, title, w - 12, h - title - 6, ground);
    } else {
      canvas
        ..rect(1, t, w - 2, 1, s[5])
        ..rect(1, title, w - 2, h - title - 1, ground);
    }
    return;
  }
  final isAlert = kind == MacOs9FrameKind.alert;
  final bar = isAlert ? c.alert.light : c.frame;
  final shade = isAlert ? c.alert.base : s[9];
  canvas
    ..rect(2, 2, w - 1, h - 1, s[0])
    ..rect(0, 0, w, h, s[0]);
  void raised(int h) => canvas
    ..rect(1, 1, w - 2, h - 2, bar)
    ..rect(1, 1, w - 3, 1, s[15])
    ..rect(1, 1, 1, h - 3, s[15])
    ..rect(w - 2, 2, 1, h - 3, shade)
    ..rect(2, h - 2, w - 3, 1, shade);
  if (isWindow || isCollapsed) {
    raised(h);
    if (isCollapsed) return;
    canvas
      ..rect(4, t - 1, w - 9, 1, s[9])
      ..rect(4, t - 1, 1, h - t - 4, s[9])
      ..rect(w - 5, t, 1, h - t - 4, s[15])
      ..rect(5, h - 5, w - 9, 1, s[15])
      ..rect(5, t, w - 10, h - t - 5, s[0]);
    // The ground with its light and its shade.
    final high = h - title - 6;
    canvas
      ..rect(6, title, w - 12, high, ground)
      ..rect(6, title, w - 13, 1, s[15])
      ..rect(6, title, 1, high - 1, s[15])
      ..rect(7, h - 7, w - 13, 1, s[10])
      ..rect(w - 7, title + 1, 1, high - 1, s[10]);
    return;
  }
  raised(title);
  final light = isAlert ? c.alert.base : ground;
  canvas
    ..rect(1, title, w - 2, h - title - 1, light)
    ..rect(w - 2, title + 1, 1, h - title - 2, isAlert ? c.alert.dark : s[5])
    ..rect(2, h - 2, w - 3, 1, isAlert ? c.alert.dark : s[5])
    ..rect(3, title + 2, w - 5, h - title - 4, s[9])
    ..rect(2, title + 1, w - 5, 1, s[15])
    ..rect(2, title + 1, 1, h - title - 4, s[15])
    ..rect(3, title + 2, w - 6, h - title - 5, ground);
}

// The ridges of the box that changes the size.
final MacOs9Picture _ridges = MacOs9Picture(const [
  '.....ff....',
  '....f.7....',
  '...f.7.ff..',
  '..f.7.f.7..',
  '.f.7.f.7.ff',
  'f.7.f.7.f.7',
  'a7.f.7.f.7.',
  '..f.7.f.7..',
  '..a7.f.7...',
  '....f.7....',
  '....a7.....',
]);

void _paintGrowBox(
  MacOs9Canvas canvas,
  MacOs9Colors c, {
  required bool isActive,
}) {
  final s = c.shades;
  final x = canvas.width - 21, y = canvas.height - 21;
  final line = isActive ? s[0] : s[5];
  canvas
    ..rect(x - 1, y - 1, 1, 16, line)
    ..rect(x - 1, y - 1, 16, 1, line)
    ..rect(x, y, 16, 16, isActive ? c.frame : c.face);
  if (!isActive) return;
  canvas
    ..rect(x, y, 16, 1, s[15])
    ..rect(x, y, 1, 16, s[15])
    ..picture(_ridges, x + 3, y + 3, c);
}

enum _Sign { close, zoom, collapse }

/// One of the boxes in the title of a window.
class MacOs9TitleBox extends StatelessWidget {
  /// The box at the start, which closes the window.
  const MacOs9TitleBox.close({
    super.key,
    required this.onPressed,
    required this.times,
  }) : _sign = _Sign.close,
       label = null,
       isCollapsed = false;

  /// The box that gives the window its other size.
  const MacOs9TitleBox.zoom({
    super.key,
    required this.onPressed,
    required this.times,
    required this.label,
  }) : _sign = _Sign.zoom,
       isCollapsed = false;

  /// The box that leaves only the title, or brings back the rest.
  const MacOs9TitleBox.collapse({
    super.key,
    required this.onPressed,
    required this.times,
    required this.isCollapsed,
  }) : _sign = _Sign.collapse,
       label = null;

  final _Sign _sign;

  /// The name of the box for a screen reader.
  final String? label;

  /// Called when it is pressed.
  final VoidCallback? onPressed;

  /// How many times as large as at first it is.
  final int times;

  /// Whether only the title shows now.
  final bool isCollapsed;

  static final MacOs9Picture _rest = MacOs9Picture(const [
    '888888888888c',
    '822222222222f',
    '82fcccccccc2f',
    '82c99aabbc82f',
    '82c9aabbcc82f',
    '82caabbccd82f',
    '82cabbccdd82f',
    '82cbbccdde82f',
    '82cbccddee82f',
    '82cccddeef82f',
    '82c888888882f',
    '822222222222f',
    'cffffffffffff',
  ]);

  static final MacOs9Picture _pressed = MacOs9Picture(const [
    '888888888888c',
    '822222222222f',
    '824455667782f',
    '824556677882f',
    '825566778892f',
    '825667788992f',
    '826677889992f',
    '826778899a92f',
    '82778899aa92f',
    '8278899aab92f',
    '828899999992f',
    '822222222222f',
    'cffffffffffff',
  ]);

  @override
  Widget build(BuildContext context) {
    final c = MacOs9Theme.of(context).colors;
    final localizations = RawWidgetsLocalizations.of(context);
    return ExcludeFocus(
      child: RawButton(
        onPressed: onPressed,
        semanticLabel: switch (_sign) {
          _Sign.close => localizations.closeButtonLabel,
          _Sign.zoom => label!,
          _Sign.collapse =>
            isCollapsed
                ? localizations.collapsedIconTapHint
                : localizations.expandedIconTapHint,
        },
        excludeSemantics: true,
        mouseCursor: SystemMouseCursors.basic,
        builder: (context, states, _) => MacOs9Paint(
          size: (13 * times, 13 * times),
          painter: (canvas) {
            canvas.picture(
              states.contains(WidgetState.pressed) ? _pressed : _rest,
              0,
              0,
              c,
              times: times,
            );
            void line(int x, int y, int w, int h) => canvas.rect(
              x * times,
              y * times,
              w * times,
              h * times,
              c.shades[2],
            );
            switch (_sign) {
              case _Sign.close:
                break;
              case _Sign.zoom:
                line(7, 2, 1, 6);
                line(2, 7, 5, 1);
              case _Sign.collapse:
                line(2, 5, 9, 1);
                line(2, 7, 9, 1);
            }
          },
        ),
      ),
    );
  }
}
