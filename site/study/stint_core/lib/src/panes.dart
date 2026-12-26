import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Where a list and its detail show their notices. Side by side, each pane
/// has a toaster of its own, so a notice stands in the pane it is about and
/// never across the seam between them; narrow, the list is the page and the
/// detail a page pushed over it, both under the app's toaster.
class PaneNotices {
  /// Notices in panes, each in the look's [toaster].
  PaneNotices(this.toaster);

  /// The look's toaster around a pane.
  final Widget Function(Widget pane) toaster;

  final GlobalKey _list = GlobalKey(debugLabel: 'list pane notices');
  final GlobalKey _detail = GlobalKey(debugLabel: 'detail pane notices');

  /// Whether a list-detail [width] wide sets its panes side by side: from
  /// 840, the expanded window class, as `RawListDetail` does by default.
  static bool sideBySideAt(double width) => width >= 840;

  /// [child], the list pane, in a toaster of its own when [sideBySide], and
  /// a pane Tab walks whole ([StintPane]). The list keeps its state as the
  /// window crosses the width.
  Widget list({required bool sideBySide, required Widget child}) {
    final keyed = KeyedSubtree(key: _list, child: child);
    return sideBySide ? StintPane.list(child: toaster(keyed)) : keyed;
  }

  /// [child], the detail pane, in a toaster of its own when [sideBySide], and
  /// a pane Tab walks whole ([StintPane]).
  Widget detail({required bool sideBySide, required Widget child}) => sideBySide
      ? StintPane.detail(
          child: toaster(
            _DetailPane(
              child: KeyedSubtree(key: _detail, child: child),
            ),
          ),
        )
      : child;

  /// Where a notice about the list shows from: inside the list's toaster
  /// when it has one, else [fallback].
  BuildContext forList(BuildContext fallback) =>
      _list.currentContext ?? fallback;

  /// Where a notice about the open item shows from: inside the detail's
  /// toaster when it has one, else [fallback].
  BuildContext forDetail(BuildContext fallback) =>
      _detail.currentContext ?? fallback;
}

/// The panes of a page, as the keyboard walks them.
enum StintPaneKind {
  /// The page under the app's bars and beside its sidebar: all a place shows.
  body,

  /// A list beside its detail.
  list,

  /// The open item beside its list.
  detail,
}

/// [child] as one pane of the page, which Tab walks whole.
///
/// Read in one reading order, a page of panes side by side zigzags by
/// height: from the list's search to the task's first crumb, back to the
/// list's filters, then the task's tabs. As a [FocusTraversalGroup] each pane
/// is one stop among its neighbours, so Tab finishes the app's bars and its
/// sidebar, then the page: the list, then the open task. Shift+Tab walks the
/// same path back. The panes keep the reading order among them, so right to
/// left they follow the mirrored layout.
class StintPane extends StatelessWidget {
  /// The page under the app's bars and beside its sidebar.
  const StintPane.body({super.key, this.policy, required this.child})
    : kind = StintPaneKind.body;

  /// A list beside its detail.
  const StintPane.list({super.key, required this.child})
    : kind = StintPaneKind.list,
      policy = null;

  /// The open item beside its list.
  const StintPane.detail({super.key, required this.child})
    : kind = StintPaneKind.detail,
      policy = null;

  /// Which pane it is.
  final StintPaneKind kind;

  /// The look's own order inside it, where its package has one;
  /// [StintPaneTraversalPolicy] when null.
  final FocusTraversalPolicy? policy;

  /// What the pane holds.
  final Widget child;

  /// The nearest pane round [context], or null outside every pane.
  static StintPaneKind? of(BuildContext context) =>
      context.findAncestorWidgetOfExactType<StintPane>()?.kind;

  @override
  Widget build(BuildContext context) => FocusTraversalGroup(
    policy: policy ?? StintPaneTraversalPolicy(),
    child: child,
  );
}

/// A pane's reading order, with each scroll view in it walked whole and
/// kept where its viewport stands: a key that stands over a list as it
/// scrolls (a floating New task, a pinned Save) comes before or after the
/// list's rows, never between two of them as they pass under it. Placed by
/// its first row instead, a list scrolled down (its first built row above
/// the pane's top keys) would move in the order as it scrolled, and Shift+Tab
/// would not retrace Tab.
class StintPaneTraversalPolicy extends ReadingOrderTraversalPolicy {
  /// A pane's reading order, its scroll views walked whole.
  StintPaneTraversalPolicy({super.requestFocusCallback});

  @override
  Iterable<FocusNode> sortDescendants(
    Iterable<FocusNode> descendants,
    FocusNode currentNode,
  ) {
    final sorted = super.sortDescendants(descendants, currentNode).toList();
    final views = <FocusNode, ScrollableState?>{
      for (final node in sorted) node: _outerView(node),
    };
    if (views.values.every((view) => view == null)) return sorted;
    // Each scroll view's controls, in their reading order, under the
    // viewport's rect.
    final units = <ScrollableState, List<FocusNode>>{};
    for (final node in sorted) {
      final view = views[node];
      if (view != null) units.putIfAbsent(view, () => []).add(node);
    }
    final rtl =
        Directionality.maybeOf(currentNode.context!) == TextDirection.rtl;
    final pending = [
      for (final MapEntry(key: view, value: nodes) in units.entries)
        (rect: _rectOf(view) ?? nodes.first.rect, nodes: nodes),
    ]..sort((a, b) => a.rect.top.compareTo(b.rect.top));
    final out = <FocusNode>[];
    for (final node in sorted) {
      if (views[node] != null) continue;
      while (pending.isNotEmpty &&
          !_before(node.rect, pending.first.rect, rtl)) {
        out.addAll(pending.removeAt(0).nodes);
      }
      out.add(node);
    }
    for (final unit in pending) {
      out.addAll(unit.nodes);
    }
    return out;
  }

  /// Whether a control at [node] comes before a scroll view at [view]: it
  /// stands above it, or beside it on its leading side.
  static bool _before(Rect node, Rect view, bool rtl) {
    if (node.bottom <= view.top + 1) return true;
    if (node.top >= view.bottom - 1) return false;
    return rtl ? node.left >= view.right - 1 : node.right <= view.left + 1;
  }

  static Rect? _rectOf(ScrollableState view) {
    final box = view.context.findRenderObject();
    if (box is! RenderBox || !box.hasSize || !box.attached) return null;
    return MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    );
  }

  /// The outermost scroll view round [node] inside the group this policy
  /// sorts, or null.
  ScrollableState? _outerView(FocusNode node) {
    final context = node.context;
    if (context == null) return null;
    ScrollableState? view;
    context.visitAncestorElements((element) {
      final widget = element.widget;
      if (widget is FocusTraversalGroup && identical(widget.policy, this)) {
        return false;
      }
      if (element is StatefulElement && element.state is ScrollableState) {
        view = element.state as ScrollableState;
      }
      return true;
    });
    return view;
  }
}

/// A page as wide as its place, under the tabs that turn it into a list beside
/// its detail and back: Team, whose other view is Projects.
///
/// Tabs that change the page stand in one place on all of its pages, so the
/// pointer that pressed one is still on it, and their mark goes from word to
/// word and nowhere else. On a wide window the [tabs] stand here as they do
/// over the list, at its edge and as wide as it is, with the [body] under them
/// from the same edge, at most [measure] wide. Where the list is the page, the
/// two are as wide as the page.
///
/// It stands in the look's own page, held to no measure there: what the page
/// leaves of the [place] beside it are its margins, the same as the list's.
class TabbedPage extends StatelessWidget {
  /// A [body] under [tabs] in a place [place] wide.
  const TabbedPage({
    super.key,
    required this.place,
    required this.tabs,
    required this.body,
    required this.spacing,
    this.measure = double.infinity,
    this.margins,
    this.seam = 0,
    this.listWidth = 400,
  });

  /// How wide the place is, the page's margins and all.
  final double place;

  /// The control over the place's views.
  final Widget tabs;

  /// What the view shows.
  final Widget body;

  /// The room between the [tabs] and the [body].
  final double spacing;

  /// The widest the [body] goes beside no list.
  final double measure;

  /// The page's margins, both sides together, where the page keeps to a
  /// column of its own: its width then says nothing of them.
  final double? margins;

  /// What the line between the list and its detail takes from the list.
  final double seam;

  /// The list pane's width, its margins and all.
  final double listWidth;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, box) {
      final page = box.maxWidth;
      final sideBySide = PaneNotices.sideBySideAt(place);
      final list = listWidth - seam - (margins ?? place - page);
      return SizedBox(
        width: page,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: spacing,
          children: [
            SizedBox(width: sideBySide ? list : page, child: tabs),
            SizedBox(
              width: sideBySide ? math.min(measure, page) : page,
              child: body,
            ),
          ],
        ),
      );
    },
  );
}

/// Marks a detail pane with a toaster of its own.
class _DetailPane extends InheritedWidget {
  const _DetailPane({required super.child});

  @override
  bool updateShouldNotify(_DetailPane oldWidget) => false;
}

/// Room at the end of a detail pane's scroll for the pane's notices: an
/// action scrolled to the end (Save) stands above a notice rather than under
/// it, as Material moves its floating button clear of a snack bar. It takes
/// room only in a detail pane of [PaneNotices]; narrow, the detail is a page
/// under the app's toaster, which keeps its foot clear.
class ToastClearance extends StatelessWidget {
  /// Room for the look's notice band, [band] tall at text scale 1 (a notice
  /// and its margin over the pane's foot), and 8 more above it, less the
  /// [after] the scroll already ends with under the action.
  const ToastClearance({super.key, required this.band, required this.after});

  /// The look's notice band at text scale 1.
  final double band;

  /// The room the scroll already ends with under the action.
  final double after;

  @override
  Widget build(BuildContext context) {
    if (context.dependOnInheritedWidgetOfExactType<_DetailPane>() == null) {
      return const SizedBox.shrink();
    }
    final room = MediaQuery.textScalerOf(context).scale(band) + 8 - after;
    return SizedBox(height: room > 0 ? room : 0);
  }
}
