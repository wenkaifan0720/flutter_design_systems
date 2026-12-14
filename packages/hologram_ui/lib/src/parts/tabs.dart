import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import 'common.dart';

/// Tabs along an emitter line: the chosen tab is a column of light open at
/// its top, standing on the line, and it travels to the next one chosen.
/// Arrow keys move between tabs, as ui_core's tab bar keeps them.
///
/// ```dart
/// HologramTabs(tabs: const [Text('Today'), Text('Week'), Text('Month')], selectedIndex: span, onChanged: (i) => setState(() => span = i))
/// ```
///
/// {@category Parts}
class HologramTabs extends StatefulWidget {
  /// Tabs of [tabs], [selectedIndex] chosen.
  const HologramTabs({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
    this.isScrollable = false,
    this.semanticLabel,
    this.style,
  });

  /// Each tab's words (a `Text`, whose words a screen reader says).
  final List<Widget> tabs;

  /// The chosen tab.
  final int selectedIndex;

  /// Called with the tab chosen; null disables them.
  final ValueChanged<int>? onChanged;

  /// Whether the tabs take their own widths and scroll, rather than share
  /// the width.
  final bool isScrollable;

  /// What a screen reader calls the tabs.
  final String? semanticLabel;

  /// Their style over the theme's: `sideColor`, `textStyle`, `padding`.
  final RawStyle? style;

  @override
  State<HologramTabs> createState() => _HologramTabsState();
}

class _HologramTabsState extends State<HologramTabs>
    with TickerProviderStateMixin {
  late RawTabController _controller = _make();

  RawTabController _make() => RawTabController(
    motion: const RawMotion.spring(dampingRatio: 1, stiffness: 900),
    length: widget.tabs.length,
    initialIndex: widget.selectedIndex.clamp(0, widget.tabs.length - 1),
    vsync: this,
  );

  @override
  void initState() {
    super.initState();
    _controller.addListener(_changed);
  }

  void _changed() {
    if (_controller.index != widget.selectedIndex) {
      widget.onChanged?.call(_controller.index);
    }
  }

  @override
  void didUpdateWidget(HologramTabs old) {
    super.didUpdateWidget(old);
    if (old.tabs.length != widget.tabs.length) {
      _controller
        ..removeListener(_changed)
        ..dispose();
      _controller = _make()..addListener(_changed);
    } else if (_controller.index != widget.selectedIndex) {
      if (RawMotionScope.of(context) == RawMotionMode.off) {
        _controller.index = widget.selectedIndex;
      } else {
        _controller.animateTo(widget.selectedIndex);
      }
    }
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_changed)
      ..dispose();
    super.dispose();
  }

  static String? _words(Widget w) =>
      w is Text ? (w.data ?? w.textSpan?.toPlainText()) : null;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final layers = [widget.style, theme.tabsStyle];
    final enabled = widget.onChanged != null;
    final rest = RawStyleOf(layers, const {});
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: rest.sideColor ?? c.rule)),
      ),
      child: RawTabBar(
        controller: _controller,
        isScrollable: widget.isScrollable,
        semanticLabel: widget.semanticLabel,
        mouseCursor: hologramCursor(layers),
        tabs: [
          for (final t in widget.tabs)
            RawTab(label: _words(t) ?? '', labelWidget: t, enabled: enabled),
        ],
        indicatorBuilder: (context, details) {
          final look = RawStyleOf(layers, details.states);
          return HologramSurface(
            kind: HologramSurfaceKind.tab,
            states: {WidgetState.selected, if (!enabled) WidgetState.disabled},
            color: look.sideColor,
            radius: 8,
          );
        },
        tabBuilder: (context, tab, details) {
          final look = RawStyleOf(layers, details.states);
          final chosen = details.selection;
          final words = Color.lerp(c.inkMuted, c.ink, chosen)!;
          // Hover, press and focus light the tab itself; the chosen light
          // is the indicator's.
          final states = {...details.states}..remove(WidgetState.selected);
          return RawTapTargetPadding(
            child: HologramSurface(
              kind: HologramSurfaceKind.quiet,
              states: states,
              color: look.sideColor,
              radius: 8,
              child: RawControlBox(
                minHeight: 44,
                child: Padding(
                  padding:
                      look.padding(Directionality.of(context)) ??
                      const EdgeInsets.symmetric(horizontal: 16),
                  child: HologramLabel(
                    label: tab.labelWidget ?? Text(tab.label),
                    icon: tab.icon,
                    color: hologramWords(theme, details.states, words),
                    style: theme.textTheme.label.merge(look.textStyle),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
