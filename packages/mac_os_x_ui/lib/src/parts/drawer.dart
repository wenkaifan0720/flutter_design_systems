import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../paint/canvas.dart';
import '../paint/window_light.dart';
import '../theme/theme.dart';
import 'window.dart';

/// A drawer that slides out from under the side of a [window], for what the user
/// needs beside it now and then, such as the mailboxes of a mail program.
///
/// The window makes room for it and is as wide as before when it closes. Where
/// there isn't enough room for both, as on a phone, the window moves aside
/// instead; a press on what is left of it, Escape, the back button or a drag
/// closes the drawer then.
///
/// ```dart
/// MacOsXDrawer(
///   isOpen: showsMailboxes,
///   onClose: () => setState(() => showsMailboxes = false),
///   window: MacOsXWindow(title: const Text('Inbox'), child: messages),
///   child: const Mailboxes(),
/// )
/// ```
///
/// In a [Stack], [MacOsXWindow.place] and the [Positioned] round the drawer are
/// the place of both together.
///
/// {@category Windows}
class MacOsXDrawer extends StatefulWidget {
  /// A drawer with [child] at the side of [window].
  const MacOsXDrawer({
    super.key,
    required this.isOpen,
    this.onClose,
    this.width = 200,
    this.isAtStart = false,
    this.semanticLabel,
    required this.window,
    required this.child,
  });

  /// Whether it is out.
  final bool isOpen;

  /// Called when the user closes it where there isn't room for both. Your app sets
  /// [isOpen] to false then.
  final VoidCallback? onClose;

  /// How far it comes out. Some of the window always stays to be seen.
  final double width;

  /// Whether it is at the start of the window and not at its end.
  final bool isAtStart;

  /// The name of the drawer for a screen reader, such as "Mailboxes".
  final String? semanticLabel;

  /// The window that it belongs to.
  final MacOsXWindow window;

  /// What is in it.
  final Widget child;

  @override
  State<MacOsXDrawer> createState() => _MacOsXDrawerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        FlagProperty(
          'isOpen',
          value: isOpen,
          ifTrue: 'open',
          ifFalse: 'closed',
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onClose', onClose))
      ..add(DoubleProperty('width', width, defaultValue: 200))
      ..add(FlagProperty('isAtStart', value: isAtStart, ifTrue: 'at the start'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

class _MacOsXDrawerState extends State<MacOsXDrawer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _opens = AnimationController(
    vsync: this,
    value: widget.isOpen ? 1 : 0,
    duration: const Duration(milliseconds: 250),
  )..addStatusListener((_) => setState(() {}));
  late final CurvedAnimation _shown = CurvedAnimation(
    parent: _opens,
    curve: Curves.easeInOutSine,
  );
  final FocusScopeNode _scope = FocusScopeNode(debugLabel: 'MacOsXDrawer');
  // What had the focus before the drawer took it.
  FocusNode? _before;
  // Whether there isn't room for both.
  bool _isNarrow = false;
  // Its width now.
  double _width = 0;

  @override
  void didUpdateWidget(MacOsXDrawer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isOpen != oldWidget.isOpen) _settle();
  }

  @override
  void dispose() {
    _shown.dispose();
    _opens.dispose();
    _scope.dispose();
    super.dispose();
  }

  // Moves it to where it has to be.
  void _settle() {
    final to = widget.isOpen ? 1.0 : 0.0;
    if (RawMotionPolicy.of(context).reduceMotion) {
      _opens.value = to;
    } else {
      _opens.animateTo(to);
    }
    if (widget.isOpen ? !_isNarrow : !_scope.hasFocus) return;
    if (widget.isOpen) _before = FocusManager.instance.primaryFocus;
    final next = widget.isOpen ? _scope : _before;
    // The window and the drawer take the focus from the next frame on.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (next?.context?.mounted ?? false) next!.requestFocus();
    });
  }

  KeyEventResult _keyed(FocusNode node, KeyEvent event) {
    if (!_isNarrow ||
        !widget.isOpen ||
        event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape) {
      return KeyEventResult.ignored;
    }
    widget.onClose?.call();
    return KeyEventResult.handled;
  }

  void _dragged(DragUpdateDetails details, {required bool isLeft}) =>
      _opens.value += details.primaryDelta! / _width * (isLeft ? 1 : -1);

  void _letGo(DragEndDetails details, {required bool isLeft}) {
    final speed = details.primaryVelocity! * (isLeft ? 1 : -1);
    final closes = speed.abs() > 300 ? speed < 0 : _opens.value < .5;
    if (closes) widget.onClose?.call();
    // The app closes it; where it doesn't, it goes back.
    _opens.animateTo(closes && widget.onClose != null ? 0 : 1);
  }

  @override
  Widget build(BuildContext context) {
    final MacOsXDrawer(:window, :isOpen, :onClose) = widget;
    final isLeft =
        widget.isAtStart == (Directionality.of(context) == TextDirection.ltr);
    final theme = MacOsXTheme.of(context);
    final isActive = window.isActive ?? ModalRoute.isCurrentOf(context) ?? true;
    final bar = MacOsXFrame.barOf(context, [window.style, theme.windowStyle]);
    return LayoutBuilder(
      builder: (context, constraints) {
        final room = constraints.maxWidth;
        _isNarrow = room < widget.width + 360;
        _width = math.min(widget.width, room - 56);
        final covers = _isNarrow && isOpen;
        return PopScope(
          canPop: !covers,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) onClose?.call();
          },
          child: ClipRect(
            clipBehavior: _isNarrow && !_opens.isDismissed
                ? Clip.hardEdge
                : Clip.none,
            child: CustomMultiChildLayout(
              delegate: _DrawerLayout(
                _shown,
                width: _width,
                bar: bar,
                isLeft: isLeft,
                isNarrow: _isNarrow,
              ),
              children: [
                LayoutId(
                  id: _Slot.drawer,
                  // It keeps its place in a list while it is closed.
                  child: Offstage(
                    offstage: _opens.isDismissed,
                    child: TickerMode(
                      enabled: !_opens.isDismissed,
                      child: ExcludeFocus(
                        excluding: !isOpen,
                        child: FocusScope(
                          node: _scope,
                          onKeyEvent: _keyed,
                          child: Semantics(
                            container: true,
                            explicitChildNodes: true,
                            label: widget.semanticLabel,
                            child: MacOsXWindowLight(
                              isActive: isActive,
                              child: _Case(
                                isActive: isActive,
                                isLeft: isLeft,
                                child: widget.child,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                LayoutId(
                  id: _Slot.window,
                  child: ExcludeFocus(
                    excluding: covers,
                    child: ExcludeSemantics(excluding: covers, child: window),
                  ),
                ),
                if (covers)
                  LayoutId(
                    id: _Slot.rest,
                    child: Semantics(
                      button: true,
                      label: RawWidgetsLocalizations.of(context)
                          .closeButtonLabel,
                      onTap: onClose,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        excludeFromSemantics: true,
                        onTap: onClose,
                        onHorizontalDragUpdate: (details) =>
                            _dragged(details, isLeft: isLeft),
                        onHorizontalDragEnd: (details) =>
                            _letGo(details, isLeft: isLeft),
                        onHorizontalDragCancel: () {},
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

enum _Slot { drawer, window, rest }

class _DrawerLayout extends MultiChildLayoutDelegate {
  _DrawerLayout(
    this.shown, {
    required this.width,
    required this.bar,
    required this.isLeft,
    required this.isNarrow,
  }) : super(relayout: shown);

  final Animation<double> shown;
  final double width, bar;
  final bool isLeft, isNarrow;

  // How far it ends over the lower edge of the window.
  static const double _foot = 15;

  @override
  void performLayout(Size size) {
    // How far it is out.
    final out = (width * shown.value).roundToDouble();
    layoutChild(
      _Slot.drawer,
      BoxConstraints.tightFor(
        width: width,
        height: math.max(0, size.height - bar - _foot),
      ),
    );
    // It is always at the outer side; the window moves and shows it.
    positionChild(_Slot.drawer, Offset(isLeft ? 0 : size.width - width, bar));
    final window = isNarrow ? size.width : size.width - out;
    layoutChild(
      _Slot.window,
      BoxConstraints.tightFor(width: window, height: size.height),
    );
    final left = isLeft ? out : (isNarrow ? -out : 0.0);
    positionChild(_Slot.window, Offset(left, 0));
    if (!hasChild(_Slot.rest)) return;
    layoutChild(
      _Slot.rest,
      BoxConstraints.tightFor(
        width: math.max(0, size.width - out),
        height: size.height,
      ),
    );
    positionChild(_Slot.rest, Offset(isLeft ? out : 0, 0));
  }

  @override
  bool shouldRelayout(_DrawerLayout oldDelegate) =>
      shown != oldDelegate.shown ||
      width != oldDelegate.width ||
      bar != oldDelegate.bar ||
      isLeft != oldDelegate.isLeft ||
      isNarrow != oldDelegate.isNarrow;
}

// The drawer itself: an edge of 3 pixels, and in it a sunken panel.
class _Case extends StatelessWidget {
  const _Case({
    required this.isActive,
    required this.isLeft,
    required this.child,
  });

  final bool isActive, isLeft;
  final Widget child;

  // The edge, its light line, the one inside it, the top of the panel, and the
  // panel.
  static const _light = (
    edge: Color(0xFFE7E7E7),
    line: Color(0xFFFFFFFF),
    inner: Color(0xFFCECECE),
    top: Color(0xFF737373),
    shade: [
      Color(0xFFA5A5A5),
      Color(0xFFBDBDBD),
      Color(0xFFDEDEDE),
      Color(0xFFDEDEDE),
      Color(0xFFDEDEDE),
    ],
    panel: Color(0xFFE7E7E7),
  );
  static const _dark = (
    edge: Color(0xFF35363A),
    line: Color(0xFF4A4C52),
    inner: Color(0xFF1B1C1F),
    top: Color(0xFF08080A),
    shade: [
      Color(0xFF1B1C1F),
      Color(0xFF212225),
      Color(0xFF26272A),
      Color(0xFF26272A),
      Color(0xFF26272A),
    ],
    panel: Color(0xFF292A2D),
  );

  void _paint(MacOsXCanvas canvas) {
    final Size(:width, :height) = canvas.size;
    final c = canvas.isDark ? _dark : _light;
    // Under the window it has no side.
    final left = isLeft ? 0.0 : -4.0, right = isLeft ? width + 4 : width;
    void box(double inset, Color color) => canvas.rect(
      left + inset,
      inset,
      right - left - 2 * inset,
      height - 2 * inset,
      color,
    );
    canvas.shadow(
      0,
      0,
      width,
      height,
      isActive ? MacOsXFrame.shadow : MacOsXFrame.shadowBehind,
    );
    box(0, c.edge);
    box(1, c.line);
    box(3, c.inner);
    canvas
      ..rect(left + 4, 3, right - left - 8, 1, c.top)
      ..rows(left + 4, 4, right - left - 8, c.shade)
      ..rect(left + 4, 9, right - left - 8, height - 13, c.panel);
  }

  @override
  Widget build(BuildContext context) => MacOsXPaint(
    painter: _paint,
    child: Padding(
      padding: EdgeInsets.fromLTRB(isLeft ? 7 : 2, 10, isLeft ? 2 : 7, 7),
      child: child,
    ),
  );
}
