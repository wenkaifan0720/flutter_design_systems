import 'dart:async';
import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

extension type _Layer(JSObject _) implements JSObject {
  external bool get on;
  external String? get aside;
  external set dry(bool value);
  external int left();
  external int get atOnce;
  external set atOnce(int value);
  external set through(bool value);
}

extension type _Script(JSObject _) implements JSObject {
  external set src(String value);
  external set onload(JSFunction value);
  external set onerror(JSFunction value);
}

@JS('programsAhead')
external JSAny? get _said;

@JS('navigator.vendor')
external String get _vendor;

@JS('document.createElement')
external _Script _create(String tag);

@JS('document.head.append')
external void _append(_Script script);

_Layer? get _layer {
  final said = _said;
  return said.isA<JSBoolean>() ? null : said as _Layer?;
}

/// Whether programs may be made ahead here: in WebKit alone, where a page hasn't said `programsAhead = false`.
bool get may =>
    _vendor.startsWith('Apple') && !(_said?.isA<JSBoolean>() ?? false);

Future<bool>? _coming;

/// Loads the layer. Whether it is there.
Future<bool> bring() => _coming ??= _bring();

Future<bool> _bring() async {
  if (!may) return false;
  if (_said == null) {
    final done = Completer<void>();
    void end() {
      if (!done.isCompleted) done.complete();
    }

    _append(
      _create('script')
        ..onload = end.toJS
        ..onerror = end.toJS
        ..src = ui_web.assetManager.getAssetUrl(
          'packages/liquid_glass_design_ui/assets/programs_ahead.js',
        ),
    );
    await done.future.timeout(const Duration(seconds: 2), onTimeout: () {});
  }
  return _layer != null;
}

/// Whether it stands between the engine and the graphics card.
bool get on => switch (_layer) {
  final layer? => layer.on && layer.aside == null,
  null => false,
};

/// Whether what is drawn is a dry pass.
set dry(bool value) => _layer?.dry = value;

/// How many programs are still on their way.
int get left => _layer?.left() ?? 0;

/// How many are made at a time.
int get atOnce => _layer?.atOnce ?? 1;
set atOnce(int value) => _layer?.atOnce = value;

/// Tells whoever measures that all are there.
void through() => _layer?.through = true;
