/// Sketch's way round an app: the places in the hand, the current one with
/// a loop drawn round its glyph (a phone's bar, a tablet's rail) or drawn
/// round in a box, twice (a desktop's side column). A top bar holds the
/// page's name in the hand over a pencil line.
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
import 'paper.dart' show SketchPaperKind;
import 'pencil.dart';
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

/// A page's top bar: a back key (or [leading]), the page's [title] in the
/// hand and its [actions], over a pencil line. On a [SketchScreen] its
/// title, its keys and its [bottom] keep to the page's column
/// ([SketchScreen.maxWidth]), so at a desktop's width the keys end where
/// the page's content does; its paper and its line run the page's width.
///
/// ```dart
/// SketchAppBar(title: const Text('Settings'), onBack: () => Navigator.pop(context))
/// ```
///
/// {@category Shell and navigation}
class SketchAppBar extends StatelessWidget {
  /// A top bar.
  const SketchAppBar({
    super.key,
    this.title,
    this.onBack,
    this.leading,
    this.actions = const [],
    this.bottom,
    this.style,
  });

  /// The page's name, in the hand on one line (a [Text] takes the title
  /// style).
  final Widget? title;

  /// Called by the back key; shows one when given.
  final VoidCallback? onBack;

  /// A key at the bar's start, when there is no back key.
  final Widget? leading;

  /// Keys at the bar's end.
  final List<Widget> actions;

  /// A row under the bar (tabs, a search field).
  final Widget? bottom;

  /// Overrides, over [SketchThemeData.appBarStyle]: its paper
  /// ([RawStyle.backgroundColor]), the pencil line along its foot ([RawStyle.side],
  /// else [RawStyle.sideColor]), the title's text ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]), the bar's space ([RawStyle.padding]), its size
  /// ([RawStyle.minimumSize], [RawStyle.maximumSize], [RawStyle.fixedSize];
  /// [height] high at least of its own, 68 from 600 wide) and what stands
  /// under and over it ([RawStyle.backgroundBuilder],
  /// [RawStyle.foregroundBuilder]). `shape`, `borderRadius`, `corners`
  /// and `shadows` don't apply: the bar is the page's top, ruled off.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final SketchStyle? style;

  /// The bar's height on a phone, under the status bar; 68 from 600 wide.
  static const double height = 60;

  /// A back key: an arrow pointing against the reading direction.
  static Widget backKey(BuildContext context, VoidCallback onBack) =>
      SketchIconButton(
        icon: sketchGlyph(context, RawGlyph.back),
        semanticLabel: RawWidgetsLocalizations.of(context).backButtonTooltip,
        onPressed: onBack,
      );

  /// A close key, for a page raised as a sheet.
  static Widget closeKey(BuildContext context, VoidCallback onClose) =>
      SketchIconButton(
        icon: sketchGlyph(context, RawGlyph.close),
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
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.appBarStyle], const {});
    final media = MediaQuery.of(context);
    final wide = media.size.width >= 600;
    final margin = SketchSpacing.pageMargin(media.size.width);
    final start = onBack != null ? backKey(context, onBack!) : leading;
    final column = SketchPageColumn.maybeOf(context);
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
              maxWidth: column == null ? null : column + 2 * margin,
              child: Padding(
                padding:
                    layered.padding(Directionality.of(context)) ??
                    EdgeInsetsDirectional.fromSTEB(
                      start == null ? margin : margin - 8,
                      media.padding.top,
                      actions.isEmpty ? margin : margin - 8,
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

// [child] held to [maxWidth] at the start of the width it is given; all of
// it with no [maxWidth].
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
/// const SketchDestination(icon: SketchIcon(SketchIcons.bookOpen), label: 'Books')
/// ```
///
/// {@category Shell and navigation}
@immutable
class SketchDestination {
  /// A place.
  const SketchDestination({required this.icon, required this.label, this.key});

  /// Its glyph.
  final Widget icon;

  /// Its name.
  final String label;

  /// A key for its item, for a test to find it by.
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

// A place in a bar or a rail: its glyph (a loop drawn round it when it is
// the current place) over its name.
Widget _stackedPlace(
  BuildContext context,
  SketchDestination d,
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
                    _placeWash(c, states),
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
        Flexible(
          child: SketchScribble(
            shown: states.contains(WidgetState.focused),
            seed: sketchSeed(d.label),
            child: FittedBox(
              fit: BoxFit.scaleDown,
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

// The pencil line along a bar, a rail or a side column, as [style] gives it.
Color _navLine(RawStyleOf style, Color own) =>
    style.side?.style == BorderStyle.none
    ? const Color(0x00000000)
    : style.side?.color ?? style.sideColor ?? own;

/// A phone's navigation: the places in a row at the screen's foot, under a
/// pencil line. Most apps want [SketchScaffold], which chooses it by width.
///
/// ```dart
/// SketchNavigationBar(destinations: places, selectedIndex: at, onDestinationSelected: go)
/// ```
///
/// {@category Shell and navigation}
class SketchNavigationBar extends StatelessWidget {
  /// A row of places.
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

  /// The places.
  final List<SketchDestination> destinations;

  /// The current place.
  final int selectedIndex;

  /// Called with the place chosen.
  final ValueChanged<int> onDestinationSelected;

  /// Overrides, over [SketchThemeData.navigationStyle]: the bar's paper
  /// ([RawStyle.backgroundColor]), the pencil line along it ([RawStyle.side], else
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
  final SketchStyle? style;

  /// A place's height.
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
/// pencil line at its end, an [action] key over them.
///
/// ```dart
/// SketchNavigationRail(destinations: places, selectedIndex: at, onDestinationSelected: go)
/// ```
///
/// {@category Shell and navigation}
class SketchNavigationRail extends StatelessWidget {
  /// A rail of places.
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

  /// The places.
  final List<SketchDestination> destinations;

  /// The current place.
  final int selectedIndex;

  /// Called with the place chosen.
  final ValueChanged<int> onDestinationSelected;

  /// A key over the places (a screen's main action).
  final Widget? action;

  /// Overrides, over [SketchThemeData.navigationStyle]: the rail's paper
  /// ([RawStyle.backgroundColor]), the pencil line along it ([RawStyle.side], else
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
  final SketchStyle? style;

  final List<Widget>? _items;

  /// The rail's width.
  static const double width = 88;

  /// A place's height.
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
          (context, d, states, current) =>
              _stackedPlace(context, d, states, current, itemHeight, layers),
          sketchCursor(layers),
        );
    return SketchRule(
      color: _navLine(layered, theme.colors.pencil),
      width: layered.side?.width ?? 1.2,
      side: AxisDirection.right,
      seed: 0x7261,
      child: ColoredBox(
        color: layered.backgroundColor ?? theme.colors.paper,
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
                  const SizedBox(height: SketchSpacing.large),
                ],
                for (final (i, k) in items.indexed) ...[
                  if (i > 0) const SizedBox(height: SketchSpacing.tight),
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

/// A desktop's navigation: a column at the screen's start, a pencil line
/// at its end, a [header] over the places and a [footer] under them; the
/// current place drawn round in a box, twice.
///
/// ```dart
/// SketchSideNavigation(destinations: places, selectedIndex: at, onDestinationSelected: go, header: const Text('Shelf'))
/// ```
///
/// {@category Shell and navigation}
class SketchSideNavigation extends StatelessWidget {
  /// A column of places.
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

  /// The places.
  final List<SketchDestination> destinations;

  /// The current place.
  final int selectedIndex;

  /// Called with the place chosen.
  final ValueChanged<int> onDestinationSelected;

  /// What stands over the places: the app's name, one line. Its text stands
  /// in [SketchTextTheme.headline] unless they say otherwise, in a band as
  /// tall as a desk's [SketchAppBar] with their capitals on its middle, so
  /// the name's baseline is the page title's beside it and `Text('Shelf')`
  /// is enough.
  final Widget? header;

  /// A key under the header (a screen's main action).
  final Widget? action;

  /// What stands at the column's foot.
  final Widget? footer;

  /// Overrides, over [SketchThemeData.navigationStyle]: the column's paper
  /// ([RawStyle.backgroundColor]), the pencil line along it ([RawStyle.side], else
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
  final SketchStyle? style;

  final List<Widget>? _items;

  /// The column's width.
  static const double width = 256;

  /// A place's height.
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
    return SketchRule(
      color: _navLine(layered, theme.colors.pencil),
      width: layered.side?.width ?? 1.2,
      side: AxisDirection.right,
      seed: 0x7369,
      child: ColoredBox(
        color: layered.backgroundColor ?? theme.colors.paper,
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
/// [SketchScaffold.branches] keeps a stack of pages for each place: a page
/// pushed on one keeps the rail or the side column beside it while the
/// phone's bar steps away, and back pops it. [SketchScaffold] stands round
/// the app's own [body] (an `IndexedStack`, a router's shell).
///
/// ```dart
/// SketchScaffold.branches(destinations: const [SketchDestination(icon: SketchIcon(SketchIcons.house), label: 'Today'), SketchDestination(icon: SketchIcon(SketchIcons.bookOpen), label: 'Books')], selectedIndex: place, onDestinationSelected: (i) => setState(() => place = i), header: const Text('Shelf'), branches: [(context) => const TodayPage(), (context) => const BooksPage()])
/// ```
///
/// {@category Shell and navigation}
class SketchScaffold extends StatelessWidget {
  /// The app's places round its own [body].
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

  /// The app's places, each with a stack of pages of its own, starting on
  /// its [branches] page.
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

  /// Sketch's places for a shell [width] wide: the bar under 600, the rail
  /// to 1024, the side column past it.
  static RawNavigationMode modeFor(double width) => width < 600
      ? RawNavigationMode.bar
      : width < 1024
      ? RawNavigationMode.rail
      : RawNavigationMode.sidebar;

  /// The places.
  final List<SketchDestination> destinations;

  /// The current place.
  final int selectedIndex;

  /// Called with the place chosen.
  final ValueChanged<int> onDestinationSelected;

  /// The app's own pages ([SketchScaffold]); null for
  /// [SketchScaffold.branches].
  final Widget? body;

  /// Each place's first page ([SketchScaffold.branches]); null round a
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
  /// `const Text('Shelf')`. Its text stands in [SketchTextTheme.headline]
  /// unless they say otherwise, their baseline on the page's [SketchAppBar]
  /// title beside it ([SketchSideNavigation.header]).
  final Widget? header;

  /// A key over the rail's places (600 to 1024): the main action.
  final Widget? action;

  /// The same action as a key with text, under the side column's header.
  final Widget? wideAction;

  /// The side column's foot.
  final Widget? sideFooter;

  /// Whether a phone's bar stands.
  final bool showNavigation;

  /// How the places show for the shell's width: [modeFor] by default.
  final RawNavigationModeForWidth modeForWidth;

  /// Overrides for its places and the bar, rail or side column they stand
  /// in, over [SketchThemeData.scaffoldStyle] (then
  /// [SketchThemeData.navigationStyle]), as [SketchNavigationBar.style]
  /// reads them; and the spring the shell moves on ([RawStyle.motion]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `shadows` and
  /// `motion`.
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

/// A page on the notebook: its [topBar], its [body] inside the page margin
/// (16 on a phone, 24 on a tablet, 32 on a desktop) and at most [maxWidth]
/// wide on its start edge, scrolling, and a [footer] of keys under a pencil
/// line. A [SketchAppBar] in [topBar] keeps its title and its keys to the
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
/// SketchScreen(topBar: const SketchAppBar(title: Text('Settings')), body: settings)
/// ```
///
/// {@category Shell and navigation}
class SketchScreen extends StatelessWidget {
  /// A page.
  const SketchScreen({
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
  /// Two keys or more go in a [Wrap] that ends them, [SketchSpacing.medium]
  /// apart, and wraps them onto a second line on a narrow window, the main
  /// action last:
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

  /// Whether the body scrolls.
  final bool scroll;

  /// Whether the body runs edge to edge, with no margin.
  final bool fullBleed;

  /// The widest the body stands; null: the style's [RawStyle.maximumSize]
  /// width, else [pageWidth].
  final double? maxWidth;

  /// The body's scroll controller.
  final ScrollController? scrollController;

  /// Overrides, over [SketchThemeData.screenStyle]: the page's paper and
  /// its footer's ([RawStyle.backgroundColor]), the pencil line over the footer
  /// ([RawStyle.side], else [RawStyle.sideColor]), the space round the body
  /// ([RawStyle.padding]; the page margin and its own gaps of its own) and
  /// the widest the body stands ([RawStyle.maximumSize] width). `overlay`,
  /// `shape`, `borderRadius`, `corners`, `shadows`, `foreground` and
  /// `textStyle` don't apply: a page is the paper the parts stand on.
  /// `minimumSize` and `fixedSize` don't apply: a page fills the window.
  ///
  /// Reads only `fill`, `edge`, `side`, `padding` and `maximumSize`.
  final SketchStyle? style;

  /// The widest a page's content stands by default.
  static const double pageWidth = 1040;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final media = MediaQuery.of(context);
    final margin = SketchSpacing.pageMargin(media.size.width);
    final layered = RawStyleOf([style, theme.screenStyle], const {});
    final paper = layered.backgroundColor ?? theme.colors.paper;
    final widest = maxWidth ?? layered.maximumSize?.width ?? pageWidth;
    final topBar = this.topBar;
    final bar = topBar == null || fullBleed
        ? topBar
        : SketchPageColumn(maxWidth: widest, child: topBar);
    final foot = footer;
    // From 600 wide a scrolling page's footer follows its body: right under
    // it while the body is shorter than the window, at the window's foot
    // once it is taller.
    final follows = foot != null && scroll && media.size.width >= 600;
    final top = bar == null ? media.padding.top : 0.0;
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
                          SketchSpacing.regular,
                          room?.right ?? margin,
                          SketchSpacing.regular + media.padding.bottom,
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
    return sheet.isPlain
        ? ColoredBox(color: paper, child: sheetBody)
        : DecoratedBox(
            decoration: sheet.resolve(
              paper: paper,
              line: theme.colors.hairline,
              margin: theme.colors.danger.withValues(
                alpha: theme.colors.danger.a * 0.5,
              ),
            ),
            child: sheetBody,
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
