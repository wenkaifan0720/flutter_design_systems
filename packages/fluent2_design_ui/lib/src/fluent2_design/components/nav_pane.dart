import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawNavigationGroup, RawNavigationItem, RawNavigationMode;

import '../chrome_metrics.dart';
import '../icons.dart';
import '../localizations.dart';
import '../parts/chosen.dart';
import '../parts/nav_faces.dart';
import '../theme.dart';
import 'account.dart';
import 'app_shell.dart';
import 'avatar/avatar.dart';
import 'button/button.dart';
import 'nav_bar.dart';
import 'pressable/pressable.dart';
import '../styled.dart';
import 'icon/icon.dart';
import '../parts/words.dart';
import '../parts/subtle.dart';

/// A navigation pane for the start of a desktop window, with [brand] and a menu button at the top, the destinations,
/// and the account from [Fluent2AccountScope] at the bottom. [Fluent2AppShell] has its own pane, so you only need this
/// for a layout of your own.
///
/// ```dart
/// Fluent2NavigationDrawer(items: tabs, selectedIndex: 0, onDestinationSelected: select, brand: Text('Northwind'))
/// ```
class Fluent2NavigationDrawer extends StatelessWidget {
  /// A navigation pane with [items].
  const Fluent2NavigationDrawer({
    required this.items,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.action,
    this.brand,
    this.collapsed = false,
    this.onToggle,
    this.profileCurrent = false,
    this.noneCurrent = false,
    this.solid = false,
    this.style,
    super.key,
  });

  /// The destinations, in order.
  final List<Fluent2NavItem> items;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the pressed destination.
  final ValueChanged<int> onDestinationSelected;

  /// The app's main action, a button above the destinations.
  final Fluent2ShellAction? action;

  /// The app's name at the top; hidden while [collapsed].
  final Widget? brand;

  /// Whether it is a narrow rail that shows only icons.
  final bool collapsed;

  /// Called when the menu button is pressed, to change [collapsed]; null hides the button.
  final VoidCallback? onToggle;

  /// Whether the account at the bottom is selected instead of a destination.
  final bool profileCurrent;

  /// Whether no destination is selected, as on a page that isn't one of them.
  final bool noneCurrent;

  /// Whether it uses a neutral surface colour instead of the page colour, as over a photo or a video.
  final bool solid;

  /// The width: 260, or 48 when [collapsed].
  static double widthOf({required bool collapsed}) => collapsed
      ? Fluent2ChromeMetrics.paneRail
      : Fluent2ChromeMetrics.paneWidth;

  /// Its style, over [Fluent2ComponentThemes.navigationDrawer], around the whole component; see [Fluent2Styled].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.navigationDrawer],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final account = Fluent2AccountScope.maybeOf(context);
    final act = action;
    final toggle = onToggle;
    final words = Fluent2Localizations.of(context);
    final selected = noneCurrent || profileCurrent ? null : selectedIndex;
    final head = SizedBox(
      height: Fluent2ChromeMetrics.paneHead,
      child: Row(
        children: [
          if (toggle != null)
            Fluent2IconButton(
              const Fluent2Icon(Fluent2Icons.navigation),
              semanticLabel: collapsed
                  ? words.expandNavigation
                  : words.collapseNavigation,
              size: Fluent2ButtonSize.large,
              onPressed: toggle,
            ),
          if (!collapsed && brand != null)
            Expanded(
              child: Padding(
                padding: EdgeInsetsDirectional.only(start: t.spacing.s),
                child: fluent2Text(
                  brand!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.subtitle2,
                ),
              ),
            ),
        ],
      ),
    );
    final children = <Widget>[
      // A head with neither the hamburger nor the brand is left out, so the
      // items start at the pane's top rather than under an empty row.
      if (toggle != null || (!collapsed && brand != null)) head,
      if (act != null)
        Padding(
          padding: EdgeInsets.symmetric(vertical: t.spacing.s),
          child: collapsed
              ? Fluent2IconButton(
                  act.icon,
                  key: act.key,
                  semanticLabel: act.label ?? words.create,
                  appearance: act.accent
                      ? Fluent2ButtonAppearance.primary
                      : Fluent2ButtonAppearance.secondary,
                  size: Fluent2ButtonSize.large,
                  onPressed: () => act.onPressed(context),
                )
              : Fluent2Button(
                  key: act.key,
                  icon: act.icon,
                  appearance: act.accent
                      ? Fluent2ButtonAppearance.primary
                      : Fluent2ButtonAppearance.secondary,
                  size: Fluent2ButtonSize.large,
                  expand: true,
                  onPressed: () => act.onPressed(context),
                  child: act.labelWidget ?? Text(act.label ?? words.create),
                ),
        ),
      SizedBox(height: t.spacing.xs),
      for (final (i, item) in items.indexed)
        RawNavigationItem(
          index: i,
          child: Fluent2NavigationDrawerItem(
            key: item.key,
            icon: item.icon,
            selectedIcon: item.selectedIcon,
            label: item.label,
            selected: i == selected,
            collapsed: collapsed,
            onPressed: () => onDestinationSelected(i),
          ),
        ),
      const Spacer(),
      if (account != null)
        _AccountFoot(
          account: account,
          current: profileCurrent,
          collapsed: collapsed,
        ),
    ];
    // Under a finger the rail's 48 is the target itself: its controls take
    // the whole width rather than stand 4 in from each side.
    final side = collapsed && Fluent2Layout.padded(context)
        ? 0.0
        : Fluent2ChromeMetrics.paneInset;
    // The pane stands at the window's start: it keeps clear of a notch or
    // a system bar on that side (the left, or the right in a right-to-left
    // app), and the page beside it keeps the end.
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return RawNavigationGroup(
      mode: collapsed ? RawNavigationMode.rail : RawNavigationMode.sidebar,
      selectedIndex: selected,
      count: items.length,
      child: SizedBox(
        width: widthOf(collapsed: collapsed),
        child: ColoredBox(
          color: solid ? t.colors.neutralBackground2 : t.background,
          child: SafeArea(
            left: !rtl,
            right: rtl,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                side,
                Fluent2ChromeMetrics.paneInset,
                side,
                t.spacing.s,
              ),
              child: Fluent2PaneTrack(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: t.spacing.xxs,
                  children: children,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<Fluent2NavItem>('items', items))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onDestinationSelected',
          onDestinationSelected,
        ),
      )
      ..add(
        DiagnosticsProperty<Fluent2ShellAction>(
          'action',
          action,
          defaultValue: null,
        ),
      )
      ..add(fluent2WidgetProperty('brand', brand, defaultValue: null))
      ..add(FlagProperty('collapsed', value: collapsed, ifTrue: 'collapsed'))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onToggle', onToggle))
      ..add(
        FlagProperty(
          'profileCurrent',
          value: profileCurrent,
          ifTrue: 'profileCurrent',
        ),
      )
      ..add(
        FlagProperty('noneCurrent', value: noneCurrent, ifTrue: 'noneCurrent'),
      )
      ..add(FlagProperty('solid', value: solid, ifTrue: 'solid'));
  }
}

/// One destination of a navigation pane.
///
/// ```dart
/// Fluent2NavigationDrawerItem(icon: Fluent2Icon(Fluent2Icons.folder), selectedIcon: Fluent2Icon(Fluent2Icons.folderFilled), label: 'Files', selected: true, onPressed: open)
/// ```
class Fluent2NavigationDrawerItem extends StatelessWidget {
  /// A destination with [icon] and [label].
  const Fluent2NavigationDrawerItem({
    this.labelWidget,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onPressed,
    this.selectedIcon,
    this.collapsed = false,
    this.trailing,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// The icon.
  final Widget icon;

  /// The icon while selected; when null, [icon] is drawn filled.
  final Widget? selectedIcon;

  /// The label.
  final String label;

  /// Shown instead of [label], which still names it for a screen reader.
  final Widget? labelWidget;

  /// Whether it is the current destination.
  final bool selected;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// Whether it shows only its icon.
  final bool collapsed;

  /// Shown at the end, such as a count.
  final Widget? trailing;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  /// Its style, over [Fluent2ComponentThemes.navigationDrawer], around the whole component; see [Fluent2Styled].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.navigationDrawer],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) => Fluent2Pressable(
    focusNode: focusNode,
    autofocus: autofocus,
    onPressed: onPressed,
    semanticLabel: label,
    selected: selected,
    builder: (context, states) => Fluent2PaneItemSurface(
      icon: icon,
      selectedIcon: selectedIcon,
      content: labelWidget,
      label: label,
      selected: selected,
      collapsed: collapsed,
      trailing: trailing,
      states: states,
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Widget>(
        'labelWidget',
        labelWidget,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(fluent2WidgetProperty('icon', icon))
      ..add(
        fluent2WidgetProperty('selectedIcon', selectedIcon, defaultValue: null),
      )
      ..add(StringProperty('label', label))
      ..add(DiagnosticsProperty<bool>('selected', selected))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onPressed', onPressed))
      ..add(FlagProperty('collapsed', value: collapsed, ifTrue: 'collapsed'))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

class _AccountFoot extends StatelessWidget {
  const _AccountFoot({
    required this.account,
    required this.current,
    required this.collapsed,
  });

  final Fluent2Account account;
  final bool current;
  final bool collapsed;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final open = account.onProfile;
    return Fluent2Pressable(
      onPressed: open == null ? null : () => open(context),
      semanticLabel: Fluent2Localizations.of(context)
          .accountSettings(account.name),
      selected: current,
      builder: (context, states) {
        // Its fill stays while it is the current one, or opens nothing.
        final step = current || open == null ? Fluent2Press.rest : states.press;
        return Container(
          padding: EdgeInsets.symmetric(
            horizontal: t.spacing.xs,
            vertical: t.spacing.xs,
          ),
          decoration: BoxDecoration(
            color: current
                ? fluent2SubtleStep(t, t.colors.subtleBackgroundSelected)
                : states.press.pick(
                    t.colors.subtleBackground,
                    fluent2SubtleStep(t, t.colors.subtleBackgroundHover),
                    fluent2SubtleStep(t, t.colors.subtleBackgroundPressed),
                    t.colors.subtleBackground,
                  ),
            borderRadius: BorderRadius.circular(t.radiusMedium),
          ),
          child: Row(
            spacing: t.spacing.s,
            children: [
              // The collapsed rail's width is fixed: its avatar keeps its
              // size at any text size, as a rail's glyphs do.
              MediaQuery.withNoTextScaling(
                child: Fluent2Avatar(
                  name: account.name,
                  initials: account.initials,
                  image: account.image,
                  color: Fluent2AvatarColor.colorful,
                ),
              ),
              if (!collapsed)
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        account.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: (current ? t.body1Strong : t.body1).c(
                          fluent2RowInk(t.colors, step, chosen: current),
                        ),
                      ),
                      if (account.meta != null)
                        Text(
                          account.meta!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.caption1.c(
                            fluent2RowQuietInk(t.colors, step, chosen: current),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
