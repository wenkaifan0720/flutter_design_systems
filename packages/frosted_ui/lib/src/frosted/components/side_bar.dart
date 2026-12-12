import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../chrome_metrics.dart';
import '../parts/chosen_plate.dart';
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

/// The desktop sidebar from 1024 wide: a column 240 wide down the window's left
/// edge in a translucent white over the light, a hairline at its right edge, 28
/// above its parts, 20 at their start, 16 at their end and 24 under them, 24
/// between: the app's wordmark ([brand], its mark on the text colour), the main act as
/// the text colour button (the tab the phone draws as the pill), the tabs as links in pills (the selected one on the brighter
/// glass, its glyph and word in the text colour), and at the foot the account: the
/// avatar, the name and its quiet line, on the highlighted pill while its profile is
/// shown. On a page that lights none ([noneCurrent]: the notifications) no
/// destination is current. A [header] stands in the wordmark's place and a
/// [footer] in the account's.
///
/// For an app that builds a frame of its own: mount it in place of the tab
/// bar at desktop width, outside the pages. `FrostedAppShell` draws its own
/// sidebar.
///
/// ```dart
/// FrostedNavigationDrawer(items: tabs, selectedIndex: 0, onDestinationSelected: select, brand: 'Harbor')
/// ```
class FrostedNavigationDrawer extends StatelessWidget {
  /// Creates a [FrostedNavigationDrawer].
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

  /// The destinations, in the tab bar's order.
  final List<FrostedNavItem> items;

  /// The selected destination's index.
  final int selectedIndex;

  /// Called with the index of the pressed destination; null leaves the
  /// destinations inert.
  final ValueChanged<int>? onDestinationSelected;

  /// What stands at the top in place of the [brand]'s wordmark.
  final Widget? header;

  /// What stands at the foot in place of the account.
  final Widget? footer;

  /// The app's wordmark.
  final String? brand;

  /// Whether the account's profile is the page shown.
  final bool profileCurrent;

  /// Whether the page shown lights no destination (the notifications).
  final bool noneCurrent;

  /// Paint the solid background (the media background).
  final bool solid;

  /// This part's style, over the theme's `components.navigationDrawer`: its own
  /// surface's fill, edge or side, outline, shadows, depth and space
  /// ([FrostedStyled.isSurface]), its size, and its text and glyphs.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `depth` and
  /// `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled.surface(
    layers: [style, FrostedTheme.of(context).components.navigationDrawer],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    final account = FrostedAccountScope.maybeOf(context);
    final actTab = FrostedNavigationBar.actTab(items.length, action: false);
    final name = brand;
    final select = onDestinationSelected;
    // The sidebar is a bar of glass the page's backdrop runs on under,
    // edged by a hairline at its end.
    return FrostedGlass(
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
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            FrostedChromeMetrics.sideStart,
            FrostedChromeMetrics.sideTop,
            FrostedChromeMetrics.sideEnd + FrostedChromeMetrics.outline,
            FrostedChromeMetrics.sideBottom,
          ),
          child: Column(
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
                FrostedSidebarAction(
                  key: items[actTab].key,
                  icon: items[actTab].icon,
                  label: items[actTab].actionLabel ?? items[actTab].label,
                  selected:
                      actTab == selectedIndex &&
                      !profileCurrent &&
                      !noneCurrent,
                  onPressed: select == null ? null : () => select(actTab),
                ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: FrostedChromeMetrics.navGap,
                children: [
                  for (final (i, item) in items.indexed)
                    if (i != actTab)
                      _Link(
                        item: item,
                        selected:
                            i == selectedIndex &&
                            !profileCurrent &&
                            !noneCurrent,
                        onTap: select == null ? null : () => select(i),
                      ),
                ],
              ),
              const Spacer(),
              if (footer case final footer?)
                footer
              else if (account != null)
                _Foot(account: account, current: profileCurrent),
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

/// The sidebar's main act: the text colour button 40 tall across the sidebar, its glyph
/// 8 before its word, both on the text colour; ringed in white and text colour while [selected]
/// (Move money).
///
/// ```dart
/// FrostedSidebarAction(icon: Icon(FrostedGlyphs.arrowRightLeft), label: Text('Move money'), onPressed: openMove)
/// ```
class FrostedSidebarAction extends StatelessWidget {
  /// Creates a [FrostedSidebarAction].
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

  /// The act's glyph.
  final Widget icon;

  /// The act's words.
  final Widget label;

  /// What a press does.
  final VoidCallback? onPressed;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// Whether the act's page is the one shown.
  final bool selected;

  /// This part's style, over the theme's `components.navigationDrawer`: its own
  /// surface's fill, edge or side, outline, shadows, depth and space
  /// ([FrostedStyled.isSurface]), its size, and its text and glyphs.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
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
      radius: h / 2,
      child: SizedBox(
        height: h,
        child: FrostedGlass(
          material: FrostedMaterial.paint,
          radius: BorderRadius.circular(h / 2),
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
      radius: h / 2,
      child: SizedBox(
        height: h,
        // Under the page shown the bar's own glass is lit, level with it;
        // the others are the bar's glass as it stands. Both keep the same room,
        // so a link's glyph and word stand still when it is chosen (one
        // leading keyline).
        child: selected
            ? FrostedChosenPlate(
                radius: BorderRadius.circular(h / 2),
                padding: const EdgeInsets.symmetric(
                  horizontal: FrostedChromeMetrics.navLinkInset,
                ),
                child: row,
              )
            : FrostedGlass(
                material: FrostedMaterial.paint,
                radius: BorderRadius.circular(h / 2),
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
            radius: BorderRadius.circular(FrostedCorners.rFull),
            padding: footInset,
            child: child,
          )
        : FrostedGlass(
            material: FrostedMaterial.paint,
            radius: BorderRadius.circular(FrostedCorners.rFull),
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
      radius: FrostedCorners.rFull,
      child: foot,
    );
  }
}
