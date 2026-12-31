/// Draws expensive effects once before they are needed.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show RendererBinding;
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'internal/drawn_ahead.dart';

/// Draws [pieces] once, too faint to be seen, soon after the app has started,
/// so that the first menu or swipe isn't slow. On the web a blur or a shadow
/// takes longer the first time it is drawn.
///
/// A design system puts it round its app, below its theme, with one piece for
/// each kind of effect. It waits while the user touches the page, scrolls or
/// changes pages.
///
/// {@category Shapes & painting}
class RawDrawAhead extends StatefulWidget {
  /// Draws [pieces] once in front of [child].
  const RawDrawAhead({
    super.key,
    this.pieces = const [],
    this.windowPieces = const [],
    this.enabled = kIsWeb && !kDebugMode,
    required this.child,
  });

  /// The app.
  final Widget child;

  /// What to draw, the slowest first, each as large as the app. Read once, when
  /// the app starts; use [add] later.
  final List<WidgetBuilder> pieces;

  /// More pieces, drawn without the layer that makes [pieces] faint, for
  /// effects that need it. Make each too faint to be seen yourself.
  final List<WidgetBuilder> windowPieces;

  /// Whether it draws anything. True by default on the web, except in a debug
  /// build. Read once.
  final bool enabled;

  /// Draws more pieces, before those still waiting. It does nothing when [id]
  /// was added before, or without a [RawDrawAhead] above [context].
  static void add(
    BuildContext context,
    Object id, {
    List<WidgetBuilder> pieces = const [],
    List<WidgetBuilder> windowPieces = const [],
  }) => context.findAncestorStateOfType<_RawDrawAheadState>()?._add(
    id,
    pieces,
    windowPieces,
  );

  @override
  State<RawDrawAhead> createState() => _RawDrawAheadState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('pieces', pieces.length))
      ..add(IntProperty('windowPieces', windowPieces.length, defaultValue: 0))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'off'));
  }
}

typedef _Piece = ({WidgetBuilder build, bool onWindow});

class _RawDrawAheadState extends State<RawDrawAhead> {
  late final bool _enabled = widget.enabled;

  // What is still to be drawn, and what is drawn now. Each has a state of its
  // own, by its number.
  final List<_Piece> _left = [];
  _Piece? _now;
  int _number = 0;
  final Set<Object> _known = {};

  // It waits until the page itself is drawn: until frames come quickly, or
  // for a second at most.
  Duration _last = Duration.zero;
  int _quick = 0, _waited = 0;

  // Each stays for two frames: the web leaves one out when it is late.
  bool _again = false;

  // Frames it still leaves to a finger and to what moves.
  int _busy = 0;

  // The fingers and mouse buttons that are down, and whether it waits for them.
  final Set<int> _down = {};
  bool _held = false;

  static List<_Piece> _pieces(
    List<WidgetBuilder> pieces,
    List<WidgetBuilder> windowPieces,
  ) => [
    for (final build in pieces) (build: build, onWindow: false),
    for (final build in windowPieces) (build: build, onWindow: true),
  ];

  @override
  void initState() {
    super.initState();
    if (!_enabled) return;
    _left.addAll(_pieces(widget.pieces, widget.windowPieces));
    GestureBinding.instance.pointerRouter.addGlobalRoute(_touched);
    if (_left.isNotEmpty) _next();
  }

  @override
  void dispose() {
    if (_enabled) {
      GestureBinding.instance.pointerRouter.removeGlobalRoute(_touched);
    }
    super.dispose();
  }

  void _touched(PointerEvent event) {
    if (event is PointerHoverEvent) return;
    _busy = 40;
    if (event is PointerDownEvent) {
      _down.add(event.pointer);
    } else if (event is PointerUpEvent || event is PointerCancelEvent) {
      _down.remove(event.pointer);
      if (_held && _down.isEmpty) {
        _held = false;
        _next();
      }
    }
    _breakOff();
  }

  // A list that scrolls by itself, a page that comes or goes.
  bool _moves(Notification notification) {
    if (notification is ScrollNotification ||
        notification is NavigationNotification) {
      _busy = 40;
    }
    return false;
  }

  // The piece that is broken off is drawn again later.
  void _breakOff() {
    if (_now case final now?) {
      setState(() => _now = null);
      _left.insert(0, now);
      _again = false;
    }
  }

  void _add(
    Object id,
    List<WidgetBuilder> pieces,
    List<WidgetBuilder> windowPieces,
  ) {
    if (!_enabled || !_known.add(id)) return;
    final idle = _left.isEmpty && _now == null;
    _left.insertAll(0, _pieces(pieces, windowPieces));
    if (!idle || _left.isEmpty) return;
    _waited = 0;
    _next();
  }

  void _next() => SchedulerBinding.instance
    ..addPostFrameCallback((_) {
      if (mounted) _step();
    })
    ..scheduleFrame();

  void _step() {
    // What is drawn while the app holds back its first frame never reaches the screen.
    if (!RendererBinding.instance.sendFramesToEngine) return _next();
    final now = SchedulerBinding.instance.currentSystemFrameTimeStamp;
    _quick = now - _last < const Duration(milliseconds: 40) ? _quick + 1 : 0;
    _last = now;
    if (_down.isNotEmpty) {
      _held = true;
      return;
    }
    if (_busy > 0) {
      _busy--;
      _breakOff();
      return _next();
    }
    if (_now == null && _quick < 4 && _waited++ < 60) return _next();
    if (_now != null && !_again) {
      _again = true;
      return _next();
    }
    _again = false;
    setState(() {
      _number++;
      _now = _left.isEmpty ? null : _left.removeAt(0);
    });
    if (_now != null) _next();
  }

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.topLeft,
    fit: StackFit.passthrough,
    children: [
      NotificationListener<Notification>(
        onNotification: _enabled ? _moves : null,
        child: widget.child,
      ),
      if (_now case (:final build, :final onWindow))
        Positioned.fill(
          key: ValueKey(_number),
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: DrawnAhead(
                child: onWindow
                    ? Builder(builder: build)
                    : Opacity(
                        opacity: 1 / 255,
                        child: Builder(builder: build),
                      ),
              ),
            ),
          ),
        ),
    ],
  );
}
