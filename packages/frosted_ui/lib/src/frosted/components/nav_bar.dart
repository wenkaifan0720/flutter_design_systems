import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawCorner;

import '../chrome_metrics.dart';
import '../parts/chosen_plate.dart';
import '../parts/css_shadow.dart';
import '../parts/dim.dart';
import '../parts/face.dart';
import '../parts/key_focus.dart';
import '../parts/press_face.dart';
import '../parts/sliding_pill.dart';
import '../parts/styled.dart';
import '../theme.dart';
import '../parts/words.dart';

/// One destination of the tab bar and the sidebar, as generated apps
/// declare a tab: its [icon], the [label] printed under it (and spoken) and
/// the walkthrough [key] set on its hit target, positionally. While selected
/// it wears its [selectedIcon] (null wears [icon] in the text colour). Its glyphs are
/// widgets (an [Icon], an SVG, a painted mark), sized and coloured through
/// [IconTheme]. As the app's main act (the text colour pill in the tab
/// bar's middle), the sidebar's text colour button prints its [actionLabel]
/// ([FrostedNavItem.action]).
///
/// ```dart
/// FrostedNavItem(Icon(FrostedGlyphs.chartPie), Text('Spending'), key: ValueKey('open-spending'))
/// ```
@immutable
class FrostedNavItem {
  /// Creates a [FrostedNavItem].
  const FrostedNavItem(this.icon, this.label, {this.key, this.selectedIcon})
    : actionLabel = null;

  /// The app's main act as a tab (the text colour pill on a phone), whose text colour
  /// button in the sidebar says [actionLabel]: "Move money" where the pill is
  /// "Move".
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

  /// The destination's glyph.
  final Widget icon;

  /// The destination's name.
  final Widget label;

  /// The glyph while it is the current destination; null keeps [icon].
  final Widget? selectedIcon;

  /// A key for its tab.
  final Key? key;

  /// The text the sidebar's text colour button prints when this tab is the app's
  /// main act: "Move money" where the pill is called "Move". Null prints
  /// [label].
  final Widget? actionLabel;
}

/// The phone tab bar: a frosted slab of glass 64 tall with its corners at 22, a
/// rim of light along its top, its hairline edge and a soft shadow under it,
/// standing on the page's gutter (16 in from the screen's sides) over a fade
/// into the canvas (12 under it, or the system's inset where that is more). The
/// chosen tab's plate stands 4 inside the slab on every side, its corners
/// concentric with the slab's. The tabs share its width evenly, each its glyph
/// 4 over its word in the faint text colour, the selected one in the text colour with its word
/// semibold. The middle of five tabs, or the shell's [action], is the text colour pill:
/// the app's main act printing its glyph and its word on the text colour, ringed while
/// its page is shown. An [accessory] stands 8 over the slab. On the media
/// background ([solid]) the band is the solid background and nothing blurs. From a
/// tablet's width ([FrostedBreakpoints.medium]) the slab hugs its tabs
/// ([FrostedChromeMetrics.tabBarTabMedium] each) in the middle of the foot
/// rather than spanning the window, as wide as an [accessory] needs at least.
///
/// For an app that builds a frame of its own: mount the one bar at the foot
/// of every root, outside the pages. `FrostedAppShell` draws its own tab
/// bar.
///
/// ```dart
/// FrostedNavigationBar(items: tabs, selectedIndex: 0, onDestinationSelected: select)
/// ```
class FrostedNavigationBar extends StatelessWidget {
  /// Creates a [FrostedNavigationBar].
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

  /// The destinations, three to five.
  final List<FrostedNavItem> items;

  /// The selected destination's index.
  final int selectedIndex;

  /// Called with the index of the pressed tab.
  final ValueChanged<int>? onDestinationSelected;

  /// What rides over the slab (a now-playing strip).
  final Widget? accessory;

  /// Paint the solid background and blur nothing (the media background).
  final bool solid;

  /// This bar's own style, over `FrostedThemeData.components.navigationBar`:
  /// the slab's fill, edge colour or a whole side, shape and padding.
  ///
  /// ```dart
  /// FrostedNavigationBar(
  ///   items: tabs,
  ///   style: const FrostedStyle(
  ///     fill: WidgetStatePropertyAll(Color(0xF2FFFFFF)),
  ///   ),
  /// )
  /// ```
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`,
  /// `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  /// Where the text colour pill stands among [count] tabs: the middle one of five
  /// (Frosted's Move) when the shell has no act of its own; none otherwise.
  static int? actTab(int count, {required bool action}) =>
      !action && count == 5 ? 2 : null;

  /// Where the shell's act stands as the pill among [count] tabs: in the
  /// slab's middle, before the tab at the returned index.
  static int actIndex(int count) => count ~/ 2;

  /// The bar's height over a bottom [inset]: the slab and the space under
  /// it.
  static double heightIn(double inset) =>
      FrostedChromeMetrics.slabHeight +
      math.max(FrostedChromeMetrics.tabBarBottom, inset);

  /// The fade the bar stands on, 104 up from the screen's foot
  /// ([FrostedChromeMetrics.tabBarFade]) across the window: nothing at its
  /// top, most of the canvas at 48%, the canvas from 80%.
  static LinearGradient fade(FrostedThemeData t) => LinearGradient(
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
            child: FrostedNavAction(
              key: item.key,
              icon: item.icon,
              label: item.label,
              selected: i == selectedIndex,
              onPressed: go == null ? null : () => go(i),
            ),
          )
        else
          Expanded(
            child: _Tab(
              item: item,
              selected: i == selectedIndex,
              onTap: go == null ? null : () => go(i),
              textStyle: s.textStyle,
              iconSize: s.iconSize,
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

/// The tabs' row with the selection under them: a brighter pill of glass
/// that slides from the tab left to the tab chosen (at once under Reduce
/// Motion). The act's cell ([act]) never takes the pill: the text colour pill is
/// its own.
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

  /// On the media background: the pill is painted, blurring nothing, as the
  /// band under it is.
  final bool solid;

  /// The plate's corner: the slab's, less the plate's inset.
  final double radius;

  /// The plate's outline when a style cuts the slab to one.
  final OutlinedBorder? shape;

  final int selected;
  final int? act;

  /// Each cell's tab, null for the shell's act.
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

/// The slab's middle column: as wide as the pill, 6 of space either side.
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

  /// The bar's style's words and glyph size, over the tab's own.
  final TextStyle? textStyle;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final ink = selected
        ? t.colorScheme.textPrimary
        : t.colorScheme.textTertiary;
    final tap = onTap;
    return FrostedFocusHeard(
      builder: (context, focused) => Semantics(
        focusable: tap != null,
        focused: tap != null ? focused : null,

        button: true,
        selected: selected,
        label: frostedPlainText(item.label),
        excludeSemantics: true,
        onTap: tap,
        // Tab reaches each destination; Enter or Space goes there. The ring
        // stands inside the cell, so the slab never clips it.
        child: FrostedKeyFocus(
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

/// The text colour pill in the tab bar's middle: the app's main act, 40 tall, its glyph
/// 5 before its word on the text colour with a light along its top and its own lift;
/// ringed in white and text colour while [selected]. Unlit ([lit] false) it is a pill of
/// the brighter glass with its glyph and word in the text colour. Read as a button
/// named [label]. The tab bar stands its middle tab or the shell's act as one.
///
/// ```dart
/// FrostedNavAction(icon: Icon(FrostedGlyphs.arrowRightLeft), label: Text('Move'), selected: true, onPressed: openMove)
/// ```
class FrostedNavAction extends StatelessWidget {
  /// Creates a [FrostedNavAction].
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

  /// The act's glyph.
  final Widget icon;

  /// The word on the pill, and what a screen reader says.
  final Widget label;

  /// What a press does.
  final VoidCallback? onPressed;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// Whether the pill's page is the one shown.
  final bool selected;

  /// The text colour pill, or the glass one of a quieter act.
  final bool lit;

  /// This part's style, over the theme's `components.appBar`: its own surface's
  /// fill, edge or side, outline, shadows, depth and space
  /// ([FrostedStyled.isSurface]), its size, and its text and glyphs.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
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
    return FrostedFocusHeard(
      builder: (context, focused) => Semantics(
        focusable: press != null,
        focused: press != null ? focused : null,

        button: true,
        selected: selected,
        label: frostedPlainText(label),
        excludeSemantics: true,
        onTap: press,
        // Tab reaches the act; Enter or Space presses it.
        child: FrostedKeyFocus(
          focusNode: focusNode,
          autofocus: autofocus,
          enabled: press != null,
          radius: h / 2,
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
            radius: BorderRadius.circular(h / 2),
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
            radius: BorderRadius.circular(h / 2),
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
