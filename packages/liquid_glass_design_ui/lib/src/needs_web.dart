import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'needs.dart';

extension type _Query(JSObject _) implements JSObject {
  external bool get matches;
  external void addEventListener(String type, JSFunction listener);
}

@JS('matchMedia')
external _Query _matchMedia(String query);

final _dense = _ask('(prefers-reduced-transparency: reduce)'),
    _contrast = _ask('(prefers-contrast: more)');

_Query? _ask(String query) =>
    globalContext.has('matchMedia') ? _matchMedia(query) : null;

/// What the system's settings ask for, as far as the browser tells.
Needs readNeeds() => Needs(
  dense: _dense?.matches ?? false,
  contrast: _contrast?.matches ?? false,
);

/// Calls [changed] when they change.
void watchNeeds(void Function() changed) {
  for (final query in [?_dense, ?_contrast]) {
    query.addEventListener(
      'change',
      (JSAny _) {
        changed();
      }.toJS,
    );
  }
}
