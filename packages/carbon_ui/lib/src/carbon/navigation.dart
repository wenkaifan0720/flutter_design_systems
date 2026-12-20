/// Carbon's way round an app: the places, the current one under a 2 px
/// rule in the strong weight (a phone's bar, a tablet's rail) or on the
/// selected overlay with a 3 px rule at its start (a desktop's side column).
/// A top bar holds the page's name over a hairline.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'icons.dart';
import 'parts/words.dart';
import 'parts/page_column.dart';
import 'parts/styled.dart';
import 'layer.dart';
import 'theme.dart';

// A desk's app bar's height (from 600 wide): the side column's header
// stands in a band as tall, so its words sit on the bar title's line.
const double _deskBarHeight = 48;

/// A page's top bar: a back key (or [leading]), the page's [title] in the
/// strong 16 and its [actions], over a hairline. On a [CarbonScreen] its
/// title, its keys and its [bottom] keep to the page's column
/// ([CarbonScreen.maxWidth]), so at a desktop's width the keys end where
/// the page's content does; its fill and its line run the page's width.
///
/// ```dart
/// CarbonAppBar(title: const Text('Settings'), onBack: () => Navigator.pop(context))
/// ```
///
/// {@category Shell and navigation}
class CarbonAppBar extends StatelessWidget {
  /// A top bar.
  const CarbonAppBar({
    super.key,
    this.title,
    this.onBack,
    this.leading,
    this.actions = const [],
    this.bottom,
    this.style,
  });

  /// The page's name on one line (a [Text] takes the strong 16).
  final Widget? title;

  /// Called by the back key; shows one when given.
  final VoidCallback? onBack;

  /// A key at the bar's start, when there is no back key.
  final Widget? leading;

  /// Keys at the bar's end.
  final List<Widget> actions;

  /// A row under the bar (tabs, a search field).
  final Widget? bottom;

  /// Overrides, over [CarbonThemeData.appBarStyle]: its plane
  /// ([RawStyle.backgroundColor]), the hairline along its foot ([RawStyle.side],
  /// else [RawStyle.sideColor]), the title's words ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]), the bar's space ([RawStyle.padding]), its size
  /// ([RawStyle.minimumSize], [RawStyle.maximumSize], [RawStyle.fixedSize];
  /// [height] high at least of its own) and what stands
  /// under and over it ([RawStyle.backgroundBuilder],
  /// [RawStyle.foregroundBuilder]). `shape`, `borderRadius`, `corners`
  /// and `shadows` don't apply: the bar is the page's top, ruled off.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final CarbonStyle? style;

  /// The bar's height under the status bar, on a phone and a desk alike.
  static const double height = 48;

  /// A back key: an arrow pointing against the reading direction.
  static Widget backKey(BuildContext context, VoidCallback onBack) =>
      CarbonIconButton(
        icon: carbonGlyph(context, RawGlyph.back),
        semanticLabel: RawWidgetsLocalizations.of(context).backButtonTooltip,
        onPressed: onBack,
      );

  /// A close key, for a page raised as a sheet.
  static Widget closeKey(BuildContext context, VoidCallback onClose) =>
      CarbonIconButton(
        icon: carbonGlyph(context, RawGlyph.close),
        semanticLabel: RawWidgetsLocalizations.of(context).closeButtonLabel,
        onPressed: onClose,
      );

  /// The key the route at [context] wants at a bar's start: back on a
  /// pushed page, close on a sheet, none on a root page.
  static Widget? autoLeading(BuildContext context) {
    final presentation = RawRoutePresentation.of(context);
    if (presentation == RawRoutePresentation.root) return null;
    void leave() => Navigator.of(context).maybePop();
    return presentation == RawRoutePresentation.sheet
        ? closeKey(context, leave)
        : backKey(context, leave);
  }

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.appBarStyle], const {});
    final media = MediaQuery.of(context);
    final margin = CarbonSpacing.pageMargin(media.size.width);
    final start = onBack != null ? backKey(context, onBack!) : leading;
    final column = CarbonPageColumn.maybeOf(context);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: carbonLayers(
        layered,
        const {},
        CarbonRule(
          color: _navLine(
            layered,
            c.borderSubtleAt(CarbonLayer.levelOf(context)),
          ),
          width: layered.side?.width ?? 1,
          child: ColoredBox(
            color: layered.backgroundColor ?? c.background,
            child: _OnColumn(
              maxWidth: column == null ? null : column + 2 * margin,
              child: Padding(
                padding:
                    layered.padding(Directionality.of(context)) ??
                    // Carbon's header: keys flush with its ends, the name 16
                    // in.
                    EdgeInsetsDirectional.fromSTEB(
                      start == null ? CarbonSpacing.spacing05 : 0,
                      media.padding.top,
                      0,
                      0,
                    ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ConstrainedBox(
                      constraints: carbonConstraints(
                        layered,
                        minHeight: _deskBarHeight,
                      ),
                      // Carbon's header keys (`.cds--header__action`): 48
                      // square, a 20 icon, unless the app's style says.
                      child: CarbonTheme(
                        data: theme.copyWith(
                          iconButtonStyle: _headerKey.merge(
                            theme.iconButtonStyle,
                          ),
                        ),
                        child: Row(
                          children: [
                            if (start != null) ...[
                              start,
                              const SizedBox(width: CarbonSpacing.spacing05),
                            ],
                            Expanded(
                              child: title == null
                                  ? const SizedBox()
                                  : Semantics(
                                      header: true,
                                      child: RawCapCenter(
                                        capHeightFactor:
                                            theme.textTheme.textCapHeightFactor,
                                        child: carbonText(
                                          title!,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          // Carbon's `.cds--header__name`:
                                          // 14/20 semibold.
                                          style: theme
                                              .textTheme
                                              .headingCompact01
                                              .copyWith(height: 20 / 14)
                                              .merge(layered.textStyle)
                                              .copyWith(
                                                color: layered.foregroundColor,
                                              ),
                                        ),
                                      ),
                                    ),
                            ),
                            const SizedBox(width: CarbonSpacing.spacing05),
                            ...actions,
                          ],
                        ),
                      ),
                    ),
                    ?bottom,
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
    properties
      ..add(StringProperty('title', carbonTextOf(title), defaultValue: null))
      ..add(FlagProperty('back', value: onBack != null, ifTrue: 'back'))
      ..add(IntProperty('actions', actions.length));
  }
}

// [child] held to [maxWidth] at the start of the width it is given; all of
// it with no [maxWidth].
const _headerKey = RawStyle(
  fixedSize: WidgetStatePropertyAll(Size.square(48)),
  iconSize: WidgetStatePropertyAll(20),
);

class _OnColumn extends StatelessWidget {
  const _OnColumn({required this.maxWidth, required this.child});

  final double? maxWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final most = maxWidth;
    if (most == null) return child;
    return Align(
      alignment: AlignmentDirectional.topStart,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: most),
        child: child,
      ),
    );
  }
}

/// One place in an app's navigation.
///
/// ```dart
/// const CarbonDestination(icon: CarbonIcon(CarbonIcons.book), label: 'Books')
/// ```
///
/// {@category Shell and navigation}
@immutable
class CarbonDestination {
  /// A place.
  const CarbonDestination({required this.icon, required this.label, this.key});

  /// Its glyph.
  final Widget icon;

  /// Its name.
  final String label;

  /// A key for its item, for a test to find it by.
  final Key? key;
}

Color? _placeWash(CarbonColors c, Set<WidgetState> states) =>
    states.contains(WidgetState.pressed)
    ? c.backgroundActive
    : states.contains(WidgetState.hovered)
    ? c.backgroundHover
    : null;

// A place's name in a bar or a rail grows a third at most: five names share
// a phone's width, each staying whole, printing smaller past its width.
TextScaler _placeNameScaler(BuildContext context) =>
    MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3);

// A place in a bar or a rail: its glyph over its name, the current one in
// the ink and the strong weight under a 2 px rule along its top. A bar's
// place draws the bar's hairline ([under]) over its wash and the current
// one's rule over that, as Carbon's selected tab border stands in for the
// rule under it.
Widget _stackedPlace(
  BuildContext context,
  CarbonDestination d,
  Set<WidgetState> states,
  bool current,
  double height, [
  List<RawStyle?> layers = const [],
  CarbonLine? under,
]) {
  final theme = CarbonTheme.of(context);
  final c = theme.colors;
  final given = {...states, if (current) WidgetState.selected};
  final layered = RawStyleOf(layers, given);
  final tone = current ? c.textPrimary : c.textSecondary;
  final pen = layered.side;
  final mark = !current || pen?.style == BorderStyle.none
      ? null
      : pen?.color ?? layered.sideColor ?? c.interactive;
  return SizedBox(
    height: layered.minimumSize?.height ?? height,
    child: CarbonFocusBorder(
      shown: states.contains(WidgetState.focused),
      child: CarbonFrame(
        decoration: carbonOutline(
          theme,
          layered,
          CarbonDecoration(
            overlayColor:
                layered.overlayColor?.resolve(given) ?? _placeWash(c, states),
            rules: [
              ?under,
              if (mark != null)
                CarbonLine(
                  side: CarbonSide.top,
                  color: mark,
                  width: pen?.width ?? 2,
                ),
            ],
          ),
          corners: const RawCorners.all(RawCorner.none),
          size: Size(96, height),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            carbonIconAt(
              d.icon,
              size: layered.iconSize ?? 24,
              color: layered.iconColor ?? tone,
            ),
            const SizedBox(height: CarbonSpacing.spacing02),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  d.label,
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  textScaler: _placeNameScaler(context),
                  style: theme.textTheme.label01
                      .copyWith(fontWeight: current ? FontWeight.w600 : null)
                      .merge(layered.textStyle)
                      .copyWith(color: layered.foregroundColor ?? tone),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

// A place in the side column: its glyph and its name in a row, the current
// one on the selected wash, in the strong weight, a 3 px rule at its start.
Widget _rowPlace(
  BuildContext context,
  CarbonDestination d,
  Set<WidgetState> states,
  bool current, [
  List<RawStyle?> layers = const [],
]) {
  final theme = CarbonTheme.of(context);
  final c = theme.colors;
  final given = {...states, if (current) WidgetState.selected};
  final layered = RawStyleOf(layers, given);
  final pen = layered.side;
  final mark = !current || pen?.style == BorderStyle.none
      ? null
      : pen?.color ?? layered.sideColor ?? c.borderInteractive;
  // Carbon's side nav link: heading-compact-01 in text-secondary, the
  // current one text-primary on background-selected with a 3 px
  // border-interactive rule; the pointer lights a row in text-primary.
  final lit =
      current ||
      states.contains(WidgetState.hovered) ||
      states.contains(WidgetState.pressed);
  final tone = lit ? c.textPrimary : c.textSecondary;
  return ConstrainedBox(
    constraints: BoxConstraints(
      minHeight: layered.minimumSize?.height ?? CarbonSideNavigation.itemHeight,
    ),
    child: CarbonFocusBorder(
      shown: states.contains(WidgetState.focused),
      child: CarbonFrame(
        decoration: carbonOutline(
          theme,
          layered,
          CarbonDecoration(
            fill: current ? c.backgroundSelected : null,
            overlayColor:
                layered.overlayColor?.resolve(given) ?? _placeWash(c, states),
            rules: [
              if (mark != null)
                CarbonLine(
                  side: CarbonSide.start,
                  color: mark,
                  width: pen?.width ?? 3,
                ),
            ],
          ),
          corners: const RawCorners.all(RawCorner.none),
          size: const Size(CarbonSideNavigation.width, 40),
        ),
        child: Padding(
          padding: carbonPadding(
            layered,
            context,
            const EdgeInsets.symmetric(horizontal: CarbonSpacing.spacing05),
          ),
          child: Row(
            children: [
              carbonIconAt(
                d.icon,
                size: layered.iconSize ?? 16,
                color:
                    layered.iconColor ??
                    (lit ? c.iconPrimary : c.iconSecondary),
              ),
              const SizedBox(width: CarbonSpacing.spacing06),
              Flexible(
                child: RawCapCenter(
                  capHeightFactor: theme.textTheme.textCapHeightFactor,
                  child: Text(
                    d.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.headingCompact01
                        .merge(layered.textStyle)
                        .copyWith(color: layered.foregroundColor ?? tone),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

List<Widget> _ownItems(
  List<CarbonDestination> destinations,
  int selectedIndex,
  ValueChanged<int> onSelected,
  Widget Function(BuildContext, CarbonDestination, Set<WidgetState>, bool)
  face, [
  MouseCursor? cursor,
]) => [
  for (final (i, d) in destinations.indexed)
    KeyedSubtree(
      key: d.key,
      child: RawButton(
        mouseCursor: cursor,
        onPressed: () => onSelected(i),
        selected: i == selectedIndex,
        semanticSelected: i == selectedIndex,
        semanticLabel: d.label,
        excludeSemantics: true,
        builder: (context, states, _) =>
            face(context, d, states, i == selectedIndex),
      ),
    ),
];

void _ignore(int _) {}

// The hairline along a bar, a rail or a side column, as [style] gives it.
Color _navLine(RawStyleOf style, Color own) =>
    style.side?.style == BorderStyle.none
    ? const Color(0x00000000)
    : style.side?.color ?? style.sideColor ?? own;

/// A phone's navigation: the places in a row at the screen's foot, under a
/// hairline; the current place carries a 2 px rule along its top. Most apps want [CarbonScaffold], which chooses it by width.
///
/// ```dart
/// CarbonNavigationBar(destinations: places, selectedIndex: at, onDestinationSelected: go)
/// ```
///
/// {@category Shell and navigation}
class CarbonNavigationBar extends StatelessWidget {
  /// A row of places.
  const CarbonNavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.style,
  }) : _items = null;

  const CarbonNavigationBar._shell(List<Widget> this._items, {this.style})
    : destinations = const [],
      selectedIndex = 0,
      onDestinationSelected = _ignore;

  final List<Widget>? _items;

  /// The places.
  final List<CarbonDestination> destinations;

  /// The current place.
  final int selectedIndex;

  /// Called with the place chosen.
  final ValueChanged<int> onDestinationSelected;

  /// Overrides, over [CarbonThemeData.navigationStyle]: the bar's plane
  /// ([RawStyle.backgroundColor]), the hairline along it ([RawStyle.side], else
  /// [RawStyle.sideColor]) and the space round its places ([RawStyle.padding],
  /// over the safe area at its foot); each place, for its state (selected
  /// for the current one, hovered, pressed, focused): its overlay
  /// ([RawStyle.overlayColor]), its glyph ([RawStyle.iconColor],
  /// [RawStyle.iconSize]), its name ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]), its height ([RawStyle.minimumSize]), its
  /// pointer ([RawStyle.mouseCursor]) and the mark round
  /// the current place: its line ([RawStyle.side], else [RawStyle.sideColor], for
  /// the selected state), its outline ([RawStyle.shape],
  /// [RawStyle.borderRadius] or [RawStyle.corners]) and
  /// [RawStyle.shadows]. `maximumSize` and `fixedSize` don't apply: the
  /// bar spans the screen, as tall as its places.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`, `textStyle`,
  /// `iconSize`, `mouseCursor` and `shadows`.
  final CarbonStyle? style;

  /// A place's height.
  static const double itemHeight = 56;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final layers = [style, theme.navigationStyle];
    final layered = RawStyleOf(layers, const {});
    final media = MediaQuery.of(context);
    final room = layered.padding(Directionality.of(context));
    final hairline = CarbonLine(
      side: CarbonSide.top,
      color: _navLine(layered, theme.colors.borderSubtle01),
      width: layered.side?.width ?? 1,
    );
    final items =
        _items ??
        _ownItems(
          destinations,
          selectedIndex,
          onDestinationSelected,
          (context, d, states, current) => RawTapTargetPadding(
            child: _stackedPlace(
              context,
              d,
              states,
              current,
              itemHeight,
              layers,
              hairline,
            ),
          ),
          carbonCursor(layers),
        );
    // The hairline under the places (they draw it again over their wash,
    // and the current one's 2 px rule over it), so the rule shows whole.
    final Widget strip = ColoredBox(
      color: layered.backgroundColor ?? theme.colors.background,
      child: CustomPaint(
        painter: CarbonDecorationPainter(
          decoration: CarbonDecoration(rules: [hairline]),
          textDirection: Directionality.of(context),
        ),
        child: Padding(
          padding: room == null
              ? EdgeInsets.only(bottom: media.padding.bottom)
              : room.copyWith(bottom: room.bottom + media.padding.bottom),
          child: Row(children: [for (final k in items) Expanded(child: k)]),
        ),
      ),
    );
    if (_items != null) return strip;
    return Semantics(container: true, explicitChildNodes: true, child: strip);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('destinations', destinations.length))
      ..add(IntProperty('selectedIndex', selectedIndex));
  }
}

/// A tablet's navigation: the places down a rail at the screen's start, a
/// hairline at its end, an [action] key over them; the current place
/// carries a 2 px rule along its top.
///
/// ```dart
/// CarbonNavigationRail(destinations: places, selectedIndex: at, onDestinationSelected: go)
/// ```
///
/// {@category Shell and navigation}
class CarbonNavigationRail extends StatelessWidget {
  /// A rail of places.
  const CarbonNavigationRail({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.action,
    this.style,
  }) : _items = null;

  const CarbonNavigationRail._shell(
    List<Widget> this._items, {
    this.action,
    this.style,
  }) : destinations = const [],
       selectedIndex = 0,
       onDestinationSelected = _ignore;

  /// The places.
  final List<CarbonDestination> destinations;

  /// The current place.
  final int selectedIndex;

  /// Called with the place chosen.
  final ValueChanged<int> onDestinationSelected;

  /// A key over the places (a screen's main action).
  final Widget? action;

  /// Overrides, over [CarbonThemeData.navigationStyle]: the rail's fill
  /// ([RawStyle.backgroundColor]), the rule along it ([RawStyle.side], else
  /// [RawStyle.sideColor]), its width ([RawStyle.fixedSize], at most
  /// [RawStyle.maximumSize]; [width] of its own) and the space round
  /// its places ([RawStyle.padding], over the safe area); each place, for
  /// its state (selected for the current one, hovered, pressed, focused):
  /// its overlay ([RawStyle.overlayColor]), its glyph ([RawStyle.iconColor],
  /// [RawStyle.iconSize]), its name ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]), its height ([RawStyle.minimumSize]), its
  /// pointer ([RawStyle.mouseCursor]) and the mark round
  /// the current place: its line ([RawStyle.side], else [RawStyle.sideColor], for
  /// the selected state), its outline ([RawStyle.shape],
  /// [RawStyle.borderRadius] or [RawStyle.corners]) and
  /// [RawStyle.shadows].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `mouseCursor` and
  /// `shadows`.
  final CarbonStyle? style;

  final List<Widget>? _items;

  /// The rail's width.
  static const double width = 88;

  /// A place's height.
  static const double itemHeight = 64;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final media = MediaQuery.of(context);
    final layers = [style, theme.navigationStyle];
    final layered = RawStyleOf(layers, const {});
    final wide = carbonIndicatorSize(
      layered,
      const Size(width, 0),
      least: false,
    ).width;
    final room =
        layered.padding(Directionality.of(context)) ??
        const EdgeInsets.symmetric(vertical: CarbonSpacing.spacing05);
    final items =
        _items ??
        _ownItems(
          destinations,
          selectedIndex,
          onDestinationSelected,
          (context, d, states, current) =>
              _stackedPlace(context, d, states, current, itemHeight, layers),
          carbonCursor(layers),
        );
    // Carbon's side nav: on the background.
    return CarbonRule(
      color: _navLine(layered, const Color(0x00000000)),
      width: layered.side?.width ?? 1,
      side: CarbonSide.end,
      child: ColoredBox(
        color: layered.backgroundColor ?? theme.colors.background,
        child: SizedBox(
          width: wide,
          child: Padding(
            padding: room.copyWith(
              top: media.padding.top + room.top,
              bottom: media.padding.bottom + room.bottom,
            ),
            child: Column(
              children: [
                if (action != null) ...[
                  action!,
                  const SizedBox(height: CarbonSpacing.spacing06),
                ],
                for (final (i, k) in items.indexed) ...[
                  if (i > 0) const SizedBox(height: CarbonSpacing.spacing02),
                  SizedBox(width: wide - 12, child: k),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A desktop's navigation, Carbon's side nav: a column on the background at
/// the screen's start, a [header] over the places and a [footer] under them;
/// places 32 high in heading-compact-01 and text-secondary, the current one
/// in text-primary on background-selected with a 3 px border-interactive
/// rule at its start.
///
/// ```dart
/// CarbonSideNavigation(destinations: places, selectedIndex: at, onDestinationSelected: go, header: const Text('Shelf'))
/// ```
///
/// {@category Shell and navigation}
class CarbonSideNavigation extends StatelessWidget {
  /// A column of places.
  const CarbonSideNavigation({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.header,
    this.action,
    this.footer,
    this.style,
  }) : _items = null;

  const CarbonSideNavigation._shell(
    List<Widget> this._items, {
    this.header,
    this.action,
    this.footer,
    this.style,
  }) : destinations = const [],
       selectedIndex = 0,
       onDestinationSelected = _ignore;

  /// The places.
  final List<CarbonDestination> destinations;

  /// The current place.
  final int selectedIndex;

  /// Called with the place chosen.
  final ValueChanged<int> onDestinationSelected;

  /// What stands over the places: the app's name, one line. Its text stands
  /// in [CarbonTextTheme.headingCompact01] unless they say otherwise, in a
  /// band as tall as a desk's [CarbonAppBar] with their capitals on its
  /// middle, so the name's baseline is the page title's beside it and
  /// `Text('Shelf')` is enough.
  final Widget? header;

  /// A key under the header (a screen's main action).
  final Widget? action;

  /// What stands at the column's foot.
  final Widget? footer;

  /// Overrides, over [CarbonThemeData.navigationStyle]: the column's fill
  /// ([RawStyle.backgroundColor]), the rule along it ([RawStyle.side], else
  /// [RawStyle.sideColor]), its width ([RawStyle.fixedSize], at most
  /// [RawStyle.maximumSize]; [width] of its own); each
  /// place, for its state (selected for the current one, hovered, pressed,
  /// focused): its overlay ([RawStyle.overlayColor]), its glyph
  /// ([RawStyle.iconColor], [RawStyle.iconSize]), its name
  /// ([RawStyle.foregroundColor], [RawStyle.textStyle]), its height
  /// ([RawStyle.minimumSize]), its space ([RawStyle.padding]; a side
  /// column's rows), its pointer ([RawStyle.mouseCursor]) and the mark round
  /// the current place: its line ([RawStyle.side], else [RawStyle.sideColor], for
  /// the selected state), its outline ([RawStyle.shape],
  /// [RawStyle.borderRadius] or [RawStyle.corners]) and
  /// [RawStyle.shadows].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `mouseCursor` and
  /// `shadows`.
  final CarbonStyle? style;

  final List<Widget>? _items;

  /// The column's width.
  static const double width = 256;

  /// A place's height.
  static const double itemHeight = 32;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final media = MediaQuery.of(context);
    final layers = [style, theme.navigationStyle];
    final layered = RawStyleOf(layers, const {});
    final items =
        _items ??
        _ownItems(
          destinations,
          selectedIndex,
          onDestinationSelected,
          (context, d, states, current) =>
              _rowPlace(context, d, states, current, layers),
          carbonCursor(layers),
        );
    // Carbon's side nav: on the background.
    return CarbonRule(
      color: _navLine(layered, const Color(0x00000000)),
      width: layered.side?.width ?? 1,
      side: CarbonSide.end,
      child: ColoredBox(
        color: layered.backgroundColor ?? theme.colors.background,
        child: SizedBox(
          width: carbonIndicatorSize(
            layered,
            const Size(width, 0),
            least: false,
          ).width,
          // A column too short for its places (twice the text, a short
          // window) scrolls; a tall one keeps its footer at the foot. The
          // foot takes the room the places leave, read from the scroll view
          // with no intrinsic sizes, so a footer may lay out on a
          // LayoutBuilder (a list row does).
          child: LayoutBuilder(
            builder: (context, box) {
              const edge = EdgeInsets.symmetric(
                horizontal: CarbonSpacing.spacing05,
              );
              final places = Padding(
                padding: EdgeInsets.only(
                  top:
                      media.padding.top +
                      (header == null ? CarbonSpacing.spacing05 : 0),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (header != null)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(
                          start: CarbonSpacing.spacing05,
                          end: CarbonSpacing.spacing05,
                          bottom: CarbonSpacing.spacing05,
                        ),
                        // The app's name in the bar title's face, in a band
                        // as tall as a desk's app bar with its capitals on
                        // the band's middle, as the title's are: its
                        // baseline is the page title's beside it.
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minHeight: _deskBarHeight,
                          ),
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: DefaultTextStyle(
                              // Carbon's `.cds--header__name`: 14/20 semibold.
                              style: theme.textTheme.headingCompact01.copyWith(
                                height: 20 / 14,
                              ),
                              child: RawCapCenter(
                                capHeightFactor:
                                    theme.textTheme.textCapHeightFactor,
                                child: header!,
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (action != null) ...[
                      Padding(padding: edge, child: action),
                      const SizedBox(height: CarbonSpacing.spacing06),
                    ],
                    ...items,
                  ],
                ),
              );
              final foot = Padding(
                padding: EdgeInsets.fromLTRB(
                  CarbonSpacing.spacing05,
                  0,
                  CarbonSpacing.spacing05,
                  media.padding.bottom + CarbonSpacing.spacing05,
                ),
                child: footer,
              );
              if (!box.hasBoundedHeight) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [places, foot],
                );
              }
              return CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(child: places),
                  SliverLayoutBuilder(
                    builder: (context, rest) => SliverToBoxAdapter(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: math.max(
                            0,
                            rest.viewportMainAxisExtent -
                                rest.precedingScrollExtent,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [foot],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// An app's frame: its places in a bar at a phone's foot below 600 wide,
/// down a rail to 1024, in a side column wider ([modeForWidth] moves those
/// widths), and its pages beside them, on ui_core's `RawAdaptiveShell`. A
/// screen reader hears the places as tabs, the chosen one selected; the
/// arrows move along them and F6 moves between them and the page. A toast
/// stands above the phone's bar.
///
/// [CarbonScaffold.branches] keeps a stack of pages for each place: a page
/// pushed on one keeps the rail or the side column beside it while the
/// phone's bar steps away, and back pops it. [CarbonScaffold] stands round
/// the app's own [body] (an `IndexedStack`, a router's shell).
///
/// ```dart
/// CarbonScaffold.branches(destinations: const [CarbonDestination(icon: CarbonIcon(CarbonIcons.home), label: 'Today'), CarbonDestination(icon: CarbonIcon(CarbonIcons.book), label: 'Books')], selectedIndex: place, onDestinationSelected: (i) => setState(() => place = i), header: const Text('Shelf'), branches: [(context) => const TodayPage(), (context) => const BooksPage()])
/// ```
///
/// {@category Shell and navigation}
class CarbonScaffold extends StatelessWidget {
  /// The app's places round its own [body].
  const CarbonScaffold({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required Widget this.body,
    this.header,
    this.action,
    this.wideAction,
    this.sideFooter,
    this.showNavigation = true,
    this.modeForWidth = CarbonScaffold.modeFor,
    this.style,
  }) : branches = null,
       navigatorKeys = null,
       backBehavior = RawBranchBackBehavior.firstDestination,
       hideBarOnPush = false;

  /// The app's places, each with a stack of pages of its own, starting on
  /// its [branches] page.
  const CarbonScaffold.branches({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required List<WidgetBuilder> this.branches,
    this.navigatorKeys,
    this.backBehavior = RawBranchBackBehavior.firstDestination,
    this.hideBarOnPush = true,
    this.header,
    this.action,
    this.wideAction,
    this.sideFooter,
    this.showNavigation = true,
    this.modeForWidth = CarbonScaffold.modeFor,
    this.style,
  }) : body = null;

  /// Carbon's places for a shell [width] wide: the bar under 600, the rail
  /// to 1024, the side column past it.
  static RawNavigationMode modeFor(double width) => width < 600
      ? RawNavigationMode.bar
      : width < 1024
      ? RawNavigationMode.rail
      : RawNavigationMode.sidebar;

  /// The places.
  final List<CarbonDestination> destinations;

  /// The current place.
  final int selectedIndex;

  /// Called with the place chosen.
  final ValueChanged<int> onDestinationSelected;

  /// The app's own pages ([CarbonScaffold]); null for
  /// [CarbonScaffold.branches].
  final Widget? body;

  /// Each place's first page ([CarbonScaffold.branches]); null round a
  /// [body].
  final List<WidgetBuilder>? branches;

  /// The places' navigators, to push onto one from outside it.
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// Where back goes from a place's first page.
  final RawBranchBackBehavior backBehavior;

  /// Whether the phone's bar steps away while a page is pushed over a
  /// place's first page; the rail and the side column stay.
  final bool hideBarOnPush;

  /// The side column's header (from 1024): the app's name, one line, such as
  /// `const Text('Shelf')`. Its text stands in
  /// [CarbonTextTheme.headingCompact01] unless they say otherwise, their
  /// baseline on the page's [CarbonAppBar] title beside it
  /// ([CarbonSideNavigation.header]).
  final Widget? header;

  /// A key over the rail's places (600 to 1024): the main action.
  final Widget? action;

  /// The same action as a key with words, under the side column's header.
  final Widget? wideAction;

  /// The side column's foot.
  final Widget? sideFooter;

  /// Whether a phone's bar stands.
  final bool showNavigation;

  /// How the places show for the shell's width: [modeFor] by default.
  final RawNavigationModeForWidth modeForWidth;

  /// Overrides for its places and the bar, rail or side column they stand
  /// in, over [CarbonThemeData.scaffoldStyle] (then
  /// [CarbonThemeData.navigationStyle]), as [CarbonNavigationBar.style]
  /// reads them; and the spring the shell moves on ([RawStyle.motion]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `shadows` and
  /// `motion`.
  final CarbonStyle? style;

  // The scaffold's own style over its theme slot, for the places' parts to
  // lay over navigationStyle.
  CarbonStyle? _own(CarbonThemeData theme) =>
      style?.merge(theme.scaffoldStyle) ?? theme.scaffoldStyle;

  Widget _destination(
    BuildContext context,
    RawNavigationDestination _,
    RawDestinationDetails details,
  ) {
    final d = destinations[details.index];
    final current = details.index == selectedIndex;
    final theme = CarbonTheme.of(context);
    final layers = [style, theme.scaffoldStyle, theme.navigationStyle];
    final rail = carbonIndicatorSize(
      RawStyleOf(layers, const {}),
      const Size(CarbonNavigationRail.width, 0),
      least: false,
    ).width;
    return KeyedSubtree(
      key: d.key,
      child: switch (details.mode) {
        RawNavigationMode.bar => RawTapTargetPadding(
          child: _stackedPlace(
            context,
            d,
            details.states,
            current,
            CarbonNavigationBar.itemHeight,
            layers,
          ),
        ),
        RawNavigationMode.rail || RawNavigationMode.top => SizedBox(
          width: rail - 12,
          child: _stackedPlace(
            context,
            d,
            details.states,
            current,
            CarbonNavigationRail.itemHeight,
            layers,
          ),
        ),
        RawNavigationMode.sidebar => _rowPlace(
          context,
          d,
          details.states,
          current,
          layers,
        ),
      },
    );
  }

  Widget _navigation(BuildContext context, RawNavigationDetails details) {
    final own = _own(CarbonTheme.of(context));
    return switch (details.mode) {
      RawNavigationMode.bar => CarbonNavigationBar._shell(
        details.destinations,
        style: own,
      ),
      RawNavigationMode.rail ||
      RawNavigationMode.top => CarbonNavigationRail._shell(
        details.destinations,
        action: action,
        style: own,
      ),
      RawNavigationMode.sidebar => CarbonSideNavigation._shell(
        details.destinations,
        header: header,
        action: wideAction ?? action,
        footer: sideFooter,
        style: own,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final spring =
        carbonSpring(
          RawStyleOf([
            style,
            theme.scaffoldStyle,
            theme.navigationStyle,
          ], const {}),
        ) ??
        CarbonMotion.of(context).panelSpring;
    final destinations = [
      for (final d in this.destinations)
        RawNavigationDestination(label: d.label, icon: carbonIconSlot(d.icon)),
    ];
    final branches = this.branches;
    if (branches != null) {
      return RawAdaptiveShell.branches(
        navigationMotion: RawMotion.spring(
          dampingRatio: spring.dampingRatio,
          stiffness: spring.stiffness,
        ),
        modeForWidth: modeForWidth,
        showNavigation: showNavigation,
        hideBarOnPush: hideBarOnPush,
        backBehavior: backBehavior,
        navigatorKeys: navigatorKeys,
        destinations: destinations,
        selectedIndex: selectedIndex,
        onDestinationSelected: onDestinationSelected,
        destinationBuilder: _destination,
        navigationBuilder: _navigation,
        branches: branches,
      );
    }
    return RawAdaptiveShell(
      navigationMotion: RawMotion.spring(
        dampingRatio: spring.dampingRatio,
        stiffness: spring.stiffness,
      ),
      modeForWidth: modeForWidth,
      showNavigation: showNavigation,
      destinations: destinations,
      selectedIndex: selectedIndex,
      onDestinationSelected: onDestinationSelected,
      destinationBuilder: _destination,
      navigationBuilder: _navigation,
      // The body keeps its children's nodes apart (a Navigator here would
      // hang its route's node off this one; on the web a list opening over
      // the route would blur the focused field).
      body: Semantics(container: true, explicitChildNodes: true, child: body),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('destinations', destinations.length))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(IntProperty('branches', branches?.length, defaultValue: null))
      ..add(
        FlagProperty(
          'showNavigation',
          value: showNavigation,
          ifFalse: 'navigation hidden',
        ),
      );
  }
}

/// A page on the background: its [topBar], its [body] inside the page margin
/// (16 on a phone, 24 on a tablet, 32 on a desktop) and at most [maxWidth]
/// wide on its start edge, scrolling, and a [footer] of keys under a
/// hairline. A [CarbonAppBar] in [topBar] keeps its title and its keys to the
/// same column.
///
/// On a phone (under 600 wide) the footer stands fixed at the window's foot,
/// in the thumb's reach, the page scrolling under its line. From 600 wide,
/// beside a rail or a side column, its keys stand at the column's end, as
/// Material's persistent footer buttons stand at the end, and follow the
/// body, as a form's Save follows its fields: right under the body's end
/// while the body is shorter than the window, at the window's foot once it
/// is taller. With [scroll] false the body takes the height left, so the
/// footer stands at the foot at every width. A toast stands above a footer
/// at the window's foot, as a Scaffold keeps a snackbar above its footer
/// buttons.
///
/// ```dart
/// CarbonScreen(topBar: const CarbonAppBar(title: Text('Settings')), body: settings)
/// ```
///
/// {@category Shell and navigation}
class CarbonScreen extends StatelessWidget {
  /// A page.
  const CarbonScreen({
    super.key,
    required this.body,
    this.topBar,
    this.footer,
    this.scroll = true,
    this.fullBleed = false,
    this.maxWidth,
    this.scrollController,
    this.style,
  });

  /// The page's content.
  final Widget body;

  /// Its top bar.
  final Widget? topBar;

  /// Keys at its foot (a form's Save): fixed at the window's foot on a
  /// phone; from 600 wide at the column's end, right under the body (at the
  /// window's foot once the body is taller than the window).
  ///
  /// Two keys or more go in a [Wrap] that ends them, [CarbonSpacing.spacing04]
  /// apart, and wraps them onto a second line on a narrow window, the main
  /// action last:
  ///
  /// ```dart
  /// CarbonScreen(
  ///   body: settings,
  ///   footer: Wrap(
  ///     alignment: WrapAlignment.end,
  ///     spacing: CarbonSpacing.spacing04,
  ///     runSpacing: CarbonSpacing.spacing03,
  ///     children: [
  ///       CarbonButton(isDestructiveAction: true, onPressed: remove, child: const Text('Delete')),
  ///       CarbonButton.primary(onPressed: edit, child: const Text('Edit')),
  ///     ],
  ///   ),
  /// )
  /// ```
  final Widget? footer;

  /// Whether the body scrolls. When false, the body runs to the page's
  /// foot: a list that scrolls itself fills the page down to it.
  final bool scroll;

  /// Whether the body runs edge to edge, with no margin.
  final bool fullBleed;

  /// The widest the body stands; null: the style's [RawStyle.maximumSize]
  /// width, else [pageWidth].
  final double? maxWidth;

  /// The body's scroll controller.
  final ScrollController? scrollController;

  /// Overrides, over [CarbonThemeData.screenStyle]: the page's fill and
  /// its footer's ([RawStyle.backgroundColor]), the rule over the footer
  /// ([RawStyle.side], else [RawStyle.sideColor]), the space round the body
  /// ([RawStyle.padding]; the page margin and its own gaps of its own) and
  /// the widest the body stands ([RawStyle.maximumSize] width). `overlay`,
  /// `shape`, `borderRadius`, `corners`, `shadows`, `foreground` and
  /// `textStyle` don't apply: a page is the background the parts stand on.
  /// `minimumSize` and `fixedSize` don't apply: a page fills the window.
  ///
  /// Reads only `fill`, `edge`, `side`, `padding` and `maximumSize`.
  final CarbonStyle? style;

  /// The widest a page's content stands by default.
  static const double pageWidth = 1040;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final media = MediaQuery.of(context);
    final margin = CarbonSpacing.pageMargin(media.size.width);
    final layered = RawStyleOf([style, theme.screenStyle], const {});
    final surface = layered.backgroundColor ?? theme.colors.background;
    final widest = maxWidth ?? layered.maximumSize?.width ?? pageWidth;
    final topBar = this.topBar;
    final bar = topBar == null || fullBleed
        ? topBar
        : CarbonPageColumn(maxWidth: widest, child: topBar);
    final foot = footer;
    // From 600 wide a scrolling page's footer follows its body: right under
    // it while the body is shorter than the window, at the window's foot
    // once it is taller.
    final follows = foot != null && scroll && media.size.width >= 600;
    final top = bar == null ? media.padding.top : 0.0;
    final bottom = foot == null ? media.padding.bottom : 0.0;
    final room = layered.padding(Directionality.of(context));
    final start = margin;
    final Widget page = fullBleed
        ? body
        : Padding(
            padding: room == null
                ? EdgeInsetsDirectional.fromSTEB(
                    start,
                    CarbonSpacing.spacing06 + top,
                    margin,
                    // A body that scrolls itself runs to the page's foot: a
                    // margin there would cut its rows off short of it.
                    (scroll ? CarbonSpacing.spacing07 : 0) + bottom,
                  )
                : room + EdgeInsets.only(top: top, bottom: bottom),
            child: body,
          );
    final Widget column = fullBleed
        ? page
        : Align(
            alignment: AlignmentDirectional.topStart,
            heightFactor: scroll ? 1 : null,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: widest + (room?.horizontal ?? start + margin),
              ),
              child: page,
            ),
          );
    final Widget content = scroll
        ? SingleChildScrollView(
            controller: scrollController,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: column,
          )
        : column;
    final Widget sheetBody = Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ?bar,
          if (follows) Flexible(child: content) else Expanded(child: content),
          // The foot, a hairline along its top. A toast stands above it,
          // as a Scaffold keeps a snackbar above its footer buttons.
          if (foot != null)
            RawToasterKeepClear(
              child: CarbonRule(
                color: _navLine(layered, theme.colors.borderSubtle01),
                width: layered.side?.width ?? 1,
                side: CarbonSide.top,
                child: ColoredBox(
                  color: surface,
                  child: Align(
                    alignment: AlignmentDirectional.topStart,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: fullBleed
                            ? double.infinity
                            : widest + (room?.horizontal ?? 2 * margin),
                      ),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          room?.left ?? margin,
                          CarbonSpacing.spacing05,
                          room?.right ?? margin,
                          CarbonSpacing.spacing05 + media.padding.bottom,
                        ),
                        child: Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: foot,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    return ColoredBox(color: surface, child: sheetBody);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('scroll', value: scroll, ifTrue: 'scroll'))
      ..add(FlagProperty('fullBleed', value: fullBleed, ifTrue: 'fullBleed'));
  }
}
