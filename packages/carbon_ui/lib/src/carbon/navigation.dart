/// The navigation of an app: a bar, a rail and a sidebar, the scaffold that
/// chooses between them, and the screen with its top bar.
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

/// The bar at the top of a page: a back button, the [title] and the [actions].
///
/// In a [CarbonScreen] its content is as wide as the page's, and its background
/// as wide as the window.
///
/// ```dart
/// CarbonAppBar(title: const Text('Settings'), onBack: () => Navigator.pop(context))
/// ```
///
/// {@category Shell and navigation}
class CarbonAppBar extends StatelessWidget {
  /// A bar at the top of a page.
  const CarbonAppBar({
    super.key,
    this.title,
    this.onBack,
    this.leading,
    this.actions = const [],
    this.bottom,
    this.style,
  });

  /// The title, usually a [Text], on one line.
  final Widget? title;

  /// Called by the back button; null for a bar without one.
  final VoidCallback? onBack;

  /// Something at the start, when there is no [onBack].
  final Widget? leading;

  /// Buttons at the end.
  final List<Widget> actions;

  /// Something below the bar, such as tabs or a search field.
  final Widget? bottom;

  /// Its style, over [CarbonThemeData.appBarStyle]. `side` and `sideColor` are
  /// the line below it.
  ///
  /// Doesn't use `iconColor`, `shape`, `borderRadius`, `corners`, `iconSize`,
  /// `shadows` and `overlayColor`. Also uses `backgroundBuilder` and
  /// `foregroundBuilder`.
  final CarbonStyle? style;

  /// Its height, without the status bar above it.
  static const double height = 48;

  /// A back button.
  static Widget backKey(BuildContext context, VoidCallback onBack) =>
      CarbonIconButton(
        icon: carbonGlyph(context, RawGlyph.back),
        semanticLabel: RawWidgetsLocalizations.of(context).backButtonTooltip,
        onPressed: onBack,
      );

  /// A close button, for a page in a sheet.
  static Widget closeKey(BuildContext context, VoidCallback onClose) =>
      CarbonIconButton(
        icon: carbonGlyph(context, RawGlyph.close),
        semanticLabel: RawWidgetsLocalizations.of(context).closeButtonLabel,
        onPressed: onClose,
      );

  /// The button for the start of the bar: back on a page that was pushed, close
  /// on a sheet, and none on an app's first page.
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

/// One of the main pages in an app's navigation.
///
/// ```dart
/// const CarbonDestination(icon: CarbonIcon(CarbonIcons.book), label: 'Books')
/// ```
///
/// {@category Shell and navigation}
@immutable
class CarbonDestination {
  /// A destination with [icon] and [label].
  const CarbonDestination({
    required this.icon,
    required this.label,
    this.semanticLabel,
    this.key,
  });

  /// Its icon.
  final Widget icon;

  /// Its label.
  final String label;

  /// What a screen reader reads, when that is more than [label], such as how
  /// many new messages there are.
  final String? semanticLabel;

  /// The key of its button, to find it in a test.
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
// the ink and the strong weight under a 2 px rule along its top, in a [rail] on
// the selected wash with a 3 px rule at its start. A bar's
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
  bool rail = false,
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
            fill: rail && current ? c.backgroundSelected : null,
            overlayColor:
                layered.overlayColor?.resolve(given) ?? _placeWash(c, states),
            rules: [
              ?under,
              if (mark != null)
                CarbonLine(
                  side: rail ? CarbonSide.start : CarbonSide.top,
                  color: mark,
                  width: pen?.width ?? (rail ? 3 : 2),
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
      child: RawNavigationItem(
        index: i,
        child: RawButton(
          mouseCursor: cursor,
          onPressed: () => onSelected(i),
          selected: i == selectedIndex,
          semanticSelected: i == selectedIndex,
          semanticLabel: d.semanticLabel ?? d.label,
          excludeSemantics: true,
          builder: (context, states, _) =>
              face(context, d, states, i == selectedIndex),
        ),
      ),
    ),
];

void _ignore(int _) {}

// The hairline along a bar, a rail or a side column, as [style] gives it.
Color _navLine(RawStyleOf style, Color own) =>
    style.side?.style == BorderStyle.none
    ? const Color(0x00000000)
    : style.side?.color ?? style.sideColor ?? own;

/// The navigation at the bottom of a phone's screen. Usually take a
/// [CarbonScaffold], which shows it when the window is narrow.
///
/// ```dart
/// CarbonNavigationBar(destinations: places, selectedIndex: at, onDestinationSelected: go)
/// ```
///
/// {@category Shell and navigation}
class CarbonNavigationBar extends StatelessWidget {
  /// A bar with [destinations].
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

  /// The destinations.
  final List<CarbonDestination> destinations;

  /// The index of the current destination.
  final int selectedIndex;

  /// Called with the index of the destination that is pressed.
  final ValueChanged<int> onDestinationSelected;

  /// The style of the bar and its destinations, over
  /// [CarbonThemeData.navigationStyle]. `backgroundColor` and `padding` are the
  /// bar's. `side` and `sideColor` are the line above the bar, and for
  /// [WidgetState.selected] the line on the current destination.
  ///
  /// Doesn't use `maximumSize` and `fixedSize`. Also uses `mouseCursor`.
  final CarbonStyle? style;

  /// The height of a destination.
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
    return RawNavigationGroup(
      mode: RawNavigationMode.bar,
      selectedIndex: selectedIndex,
      count: destinations.length,
      child: strip,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('destinations', destinations.length))
      ..add(IntProperty('selectedIndex', selectedIndex));
  }
}

/// The navigation at the side of a tablet's screen, with an icon and a label
/// for each destination. Usually take a [CarbonScaffold], which shows it from a
/// width of 600.
///
/// ```dart
/// CarbonNavigationRail(destinations: places, selectedIndex: at, onDestinationSelected: go)
/// ```
///
/// {@category Shell and navigation}
class CarbonNavigationRail extends StatelessWidget {
  /// A rail with [destinations].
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

  /// The destinations.
  final List<CarbonDestination> destinations;

  /// The index of the current destination.
  final int selectedIndex;

  /// Called with the index of the destination that is pressed.
  final ValueChanged<int> onDestinationSelected;

  /// A button above the destinations, for the app's main action.
  final Widget? action;

  /// The style of the rail and its destinations, over
  /// [CarbonThemeData.navigationStyle]. `backgroundColor`, `padding` and the
  /// width are the rail's. `side` and `sideColor` are the line beside it, and
  /// for [WidgetState.selected] the line on the current destination.
  ///
  /// Also uses `mouseCursor`.
  final CarbonStyle? style;

  final List<Widget>? _items;

  /// Its width.
  static const double width = 88;

  /// The height of a destination.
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
          (context, d, states, current) => _stackedPlace(
            context,
            d,
            states,
            current,
            itemHeight,
            layers,
            null,
            true,
          ),
          carbonCursor(layers),
        );
    // Carbon's side nav: on the background.
    return RawNavigationGroup(
      mode: RawNavigationMode.rail,
      selectedIndex: selectedIndex,
      count: destinations.length,
      child: CarbonRule(
        color: _navLine(layered, const Color(0x00000000)),
        width: layered.side?.width ?? 1,
        side: CarbonSide.end,
        child: ColoredBox(
          color: layered.backgroundColor ?? theme.colors.background,
          child: RawNavigationSafeArea(
            child: SizedBox(
              width: wide,
              // In a low window, as a phone held sideways, the places scroll.
              child: PrimaryScrollController.none(
                child: RawScrollingBody(
                  expand: true,
                  minChildHeight: itemHeight,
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
                          if (i > 0)
                            const SizedBox(height: CarbonSpacing.spacing02),
                          SizedBox(width: wide, child: k),
                        ],
                      ],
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
}

/// The navigation at the side of a desktop's window. Usually take a
/// [CarbonScaffold], which shows it from a width of 1024.
///
/// ```dart
/// CarbonSideNavigation(destinations: places, selectedIndex: at, onDestinationSelected: go, header: const Text('Shelf'))
/// ```
///
/// {@category Shell and navigation}
class CarbonSideNavigation extends StatelessWidget {
  /// A sidebar with [destinations].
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

  /// The destinations.
  final List<CarbonDestination> destinations;

  /// The index of the current destination.
  final int selectedIndex;

  /// Called with the index of the destination that is pressed.
  final ValueChanged<int> onDestinationSelected;

  /// Something above the destinations, usually the name of the app as a [Text].
  final Widget? header;

  /// A button below the [header], for the app's main action.
  final Widget? action;

  /// Something at the bottom, such as the user's account.
  final Widget? footer;

  /// The style of the sidebar and its destinations, over
  /// [CarbonThemeData.navigationStyle]. `backgroundColor` and the width are the
  /// sidebar's, `padding` is a destination's. `side` and `sideColor` are the
  /// line beside it, and for [WidgetState.selected] the line on the current
  /// destination.
  ///
  /// Also uses `mouseCursor`.
  final CarbonStyle? style;

  final List<Widget>? _items;

  /// Its width.
  static const double width = 256;

  /// The height of a destination.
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
    return RawNavigationGroup(
      mode: RawNavigationMode.sidebar,
      selectedIndex: selectedIndex,
      count: destinations.length,
      child: CarbonRule(
        color: _navLine(layered, const Color(0x00000000)),
        width: layered.side?.width ?? 1,
        side: CarbonSide.end,
        child: ColoredBox(
          color: layered.backgroundColor ?? theme.colors.background,
          child: RawNavigationSafeArea(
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
                                  style: theme.textTheme.headingCompact01
                                      .copyWith(height: 20 / 14),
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
        ),
      ),
    );
  }
}

/// The navigation of an app with its pages: a bar at the bottom of a phone, a
/// rail from a width of 600 and a sidebar from 1024.
///
/// [CarbonScaffold.branches] gives each destination pages of its own, so that
/// people come back to where they were. Use the plain constructor with a
/// router, or to keep the pages yourself.
///
/// ```dart
/// CarbonScaffold.branches(destinations: const [CarbonDestination(icon: CarbonIcon(CarbonIcons.home), label: 'Today'), CarbonDestination(icon: CarbonIcon(CarbonIcons.book), label: 'Books')], selectedIndex: place, onDestinationSelected: (i) => setState(() => place = i), header: const Text('Shelf'), branches: [(context) => const TodayPage(), (context) => const BooksPage()])
/// ```
///
/// {@category Shell and navigation}
class CarbonScaffold extends StatelessWidget {
  /// The navigation around [body].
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

  /// The navigation, with pages of its own for each destination.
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

  /// The kind of navigation for a window of [width].
  static RawNavigationMode modeFor(double width) => width < 600
      ? RawNavigationMode.bar
      : width < 1024
      ? RawNavigationMode.rail
      : RawNavigationMode.sidebar;

  /// The destinations, two to five.
  final List<CarbonDestination> destinations;

  /// The index of the current destination.
  final int selectedIndex;

  /// Called with the index of the destination that is pressed.
  final ValueChanged<int> onDestinationSelected;

  /// The current page; null for [CarbonScaffold.branches].
  final Widget? body;

  /// The first page of each destination; null for the plain constructor.
  final List<WidgetBuilder>? branches;

  /// The navigators of the destinations, to push a page from outside.
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// Where going back leads from the first page of a destination.
  final RawBranchBackBehavior backBehavior;

  /// Whether the bar at the bottom of a phone is hidden while another page is
  /// open.
  final bool hideBarOnPush;

  /// Something above the destinations of the sidebar, usually the name of the
  /// app as a [Text].
  final Widget? header;

  /// A button above the destinations of the rail, for the app's main action.
  final Widget? action;

  /// The same button for the sidebar, where there is room for a label; null
  /// uses [action].
  final Widget? wideAction;

  /// Something at the bottom of the sidebar, such as the user's account.
  final Widget? sideFooter;

  /// Whether the bar at the bottom of a phone shows.
  final bool showNavigation;

  /// Which navigation shows at which width.
  final RawNavigationModeForWidth modeForWidth;

  /// The style of the navigation, over [CarbonThemeData.scaffoldStyle] and
  /// [CarbonThemeData.navigationStyle], as [CarbonNavigationBar.style].
  ///
  /// Also uses `motion`.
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
          width: rail,
          child: _stackedPlace(
            context,
            d,
            details.states,
            current,
            CarbonNavigationRail.itemHeight,
            layers,
            null,
            true,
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
        RawNavigationDestination(
          label: d.semanticLabel ?? d.label,
          icon: carbonIconSlot(d.icon),
        ),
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

/// A page: a [topBar], a [body] that scrolls, and a [footer] for its buttons.
///
/// The body gets the page's margins and at most [maxWidth]. For a long list set
/// [scroll] to false and give it a list view that scrolls itself.
///
/// ```dart
/// CarbonScreen(topBar: const CarbonAppBar(title: Text('Settings')), body: settings)
/// ```
///
/// {@category Shell and navigation}
class CarbonScreen extends StatelessWidget {
  /// A page with [body].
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

  /// The content.
  final Widget body;

  /// The bar at the top, usually a [CarbonAppBar].
  final Widget? topBar;

  /// The buttons of the page, such as "Save". On a phone they stay at the
  /// bottom and fill the width; from a width of 600 they are right below the
  /// content.
  ///
  /// Put two or more in a [Wrap], the main action last:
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

  /// Whether the body scrolls. Otherwise it is as high as the room on the page.
  final bool scroll;

  /// Whether the body goes to the edges of the page, without margins.
  final bool fullBleed;

  /// The greatest width of the body; null uses the style's, or [pageWidth].
  final double? maxWidth;

  /// The scroll controller of the body.
  final ScrollController? scrollController;

  /// Its style, over [CarbonThemeData.screenStyle]. `side` and `sideColor` are
  /// the line above the [footer], `padding` is around the body, and only the
  /// width of `maximumSize` counts.
  ///
  /// Uses only `backgroundColor`, `sideColor`, `side`, `padding` and
  /// `maximumSize`.
  final CarbonStyle? style;

  /// The greatest width of a page's content, unless [maxWidth] is set.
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
                        child: media.size.width < 600
                            ? SizedBox(width: double.infinity, child: foot)
                            : Align(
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
    return RawStatusBarScrollToTop(
      child: ColoredBox(color: surface, child: sheetBody),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('scroll', value: scroll, ifTrue: 'scroll'))
      ..add(FlagProperty('fullBleed', value: fullBleed, ifTrue: 'fullBleed'));
  }
}
