import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawNavigationGroup,
        RawNavigationItem,
        RawNavigationMode,
        RawNavigationSafeArea;

import '../../chrome_metrics.dart';
import '../../parts/corner.dart';
import '../../theme.dart';
import '../nav_bar.dart';
import '../pressable/pressable.dart';
import '../../parts/face.dart';
import '../../parts/own_pointer.dart';
import '../../parts/styled.dart';
import '../../parts/words.dart';

/// A narrow column of pages at the start of a window that is too wide for a bar at the bottom and too narrow for a
/// sidebar. Every page has an icon above its label, and the selected one a lighter background.
///
/// [leading] is above the pages, and [trailing] at the bottom. The arrow keys and Tab move between the pages.
///
/// ```dart
/// FrostedNavigationRail(items: tabs, selectedIndex: index, onDestinationSelected: (i) => setState(() => index = i))
/// ```
class FrostedNavigationRail extends StatelessWidget {
  /// A column with [items].
  const FrostedNavigationRail({
    required this.items,
    this.selectedIndex,
    this.onDestinationSelected,
    this.leading,
    this.trailing,
    this.semanticLabel,
    this.style,
    super.key,
  }) : assert(
         selectedIndex == null || selectedIndex >= 0,
         'A rail\'s selected index is not negative.',
       );

  /// The pages, as in the bar at the bottom.
  final List<FrostedNavItem> items;

  /// The index of the selected page; null for none.
  final int? selectedIndex;

  /// Called with the index of the pressed page.
  final ValueChanged<int>? onDestinationSelected;

  /// What is above the pages, such as the main button.
  final Widget? leading;

  /// What is at the bottom.
  final Widget? trailing;

  /// Its name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [FrostedComponentThemes.navigationRail], for the surface round it, its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.navigationRail],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    final rail = RawNavigationGroup(
      mode: RawNavigationMode.rail,
      selectedIndex: selectedIndex,
      count: items.length,
      semanticLabel: semanticLabel,
      child: SizedBox(
        width: 80 + RawNavigationSafeArea.widthOf(context),
        // A bar of glass the page's backdrop runs on under, as the sidebar's.
        child: FrostedGlass(
          material: FrostedMaterial.bar,
          radius: BorderRadius.zero,
          ring: const Color(0x00000000),
          sheen: const Color(0x00000000),
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: BorderDirectional(
                end: BorderSide(
                  color: t.glass.sidebarEdge,
                  width: FrostedStrokes.hairline,
                ),
              ),
            ),
            child: RawNavigationSafeArea(
              child: SafeArea(
                // The trailing part stands at the foot while the places fit;
                // a rail shorter than its places scrolls them.
                child: CustomScrollView(
                  primary: false,
                  slivers: [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Column(
                        children: [
                          const SizedBox(height: FrostedSpacing.s16),
                          if (leading case final leading?) ...[
                            leading,
                            const SizedBox(height: FrostedSpacing.s16),
                          ],
                          for (final (i, item) in items.indexed)
                            RawNavigationItem(
                              index: i,
                              child: _RailDestination(
                                item: item,
                                selected: i == selectedIndex,
                                onPressed: onDestinationSelected == null
                                    ? null
                                    : () => onDestinationSelected!(i),
                              ),
                            ),
                          const Spacer(),
                          ?trailing,
                          const SizedBox(height: FrostedSpacing.s16),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    // Its places stand on the rail's glass: the glass's ink where the
    // page's takes the backdrop's (FrostedPageForeground).
    return FrostedPageForegroundScope.onFill(context, rail);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<FrostedNavItem>('items', items))
      ..add(IntProperty('selectedIndex', selectedIndex, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onDestinationSelected',
          onDestinationSelected,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

class _RailDestination extends StatelessWidget {
  const _RailDestination({
    required this.item,
    required this.selected,
    required this.onPressed,
  });

  final FrostedNavItem item;
  final bool selected;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final motion = FrostedMotion.of(context);
    const pill = Size(56, 32);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: FrostedSpacing.s4),
      // A mouse lays no light under a place's name.
      child: FrostedOwnPointer(
        child: FrostedPressable(
          key: item.key,
          onPressed: onPressed,
          semanticLabel: frostedPlainText(item.label),
          role: FrostedPressRole.link,
          selected: selected,
          radius: t.roundEnd(pill.height / 2),
          // 56 tall, and taller as large text needs it.
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: 72,
              maxWidth: 72,
              minHeight: 56,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              spacing: FrostedSpacing.s4,
              children: [
                AnimatedContainer(
                  duration: motion.fast,
                  curve: motion.curve,
                  width: pill.width,
                  height: pill.height,
                  decoration: ShapeDecoration(
                    shape: (t.heldRoundEnds ?? FrostedCorners.full).copyWith(
                      side: selected
                          ? BorderSide(
                              color: t.glass.edge,
                              width: FrostedStrokes.hairline,
                            )
                          : BorderSide.none,
                    ),
                    color: selected ? t.glass.navCurrent : null,
                  ),
                  child: IconTheme.merge(
                    data: IconThemeData(
                      size: FrostedChromeMetrics.navGlyph,
                      color: selected
                          ? t.colorScheme.textPrimary
                          : t.colorScheme.textTertiary,
                    ),
                    child: selected
                        ? (item.selectedIcon ?? item.icon)
                        : item.icon,
                  ),
                ),
                frostedText(
                  context,
                  item.label,
                  selected
                      ? t.textTheme.labelSmall.semibold.c(
                          t.colorScheme.textPrimary,
                        )
                      : t.textTheme.labelSmall.c(t.colorScheme.textSecondary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
