import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The order of the Tab key on a page whose bar is in its scroll view: first
/// the bar, then the content from the top. [NothingHost] sets it for every
/// page.
///
/// A [FocusTraversalGroup] of your own around a page with a
/// [NothingSliverAppBar] needs it too:
///
/// ```dart
/// FocusTraversalGroup(
///   policy: NothingTraversalPolicy(),
///   child: page,
/// )
/// ```
///
/// {@category Navigation}
class NothingTraversalPolicy extends RawReadingOrderTraversalPolicy {
  /// The order. [requestFocusCallback] scrolls to what gets the focus.
  NothingTraversalPolicy({super.requestFocusCallback = rawFocusInView});

  @override
  Iterable<FocusNode> sortDescendants(
    Iterable<FocusNode> descendants,
    FocusNode currentNode,
  ) {
    final sorted = super.sortDescendants(descendants, currentNode).toList();
    final bars = <ScrollableState, List<FocusNode>>{};
    for (final node in sorted) {
      if (_barRound(node) case final page?) {
        (bars[page] ??= []).add(node);
      }
    }
    if (bars.isEmpty) return sorted;
    final pages = <ScrollableState, List<FocusNode>>{};
    final pageOf = <FocusNode, ScrollableState>{};
    for (final node in sorted) {
      if (_pageRound(node, bars) case final page?) {
        pageOf[node] = page;
        if (!bars[page]!.contains(node)) (pages[page] ??= []).add(node);
      }
    }
    return [
      for (final node in sorted)
        if (pageOf[node] case final page?) ...[
          // The page stands where its bar does.
          if (node == bars[page]!.first) ...[...bars[page]!, ...?pages[page]],
        ] else
          node,
    ];
  }

  // The scroll view whose bar [node] is in.
  static ScrollableState? _barRound(FocusNode node) => node.context
      ?.getElementForInheritedWidgetOfExactType<NothingPinned>()
      ?.findAncestorStateOfType<ScrollableState>();

  // Which of [bars]' scroll views holds [node].
  static ScrollableState? _pageRound(
    FocusNode node,
    Map<ScrollableState, List<FocusNode>> bars,
  ) {
    ScrollableState? page;
    node.context?.visitAncestorElements((above) {
      if (above case StatefulElement(:final ScrollableState state)
          when bars.containsKey(state)) {
        page = state;
      }
      return page == null;
    });
    return page;
  }
}

/// Marks a bar that stays at the top of its scroll view.
class NothingPinned extends InheritedWidget {
  /// Marks [child] as such a bar.
  const NothingPinned({super.key, required super.child});

  @override
  bool updateShouldNotify(NothingPinned oldWidget) => false;
}
