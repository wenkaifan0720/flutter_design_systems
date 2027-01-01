import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'equal_row.dart';
import 'ground.dart';

/// A tab of a [WeTabBar].
///
/// {@category Navigation}
@immutable
class WeTab {
  /// A tab with [label].
  const WeTab({
    required this.label,
    this.icon,
    this.badge,
    this.badgeLabel,
    this.enabled = true,
  });

  /// The label.
  final String label;

  /// An icon before the label.
  final Widget? icon;

  /// A short count or text after the label.
  final String? badge;

  /// What a screen reader says for [badge], such as "2 unread"; the badge
  /// itself when null.
  final String? badgeLabel;

  /// Whether it can be selected.
  final bool enabled;
}

/// Tabs to switch between the contents of a page.
///
/// It has only the tabs: build the content for [selectedIndex] yourself.
///
/// They scroll when they don't fit.
///
/// ```dart
/// WeTabBar(
///   tabs: const [WeTab(label: 'Tasks'), WeTab(label: 'Files')],
///   selectedIndex: tab,
///   onChanged: (index) => setState(() => tab = index),
/// )
/// ```
///
/// {@category Navigation}
class WeTabBar extends StatelessWidget {
  /// A bar with [tabs].
  const WeTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
    this.expand = true,
    this.semanticLabel,
    this.style,
  });

  /// The tabs, in order.
  final List<WeTab> tabs;

  /// The index of the selected tab.
  final int selectedIndex;

  /// Called with the index of the pressed tab; null disables all of them.
  final ValueChanged<int>? onChanged;

  /// Whether they share the width; otherwise each is as wide as the widest.
  final bool expand;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [WeThemeData.tabStyle]. `sideColor` is for the lines
  /// between the tabs. `backgroundColor` replaces the grey of the selected tab
  /// too, unless it differs for [WidgetState.selected].
  ///
  /// Doesn't use `side`, `shadows` and `minimumSize`.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).tabStyle];
    final change = onChanged;
    final part = WePart(context, layers, const {});
    final line = part.look.sideColor ?? part.colors.line;
    final row = WeEqualRow(
      expand: expand,
      line: line,
      children: [
        for (final (i, tab) in tabs.indexed)
          _Tab(
            index: i,
            tab: tab,
            chosen: i == selectedIndex,
            enabled: change != null && tab.enabled,
            // Tabs that share the width need no room of their own.
            room: expand ? 4 : 16,
            layers: layers,
          ),
      ],
    );
    return RawTabGroup<int>(
      groupValue: selectedIndex,
      onChanged: change,
      semanticLabel: semanticLabel,
      child: ColoredBox(
        color:
            part.look.backgroundColor ??
            (WeGround.isCard(context)
                ? const Color(0x00000000)
                : part.colors.card),
        child: Stack(
          children: [
            _Strip(index: selectedIndex, expand: expand, child: row),
            PositionedDirectional(
              start: 0,
              end: 0,
              bottom: 0,
              child: WeHairline(color: line),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(IntProperty('tabs', tabs.length))
      ..add(ObjectFlagProperty<ValueChanged<int>>.has('onChanged', onChanged))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

// Scrolls a row that is wider than its place and keeps the chosen tab in the
// middle of it, as far as the row's ends let it.
class _Strip extends StatefulWidget {
  const _Strip({
    required this.index,
    required this.expand,
    required this.child,
  });

  final int index;
  final bool expand;
  final Widget child;

  @override
  State<_Strip> createState() => _StripState();
}

class _StripState extends State<_Strip> {
  final ScrollController _scroll = ScrollController();
  double? _room;

  @override
  void initState() {
    super.initState();
    _bring(Duration.zero);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  // A window made narrower takes the chosen tab out of view.
  bool _measured(ScrollMetricsNotification notification) {
    final room = notification.metrics.viewportDimension;
    if (_room != null && _room != room) _bring(Duration.zero);
    _room = room;
    return false;
  }

  @override
  void didUpdateWidget(_Strip old) {
    super.didUpdateWidget(old);
    if (old.index == widget.index) return;
    _bring(
      RawMotionScope.of(context) == RawMotionMode.full
          ? const Duration(milliseconds: 300)
          : Duration.zero,
    );
  }

  void _bring(Duration duration) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_scroll.hasClients) return;
        Element? chosen;
        void find(Element element) {
          if (element.widget case _Tab(chosen: true)) {
            chosen = element;
          } else {
            element.visitChildren(find);
          }
        }

        context.visitChildElements(find);
        final tab = chosen?.findRenderObject();
        if (tab == null) return;
        _scroll.position.ensureVisible(
          tab,
          alignment: 0.5,
          duration: duration,
          curve: weEase,
        );
      });

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: _measured,
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
          child: LayoutBuilder(
            builder: (context, box) => SingleChildScrollView(
              controller: _scroll,
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: widget.expand && box.maxWidth.isFinite
                      ? box.maxWidth
                      : 0,
                ),
                child: widget.child,
              ),
            ),
          ),
        ),
      );
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.index,
    required this.tab,
    required this.chosen,
    required this.enabled,
    required this.room,
    required this.layers,
  });

  final int index;
  final WeTab tab;
  final bool chosen, enabled;
  final double room;
  final List<WeStyle?> layers;

  @override
  Widget build(BuildContext context) => RawTabGroupTab<int>(
    value: index,
    enabled: enabled,
    mouseCursor: WePart.cursor(layers, enabled: enabled),
    builder: (context, given, _) {
      // No tone under a pointer: tabs have none.
      final part = WePart(context, layers, {
        ...given.difference(const {WidgetState.hovered}),
        if (chosen) WidgetState.selected,
      });
      final c = part.colors;
      final ink = part.ink(c.ink);
      return WePressable(
        child: part.surface(
          WeFace(
            fill: chosen ? weActive(c) : const Color(0x00000000),
            veil: chosen ? null : part.veil,
            radius: 0,
            focusGap: -4,
          ),
          rim: false,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: part.rowHeight),
            child: Padding(
              padding: part.padding(
                EdgeInsets.symmetric(horizontal: room, vertical: 8),
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: weWords(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (tab.icon case final icon?) ...[
                        icon,
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: Text(tab.label, textAlign: TextAlign.center),
                      ),
                      if (tab.badge case final badge?) ...[
                        const SizedBox(width: 6),
                        Text(
                          badge,
                          semanticsLabel: tab.badgeLabel,
                          style: part.type.secondary.copyWith(
                            color: part.isDisabled ? c.inkOff : null,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ],
                  ),
                  style: part.text(part.type.body, ink),
                  icon: part.iconInk(ink),
                  iconSize: part.look.iconSize ?? 20,
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
