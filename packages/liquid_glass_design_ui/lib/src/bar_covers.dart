import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// What the bar over a page covers of it now: all of it at the top of the page, less as its large title goes, and only what stays there while it
/// is away. Not exported.
///
/// It is reckoned when it is asked for, so that it is right in a list's layout too, and follows the page only while somebody listens.
class BarCovers extends ChangeNotifier implements ValueListenable<EdgeInsets> {
  EdgeInsets _rest = EdgeInsets.zero;
  double _least = 0, _goes = 0, _away = 0;
  ScrollController? _scroll;
  bool _listens = false, _soon = false, _gone = false;
  EdgeInsets? _told;

  /// The bar covers [rest] with the page at its top, and [least] from the top once it has scrolled that far, of which [goes] is free while the
  /// bar is away; [scroll] is the page's.
  void update({
    required EdgeInsets rest,
    required double least,
    required double goes,
    required ScrollController? scroll,
  }) {
    _rest = rest;
    _least = math.min(least, rest.top);
    _goes = math.min(goes, _least);
    if (scroll != _scroll) {
      if (_listens) _scroll?.removeListener(_tell);
      _scroll = scroll;
      if (_listens) scroll?.addListener(_tell);
    }
    _tell();
  }

  /// How far the bar has gone away as the page is scrolled: 0 there, 1 away.
  set away(double away) {
    if (away == _away) return;
    _away = away;
    _tell();
  }

  @override
  EdgeInsets get value {
    final top = math.max(_rest.top - _scrolled, _least) - _goes * _away;
    return top == _rest.top ? _rest : _rest.copyWith(top: top);
  }

  // How far the page is from its top.
  double get _scrolled {
    final scroll = _scroll;
    if (scroll == null || scroll.positions.length != 1) return 0;
    final page = scroll.position;
    if (!page.hasPixels || !page.hasContentDimensions) return 0;
    return math.max(page.pixels - page.minScrollExtent, 0);
  }

  void _tell() {
    if (!_listens || _soon || value == _told) return;
    // Those who listen may not be built anew while something is being built.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      _soon = true;
      SchedulerBinding.instance.addPostFrameCallback((_) {
        _soon = false;
        if (!_gone) _tell();
      });
      return;
    }
    _told = value;
    notifyListeners();
  }

  @override
  void addListener(VoidCallback listener) {
    super.addListener(listener);
    if (_listens) return;
    _listens = true;
    _told = value;
    _scroll?.addListener(_tell);
  }

  @override
  void removeListener(VoidCallback listener) {
    super.removeListener(listener);
    if (!_listens || hasListeners) return;
    _listens = false;
    _scroll?.removeListener(_tell);
  }

  @override
  void dispose() {
    _gone = true;
    if (_listens) _scroll?.removeListener(_tell);
    super.dispose();
  }
}
