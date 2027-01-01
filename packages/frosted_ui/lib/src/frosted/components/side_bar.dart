import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawNavigationGroup,
        RawNavigationItem,
        RawNavigationMode,
        RawNavigationSafeArea,
        RawScrollingBody;

import '../chrome_metrics.dart';
import '../parts/chosen_plate.dart';
import '../parts/corner.dart';
import '../parts/css_shadow.dart';
import '../parts/dim.dart';
import '../parts/face.dart';
import '../theme.dart';
import 'account.dart';
import 'avatar/avatar.dart';
import 'nav_bar.dart';
import 'pressable/pressable.dart';
import 'wordmark/wordmark.dart';
import '../parts/styled.dart';
import '../parts/words.dart';

/// The sidebar of a desktop, on glass: the name of the app ([brand]), the main button, the pages, and the account at
/// the bottom. A [header] or a [footer] replaces the name or the account.
///
/// The account comes from the [FrostedAccountScope] of the app. [FrostedAppShell] has its own sidebar. Use this one for
/// a layout of your own, outside the pages.
///
/// ```dart
/// FrostedNavigationDrawer(items: tabs, selectedIndex: 0, onDestinationSelected: select, brand: 'Harbor')
/// ```
class FrostedNavigationDrawer extends StatelessWidget {
  /// A sidebar with [items].
  const FrostedNavigationDrawer({
    required this.items,
    this.selectedIndex = 0,
    this.onDestinationSelected,
    this.header,
    this.footer,
    this.brand,
    this.profileCurrent = false,
    this.noneCurrent = false,
    this.solid = false,
    this.style,
    super.key,
  });

  /// The pages, as in the bar at the bottom.
  final List<FrostedNavItem> items;

  /// The index of the selected page.
  final int selectedIndex;

  /// Called with the index of the pressed page; null disables them.
  final ValueChanged<int>? onDestinationSelected;

  /// What is at the top, instead of the name of the app.
  final Widget? header;

  /// What is at the bottom, instead of the account.
  final Widget? footer;

  /// The name of the app.
  final String? brand;

  /// Whether the profile is open, so that the account looks selected.
  final bool profileCurrent;

  /// Whether no page looks selected, as for the notifications.
  final bool noneCurrent;

  /// Whether the background is a plain colour, as beside a video.
  final bool solid;

  /// Its style, over [FrostedComponentThemes.navigationDrawer], for its surface, its size, its text and its icons.
  ///
  /// Also uses `overlayColor`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled.surface(
    layers: [style, FrostedTheme.of(context).components.navigationDrawer],
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth:
            math.min(
              FrostedChromeMetrics.sideWidth,
              math.max(0, MediaQuery.widthOf(context) - 56),
            ) +
            RawNavigationSafeArea.widthOf(context),
      ),
      child: _buildPart(context),
    ),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    final account = FrostedAccountScope.maybeOf(context);
    final actTab = FrostedNavigationBar.actTab(items.length, action: false);
    final name = brand;
    final select = onDestinationSelected;
    final selected = profileCurrent || noneCurrent ? null : selectedIndex;
    // The sidebar is a bar of glass the page's backdrop runs on under,
    // edged by a hairline at its end.
    return RawNavigationGroup(
      mode: RawNavigationMode.sidebar,
      selectedIndex: selected,
      count: items.length,
      child: FrostedGlass(
        material: solid ? FrostedMaterial.paint : FrostedMaterial.bar,
        radius: BorderRadius.zero,
        color: solid ? t.colorScheme.background : null,
        ring: const Color(0x00000000),
        sheen: const Color(0x00000000),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: BorderDirectional(
              end: BorderSide(color: t.glass.sidebarEdge),
            ),
          ),
          // In a low window the places scroll between what is above and below.
          child: RawNavigationSafeArea(
            child: PrimaryScrollController.none(
              child: RawScrollingBody(
                expand: true,
                minChildHeight: 96,
                padding: const EdgeInsetsDirectional.fromSTEB(
                  FrostedChromeMetrics.sideStart,
                  FrostedChromeMetrics.sideTop,
                  FrostedChromeMetrics.sideEnd + FrostedChromeMetrics.outline,
                  FrostedChromeMetrics.sideBottom,
                ),
                top: header == null && name == null && actTab == null
                    ? null
                    : Padding(
                        padding: const EdgeInsets.only(
                          bottom: FrostedChromeMetrics.sideGap,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: FrostedChromeMetrics.sideGap,
                          children: [
                            if (header case final header?)
                              header
                            else if (name != null)
                              Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  start: FrostedChromeMetrics.brandInset,
                                ),
                                child: SizedBox(
                                  height: FrostedChromeMetrics.brandHeight,
                                  child: Align(
                                    alignment: AlignmentDirectional.centerStart,
                                    child: FrostedWordmark(name),
                                  ),
                                ),
                              ),
                            if (actTab != null)
                              RawNavigationItem(
                                index: actTab,
                                child: FrostedSidebarAction(
                                  key: items[actTab].key,
                                  icon: items[actTab].icon,
                                  label:
                                      items[actTab].actionLabel ??
                                      items[actTab].label,
                                  selected: actTab == selected,
                                  onPressed: select == null
                                      ? null
                                      : () => select(actTab),
                                ),
                              ),
                          ],
                        ),
                      ),
                bottom: footer == null && account == null
                    ? null
                    : Padding(
                        padding: const EdgeInsets.only(
                          top: FrostedChromeMetrics.sideGap,
                        ),
                        child:
                            footer ??
                            _Foot(account: account!, current: profileCurrent),
                      ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: FrostedChromeMetrics.navGap,
                  children: [
                    for (final (i, item) in items.indexed)
                      if (i != actTab)
                        RawNavigationItem(
                          index: i,
                          child: _Link(
                            item: item,
                            selected: i == selected,
                            onTap: select == null ? null : () => select(i),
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
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<FrostedNavItem>('items', items))
      ..add(IntProperty('selectedIndex', selectedIndex, defaultValue: 0))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onDestinationSelected',
          onDestinationSelected,
        ),
      )
      ..add(StringProperty('brand', brand, defaultValue: null))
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

/// The dark main button of the sidebar, as wide as the sidebar. While its page is open it has a ring ([selected]).
///
/// [FrostedNavigationDrawer] has it by itself.
///
/// ```dart
/// FrostedSidebarAction(icon: Icon(FrostedGlyphs.arrowRightLeft), label: Text('Move money'), onPressed: openMove)
/// ```
class FrostedSidebarAction extends StatelessWidget {
  /// A button with an [icon] and a [label].
  const FrostedSidebarAction({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.selected = false,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// Its icon.
  final Widget icon;

  /// Its label.
  final Widget label;

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// Whether its page is open.
  final bool selected;

  /// Its style, over [FrostedComponentThemes.navigationDrawer], for its surface, its size, its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled.surface(
    layers: [style, FrostedTheme.of(context).components.navigationDrawer],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    const h = FrostedChromeMetrics.sideAct;
    return FrostedPressable(
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: onPressed,
      semanticLabel: frostedPlainText(label),
      role: FrostedPressRole.link,
      selected: selected ? true : null,
      radius: t.roundEnd(h / 2),
      child: SizedBox(
        height: h,
        child: FrostedGlass(
          material: FrostedMaterial.paint,
          radius: BorderRadius.circular(t.roundEnd(h / 2)),
          gradients: [t.colorScheme.buttonFill],
          sheen: t.colorScheme.buttonSheen,
          shadows: [
            if (selected) ...[
              frostedShadow(
                color: t.colorScheme.ringInner,
                spread: FrostedChromeMetrics.movePillRingInner,
              ),
              frostedShadow(
                color: t.colorScheme.ringOuter,
                spread: FrostedChromeMetrics.movePillRingOuter,
              ),
            ],
            ...t.shadows.button,
          ],
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: FrostedChromeMetrics.sideActGap,
            children: [
              IconTheme.merge(
                data: IconThemeData(
                  size: FrostedChromeMetrics.sideActGlyph,
                  color: t.colorScheme.onButton,
                ),
                child: icon,
              ),
              Flexible(
                child: frostedText(
                  context,
                  label,
                  t.textTheme.labelLarge.c(t.colorScheme.onButton),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<Widget>('icon', icon))
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'));
  }
}

class _Link extends StatelessWidget {
  const _Link({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final FrostedNavItem item;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    const h = FrostedChromeMetrics.navLink;
    // The glyph's ink and the word ease as the plate comes and goes.
    final row = FrostedEase<(Color, TextStyle)>(
      value: (
        selected ? t.colorScheme.textPrimary : t.colorScheme.textTertiary,
        selected
            ? t.textTheme.link.semibold.c(t.colorScheme.textPrimary)
            : t.textTheme.link.c(t.colorScheme.textSecondary),
      ),
      lerp: FrostedEase.colorAndTextStyle,
      builder: (context, shown) => Row(
        spacing: FrostedChromeMetrics.navLinkGap,
        children: [
          IconTheme.merge(
            data: IconThemeData(
              size: FrostedChromeMetrics.navGlyph,
              color: shown.$1,
            ),
            child: selected ? (item.selectedIcon ?? item.icon) : item.icon,
          ),
          Expanded(
            child: frostedText(
              context,
              item.label,
              shown.$2,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
    return FrostedPressable(
      key: item.key,
      onPressed: onTap,
      semanticLabel: frostedPlainText(item.label),
      selected: selected,
      radius: t.roundEnd(h / 2),
      child: SizedBox(
        height: h,
        // Under the page shown the bar's own glass is lit, level with it;
        // the others are the bar's glass as it stands. Both keep the same room,
        // so a link's glyph and word stand still when it is chosen (one
        // leading keyline).
        child: selected
            ? FrostedChosenPlate(
                radius: BorderRadius.circular(t.roundEnd(h / 2)),
                padding: const EdgeInsets.symmetric(
                  horizontal: FrostedChromeMetrics.navLinkInset,
                ),
                child: row,
              )
            : FrostedGlass(
                material: FrostedMaterial.paint,
                radius: BorderRadius.circular(t.roundEnd(h / 2)),
                padding: const EdgeInsets.symmetric(
                  horizontal: FrostedChromeMetrics.navLinkInset,
                ),
                child: row,
              ),
      ),
    );
  }
}

class _Foot extends StatelessWidget {
  const _Foot({required this.account, required this.current});

  final FrostedAccount account;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final open = account.onProfile;
    final meta = account.meta;
    final footInset = const EdgeInsetsDirectional.fromSTEB(
      FrostedChromeMetrics.footInsetStart,
      FrostedChromeMetrics.footInsetVertical,
      FrostedChromeMetrics.footInsetEnd,
      FrostedChromeMetrics.footInsetVertical,
    ).resolve(Directionality.of(context));
    Widget plate({required Widget child}) => current
        ? FrostedChosenPlate(
            radius: BorderRadius.circular(t.roundEnd(FrostedCorners.rFull)),
            padding: footInset,
            child: child,
          )
        : FrostedGlass(
            material: FrostedMaterial.paint,
            radius: BorderRadius.circular(t.roundEnd(FrostedCorners.rFull)),
            padding: footInset,
            child: child,
          );
    final foot = plate(
      child: Row(
        spacing: FrostedChromeMetrics.footGap,
        children: [
          FrostedAvatar(account.initials, size: FrostedAvatarSize.small),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: FrostedChromeMetrics.footLineGap,
              children: [
                frostedText(
                  context,
                  account.name,
                  t.textTheme.link.c(t.colorScheme.textPrimary).line(17),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (meta != null)
                  frostedText(
                    context,
                    meta,
                    t.textTheme.bodySmall.line(14),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
    return FrostedPressable(
      onPressed: open == null ? null : () => open(context),
      semanticLabel: [
        ?frostedPlainText(account.name),
        ?frostedPlainText(meta),
      ].join(', '),
      role: FrostedPressRole.link,
      selected: current ? true : null,
      radius: t.roundEnd(FrostedCorners.rFull),
      child: foot,
    );
  }
}
