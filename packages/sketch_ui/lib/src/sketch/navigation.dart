/// Sketch's app bar, navigation bar, rail, side navigation, scaffold and page.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'actions.dart' show SketchButtonGroup, SketchSplitButton;
import 'button.dart';
import 'choices.dart' show SketchSegmentedButton;
import 'feedback.dart' show SketchTag;
import 'icons.dart';
import 'parts/words.dart';
import 'parts/page_column.dart';
import 'parts/styled.dart';
import 'paper.dart' show SketchPaper, SketchPaperKind;
import 'pencil.dart';
import 'popovers.dart' show SketchTooltip;
import 'theme.dart';

// A desk's app bar's height (from 600 wide): the side column's header
// stands in a band as tall, so its words sit on the bar title's line.
const double _deskBarHeight = 68;

// The room a bar's title keeps over and under its line: at the normal text
// size the bar's own height holds it, and a line too tall for that height (a
// reader's larger text, a tall script) grows the bar rather than stand on its
// pencil line.
const EdgeInsets _titleRoom = EdgeInsets.symmetric(
  vertical: SketchSpacing.small,
);

// The clear paper an icon key keeps round its glyph. At a bar's ends it
// stands in the page's margin, so the glyph itself ends where the page does.
const double _clearRound = 8;

// Whether [key] is drawn out to its own edge, as a key with words is: at a
// bar's ends its line stands on the page's margin, with no paper to give.
bool _reachesItsEdge(Widget key) => switch (key) {
  SketchButton(:final isDrawnRound) => isDrawnRound,
  SketchButtonGroup() ||
  SketchSplitButton() ||
  SketchSegmentedButton() ||
  SketchTag() => true,
  SketchTooltip(:final child) => _reachesItsEdge(child),
  _ => false,
};

/// The bar at the top of a page, with its [title], a back button and other
/// [actions].
///
/// ```dart
/// SketchAppBar(title: const Text('Settings'), onBack: () => Navigator.pop(context))
/// ```
///
/// {@category Shell and navigation}
class SketchAppBar extends StatelessWidget {
  /// An app bar with [title].
  const SketchAppBar({
    super.key,
    this.title,
    this.onBack,
    this.leading,
    this.actions = const [],
    this.bottom,
    this.style,
  });

  /// The title of the page, on one line.
  final Widget? title;

  /// Called by the back button; null shows no back button.
  final VoidCallback? onBack;

  /// A widget at the start. Not used with [onBack].
  final Widget? leading;

  /// Buttons at the end.
  final List<Widget> actions;

  /// A widget below the title, such as tabs or a search field.
  final Widget? bottom;

  /// The style; it overrides [SketchThemeData.appBarStyle]. `side` is the line
  /// at the bottom. `shape`, `borderRadius`, `corners` and `shadows` do
  /// nothing.
  ///
  /// Doesn't use `iconColor`, `overlayColor`, `iconSize`, `mouseCursor` and
  /// `motion`.
  final SketchStyle? style;

  /// The height on a phone, without the status bar. From a width of 600 it is
  /// 68.
  static const double height = 60;

  /// The back button, for a bar of your own.
  static Widget backKey(BuildContext context, VoidCallback onBack) =>
      SketchIconButton(
        icon: sketchGlyph(context, RawGlyph.back),
        semanticLabel: RawWidgetsLocalizations.of(context).backButtonTooltip,
        onPressed: onBack,
      );

  /// The close button, for a bar of your own.
  static Widget closeKey(BuildContext context, VoidCallback onClose) =>
      SketchIconButton(
        icon: sketchGlyph(context, RawGlyph.close),
        semanticLabel: RawWidgetsLocalizations.of(context).closeButtonLabel,
        onPressed: onClose,
      );

  /// The button for [leading] that the route needs: back on a page that was
  /// opened from another, close in a sheet, and null on the first page.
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
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.appBarStyle], const {});
    final media = MediaQuery.of(context);
    final wide = media.size.width >= 600;
    final margin = SketchSpacing.pageMargin(media.size.width);
    final start = onBack != null ? backKey(context, onBack!) : leading;
    final page = SketchPageColumn.maybeOf(context);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: sketchLayers(
        layered,
        const {},
        SketchRule(
          color: _navLine(layered, c.pencil),
          width: layered.side?.width ?? 1.2,
          seed: sketchSeed('bar${sketchStringOf(title) ?? ''}'),
          child: ColoredBox(
            color: layered.backgroundColor ?? c.paper,
            child: _OnColumn(
              maxWidth: page == null ? null : page.maxWidth + 2 * margin,
              alignment: page?.alignment,
              child: Padding(
                padding:
                    layered.padding(Directionality.of(context)) ??
                    EdgeInsetsDirectional.fromSTEB(
                      start == null || _reachesItsEdge(start)
                          ? margin
                          : margin - _clearRound,
                      media.padding.top,
                      actions.isEmpty || _reachesItsEdge(actions.last)
                          ? margin
                          : margin - _clearRound,
                      0,
                    ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ConstrainedBox(
                      constraints: sketchConstraints(
                        layered,
                        minHeight: wide ? _deskBarHeight : height,
                      ),
                      child: Row(
                        children: [
                          if (start != null) ...[
                            start,
                            const SizedBox(width: SketchSpacing.small),
                          ],
                          Expanded(
                            child: title == null
                                ? const SizedBox()
                                : Semantics(
                                    header: true,
                                    child: Padding(
                                      padding: _titleRoom,
                                      child: RawCapCenter(
                                        capHeightFactor:
                                            theme.textTheme.handCapHeightFactor,
                                        child: sketchSlotText(
                                          title!,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style:
                                              (wide
                                                      ? theme.textTheme.headline
                                                      : theme.textTheme.title)
                                                  .merge(layered.textStyle)
                                                  .copyWith(
                                                    color:
                                                        layered.foregroundColor,
                                                  ),
                                        ),
                                      ),
                                    ),
                                  ),
                          ),
                          for (final action in actions) ...[
                            const SizedBox(width: SketchSpacing.tight),
                            action,
                          ],
                        ],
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
      ..add(StringProperty('title', sketchStringOf(title), defaultValue: null))
      ..add(FlagProperty('back', value: onBack != null, ifTrue: 'back'))
      ..add(IntProperty('actions', actions.length));
  }
}

// [child] held to [maxWidth] where [alignment] stands in the width it is
// given; all of it with no [maxWidth].
class _OnColumn extends StatelessWidget {
  const _OnColumn({
    required this.maxWidth,
    required this.alignment,
    required this.child,
  });

  final double? maxWidth;
  final AlignmentGeometry? alignment;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final most = maxWidth;
    if (most == null) return child;
    return Align(
      alignment: alignment ?? Alignment.topCenter,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: most),
        child: child,
      ),
    );
  }
}

/// A destination of the app's navigation.
///
/// ```dart
/// const SketchDestination(icon: SketchIcon(SketchIcons.bookOpen), label: 'Books')
/// ```
///
/// {@category Shell and navigation}
@immutable
class SketchDestination {
  /// A destination with [icon] and [label].
  const SketchDestination({required this.icon, required this.label, this.key});

  /// The icon.
  final Widget icon;

  /// Its name.
  final String label;

  /// The key of its button, to find it in a test.
  final Key? key;
}

Color? _placeWash(SketchColors c, Set<WidgetState> states) =>
    states.contains(WidgetState.pressed)
    ? c.pressOverlay
    : states.contains(WidgetState.hovered)
    ? c.hoverOverlay
    : null;

// A place's name in a bar or a rail grows a third at most: five names share
// a phone's width, each staying whole, printing smaller past its width.
TextScaler _placeNameScaler(BuildContext context) =>
    MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3);

// How wide the widest of [places]' names is on one line, the current one's too.
double _widestName(
  BuildContext context,
  List<SketchDestination> places,
  List<RawStyle?> layers,
) {
  final own = SketchTheme.of(context).textTheme.labelSmall;
  return [
    for (final states in const [
      <WidgetState>{},
      {WidgetState.selected},
    ])
      for (final place in places)
        TextPainter.computeWidth(
          text: TextSpan(
            text: place.label,
            style: own.merge(RawStyleOf(layers, states).textStyle),
          ),
          textDirection: Directionality.of(context),
          textScaler: _placeNameScaler(context),
          maxLines: 1,
        ),
  ].fold(0, math.max);
}

// A place in a bar or a rail, one of [among]: its glyph (a loop drawn round it
// when it is the current place) over its name. A mouse lays nothing under
// either.
Widget _stackedPlace(
  BuildContext context,
  SketchDestination d,
  List<SketchDestination> among,
  Set<WidgetState> states,
  bool current,
  double height, [
  List<RawStyle?> layers = const [],
]) {
  final theme = SketchTheme.of(context);
  final c = theme.colors;
  final given = {...states, if (current) WidgetState.selected};
  final layered = RawStyleOf(layers, given);
  final tone = current ? c.accent : c.textMuted;
  final pen = layered.side;
  return SizedBox(
    height: layered.minimumSize?.height ?? height,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 52,
          height: 32,
          child: SketchFrame(
            seed: sketchSeed('place${d.label}'),
            decoration: sketchOutline(
              theme,
              layered,
              SketchDecoration(
                round: true,
                edge: !current
                    ? c.accent.withValues(alpha: 0)
                    : pen?.style == BorderStyle.none
                    ? const Color(0x00000000)
                    : pen?.color ?? layered.sideColor ?? c.accent,
                stroke: pen?.width ?? 1.6,
                overlay:
                    layered.overlayColor?.resolve(given) ??
                    _placeWash(c, states.difference({WidgetState.hovered})),
              ),
              corners: const RawCorners.all(RawCorner.full),
              size: const Size(52, 32),
            ),
            child: Center(
              child: sketchIconAt(
                d.icon,
                size: layered.iconSize ?? 22,
                color: layered.iconColor ?? tone,
              ),
            ),
          ),
        ),
        const SizedBox(height: 2),
        // Where one name is wider than its place all of them are set smaller, as
        // much as the widest needs.
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: _widestName(context, among, layers),
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: SketchScribble(
                  shown: states.contains(WidgetState.focused),
                  seed: sketchSeed(d.label),
                  child: Text(
                    d.label,
                    maxLines: 1,
                    textAlign: TextAlign.center,
                    textScaler: _placeNameScaler(context),
                    style: theme.textTheme.labelSmall
                        .merge(layered.textStyle)
                        .copyWith(color: layered.foregroundColor ?? tone),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

// A place in the side column: its glyph and its name in a row, drawn round
// in a box, twice, when it is the current place.
Widget _rowPlace(
  BuildContext context,
  SketchDestination d,
  Set<WidgetState> states,
  bool current, [
  List<RawStyle?> layers = const [],
]) {
  final theme = SketchTheme.of(context);
  final c = theme.colors;
  final given = {...states, if (current) WidgetState.selected};
  final layered = RawStyleOf(layers, given);
  final pen = layered.side;
  return ConstrainedBox(
    constraints: BoxConstraints(
      minHeight: layered.minimumSize?.height ?? SketchSideNavigation.itemHeight,
    ),
    child: SketchFrame(
      seed: sketchSeed('side${d.label}'),
      decoration: sketchOutline(
        theme,
        layered,
        SketchDecoration(
          fill: current ? SketchColors.mix(c.accent, 0.09, c.surface) : null,
          edge: !current
              ? null
              : pen?.style == BorderStyle.none
              ? const Color(0x00000000)
              : pen?.color ?? layered.sideColor ?? c.pencil,
          emphasis: current ? 1 : 0,
          stroke: pen?.width ?? theme.stroke,
          overlay:
              layered.overlayColor?.resolve(given) ?? _placeWash(c, states),
          radii: theme.radiiFor(
            const RawCorners.all(RawCorner.small),
            const Size(232, 42),
          ),
        ),
        corners: const RawCorners.all(RawCorner.small),
        size: const Size(232, 42),
      ),
      child: Padding(
        padding: sketchPadding(
          layered,
          context,
          const EdgeInsets.symmetric(horizontal: SketchSpacing.medium),
        ),
        child: Row(
          children: [
            sketchIconAt(
              d.icon,
              size: layered.iconSize ?? 20,
              color: layered.iconColor ?? (current ? c.accent : c.textMuted),
            ),
            const SizedBox(width: SketchSpacing.medium),
            Flexible(
              child: SketchScribble(
                shown: states.contains(WidgetState.focused),
                seed: sketchSeed(d.label),
                child: RawCapCenter(
                  capHeightFactor: theme.textTheme.handCapHeightFactor,
                  child: Text(
                    d.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.label
                        .merge(layered.textStyle)
                        .copyWith(
                          color:
                              layered.foregroundColor ??
                              (current ? c.text : c.textMuted),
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

List<Widget> _ownItems(
  List<SketchDestination> destinations,
  int selectedIndex,
  ValueChanged<int> onSelected,
  Widget Function(BuildContext, SketchDestination, Set<WidgetState>, bool)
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
          semanticLabel: d.label,
          excludeSemantics: true,
          builder: (context, states, _) =>
              face(context, d, states, i == selectedIndex),
        ),
      ),
    ),
];

void _ignore(int _) {}

// The pencil line along a bar, a rail or a side column, as [style] gives it.
Color _navLine(RawStyleOf style, Color own) =>
    style.side?.style == BorderStyle.none
    ? const Color(0x00000000)
    : style.side?.color ?? style.sideColor ?? own;

/// A bar with the app's destinations, for the bottom of a phone. Most apps use
/// a [SketchScaffold], which shows a bar, a rail or a side navigation by the
/// width of the window.
///
/// ```dart
/// SketchNavigationBar(destinations: places, selectedIndex: at, onDestinationSelected: go)
/// ```
///
/// {@category Shell and navigation}
class SketchNavigationBar extends StatelessWidget {
  /// A bar with [destinations].
  const SketchNavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.style,
  }) : _items = null;

  const SketchNavigationBar._shell(List<Widget> this._items, {this.style})
    : destinations = const [],
      selectedIndex = 0,
      onDestinationSelected = _ignore;

  final List<Widget>? _items;

  /// The destinations, in order.
  final List<SketchDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the pressed destination.
  final ValueChanged<int> onDestinationSelected;

  /// The style; it overrides [SketchThemeData.navigationStyle]. `side` is the
  /// line above the bar and, for [WidgetState.selected], the line round the
  /// icon of the selected destination. `maximumSize` and `fixedSize` do
  /// nothing.
  ///
  /// Doesn't use `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final SketchStyle? style;

  /// The height of a destination.
  static const double itemHeight = 64;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final layers = [style, theme.navigationStyle];
    final layered = RawStyleOf(layers, const {});
    final media = MediaQuery.of(context);
    final room = layered.padding(Directionality.of(context));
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
              destinations,
              states,
              current,
              itemHeight,
              layers,
            ),
          ),
          sketchCursor(layers),
        );
    final Widget strip = SketchRule(
      color: _navLine(layered, theme.colors.pencil),
      width: layered.side?.width ?? 1.2,
      side: AxisDirection.up,
      seed: 0x6261,
      child: ColoredBox(
        color: layered.backgroundColor ?? theme.colors.paper,
        child: Padding(
          padding: room == null
              ? EdgeInsets.fromLTRB(
                  SketchSpacing.small,
                  SketchSpacing.small,
                  SketchSpacing.small,
                  SketchSpacing.small + media.padding.bottom,
                )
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

/// A narrow column with the app's destinations, for the side of a tablet.
///
/// ```dart
/// SketchNavigationRail(destinations: places, selectedIndex: at, onDestinationSelected: go)
/// ```
///
/// {@category Shell and navigation}
class SketchNavigationRail extends StatelessWidget {
  /// A rail with [destinations].
  const SketchNavigationRail({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.action,
    this.style,
  }) : _items = null;

  const SketchNavigationRail._shell(
    List<Widget> this._items, {
    this.action,
    this.style,
  }) : destinations = const [],
       selectedIndex = 0,
       onDestinationSelected = _ignore;

  /// The destinations, in order.
  final List<SketchDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the pressed destination.
  final ValueChanged<int> onDestinationSelected;

  /// A button above the destinations, for the app's main action.
  final Widget? action;

  /// The style; it overrides [SketchThemeData.navigationStyle]. `side` is the
  /// line beside the rail and, for [WidgetState.selected], the line round the
  /// icon of the selected destination. `fixedSize` sets the width, which is
  /// [width] by default.
  ///
  /// Doesn't use `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final SketchStyle? style;

  final List<Widget>? _items;

  /// The rail's width.
  static const double width = 88;

  /// The height of a destination.
  static const double itemHeight = 64;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final media = MediaQuery.of(context);
    final layers = [style, theme.navigationStyle];
    final layered = RawStyleOf(layers, const {});
    final wide = sketchControlSize(
      layered,
      const Size(width, 0),
      least: false,
    ).width;
    final room =
        layered.padding(Directionality.of(context)) ??
        const EdgeInsets.symmetric(vertical: SketchSpacing.regular);
    final items =
        _items ??
        _ownItems(
          destinations,
          selectedIndex,
          onDestinationSelected,
          (context, d, states, current) => _stackedPlace(
            context,
            d,
            destinations,
            states,
            current,
            itemHeight,
            layers,
          ),
          sketchCursor(layers),
        );
    return RawNavigationGroup(
      mode: RawNavigationMode.rail,
      selectedIndex: selectedIndex,
      count: destinations.length,
      child: SketchRule(
        color: _navLine(layered, theme.colors.pencil),
        width: layered.side?.width ?? 1.2,
        side: AxisDirection.right,
        seed: 0x7261,
        child: ColoredBox(
          color: layered.backgroundColor ?? theme.colors.paper,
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
                          const SizedBox(height: SketchSpacing.large),
                        ],
                        for (final (i, k) in items.indexed) ...[
                          if (i > 0)
                            const SizedBox(height: SketchSpacing.tight),
                          SizedBox(width: wide - 12, child: k),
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

/// A wide column with the app's destinations, for the side of a desktop window.
///
/// ```dart
/// SketchSideNavigation(destinations: places, selectedIndex: at, onDestinationSelected: go, header: const Text('Shelf'))
/// ```
///
/// {@category Shell and navigation}
class SketchSideNavigation extends StatelessWidget {
  /// A side navigation with [destinations].
  const SketchSideNavigation({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.header,
    this.action,
    this.footer,
    this.style,
  }) : _items = null;

  const SketchSideNavigation._shell(
    List<Widget> this._items, {
    this.header,
    this.action,
    this.footer,
    this.style,
  }) : destinations = const [],
       selectedIndex = 0,
       onDestinationSelected = _ignore;

  /// The destinations, in order.
  final List<SketchDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the pressed destination.
  final ValueChanged<int> onDestinationSelected;

  /// The app's name or logo at the top, on one line, such as `Text('Shelf')`.
  final Widget? header;

  /// A button below the [header], for the app's main action.
  final Widget? action;

  /// A widget at the bottom, such as the user's account.
  final Widget? footer;

  /// The style; it overrides [SketchThemeData.navigationStyle]. `side` is the
  /// line beside the column and, for [WidgetState.selected], the line round the
  /// selected destination. `fixedSize` sets the width, which is [width] by
  /// default, and `padding` is the space inside each destination.
  ///
  /// Doesn't use `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final SketchStyle? style;

  final List<Widget>? _items;

  /// The width.
  static const double width = 256;

  /// The height of a destination.
  static const double itemHeight = 42;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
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
          sketchCursor(layers),
        );
    return RawNavigationGroup(
      mode: RawNavigationMode.sidebar,
      selectedIndex: selectedIndex,
      count: destinations.length,
      child: SketchRule(
        color: _navLine(layered, theme.colors.pencil),
        width: layered.side?.width ?? 1.2,
        side: AxisDirection.right,
        seed: 0x7369,
        child: ColoredBox(
          color: layered.backgroundColor ?? theme.colors.paper,
          child: RawNavigationSafeArea(
            child: SizedBox(
              width: sketchControlSize(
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
                  final places = Padding(
                    padding: EdgeInsets.fromLTRB(
                      SketchSpacing.medium,
                      media.padding.top +
                          (header == null ? SketchSpacing.large : 0),
                      SketchSpacing.medium,
                      0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (header != null)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(
                              start: SketchSpacing.medium,
                              bottom: SketchSpacing.regular,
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
                                  style: theme.textTheme.headline,
                                  child: Padding(
                                    padding: _titleRoom,
                                    child: RawCapCenter(
                                      capHeightFactor:
                                          theme.textTheme.handCapHeightFactor,
                                      child: header!,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        if (action != null) ...[
                          action!,
                          const SizedBox(height: SketchSpacing.large),
                        ],
                        for (final (i, k) in items.indexed) ...[
                          if (i > 0)
                            const SizedBox(height: SketchSpacing.tight + 2),
                          k,
                        ],
                      ],
                    ),
                  );
                  final foot = Padding(
                    padding: EdgeInsets.fromLTRB(
                      SketchSpacing.medium,
                      0,
                      SketchSpacing.medium,
                      media.padding.bottom + SketchSpacing.regular,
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

/// The frame of an app: its navigation with the page beside or above it. The
/// navigation follows the width of the window: a [SketchNavigationBar] below
/// 600, a [SketchNavigationRail] below 1024 and a [SketchSideNavigation] from
/// there on.
///
/// [SketchScaffold.branches] keeps a stack of pages for each destination.
/// [SketchScaffold] shows a [body] of your own, such as an `IndexedStack` or
/// the page of a router.
///
/// ```dart
/// SketchScaffold.branches(destinations: const [SketchDestination(icon: SketchIcon(SketchIcons.house), label: 'Today'), SketchDestination(icon: SketchIcon(SketchIcons.bookOpen), label: 'Books')], selectedIndex: place, onDestinationSelected: (i) => setState(() => place = i), header: const Text('Shelf'), branches: [(context) => const TodayPage(), (context) => const BooksPage()])
/// ```
///
/// {@category Shell and navigation}
class SketchScaffold extends StatelessWidget {
  /// The navigation with your own [body].
  const SketchScaffold({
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
    this.modeForWidth = SketchScaffold.modeFor,
    this.style,
  }) : branches = null,
       navigatorKeys = null,
       backBehavior = RawBranchBackBehavior.firstDestination,
       hideBarOnPush = false;

  /// The navigation with a navigator for each destination, which begins with
  /// its page in [branches]. A page opened there keeps the rail or the side
  /// navigation beside it.
  const SketchScaffold.branches({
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
    this.modeForWidth = SketchScaffold.modeFor,
    this.style,
  }) : body = null;

  /// A bar below a width of 600, a rail below 1024 and a side navigation from
  /// there on.
  static RawNavigationMode modeFor(double width) => width < 600
      ? RawNavigationMode.bar
      : width < 1024
      ? RawNavigationMode.rail
      : RawNavigationMode.sidebar;

  /// The destinations, in order.
  final List<SketchDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the pressed destination.
  final ValueChanged<int> onDestinationSelected;

  /// The content; null with [SketchScaffold.branches].
  final Widget? body;

  /// The first page of each destination; null with a [body].
  final List<WidgetBuilder>? branches;

  /// Keys for the navigators, to open a page from outside; null uses its own.
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// Where going back leads from the first page of a destination.
  final RawBranchBackBehavior backBehavior;

  /// Whether the bar of a phone is hidden while a page is open over the first
  /// page of a destination.
  final bool hideBarOnPush;

  /// The app's name or logo at the top of the side navigation, on one line,
  /// such as `Text('Shelf')`.
  final Widget? header;

  /// A button for the app's main action, above the destinations in the rail and
  /// the side navigation. The bar doesn't show it.
  final Widget? action;

  /// The same button for the side navigation, where there is space for a label;
  /// null uses [action].
  final Widget? wideAction;

  /// A widget at the bottom of the side navigation, such as the user's account.
  final Widget? sideFooter;

  /// Whether the bar of a phone shows. A rail and a side navigation always
  /// show.
  final bool showNavigation;

  /// Chooses a bar, a rail or a side navigation for a width; [modeFor] by
  /// default.
  final RawNavigationModeForWidth modeForWidth;

  /// The style; it overrides [SketchThemeData.scaffoldStyle] and
  /// [SketchThemeData.navigationStyle]. It is for the bar, the rail and the
  /// side navigation, as [SketchNavigationBar.style].
  ///
  /// Doesn't use `mouseCursor`, `backgroundBuilder` and `foregroundBuilder`.
  final SketchStyle? style;

  // The scaffold's own style over its theme slot, for the places' parts to
  // lay over navigationStyle.
  SketchStyle? _own(SketchThemeData theme) =>
      style?.merge(theme.scaffoldStyle) ?? theme.scaffoldStyle;

  Widget _destination(
    BuildContext context,
    RawNavigationDestination _,
    RawDestinationDetails details,
  ) {
    final d = destinations[details.index];
    final current = details.index == selectedIndex;
    final theme = SketchTheme.of(context);
    final layers = [style, theme.scaffoldStyle, theme.navigationStyle];
    final rail = sketchControlSize(
      RawStyleOf(layers, const {}),
      const Size(SketchNavigationRail.width, 0),
      least: false,
    ).width;
    return KeyedSubtree(
      key: d.key,
      child: switch (details.mode) {
        RawNavigationMode.bar => RawTapTargetPadding(
          child: _stackedPlace(
            context,
            d,
            destinations,
            details.states,
            current,
            SketchNavigationBar.itemHeight,
            layers,
          ),
        ),
        RawNavigationMode.rail || RawNavigationMode.top => SizedBox(
          width: rail - 12,
          child: _stackedPlace(
            context,
            d,
            destinations,
            details.states,
            current,
            SketchNavigationRail.itemHeight,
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
    final own = _own(SketchTheme.of(context));
    return switch (details.mode) {
      RawNavigationMode.bar => SketchNavigationBar._shell(
        details.destinations,
        style: own,
      ),
      RawNavigationMode.rail ||
      RawNavigationMode.top => SketchNavigationRail._shell(
        details.destinations,
        action: action,
        style: own,
      ),
      RawNavigationMode.sidebar => SketchSideNavigation._shell(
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
    final theme = SketchTheme.of(context);
    final spring =
        sketchSpring(
          RawStyleOf([
            style,
            theme.scaffoldStyle,
            theme.navigationStyle,
          ], const {}),
        ) ??
        SketchMotion.of(context).panelSpring;
    final destinations = [
      for (final d in this.destinations)
        RawNavigationDestination(label: d.label, icon: sketchIconSlot(d.icon)),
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

/// A page with a [topBar], a [body] that scrolls and a [footer] for buttons. In
/// a wide window the content is in the middle, at most [maxWidth] wide.
///
/// On a phone the footer is fixed at the bottom. From a width of 600 it follows
/// the body, and stays at the bottom of the window when the body is higher than
/// that.
///
/// ```dart
/// SketchScreen(topBar: const SketchAppBar(title: Text('Settings')), body: settings)
/// ```
///
/// {@category Shell and navigation}
class SketchScreen extends StatelessWidget {
  /// A page with [body].
  const SketchScreen({
    super.key,
    required this.body,
    this.topBar,
    this.footer,
    this.scroll = true,
    this.fullBleed = false,
    this.maxWidth,
    this.alignment = Alignment.topCenter,
    this.scrollController,
    this.style,
  });

  /// The page's content.
  final Widget body;

  /// The bar at the top, usually a [SketchAppBar].
  final Widget? topBar;

  /// Buttons at the bottom, such as Save. On a phone a single button is as wide
  /// as the page. Put several in a [Wrap], the main one last:
  ///
  /// ```dart
  /// SketchScreen(
  ///   body: settings,
  ///   footer: Wrap(
  ///     alignment: WrapAlignment.end,
  ///     spacing: SketchSpacing.medium,
  ///     runSpacing: SketchSpacing.small,
  ///     children: [
  ///       SketchButton(isDestructiveAction: true, onPressed: remove, child: const Text('Delete')),
  ///       SketchButton.primary(onPressed: edit, child: const Text('Edit')),
  ///     ],
  ///   ),
  /// )
  /// ```
  final Widget? footer;

  /// Whether the page scrolls. If false, [body] gets the height that is left
  /// and can scroll by itself.
  final bool scroll;

  /// Whether [body] fills the width, without the margins of the page.
  final bool fullBleed;

  /// The largest width of the content; null uses the style's, or else
  /// [pageWidth].
  final double? maxWidth;

  /// Where the content is in a window that is wider than it; in the middle by
  /// default.
  final AlignmentGeometry alignment;

  /// The scroll controller of the page. Not used if [scroll] is false.
  final ScrollController? scrollController;

  /// The style; it overrides [SketchThemeData.screenStyle]. `side` is the line
  /// above the [footer], and `maximumSize` sets the width of the content.
  ///
  /// Uses only `backgroundColor`, `sideColor`, `side`, `padding` and
  /// `maximumSize`.
  final SketchStyle? style;

  /// The largest width of a page's content, by default.
  static const double pageWidth = 1040;

  @override
  Widget build(BuildContext context) =>
      RawStatusBarScrollToTop(child: _page(context));

  Widget _page(BuildContext context) {
    final theme = SketchTheme.of(context);
    final media = MediaQuery.of(context);
    final margin = SketchSpacing.pageMargin(media.size.width);
    final layered = RawStyleOf([style, theme.screenStyle], const {});
    final paper = layered.backgroundColor ?? theme.colors.paper;
    final widest = maxWidth ?? layered.maximumSize?.width ?? pageWidth;
    final topBar = this.topBar;
    final foot = footer;
    // From 600 wide a scrolling page's footer follows its body: right under
    // it while the body is shorter than the window, at the window's foot
    // once it is taller.
    final follows = foot != null && scroll && media.size.width >= 600;
    final top = topBar == null ? media.padding.top : 0.0;
    final bottom = foot == null ? media.padding.bottom : 0.0;
    final room = layered.padding(Directionality.of(context));
    // The sheet (SketchThemeData.paper). A ruled sheet's margin line stands
    // clear of the body, as words start past a notebook's margin: the body
    // starts a gap past it.
    final sheet = theme.paper;
    final ruled = sheet.kind == SketchPaperKind.ruled ? sheet.margin : null;
    final start = ruled == null
        ? margin
        : math.max(margin, ruled + SketchSpacing.medium);
    // The bar, the body and the footer stand on one column, as wide for all.
    final column = room == null ? widest + (start - margin) : widest;
    final bar = topBar == null || fullBleed
        ? topBar
        : SketchPageColumn(
            maxWidth: column,
            alignment: alignment,
            child: topBar,
          );
    final Widget page = fullBleed
        ? body
        : Padding(
            padding: room == null
                ? EdgeInsetsDirectional.fromSTEB(
                    start,
                    SketchSpacing.large + top,
                    margin,
                    (scroll ? SketchSpacing.huge : SketchSpacing.large) +
                        bottom,
                  )
                : room + EdgeInsets.only(top: top, bottom: bottom),
            child: body,
          );
    final Widget held = fullBleed
        ? page
        : Align(
            alignment: alignment,
            heightFactor: scroll ? 1 : null,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: column + (room?.horizontal ?? 2 * margin),
              ),
              child: page,
            ),
          );
    final Widget content = scroll
        ? SingleChildScrollView(
            controller: scrollController,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: held,
          )
        : held;
    // The sheet stands still behind a scrolling page, as a pad on a desk
    // does.
    final Widget sheetBody = Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ?bar,
          if (follows) Flexible(child: content) else Expanded(child: content),
          // The foot, a pencil line along its top. A toast stands above
          // it, as a Scaffold keeps a snackbar above its footer buttons.
          if (foot != null)
            RawToasterKeepClear(
              child: SketchRule(
                color: _navLine(layered, theme.colors.pencil),
                width: layered.side?.width ?? 1.2,
                side: AxisDirection.up,
                seed: 0x666f,
                child: ColoredBox(
                  color: paper,
                  child: Align(
                    alignment: alignment,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: fullBleed
                            ? double.infinity
                            : column + (room?.horizontal ?? 2 * margin),
                      ),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          room?.left ?? margin,
                          SketchSpacing.regular,
                          room?.right ?? margin,
                          SketchSpacing.regular + media.padding.bottom,
                        ),
                        // One key is as wide as the page on a phone, in the
                        // thumb's reach, and as wide as it is on a wider one.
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
    if (sheet.isPlain) return ColoredBox(color: paper, child: sheetBody);
    Widget on(SketchPaper sheet) => DecoratedBox(
      decoration: sheet.resolve(
        paper: paper,
        line: theme.colors.hairline,
        margin: theme.colors.danger.withValues(
          alpha: theme.colors.danger.a * 0.5,
        ),
      ),
      child: sheetBody,
    );
    if (ruled == null || fullBleed) return on(sheet);
    // The margin line is the words': it stands before the column wherever
    // that stands in the window.
    return LayoutBuilder(
      builder: (context, window) {
        final direction = Directionality.of(context);
        final x = alignment.resolve(direction).x;
        final spare = math.max(
          0.0,
          window.maxWidth - column - (room?.horizontal ?? 2 * margin),
        );
        return on(
          SketchPaper.ruled(
            gap: sheet.gap,
            margin:
                ruled +
                spare * (1 + (direction == TextDirection.ltr ? x : -x)) / 2,
            lineWidth: sheet.lineWidth,
            color: sheet.color,
            lineColor: sheet.lineColor,
            marginColor: sheet.marginColor,
          ),
        );
      },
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
