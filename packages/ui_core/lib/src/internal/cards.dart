/// Where the cards of a grid lie, which of them an arrow key goes to, and which
/// of them a frame touches that a mouse draws. Inside ui_core; not exported.
library;

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// The card of [places] that lies next to [at] on its [way] side: for up and
/// down the nearest one of the next row, else the next one in the same row.
///
/// Null when there is none there.
K? cardNextTo<K>(Map<K, Rect> places, K at, TraversalDirection way) {
  final here = places[at]!;
  final ahead = <(K, Rect)>[
    for (final MapEntry(:key, value: there) in places.entries)
      if (switch (way) {
        TraversalDirection.up => there.bottom <= here.top + _slack,
        TraversalDirection.down => there.top >= here.bottom - _slack,
        TraversalDirection.left =>
          _sameRow(here, there) && there.center.dx < here.center.dx,
        TraversalDirection.right =>
          _sameRow(here, there) && there.center.dx > here.center.dx,
      })
        (key, there),
  ];
  if (ahead.isEmpty) return null;
  double aside((K, Rect) card) => (card.$2.center.dx - here.center.dx).abs();
  (K, Rect) least(Iterable<(K, Rect)> cards, double Function((K, Rect)) of) =>
      cards.reduce((a, b) => of(b) < of(a) ? b : a);
  if (way == TraversalDirection.left || way == TraversalDirection.right) {
    return least(ahead, aside).$1;
  }
  final near = least(
    ahead,
    (card) => way == TraversalDirection.up ? -card.$2.bottom : card.$2.top,
  );
  return least(ahead.where((card) => _sameRow(near.$2, card.$2)), aside).$1;
}

// Cards without a gap may share a part of a pixel.
const _slack = .5;

bool _sameRow(Rect a, Rect b) =>
    a.top < b.bottom - _slack && b.top < a.bottom - _slack;

/// How many cards stand side by side in the longest row of [places].
int cardsInRow(Iterable<Rect> places) => places.fold(
  1,
  (most, a) => math.max(most, places.where((b) => _sameRow(a, b)).length),
);

/// Whether [down] is on the background between [cards]: what hears it first is what
/// is round a card too, as what scrolls them. A button between the cards hears
/// it before that, and so does the thumb of a scrollbar.
bool isOnBackground(PointerDownEvent down, Iterable<RenderObject> cards) {
  final path = HitTestResult();
  WidgetsBinding.instance.hitTestInView(path, down.position, down.viewId);
  final first = path.path
      .map((entry) => entry.target)
      .whereType<RenderPointerListener>()
      .where(_hearsPresses)
      .firstOrNull;
  return first != null && cards.any((card) => _listenerRound(card) == first);
}

bool _hearsPresses(RenderObject it) =>
    it is RenderPointerListener && it.onPointerDown != null;

RenderObject? _listenerRound(RenderObject card) {
  var at = card.parent;
  while (at != null && !_hearsPresses(at)) {
    at = at.parent;
  }
  return at;
}

/// A frame from where a mouse was pressed to where it is, over a page that may
/// scroll meanwhile.
///
/// It knows where each card lies that the page has shown since it began, so
/// that those that have scrolled away stay in it.
class CardFrame<K> {
  /// Begins at [from] on the screen. [box] is what it is drawn in, and [list]
  /// what scrolls: something in [box], or what [box] scrolls in.
  CardFrame(this.box, {required this.list, required Offset from}) {
    to(from);
    _from = _at + _scrolled;
  }

  /// What it is drawn in.
  final RenderBox box;

  /// What scrolls; null when nothing does.
  final ScrollableState? list;

  // On the page, which goes along as it scrolls.
  late final Offset _from;
  // Where the page shows the mouse before it has scrolled at all.
  Offset _at = Offset.zero;

  final Map<K, Rect> _places = {};
  // Cards that the page went past without building them, each with the nearest
  // one above and below it in its column.
  final Map<K, (K, K)> _skipped = {};

  late final bool _scrollsInside = () {
    RenderObject? at = list?.context.findRenderObject();
    while (at != null && at != box) {
      at = at.parent;
    }
    return at != null;
  }();

  Offset get _scrolled {
    final position = list?.position;
    if (position == null || !position.hasPixels) return Offset.zero;
    return switch (position.axisDirection) {
      AxisDirection.down => Offset(0, position.pixels),
      AxisDirection.up => Offset(0, -position.pixels),
      AxisDirection.right => Offset(position.pixels, 0),
      AxisDirection.left => Offset(-position.pixels, 0),
    };
  }

  // From a place in [box] to the same place on the page.
  Offset get _toPage => _scrollsInside ? _scrolled : Offset.zero;

  Rect get _onPage => Rect.fromPoints(_from, _at + _scrolled);

  /// Where it is in [box] now.
  Rect get rect => _onPage.shift(-_toPage);

  /// The mouse has come to [at] on the screen.
  void to(Offset at) => _at = box.globalToLocal(at) + _toPage - _scrolled;

  /// The cards of [order] that [places] shows lie there in [box] now.
  void see(Map<K, Rect> places, List<K> order) {
    final known = _places.length, toPage = _toPage;
    for (final MapEntry(:key, :value) in places.entries) {
      _places[key] = value.shift(toPage);
    }
    if (_places.length != known) _findSkipped(cardsInRow(places.values), order);
  }

  /// Forgets the cards that aren't in [order] any more.
  void keep(List<K> order) {
    final left = {...order};
    _places.removeWhere((card, _) => !left.contains(card));
    _skipped.removeWhere((card, _) => !left.contains(card));
  }

  void _findSkipped(int across, List<K> order) {
    _skipped.clear();
    final first = order.indexWhere(_places.containsKey),
        last = order.lastIndexWhere(_places.containsKey);
    if (last - first + 1 == _places.length) return;
    final above = <K, K>{}, below = <K, K>{};
    for (var i = first; i <= last; i++) {
      if (_places.containsKey(order[i])) continue;
      final next = order[math.max(i - across, first)];
      above[order[i]] = above[next] ?? next;
    }
    for (var i = last; i >= first; i--) {
      if (_places.containsKey(order[i])) continue;
      final next = order[math.min(i + across, last)];
      below[order[i]] = below[next] ?? next;
      _skipped[order[i]] = (above[order[i]]!, below[order[i]]!);
    }
  }

  /// The cards that it touches; none until the mouse has moved.
  Set<K> get touched {
    final frame = _onPage;
    if (frame.size == Size.zero) return {};
    final touched = {
      for (final MapEntry(:key, :value) in _places.entries)
        if (frame.overlaps(value)) key,
    };
    return {
      ...touched,
      for (final MapEntry(:key, value: (above, below)) in _skipped.entries)
        if (touched.contains(above) && touched.contains(below)) key,
    };
  }
}
