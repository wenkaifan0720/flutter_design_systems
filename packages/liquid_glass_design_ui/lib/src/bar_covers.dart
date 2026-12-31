import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// What the bar over a page covers of it now: all of it at the top of the page, and less as its large title goes. Not exported.
///
/// It is reckoned when it is asked for, so that it is right in a list's layout too, and follows the page only while somebody listens.
class BarCovers extends ChangeNotifier implements ValueListenable<EdgeInsets> {
  EdgeInsets _rest = EdgeInsets.zero;
  double _least = 0;
  ScrollController? _scroll;
  bool _listens = false, _telling = false, _gone = false;
  EdgeInsets? _told;

  /// The bar covers [rest] with the page at its top, and [least] from the top once it has scrolled that far; [scroll] is the page's.
  void update({
    required EdgeInsets rest,
    required double least,
    required ScrollController? scroll,
  }) {
    _rest = rest;
    _least = math.min(least, rest.top);
    if (scroll != _scroll) {
      if (_listens) _scroll?.removeListener(_moved);
      _scroll = scroll;
      if (_listens) scroll?.addListener(_moved);
    }
    // This is told as the page is built: those who listen hear of it after.
    if (!_listens || _telling || value == _told) return;
    _telling = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _telling = false;
      if (!_gone) _moved();
    });
  }

  @override
  EdgeInsets get value {
    if (_rest.top == _least) return _rest;
    final scroll = _scroll;
    if (scroll == null || scroll.positions.length != 1) return _rest;
    final page = scroll.position;
    if (!page.hasPixels || !page.hasContentDimensions) return _rest;
    final gone = math.max(page.pixels - page.minScrollExtent, 0);
    return _rest.copyWith(top: math.max(_rest.top - gone, _least));
  }

  void _moved() {
    final now = value;
    if (now == _told) return;
    _told = now;
    notifyListeners();
  }

  @override
  void addListener(VoidCallback listener) {
    super.addListener(listener);
    if (_listens) return;
    _listens = true;
    _told = value;
    _scroll?.addListener(_moved);
  }

  @override
  void removeListener(VoidCallback listener) {
    super.removeListener(listener);
    if (!_listens || hasListeners) return;
    _listens = false;
    _scroll?.removeListener(_moved);
  }

  @override
  void dispose() {
    _gone = true;
    if (_listens) _scroll?.removeListener(_moved);
    super.dispose();
  }
}
