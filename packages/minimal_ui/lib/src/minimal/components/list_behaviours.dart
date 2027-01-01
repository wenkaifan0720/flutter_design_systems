/// Lists that can be reordered, refreshed by pulling, or opened as a tree.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../component_themes.dart';
import '../glyphs.dart';
import '../helpers/controls.dart';
import '../helpers/kit_paint.dart';
import '../helpers/slots.dart';
import '../helpers/styled.dart';
import '../localizations.dart';
import '../theme.dart';
import 'feedback.dart';
import 'tag.dart';

/// A list whose rows can be moved: by the grip at their start, with a long
/// press on a touch screen, or with Alt and the Up and Down keys.
///
/// ```dart
/// MinimalReorderableListView<String>(items: steps, labelOf: (s) => s, onReorder: move, itemBuilder: (context, s) => Text(s))
/// ```
class MinimalReorderableListView<T extends Object> extends StatelessWidget {
  /// A list of [items].
  const MinimalReorderableListView({
    super.key,
    required this.items,
    required this.onReorder,
    required this.labelOf,
    required this.itemBuilder,
    this.keyOf,
    this.shrinkWrap = true,
    this.controller,
  });

  /// The items, in their order.
  final List<T> items;

  /// Called with the old and the new index of an item. The new one counts
  /// without the item: remove it first, then insert it there.
  final void Function(int from, int to) onReorder;

  /// The name of an item for a screen reader.
  final String Function(T item) labelOf;

  /// Builds a row, after its grip.
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// What tells the items apart, such as an id; null uses the item itself.
  final Object Function(T item)? keyOf;

  /// Whether it is as tall as its rows, for a page that scrolls. Otherwise it
  /// scrolls itself.
  final bool shrinkWrap;

  /// The scroll controller, when it scrolls itself.
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final words = MinimalLocalizations.of(context);
    return RawReorderableList<T>(
      items: items,
      onReorder: onReorder,
      labelOf: labelOf,
      keyOf: keyOf,
      shrinkWrap: shrinkWrap,
      controller: controller,
      movedMessage: words.movedTo,
      proxyDecorator: (child, index, animation) => AnimatedBuilder(
        animation: animation,
        child: child,
        builder: (context, child) => DecoratedBox(
          decoration: minimalFrame(
            t.shapes.small,
            fill: t.card,
            side: minimalLineSide(t.border, t.borderWidth),
            shadows: animation.value > 0 ? t.shadowMd : null,
          ),
          child: child,
        ),
      ),
      itemBuilder: (context, item, r) => Container(
        constraints: BoxConstraints(minHeight: context.minimalTheme.rowHeight),
        // No ground of its own: the row stands on what holds it, so a
        // card's rounded rim shows whole at its corners. Clear, it still
        // takes a long press anywhere on it.
        color: const Color(0x00000000),
        // Painted over the row's foot: the row's words are centred on the
        // whole row, the rule's pixel with it.
        foregroundDecoration: r.index < r.count - 1
            ? BoxDecoration(border: Border(bottom: t.rule))
            : null,
        child: Row(
          children: [
            r.handle(
              Semantics(label: words.reorder, child: const _ReorderGrip()),
            ),
            Expanded(
              child: DefaultTextStyle(
                style: t.body.c(t.foreground),
                child: itemBuilder(context, item),
              ),
            ),
            const SizedBox.square(dimension: MinimalSpacing.s12),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('items', items))
      ..add(
        ObjectFlagProperty<void Function(int from, int to)>.has(
          'onReorder',
          onReorder,
        ),
      )
      ..add(ObjectFlagProperty<String Function(T item)>.has('labelOf', labelOf))
      ..add(
        ObjectFlagProperty<Widget Function(BuildContext context, T item)>.has(
          'itemBuilder',
          itemBuilder,
        ),
      )
      ..add(ObjectFlagProperty<Object Function(T item)>.has('keyOf', keyOf))
      ..add(
        FlagProperty(
          'shrinkWrap',
          value: shrinkWrap,
          ifFalse: 'shrinkWrap: false',
        ),
      )
      ..add(
        DiagnosticsProperty<ScrollController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      );
  }
}

class _ReorderGrip extends StatefulWidget {
  const _ReorderGrip();

  @override
  State<_ReorderGrip> createState() => _ReorderGripState();
}

class _ReorderGripState extends State<_ReorderGrip> {
  // The row's focus, which the grip marks while it shows.
  FocusNode? _row;

  late final RawFocusShown _shown = RawFocusShown((_) {
    if (mounted) setState(() {});
  });

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final row = Focus.maybeOf(context, createDependency: false);
    if (row != _row) {
      _row?.removeListener(_rowFocusChanged);
      _row = row?..addListener(_rowFocusChanged);
    }
  }

  void _rowFocusChanged() =>
      _shown.onFocusChange(_row?.hasPrimaryFocus ?? false);

  @override
  void dispose() {
    _row?.removeListener(_rowFocusChanged);
    _shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final focused = _shown.value;
    // The grip's target: the tap floor in force, never less than its 28 px
    // face.
    final floor = math.max(minimalTapTargetHeight(context), 28.0);
    return SizedBox(
      width: floor,
      height: floor,
      child: Center(
        child: AnimatedContainer(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          duration: MinimalMotion.of(context).fast,
          decoration: minimalFrame(
            t.shapes.small,
            side: minimalLineSide(
              focused ? t.ring : t.ring.withValues(alpha: 0),
              t.focusWidth,
            ),
          ),
          child: MinimalGlyph(
            RawGlyph.dragHandle,
            size: MinimalIconSize.i16,
            // The grip is the drag's control: 3:1 at least.
            color: t.mutedForeground,
          ),
        ),
      ),
    );
  }
}

/// Refreshes a list when it is pulled down.
///
/// ```dart
/// MinimalRefreshIndicator(onRefresh: reload, child: ListView(children: rows))
/// ```
class MinimalRefreshIndicator extends StatelessWidget {
  /// Pulling to refresh for [child].
  const MinimalRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.child,
  });

  /// Called to refresh; a spinner shows until it completes.
  final Future<void> Function() onRefresh;

  /// The scroll view.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final words = MinimalLocalizations.of(context);
    return RawRefreshIndicator(
      onRefresh: onRefresh,
      refreshLabel: words.refresh,
      refreshingMessage: words.refreshing,
      doneMessage: words.refreshed,
      child: child,
      indicatorBuilder: (context, state) {
        final Widget mark = switch (state.mode) {
          RawRefreshIndicatorMode.inactive => const SizedBox.shrink(),
          RawRefreshIndicatorMode.drag ||
          RawRefreshIndicatorMode.armed => Opacity(
            opacity: state.progress.clamp(0.0, 1.0),
            child: AnimatedRotation(
              turns: state.mode == RawRefreshIndicatorMode.armed ? 0.5 : 0,
              duration: context.minimalStill
                  ? Duration.zero
                  : MinimalMotion.of(context).base,
              child: MinimalIcon(
                LucideIcons.arrowDown,
                size: MinimalIconSize.i16,
                color: t.mutedForeground,
              ),
            ),
          ),
          RawRefreshIndicatorMode.refresh =>
            const MinimalCircularProgressIndicator(
              size: 18,
              tone: MinimalTone.neutral,
            ),
          RawRefreshIndicatorMode.done => MinimalGlyph(
            RawGlyph.check,
            size: MinimalIconSize.i16,
            color: t.mutedForeground,
          ),
        };
        if (state.mode == RawRefreshIndicatorMode.inactive) {
          return const SizedBox.shrink();
        }
        // The bare mark, centred in a 32 px square of the opened band.
        // It grows with the pull, whole: in less than its height it would be
        // pressed flat.
        return Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox.square(dimension: 32, child: Center(child: mark)),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      ObjectFlagProperty<Future<void> Function()>.has('onRefresh', onRefresh),
    );
  }
}

/// The height of a row.
const double _treeRow = 32;

/// A tree of rows that open to show others, such as folders with files.
///
/// It is one Tab stop: Up and Down move, Right opens a row, Left closes it,
/// Space selects it and Enter calls [onActivate].
///
/// ```dart
/// MinimalTreeView<String>(roots: const ['lib', 'test'], childrenOf: (path) => folders[path] ?? const <String>[], labelOf: (path) => path, onActivate: open)
/// ```
class MinimalTreeView<T extends Object> extends StatefulWidget {
  /// A tree with [roots] at the top.
  const MinimalTreeView({
    super.key,
    required this.roots,
    required this.childrenOf,
    required this.labelOf,
    this.iconBuilder,
    this.initiallyExpanded = const [],
    this.selected,
    this.onSelected,
    this.onActivate,
    this.semanticLabel,
    this.style,
  });

  /// The items at the top.
  final List<T> roots;

  /// The items inside an item; an empty list when there are none.
  final List<T> Function(T node) childrenOf;

  /// The label of an item.
  final String Function(T node) labelOf;

  /// The icon of an item, which can be another one while it is open; null for
  /// none.
  final Widget? Function(BuildContext context, T node, bool expanded)?
  iconBuilder;

  /// The items that are open at first.
  final List<T> initiallyExpanded;

  /// The selected item, for an app that selects one itself. [onSelected] isn't
  /// called for it.
  final T? selected;

  /// Called with the item that is selected.
  final ValueChanged<T>? onSelected;

  /// Called with an item on Enter, or when one with nothing inside is pressed.
  final ValueChanged<T>? onActivate;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style of its rows, over [MinimalComponentThemes.tree].
  ///
  /// Doesn't use `overlayColor` and `tapTargetSize`. Also uses `iconColor`.
  final MinimalStyle? style;

  @override
  State<MinimalTreeView<T>> createState() => _MinimalTreeViewState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('roots', roots))
      ..add(
        ObjectFlagProperty<List<T> Function(T node)>.has(
          'childrenOf',
          childrenOf,
        ),
      )
      ..add(ObjectFlagProperty<String Function(T node)>.has('labelOf', labelOf))
      ..add(
        ObjectFlagProperty<
          Widget? Function(BuildContext context, T node, bool expanded)
        >.has('iconBuilder', iconBuilder),
      )
      ..add(IterableProperty<T>('initiallyExpanded', initiallyExpanded))
      ..add(DiagnosticsProperty<T>('selected', selected, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onSelected', onSelected))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onActivate', onActivate))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

class _MinimalTreeViewState<T extends Object>
    extends State<MinimalTreeView<T>> {
  late final RawTreeController<T> _tree = RawTreeController<T>(
    roots: widget.roots,
    childrenOf: widget.childrenOf,
    expanded: widget.initiallyExpanded,
  )..addListener(_changed);
  Set<T> _chosen = const {};

  @override
  void initState() {
    super.initState();
    _follow();
  }

  // Selects the app's choice without telling it back to the app.
  void _follow() {
    final node = widget.selected;
    if (node == null || _tree.isSelected(node)) return;
    _chosen = {node};
    _tree.select(node);
  }

  void _changed() {
    final now = _tree.selected;
    if (now.length == 1 && !_chosen.contains(now.single)) {
      widget.onSelected?.call(now.single);
    }
    _chosen = now;
  }

  @override
  void didUpdateWidget(MinimalTreeView<T> old) {
    super.didUpdateWidget(old);
    if (!identical(old.roots, widget.roots)) _tree.roots = widget.roots;
    if (widget.selected != old.selected) _follow();
  }

  @override
  void dispose() {
    _tree.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final words = MinimalLocalizations.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return RawTree<T>(
      // The arrow, as over every Minimal control but a link.
      mouseCursor: SystemMouseCursors.basic,
      controller: _tree,
      labelOf: widget.labelOf,
      onActivate: widget.onActivate,
      semanticLabel: widget.semanticLabel,
      levelHint: words.treeLevel,
      rowBuilder: (context, item) {
        final node = item.row.node;
        final so = RawStyleOf([widget.style, t.components.tree], item.states);
        final shape = so.outlineOr(t, RawCorner.small, t.shapes.small);
        final glyph = widget.iconBuilder?.call(context, node, item.expanded);
        // With nothing selected no row is "the rest": all stand in the ink.
        final ink =
            so.foregroundColor ??
            (item.selected || _tree.selected.isEmpty
                ? t.foreground
                : t.mutedForeground);
        final room = so.paddingIn(context);
        final indent = 16.0 * item.row.depth;
        final fill = so.backgroundColor;
        final rim = so.borderSide(null, t.hairline);
        final lift = so.lift(t, null);
        return Container(
          // The compact 32 for a pointer, grown with the words; at a finger
          // the row stands at least the tap floor.
          constraints: so.boxConstraints(
            BoxConstraints(
              minHeight: math.max(
                minimalGrownHeight(context, _treeRow),
                minimalTapTargetHeight(context),
              ),
            ),
          ),
          padding: room == null
              ? EdgeInsetsDirectional.only(
                  start: MinimalSpacing.s4 + indent,
                  end: MinimalSpacing.s8,
                )
              : room.add(EdgeInsetsDirectional.only(start: indent)),
          decoration: fill == null && rim == BorderSide.none && lift == null
              ? null
              : minimalFrame(shape, fill: fill, side: rim, shadows: lift),
          foregroundDecoration: minimalStateLayer(
            t,
            shape,
            item.states,
            inside: true,
          ),
          child: Row(
            children: [
              SizedBox.square(
                dimension: 20,
                child: item.hasChildren
                    ? GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        excludeFromSemantics: true,
                        onTap: item.toggle,
                        child: AnimatedRotation(
                          turns: item.expanded ? (rtl ? -0.25 : 0.25) : 0,
                          duration: context.minimalStill
                              ? Duration.zero
                              : MinimalMotion.of(context).base,
                          child: MinimalGlyph(
                            RawGlyph.chevronEnd,
                            size: MinimalIconSize.i14,
                            // A control (it opens the branch): 3:1 at least.
                            color: t.mutedForeground,
                          ),
                        ),
                      )
                    : null,
              ),
              const SizedBox.square(dimension: MinimalSpacing.s4),
              if (glyph != null) ...[
                minimalGlyph(
                  glyph,
                  size: so.iconSize ?? MinimalIconSize.i16,
                  color: so.iconColor ?? ink,
                ),
                const SizedBox.square(dimension: MinimalSpacing.s8),
              ],
              Expanded(
                child: Text(
                  widget.labelOf(node),
                  style: so.text(
                    item.selected ? t.bodySmall.medium : t.bodySmall,
                    ink,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
