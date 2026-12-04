/// What ui_core's modal routes share to ask their `onOpenChangeRequested`
/// before a person's close goes through. Inside ui_core; not exported.
library;

import 'package:flutter/widgets.dart';

import '../open_request.dart';

/// A route that asks [closeRequest] before a person closes it.
///
/// With [closeRequest] set, a `Navigator.maybePop` that would pop it
/// (Escape, a barrier tap, Back, its close, a drag) is refused, then asked
/// with what asked ([requestClose]'s reason, else
/// [RawOpenChangeReason.back]), and popped with its result when allowed. A
/// `PopScope` in it that refuses answers first, and the route asks nothing.
/// Null: it pops as any route does.
mixin RawRouteCloseRequests<T> on ModalRoute<T> {
  /// Asked before a person closes it; null: nothing is asked.
  RawOpenChangeRequestCallback? get closeRequest;

  // What asked the `maybePop` under way.
  RawOpenChangeReason? _pending;

  /// Whether a close is asked first.
  bool get asksBeforeClose => closeRequest != null;

  /// Closes it through `Navigator.maybePop`, asking with [reason].
  Future<bool> requestClose(RawOpenChangeReason reason) {
    final navigator = this.navigator;
    if (navigator == null) return Future<bool>.value(false);
    _pending = reason;
    return navigator.maybePop().whenComplete(() => _pending = null);
  }

  /// Asks [closeRequest] for a close that goes round `maybePop` (a side
  /// sheet's drag): true when it goes through.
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
