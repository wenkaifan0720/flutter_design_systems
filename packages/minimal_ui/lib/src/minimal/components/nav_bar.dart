import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../helpers/nav_faces.dart';
import '../helpers/styled.dart';
import '../localizations.dart';
import '../helpers/slots.dart';
import '../theme.dart';
import 'pressable.dart';
import 'nav_item.dart';

/// The pages of an app as a bar at the bottom of a phone, with an optional button for its most important action.
///
/// A [MinimalAppShell] has its own bar; use this one when you build the frame of your app yourself.
///
/// ```dart
/// MinimalNavigationBar(items: const [MinimalNavItem(Icon(LucideIcons.calendarCheck), 'Today'), MinimalNavItem(Icon(LucideIcons.listChecks), 'Habits')], selectedIndex: tab, onDestinationSelected: go)
/// ```
class MinimalNavigationBar extends StatelessWidget {
  /// A bar with [items].
  const MinimalNavigationBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    this.onDestinationSelected,
    this.action,
    this.onAction,
    this.actionLabel,
    this.actionAccent = false,
    this.actionKey,
    this.style,
  });

  /// The pages.
  final List<MinimalNavItem> items;

  /// The index of the current page.
  final int selectedIndex;

  /// Called with the index of the page that is pressed.
  final ValueChanged<int>? onDestinationSelected;

  /// The icon of a button at the end, such as to create something; null for none.
  final Widget? action;

  /// Called when that button is pressed; null disables it.
  final VoidCallback? onAction;

  /// The name of that button for a screen reader; [MinimalLocalizations.create] when null.
  final String? actionLabel;

  /// Whether that button is in the accent colour. Otherwise it is in the text colour.
  final bool actionAccent;

  /// The key of that button.
  final Key? actionKey;

  /// Its style, over [MinimalComponentThemes.navigationBar]; [WidgetState.selected] is the current page. `shape`,
  /// `foregroundColor`, `textStyle`, `iconSize` and a `backgroundColor` for the current page are for each page, the
  /// rest for the bar.
  ///
  /// Doesn't use `overlayColor` and `tapTargetSize`. Also uses `iconColor`.
  final MinimalStyle? style;

  /// The height of the bar when [safeBottom] stays free below it.
  static double heightIn(double safeBottom) =>
      MinimalChromeMetrics.tabHeight + safeBottom;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    final action = this.action;
    final styles = [style, t.components.navigationBar];
    final so = RawStyleOf(styles, const {});
    final OutlinedBorder? cell =
        so.shape != null || so.borderRadius != null || so.corners != null
        ? so.outline(t, RawCorner.none)
        : null;
    final room = so.paddingIn(context) ?? EdgeInsets.zero;
    final foot = minimalTabFoot(context, styles);
    // Toasts stand above the bar (ui_core's RawToasterKeepClear), and follow
    // it as it slides in or away.
    return RawToasterKeepClear(
      child: Container(
        height:
            so.boxSize(const Size(0, MinimalChromeMetrics.tabHeight)).height +
            room.vertical +
            safeBottom,
        padding: room + EdgeInsets.only(bottom: safeBottom - foot),
        decoration: RawBoxDecoration(
          color: so.backgroundColor ?? t.background,
          border: Border(top: so.rule(t.rule)),
          boxShadow: so.lift(t, null),
        ),
        child: RawNavigationGroup(
          mode: RawNavigationMode.bar,
          selectedIndex: selectedIndex,
          count: items.length,
          child: Row(
            children: [
              for (final (i, item) in items.indexed)
                Expanded(
                  child: RawNavigationItem(
                    index: i,
                    child: _Tab(
                      key: item.key,
                      item: item,
                      styles: styles,
                      shape: cell,
                      foot: foot,
                      active: i == selectedIndex,
                      onPressed: onDestinationSelected == null
                          ? null
                          : () => onDestinationSelected!(i),
                    ),
                  ),
                ),
              if (action != null)
                Container(
                  width: MinimalChromeMetrics.tabActionSlot,
                  padding: EdgeInsets.only(bottom: foot),
                  child: Center(
                    child: MinimalPressable(
                      key: actionKey,
                      onPressed: onAction,
                      enabled: onAction != null,
                      semanticLabel:
                          actionLabel ??
                          MinimalLocalizations.of(context).create,
                      child: Container(
                        width: MinimalChromeMetrics.tabAction,
                        height: MinimalChromeMetrics.tabAction,
                        decoration: minimalFrame(
                          t.shapes.small,
                          fill: actionAccent ? t.primary : t.foreground,
                        ),
                        child: minimalGlyph(
                          action,
                          color: actionAccent
                              ? t.primaryForeground
                              : t.background,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<MinimalNavItem>('items', items))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onDestinationSelected',
          onDestinationSelected,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('action', action, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onAction', onAction))
      ..add(StringProperty('actionLabel', actionLabel, defaultValue: null))
      ..add(
        FlagProperty(
          'actionAccent',
          value: actionAccent,
          ifTrue: 'actionAccent',
        ),
      )
      ..add(
        DiagnosticsProperty<Key>('actionKey', actionKey, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// A page in the bar.
class _Tab extends StatelessWidget {
  const _Tab({
    super.key,
    required this.item,
    required this.active,
    required this.onPressed,
    required this.styles,
    required this.shape,
    required this.foot,
  });

  final MinimalNavItem item;
  final bool active;
  final VoidCallback? onPressed;
  final List<MinimalStyle?> styles;
  final OutlinedBorder? shape;
  final double foot;

  @override
  Widget build(BuildContext context) {
    // The selected state rides the pressable's own node — the one a screen
    // reader focuses — so the current tab is announced as selected.
    return MinimalPressable(
      onPressed: onPressed,
      semanticLabel: item.semanticLabel ?? item.label,
      selected: active,
      shape: shape,
      hovers: false,
      // The current tab's ink fades in, the last one's out.
      child: MinimalTabCell(
        item: item,
        selected: active,
        styles: styles,
        foot: foot,
      ),
    );
  }
}
