/// What a browser tells of the system's settings and Flutter doesn't pass on.
/// Not exported.
library;

import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import '../system_settings.dart';

extension type _Query(JSObject _) implements JSObject {
  external bool get matches;
  external void addEventListener(String type, JSFunction listener);
}

@JS('matchMedia')
external _Query _matchMedia(String query);

final _Query? _solid = _ask('(prefers-reduced-transparency: reduce)');
final _Query? _contrast = _ask('(prefers-contrast: more)');

_Query? _ask(String query) =>
    globalContext.has('matchMedia') ? _matchMedia(query) : null;

/// Whether the system has a setting for motion that Flutter doesn't pass on.
bool get tellsMotion => false;

/// The settings now, as far as the browser tells them.
RawSystemSettings readSettings() => RawSystemSettings(
  reduceTransparency: _solid?.matches ?? false,
  highContrast: _contrast?.matches ?? false,
);

/// Calls [changed] when they change.
void watchSettings(void Function() changed) {
  for (final query in [?_solid, ?_contrast]) {
    query.addEventListener(
      'change',
      (JSAny _) {
        changed();
      }.toJS,
    );
  }
}
