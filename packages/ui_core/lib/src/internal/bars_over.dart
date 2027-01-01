/// How much of a scroll view the bars of its page cover. Inside ui_core; not
/// exported.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../scroll_padding.dart';

/// What the bars told of around [context] cover of [view], or without any the
/// notch and the other edges of the screen. Before it is laid out it is taken to
/// fill the page.
///
/// While a bar is on its way it is what it covers [now], else what it covers
/// once the page has scrolled.
EdgeInsets barsOver(
  BuildContext context, {
  required RenderBox? view,
  bool now = false,
}) {
  final scope = context
      .getElementForInheritedWidgetOfExactType<RawScrollPadding>();
  final told = scope?.widget as RawScrollPadding?,
      screen = context.getInheritedWidgetOfExactType<MediaQuery>()?.data;
  final bars = told == null
      ? screen?.padding ?? EdgeInsets.zero
      : (now ? told.current?.value : null) ?? told.scrolled;
  if (view == null) return bars;
  final page = told == null ? null : scope!.findRenderObject();
  final Size whole;
  if (page is RenderBox && page.hasSize) {
    whole = page.size;
  } else if (told == null && screen != null) {
    whole = screen.size;
  } else {
    return bars;
  }
  final free = bars.deflateRect(Offset.zero & whole),
      place = MatrixUtils.transformRect(
        view.getTransformTo(page),
        Offset.zero & view.size,
      );
  return EdgeInsets.fromLTRB(
    math.max(0, free.left - place.left),
    math.max(0, free.top - place.top),
    math.max(0, place.right - free.right),
    math.max(0, place.bottom - free.bottom),
  );
}
