import 'dart:async';
import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'ahead_where.dart';

extension type _Layer(JSObject _) implements JSObject {
  external bool get on;
  external void begin();
  external void end();
  external int left();
  external void out();
}

extension type _Script(JSObject _) implements JSObject {
  external set src(String value);
  external set onload(JSFunction value);
  external set onerror(JSFunction value);
}

@JS('programsAhead')
external JSAny? get _said;

@JS('navigator.vendor')
external String? get _vendor;

@JS('navigator.userAgent')
external String? get _userAgent;

@JS('navigator.maxTouchPoints')
external int? get _touches;

@JS('document.createElement')
external _Script _create(String tag);

@JS('document.head.append')
external void _append(_Script script);

// What a page said itself, such as programsAhead = false, is no layer.
_Layer? get _layer {
  final said = _said;
  return said.isA<JSObject>() ? said as _Layer : null;
}

/// Whether programs may be made ahead here: in WebKit and Chromium but for Android, where a page hasn't said `programsAhead = false`.
bool get may =>
    aheadIn(
      vendor: _vendor ?? '',
      userAgent: _userAgent ?? '',
      touches: _touches ?? 0,
    ) &&
    (_said == null || _layer != null);

Future<bool>? _coming;

/// Loads the layer. Whether it is there: not where the page's own rules let no script in.
Future<bool> bring() => _coming ??= _bring();

Future<bool> _bring() async {
  if (!may) return false;
  if (_said == null) {
    final done = Completer<void>();
    void end() {
      if (!done.isCompleted) done.complete();
    }

    try {
      _append(
        _create('script')
          ..onload = end.toJS
          ..onerror = end.toJS
          ..src = ui_web.assetManager.getAssetUrl(
            'packages/liquid_glass_design_ui/assets/programs_ahead.js',
          ),
      );
    } catch (_) {
      // Trusted Types.
      return false;
    }
    await done.future.timeout(const Duration(seconds: 2), onTimeout: () {});
  }
  return _layer != null;
}

/// Whether it stands between the engine and the graphics card.
bool get on => _layer?.on ?? false;

/// What is read back from here on is drawn ahead, until [end].
void begin() => _layer?.begin();

/// Ends what [begin] began.
void end() => _layer?.end();

/// How many programs are still on their way. Those that have come are made ready to draw with.
int get left => _layer?.left() ?? 0;

/// Takes the layer away for good, as soon as no program is on its way any more.
void out() => _layer?.out();
