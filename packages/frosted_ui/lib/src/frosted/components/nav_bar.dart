import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawCorner,
        RawLinearGradient,
        RawNavigationGroup,
        RawNavigationItem,
        RawNavigationMode;

import '../chrome_metrics.dart';
import '../parts/chosen_plate.dart';
import '../parts/corner.dart';
import '../parts/css_shadow.dart';
import '../parts/dim.dart';
import '../parts/face.dart';
import '../parts/key_focus.dart';
import '../parts/own_pointer.dart';
import '../parts/press_face.dart';
import '../parts/sliding_pill.dart';
import '../parts/styled.dart';
import '../theme.dart';
import '../parts/words.dart';

/// A page of the navigation, for the bar at the bottom and for the sidebar: an [icon], a [label], and perhaps a
/// [selectedIcon]. An icon can be any widget; it gets its size and colour from the [IconTheme].
///
/// [FrostedNavItem.action] is the main button of the app instead of a page.
///
/// ```dart
/// FrostedNavItem(Icon(FrostedGlyphs.chartPie), Text('Spending'), key: ValueKey('open-spending'))
/// ```
@immutable
class FrostedNavItem {
  /// A page with an [icon] and a [label].
  const FrostedNavItem(this.icon, this.label, {this.key, this.selectedIcon})
    : actionLabel = null;

  /// The main button of the app: a dark button with [label] in the bar at the bottom, as "Move", and with [actionLabel]
  /// in the sidebar, as "Move money".
  ///
  /// ```dart
  /// FrostedNavItem.action(Icon(FrostedGlyphs.arrowRightLeft), Text('Move'), actionLabel: Text('Move money'))
  /// ```
  const FrostedNavItem.action(
    this.icon,
    this.label, {
    required Widget this.actionLabel,
    this.key,
  }) : selectedIcon = null;

  /// Its icon.
  final Widget icon;

  /// Its name.
  final Widget label;

  /// The icon while it is selected; null keeps [icon].
  final Widget? selectedIcon;

  /// The key of its tab.
  final Key? key;

  /// The label of the main button in the sidebar; null uses [label].
  final Widget? actionLabel;
}

/// The bar at the bottom of a phone, on glass, with three to five [items]. The selected tab has a lighter background.
///
/// With five tabs the middle one is a dark button, for the main action of the app. An [accessory] is above the bar.
/// From [FrostedBreakpoints.medium] on the bar is only as wide as its tabs.
///
/// [FrostedAppShell] has its own bar. Use this one for a layout of your own, once, outside the pages.
///
/// ```dart
/// FrostedNavigationBar(items: tabs, selectedIndex: 0, onDestinationSelected: select)
/// ```
class FrostedNavigationBar extends StatelessWidget {
  /// A bar with [items].
  const FrostedNavigationBar({
    required this.items,
    this.selectedIndex = 0,
    this.onDestinationSelected,
    this.accessory,
    this.solid = false,
    this.style,
    super.key,
  }) : assert(
         selectedIndex >= 0,
         'A navigation bar\'s selected index is not negative.',
       );

  /// The pages: three to five.
  final List<FrostedNavItem> items;

  /// The index of the selected page.
  final int selectedIndex;

  /// Called with the index of the pressed tab.
  final ValueChanged<int>? onDestinationSelected;

  /// What is above the bar, such as a player.
  final Widget? accessory;

  /// Whether the background is a plain colour without blur, as over a video.
  final bool solid;

  /// Its style, over [FrostedComponentThemes.navigationBar].
  ///
  /// ```dart
  /// FrostedNavigationBar(
  ///   items: tabs,
  ///   style: const FrostedStyle(
  ///     backgroundColor: WidgetStatePropertyAll(Color(0xF2FFFFFF)),
  ///   ),
  /// )
  /// ```
  ///
  /// Doesn't use `foregroundColor` and `iconColor`.
  final FrostedStyle? style;

  /// The index of the tab that is the dark button: the middle one of five when the app has no [action], or else null.
  static int? actTab(int count, {required bool action}) =>
      !action && count == 5 ? 2 : null;

  /// The index of the tab before which the main button of the app is, among [count] tabs.
  static int actIndex(int count) => count ~/ 2;

  /// The height of the bar with the space below it, for a safe area of [inset].
  static double heightIn(double inset) =>
      FrostedChromeMetrics.slabHeight +
      math.max(FrostedChromeMetrics.tabBarBottom, inset);

  /// The page's colour that fades in behind the bar, over [FrostedChromeMetrics.tabBarFade] from the bottom.
  static LinearGradient fade(FrostedThemeData t) => RawLinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      t.glass.barFade.withValues(alpha: 0),
      t.glass.barFade.withValues(
        alpha: FrostedChromeMetrics.tabBarFadeMidAlpha,
      ),
      t.glass.barFade,
    ],
    stops: const [
      0,
      FrostedChromeMetrics.tabBarFadeMid,
      FrostedChromeMetrics.tabBarFadeLow,
    ],
  );

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final inset = MediaQuery.paddingOf(context).bottom;
    final actTab = FrostedNavigationBar.actTab(items.length, action: false);
    final go = onDestinationSelected;
    final s = FrostedStyleLayers(
      style,
      t.components.navigationBar,
      const <WidgetState>{},
      t,
    );
    final cells = <Widget>[
      for (final (i, item) in items.indexed)
        if (i == actTab)
          _ActCell(
            child: RawNavigationItem(
              index: i,
              child: FrostedNavAction(
                key: item.key,
                icon: item.icon,
                label: item.label,
                selected: i == selectedIndex,
                onPressed: go == null ? null : () => go(i),
              ),
            ),
          )
        else
          Expanded(
            child: RawNavigationItem(
              index: i,
              child: _Tab(
                item: item,
                selected: i == selectedIndex,
                onTap: go == null ? null : () => go(i),
                textStyle: s.textStyle,
                iconSize: s.iconSize,
              ),
            ),
          ),
    ];
    final cellTabs = <int?>[for (var i = 0; i < items.length; i++) i];
    final (edge, edges) = s.edgeOf(t.glass.edge, FrostedStrokes.regular);
    // How far the chosen plate stands inside the slab's outline, on every
    // side: its own inset past the slab's edge.
    final plateInset = FrostedChromeMetrics.selectionInset + edges.top;
    final own = t.corner(RawCorner.extraLarge, FrostedChromeMetrics.slabRadius);
    final cut = s.given(FrostedCorners.large, own: own);
    // The slab's height, or a style's; the shell measures the bar it holds.
    final height = s.heightOr(FrostedChromeMetrics.slabHeight);
    final radius = FrostedStyleLayers.radiusOf(cut, height, own);
    final slab = SizedBox(
      height: height,
      // The bar's glass: the page passes under it, blurred, over the fade
      // that dissolves it into the canvas (the build's foot).
      child: FrostedGlass(
        material: solid ? FrostedMaterial.paint : FrostedMaterial.bar,
        radius: BorderRadius.circular(radius),
        shape: cut,
        color: s.fill ?? (solid ? t.colorScheme.surface : null),
        edge: edge,
        edges: edges,
        sheen: t.glass.rim,
        shadows: s.lift(t.shadows.bar),
        padding:
            s.padding?.resolve(Directionality.of(context)) ??
            // FrostedChromeMetrics.slabInset: none.
            EdgeInsets.zero,
        child: RawNavigationGroup(
          mode: RawNavigationMode.bar,
          selectedIndex: selectedIndex,
          count: items.length,
          child: _SlidingSelection(
            selected: selectedIndex,
            act: actTab,
            tabs: cellTabs,
            solid: solid,
            // The plate follows the slab's outline, set in by its inset and
            // the slab's edge (which takes room inside the face).
            radius: math.max(0, radius - plateInset),
            shape: FrostedStyleLayers.around(cut, -plateInset),
            children: cells,
          ),
        ),
      ),
    );
    final bottom = math.max(FrostedChromeMetrics.tabBarBottom, inset);
    final box = Padding(
      padding: EdgeInsets.fromLTRB(
        FrostedChromeMetrics.tabBarSide,
        0,
        FrostedChromeMetrics.tabBarSide,
        bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: FrostedChromeMetrics.accessoryGap,
        children: [?accessory, slab],
      ),
    );
    final hugged = FrostedBreakpoints.isCompact(context)
        ? box
        : Align(
            alignment: Alignment.bottomCenter,
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth:
                    2 * FrostedChromeMetrics.tabBarSide +
                    math.max(
                      cells.length * FrostedChromeMetrics.tabBarTabMedium,
                      accessory == null
                          ? 0.0
                          : FrostedChromeMetrics.tabBarAccessoryMedium,
                    ),
              ),
              child: box,
            ),
          );
    if (solid) {
      return ColoredBox(color: t.colorScheme.background, child: hugged);
    }
    // The fade runs 104 up from the screen's foot, past the slab's top and
    // across the window, so what passes under the glass dissolves into the
    // canvas: no card's edge or rounded foot frames the slab (without it, a
    // card on the same gutter ran 1 outside the slab's sides and rounded
    // off 9 under it).
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: FrostedChromeMetrics.tabBarFade,
          child: IgnorePointer(
            child: DecoratedBox(decoration: BoxDecoration(gradient: fade(t))),
          ),
        ),
        hugged,
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<FrostedNavItem>('items', items))
      ..add(IntProperty('selectedIndex', selectedIndex, defaultValue: 0))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onDestinationSelected',
          onDestinationSelected,
        ),
      )
      ..add(FlagProperty('solid', value: solid, ifTrue: 'solid'))
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}

/// The tabs, with the background of the selected one, which moves to another at a press, or changes at once under
/// Reduce Motion. The main button ([act]) has none.
class _SlidingSelection extends StatelessWidget {
  const _SlidingSelection({
    required this.selected,
    required this.act,
    required this.tabs,
    required this.solid,
    required this.radius,
    required this.shape,
    required this.children,
  });

  /// Whether the background is a plain colour without blur.
  final bool solid;

  /// The corner radius of the background: that of the bar, less the space round it.
  final double radius;

  /// The shape of the background when a style gives the bar one.
  final OutlinedBorder? shape;

  final int selected;
  final int? act;

  /// The index of the tab for each child; null for the main button.
  final List<int?> tabs;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    // The act's own tab is selected by its ink pill.
    final cell = selected == act ? -1 : tabs.indexOf(selected);
    return FrostedSlidingPill(
      count: children.length,
      selected: cell < 0 ? null : cell,
      inset: const EdgeInsets.all(FrostedChromeMetrics.selectionInset),
      // Under the chosen tab the bar's own glass is lit, level with it.
      pill: FrostedChosenPlate(
        radius: BorderRadius.circular(radius),
        shape: shape,
      ),
      builder: (context, keys) => Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, cell) in children.indexed)
            cell is Expanded
                ? Expanded(
                    flex: cell.flex,
                    child: KeyedSubtree(key: keys[i], child: cell.child),
                  )
                : KeyedSubtree(key: keys[i], child: cell),
        ],
      ),
    );
  }
}

/// The place of the main button in the middle of the bar, with space on both sides.
class _ActCell extends StatelessWidget {
  const _ActCell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: FrostedChromeMetrics.movePillPadding,
    ),
    child: Center(child: child),
  );
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.item,
    required this.selected,
    required this.onTap,
    this.textStyle,
    this.iconSize,
  });

  final FrostedNavItem item;
  final bool selected;
  final VoidCallback? onTap;

  /// The text style and the icon size of the bar's style.
  final TextStyle? textStyle;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final ink = selected
        ? t.colorScheme.textPrimary
        : t.colorScheme.textTertiary;
    final tap = onTap;
    final place = RawNavigationItem.maybeOf(context);
    final tab = FrostedFocusHeard(
      builder: (context, focused) => Semantics(
        enabled: tap != null,
        focusable: tap != null,
        focused: tap != null ? focused : null,
        role: SemanticsRole.tab,
        selected: selected,
        label: [
          ?frostedPlainText(item.label),
          ?place?.label(context),
        ].join('\n'),
        excludeSemantics: true,
        onTap: tap,
        // Enter or Space goes there. The ring stands inside the cell, so the
        // slab never clips it.
        child: FrostedKeyFocus(
          focusNode: place?.focusNode,
          enabled: tap != null,
          radius: t.corner(RawCorner.small, FrostedCorners.r10),
          ringInsets: const EdgeInsets.all(FrostedStrokes.heavy),
          ringInside: true,
          keys: {
            if (tap != null) ...{
              LogicalKeyboardKey.enter: tap,
              LogicalKeyboardKey.numpadEnter: tap,
              LogicalKeyboardKey.space: tap,
            },
          },
          // The pointer's click cursor over the whole cell while it goes
          // somewhere.
          child: MouseRegion(
            cursor: tap != null ? SystemMouseCursors.click : MouseCursor.defer,
            // Held, the item fades as a pressable's surface does under a
            // finger.
            child: FrostedPressArea(
              enabled: tap != null,
              child: GestureDetector(
                key: item.key,
                behavior: HitTestBehavior.opaque,
                onTap: tap,
                child: FrostedPressedSurface(
                  child: FrostedEase<(Color, TextStyle)>(
                    value: (
                      ink,
                      (selected
                              ? t.textTheme.tab.semibold.c(ink)
                              : t.textTheme.tab.c(ink))
                          .merge(textStyle),
                    ),
                    lerp: FrostedEase.colorAndTextStyle,
                    builder: (context, shown) => _tabFace(
                      context,
                      t,
                      FrostedMotion.of(context),
                      shown.$1,
                      shown.$2,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    // A mouse lays no light under a place's name.
    return FrostedOwnPointer(child: tab);
  }

  Widget _tabFace(
    BuildContext context,
    FrostedThemeData t,
    FrostedMotion motion,
    Color ink,
    TextStyle words,
  ) {
    final glyph = selected ? (item.selectedIcon ?? item.icon) : item.icon;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: FrostedChromeMetrics.tabGap,
        children: [
          // The chosen glyph (a filled one) fades in over the plain one as
          // the tab is chosen, and back as it is left, rather than cutting.
          AnimatedSwitcher(
            duration: motion.base,
            switchInCurve: motion.curve,
            switchOutCurve: motion.curve,
            child: KeyedSubtree(
              key: ValueKey(selected && item.selectedIcon != null),
              child: IconTheme.merge(
                data: IconThemeData(
                  size: iconSize ?? FrostedChromeMetrics.tabGlyph,
                  color: ink,
                ),
                child: glyph,
              ),
            ),
          ),
          frostedText(
            context,
            item.label,
            words,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// The dark button in the middle of the bar at the bottom, for the main action of the app. While its page is open it
/// has a ring ([selected]). With [lit] false it is of light glass.
///
/// [FrostedNavigationBar] has it by itself.
///
/// ```dart
/// FrostedNavAction(icon: Icon(FrostedGlyphs.arrowRightLeft), label: Text('Move'), selected: true, onPressed: openMove)
/// ```
class FrostedNavAction extends StatelessWidget {
  /// A button with an [icon] and a [label].
  const FrostedNavAction({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.selected = false,
    this.lit = true,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// Its icon.
  final Widget icon;

  /// Its label, also for a screen reader.
  final Widget label;

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// Whether its page is open.
  final bool selected;

  /// Whether it is dark; false makes it of light glass.
  final bool lit;

  /// Its style, over [FrostedComponentThemes.appBar], for its surface, its size, its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled.surface(
    layers: [style, FrostedTheme.of(context).components.appBar],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    const h = FrostedChromeMetrics.movePill;
    final ink = lit ? t.colorScheme.onButton : t.colorScheme.textPrimary;
    final rings = selected
        ? [
            frostedShadow(
              color: t.colorScheme.ringInner,
              spread: FrostedChromeMetrics.movePillRingInner,
            ),
            frostedShadow(
              color: t.colorScheme.ringOuter,
              spread: FrostedChromeMetrics.movePillRingOuter,
            ),
          ]
        : const <BoxShadow>[];
    final words = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: FrostedChromeMetrics.movePillGap,
      children: [
        IconTheme.merge(
          data: IconThemeData(
            size: FrostedChromeMetrics.movePillGlyph,
            color: ink,
          ),
          child: icon,
        ),
        frostedText(
          context,
          label,
          t.textTheme.tab.semibold.c(ink),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
    final padding = const EdgeInsetsDirectional.only(
      start: FrostedChromeMetrics.movePillInsetStart,
      end: FrostedChromeMetrics.movePillInsetEnd,
    ).resolve(Directionality.of(context));
    final press = onPressed;
    // A destination of the bar, or a button of its own.
    final place = RawNavigationItem.maybeOf(context);
    return FrostedFocusHeard(
      builder: (context, focused) => Semantics(
        enabled: press != null,
        focusable: press != null,
        focused: press != null ? focused : null,
        role: place == null ? null : SemanticsRole.tab,
        button: place == null ? true : null,
        selected: selected,
        label: [?frostedPlainText(label), ?place?.label(context)].join('\n'),
        excludeSemantics: true,
        onTap: press,
        // Tab reaches the act; Enter or Space presses it.
        child: FrostedKeyFocus(
          focusNode: focusNode ?? place?.focusNode,
          autofocus: autofocus,
          enabled: press != null,
          radius: t.roundEnd(h / 2),
          keys: {
            if (press != null) ...{
              LogicalKeyboardKey.enter: press,
              LogicalKeyboardKey.numpadEnter: press,
              LogicalKeyboardKey.space: press,
            },
          },
          child: MouseRegion(
            cursor: press != null
                ? SystemMouseCursors.click
                : MouseCursor.defer,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: press,
              child: _pill(t, h, rings, padding, words),
            ),
          ),
        ),
      ),
    );
  }

  Widget _pill(
    FrostedThemeData t,
    double h,
    List<BoxShadow> rings,
    EdgeInsets padding,
    Widget words,
  ) => SizedBox(
    height: h,
    child: lit
        ? FrostedGlass(
            material: FrostedMaterial.paint,
            radius: BorderRadius.circular(t.roundEnd(h / 2)),
            gradients: [t.colorScheme.buttonFill],
            sheen: t.colorScheme.buttonSheen,
            shadows: [
              ...rings,
              frostedShadow(
                y: 6,
                blur: 14,
                spread: -8,
                color: t.shadows.button.first.color.withValues(alpha: 0.6),
              ),
            ],
            padding: padding,
            child: words,
          )
        : FrostedGlass(
            material: FrostedMaterial.paint,
            radius: BorderRadius.circular(t.roundEnd(h / 2)),
            color: t.glass.fillHigh,
            edge: t.glass.edge,
            sheen: t.glass.rim,
            shadows: rings,
            padding: padding,
            child: words,
          ),
  );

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
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(FlagProperty('lit', value: lit, ifFalse: 'lit: false'));
  }
}
