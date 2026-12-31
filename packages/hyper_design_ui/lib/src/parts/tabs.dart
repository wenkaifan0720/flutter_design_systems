import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'edge_fade.dart';

/// A tab of a [HyperTabBar].
///
/// {@category Navigation}
@immutable
class HyperTab {
  /// A tab called [label].
  const HyperTab({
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
/// HyperTabBar(
///   tabs: const [HyperTab(label: 'Tasks'), HyperTab(label: 'Files')],
///   selectedIndex: tab,
///   onChanged: (index) => setState(() => tab = index),
/// )
/// ```
///
/// {@category Navigation}
class HyperTabBar extends StatelessWidget {
  /// The [tabs], of which the one numbered [selectedIndex] is chosen.
  const HyperTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
    this.expand = false,
    this.semanticLabel,
    this.style,
  });

  /// The tabs in their order.
  final List<HyperTab> tabs;

  /// The index of the chosen tab.
  final int selectedIndex;

  /// Called with the index of the new tab; null disables all of them.
  final ValueChanged<int>? onChanged;

  /// Whether they fill the width.
  final bool expand;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Their style, over [HyperThemeData.tabStyle]: the text, the icons, the
  /// space inside and the mouse cursor. [HyperStyle.backgroundColor] in
  /// [WidgetState.selected] is the background of the chosen tab.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, HyperTheme.of(context).tabStyle];
    final change = onChanged;
    final own = [
      for (final (i, tab) in tabs.indexed)
        _Tab(
          index: i,
          tab: tab,
          chosen: i == selectedIndex,
          enabled: change != null && tab.enabled,
          layers: layers,
        ),
    ];
    final row = Row(
      spacing: 9,
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      children: [for (final tab in own) expand ? Expanded(child: tab) : tab],
    );
    return RawTabGroup<int>(
      groupValue: selectedIndex,
      onChanged: change,
      semanticLabel: semanticLabel,
      child: expand
          ? row
          : ScrollConfiguration(
              behavior: ScrollConfiguration.of(context)
                  .copyWith(scrollbars: false),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: HyperInView(
                  index: selectedIndex,
                  isChosen: (widget) => widget is _Tab && widget.chosen,
                  child: row,
                ),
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
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.index,
    required this.tab,
    required this.chosen,
    required this.enabled,
    required this.layers,
  });

  final int index;
  final HyperTab tab;
  final bool chosen, enabled;
  final List<HyperStyle?> layers;

  @override
  Widget build(BuildContext context) => RawTabGroupTab<int>(
    value: index,
    enabled: enabled,
    mouseCursor: HyperPart.cursor(layers, enabled: enabled),
    builder: (context, given, _) {
      final part = HyperPart(context, layers, {
        ...given,
        if (chosen) WidgetState.selected,
      });
      final c = part.colors;
      final style = part.text(
        chosen
            ? part.theme.textTheme.control.copyWith(
                fontWeight: FontWeight.w600,
                fontVariations: const [FontVariation.weight(620)],
              )
            : part.theme.textTheme.control,
        part.ink(chosen ? c.ink : c.inkMuted),
      );
      return HyperPressable(
        child: HyperSurface(
          states: part.states,
          feel: part.feel,
          face: part.face(
            HyperFace(
              fill: chosen ? c.card : c.card.withValues(alpha: 0),
              radius: 12,
              smooth: HyperFace.soft,
              edge: c.rule,
              edgeWidth: chosen ? 0 : 1,
            ),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: part.height(42)),
            child: Padding(
              padding: part.padding(const EdgeInsets.symmetric(horizontal: 16)),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: HyperWords(
                  style: style,
                  iconSize: 18,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (tab.icon case final icon?) ...[
                        icon,
                        const SizedBox(width: 6),
                      ],
                      Flexible(child: Text(tab.label)),
                      if (tab.badge case final badge?) ...[
                        const SizedBox(width: 6),
                        Text(
                          badge,
                          style: part.theme.textTheme.secondary.copyWith(
                            color: part.isDisabled ? c.inkOff : c.inkFaint,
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
        ),
      );
    },
  );
}
