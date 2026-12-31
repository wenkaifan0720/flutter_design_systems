import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'pill_row.dart';

/// A tab of a [OneTabBar].
///
/// {@category Navigation}
@immutable
class OneTab {
  /// A tab called [label].
  const OneTab({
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

/// A row of tabs, of which one is chosen. They share the width of the page.
/// Without [expand] each is as wide as its label, and the row scrolls when they
/// don't fit.
///
/// ```dart
/// OneTabBar(
///   tabs: const [OneTab(label: 'Tasks'), OneTab(label: 'Files')],
///   selectedIndex: tab,
///   onChanged: (index) => setState(() => tab = index),
/// )
/// ```
///
/// {@category Navigation}
class OneTabBar extends StatelessWidget {
  /// The [tabs], of which the one numbered [selectedIndex] is chosen.
  const OneTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
    this.expand = true,
    this.semanticLabel,
    this.style,
  });

  /// The tabs in their order.
  final List<OneTab> tabs;

  /// The index of the chosen tab.
  final int selectedIndex;

  /// Called with the index of the new tab; null disables all of them.
  final ValueChanged<int>? onChanged;

  /// Whether they fill the width.
  final bool expand;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Their style, over [OneThemeData.tabStyle]: the text, the icons, the space
  /// inside and the mouse cursor. [OneStyle.backgroundColor] in
  /// [WidgetState.selected] is the background of the chosen tab.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, OneTheme.of(context).tabStyle];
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
    final part = OnePart(context, layers, const {WidgetState.selected});
    final row = OnePillRow(
      index: selectedIndex,
      expand: expand,
      equal: expand,
      pill: (context, _) => OneSurface(
        feel: part.feel,
        face: part.face(
          OneFace(fill: part.ground.fillColor(part.colors), radius: 100),
        ),
      ),
      children: own,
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
                child: _InView(index: selectedIndex, child: row),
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
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

// Keeps the chosen tab in the middle of a row that is wider than its place, as
// far as the row's ends let it.
class _InView extends StatefulWidget {
  const _InView({required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  State<_InView> createState() => _InViewState();
}

class _InViewState extends State<_InView> {
  @override
  void initState() {
    super.initState();
    _bring(Duration.zero);
  }

  @override
  void didUpdateWidget(_InView old) {
    super.didUpdateWidget(old);
    if (old.index == widget.index) return;
    _bring(
      RawMotionScope.of(context) == RawMotionMode.full
          ? const Duration(milliseconds: 350)
          : Duration.zero,
    );
  }

  void _bring(Duration duration) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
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
        Scrollable.of(context).position.ensureVisible(
          tab,
          alignment: 0.5,
          duration: duration,
          curve: Curves.easeOutCubic,
        );
      });

  @override
  Widget build(BuildContext context) => widget.child;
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
  final OneTab tab;
  final bool chosen, enabled;
  final List<OneStyle?> layers;

  @override
  Widget build(BuildContext context) => RawTabGroupTab<int>(
    value: index,
    enabled: enabled,
    mouseCursor: OnePart.cursor(layers, enabled: enabled),
    builder: (context, given, _) {
      final part = OnePart(context, layers, {
        ...given,
        if (chosen) WidgetState.selected,
      });
      final c = part.colors;
      final style = part.text(
        oneWeight(
          part.theme.textTheme.label,
          chosen ? 600 : 400,
        ).copyWith(fontSize: 15.3, height: 20 / 15.3),
        part.ink(chosen ? c.ink : c.inkMuted),
      );
      return OnePressable(
        child: OneSurface(
          states: part.states,
          feel: part.feel,
          isQuiet: !chosen,
          face: OneFace(
            fill: c.card.withValues(alpha: 0),
            radius: part.feel.corners == 0 ? 0 : 100,
            line: part.isFocused ? 1 : 0,
            lineGap: oneInside,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: part.height(32)),
            child: Padding(
              padding: part.padding(const EdgeInsets.symmetric(horizontal: 16)),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: OneWords(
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
                            color: part.isDisabled ? c.inkOff : c.inkMuted,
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
