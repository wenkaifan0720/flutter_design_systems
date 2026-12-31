import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'glide_row.dart';

/// A tab of a [NothingTabBar].
///
/// {@category Navigation}
@immutable
class NothingTab {
  /// A tab called [label].
  const NothingTab({
    required this.label,
    this.icon,
    this.badge,
    this.enabled = true,
  });

  /// Its label.
  final String label;

  /// The icon before the label.
  final Widget? icon;

  /// A short number or word after the label.
  final String? badge;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A row of tabs, of which one is chosen. It scrolls when the tabs don't fit.
///
/// ```dart
/// NothingTabBar(
///   tabs: const [NothingTab(label: 'Tasks'), NothingTab(label: 'Files')],
///   selectedIndex: tab,
///   onChanged: (index) => setState(() => tab = index),
/// )
/// ```
///
/// {@category Navigation}
class NothingTabBar extends StatelessWidget {
  /// The [tabs], of which the one numbered [selectedIndex] is chosen.
  const NothingTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
    this.expand = false,
    this.semanticLabel,
    this.style,
  });

  /// The tabs in their order.
  final List<NothingTab> tabs;

  /// The index of the chosen tab.
  final int selectedIndex;

  /// Called with the index of the new tab; null disables all of them.
  final ValueChanged<int>? onChanged;

  /// Whether they fill the width.
  final bool expand;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Their style, over [NothingThemeData.tabStyle]: the text, the icons, the
  /// space inside and the mouse cursor. [NothingStyle.sideColor] in
  /// [WidgetState.selected] is the line below the chosen tab.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, NothingTheme.of(context).tabStyle];
    final change = onChanged;
    final c = NothingTheme.of(context).colors;
    final chosen = NothingPart(context, layers, const {WidgetState.selected});
    final row = NothingGlideRow(
      index: selectedIndex,
      expand: expand,
      piece: Align(
        alignment: Alignment.bottomCenter,
        child: SizedBox(
          height: 1.5,
          width: double.infinity,
          child: ColoredBox(color: chosen.look.sideColor ?? c.ink),
        ),
      ),
      children: [
        for (final (i, tab) in tabs.indexed)
          _Tab(
            index: i,
            tab: tab,
            chosen: i == selectedIndex,
            enabled: change != null && tab.enabled,
            layers: layers,
          ),
      ],
    );
    return RawTabGroup<int>(
      groupValue: selectedIndex,
      onChanged: change,
      semanticLabel: semanticLabel,
      child: Stack(
        children: [
          PositionedDirectional(
            start: 0,
            end: 0,
            bottom: 0,
            height: 1,
            child: ColoredBox(color: c.line),
          ),
          if (expand) row else _Strip(index: selectedIndex, child: row),
        ],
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
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

// Scrolls a row that is wider than its place and keeps the chosen tab in the
// middle of it, as far as the row's ends let it.
class _Strip extends StatefulWidget {
  const _Strip({required this.index, required this.child});

  final int index;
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
          curve: nothingEase,
        );
      });

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: _measured,
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
          child: SingleChildScrollView(
            controller: _scroll,
            scrollDirection: Axis.horizontal,
            child: widget.child,
          ),
        ),
      );
}

// What a tab's face leaves free over and under it, so that a press and the ring
// stay clear of the line.
const double _clear = 4;

class _Tab extends StatelessWidget {
  const _Tab({
    required this.index,
    required this.tab,
    required this.chosen,
    required this.enabled,
    required this.layers,
  });

  final int index;
  final NothingTab tab;
  final bool chosen, enabled;
  final List<NothingStyle?> layers;

  @override
  Widget build(BuildContext context) => RawTabGroupTab<int>(
    value: index,
    enabled: enabled,
    mouseCursor: NothingPart.cursor(layers, enabled: enabled),
    builder: (context, given, _) {
      final part = NothingPart(context, layers, {
        ...given,
        if (chosen) WidgetState.selected,
      });
      final c = part.colors;
      final style = part.text(
        part.type.reading.copyWith(height: 1.3),
        part.ink(chosen || part.isOver ? c.ink : c.inkMuted),
      );
      final face = NothingSurface(
        face: NothingFace(
          fill: part.isPressed ? part.veil : c.ink.withValues(alpha: 0),
          radius: math.min(8, part.corners.control),
          focus: part.isFocused ? 1 : 0,
          focusGap: nothingInside,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: (part.isCompact ? 42 : 46) - 2 * _clear,
          ),
          child: Padding(
            padding: part.padding(const EdgeInsets.symmetric(horizontal: 14)),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: NothingWords(
                style: style,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (tab.icon case final icon?) ...[
                      icon,
                      const SizedBox(width: 8),
                    ],
                    Flexible(child: Text(tab.label)),
                    if (tab.badge case final badge?) ...[
                      const SizedBox(width: 7),
                      Text(
                        badge,
                        style: part.type.secondary.copyWith(
                          color: c.inkMuted.withValues(
                            alpha: part.isDisabled ? 0.38 : 1,
                          ),
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      return NothingPressable(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: _clear),
          child: face,
        ),
      );
    },
  );
}
