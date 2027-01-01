/// Lets a route ask before it closes. Inside ui_core; not exported.
library;

import 'package:flutter/widgets.dart';

import '../open_request.dart';

/// A route that asks [closeRequest] before the user closes it, such as with
/// Escape, a tap on the barrier or the back button.
mixin RawRouteCloseRequests<T> on ModalRoute<T> {
  /// Called before the user closes the route; null always allows it.
  RawOpenChangeRequestCallback? get closeRequest;

  // What asked the `maybePop` under way.
  RawOpenChangeReason? _pending;

  /// Whether it asks before it closes.
  bool get asksBeforeClose => closeRequest != null;

  /// What closes the route while a `PopScope` in it is asked; null for a back,
  /// and for a `maybePop` of the app.
  RawOpenChangeReason? get closeReason => _pending;

  /// Closes the route if [closeRequest] allows it, and gives it [reason].
  Future<bool> requestClose(RawOpenChangeReason reason) {
    final navigator = this.navigator;
    if (navigator == null) return Future<bool>.value(false);
    _pending = reason;
    return navigator.maybePop().whenComplete(() => _pending = null);
  }

  /// Whether [closeRequest] allows a close for [reason], for a close without
  /// `maybePop`, such as a drag.
  bool allowsClose(RawOpenChangeReason reason) =>
      closeRequest?.call(RawOpenChangeRequest(open: false, reason: reason)) ??
      true;

  @override
  RoutePopDisposition get popDisposition {
    final theirs = super.popDisposition;
    if (closeRequest == null ||
        willHandlePopInternally ||
        theirs != RoutePopDisposition.pop) {
      return theirs;
    }
    return RoutePopDisposition.doNotPop;
  }

  @override
  void onPopInvokedWithResult(bool didPop, T? result) {
    super.onPopInvokedWithResult(didPop, result);
    final reason = _pending ?? RawOpenChangeReason.back;
    _pending = null;
    if (didPop ||
        closeRequest == null ||
        willHandlePopInternally ||
        super.popDisposition != RoutePopDisposition.pop) {
      return;
    }
    if (allowsClose(reason) && isCurrent) navigator?.pop(result);
  }
}
