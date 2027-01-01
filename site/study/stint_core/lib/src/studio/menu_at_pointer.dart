import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Opens the menu of what is under the pointer there: with a right click, with two
/// fingers on a trackpad, on a Mac with Control and a click too. The Menu key and
/// Shift-F10 open it at what has the keyboard's focus.
class MenuAtPointer extends StatefulWidget {
  const MenuAtPointer({
    super.key,
    required this.open,
    this.held = false,
    required this.child,
  });

  /// Opens the menu at [anchor], a place without a size, which is [at] in the
  /// window. Null opens none.
  final void Function(BuildContext anchor, Offset at)? open;

  /// Whether a finger that stays on [child] opens it, too.
  final bool held;

  final Widget child;

  @override
  State<MenuAtPointer> createState() => _MenuAtPointerState();
}

class _MenuAtPointerState extends State<MenuAtPointer> {
  final _anchor = GlobalKey();
  Offset _at = Offset.zero;

  // The browser's own menu stays shut while the pointer or the focus is in it.
  final _browser = _BrowserMenu();
  bool _hovered = false, _focused = false;

  void _hold() => _browser.shut = widget.open != null && (_hovered || _focused);

  @override
  void didUpdateWidget(MenuAtPointer old) {
    super.didUpdateWidget(old);
    _hold();
  }

  @override
  void dispose() {
    _browser.shut = false;
    super.dispose();
  }

  void _open(Offset at) {
    final box = context.findRenderObject()! as RenderBox;
    setState(() => _at = box.globalToLocal(at));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_anchor.currentContext case final anchor?) {
        widget.open?.call(anchor, at);
      }
    });
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    final focused = FocusManager.instance.primaryFocus?.rect;
    if (widget.open == null ||
        focused == null ||
        event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.contextMenu &&
            !(event.logicalKey == LogicalKeyboardKey.f10 &&
                HardwareKeyboard.instance.isShiftPressed)) {
      return KeyEventResult.ignored;
    }
    _open(switch (Directionality.of(context)) {
      TextDirection.ltr => focused.bottomLeft,
      TextDirection.rtl => focused.bottomRight,
    });
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onFocusChange: (within) {
      _focused = within;
      _hold();
    },
    onKeyEvent: _key,
    child: MouseRegion(
      // What is round it hears a press on it, too.
      hitTestBehavior: HitTestBehavior.deferToChild,
      onEnter: (_) {
        _hovered = true;
        _hold();
      },
      onExit: (_) {
        _hovered = false;
        _hold();
      },
      child: RawGestureDetector(
        behavior: HitTestBehavior.translucent,
        excludeFromSemantics: true,
        gestures: {
          if (widget.open != null) ...{
            TapGestureRecognizer:
                GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
                  () => TapGestureRecognizer(debugOwner: this),
                  (tap) =>
                      tap.onSecondaryTapUp = (details) =>
                          _open(details.globalPosition),
                ),
            if (widget.held)
              LongPressGestureRecognizer:
                  GestureRecognizerFactoryWithHandlers<
                    LongPressGestureRecognizer
                  >(
                    () => LongPressGestureRecognizer(
                      debugOwner: this,
                      supportedDevices: const {
                        PointerDeviceKind.touch,
                        PointerDeviceKind.stylus,
                        PointerDeviceKind.invertedStylus,
                      },
                    ),
                    (hold) => hold.onLongPressStart = (details) {
                      HapticFeedback.selectionClick();
                      _open(details.globalPosition);
                    },
                  ),
            if (defaultTargetPlatform == TargetPlatform.macOS)
              _ControlClick:
                  GestureRecognizerFactoryWithHandlers<_ControlClick>(
                    () => _ControlClick(debugOwner: this),
                    (click) => click.onClick = _open,
                  ),
          },
        },
        child: Stack(
          fit: StackFit.passthrough,
          clipBehavior: Clip.none,
          children: [
            widget.child,
            Positioned(
              left: _at.dx,
              top: _at.dy,
              child: SizedBox.shrink(key: _anchor),
            ),
          ],
        ),
      ),
    ),
  );
}

/// A click with Control held, which is no press of what is under it.
class _ControlClick extends OneSequenceGestureRecognizer {
  _ControlClick({super.debugOwner});

  late ValueChanged<Offset> onClick;

  @override
  bool isPointerAllowed(PointerDownEvent event) =>
      event.buttons == kPrimaryButton &&
      event.kind != PointerDeviceKind.touch &&
      HardwareKeyboard.instance.isControlPressed &&
      super.isPointerAllowed(event);

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }

  @override
  void handleEvent(PointerEvent event) {
    if (event is PointerUpEvent) onClick(event.position);
    stopTrackingIfPointerNoLongerDown(event);
  }

  @override
  void didStopTrackingLastPointer(int pointer) {}

  @override
  String get debugDescription => 'control click';
}

/// Keeps the browser's own menu shut for as long as something of the app has one.
class _BrowserMenu {
  static var _count = 0;

  var _shut = false;
  set shut(bool value) {
    if (!kIsWeb || value == _shut) return;
    _shut = value;
    _count += value ? 1 : -1;
    if (value && _count == 1) BrowserContextMenu.disableContextMenu().ignore();
    if (_count == 0) BrowserContextMenu.enableContextMenu().ignore();
  }
}
