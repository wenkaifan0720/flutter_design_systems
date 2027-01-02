/// App bars, and the search bar.
library;

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart' show SchedulerBinding, SchedulerPhase;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../elevation.dart';
import '../icons.dart';
import '../parts/cap_label.dart';
import '../parts/reach.dart';
import '../parts/style_side.dart';
import '../parts/styled_content.dart';
import '../internal/tokens/app_bar_large_flexible_tokens.g.dart';
import '../internal/tokens/app_bar_medium_flexible_tokens.g.dart';
import '../internal/tokens/app_bar_small_tokens.g.dart';
import '../internal/tokens/app_bar_tokens.g.dart';
import '../internal/tokens/behavior.g.dart';
import '../internal/tokens/filled_text_field_tokens.g.dart';
import '../internal/tokens/keys.g.dart';
import '../internal/tokens/search_bar_tokens.g.dart';
import '../internal/tokens/search_view_tokens.g.dart';
import '../motion.dart';
import '../states.dart';
import '../strings.dart';
import '../theme.dart';
import 'icon_buttons.dart';
import 'menus.dart';
import '../parts/style_layers.dart';
import 'overlays.dart' show ExpressiveBackHandleRoute, expressiveSettleTime;
import 'page.dart' show ExpressivePage;
import '../parts/child_widgets.dart';

import 'package:ui_core/ui_core.dart';

import '../glyphs.dart';
import '../parts/corners.dart';
import 'text_editing.dart';

// ---------------------------------------------------------------------------
// Easings Compose maps scroll and gesture fractions through (layout
// mappings of a position, never timing curves).

/// How the small title fades in while the bar gets smaller.
const Curve _topTitleAlphaEasing = Cubic(0.8, 0, 0.8, 0.15);

/// How the background changes while the bar gets smaller.
const Curve _fastOutLinearIn = Cubic(
  ExpressiveAppBarBehavior.containerColorEasingX1,
  ExpressiveAppBarBehavior.containerColorEasingY1,
  ExpressiveAppBarBehavior.containerColorEasingX2,
  ExpressiveAppBarBehavior.containerColorEasingY2,
);

/// How far the page must have scrolled before the bar gets its background.
const _overlapThreshold = 0.01;

/// How small the search page gets during a back gesture.
const _predictiveBackMinScale = 9 / 10;

// ---------------------------------------------------------------------------
// Scroll state.

/// How far a page has scrolled below its app bar.
///
/// An `ExpressiveScaffold` gives it to its bar by itself. Set it only for a bar
/// outside one.
///
/// ```dart
/// ExpressiveAppBar(title: Text('Trips'), large: true, scroll: ExpressiveAppBarScroll(heightOffset: -28))
/// ```
@immutable
class ExpressiveAppBarScroll {
  /// A bar that is smaller by [heightOffset], over a page scrolled by
  /// [contentOffset].
  const ExpressiveAppBarScroll({
    this.heightOffset = 0,
    this.contentOffset = 0,
    this.overlay = false,
  }) : assert(heightOffset <= 0, 'a bar only collapses (heightOffset <= 0)');

  /// A page that hasn't scrolled.
  static const ExpressiveAppBarScroll rest = ExpressiveAppBarScroll();

  /// How much smaller the bar is: 0, or a negative number.
  final double heightOffset;

  /// How far the page has scrolled: 0, or a negative number.
  final double contentOffset;

  /// Whether the page begins behind the bar, which then has no background until
  /// the page scrolls.
  final bool overlay;

  /// How much of a bar with a height of [rowHeight] has the page behind it,
  /// from 0 to 1.
  double overlappedFraction(double rowHeight) =>
      rowHeight <= 0 ? 0 : (-contentOffset / rowHeight).clamp(0.0, 1.0);

  @override
  bool operator ==(Object other) =>
      other is ExpressiveAppBarScroll &&
      other.heightOffset == heightOffset &&
      other.contentOffset == contentOffset &&
      other.overlay == overlay;

  @override
  int get hashCode => Object.hash(heightOffset, contentOffset, overlay);
}

/// Gives an [ExpressiveAppBarScroll] to the app bar below it.
class ExpressiveAppBarScrollScope extends InheritedWidget {
  /// Gives [scroll] to [child].
  const ExpressiveAppBarScrollScope({
    required this.scroll,
    required super.child,
    super.key,
  });

  /// How far the page has scrolled.
  final ExpressiveAppBarScroll scroll;

  /// The nearest one, or null.
  static ExpressiveAppBarScroll? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<ExpressiveAppBarScrollScope>()
      ?.scroll;

  @override
  bool updateShouldNotify(ExpressiveAppBarScrollScope oldWidget) =>
      scroll != oldWidget.scroll;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<ExpressiveAppBarScroll>('scroll', scroll),
    );
  }
}

// ---------------------------------------------------------------------------
// The top bar.

/// The height of an app bar.
enum ExpressiveAppBarSize {
  /// One row, 64 high.
  small,

  /// The title is in a second row, 112 high in all, or 136 with a subtitle.
  medium,

  /// A larger title in a second row, 120 high in all, or 152 with a subtitle.
  large,
}

/// A button of an [ExpressiveAppBar]. From the third on, they are in a menu.
///
/// ```dart
/// ExpressiveAppBarAction(const Icon(ExpressiveSymbols.share), label: 'Share', onPressed: share)
/// ```
class ExpressiveAppBarAction extends StatelessWidget {
  /// A button with an [icon].
  const ExpressiveAppBarAction(
    this.icon, {
    required this.label,
    required this.onPressed,
    this.style,
    super.key,
    this.focusNode,
    this.autofocus = false,
  });

  /// Its style, over [ExpressiveThemeData.iconButtonTheme].
  ///
  /// Also uses `mouseCursor` and `tapTargetSize`.
  final ExpressiveComponentThemeData? style;

  /// The icon, such as an [Icon] with one of [ExpressiveSymbols].
  final Widget icon;

  /// The name for a screen reader and the tooltip, and the label in the menu.
  final String label;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  @override
  Widget build(BuildContext context) => ExpressiveIconButton(
    focusNode: focusNode,
    autofocus: autofocus,
    icon,
    style: style,
    onPressed: onPressed,
    semanticLabel: label,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('icon', icon))
      ..add(StringProperty('label', label))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode?>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

/// The bar at the top of a page, with its title and [actions].
///
/// It has a back button by itself, or a close button in a sheet. The bar shows
/// two actions; the others and [overflow] are in a menu, and have to be
/// [ExpressiveAppBarAction]s. For a search in place of the title use
/// [ExpressiveAppBar.search].
///
/// ```dart
/// ExpressiveAppBar(title: const Text('Trips'), subtitle: const Text('3 upcoming'), large: true, collapsing: true, actions: [ExpressiveAppBarAction(const Icon(ExpressiveSymbols.search), label: 'Search', onPressed: search)])
/// ```
class ExpressiveAppBar extends StatelessWidget {
  /// A bar with [title].
  ///
  /// With [large] it is an [ExpressiveAppBarSize.large] one.
  const ExpressiveAppBar({
    this.title,
    this.subtitle,
    this.leading,
    this.actions = const <Widget>[],
    this.overflow = const <ExpressiveMenuEntry>[],
    bool large = false,
    ExpressiveAppBarSize? size,
    this.centered = false,
    this.collapsing = false,
    this.scroll,
    this.style,
    super.key,
  }) : size =
           size ??
           (large ? ExpressiveAppBarSize.large : ExpressiveAppBarSize.small),
       search = null,
       assert(
         !collapsing || large || (size != null && size != .small),
         'collapsing is a flexible (medium or large) bar\'s',
       );

  /// A bar with a search bar in place of the title.
  const ExpressiveAppBar.search({
    required ExpressiveSearchBar this.search,
    this.leading,
    this.actions = const <Widget>[],
    this.overflow = const <ExpressiveMenuEntry>[],
    this.scroll,
    this.style,
    super.key,
  }) : title = null,
       subtitle = null,
       size = ExpressiveAppBarSize.small,
       centered = false,
       collapsing = false;

  /// No bar at all: `ExpressiveScaffold(topBar: ExpressiveAppBar.none)`.
  ///
  /// Without a `topBar`, a page gets one by itself.
  static const Widget none = SizedBox.shrink(
    key: ValueKey<String>('expressive:top-bar:none'),
  );

  /// Its style, over [ExpressiveThemeData.appBarTheme].
  ///
  /// Doesn't use `maximumSize`, `fixedSize`, `iconColor`, `alignment`,
  /// `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final ExpressiveComponentThemeData? style;

  /// The title.
  final Widget? title;

  /// A second line below the title.
  final Widget? subtitle;

  /// Something before the title; when null, the back or close button.
  final Widget? leading;

  /// The buttons at the end. From the third on, they are in a menu.
  final List<Widget> actions;

  /// More entries for the menu.
  final List<ExpressiveMenuEntry> overflow;

  /// The size.
  final ExpressiveAppBarSize size;

  /// Whether the title is in the middle.
  final bool centered;

  /// Whether a medium or large bar gets small when the page scrolls.
  final bool collapsing;

  /// How far the page has scrolled; when null, it comes from the
  /// `ExpressiveScaffold`.
  final ExpressiveAppBarScroll? scroll;

  /// The search bar in place of the title.
  final ExpressiveSearchBar? search;

  /// Whether the title has a row of its own.
  bool get isFlexible => search == null && size != ExpressiveAppBarSize.small;

  /// The back or close button for the current page; null on the first one.
  static Widget? autoLeading(BuildContext context) {
    final localizations = RawWidgetsLocalizations.of(context);
    void pop() => Navigator.maybePop(context);
    return switch (RawRoutePresentation.of(context)) {
      RawRoutePresentation.root => null,
      RawRoutePresentation.pushed => ExpressiveIconButton(
        const ExpressiveGlyph(RawGlyph.back),
        onPressed: pop,
        semanticLabel: localizations.backButtonTooltip,
      ),
      RawRoutePresentation.sheet => ExpressiveIconButton(
        const ExpressiveGlyph(RawGlyph.close),
        onPressed: pop,
        semanticLabel: localizations.closeButtonLabel,
      ),
    };
  }

  /// The height of the small bar, without the space for the status bar.
  double collapsedHeightOf(BuildContext context) {
    final resolved = context.expressiveTheme.appBarTheme.layeredUnder(style);
    const states = <WidgetState>{};
    final outline = expressiveStyleOutline(resolved.outline, states);
    final side =
        expressiveStyleSide(resolved.side, states) ??
        BorderSide.none.copyWith(
          color: outline,
          style: outline == null ? null : BorderStyle.solid,
        );
    final shape =
        resolved.outlineIn(context.expressiveTheme, states) ??
        (expressiveStyleSide(resolved.side, states) != null || outline != null
            ? context.expressiveTheme.shapes.none
            : null);
    final inset =
        shape
            ?.copyWith(side: side)
            .dimensions
            .resolve(Directionality.of(context)) ??
        EdgeInsets.zero;
    final padding =
        resolved.padding
            ?.resolve(states)
            ?.resolve(Directionality.of(context)) ??
        EdgeInsets.zero;
    return math.max(
      resolved.minimumSize?.resolve(states)?.height ?? 0,
      _rowHeightOf(context) + inset.vertical + padding.vertical,
    );
  }

  double _rowHeightOf(BuildContext context) {
    if (search != null) {
      return search!.heightOf(context) +
          2 * ExpressiveSearchBarBehavior.appBarVerticalPadding;
    }
    return math.max(
      context.expressiveTheme.density.height(
        ExpressiveAppBarSmallTokens.containerHeight,
        minimum: 48,
      ),
      _titleBlockHeight(
        context,
        title,
        subtitle,
        ExpressiveAppBarSmallTokens.titleFont,
        ExpressiveAppBarSmallTokens.subtitleFont,
        style: style,
      ),
    );
  }

  /// How much smaller a medium or large bar can get.
  double collapseRangeOf(BuildContext context) {
    if (!isFlexible) return 0;
    final medium = size == ExpressiveAppBarSize.medium;
    final double expanded = medium
        ? (subtitle == null
              ? ExpressiveAppBarMediumFlexibleTokens.containerHeight
              : ExpressiveAppBarMediumFlexibleTokens.largeContainerHeight)
        : (subtitle == null
              ? ExpressiveAppBarLargeFlexibleTokens.containerHeight
              : ExpressiveAppBarLargeFlexibleTokens.largeContainerHeight);
    return math.max(
      context.expressiveTheme.density.height(expanded) -
          context.expressiveTheme.density.height(
            ExpressiveAppBarSmallTokens.containerHeight,
            minimum: 48,
          ),
      _titleBlockHeight(
        context,
        title,
        subtitle,
        medium
            ? ExpressiveAppBarMediumFlexibleTokens.titleFont
            : ExpressiveAppBarLargeFlexibleTokens.titleFont,
        medium
            ? ExpressiveAppBarMediumFlexibleTokens.subtitleFont
            : ExpressiveAppBarLargeFlexibleTokens.subtitleFont,
        style: style,
      ),
    );
  }

  /// Whether the bar at [context] is in a bottom sheet.
  static bool inSheet(BuildContext context) {
    if (RawRoutePresentation.of(context) != RawRoutePresentation.sheet) {
      return false;
    }
    final route = ModalRoute.of(context);
    return !(route is PageRoute && route.fullscreenDialog);
  }

  /// The space for the status bar above the bar at [context].
  static double topInsetOf(BuildContext context) =>
      inSheet(context) ? 0 : MediaQuery.paddingOf(context).top;

  @override
  Widget build(BuildContext context) {
    final scroll =
        this.scroll ??
        ExpressiveAppBarScrollScope.maybeOf(context) ??
        ExpressiveAppBarScroll.rest;
    final theme = context.expressiveTheme;
    final resolved = theme.appBarTheme.layeredUnder(style);
    final states = <WidgetState>{
      if (scroll.heightOffset < 0 ||
          scroll.overlappedFraction(collapsedHeightOf(context)) >
              _overlapThreshold)
        WidgetState.scrolledUnder,
    };
    return ExpressiveTheme(
      data: theme.copyWith(appBarTheme: resolved),
      child: ExpressiveStyleScope(
        style: resolved,
        states: states,
        inset: EdgeInsets.zero,
        child: Builder(
          builder: (context) {
            final nav = leading ?? autoLeading(context);
            final search = this.search;
            if (search != null) {
              return _SearchAppBar(
                search: search,
                leading: nav,
                actions: _ActionsRow(actions: actions, overflow: overflow),
                scroll: scroll,
              );
            }
            if (!isFlexible) {
              return _SmallBar(bar: this, leading: nav, scroll: scroll);
            }
            return _FlexibleBar(bar: this, leading: nav, scroll: scroll);
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(
        DiagnosticsProperty<Widget>('subtitle', subtitle, defaultValue: null),
      )
      ..add(
        IterableProperty<ExpressiveMenuEntry>(
          'overflow',
          overflow,
          defaultValue: const <ExpressiveMenuEntry>[],
        ),
      )
      ..add(EnumProperty<ExpressiveAppBarSize>('size', size))
      ..add(FlagProperty('centered', value: centered, ifTrue: 'centered'))
      ..add(FlagProperty('collapsing', value: collapsing, ifTrue: 'collapsing'))
      ..add(
        DiagnosticsProperty<ExpressiveAppBarScroll?>(
          'scroll',
          scroll,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveSearchBar?>(
          'search',
          search,
          defaultValue: null,
        ),
      );
  }
}

/// The height of the title and the subtitle.
double _titleBlockHeight(
  BuildContext context,
  Widget? title,
  Widget? subtitle,
  ExpressiveTypeKey titleFont,
  ExpressiveTypeKey subtitleFont, {
  ExpressiveComponentThemeData? style,
}) {
  final type = context.expressiveTheme.type;
  final scaler = MediaQuery.textScalerOf(context);
  final direction = Directionality.maybeOf(context) ?? TextDirection.ltr;
  // A Text title is measured by its words; any other widget by a line of
  // the title's style.
  double line(Widget? slot, ExpressiveTypeKey font) {
    if (slot == null) return 0;
    final painter = TextPainter(
      text: TextSpan(
        text: expressiveChildText(slot) ?? ' ',
        style: type
            .of(font)
            .merge(
              context.expressiveTheme.appBarTheme
                  .layeredUnder(style)
                  .textStyle
                  ?.resolve(const <WidgetState>{}),
            ),
      ),
      textDirection: direction,
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    final height = painter.height;
    painter.dispose();
    return height;
  }

  return line(title, titleFont) + line(subtitle, subtitleFont);
}

/// The first two buttons, and one for the menu with the others.
class _ActionsRow extends StatelessWidget {
  const _ActionsRow({required this.actions, required this.overflow});

  final List<Widget> actions;
  final List<ExpressiveMenuEntry> overflow;

  @override
  Widget build(BuildContext context) {
    final folds = actions.length > 2;
    assert(
      !folds || actions.skip(2).every((a) => a is ExpressiveAppBarAction),
      'a top bar shows two actions; the rest fold into its overflow menu, so '
      'they must be ExpressiveAppBarActions (or pass them as overflow entries)',
    );
    final shown = folds ? actions.take(2) : actions;
    final entries = <ExpressiveMenuEntry>[
      if (folds)
        for (final action in actions.skip(2).cast<ExpressiveAppBarAction>())
          ExpressiveMenuItem(
            Text(action.label),
            icon: action.icon,
            style: action.style,
            onPressed: action.onPressed,
          ),
      ...overflow,
    ];
    final label = RawWidgetsLocalizations.of(context).showMenuTooltip;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ...shown,
        if (entries.isNotEmpty)
          ExpressiveMenu(
            entries: entries,
            label: label,
            builder: (context, menu) => ExpressiveIconButton(
              const ExpressiveGlyph(RawGlyph.more),
              onPressed: menu.toggle,
              semanticLabel: label,
            ),
          ),
      ],
    );
  }
}

/// The background of the bar.
Color _barContainer(ExpressiveThemeData t, {required bool scrolled}) =>
    ExpressiveComponentThemeData.resolve(
      t.appBarTheme.backgroundColor,
      <WidgetState>{if (scrolled) WidgetState.scrolledUnder},
      t.colors.role(
        scrolled
            ? ExpressiveAppBarTokens.onScrollContainerColor
            : ExpressiveAppBarTokens.containerColor,
      ),
    );

/// The colour of the title, the subtitle or an icon.
Color _barContent(BuildContext context, ExpressiveColorRole role) =>
    ExpressiveComponentThemeData.resolve(
      context.expressiveTheme.appBarTheme.foregroundColor,
      ExpressiveStyleScope.maybeOf(context)?.states ?? const <WidgetState>{},
      context.expressiveTheme.colors.role(role),
    );

/// The place of the back button.
Widget? _navSlot(BuildContext context, Widget? leading) {
  if (leading == null) return null;
  final t = context.expressiveTheme;
  return Padding(
    padding: const EdgeInsetsDirectional.only(
      start: ExpressiveAppBarBehavior.horizontalPadding,
    ),
    child: IconTheme.merge(
      data: IconThemeData(
        color: _barContent(context, ExpressiveAppBarTokens.leadingIconColor),
        size:
            t.appBarTheme.iconSize?.resolve(
              ExpressiveStyleScope.maybeOf(context)?.states ??
                  const <WidgetState>{},
            ) ??
            ExpressiveAppBarTokens.iconSize,
      ),
      child: leading,
    ),
  );
}

/// The place of the buttons at the end.
Widget _actionsSlot(BuildContext context, Widget actions) {
  final t = context.expressiveTheme;
  return Padding(
    padding: const EdgeInsetsDirectional.only(
      end: ExpressiveAppBarBehavior.horizontalPadding,
    ),
    child: IconTheme.merge(
      data: IconThemeData(
        color: _barContent(context, ExpressiveAppBarTokens.trailingIconColor),
        size:
            t.appBarTheme.iconSize?.resolve(
              ExpressiveStyleScope.maybeOf(context)?.states ??
                  const <WidgetState>{},
            ) ??
            ExpressiveAppBarTokens.iconSize,
      ),
      child: actions,
    ),
  );
}

/// The bar with its background.
Widget _container(BuildContext context, Color color, Widget child) {
  final theme = context.expressiveTheme;
  final resolved = theme.appBarTheme;
  return Semantics(
    container: true,
    explicitChildNodes: true,
    child: ExpressiveSurface(
      color: color,
      shape: theme.shapes.none,
      states:
          ExpressiveStyleScope.maybeOf(context)?.states ??
          const <WidgetState>{},
      style: ExpressiveComponentThemeData(
        shape: resolved.shape,
        side: resolved.side,
        outline: resolved.outline,
        overlayColor: resolved.overlayColor,
        corners: resolved.corners,
        padding: resolved.padding,
        minimumSize: resolved.minimumSize,
        textStyle: resolved.textStyle,
        iconSize: resolved.iconSize,
        elevation: resolved.elevation,
        shadows: resolved.shadows,
      ),
      child: child,
    ),
  );
}

/// The title and the subtitle of one row.
({Widget? title, Widget? subtitle}) _titles(
  BuildContext context, {
  required Widget? title,
  required Widget? subtitle,
  required ExpressiveTypeKey titleFont,
  required ExpressiveTypeKey subtitleFont,
  required bool centered,
  double alpha = 1,
  bool hideSemantics = false,
}) {
  final t = context.expressiveTheme;
  final align = centered ? TextAlign.center : TextAlign.start;
  Widget line(Widget text, ExpressiveTypeKey font, Color color, bool header) {
    Widget result = Opacity(
      opacity: alpha.clamp(0.0, 1.0),
      child: expressiveTextChild(
        text,
        style: t.type
            .of(font)
            .merge(
              t.appBarTheme.textStyle?.resolve(
                ExpressiveStyleScope.maybeOf(context)?.states ??
                    const <WidgetState>{},
              ),
            )
            .copyWith(color: color),
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
        textAlign: align,
      ),
    );
    result = hideSemantics
        ? ExcludeSemantics(child: result)
        : Semantics(header: header, child: result);
    return result;
  }

  return (
    title: title == null
        ? null
        : line(
            title,
            titleFont,
            _barContent(context, ExpressiveAppBarTokens.titleColor),
            true,
          ),
    subtitle: subtitle == null
        ? null
        : line(
            subtitle,
            subtitleFont,
            _barContent(context, ExpressiveAppBarTokens.subtitleColor),
            false,
          ),
  );
}

/// A bar with one row.
class _SmallBar extends StatelessWidget {
  const _SmallBar({
    required this.bar,
    required this.leading,
    required this.scroll,
  });

  final ExpressiveAppBar bar;
  final Widget? leading;
  final ExpressiveAppBarScroll scroll;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final sheet = ExpressiveAppBar.inSheet(context);
    final padding = MediaQuery.paddingOf(context);
    final filled =
        scroll.overlappedFraction(bar.collapsedHeightOf(context)) >
        _overlapThreshold;
    final rest = _barContainer(t, scrolled: false);
    final target = filled
        ? _barContainer(t, scrolled: true)
        : sheet || scroll.overlay
        ? rest.withValues(alpha: 0)
        : rest;
    final titles = _titles(
      context,
      title: bar.title,
      subtitle: bar.subtitle,
      titleFont: ExpressiveAppBarSmallTokens.titleFont,
      subtitleFont: ExpressiveAppBarSmallTokens.subtitleFont,
      centered: bar.centered,
    );
    return ExpressiveSpringColor(
      value: target,
      motion: ExpressiveAppBarBehavior.containerColorMotion,
      builder: (context, color, child) => _container(context, color, child!),
      child: Padding(
        padding: EdgeInsets.only(
          top: sheet ? 0 : padding.top,
          left: padding.left,
          right: padding.right,
        ),
        child: ClipRect(
          child: _TopAppBarLayout(
            height: bar._rowHeightOf(context),
            heightOffset: 0,
            bottomAligned: false,
            centered: bar.centered,
            titleBottomPadding: 0,
            navigationIcon: _navSlot(context, leading),
            title: titles.title,
            subtitle: titles.subtitle,
            actions: _actionsSlot(
              context,
              _ActionsRow(actions: bar.actions, overflow: bar.overflow),
            ),
          ),
        ),
      ),
    );
  }
}

/// A bar with the title in a second row, which gets smaller.
class _FlexibleBar extends StatelessWidget {
  const _FlexibleBar({
    required this.bar,
    required this.leading,
    required this.scroll,
  });

  final ExpressiveAppBar bar;
  final Widget? leading;
  final ExpressiveAppBarScroll scroll;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final sheet = ExpressiveAppBar.inSheet(context);
    final padding = MediaQuery.paddingOf(context);
    final medium = bar.size == ExpressiveAppBarSize.medium;
    final range = bar.collapseRangeOf(context);
    final heightOffset = math.max(scroll.heightOffset, -range);
    final fraction = range == 0 ? 0.0 : (heightOffset / -range).clamp(0.0, 1.0);
    final rest = _barContainer(t, scrolled: false);
    final scrolled = _barContainer(t, scrolled: true);
    // Over a full-bleed body the bar is clear at rest and fills, on the
    // colour spring, once content passes under its small row.
    final overlaid =
        scroll.overlay &&
        scroll.overlappedFraction(bar.collapsedHeightOf(context)) >
            _overlapThreshold;
    final color = overlaid
        ? scrolled
        : Color.lerp(
            sheet || scroll.overlay ? rest.withValues(alpha: 0) : rest,
            scrolled,
            _fastOutLinearIn.transform(fraction),
          )!;
    final hideTopSemantics = fraction < 0.5;
    final small = _titles(
      context,
      title: bar.title,
      subtitle: bar.subtitle,
      titleFont: ExpressiveAppBarSmallTokens.titleFont,
      subtitleFont: ExpressiveAppBarSmallTokens.subtitleFont,
      centered: bar.centered,
      alpha: _topTitleAlphaEasing.transform(fraction),
      hideSemantics: hideTopSemantics,
    );
    final large = _titles(
      context,
      title: bar.title,
      subtitle: bar.subtitle,
      titleFont: medium
          ? ExpressiveAppBarMediumFlexibleTokens.titleFont
          : ExpressiveAppBarLargeFlexibleTokens.titleFont,
      subtitleFont: medium
          ? ExpressiveAppBarMediumFlexibleTokens.subtitleFont
          : ExpressiveAppBarLargeFlexibleTokens.subtitleFont,
      centered: bar.centered,
      alpha: 1 - fraction,
      hideSemantics: !hideTopSemantics,
    );
    final Widget body = Padding(
      padding: EdgeInsets.only(left: padding.left, right: padding.right),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: EdgeInsets.only(top: sheet ? 0 : padding.top),
            child: ClipRect(
              child: _TopAppBarLayout(
                height: bar._rowHeightOf(context),
                heightOffset: 0,
                bottomAligned: false,
                centered: bar.centered,
                titleBottomPadding: 0,
                navigationIcon: _navSlot(context, leading),
                title: small.title,
                subtitle: small.subtitle,
                actions: _actionsSlot(
                  context,
                  _ActionsRow(actions: bar.actions, overflow: bar.overflow),
                ),
              ),
            ),
          ),
          ClipRect(
            child: _TopAppBarLayout(
              height: range,
              heightOffset: heightOffset,
              bottomAligned: true,
              centered: bar.centered,
              titleBottomPadding: medium
                  ? ExpressiveAppBarBehavior.mediumTitleBottomPadding
                  : ExpressiveAppBarBehavior.largeTitleBottomPadding,
              title: large.title,
              subtitle: large.subtitle,
            ),
          ),
        ],
      ),
    );
    if (!scroll.overlay) return _container(context, color, body);
    return ExpressiveSpringColor(
      value: color,
      motion: ExpressiveAppBarBehavior.containerColorMotion,
      builder: (context, color, child) => _container(context, color, child!),
      child: body,
    );
  }
}

// ---------------------------------------------------------------------------
// TopAppBarLayout.

enum _BarSlot { navigationIcon, title, subtitle, actions }

/// Places the title between the buttons.
class _TopAppBarLayout
    extends SlottedMultiChildRenderObjectWidget<_BarSlot, RenderBox> {
  const _TopAppBarLayout({
    required this.height,
    required this.heightOffset,
    required this.bottomAligned,
    required this.centered,
    required this.titleBottomPadding,
    this.navigationIcon,
    this.title,
    this.subtitle,
    this.actions,
  });

  final double height;
  final double heightOffset;
  final bool bottomAligned;
  final bool centered;
  final double titleBottomPadding;
  final Widget? navigationIcon;
  final Widget? title;
  final Widget? subtitle;
  final Widget? actions;

  @override
  Iterable<_BarSlot> get slots => _BarSlot.values;

  @override
  Widget? childForSlot(_BarSlot slot) => switch (slot) {
    _BarSlot.navigationIcon => navigationIcon,
    _BarSlot.title => title,
    _BarSlot.subtitle => subtitle,
    _BarSlot.actions => actions,
  };

  @override
  _RenderTopAppBarLayout createRenderObject(BuildContext context) =>
      _RenderTopAppBarLayout(
        height: height,
        heightOffset: heightOffset,
        bottomAligned: bottomAligned,
        centered: centered,
        titleBottomPadding: titleBottomPadding,
        textDirection: Directionality.of(context),
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderTopAppBarLayout renderObject,
  ) {
    renderObject
      ..height = height
      ..heightOffset = heightOffset
      ..bottomAligned = bottomAligned
      ..centered = centered
      ..titleBottomPadding = titleBottomPadding
      ..textDirection = Directionality.of(context);
  }
}

class _RenderTopAppBarLayout extends RenderBox
    with SlottedContainerRenderObjectMixin<_BarSlot, RenderBox> {
  _RenderTopAppBarLayout({
    required this._height,
    required this._heightOffset,
    required this._bottomAligned,
    required this._centered,
    required this._titleBottomPadding,
    required this._textDirection,
  });

  double _height;
  set height(double value) {
    if (value == _height) return;
    _height = value;
    markNeedsLayout();
  }

  double _heightOffset;
  set heightOffset(double value) {
    if (value == _heightOffset) return;
    _heightOffset = value;
    markNeedsLayout();
  }

  bool _bottomAligned;
  set bottomAligned(bool value) {
    if (value == _bottomAligned) return;
    _bottomAligned = value;
    markNeedsLayout();
  }

  bool _centered;
  set centered(bool value) {
    if (value == _centered) return;
    _centered = value;
    markNeedsLayout();
  }

  double _titleBottomPadding;
  set titleBottomPadding(double value) {
    if (value == _titleBottomPadding) return;
    _titleBottomPadding = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  RenderBox? get _nav => childForSlot(_BarSlot.navigationIcon);
  RenderBox? get _title => childForSlot(_BarSlot.title);
  RenderBox? get _subtitle => childForSlot(_BarSlot.subtitle);
  RenderBox? get _actions => childForSlot(_BarSlot.actions);

  /// The widgets in the order in which they are painted.
  List<RenderBox> get _ordered => <RenderBox>[
    ?_nav,
    ?_title,
    ?_subtitle,
    ?_actions,
  ];

  static const double _pad = ExpressiveAppBarBehavior.horizontalPadding;

  /// The space before a title without a back button.
  static const double _titleInset = ExpressiveAppBarBehavior.titleStart - _pad;

  /// The height of the row, and what is left of it.
  (double, double) _heights(double block) {
    final maxLayout = math.max(_height, block);
    return (maxLayout, math.max(0.0, maxLayout + _heightOffset));
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final loose = BoxConstraints(maxWidth: constraints.maxWidth);
    final block =
        (_title?.getDryLayout(loose).height ?? 0) +
        (_subtitle?.getDryLayout(loose).height ?? 0);
    return constraints.constrain(
      Size(constraints.maxWidth, _heights(block).$2),
    );
  }

  @override
  double computeMinIntrinsicHeight(double width) => math.max(0.0, _height);

  @override
  double computeMaxIntrinsicHeight(double width) => math.max(0.0, _height);

  @override
  void performLayout() {
    final maxWidth = constraints.maxWidth;
    final loose = BoxConstraints(maxWidth: maxWidth);
    final nav = _nav;
    final actions = _actions;
    nav?.layout(loose, parentUsesSize: true);
    actions?.layout(loose, parentUsesSize: true);
    final navWidth = nav?.size.width ?? 0.0;
    final actionsWidth = actions?.size.width ?? 0.0;
    final titleStartSpace = math.max(_titleInset, navWidth);
    final maxTitleWidth = math.max(
      0.0,
      maxWidth - titleStartSpace - actionsWidth,
    );
    // The title box carries 4dp either side of its lines.
    final lines = BoxConstraints(
      maxWidth: math.max(0.0, maxTitleWidth - 2 * _pad),
    );
    final title = _title;
    final subtitle = _subtitle;
    title?.layout(lines, parentUsesSize: true);
    subtitle?.layout(lines, parentUsesSize: true);
    final titleHeight = title?.size.height ?? 0.0;
    final subtitleHeight = subtitle?.size.height ?? 0.0;
    final boxWidth =
        math.max(title?.size.width ?? 0.0, subtitle?.size.width ?? 0.0) +
        2 * _pad;
    final boxHeight = titleHeight + subtitleHeight;
    // The block's last baseline (Compose's `LastBaseline`).
    var baseline = 0.0;
    if (subtitle != null) {
      baseline =
          titleHeight +
          (subtitle.getDistanceToBaseline(TextBaseline.alphabetic) ??
              subtitleHeight);
    } else if (title != null) {
      baseline =
          title.getDistanceToBaseline(TextBaseline.alphabetic) ?? titleHeight;
    }

    final (maxLayoutHeight, layoutHeight) = _heights(boxHeight);
    size = constraints.constrain(Size(maxWidth, layoutHeight));
    final contentHeight = layoutHeight;

    double placeX(double x, double width) =>
        _textDirection == TextDirection.rtl ? maxWidth - x - width : x;
    void place(RenderBox child, double x, double y) =>
        (child.parentData! as BoxParentData).offset = Offset(
          placeX(x, child.size.width),
          y,
        );

    if (nav != null) place(nav, 0, (contentHeight - nav.size.height) / 2);

    // Align on the whole width, then push clear of the start and the end.
    final end = actionsWidth;
    var titleX = _centered ? (maxWidth - boxWidth) / 2 : 0.0;
    if (titleX < titleStartSpace) {
      titleX += titleStartSpace - titleX;
    } else if (titleX + boxWidth > maxWidth - end) {
      titleX += (maxWidth - end) - (titleX + boxWidth);
    }
    final double titleY;
    if (!_bottomAligned) {
      titleY = (contentHeight - boxHeight) / 2;
    } else if (_titleBottomPadding == 0) {
      titleY = contentHeight - boxHeight;
    } else {
      final paddingFromBottom = _titleBottomPadding - (boxHeight - baseline);
      final heightWithPadding = paddingFromBottom + boxHeight;
      final adjusted = heightWithPadding > maxLayoutHeight
          ? paddingFromBottom - (heightWithPadding - maxLayoutHeight)
          : paddingFromBottom;
      titleY = contentHeight - boxHeight - math.max(0.0, adjusted);
    }
    double lineX(RenderBox line) {
      final inner = boxWidth - 2 * _pad;
      final within = _centered ? (inner - line.size.width) / 2 : 0.0;
      return titleX + _pad + within;
    }

    if (title != null) place(title, lineX(title), titleY);
    if (subtitle != null) {
      place(subtitle, lineX(subtitle), titleY + titleHeight);
    }
    if (actions != null) {
      place(
        actions,
        maxWidth - actionsWidth,
        (contentHeight - actions.size.height) / 2,
      );
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in _ordered) {
      context.paintChild(
        child,
        offset + (child.parentData! as BoxParentData).offset,
      );
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in _ordered.reversed) {
      final hit = result.addWithPaintOffset(
        offset: (child.parentData! as BoxParentData).offset,
        position: position,
        hitTest: (result, transformed) =>
            child.hitTest(result, position: transformed),
      );
      if (hit) return true;
    }
    return false;
  }
}

// ---------------------------------------------------------------------------
// The search app bar.

/// A bar with a search bar.
class _SearchAppBar extends StatelessWidget {
  const _SearchAppBar({
    required this.search,
    required this.leading,
    required this.actions,
    required this.scroll,
  });

  final ExpressiveSearchBar search;
  final Widget? leading;
  final Widget actions;
  final ExpressiveAppBarScroll scroll;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final sheet = ExpressiveAppBar.inSheet(context);
    final padding = MediaQuery.paddingOf(context);
    final height =
        search.heightOf(context) +
        2 * ExpressiveSearchBarBehavior.appBarVerticalPadding;
    final filled = scroll.overlappedFraction(height) > _overlapThreshold;
    final rest = _barContainer(t, scrolled: false);
    final target = filled
        ? _barContainer(t, scrolled: true)
        : sheet || scroll.overlay
        ? rest.withValues(alpha: 0)
        : rest;
    final nav = leading;
    return ExpressiveSpringColor(
      value: target,
      motion: ExpressiveAppBarBehavior.containerColorMotion,
      builder: (context, color, child) => _container(context, color, child!),
      child: Padding(
        padding: EdgeInsets.only(
          top: sheet ? 0 : padding.top,
          left: padding.left,
          right: padding.right,
        ),
        child: SizedBox(
          height: height,
          child: Row(
            children: <Widget>[
              if (nav != null)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: ExpressiveSearchBarBehavior.appBarHorizontalPadding,
                  ),
                  child: IconTheme.merge(
                    data: IconThemeData(
                      color: _barContent(
                        context,
                        ExpressiveAppBarTokens.leadingIconColor,
                      ),
                      size:
                          t.appBarTheme.iconSize?.resolve(
                            ExpressiveStyleScope.maybeOf(context)?.states ??
                                const <WidgetState>{},
                          ) ??
                          ExpressiveAppBarTokens.iconSize,
                    ),
                    child: nav,
                  ),
                ),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: ExpressiveSearchBarBehavior.asTopBarPadding,
                      vertical:
                          ExpressiveSearchBarBehavior.appBarVerticalPadding,
                    ),
                    child: _InAppBar(scrolled: filled, child: search),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  end: ExpressiveSearchBarBehavior.appBarHorizontalPadding,
                ),
                child: IconTheme.merge(
                  data: IconThemeData(
                    color: _barContent(
                      context,
                      ExpressiveAppBarTokens.trailingIconColor,
                    ),
                    size:
                        t.appBarTheme.iconSize?.resolve(
                          ExpressiveStyleScope.maybeOf(context)?.states ??
                              const <WidgetState>{},
                        ) ??
                        ExpressiveAppBarTokens.iconSize,
                  ),
                  child: actions,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tells a search bar that it is in an app bar.
class _InAppBar extends InheritedWidget {
  const _InAppBar({required this.scrolled, required super.child});

  final bool scrolled;

  static _InAppBar? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InAppBar>();

  @override
  bool updateShouldNotify(_InAppBar oldWidget) =>
      scrolled != oldWidget.scrolled;
}

// ---------------------------------------------------------------------------
// Search.

/// Builds the results for the text in the search bar.
typedef ExpressiveSearchResultsBuilder = Widget Function(
  BuildContext context,
  String query,
);

/// A search bar that opens a search page over the whole screen when it is
/// pressed.
///
/// [results] builds what the page shows for the text. For a field that stays in
/// its place use an [ExpressiveSearchField].
///
/// ```dart
/// ExpressiveSearchBar(hintText: 'Search recipes', avatar: const ExpressiveAvatar(name: 'Ana Ruiz'), filters: [ExpressiveChip(const Text('Vegetarian'), selected: veg, onPressed: toggleVeg)], results: (context, query) => recipeResults(query))
/// ```
class ExpressiveSearchBar extends StatefulWidget {
  /// A search bar whose page shows [results].
  const ExpressiveSearchBar({
    this.style,
    this.controller,
    this.hintText,
    this.leading,
    this.trailing = const <Widget>[],
    this.avatar,
    this.onAvatarTap,
    this.avatarLabel,
    this.filters = const <Widget>[],
    this.results,
    this.contained = false,
    this.onChanged,
    this.onSubmitted,
    this.onOpen,
    this.onClose,
    super.key,
  });

  /// Its style, over [ExpressiveThemeData.searchTheme].
  ///
  /// Also uses `mouseCursor` and `tapTargetSize`.
  final ExpressiveComponentThemeData? style;

  /// Its height at [context].
  double heightOf(BuildContext context) {
    final theme = context.expressiveTheme;
    final resolved = theme.searchTheme.layeredUnder(style);
    const states = <WidgetState>{};
    final shape =
        resolved.outlineIn(theme, states) ??
        (expressiveStyleSide(resolved.side, states) != null ||
                expressiveStyleOutline(resolved.outline, states) != null
            ? theme.shapes.of(ExpressiveSearchBarTokens.containerShape)
            : null);
    final side =
        expressiveStyleSide(resolved.side, states) ??
        BorderSide.none.copyWith(
          color: expressiveStyleOutline(resolved.outline, states),
        );
    final inset =
        shape
            ?.copyWith(side: side)
            .dimensions
            .resolve(Directionality.of(context)) ??
        EdgeInsets.zero;
    final padding =
        resolved.padding
            ?.resolve(states)
            ?.resolve(Directionality.of(context)) ??
        EdgeInsets.zero;
    return math.max(
      resolved.minimumSize?.resolve(states)?.height ?? 0,
      _searchRowHeight(context, resolved, states) +
          inset.vertical +
          padding.vertical,
    );
  }

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// Shown while it is empty; "Search" when null.
  final String? hintText;

  /// An icon at the start; a magnifying glass when null.
  final Widget? leading;

  /// Icon buttons at the end.
  final List<Widget> trailing;

  /// A round picture of the user at the end.
  final Widget? avatar;

  /// Called when [avatar] is pressed.
  final VoidCallback? onAvatarTap;

  /// The name of [avatar] for a screen reader.
  final String? avatarLabel;

  /// Chips below the field on the search page.
  final List<Widget> filters;

  /// Builds the results for the text.
  final ExpressiveSearchResultsBuilder? results;

  /// Whether the field on the search page keeps its round shape. If not, it is
  /// as wide as the page, with a line below it.
  final bool contained;

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user presses Enter, or the button for search
  /// on an on-screen keyboard.
  final ValueChanged<String>? onSubmitted;

  /// Called when the search page opens.
  final VoidCallback? onOpen;

  /// Called when the search page has closed.
  final VoidCallback? onClose;

  @override
  State<ExpressiveSearchBar> createState() => ExpressiveSearchBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextEditingController?>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onAvatarTap', onAvatarTap))
      ..add(StringProperty('avatarLabel', avatarLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<ExpressiveSearchResultsBuilder?>.has(
          'results',
          results,
        ),
      )
      ..add(FlagProperty('contained', value: contained, ifTrue: 'contained'))
      ..add(
        ObjectFlagProperty<ValueChanged<String>?>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>?>.has(
          'onSubmitted',
          onSubmitted,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback?>.has('onOpen', onOpen))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onClose', onClose));
  }
}

/// Opens and closes the search page of an [ExpressiveSearchBar], through a
/// `GlobalKey`.
class ExpressiveSearchBarState extends State<ExpressiveSearchBar> {
  TextEditingController? _owned;
  TextEditingController get _query =>
      widget.controller ?? (_owned ??= TextEditingController());

  _SearchViewRoute? _route;

  /// The search bar as it is now.
  late final ValueNotifier<ExpressiveSearchBar> _current =
      ValueNotifier<ExpressiveSearchBar>(widget);

  /// Whether the search page is open.
  bool get isOpen => _route != null;

  @override
  void didUpdateWidget(ExpressiveSearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The view, open or still collapsing after its pop, is another route,
    // not below this bar: telling it while a frame builds would mark it
    // dirty out of order, so then it hears after the frame. [open] hands
    // it the bar as it is when it opens.
    final scheduler = SchedulerBinding.instance;
    if (scheduler.schedulerPhase != SchedulerPhase.persistentCallbacks) {
      _current.value = widget;
      return;
    }
    scheduler.addPostFrameCallback((_) {
      if (mounted) _current.value = widget;
    });
  }

  @override
  void dispose() {
    _current.dispose();
    _owned?.dispose();
    super.dispose();
  }

  /// Opens the search page, and returns when it has closed.
  Future<void> open() async {
    if (_route != null) return;
    _current.value = widget;
    final box = context.findRenderObject() as RenderBox?;
    final rect = box == null || !box.hasSize
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    final navigator = Navigator.of(context, rootNavigator: true);
    final route = _SearchViewRoute(
      bar: _current,
      query: _query,
      collapsed: rect,
      capturedThemes: InheritedTheme.capture(
        from: context,
        to: navigator.context,
      ),
      expand: ExpressiveMotion.of(context)
          .spring(ExpressiveSearchBarBehavior.expandMotion),
      collapse: ExpressiveMotion.of(context)
          .spring(ExpressiveSearchBarBehavior.collapseMotion),
      platform: RawPlatformScope.of(context),
    );
    setState(() => _route = route);
    widget.onOpen?.call();
    await navigator.push(route);
    if (!mounted) return;
    setState(() => _route = null);
    widget.onClose?.call();
  }

  /// Closes the search page.
  void close() {
    final route = _route;
    if (route == null || !route.isActive) return;
    if (route.isCurrent) {
      route.navigator?.pop();
    } else {
      route.navigator?.removeRoute(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final inAppBar = _InAppBar.maybeOf(context);
    final color = inAppBar?.scrolled ?? false
        ? t.colors.surfaceContainerHighest
        : t.colors.role(ExpressiveSearchBarTokens.containerColor);
    return LayoutBuilder(
      builder: (context, constraints) {
        // In a search app bar, `sizeIn(360.dp, 720.dp)` in the space given;
        // standing alone, the width given up to 720dp.
        final available = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : ExpressiveSearchBarBehavior.minWidth;
        final width = inAppBar != null
            ? math.min(available, ExpressiveSearchBarBehavior.minWidth)
            : math.min(available, ExpressiveSearchBarBehavior.maxWidth);
        return Opacity(
          // The view draws the field while it is open (Compose hides the
          // collapsed bar under a full-screen view).
          opacity: _route != null ? 0 : 1,
          child: SizedBox(
            width: width,
            child: ListenableBuilder(
              listenable: _query,
              builder: (context, _) => _CollapsedSearchBar(
                bar: widget,
                query: _query.text,
                color: color,
                onTap: open,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The search bar while its page is closed.
class _CollapsedSearchBar extends StatelessWidget {
  const _CollapsedSearchBar({
    required this.bar,
    required this.query,
    required this.color,
    required this.onTap,
  });

  final ExpressiveSearchBar bar;
  final String query;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final hasQuery = query.isNotEmpty;
    return ExpressivePressable(
      style: bar.style,
      componentStyle: t.searchTheme,
      shapes: ExpressivePressShapes.all(
        t.shapes.of(ExpressiveSearchBarTokens.containerShape),
      ),
      motion: ExpressiveMotionKey.fastSpatial,
      color: color,
      contentColor: t.colors.role(ExpressiveSearchBarTokens.inputTextColor),
      // `SearchBarDefaults.TonalElevation` and `ShadowElevation` are Level0
      // (the token's level3 is the pre-Expressive bar's).
      onPressed: onTap,
      semanticLabel: hasQuery
          ? query
          : bar.hintText ?? ExpressiveLocalizations.of(context).search,
      child: ExpressiveStyledContent(
        center: false,
        child: Builder(
          builder: (context) {
            final scope = ExpressiveStyleScope.maybeOf(context)!;
            final styled = scope.style;
            final states = scope.states;
            return _SearchFieldRow(
              hideDecorativeLeadingWhenNarrow: bar.leading == null,
              leading:
                  bar.leading ??
                  ExpressiveGlyph(
                    RawGlyph.search,
                    color:
                        styled.foregroundColor?.resolve(states) ??
                        t.colors.role(
                          ExpressiveSearchBarTokens.leadingIconColor,
                        ),
                  ),
              // The bar's words on its pill's middle, by their capitals
              // (the editable field's are not: its hint and typed text share
              // the line the input lays out, so typing never moves them).
              text: expressiveCapLabel(
                Text(
                  hasQuery
                      ? query
                      : bar.hintText ??
                            ExpressiveLocalizations.of(context).search,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: t.type
                      .of(ExpressiveSearchBarTokens.inputTextFont)
                      .copyWith(
                        color: hasQuery
                            ? t.colors.role(
                                ExpressiveSearchBarTokens.inputTextColor,
                              )
                            : t.colors.role(
                                ExpressiveSearchBarTokens.supportingTextColor,
                              ),
                      )
                      .merge(styled.textStyle?.resolve(states))
                      .copyWith(color: styled.foregroundColor?.resolve(states)),
                ),
              ),
              trailing: <Widget>[
                ...bar.trailing,
                if (bar.avatar != null)
                  _SearchAvatar(
                    avatar: bar.avatar!,
                    onTap: bar.onAvatarTap,
                    label: bar.avatarLabel,
                  ),
              ],
              // The actions take their own taps: the bar's node ends
              // where its own tap does.
              trailingOutsideOutline: true,
            );
          },
        ),
      ),
    );
  }
}

/// The picture at the end of a search bar.
class _SearchAvatar extends StatelessWidget {
  const _SearchAvatar({required this.avatar, this.onTap, this.label});

  final Widget avatar;
  final VoidCallback? onTap;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    const shape = CircleBorder();
    final circle = SizedBox.square(
      dimension: ExpressiveSearchBarTokens.avatarSize,
      child: ClipPath(
        clipper: const ShapeBorderClipper(shape: shape),
        child: FittedBox(fit: BoxFit.cover, child: avatar),
      ),
    );
    final onTap = this.onTap;
    return SizedBox.square(
      dimension: ExpressiveHostBehavior.minimumInteractiveComponentSize,
      child: Center(
        child: onTap == null
            ? Semantics(label: label, image: true, child: circle)
            : ExpressivePressable(
                shapes: const ExpressivePressShapes.all(shape),
                motion: ExpressiveMotionKey.fastSpatial,
                color: t.colors
                    .role(ExpressiveSearchBarTokens.containerColor)
                    .withValues(alpha: 0),
                contentColor: t.colors.role(
                  ExpressiveSearchBarTokens.trailingIconColor,
                ),
                onPressed: onTap,
                semanticLabel: label,
                child: circle,
              ),
      ),
    );
  }
}

/// A search field with what is before and after its text.
class _SearchFieldRow extends StatelessWidget {
  const _SearchFieldRow({
    required this.text,
    this.leading,
    this.hideDecorativeLeadingWhenNarrow = false,
    this.trailing = const <Widget>[],
    this.trailingOutsideOutline = false,
  });

  final Widget? leading;
  final bool hideDecorativeLeadingWhenNarrow;
  final Widget text;
  final List<Widget> trailing;

  /// Whether [trailing] is a control of its own for a screen reader.
  final bool trailingOutsideOutline;

  /// The space around the icon.
  static const double _iconPadding =
      (ExpressiveHostBehavior.minimumInteractiveComponentSize -
          ExpressiveFilledTextFieldTokens.leadingIconSize) /
      2;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    const pad = ExpressiveTextFieldBehavior.padding;
    final scope = ExpressiveStyleScope.maybeOf(context);
    final style = scope?.style ?? t.searchTheme;
    final states = scope?.states ?? const <WidgetState>{};
    final trailingRow = Row(mainAxisSize: MainAxisSize.min, children: trailing);
    return LayoutBuilder(
      builder: (context, constraints) {
        final leading =
            hideDecorativeLeadingWhenNarrow &&
                trailing.isNotEmpty &&
                constraints.maxWidth < 160
            ? null
            : this.leading;
        return SizedBox(
          height: _searchRowHeight(context, style, states),
          child: Row(
            children: <Widget>[
              if (leading != null)
                Transform.translate(
                  offset: Offset(
                    rtl
                        ? -ExpressiveSearchBarBehavior.iconOffsetX
                        : ExpressiveSearchBarBehavior.iconOffsetX,
                    0,
                  ),
                  child: SizedBox.square(
                    dimension:
                        ExpressiveHostBehavior.minimumInteractiveComponentSize,
                    child: Center(
                      child: IconTheme.merge(
                        data: IconThemeData(
                          color:
                              style.iconColor?.resolve(states) ??
                              style.foregroundColor?.resolve(states) ??
                              t.colors.role(
                                ExpressiveSearchBarTokens.leadingIconColor,
                              ),
                          size:
                              style.iconSize?.resolve(states) ??
                              ExpressiveFilledTextFieldTokens.leadingIconSize,
                        ),
                        child: leading,
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: leading != null ? pad - _iconPadding : pad,
                    end: trailing.isNotEmpty ? pad - _iconPadding : pad,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: text,
                  ),
                ),
              ),
              if (trailing.isNotEmpty)
                Transform.translate(
                  offset: Offset(
                    rtl
                        ? ExpressiveSearchBarBehavior.iconOffsetX
                        : -ExpressiveSearchBarBehavior.iconOffsetX,
                    0,
                  ),
                  child: IconTheme.merge(
                    data: IconThemeData(
                      color:
                          style.iconColor?.resolve(states) ??
                          style.foregroundColor?.resolve(states) ??
                          t.colors.role(
                            ExpressiveSearchBarTokens.trailingIconColor,
                          ),
                      size:
                          style.iconSize?.resolve(states) ??
                          ExpressiveFilledTextFieldTokens.trailingIconSize,
                    ),
                    child: trailingOutsideOutline
                        ? ExpressiveOutsideOutline(child: trailingRow)
                        : trailingRow,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// A search field, with a button that clears it once it has text.
///
/// For one that opens a page of its own use an [ExpressiveSearchBar].
///
/// ```dart
/// ExpressiveSearchField(hintText: 'Search messages', onChanged: filter, onCancel: endSearch)
/// ```
class ExpressiveSearchField extends StatefulWidget {
  /// A search field.
  const ExpressiveSearchField({
    this.style,
    this.controller,
    this.focusNode,
    this.hintText,
    this.leading,
    this.trailing = const <Widget>[],
    this.clearable = true,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.onCancel,
    this.autofocus = false,
    super.key,
  }) : _bare = false,
       _inView = false;

  /// The field on the search page.
  const ExpressiveSearchField._view({
    required this.style,
    required this.controller,
    required this.focusNode,
    required this.hintText,
    required this.trailing,
    required this.onChanged,
    required this.onSubmitted,
    required this.onCancel,
    required this._bare,
  }) : leading = null,
       onEditingComplete = null,
       clearable = true,
       autofocus = true,
       _inView = true;

  /// Its style, over [ExpressiveThemeData.searchTheme].
  final ExpressiveComponentThemeData? style;

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Shown while it is empty; "Search" when null.
  final String? hintText;

  /// An icon at the start; a magnifying glass when null.
  final Widget? leading;

  /// Icon buttons at the end.
  final List<Widget> trailing;

  /// Whether it has a button that clears the text.
  final bool clearable;

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user presses Enter, or the button for search
  /// on an on-screen keyboard.
  final ValueChanged<String>? onSubmitted;

  /// Called before [onSubmitted]. When null, the field loses the focus.
  final VoidCallback? onEditingComplete;

  /// Called by a back button at the start, after the text is cleared. When
  /// null, it has no such button.
  final VoidCallback? onCancel;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  final bool _bare;

  // Whether it is the field on the search page.
  final bool _inView;

  @override
  State<ExpressiveSearchField> createState() => _ExpressiveSearchFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextEditingController?>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode?>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(
        DiagnosticsProperty<bool>('clearable', clearable, defaultValue: true),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>?>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>?>.has(
          'onSubmitted',
          onSubmitted,
        ),
      )
      ..add(
        ObjectFlagProperty<VoidCallback?>.has(
          'onEditingComplete',
          onEditingComplete,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback?>.has('onCancel', onCancel))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

class _ExpressiveSearchFieldState extends State<ExpressiveSearchField> {
  bool _hovered = false;
  TextEditingController? _ownedController;
  FocusNode? _ownedFocus;

  TextEditingController get _controller =>
      widget.controller ?? (_ownedController ??= TextEditingController());
  FocusNode get _focus => widget.focusNode ?? (_ownedFocus ??= FocusNode());

  @override
  void dispose() {
    _ownedController?.dispose();
    _ownedFocus?.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onChanged?.call('');
    _focus.requestFocus();
  }

  void _cancel() {
    if (_controller.text.isNotEmpty) {
      _controller.clear();
      widget.onChanged?.call('');
    }
    _focus.unfocus();
    widget.onCancel?.call();
  }

  @override
  Widget build(BuildContext context) {
    final field = ListenableBuilder(
      listenable: _focus,
      builder: (context, _) => _buildField(context),
    );
    // On the search page Escape closes the page with its results.
    return widget._inView ? field : RawEscapeClears(child: field);
  }

  Widget _buildField(BuildContext context) {
    final t = context.expressiveTheme;
    final states = <WidgetState>{
      if (_focus.hasFocus) WidgetState.focused,
      if (_hovered) WidgetState.hovered,
    };
    final resolved = t.searchTheme.layeredUnder(widget.style);
    final localizations = RawWidgetsLocalizations.of(context);
    final style = t.type
        .of(ExpressiveSearchBarTokens.inputTextFont)
        .copyWith(
          color: t.colors.role(ExpressiveSearchBarTokens.inputTextColor),
        )
        .merge(resolved.textStyle?.resolve(states))
        .copyWith(color: resolved.foregroundColor?.resolve(states));
    final Widget leading = widget.onCancel != null
        ? ExpressiveIconButton(
            const ExpressiveGlyph(RawGlyph.back),
            onPressed: _cancel,
            semanticLabel: ExpressiveLocalizations.of(context).cancelSearch,
          )
        : widget.leading ??
              ExpressiveGlyph(
                RawGlyph.search,
                color:
                    resolved.foregroundColor?.resolve(states) ??
                    t.colors.role(ExpressiveSearchBarTokens.leadingIconColor),
              );
    final field = ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final hasQuery = _controller.text.isNotEmpty;
        return _SearchFieldRow(
          hideDecorativeLeadingWhenNarrow:
              widget.onCancel == null && widget.leading == null,
          leading: leading,
          // The input's node is the field's whole height, as Compose's
          // decorated `BasicTextField` is: the line is centred in it, and a
          // tap anywhere in that height places the caret.
          // A node of its own wherever the field stands, as every control
          // is: a box round it that is a node (a card, a group an app
          // labels) keeps its words, and the field keeps its own name.
          text: Semantics(
            container: true,
            label: localizations.searchFieldLabel,
            hint: widget.hintText ?? ExpressiveLocalizations.of(context).search,
            child: ExpressiveLineReach(
              height: _searchRowHeight(context, resolved, states),
              // The words by their capitals on the field's middle: the
              // shift is the entry's, so the hint, the typed text and the
              // caret share it.
              child: expressiveCapLabel(
                Stack(
                  alignment: AlignmentDirectional.centerStart,
                  children: <Widget>[
                    if (!hasQuery)
                      ExcludeSemantics(
                        child: Text(
                          widget.hintText ??
                              ExpressiveLocalizations.of(context).search,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.ellipsis,
                          style: style.copyWith(
                            color:
                                resolved.foregroundColor?.resolve(states) ??
                                t.colors.role(
                                  ExpressiveSearchBarTokens.supportingTextColor,
                                ),
                          ),
                        ),
                      ),
                    RawTextField(
                      controller: _controller,
                      focusNode: _focus,
                      contextMenuBuilder: ExpressiveTextContextMenu.editable,
                      style: style,
                      cursorColor: t.colors.role(
                        ExpressiveFilledTextFieldTokens.caretColor,
                      ),
                      maxLines: 1,
                      textInputAction: TextInputAction.search,
                      autofocus: widget.autofocus,
                      onChanged: widget.onChanged,
                      onSubmitted: widget.onSubmitted,
                      onEditingComplete: widget.onEditingComplete,
                      selectionControls: ExpressiveTextSelectionControls.of(
                        RawPlatformScope.of(context),
                      ),
                      magnifierConfiguration:
                          ExpressiveTextMagnifier.configuration,
                      keyboardAppearance: ExpressiveTheme.of(context)
                          .brightness,
                    ),
                  ],
                ),
              ),
            ),
          ),
          trailing: <Widget>[
            if (widget.clearable && hasQuery)
              ExpressiveIconButton(
                const ExpressiveGlyph(RawGlyph.clear),
                onPressed: _clear,
                semanticLabel: ExpressiveLocalizations.of(context).clearSearch,
              ),
            ...widget.trailing,
          ],
        );
      },
    );
    // A tap anywhere on the field's row (its padding, the search glyph)
    // focuses it, as a tap anywhere on Compose's decorated `BasicTextField`
    // does; the input's own tap, placing the caret, and the icon buttons'
    // win the arena where they land.
    final row = GestureDetector(
      behavior: HitTestBehavior.translucent,
      excludeFromSemantics: true,
      onTap: _focus.requestFocus,
      child: field,
    );
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: ExpressiveStyleScope(
        style: resolved,
        states: states,
        inset: EdgeInsets.zero,
        child: ExpressiveSurface(
          style: widget.style,
          componentStyle: t.searchTheme,
          states: states,
          shape: widget._bare
              ? t.shapes.none
              : t.shapes.of(ExpressiveSearchBarTokens.containerShape),
          color: widget._bare
              ? expressiveTransparent
              : t.colors.role(ExpressiveSearchBarTokens.containerColor),
          child: row,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// The search view.

/// The route of the search page.
class _SearchViewRoute extends PopupRoute<void>
    with ExpressiveBackHandleRoute<void> {
  _SearchViewRoute({
    required this.bar,
    required this.query,
    required this.collapsed,
    required this.capturedThemes,
    required this.expand,
    required this.collapse,
    required this.platform,
  });

  final ValueListenable<ExpressiveSearchBar> bar;
  final TextEditingController query;

  /// Where the search bar was.
  final Rect? collapsed;
  final CapturedThemes capturedThemes;

  /// The spring with which it opens.
  final SpringDescription expand;

  /// The spring with which it closes.
  final SpringDescription collapse;
  final TargetPlatform platform;

  late final _SearchBackObserver _observer = _SearchBackObserver(this);

  /// The back gesture, or null.
  final ValueNotifier<_BackState?> back = ValueNotifier<_BackState?>(null);

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => false;

  @override
  String? get barrierLabel => null;

  @override
  Duration get transitionDuration => expressiveSettleTime(expand);

  @override
  Duration get reverseTransitionDuration => expressiveSettleTime(collapse);

  @override
  void install() {
    super.install();
    WidgetsBinding.instance.addObserver(_observer);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(_observer);
    back.dispose();
    super.dispose();
  }

  @override
  TickerFuture didPush() {
    final pushed = super.didPush();
    final controller = this.controller!;
    // With motion off (Reduce Motion) the route's own forward has already
    // opened it.
    if (controller.isCompleted) return pushed;
    return controller.animateWith(
      rawSpringSimulation(expand, from: controller.value, to: 1),
    );
  }

  @override
  bool didPop(void result) {
    // False when an overlay held open in the view took the pop
    // ([ExpressiveBackHandle]): the view stays open.
    if (!super.didPop(result)) return false;
    final controller = this.controller!;
    // With motion off the route's own reverse has closed it: a second run
    // would finalize the route twice.
    if (controller.isDismissed) return true;
    controller.animateBackWith(
      rawSpringSimulation(collapse, from: controller.value, to: 0),
    );
    return true;
  }

  bool _claim(PredictiveBackEvent event) {
    if (platform != TargetPlatform.android ||
        event.isButtonEvent ||
        !isCurrent ||
        // An overlay held open in the view takes the back: the gesture
        // falls through to the navigator, whose pop closes it.
        willHandlePopInternally) {
      return false;
    }
    back.value = _BackState(first: event, last: event);
    return true;
  }

  void _follow(PredictiveBackEvent event) {
    final state = back.value;
    if (state == null) return;
    back.value = _BackState(first: state.first, last: event);
  }

  void _end({required bool commit}) {
    if (back.value == null) return;
    if (commit) {
      // Collapse from where the gesture left the view: its frame holds
      // while the progress springs home.
      if (isCurrent) navigator?.pop();
    } else {
      back.value = null;
    }
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => capturedThemes.wrap(
    ValueListenableBuilder<ExpressiveSearchBar>(
      valueListenable: bar,
      builder: (context, bar, _) => _SearchView(
        bar: bar,
        query: query,
        collapsed: collapsed,
        progress: animation,
        back: back,
        onCollapse: () => Navigator.of(context).maybePop(),
      ),
    ),
  );
}

/// A back gesture.
@immutable
class _BackState {
  const _BackState({required this.first, required this.last});

  final PredictiveBackEvent first;
  final PredictiveBackEvent last;

  /// How far the gesture has gone.
  double get progress => ExpressivePage.predictiveBackEasing.transform(
    last.progress.clamp(0.0, 1.0),
  );

  /// How far the finger has moved up or down.
  double get deltaY =>
      (last.touchOffset?.dy ?? 0) - (first.touchOffset?.dy ?? 0);
}

/// Gives the back gesture of Android to the search page.
class _SearchBackObserver with WidgetsBindingObserver {
  _SearchBackObserver(this.route);

  final _SearchViewRoute route;

  @override
  bool handleStartBackGesture(PredictiveBackEvent backEvent) =>
      route._claim(backEvent);

  @override
  void handleUpdateBackGestureProgress(PredictiveBackEvent backEvent) =>
      route._follow(backEvent);

  @override
  void handleCancelBackGesture() => route._end(commit: false);

  @override
  void handleCommitBackGesture() => route._end(commit: true);
}

/// The search page, which grows out of the search bar.
class _SearchView extends StatefulWidget {
  const _SearchView({
    required this.bar,
    required this.query,
    required this.collapsed,
    required this.progress,
    required this.back,
    required this.onCollapse,
  });

  final ExpressiveSearchBar bar;
  final TextEditingController query;
  final Rect? collapsed;
  final Animation<double> progress;
  final ValueListenable<_BackState?> back;
  final VoidCallback onCollapse;

  @override
  State<_SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<_SearchView> {
  final FocusNode _focus = FocusNode();

  /// The last back gesture.
  _BackState? _lastBack;

  @override
  void initState() {
    super.initState();
    widget.progress.addStatusListener(_status);
  }

  void _status(AnimationStatus status) {
    // Let the keyboard go as the view collapses.
    if (status == AnimationStatus.reverse) _focus.unfocus();
  }

  @override
  void dispose() {
    widget.progress.removeStatusListener(_status);
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final bar = widget.bar;
    final contained = bar.contained;
    final surfaceColor = contained
        ? t.colors.surfaceContainerLow
        : t.colors.role(ExpressiveSearchBarTokens.containerColor);
    final field = ExpressiveSearchField._view(
      style: bar.style,
      controller: widget.query,
      focusNode: _focus,
      hintText: bar.hintText,
      trailing: bar.trailing,
      onChanged: bar.onChanged,
      onSubmitted: bar.onSubmitted,
      onCancel: widget.onCollapse,
      bare: !contained,
    );
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (!contained)
          SizedBox(
            height: 1,
            child: ColoredBox(
              color: t.colors.role(ExpressiveSearchViewTokens.dividerColor),
            ),
          ),
        if (bar.filters.isNotEmpty)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: ExpressiveChromeMetrics.margin,
            ),
            child: Row(
              spacing: ExpressiveChipBehavior.horizontalSpacing,
              children: bar.filters,
            ),
          ),
        Expanded(
          child: ListenableBuilder(
            listenable: widget.query,
            builder: (context, _) =>
                bar.results?.call(context, widget.query.text) ??
                const SizedBox.shrink(),
          ),
        ),
      ],
    );
    final topInset = MediaQuery.paddingOf(context).top;
    return Semantics(
      scopesRoute: true,
      explicitChildNodes: true,
      child: LayoutBuilder(
        builder: (context, constraints) => ListenableBuilder(
          listenable: Listenable.merge(<Listenable>[
            widget.progress,
            widget.back,
          ]),
          builder: (context, _) {
            final back = widget.back.value ?? _lastBack;
            if (widget.back.value != null) _lastBack = widget.back.value;
            final geometry = expressiveSearchViewGeometry(
              screen: constraints.biggest,
              collapsed: widget.collapsed,
              progress: widget.progress.value.clamp(0.0, 1.0),
              backProgress: back?.progress ?? 0,
              swipeFromLeft:
                  (back?.last.swipeEdge ?? SwipeEdge.left) == SwipeEdge.left,
              backDeltaY: back?.deltaY ?? 0,
              topInset: topInset,
              contained: contained,
            );
            // The content lays out at its expanded height and is clipped
            // to the growing frame, so nothing reflows as the view opens.
            final expanded = expressiveSearchViewGeometry(
              screen: constraints.biggest,
              collapsed: widget.collapsed,
              progress: 1,
              topInset: topInset,
              contained: contained,
            ).content;
            final contentHeight = math.max(
              geometry.content.height,
              expanded.height,
            );
            return Stack(
              children: <Widget>[
                Positioned.fromRect(
                  rect: geometry.surface,
                  child: Opacity(
                    opacity: geometry.surfaceAlpha,
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        color: surfaceColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(
                            // The bar's full corner.
                            Radius.circular(geometry.corner),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned.fromRect(
                  rect: geometry.content,
                  child: Opacity(
                    opacity: geometry.contentAlpha,
                    child: ClipRect(
                      child: OverflowBox(
                        alignment: AlignmentDirectional.topStart,
                        minHeight: contentHeight,
                        maxHeight: contentHeight,
                        child: MediaQuery.removePadding(
                          context: context,
                          removeTop: true,
                          child: content,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned.fromRect(rect: geometry.field, child: field),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Where the search page and its content are at this [progress].
@visibleForTesting
({
  Rect surface,
  Rect field,
  Rect content,
  double corner,
  double surfaceAlpha,
  double contentAlpha,
})
expressiveSearchViewGeometry({
  required Size screen,
  required Rect? collapsed,
  required double progress,
  double backProgress = 0,
  bool swipeFromLeft = true,
  double backDeltaY = 0,
  double topInset = 0,
  bool contained = false,
}) {
  final bounds =
      collapsed ??
      const Rect.fromLTWH(
        0,
        0,
        ExpressiveSearchBarBehavior.minWidth,
        ExpressiveSearchBarTokens.containerHeight,
      );
  final collapsedWidth = bounds.width;
  final collapsedHeight = bounds.height;
  final p = progress;
  final pb = backProgress;
  final backEndWidth = math.max(
    screen.width * _predictiveBackMinScale,
    collapsedWidth,
  );
  final backEndHeight = math.max(
    screen.height * _predictiveBackMinScale,
    collapsedHeight,
  );
  final endWidth = lerpDouble(screen.width, backEndWidth, pb)!;
  final endHeight = lerpDouble(screen.height, backEndHeight, pb)!;
  final width = contained
      ? endWidth
      : lerpDouble(collapsedWidth, endWidth, p)!.clamp(0.0, screen.width);
  final height = contained
      ? endHeight
      : lerpDouble(collapsedHeight, endHeight, p)!.clamp(0.0, screen.height);

  final fieldPadding = contained
      ? ExpressiveSearchBarBehavior.fullScreenExpandedHorizontalPadding
      : 0.0;
  final fieldWidth = lerpDouble(collapsedWidth, width - 2 * fieldPadding, p)!;
  final topPadding =
      topInset +
      (contained
          ? ExpressiveSearchBarBehavior.appBarVerticalPadding
          : ExpressiveSearchBarBehavior.verticalPadding);
  final animatedTopPadding = lerpDouble(0, topPadding, math.min(p, 1 - pb))!;
  final bottomPadding = contained
      ? ExpressiveSearchBarBehavior.verticalPadding
      : lerpDouble(0, ExpressiveSearchBarBehavior.verticalPadding, p)!;

  const margin = ExpressiveSearchBarBehavior.predictiveBackMinMargin;
  // `coerceAtLeast(right - endWidth).coerceAtMost(left)`.
  final endOffsetX = math.min(
    math.max(
      swipeFromLeft ? screen.width - margin - backEndWidth : margin,
      bounds.right - backEndWidth,
    ),
    bounds.left,
  );
  final available = math.max(0.0, (screen.height - backEndHeight) / 2 - margin);
  final totalOffsetY = math.min(
    available,
    ExpressiveSearchBarBehavior.predictiveBackMaxOffsetY,
  );
  final relativeDeltaY = screen.height <= 0
      ? 0.0
      : backDeltaY.abs() / screen.height;
  final endOffsetY = math.min(
    lerpDouble(0, totalOffsetY, relativeDeltaY)! * backDeltaY.sign + topPadding,
    bounds.top,
  );
  final backOffsetX = lerpDouble(0, endOffsetX, pb)!;
  final offsetX = contained
      ? backOffsetX
      : lerpDouble(bounds.left, backOffsetX, p)!;
  final centerX = lerpDouble(bounds.center.dx, offsetX + width / 2, p)!;
  final offsetY = lerpDouble(0, endOffsetY, pb)!;
  final animatedOffsetY = lerpDouble(bounds.top, offsetY, p)!;

  final surfaceTop = contained ? offsetY : animatedOffsetY;
  final fieldTop = animatedOffsetY + animatedTopPadding;
  final contentTop = fieldTop + collapsedHeight + bottomPadding;
  return (
    surface: Rect.fromLTWH(offsetX, surfaceTop, width, height),
    field: Rect.fromLTWH(
      centerX - fieldWidth * 0.5,
      fieldTop,
      fieldWidth,
      collapsedHeight,
    ),
    content: Rect.fromLTWH(
      offsetX,
      contentTop,
      width,
      math.max(0.0, height - (contentTop - surfaceTop)),
    ),
    corner: ExpressiveSearchBarTokens.containerHeight / 2 * math.max(1 - p, pb),
    surfaceAlpha: contained ? p : 1.0,
    contentAlpha: p,
  );
}

// The bar's height at the reader's text size: it grows by its input's line,
// and a styled input grows it further for its text, preserving the 48dp icon
// boxes.
double _searchRowHeight(
  BuildContext context,
  ExpressiveComponentThemeData style,
  Set<WidgetState> states,
) {
  final theme = context.expressiveTheme;
  final input = theme.type.of(ExpressiveSearchBarTokens.inputTextFont);
  final text = TextPainter(
    text: TextSpan(
      text: 'Ag',
      style: input.merge(style.textStyle?.resolve(states)),
    ),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final height = math.max(
    RawControlBox.grownHeight(
      context,
      theme.density.height(
        ExpressiveSearchBarTokens.containerHeight,
        minimum: 48,
      ),
      input,
    ),
    text.height,
  );
  text.dispose();
  return height;
}
