/// How the contents of a page find its headings and go to them. Inside ui_core;
/// not exported.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../contents.dart';
import '../sliver_list.dart';
import 'bars_over.dart';
import 'going.dart';

const _duration = Duration(milliseconds: 400);
const _curve = Curves.easeInOutCubic;

/// The headings of the contents around.
class ContentsScope extends InheritedWidget {
  /// Creates it.
  const ContentsScope({
    super.key,
    required this.headings,
    required super.child,
  });

  /// What they tell.
  final ContentsHeadings headings;

  @override
  bool updateShouldNotify(ContentsScope old) =>
      !identical(old.headings, headings);
}

/// The headings of a page, as they come and go. Tells when they change.
class ContentsHeadings extends ChangeNotifier {
  final _boxes = <RenderContentsHeading>{};
  final _lists = <RenderRawSliverList, BuildContext>{};

  /// [heading] is there.
  void add(RenderContentsHeading heading) {
    if (_boxes.add(heading)) notifyListeners();
  }

  /// [heading] is gone.
  void remove(RenderContentsHeading heading) {
    if (_boxes.remove(heading)) notifyListeners();
  }

  /// [list], built at [context], is there.
  void addList(RenderRawSliverList list, BuildContext context) {
    _lists[list] = context;
    if (list.headings.isNotEmpty) notifyListeners();
  }

  /// [list] is gone.
  void removeList(RenderRawSliverList list) {
    _lists.remove(list);
    if (list.headings.isNotEmpty) notifyListeners();
  }

  /// A heading is another one.
  void changed() => notifyListeners();

  /// All headings in the order of the page, as far as they are in the scroll
  /// view that has the most of them.
  ///
  /// They are in the order of the tree, which stands before anything is laid
  /// out.
  List<ContentsPlace> find(RenderObject? page) {
    if (page == null) return const [];
    final homes = <RenderObject, ScrollableState>{};
    for (final box in _boxes) {
      if (_homeOf(box.context) case (final home, list: null)) {
        homes[box] = home;
      }
    }
    for (final MapEntry(key: list, value: context) in _lists.entries) {
      if (list.headings.isEmpty || !list.attached) continue;
      if (_homeOf(context) case (final home, list: _)) homes[list] = home;
    }
    final count = <ScrollableState, int>{};
    var left = homes.length;
    final found = <ContentsPlace>[];
    void look(RenderObject object) {
      if (left == 0) return;
      if (homes[object] case final home?) {
        left--;
        if (object is RenderContentsHeading) {
          found.add(_BoxPlace(object, home));
        } else if (object is RenderRawSliverList) {
          for (final row in object.headings.keys.toList()..sort()) {
            found.add(_RowPlace(object, row, home));
          }
        }
        count[home] =
            (count[home] ?? 0) +
            (object is RenderRawSliverList ? object.headings.length : 1);
      }
      // What isn't shown isn't read.
      if (object is RenderOffstage && object.offstage) return;
      if (object is RenderIndexedStack) {
        return object.visitChildrenForSemantics(look);
      }
      object.visitChildren(look);
    }

    look(page);
    ScrollableState? most;
    for (final MapEntry(key: home, value: many) in count.entries) {
      if (most == null || many > count[most]!) most = home;
    }
    return [
      for (final place in found)
        if (identical(place.home, most)) place,
    ];
  }

  /// A heading in a list of Flutter's that builds its rows as they come into
  /// sight, if there is one.
  RenderContentsHeading? get lazy => _boxes
      .where((box) => _homeOf(box.context)?.list is! RenderRawSliverList?)
      .firstOrNull;

  /// What stands for [place] in the tree, if it is built.
  RenderContentsHeading? builtFor(ContentsPlace place) => switch (place) {
    _BoxPlace(:final box) => box,
    _RowPlace(:final list, :final entry) =>
      _boxes.where((box) => box.entry == entry && box._isIn(list)).firstOrNull,
  };

  // The scroll view that a heading goes up and down with, and the list in
  // between whose rows come and go.
  static (ScrollableState, {RenderObject? list})? _homeOf(
    BuildContext context,
  ) {
    ScrollableState? home;
    RenderObject? list;
    context.visitAncestorElements((element) {
      if (element.widget is ContentsScope) return false;
      if (element is StatefulElement) {
        if (element.state case final ScrollableState state) {
          home = state;
          return false;
        }
      } else if (element is SliverMultiBoxAdaptorElement) {
        list ??= element.renderObject;
      }
      return true;
    });
    final found = home;
    if (found == null ||
        axisDirectionToAxis(found.axisDirection) == Axis.horizontal) {
      return null;
    }
    return (found, list: list);
  }
}

/// A heading of a page, and where it is.
sealed class ContentsPlace {
  ContentsPlace(this.home);

  /// The scroll view it is in.
  final ScrollableState home;

  /// What it says.
  RawContentsEntry get entry;

  RenderBox get _object => _viewport as RenderBox;
  RenderAbstractViewport get _viewport;
  RenderObject get _shown;

  // How far from the top of what shows a heading stands that was gone to: under
  // the bars, less what the scroll view counts itself.
  double get _bars {
    final viewport = _viewport;
    var pinned = 0.0;
    if (viewport is RenderViewportBase) {
      RenderObject child = _shown;
      while (child.parent != null && !identical(child.parent, viewport)) {
        child = child.parent!;
      }
      if (child is RenderSliver) {
        pinned =
            child.constraints.precedingScrollExtent -
            viewport.getOffsetToReveal(child, 0).offset;
      }
    }
    return math.max(0, barsOver(home.context, view: _object).top - pinned);
  }

  /// Whether it stands at most [under] the place where a heading stands that
  /// was gone to.
  bool isPassed(double under);

  /// Goes there; [atOnce] without a way that one sees.
  Future<void> show({bool atOnce = false});
}

class _BoxPlace extends ContentsPlace {
  _BoxPlace(this.box, super.home);

  final RenderContentsHeading box;

  // The room over a heading that was gone to.
  static const _air = 16.0;

  @override
  RawContentsEntry get entry => box.entry;

  @override
  RenderAbstractViewport get _viewport => RenderAbstractViewport.of(box);

  @override
  RenderObject get _shown => box;

  // The scroll offset with which it stands at its place.
  double get _start =>
      _viewport.getOffsetToReveal(box, 0).offset - _bars - _air;

  @override
  bool isPassed(double under) =>
      box.attached && _start <= home.position.pixels + under + 1;

  @override
  Future<void> show({bool atOnce = false}) {
    final position = home.position;
    if (!box.attached || !position.hasContentDimensions) return Future.value();
    final to = clampDouble(
          _start,
          position.minScrollExtent,
          position.maxScrollExtent,
        ),
        way = to - position.pixels,
        screen = position.viewportDimension;
    if (atOnce || position is! ScrollActivityDelegate) {
      position.jumpTo(to);
      return Future.value();
    }
    if (way.abs() > 2 * screen) position.jumpTo(to - way.sign * screen);
    final going = Going(
      position,
      target: () => box.attached ? _start : null,
      duration: _duration,
      curve: _curve,
    );
    position.beginActivity(going);
    return going.done;
  }
}

class _RowPlace extends ContentsPlace {
  _RowPlace(this.list, this.row, super.home);

  final RenderRawSliverList list;
  final int row;

  @override
  RawContentsEntry get entry => list.headings[row]!;

  @override
  RenderAbstractViewport get _viewport => RenderAbstractViewport.of(list);

  @override
  RenderObject get _shown => list;

  @override
  bool isPassed(double under) =>
      list.attached &&
      list.geometry != null &&
      list.rowAt(
            home.position.pixels +
                under +
                1 +
                _bars -
                _viewport.getOffsetToReveal(list, 0).offset,
          ) >=
          row;

  @override
  Future<void> show({bool atOnce = false}) => list.attached
      ? list.show(
          row,
          alignment: 0,
          duration: atOnce ? Duration.zero : _duration,
          curve: _curve,
        )
      : Future.value();
}

/// The place of a heading, for the contents around.
class ContentsHeadingBox extends SingleChildRenderObjectWidget {
  /// Creates it.
  const ContentsHeadingBox({
    super.key,
    required this.entry,
    required this.node,
    required this.headings,
    required super.child,
  });

  /// What it says.
  final RawContentsEntry entry;

  /// Takes the focus when someone goes there by keys.
  final FocusNode node;

  /// The contents'.
  final ContentsHeadings headings;

  @override
  RenderContentsHeading createRenderObject(BuildContext context) =>
      RenderContentsHeading(context, entry, node, headings);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderContentsHeading renderObject,
  ) => renderObject
    ..entry = entry
    ..node = node
    ..headings = headings;
}

/// The render object of a [ContentsHeadingBox].
class RenderContentsHeading extends RenderProxyBox {
  /// Creates it.
  RenderContentsHeading(this.context, this._entry, this.node, this._headings);

  /// Where it was built.
  final BuildContext context;

  /// See [ContentsHeadingBox.node].
  FocusNode node;

  /// See [ContentsHeadingBox.entry].
  RawContentsEntry get entry => _entry;
  RawContentsEntry _entry;
  set entry(RawContentsEntry value) {
    if (value == _entry) return;
    _entry = value;
    if (attached) _headings.changed();
  }

  /// See [ContentsHeadingBox.headings].
  ContentsHeadings get headings => _headings;
  ContentsHeadings _headings;
  set headings(ContentsHeadings value) {
    if (identical(value, _headings)) return;
    if (attached) _headings.remove(this);
    _headings = value;
    if (attached) _headings.add(this);
  }

  bool _isIn(RenderObject other) {
    for (var up = parent; up != null; up = up.parent) {
      if (identical(up, other)) return true;
    }
    return false;
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _headings.add(this);
  }

  @override
  void detach() {
    _headings.remove(this);
    super.detach();
  }
}

/// The rows of [list], with those marked that are headings.
///
/// A row is marked inside what Flutter puts round it, which has to be next to
/// the list. The rows of a delegate of the app's own stay as they are: then the
/// focus doesn't go along to one.
SliverChildDelegate markHeadings(
  SliverChildDelegate list,
  Map<int, RawContentsEntry> headings,
) {
  Widget marked(int index, Widget row) {
    final entry = headings[index], key = row.key;
    return entry == null
        ? row
        : RawContentsHeading(
            key: key is GlobalKey ? null : key,
            label: entry.label,
            id: entry.id,
            level: entry.level,
            includeSemantics: false,
            child: row,
          );
  }

  return switch (list) {
    SliverChildBuilderDelegate() => SliverChildBuilderDelegate(
      (context, index) => switch (list.builder(context, index)) {
        final row? => marked(index, row),
        null => null,
      },
      findChildIndexCallback: list.findChildIndexCallback,
      childCount: list.childCount,
      addAutomaticKeepAlives: list.addAutomaticKeepAlives,
      addRepaintBoundaries: list.addRepaintBoundaries,
      addSemanticIndexes: list.addSemanticIndexes,
      semanticIndexCallback: list.semanticIndexCallback,
      semanticIndexOffset: list.semanticIndexOffset,
    ),
    SliverChildListDelegate() => SliverChildListDelegate(
      [for (final (index, row) in list.children.indexed) marked(index, row)],
      addAutomaticKeepAlives: list.addAutomaticKeepAlives,
      addRepaintBoundaries: list.addRepaintBoundaries,
      addSemanticIndexes: list.addSemanticIndexes,
      semanticIndexCallback: list.semanticIndexCallback,
      semanticIndexOffset: list.semanticIndexOffset,
    ),
    _ => list,
  };
}
