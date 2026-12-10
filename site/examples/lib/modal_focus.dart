import 'dart:js_interop';

import 'package:flutter/widgets.dart';

/// Answers web/modal_focus.js: whether the keyboard focus is in a dialog, a
/// sheet or a menu, a route drawn over the page under it.
///
/// With semantics on, the page sees an open dialog as a `role="dialog"`
/// element. With semantics off, as a Flutter web app runs until a screen
/// reader asks, it sees nothing, so it asks the app before it lets a Tab that
/// Flutter left go out of the preview.
void answerModalFocus() {
  _flutterFocusInModal = _focusInModal.toJS;
}

@JS('flutterFocusInModal')
external set _flutterFocusInModal(JSFunction answer);

bool _focusInModal() {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null || !context.mounted) return false;
  final route = ModalRoute.of(context);
  return route != null && !route.opaque;
}
