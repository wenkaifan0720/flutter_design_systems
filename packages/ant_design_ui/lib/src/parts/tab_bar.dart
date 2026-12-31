import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A tab of an [AntTabBar].
///
/// {@category Navigation}
@immutable
class AntTabBarItem {
  /// A tab with [label].
  const AntTabBarItem({
    required this.label,
    this.icon,
    this.activeIcon,
    this.badge,
    this.semanticLabel,
    this.enabled = true,
  });

  /// The label.
  final String label;

  /// The icon above the label.
  final Widget? icon;

  /// The icon when it is selected; [icon] when null.
  final Widget? activeIcon;

  /// What is at the corner of the icon, usually an [AntBadge].
  final Widget? badge;

  /// The name for a screen reader, such as "Today, 3 questions"; the [badge]
  /// and the [label] when null.
  final String? semanticLabel;

  /// Whether it can be selected.
  final bool enabled;
}

/// The bar at the bottom of a phone, with a tab for each main page of an app.
///
/// On a desktop, use an [AntMenu].
///
/// ```dart
/// AntTabBar(
///   items: const [
///     AntTabBarItem(label: 'Today', icon: AntIcon(AntIcons.homeOutlined)),
///     AntTabBarItem(label: 'Time', icon: AntIcon(AntIcons.clockCircleOutlined)),
///   ],
///   selectedIndex: place,
///   onChanged: (index) => setState(() => place = index),
/// )
/// ```
///
/// {@category Navigation}
class AntTabBar extends StatelessWidget {
  /// A bar with [items].
  const AntTabBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onChanged,
    this.line = true,
    this.semanticLabel,
    this.style,
  });

  /// The tabs, in order.
  final List<AntTabBarItem> items;

  /// The index of the selected tab.
  final int selectedIndex;

  /// Called with the index of the pressed tab; null disables all of them.
  final ValueChanged<int>? onChanged;

  /// Whether there is a line above it.
  final bool line;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [AntThemeData.tabBarStyle].
  ///
  /// Doesn't use `borderRadius`, `padding` and `minimumSize`.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AntTheme.of(context).tabBarStyle];
    return AntTabBarGround(
      layers: layers,
      line: line,
      child: RawNavigationGroup(
        mode: RawNavigationMode.bar,
        selectedIndex: selectedIndex,
        count: items.length,
        semanticLabel: semanticLabel,
        child: Row(
          children: [
            for (final (i, item) in items.indexed)
              Expanded(
                child: RawNavigationItem(
                  index: i,
                  child: RawButton(
                    onPressed: item.enabled && onChanged != null
                        ? () => onChanged!(i)
                        : null,
                    selected: i == selectedIndex,
                    mouseCursor: AntPart.cursor(
                      layers,
                      enabled: onChanged != null && item.enabled,
                    ),
                    builder: (context, states, _) => AntTabBarPlace(
                      item: item,
                      layers: layers,
                      states: states,
                    ),
                  ),
                ),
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
      ..add(IntProperty('items', items.length))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

/// The background of an [AntTabBar].
class AntTabBarGround extends StatelessWidget {
  /// A background for [child].
  const AntTabBarGround({
    super.key,
    required this.layers,
    this.line = true,
    required this.child,
  });

  /// The styles, the most important first.
  final List<AntStyle?> layers;

  /// Whether there is a line above it.
  final bool line;

  /// The row of tabs.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, layers, const {});
    final c = part.colors;
    return DecoratedBox(
      decoration: RawBoxDecoration(
        color: part.look.backgroundColor ?? c.container,
        border: line ? Border(top: part.rimOr(c.border)) : null,
        boxShadow: part.look.shadows,
      ),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: child,
        ),
      ),
    );
  }
}

/// A tab as it is shown in a bar.
class AntTabBarPlace extends StatelessWidget {
  /// The tab [item].
  const AntTabBarPlace({
    super.key,
    required this.item,
    required this.layers,
    required this.states,
  });

  /// The tab.
  final AntTabBarItem item;

  /// The styles of the bar, the most important first.
  final List<AntStyle?> layers;

  /// Its states; [WidgetState.selected] for the selected tab.
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, [antInnerStyle(layers)], states);
    final c = part.colors;
    final ink = part.ink(
      part.isDisabled
          ? c.textQuaternary
          : part.isSelected
          ? c.primary.base
          : part.isHovered
          ? c.text
          : c.textSecondary,
    );
    final sign = part.isSelected ? item.activeIcon ?? item.icon : item.icon;
    final small = part.type.small;
    // A name of 10 on a phone does not grow past the bar: a long press on it
    // shows it large, as the platforms' own bars do.
    final scaler = MediaQuery.textScalerOf(part.context)
        .clamp(maxScaleFactor: 1.5);
    final said = item.semanticLabel;
    final face = part.surface(
      AntFace(
        fill: c.container.withValues(alpha: 0),
        radius: part.corners.base,
        focusGap: -3,
      ),
      child: Padding(
        // Larger names take the room beside them.
        padding: EdgeInsets.symmetric(
          horizontal: scaler.scale(8) > 8 ? 2 : 8,
          vertical: 4,
        ),
        child: MediaQuery(
          data: MediaQuery.of(part.context).copyWith(textScaler: scaler),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (sign != null)
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    IconTheme.merge(
                      data: IconThemeData(
                        size: part.look.iconSize ?? 24,
                        color: part.iconInk(ink),
                        applyTextScaling: false,
                      ),
                      child: sign,
                    ),
                    if (item.badge case final badge?)
                      PositionedDirectional(
                        top: 6,
                        end: 0,
                        child: FractionalTranslation(
                          translation: Offset(
                            part.direction == TextDirection.ltr ? 0.5 : -0.5,
                            -0.5,
                          ),
                          child: badge,
                        ),
                      ),
                  ],
                ),
              Padding(
                padding: EdgeInsets.only(top: sign == null ? 0 : 2),
                child: Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: part.text(
                    part.isMobile
                        ? small.copyWith(
                            fontSize: small.fontSize! * 10 / 13,
                            height: 1.5,
                          )
                        : small,
                    ink,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return said == null
        ? face
        : Semantics(label: said, excludeSemantics: true, child: face);
  }
}
