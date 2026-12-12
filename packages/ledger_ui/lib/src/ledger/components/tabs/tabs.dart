import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/cap_center.dart';
import '../../parts/corners.dart';
import '../../parts/state_face.dart';
import '../../theme.dart';
import '../../parts/content.dart';
import '../../style.dart';
import '../../parts/styled.dart';
import '../../parts/face.dart';

/// In-page sections, peers of one page: a strip 44 tall over the page's
/// hairline, each [tabs] label set in the sans medium with an optional
/// [counts] figure after it in the mono, the chosen one in the text colour under
/// one dark rule and the rest in the secondary text colour. A strip
/// wider than its space scrolls sideways, keeping the chosen tab in view.
/// The strip is ui_core's [RawTabBar]: one tab stop, the arrow keys
/// (mirrored right to left, wrapping) and Home and End move the choice and
/// the focus with it, and the change runs on ui_core's spring, the old
/// tab's rule drawn back out as the new one's is drawn in. [padding] insets
/// the labels (the page's gutter on a full-bleed strip) while the hairline
/// runs edge to edge. A null [onSelected] shows the strip without letting
/// it change. A screen reader hears a tab bar, each tab its label, its
/// count and its place ("Entries, 12, Tab 2 of 3"), and whether it is
/// chosen. Supply [children] to show a named, swipeable tab panel below the
/// strip. Give the widget a bounded height when showing panels.
///
/// ```dart
/// LedgerTabs(tabs: const [Text('Overview'), Text('Entries'), Text('Notes')], counts: const [null, 12, 3], selectedIndex: tab, onSelected: (i) => setState(() => tab = i))
/// ```
class LedgerTabs extends StatefulWidget {
  /// A strip of [tabs], the one at [selectedIndex] chosen.
  const LedgerTabs({
    required this.tabs,
    required this.selectedIndex,
    this.onSelected,
    this.counts,
    this.children,
    this.padding = EdgeInsets.zero,
    this.style,
    super.key,
  }) : assert(
         counts == null || counts.length == tabs.length,
         'one count (or null) for each tab',
       ),
       assert(children == null || children.length == tabs.length);

  /// The tabs' text, in order.
  final List<Widget> tabs;

  /// The chosen tab.
  final int selectedIndex;

  /// Called with the tab pressed; null shows the strip without letting it
  /// change.
  final ValueChanged<int>? onSelected;

  /// One count per tab (null for a tab without one), printed in the mono
  /// after its label.
  final List<int?>? counts;

  /// A page for each tab, in the same order as [tabs]. Omit to show only the strip.
  final List<Widget>? children;

  /// The strip's inset for its labels; the hairline under them ignores it.
  final EdgeInsetsGeometry padding;

  /// Its look, over `components.tabs`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth`, `shadows` and `tapTargetSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<Widget>('tabs', tabs))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(ObjectFlagProperty<ValueChanged<int>>.has('onSelected', onSelected))
      ..add(IterableProperty<int?>('counts', counts, defaultValue: null))
      ..add(IterableProperty<Widget>('children', children, defaultValue: null))
      ..add(DiagnosticsProperty<EdgeInsetsGeometry>('padding', padding));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  State<LedgerTabs> createState() => _LedgerTabsState();
}

class _LedgerTabsState extends State<LedgerTabs> with TickerProviderStateMixin {
  late RawTabController _controller = _make();

  RawTabController _make() => RawTabController(
    length: widget.tabs.length,
    initialIndex: widget.tabs.isEmpty
        ? 0
        : widget.selectedIndex.clamp(0, widget.tabs.length - 1),
    vsync: this,
  )..addListener(_chosen);

  // A tab the person chose: the caller's to take (or not).
  void _chosen() {
    final at = _controller.index;
    if (at != widget.selectedIndex) widget.onSelected?.call(at);
  }

  @override
  void didUpdateWidget(LedgerTabs old) {
    super.didUpdateWidget(old);
    if (old.tabs.length != widget.tabs.length) {
      _controller.dispose();
      _controller = _make();
    } else if (widget.selectedIndex != _controller.index &&
        widget.selectedIndex >= 0 &&
        widget.selectedIndex < widget.tabs.length) {
      _controller.animateTo(widget.selectedIndex);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final n = widget.tabs.length;
    final dir = Directionality.of(context);
    final inset = widget.padding.resolve(dir);
    final (start, end) = dir == TextDirection.rtl
        ? (inset.right, inset.left)
        : (inset.left, inset.right);
    final strip = DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: t.hairline)),
      ),
      child: Padding(
        padding: EdgeInsets.only(top: inset.top, bottom: inset.bottom),
        child: RawTabBar(
          controller: _controller,
          isScrollable: true,
          tabs: [
            for (var i = 0; i < n; i++)
              RawTab(
                label: switch (widget.counts?[i]) {
                  final count? =>
                    '${ledgerTextOf(widget.tabs[i]) ?? ''}, ${RawWidgetsLocalizations.of(context).formatDecimal(count)}',
                  null => ledgerTextOf(widget.tabs[i]) ?? '',
                },
                enabled: widget.onSelected != null,
              ),
          ],
          // The tabs meet: each one's press takes half the gap on either
          // side of its words, so a tap between two reaches the nearer; the
          // ends take the strip's inset, which scrolls with them.
          tabBuilder: (context, tab, details) => _Tab(
            before: details.index == 0 ? start : _gap / 2,
            after: details.index == n - 1 ? end : _gap / 2,
            label: widget.tabs[details.index],
            count: widget.counts?[details.index],
            states: details.states,
            chosen: details.selection,
            style: widget.style,
          ),
        ),
      ),
    );
    final pages = widget.children;
    if (pages == null || pages.isEmpty) return strip;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        strip,
        Expanded(
          child: RawTabBarView(
            controller: _controller,
            physics: widget.onSelected == null
                ? const NeverScrollableScrollPhysics()
                : null,
            children: [
              for (var i = 0; i < pages.length; i++)
                Semantics(
                  label: ledgerTextOf(widget.tabs[i]),
                  explicitChildNodes: true,
                  child: pages[i],
                ),
            ],
          ),
        ),
      ],
    );
  }

  // Tabs 28 apart.
  static const double _gap = 28;
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.before,
    required this.after,
    required this.label,
    required this.states,
    required this.chosen,
    this.count,
    this.style,
  });

  /// The space of the gap its press takes before and after its text.
  final double before;
  final double after;
  final Widget label;
  final int? count;
  final Set<WidgetState> states;

  /// How chosen it is on ui_core's spring: 1 at rest on it, 0 a tab away.
  final double chosen;

  /// The strip's style, over `components.tabs`.
  final LedgerStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final layers = [style, t.components.tabs];
    final on = chosen.clamp(0.0, 1.0);
    final so = LedgerStyleOf(layers, {
      ...states,
      if (on >= .5) WidgetState.selected,
    });
    final off = LedgerStyleOf(layers, states);
    final picked = LedgerStyleOf(layers, {...states, WidgetState.selected});
    final room =
        so.padding(Directionality.of(context)) ??
        EdgeInsetsDirectional.only(start: before, end: after);
    // A tab's words narrower than the tap floor stand centred in it.
    final least = math.max(
      0.0,
      (so.tapTargetSize ?? RawTapTargets.of(context).sizeOn()).width -
          before -
          after,
    );
    final ink = Color.lerp(
      off.foregroundColor ?? t.textSecondary,
      picked.foregroundColor ?? t.textPrimary,
      on,
    )!;
    final rule =
        picked.side ??
        BorderSide(color: picked.sideColor ?? t.textPrimary, width: _rule);
    final corners = ledgerRadius(t, so, RawCorner.small);
    final face = so.dress(
      LedgerSurfaceStyle(
        foregroundColor: ink,
        decoration: BoxDecoration(borderRadius: corners),
      ),
    );
    // Chosen, the tab's words ink up and its rule is drawn in under it from
    // the reading start; left, the rule is drawn back out. ui_core's
    // selection moves both.
    return LedgerStateSurface(
      states: states,
      borderRadius: corners,
      ringInsets: room,
      child: Padding(
        padding: room,
        child: Container(
          constraints: so.sized(
            BoxConstraints(
              minWidth: least,
              minHeight: _height,
              maxHeight: _height,
            ),
          ),
          decoration: face.decoration,
          child: Stack(
            children: [
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: _countGap,
                  children: [
                    ledgerCapCenter(
                      t.rowTitle,
                      ledgerText(
                        label,
                        maxLines: 1,
                        softWrap: false,
                        style: so.textStyleIn(
                          t.rowTitle.sized(14).line(20),
                          ink,
                        ),
                      ),
                    ),
                    if (count != null)
                      ledgerCapCenter(
                        t.meta,
                        Text(
                          RawWidgetsLocalizations.of(context)
                              .formatDecimal(count!),
                          style: t.meta.line(16).colored(t.textTertiary),
                        ),
                      ),
                  ],
                ),
              ),
              // The ink rule the chosen tab stands on: one, and heavier
              // than a hairline, so a choice never reads as focus (the
              // double rule under a control).
              if (on > 0)
                PositionedDirectional(
                  start: 0,
                  end: 0,
                  bottom: 0,
                  child: FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: on,
                    child: Container(height: rule.width, color: rule.color),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static const double _height = 44;
  static const double _rule = 2;
  static const double _countGap = 6;
}
