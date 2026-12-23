import 'dart:js_interop';
import 'dart:ui' show Rect, Size;

import 'around.dart';

extension type _Window(JSObject _) implements JSObject {
  external _Window get top;
  external _Window get parent;
  external _Frame? get frameElement;
  external bool get closed;
  external double get innerWidth;
  external double get innerHeight;
  external double get scrollX;
  external double get scrollY;
  external void addEventListener(String type, JSFunction call, _How how);
  external void removeEventListener(String type, JSFunction call, _How how);
  external void dispatchEvent(_Event event);

  /// The one of our apps on this page whose turn it is.
  @JS('_liquidGlassTurn')
  external _Window? turn;
}

extension type _Frame(JSObject _) implements JSObject {
  external _Box getBoundingClientRect();
}

extension type _Box(JSObject _) implements JSObject {
  external double get left;
  external double get top;
  external double get right;
  external double get bottom;
}

extension type _How._(JSObject _) implements JSObject {
  external factory _How({bool capture, bool passive});
}

@JS('Event')
extension type _Event._(JSObject _) implements JSObject {
  external factory _Event(String type);
}

extension type _Move(JSObject _) implements JSObject {
  external int get buttons;
}

final _window = _Window(globalContext);

/// Whether the app shows within another page.
bool get embedded => !_window.top.strictEquals(_window).toDart;

/// That page, or null where nothing can be heard of it: a browser tells nothing of a page of another site, nor of one further out.
Around? around() {
  final frame = _window.frameElement;
  if (frame == null || !_window.parent.strictEquals(_window.top).toDart) {
    return null;
  }
  _tells;
  return _Around(_window.parent, frame);
}

const _signs = ['scroll', 'wheel', 'touchstart', 'pointerdown', 'keydown'],
    _touched = 'liquid-glass-touched';

final _how = _How(capture: true, passive: true);

// While this app tells the page: it needn't hear that itself.
var _telling = false;

// Neither the page nor another app on it hears what is done in this one. So it tells them, for as long as it runs.
final bool _tells = () {
  void tell() {
    _telling = true;
    _window.parent.dispatchEvent(_Event(_touched));
    _telling = false;
  }

  final sign = ((JSAny? _) => tell()).toJS;
  for (final type in _signs) {
    _window.addEventListener(type, sign, _how);
  }
  _window.addEventListener(
    'pointermove',
    ((_Move move) {
      if (move.buttons != 0) tell();
    }).toJS,
    _how,
  );
  return true;
}();

bool? _main;

class _Around implements Around {
  _Around(this._page, this._frame);

  final _Window _page;
  final _Frame _frame;
  JSFunction? _call;

  @override
  bool get main => _main ??= () {
    final box = _frame.getBoundingClientRect();
    // Where it is before the page is scrolled.
    return isMain(
      Rect.fromLTRB(
        box.left,
        box.top,
        box.right,
        box.bottom,
      ).translate(_page.scrollX, _page.scrollY),
      Size(_page.innerWidth, _page.innerHeight),
    );
  }();

  @override
  void listen(void Function() stirred) {
    leave();
    final call = _call = ((JSAny? _) {
      if (!_telling) stirred();
    }).toJS;
    for (final sign in const [..._signs, _touched]) {
      _page.addEventListener(sign, call, _how);
    }
  }

  @override
  bool turn() {
    final box = _frame.getBoundingClientRect(), other = _page.turn;
    if (box.bottom <= 0 || box.top >= _page.innerHeight) {
      rest();
      return false;
    }
    // One whose frame is gone is closed.
    if (other != null && !other.closed && !other.strictEquals(_window).toDart) {
      return false;
    }
    _page.turn = _window;
    return true;
  }

  @override
  void rest() {
    if (_page.turn?.strictEquals(_window).toDart ?? false) _page.turn = null;
  }

  @override
  void leave() {
    rest();
    if (_call case final call?) {
      for (final sign in const [..._signs, _touched]) {
        _page.removeEventListener(sign, call, _how);
      }
    }
    _call = null;
  }
}
