import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The order in which the Tab key moves on a page with a
/// [SpectrumSliverAppBar]: first the bar, then the content.
///
/// [SpectrumHost] gives this order to every page in it. Set it yourself only on
/// a [FocusTraversalGroup] of your own around such a page:
///
/// ```dart
/// FocusTraversalGroup(
///   policy: SpectrumTraversalPolicy(),
///   child: page,
/// )
/// ```
///
/// {@category Navigation}
class SpectrumTraversalPolicy extends RawReadingOrderTraversalPolicy {
  /// The order. [requestFocusCallback] scrolls to the widget that gets the
  /// focus.
  SpectrumTraversalPolicy({super.requestFocusCallback = rawFocusInView});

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
      ?.getElementForInheritedWidgetOfExactType<SpectrumPinned>()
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

/// Marks a bar that stays at the top while the page scrolls.
class SpectrumPinned extends InheritedWidget {
  /// Marks [child].
  const SpectrumPinned({super.key, required super.child});

  @override
  bool updateShouldNotify(SpectrumPinned oldWidget) => false;
}
