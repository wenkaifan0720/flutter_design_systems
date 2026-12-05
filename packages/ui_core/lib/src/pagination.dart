/// Pagination: [RawPageWindow], which pages a bar shows around the current
/// one and where it folds the rest into gaps, and [RawPagination], the bar's
/// behaviour: a key per page, the current one marked, a step either way.
/// The design system paints every key, gap and step through builders and
/// lays them out.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/widgets.dart';

import 'localizations.dart';
import 'pressable.dart';

/// One place in a page bar: a page, or a gap standing for the pages it
/// hides. Pages count from 0.
///
/// {@category Navigation & shell}
@immutable
class RawPageItem {
  /// The key for [page].
  const RawPageItem.page(int page) : first = page, last = page, isGap = false;

  /// A gap hiding the pages from [first] to [last].
  const RawPageItem.gap(this.first, this.last)
    : assert(first <= last, 'a gap hides at least one page'),
      isGap = true;

  /// The page, or the first page a gap hides.
  final int first;

  /// The page, or the last page a gap hides.
  final int last;

  /// Whether this is a gap rather than a page.
  final bool isGap;

  /// The page; null for a gap.
  int? get page => isGap ? null : first;

  /// How many pages a gap hides; 0 for a page.
  int get hidden => isGap ? last - first + 1 : 0;

  @override
  bool operator ==(Object other) =>
      other is RawPageItem &&
      other.first == first &&
      other.last == last &&
      other.isGap == isGap;

  @override
  int get hashCode => Object.hash(first, last, isGap);

  @override
  String toString() => isGap ? 'gap $first-$last' : 'page $first';
}

/// How a [RawPageWindow] shapes its window.
///
/// {@category Navigation & shell}
enum RawPageWindowShape {
  /// The boundary pages, the current page and its siblings, nothing more:
  /// the bar is shortest, and grows and shrinks as the current page moves.
  compact,

  /// As [compact], and near an end the pages after the boundary pages run
  /// on to 2 × siblings + 1, so the first gap stands that far in; up to
  /// 2 × boundaries + 2 × siblings + 3 pages, all show.
  endRuns,

  /// The same number of places at every page, 2 × boundaries + 2 ×
  /// siblings + 3, a gap counting as one (MUI's `usePagination`): near an
  /// end the run there grows to fill the place a gap would take, so the
  /// keys don't shift as the current page moves. Up to that many pages, all
  /// show.
  stable,
}

/// Builds a page window: the [RawPageItem]s for a current page of a count.
///
/// {@category Navigation & shell}
typedef RawPageItemsBuilder = List<RawPageItem> Function(int page, int count);

/// Which pages a page bar shows around the current one, and where it folds the
/// rest into gaps: the [boundaries] pages at each end, the [siblings] on either
/// side of the current page, shaped by [shape]; with [fillSingleGaps], a gap
/// that would hide a single page shows that page instead. [RawPageWindow.from]
/// takes a design system's own window. For page 4 of 12, a compact window gives
/// 0, a gap over 1 and 2, then 3, 4 and 5, a gap over 6 to 10, and 11.
///
/// ```dart
/// const RawPageWindow(shape: RawPageWindowShape.compact).itemsFor(4, 12)
/// ```
///
/// {@category Navigation & shell}
@immutable
class RawPageWindow {
  /// A window of [shape] with [siblings] either side of the current page and
  /// [boundaries] at each end.
  const RawPageWindow({
    this.siblings = 1,
    this.boundaries = 1,
    this.shape = RawPageWindowShape.stable,
    this.fillSingleGaps = true,
  }) : assert(siblings >= 0, 'siblings is not negative'),
       assert(boundaries >= 0, 'boundaries is not negative'),
       _items = null;

  /// A design system's own window, built by [items].
  const RawPageWindow.from(RawPageItemsBuilder items)
    : _items = items,
      siblings = 1,
      boundaries = 1,
      shape = RawPageWindowShape.stable,
      fillSingleGaps = true;

  /// How many pages show on either side of the current page.
  final int siblings;

  /// How many pages show at each end.
  final int boundaries;

  /// How the window grows near the ends.
  final RawPageWindowShape shape;

  /// Whether a gap that would hide a single page shows that page instead.
  final bool fillSingleGaps;

  final RawPageItemsBuilder? _items;

  /// The places a bar shows for [page] of [count] pages, in order, from
  /// page 0.
  List<RawPageItem> itemsFor(int page, int count) {
    final own = _items;
    if (own != null) return own(page, count);
    if (count <= 0) return const [];
    final n = count;
    final p = page.clamp(0, n - 1) + 1;
    final s = siblings;
    final b = boundaries;
    final all = shape != RawPageWindowShape.compact && n <= 2 * b + 2 * s + 3;
    // Pages from 1 here, the way the shapes read.
    final shown = List<bool>.filled(n + 2, all);
    void show(int from, int to) {
      for (var i = math.max(from, 1); i <= math.min(to, n); i++) {
        shown[i] = true;
      }
    }

    if (!all) {
      show(1, b);
      show(n - b + 1, n);
      show(p - s, p + s);
      if (shape != RawPageWindowShape.compact) {
        final run = shape == RawPageWindowShape.stable ? 2 * s + 2 : 2 * s + 1;
        if (p <= b + s + 1) show(b + 1, b + run);
        if (p >= n - b - s) show(n - b - run + 1, n - b);
      }
    }
    final out = <RawPageItem>[];
    var i = 1;
    while (i <= n) {
      if (shown[i]) {
        out.add(RawPageItem.page(i - 1));
        i++;
        continue;
      }
      var j = i;
      while (j < n && !shown[j + 1]) {
        j++;
      }
      out.add(
        fillSingleGaps && j == i
            ? RawPageItem.page(i - 1)
            : RawPageItem.gap(i - 1, j - 1),
      );
      i = j + 1;
    }
    return out;
  }

  @override
  bool operator ==(Object other) =>
      other is RawPageWindow &&
      other.siblings == siblings &&
      other.boundaries == boundaries &&
      other.shape == shape &&
      other.fillSingleGaps == fillSingleGaps &&
      other._items == _items;

  @override
  int get hashCode =>
      Object.hash(siblings, boundaries, shape, fillSingleGaps, _items);

  @override
  String toString() => _items != null
      ? 'RawPageWindow.from(…)'
      : 'RawPageWindow(siblings: $siblings, boundaries: $boundaries, '
            'shape: ${shape.name}, fillSingleGaps: $fillSingleGaps)';
}

/// What a [RawPagination]'s item builder paints from: a page's key or a gap.
///
/// {@category Navigation & shell}
@immutable
class RawPageItemDetails {
  /// An item's details; the bar makes them.
  const RawPageItemDetails({
    required this.item,
    required this.current,
    required this.count,
    required this.states,
  });

  /// The page, or the gap.
  final RawPageItem item;

  /// Whether this is the current page's key.
  final bool current;

  /// How many pages there are.
  final int count;

  /// The key's states: [WidgetState.selected] on the current page;
  /// [WidgetState.disabled] while the bar is off; hovered, focused and
  /// pressed as a [RawButton]'s. A gap's are only selected (never) and
  /// disabled.
  final Set<WidgetState> states;

  /// Whether the key takes presses.
  bool get enabled => !states.contains(WidgetState.disabled);
}

/// A step key in a [RawPagination].
///
/// {@category Navigation & shell}
enum RawPageStep {
  /// To the page before.
  previous,

  /// To the page after.
  next,
}

/// What a [RawPagination]'s step builder paints from.
///
/// {@category Navigation & shell}
@immutable
class RawPageStepDetails {
  /// A step's details; the bar makes them.
  const RawPageStepDetails({
    required this.step,
    required this.target,
    required this.states,
  });

  /// Which step.
  final RawPageStep step;

  /// The page it goes to; null at the end it can't pass.
  final int? target;

  /// Its states, as a [RawButton]'s: [WidgetState.disabled] at the end it
  /// can't pass and while the bar is off.
  final Set<WidgetState> states;

  /// Whether it takes presses.
  bool get enabled => !states.contains(WidgetState.disabled);
}

/// The built parts of a [RawPagination], for its layout builder.
///
/// {@category Navigation & shell}
@immutable
class RawPaginationParts {
  /// A bar's parts; the bar makes them.
  const RawPaginationParts({
    required this.items,
    required this.places,
    required this.page,
    required this.count,
    this.previous,
    this.next,
  });

  /// The page keys and gaps, in order.
  final List<Widget> items;

  /// What each of [items] stands for, in the same order: a page's key or a
  /// gap.
  final List<RawPageItem> places;

  /// The previous step; null without a step builder.
  final Widget? previous;

  /// The next step; null without a step builder.
  final Widget? next;

  /// The current page.
  final int page;

  /// How many pages there are.
  final int count;
}

/// Paints a page key or a gap of a [RawPagination].
///
/// {@category Navigation & shell}
typedef RawPageItemBuilder = Widget Function(
  BuildContext context,
  RawPageItemDetails details,
);

/// Paints a step of a [RawPagination].
///
/// {@category Navigation & shell}
typedef RawPageStepBuilder = Widget Function(
  BuildContext context,
  RawPageStepDetails details,
);

/// Lays out a [RawPagination]'s parts.
///
/// {@category Navigation & shell}
typedef RawPaginationLayoutBuilder = Widget Function(
  BuildContext context,
  RawPaginationParts parts,
);

/// What a screen reader calls a page's key.
///
/// {@category Navigation & shell}
typedef RawPageLabel = String Function(int page);

/// A bar of page keys: the pages [window] shows around the current [page]
/// of [count], gaps for the rest, and a step either way.
///
/// ## Anatomy
///
/// [itemBuilder] paints each page's key and each gap
/// ([RawPageItemDetails.item] says which); [stepBuilder], when given,
/// paints the previous and next steps. [layoutBuilder] lays the parts out
/// (by default a row: previous, the items, next); a narrow bar may lay out
/// only its steps and a "3 of 12" of its own. Pages count from 0; a design
/// system shows page + 1.
///
/// ## States
///
/// The current page's key is selected; it stays an enabled
/// key, and a press on it does nothing (it is where you are). A step is
/// disabled at the end it can't pass. While [onChanged] is null every key
/// and step is disabled. Keys are hovered, focused and pressed as
/// [RawButton]s.
///
/// ## Pointer
///
/// A press on a page's key calls [onChanged] with its page; a
/// step, with the page before or after. The cursor is a click over a key
/// that takes presses (the current page's too) and the basic arrow over
/// one that doesn't ([mouseCursor]).
///
/// ## Keyboard
///
/// Each key and step is a button in the focus order: Tab
/// reaches it, Space and Enter press it. A key keeps its focus as the
/// window moves while its page still shows.
///
/// ## Screen reader
///
/// Each page's key is a button named by
/// [semanticPageLabel] (by default the localized "3 of 12"), the current
/// one selected; the steps are buttons named "Previous page" and "Next
/// page", localized; gaps, and anything else the builders paint, are not
/// read. With [semanticLabel] the bar is a navigation region of that name.
///
/// ```dart
/// RawPagination(
///   page: 2,
///   count: 12,
///   onChanged: (page) {},
///   itemBuilder: (context, details) => SizedBox(
///     width: 32,
///     height: 32,
///     child: Center(
///       child: Text(details.item.isGap ? '…' : '${details.item.first + 1}'),
///     ),
///   ),
///   stepBuilder: (context, details) => SizedBox(
///     width: 32,
///     height: 32,
///     child: Center(
///       child: Text(details.step == RawPageStep.previous ? '‹' : '›'),
///     ),
///   ),
/// )
/// ```
///
/// {@category Navigation & shell}
class RawPagination extends StatelessWidget {
  /// A bar for [page] of [count] pages.
  const RawPagination({
    required this.page,
    required this.count,
    required this.onChanged,
    required this.itemBuilder,
    this.stepBuilder,
    this.layoutBuilder,
    this.window = const RawPageWindow(),
    this.semanticLabel,
    this.semanticPageLabel,
    this.mouseCursor,
    super.key,
  }) : assert(count >= 0, 'count is not negative'),
       assert(
         count == 0 || (page >= 0 && page < count),
         'page is one of the pages',
       );

  /// The current page, from 0.
  final int page;

  /// How many pages there are.
  final int count;

  /// Called with the page a key or a step goes to; null: the bar is off.
  final ValueChanged<int>? onChanged;

  /// Paints each page's key and each gap.
  final RawPageItemBuilder itemBuilder;

  /// Paints the previous and next steps; null: no steps.
  final RawPageStepBuilder? stepBuilder;

  /// Lays the parts out; null: a row of previous, the items and next.
  final RawPaginationLayoutBuilder? layoutBuilder;

  /// Which pages show, and where gaps fold the rest.
  final RawPageWindow window;

  /// The bar's name, which makes it a navigation region; null: no region.
  final String? semanticLabel;

  /// What a screen reader calls a page's key; null: the localized
  /// position ("3 of 12").
  final RawPageLabel? semanticPageLabel;

  /// The cursor over a key or step, resolved at its states; null: a click
  /// over one that takes presses, the basic arrow over one that doesn't.
  final MouseCursor? mouseCursor;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final change = onChanged;
    final on = change != null;
    final label = semanticPageLabel ?? (p) => words.positionLabel(p + 1, count);
    final places = window.itemsFor(page, count);
    final items = <Widget>[
      for (final item in places)
        if (item.isGap)
          KeyedSubtree(
            key: ValueKey('gap ${item.first}'),
            child: ExcludeSemantics(
              child: itemBuilder(
                context,
                RawPageItemDetails(
                  item: item,
                  current: false,
                  count: count,
                  states: {if (!on) WidgetState.disabled},
                ),
              ),
            ),
          )
        else
          RawButton(
            key: ValueKey('page ${item.first}'),
            selected: item.first == page,
            semanticSelected: item.first == page,
            semanticLabel: label(item.first),
            excludeSemantics: true,
            mouseCursor: mouseCursor,
            // The current page is where you are: a key that takes a press
            // and does nothing with it.
            onPressed: !on
                ? null
                : item.first == page
                ? () {}
                : () => change(item.first),
            builder: (context, states, _) => itemBuilder(
              context,
              RawPageItemDetails(
                item: item,
                current: item.first == page,
                count: count,
                states: states,
              ),
            ),
          ),
    ];
    Widget? step(RawPageStep which) {
      final build = stepBuilder;
      if (build == null) return null;
      final target = which == RawPageStep.previous ? page - 1 : page + 1;
      final reachable = target >= 0 && target < count;
      return RawButton(
        key: ValueKey(which),
        semanticLabel: which == RawPageStep.previous
            ? words.previousPageTooltip
            : words.nextPageTooltip,
        excludeSemantics: true,
        mouseCursor: mouseCursor,
        onPressed: on && reachable ? () => change(target) : null,
        builder: (context, states, _) => build(
          context,
          RawPageStepDetails(
            step: which,
            target: reachable ? target : null,
            states: states,
          ),
        ),
      );
    }

    final parts = RawPaginationParts(
      items: items,
      places: places,
      previous: step(RawPageStep.previous),
      next: step(RawPageStep.next),
      page: page,
      count: count,
    );
    final laid =
        layoutBuilder?.call(context, parts) ??
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [?parts.previous, ...parts.items, ?parts.next],
        );
    if (semanticLabel == null) return laid;
    return Semantics(
      container: true,
      role: SemanticsRole.navigation,
      label: semanticLabel,
      child: laid,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('page', page))
      ..add(IntProperty('count', count))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>(
          'onChanged',
          onChanged,
          ifNull: 'disabled',
        ),
      )
      ..add(
        ObjectFlagProperty<RawPageItemBuilder>.has('itemBuilder', itemBuilder),
      )
      ..add(
        ObjectFlagProperty<RawPageStepBuilder>.has('stepBuilder', stepBuilder),
      )
      ..add(
        ObjectFlagProperty<RawPaginationLayoutBuilder>.has(
          'layoutBuilder',
          layoutBuilder,
        ),
      )
      ..add(
        DiagnosticsProperty<RawPageWindow>(
          'window',
          window,
          defaultValue: const RawPageWindow(),
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<RawPageLabel>.has(
          'semanticPageLabel',
          semanticPageLabel,
        ),
      )
      ..add(
        DiagnosticsProperty<MouseCursor>(
          'mouseCursor',
          mouseCursor,
          defaultValue: null,
        ),
      );
  }
}
