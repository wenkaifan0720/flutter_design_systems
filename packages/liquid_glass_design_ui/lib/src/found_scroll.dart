import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'app.dart' show standsForList;

/// The controller of a bar that was given none: it holds the position of what scrolls under the bar on [page], as that list's own controller
/// does. Not exported.
///
/// That is the outermost list of the page that scrolls up and down, is in sight and begins under the bar; of several the one that takes the most
/// room. One that begins at its other end, as a chat's, is none: its first rows lie at the bottom, not under the bar.
class FoundScroll extends ScrollController {
  /// Finds nothing until it is told to [look].
  FoundScroll({required this.page, required this.under});

  /// Where the page is, once it is built.
  final Element? Function() page;

  /// How far down the bar reaches over the page.
  final double Function() under;

  // The outermost lists of the page, with those that begin at their other end; the one the bar follows, and its position.
  final _lists = <ScrollableState>[];
  ScrollableState? _list;
  ScrollPosition? _position;
  bool _looked = false, _watching = false, _done = false;

  // Whether there may be one for all it knows: the page is not laid out yet, and has lists, or parts that are built only then.
  bool _unsure = false, _later = false;

  // What the bar was last told of [none].
  bool _told = false;

  /// Whether the page is there and nothing on it scrolls under the bar.
  bool get none => _looked && !_unsure && _position == null;

  /// Looks for it the first time, while the bar over the page is built, and after that by itself. It tells no listener of it.
  void look() {
    if (_looked) return;
    _search();
    if (_looked) {
      final box = page()!.renderObject;
      if (box is RenderBox && box.hasSize) {
        _follow(_best());
      } else {
        _unsure =
            _later ||
            _lists.any((list) => list.axisDirection == AxisDirection.down);
      }
    }
    _watch();
  }

  /// Hears of [list], which has a size now or another one than before.
  void heard(ScrollableState? list) {
    // One that lies in a list of the page is none, however often it changes.
    for (var at = list; at != null; at = _around(at)) {
      if (_lists.contains(at)) return;
    }
    if (list != null) _again(true);
  }

  static ScrollableState? _around(ScrollableState list) =>
      Scrollable.maybeOf(list.context, axis: Axis.vertical);

  /// How often a page was gone through for its lists.
  @visibleForTesting
  static int walks = 0;

  // Tells the bar when it has another list than before, or has none now.
  void _again(bool search) {
    if (search || !_looked || _unsure && _later) _search();
    if (!_looked) return;
    _unsure = false;
    final other = _follow(_best());
    if (!other && none == _told) return;
    _told = none;
    notifyListeners();
  }

  void _search() {
    final from = page();
    if (from == null || !from.mounted) return;
    walks++;
    _looked = true;
    _later = false;
    _lists.clear();
    void visit(Element element) {
      if (element case StatefulElement(:final ScrollableState state)
          when axisDirectionToAxis(state.axisDirection) == Axis.vertical) {
        _lists.add(state);
        return;
      }
      if (element.widget is ConstrainedLayoutBuilder) _later = true;
      element.visitChildren(visit);
    }

    from.visitChildren(visit);
  }

  // Whether nothing between [list] and the page hides it, as tabs do with the pages that aren't chosen.
  bool _shows(ScrollableState list, Element from, RenderObject top) {
    var shows = true;
    list.context.visitAncestorElements((element) {
      if (element.widget case Visibility(visible: false)) shows = false;
      return shows && element != from;
    });
    for (
      RenderObject at = list.context.findRenderObject()!;
      shows && at != top;
    ) {
      final over = at.parent;
      if (over == null || !over.paintsChild(at)) return false;
      // Of several children a parent may draw one alone, as tabs and the pages of a Navigator do.
      if (over
          is ContainerRenderObjectMixin<
            RenderObject,
            ContainerParentDataMixin<RenderObject>
          >) {
        shows = false;
        over.visitChildrenForSemantics((child) => shows |= child == at);
      }
      at = over;
    }
    return shows;
  }

  // How much of the page [list] takes, 0 where it isn't in sight or doesn't begin under the bar.
  double _room(ScrollableState list) {
    final from = page();
    if (from == null ||
        !list.mounted ||
        list.axisDirection != AxisDirection.down) {
      return 0;
    }
    final top = from.renderObject, box = list.context.findRenderObject();
    if (top is! RenderBox ||
        !top.hasSize ||
        box is! RenderBox ||
        !box.hasSize ||
        !_shows(list, from, top)) {
      return 0;
    }
    final lies = MatrixUtils.transformRect(
          box.getTransformTo(top),
          Offset.zero & box.size,
        ),
        seen = lies.intersect(Offset.zero & top.size);
    return lies.top >= under() || seen.isEmpty ? 0 : seen.width * seen.height;
  }

  ScrollableState? _best() {
    ScrollableState? best;
    var most = 0.0;
    for (final list in _lists) {
      final room = _room(list);
      // Of two alike it stays with the one it has.
      if (room > most || room == most && room > 0 && list == _list) {
        best = list;
        most = room;
      }
    }
    return best;
  }

  bool _follow(ScrollableState? list) {
    _list = list;
    final position = list?.position;
    if (position == _position) return false;
    if (_position case final old?) {
      standsForList(old, null);
      detach(old);
    }
    _position = position;
    if (position != null) {
      attach(position);
      standsForList(position, this);
    }
    return true;
  }

  // Lists come and go, and the pages of tabs change places, without a word: it sees to that whenever something was drawn.
  void _watch() {
    if (_watching || _done) return;
    _watching = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _watching = false;
      if (_done) return;
      _again(_lists.any((list) => !list.mounted));
      _watch();
    });
  }

  @override
  void dispose() {
    _done = true;
    _follow(null);
    super.dispose();
  }
}
