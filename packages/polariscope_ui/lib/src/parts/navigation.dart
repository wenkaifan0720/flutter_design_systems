import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../icons.dart';
import '../material/item.dart';
import '../material/moulding.dart';
import '../material/relief.dart';
import '../material/selection.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import '../theme/style.dart';
import 'button.dart';
import 'groups.dart' show PolariscopeButtonGroup, PolariscopeSplitButton;
import 'overlays.dart' show PolariscopeTooltip;
import 'choices.dart';
import 'common.dart';
import 'field.dart';
import 'route_theme.dart';
import 'turned_light.dart';

// An app bar's band, as tall as a bar with keys; a sidebar's name stands in
// one as tall.
const double _barHeight = 48;

// Whether [key] is drawn out to its own edge, as a key with words is: at the
// bar's end it stands on the page's margin. A sign alone, and words without a
// ground, keep clear room round themselves, which stands in the margin.
bool _reachesItsEdge(Widget key) => switch (key) {
  PolariscopeButton(:final isDrawnRound) => isDrawnRound,
  PolariscopeButtonGroup() || PolariscopeSplitButton() => true,
  PolariscopeTooltip(:final child) => _reachesItsEdge(child),
  _ => false,
};

/// The bar at the top of a page, with its [title] and [actions].
///
/// It has a back button by itself when there is a page to go back to.
///
/// ```dart
/// PolariscopeAppBar(
///   title: const Text('Tasks'),
///   actions: [
///     PolariscopeIconButton(
///       icon: const PolariscopeIcon(PolariscopeIcons.search),
///       semanticLabel: 'Search',
///       onPressed: () {},
///     ),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class PolariscopeAppBar extends StatelessWidget {
  /// A bar with [title].
  const PolariscopeAppBar({
    super.key,
    this.title,
    this.leading,
    this.actions = const [],
    this.automaticallyImplyLeading = true,
    this.titleSpacing = 20,
    this.style,
  });

  /// The title of the page.
  final Widget? title;

  /// Something before the title, in place of the back button.
  final Widget? leading;

  /// The buttons at the end.
  final List<Widget> actions;

  /// Whether it has a back button when there is a page to go back to.
  final bool automaticallyImplyLeading;

  /// The space before the title when nothing is before it.
  final double titleSpacing;

  /// Its style, over [PolariscopeThemeData.appBarStyle].
  ///
  /// Uses `foregroundColor` and `textStyle`, and [PolariscopeBands] and
  /// [PolariscopeEffects].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    PolariscopeTheme.of(context).appBarStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final l = RawWidgetsLocalizations.of(context);
    final back =
        leading ??
        (automaticallyImplyLeading && (ModalRoute.canPopOf(context) ?? false)
            ? PolariscopeIconButton(
                flat: true,
                icon: const PolariscopeIcon(PolariscopeIcons.back),
                semanticLabel: l.backButtonTooltip,
                onPressed: () => Navigator.maybePop(context),
              )
            : null);
    final name = title;
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        back == null ? titleSpacing : 8,
        8 + MediaQuery.paddingOf(context).top,
        actions.isNotEmpty && _reachesItsEdge(actions.last) ? titleSpacing : 12,
        8,
      ),
      child: ConstrainedBox(
        // As tall as a bar with keys, so a root page's bar and a pushed
        // page's are one height.
        constraints: const BoxConstraints(minHeight: _barHeight),
        child: Row(
          children: [
            if (back != null) ...[
              leading == null ? back : AppContent.orWords(back),
              const Gap(6),
            ],
            Expanded(
              child: name == null
                  ? const SizedBox.shrink()
                  : Semantics(
                      header: true,
                      child: relieved(
                        name,
                        theme.textTheme.title.copyWith(color: c.ink),
                        maxLines: 1,
                      ),
                    ),
            ),
            for (final action in actions) ...[
              const Gap(4),
              AppContent(child: action),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('actions', actions.length))
      ..add(
        FlagProperty(
          'automaticallyImplyLeading',
          value: automaticallyImplyLeading,
          ifFalse: 'no implied back key',
        ),
      )
      ..add(DoubleProperty('titleSpacing', titleSpacing, defaultValue: 20));
  }
}

/// The panel of a navigation bar or rail, with its destinations.
class _Plate extends StatelessWidget {
  const _Plate({
    required this.places,
    required this.selected,
    required this.vertical,
    required this.extent,
    required this.focused,
    this.rows = false,
  });

  final List<Widget> places;
  final int selected;
  final bool vertical;

  /// Whether the destinations are the rows of a sidebar.
  final bool rows;

  /// The height of a destination in a column, or of the panel in a row.
  final double extent;

  /// The destination that has the keyboard focus, or null.
  final int? focused;

  static const double pad = 6;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final radius = cornerOf(theme, 22);
    final n = places.length;
    return LayoutBuilder(
      builder: (context, constraints) {
        final rtl = Directionality.of(context) == TextDirection.rtl;
        final w = constraints.maxWidth;
        final iw = vertical ? w - 2 * pad : (w - 2 * pad) / n;
        Rect at(int i) => vertical
            ? Rect.fromLTWH(pad, pad + i * extent, iw, extent)
            : Rect.fromLTWH(
                pad + (rtl ? (n - 1 - i) : i) * iw,
                pad,
                iw,
                extent - 2 * pad,
              );
        final f = focused;
        return SizedBox(
          height: vertical ? n * extent + 2 * pad : extent,
          child: Moulding(
            hoverLoads: rows,
            mould: Mould(ground: c.plate, radius: radius, plate: true),
            focused: f != null,
            focusBox: f == null ? null : at(f),
            child: SelectionSlide(
              rect: selected >= 0 && selected < n ? at(selected) : null,
              print: SelectionPrint(
                radius: math.max(0, radius - pad),
                inset: 0,
              ),
              child: Padding(
                padding: const EdgeInsets.all(pad),
                child: vertical
                    ? Column(
                        children: [
                          for (final (i, p) in places.indexed)
                            SizedBox(
                              height: extent,
                              child: PrintPlace(rect: at(i), child: p),
                            ),
                        ],
                      )
                    : Row(
                        children: [
                          for (final (i, p) in places.indexed)
                            Expanded(
                              child: PrintPlace(rect: at(i), child: p),
                            ),
                        ],
                      ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// How much a destination grows with the text size.
double _growth(BuildContext context, double size, double factor) =>
    (MediaQuery.textScalerOf(context).scale(size) - size) * factor;

/// The content of a destination: its icon with its label below, or beside it
/// when [wide].
Widget _placeFace(
  BuildContext context,
  PolariscopeDestination d, {
  required List<PolariscopeDestination> among,
  required bool current,
  required bool wide,
  bool enabled = true,
  bool focused = false,
}) {
  final theme = PolariscopeTheme.of(context);
  final c = theme.colors;
  final ink = !enabled
      ? c.inkFaint
      : current
      ? c.onKey
      : (wide ? c.ink : c.inkSoft);
  // A sidebar's names keep one weight: the print marks the current place,
  // and a heavier name would need more room than its neighbours (German's
  // 'Zeiterfassung' lost its end at 150% text). A rail's small names shrink
  // to fit, so the current one may stand heavier on the key ink.
  final weight = FontVariation.weight(current && !wide ? 620 : 520);
  Widget face = wide
      ? Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              IconTheme.merge(
                data: IconThemeData(
                  color: current || !enabled ? ink : c.inkSoft,
                  size: 20,
                ),
                child: d.icon,
              ),
              const Gap(12),
              Expanded(
                child: ReliefText(
                  d.label,
                  style: theme.textTheme.body.copyWith(
                    color: ink,
                    fontVariations: [weight],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        )
      : Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconTheme.merge(
              data: IconThemeData(
                color: ink,
                size: 22,
                applyTextScaling: false,
              ),
              child: d.icon,
            ),
            const SizedBox(height: 3),
            // Where a name is wider than its place all of them shrink, each being
            // as wide as the longest, and it keeps clear of the place's sides: its halo (the
            // print's colour) would spill past the print onto the plate.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: widestLabel(
                      context,
                      [for (final one in among) one.label],
                      theme.textTheme.caption.copyWith(
                        fontVariations: const [FontVariation.weight(620)],
                      ),
                      0,
                    ),
                  ),
                  child: ReliefText(
                    d.label,
                    style: theme.textTheme.caption.copyWith(
                      color: ink,
                      fontVariations: [weight],
                    ),
                    maxLines: 1,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ],
        );
  if (current) {
    face = Relief(ground: c.key, printed: true, child: face);
  } else if (focused) {
    face = Relief(
      ground: Moulding.focusedItemGround(context, c.plate),
      child: face,
    );
  }
  return SizedBox.expand(child: face);
}

/// The height of a destination in a rail.
double _railExtent(BuildContext context, bool wide) {
  final t = PolariscopeTheme.of(context).textTheme;
  return wide
      ? 44 + _growth(context, t.body.fontSize ?? 15, 1.3)
      : 62 + _growth(context, t.caption.fontSize ?? 12, 1.4);
}

/// The navigation at the side of a tablet or a desktop, with an icon and a
/// label for each destination.
///
/// With [extended] the labels are beside the icons, as in a sidebar.
///
/// ```dart
/// PolariscopeNavigationRail(
///   extended: true,
///   destinations: const [
///     PolariscopeDestination(
///       icon: PolariscopeIcon(PolariscopeIcons.home),
///       label: 'Today',
///     ),
///     PolariscopeDestination(
///       icon: PolariscopeIcon(PolariscopeIcons.list),
///       label: 'Tasks',
///     ),
///   ],
///   selectedIndex: place,
///   onDestinationSelected: (i) => setState(() => place = i),
/// )
/// ```
///
/// {@category Navigation}
class PolariscopeNavigationRail extends StatefulWidget {
  /// A rail with [destinations].
  const PolariscopeNavigationRail({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.extended = false,
    this.header,
    this.action,
    this.footer,
    this.style,
  });

  /// The destinations, in order.
  final List<PolariscopeDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the pressed destination; null disables all of
  /// them.
  final ValueChanged<int>? onDestinationSelected;

  /// Whether the labels are beside the icons, as in a sidebar.
  final bool extended;

  /// Something above the destinations, such as the name of the app.
  final Widget? header;

  /// Something between [header] and the destinations, such as a button for the
  /// app's main action.
  final Widget? action;

  /// Something at the bottom, such as an account.
  final Widget? footer;

  /// Its style, over [PolariscopeThemeData.navigationStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor` and `textStyle`, and
  /// [PolariscopeBands] and [PolariscopeEffects].
  ///
  /// `backgroundColor` for [WidgetState.selected] is the colour of the selected
  /// destination.
  final PolariscopeStyle? style;

  @override
  State<PolariscopeNavigationRail> createState() => _RailState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('destinations', destinations.length))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(FlagProperty('extended', value: extended, ifTrue: 'extended'));
  }
}

class _RailState extends State<PolariscopeNavigationRail> {
  int? _focused;
  final Set<int> _seen = {};

  // Each place reports its own focus as it changes: only a place whose state
  // changed rebuilds, so no one place sees them all.
  void _focus(int i, bool has) {
    if (has == _seen.contains(i)) return;
    has ? _seen.add(i) : _seen.remove(i);
    afterFrame(this, () => _seen.firstOrNull != _focused, () {
      setState(() => _focused = _seen.firstOrNull);
    });
  }

  @override
  Widget build(BuildContext context) => RawNavigationGroup(
    mode: widget.extended ? RawNavigationMode.sidebar : RawNavigationMode.rail,
    selectedIndex: widget.selectedIndex,
    count: widget.destinations.length,
    child: dressed(
      context,
      [widget.style, PolariscopeTheme.of(context).navigationStyle],
      _build,
      ground: DressedGround.plate,
      oneInk: true,
    ),
  );

  Widget _build(BuildContext context) {
    final n = widget.destinations.length;
    final choose = widget.onDestinationSelected;
    final places = [
      for (var i = 0; i < n; i++)
        RawNavigationItem(
          index: i,
          child: RawButton(
            onPressed: choose == null ? null : () => choose(i),
            selected: i == widget.selectedIndex,
            semanticSelected: i == widget.selectedIndex,
            semanticLabel:
                widget.destinations[i].semanticLabel ??
                widget.destinations[i].label,
            excludeSemantics: true,
            builder: (context, states, _) {
              _focus(i, focusedIn(states));
              return PrintedItem(
                selected: i == widget.selectedIndex,
                builder: (context, printed) => _placeFace(
                  context,
                  widget.destinations[i],
                  among: widget.destinations,
                  current: printed,
                  focused: focusedIn(states),
                  wide: widget.extended,
                  enabled: choose != null,
                ),
              );
            },
          ),
        ),
    ];
    return _RailColumn(
      wide: widget.extended,
      header: widget.header,
      action: widget.action,
      footer: widget.footer,
      plate: FocusWithin(
        builder: (context, keyboard) => _Plate(
          places: places,
          selected: widget.selectedIndex,
          vertical: true,
          rows: widget.extended,
          extent: _railExtent(context, widget.extended),
          focused: keyboard ? _focused : null,
        ),
      ),
    );
  }
}

/// The column of a rail or a sidebar.
class _RailColumn extends StatelessWidget {
  const _RailColumn({
    required this.wide,
    required this.plate,
    this.header,
    this.action,
    this.footer,
  });

  final bool wide;
  final Widget plate;
  final Widget? header;
  final Widget? action;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final top = MediaQuery.paddingOf(context).top;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final head = header;
    // A sidebar widens with the text, so a name and its footer keep their
    // words on one line at large text (248 at 100%, 304 at 200%), never past
    // the screen less a strip of the page to press on; a narrow rail's names
    // shrink to fit instead.
    final grow = (MediaQuery.textScalerOf(context).scale(16) / 16).clamp(
      1.0,
      2.0,
    );
    return RawNavigationSafeArea(
      child: SizedBox(
        width: wide
            ? math.min(
                248 + 56 * (grow - 1),
                math.max(0, MediaQuery.widthOf(context) - 56),
              )
            : 92,
        child: Padding(
          // A name at the head starts where an app bar's band does.
          padding: EdgeInsets.fromLTRB(
            12,
            (head != null ? 8 : 12) + top,
            12,
            12 + bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (head != null)
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(8, 0, 8, 8),
                  // The app's name in a band as tall as an app bar's, on its
                  // middle as the bar's title is: it reads on one line with
                  // the page's title beside it.
                  child: SizedBox(
                    height: _barHeight,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: DefaultTextStyle.merge(
                        style: theme.textTheme.title.copyWith(
                          color: theme.colors.ink,
                        ),
                        child: AppContent.orWords(head),
                      ),
                    ),
                  ),
                ),
              if (action != null) ...[
                wide
                    ? AppContent(child: action!)
                    : Center(child: AppContent(child: action!)),
                const SizedBox(height: 12),
              ],
              Expanded(
                child: SingleChildScrollView(primary: false, child: plate),
              ),
              if (footer != null) AppContent.orWords(footer!),
            ],
          ),
        ),
      ),
    );
  }
}

/// An app's navigation around its pages: a bar at the bottom on a phone, a rail
/// at the side on a tablet and a sidebar on a desktop.
///
/// With [PolariscopeScaffold.branches] each destination keeps its own pages
/// open.
///
/// While a phone's keyboard is open, the page ends above it. The bar stays
/// where it is, behind the keyboard.
///
/// ```dart
/// PolariscopeScaffold(
///   destinations: const [
///     PolariscopeDestination(
///       icon: PolariscopeIcon(PolariscopeIcons.home),
///       label: 'Today',
///     ),
///     PolariscopeDestination(
///       icon: PolariscopeIcon(PolariscopeIcons.list),
///       label: 'Tasks',
///     ),
///   ],
///   selectedIndex: place,
///   onDestinationSelected: (i) => setState(() => place = i),
///   body: pages[place],
/// )
/// ```
///
/// {@category Navigation}
class PolariscopeScaffold extends StatefulWidget {
  /// Navigation around [body].
  const PolariscopeScaffold({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required Widget this.body,
    this.header,
    this.action,
    this.footer,
    this.showNavigation = true,
    this.modeForWidth = PolariscopeScaffold.modeFor,
    this.style,
  }) : branches = null,
       navigatorKeys = null,
       backBehavior = RawBranchBackBehavior.firstDestination;

  /// Navigation in which each destination keeps its own pages open. [branches]
  /// builds the first page of each.
  const PolariscopeScaffold.branches({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required List<WidgetBuilder> this.branches,
    this.navigatorKeys,
    this.backBehavior = RawBranchBackBehavior.firstDestination,
    this.header,
    this.action,
    this.footer,
    this.showNavigation = true,
    this.modeForWidth = PolariscopeScaffold.modeFor,
    this.style,
  }) : body = null;

  /// The navigation for a window of [width]: a bar below 600, a rail below
  /// 1024, and a sidebar from there on.
  static RawNavigationMode modeFor(double width) => width < 600
      ? RawNavigationMode.bar
      : width < 1024
      ? RawNavigationMode.rail
      : RawNavigationMode.sidebar;

  /// The destinations, in order.
  final List<PolariscopeDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the pressed destination.
  final ValueChanged<int> onDestinationSelected;

  /// The page's content.
  final Widget? body;

  /// Builds the first page of each destination.
  final List<WidgetBuilder>? branches;

  /// A key for the navigator of each destination, to open pages from outside
  /// it.
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// Where going back leads from the first page of a destination.
  final RawBranchBackBehavior backBehavior;

  /// Something above the destinations, such as the name of the app. Only a
  /// sidebar shows it.
  final Widget? header;

  /// The app's main action, above the destinations. A rail and a sidebar show
  /// it, the bar doesn't.
  final Widget? action;

  /// Something at the bottom, such as an account. Only a sidebar shows it.
  final Widget? footer;

  /// Whether the navigation is shown.
  final bool showNavigation;

  /// The kind of navigation for a width of the window; [modeFor] unless you set
  /// it.
  final RawNavigationModeForWidth modeForWidth;

  /// The style of the navigation, over [PolariscopeThemeData.scaffoldStyle] and
  /// [PolariscopeThemeData.navigationStyle].
  ///
  /// Uses the same as [PolariscopeNavigationRail.style]. The pages don't
  /// change.
  final PolariscopeStyle? style;

  @override
  State<PolariscopeScaffold> createState() => _ScaffoldState();
}

class _ScaffoldState extends State<PolariscopeScaffold> {
  int? _focused;
  final Set<int> _seen = {};

  Widget _destination(
    BuildContext context,
    RawNavigationDestination _,
    RawDestinationDetails details,
  ) {
    final i = details.index;
    final has = focusedIn(details.states);
    if (has != _seen.contains(i)) {
      has ? _seen.add(i) : _seen.remove(i);
      afterFrame(this, () => _seen.firstOrNull != _focused, () {
        setState(() => _focused = _seen.firstOrNull);
      });
    }
    return _placeFace(
      context,
      widget.destinations[i],
      among: widget.destinations,
      current: i == widget.selectedIndex,
      wide: details.mode == RawNavigationMode.sidebar,
      enabled: !disabledIn(details.states),
      focused: has,
    );
  }

  // The navigation alone wears the style: the pages are the app's.
  Widget _navigation(BuildContext context, RawNavigationDetails details) =>
      dressed(
        context,
        [
          widget.style,
          PolariscopeTheme.of(context).scaffoldStyle,
          PolariscopeTheme.of(context).navigationStyle,
        ],
        (context) => _places(context, details),
        ground: DressedGround.plate,
        oneInk: true,
      );

  Widget _places(BuildContext context, RawNavigationDetails details) {
    final theme = PolariscopeTheme.of(context);
    final keyboard =
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    final focused = keyboard ? _focused : null;
    switch (details.mode) {
      case RawNavigationMode.bar:
        final size = theme.textTheme.caption.fontSize ?? 12;
        return Padding(
          padding: EdgeInsets.fromLTRB(
            12,
            0,
            12,
            math.max(12, MediaQuery.paddingOf(context).bottom),
          ),
          child: _Plate(
            places: details.destinations,
            selected: details.selectedIndex,
            vertical: false,
            extent: 66 + _growth(context, size, 1.4),
            focused: focused,
          ),
        );
      case RawNavigationMode.rail:
      case RawNavigationMode.top:
      case RawNavigationMode.sidebar:
        final wide = details.mode == RawNavigationMode.sidebar;
        return _RailColumn(
          wide: wide,
          header: wide ? widget.header : null,
          action: widget.action,
          footer: wide ? widget.footer : null,
          plate: _Plate(
            places: details.destinations,
            selected: details.selectedIndex,
            vertical: true,
            rows: wide,
            extent: _railExtent(context, wide),
            focused: focused,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final places = [
      for (final d in widget.destinations)
        RawNavigationDestination(
          label: d.semanticLabel ?? d.label,
          icon: d.icon,
        ),
    ];
    final pages = widget.branches;
    if (pages != null) {
      return RawAdaptiveShell.branches(
        resizeToAvoidBottomInset: true,
        modeForWidth: widget.modeForWidth,
        showNavigation: widget.showNavigation,
        backBehavior: widget.backBehavior,
        navigatorKeys: widget.navigatorKeys,
        destinations: places,
        selectedIndex: widget.selectedIndex,
        onDestinationSelected: widget.onDestinationSelected,
        destinationBuilder: _destination,
        navigationBuilder: _navigation,
        extendBody: true,
        branches: pages,
      );
    }
    return RawAdaptiveShell(
      resizeToAvoidBottomInset: true,
      modeForWidth: widget.modeForWidth,
      showNavigation: widget.showNavigation,
      destinations: places,
      selectedIndex: widget.selectedIndex,
      onDestinationSelected: widget.onDestinationSelected,
      destinationBuilder: _destination,
      navigationBuilder: _navigation,
      extendBody: true,
      body: widget.body!,
    );
  }
}

/// A page in a [PolariscopeBreadcrumb].
///
/// {@category Navigation}
@immutable
class PolariscopeCrumb {
  /// A page with [label].
  const PolariscopeCrumb({required this.label, this.onPressed});

  /// The label.
  final String label;

  /// Called when pressed; null for the current page, which is no link.
  final VoidCallback? onPressed;
}

/// The path from the first page to the current one, with a link to each page.
///
/// ```dart
/// PolariscopeBreadcrumb(
///   crumbs: [
///     PolariscopeCrumb(label: 'Projects', onPressed: () {}),
///     const PolariscopeCrumb(label: 'Field guide'),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class PolariscopeBreadcrumb extends StatelessWidget {
  /// A breadcrumb with [crumbs].
  const PolariscopeBreadcrumb({
    super.key,
    required this.crumbs,
    this.semanticLabel,
    this.style,
  });

  /// The pages, from the top one to the current one.
  final List<PolariscopeCrumb> crumbs;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [PolariscopeThemeData.breadcrumbStyle].
  ///
  /// Uses `foregroundColor` and `textStyle`, and [PolariscopeBands] and
  /// [PolariscopeEffects].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    PolariscopeTheme.of(context).breadcrumbStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    return Semantics(
      container: true,
      label: semanticLabel,
      explicitChildNodes: true,
      child: RawTapTargetScope(
        // An arrow stands as far from a short step as from a long one.
        targets: RawTapTargets.of(context).inLine,
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          runSpacing: 4,
          children: [
            for (final (i, crumb) in crumbs.indexed) ...[
              if (i > 0)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: IgnorePointer(
                    child: ExcludeSemantics(
                      child: PolariscopeIcon(
                        PolariscopeIcons.chevronEnd,
                        size: 16,
                        color: c.inkFaint,
                      ),
                    ),
                  ),
                ),
              if (i == crumbs.length - 1 || crumb.onPressed == null)
                Semantics(
                  // The current page, as aria-current marks it.
                  selected: i == crumbs.length - 1,
                  // As far from the chevrons as a crumb's words.
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: relieved(
                      Text(crumb.label),
                      theme.textTheme.body.copyWith(
                        color: c.ink,
                        fontVariations: const [FontVariation.weight(600)],
                      ),
                      maxLines: 1,
                    ),
                  ),
                )
              else
                RawButton(
                  onPressed: crumb.onPressed,
                  semanticLabel: crumb.label,
                  excludeSemantics: true,
                  role: RawButtonRole.link,
                  // A crumb is a piece of the plastic round its words, as a
                  // link is: loaded under the pointer, and underlined.
                  builder: (context, states, _) => RawTapTargetPadding(
                    child: MouldedItem(
                      states: states,
                      radius: cornerOf(PolariscopeTheme.of(context), 6),
                      inset: 0,
                      child: _Underlined(
                        label: crumb.label,
                        lit:
                            states.contains(WidgetState.hovered) ||
                            pressedIn(states) ||
                            focusedIn(states),
                        style: theme.textTheme.body.copyWith(color: c.inkSoft),
                      ),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The text of a link, underlined while the pointer, a finger or the focus is
/// on it.
class _Underlined extends StatelessWidget {
  const _Underlined({
    required this.label,
    required this.lit,
    required this.style,
  });

  final String label;
  final bool lit;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => Padding(
    // The crumb's plastic keeps clear of its words.
    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
    child: relieved(
      Text(label),
      style.copyWith(
        decoration: lit ? TextDecoration.underline : TextDecoration.none,
        decorationColor: style.color,
      ),
      maxLines: 1,
    ),
  );
}

/// Buttons for the pages of a long list, and for the previous and the next one.
///
/// Without space for all pages it leaves some out.
///
/// ```dart
/// PolariscopePagination(
///   page: page,
///   count: 12,
///   onChanged: (p) => setState(() => page = p),
/// )
/// ```
///
/// {@category Navigation}
class PolariscopePagination extends StatelessWidget {
  /// Buttons for [count] pages.
  const PolariscopePagination({
    super.key,
    required this.page,
    required this.count,
    required this.onChanged,
    this.semanticLabel,
    this.style,
  });

  /// The current page; the first is 0.
  final int page;

  /// How many pages there are.
  final int count;

  /// Called with the page to open; null disables it.
  final ValueChanged<int>? onChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [PolariscopeThemeData.paginationStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor` and `textStyle`, and
  /// [PolariscopeBands] and [PolariscopeEffects].
  ///
  /// `backgroundColor` is the colour of the current page.
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, PolariscopeTheme.of(context).paginationStyle],
    _build,
    oneInk: true,
  );

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    // A page key hugs its number, 10 px either side, 40 at least; figures
    // are tabular, so the last page's number is the widest.
    final figures = theme.textTheme.label.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final words = RawWidgetsLocalizations.of(context);
    final widest = TextPainter(
      text: TextSpan(text: words.formatDecimal(count), style: figures),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final key = math.max(40.0, widest.width + 20);
    widest.dispose();
    return LayoutBuilder(
      builder: (context, constraints) => RawPagination(
        page: page,
        count: count,
        onChanged: onChanged,
        semanticLabel: semanticLabel,
        window: _windowFor(constraints.maxWidth, key, page, count),
        itemBuilder: (context, details) {
          final on = details.current;
          final off = disabledIn(details.states);
          if (details.item.isGap) {
            return SizedBox(
              width: _kFold,
              height: 40,
              child: Center(
                child: ReliefText(
                  '…',
                  style: theme.textTheme.body.copyWith(color: c.inkSoft),
                ),
              ),
            );
          }
          final label = Text(
            words.formatDecimal(details.item.first + 1),
            style: figures.copyWith(
              color: off ? c.inkFaint : (on ? c.onKey : c.ink),
            ),
          );
          return ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            child: Moulding(
              kind: PolariscopePagination,
              mould: Mould(
                ground: groundOf(context),
                radius: cornerOf(PolariscopeTheme.of(context), 12),
                annealed: off,
                print: on ? MouldPrint(color: c.key) : null,
              ),
              pressed: pressedIn(details.states),
              focused: focusedIn(details.states),
              enabled: !off,
              child: Relief(
                ground: on ? c.key : groundOf(context),
                printed: on,
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: relieved(label, label.style!),
                  ),
                ),
              ),
            ),
          );
        },
        stepBuilder: (context, details) {
          final off = disabledIn(details.states);
          return SizedBox.square(
            dimension: 40,
            child: Moulding(
              kind: PolariscopePagination,
              mould: Mould(
                ground: groundOf(context),
                radius: roundEnd(PolariscopeTheme.of(context), 20),
                annealed: off,
              ),
              pressed: pressedIn(details.states),
              focused: focusedIn(details.states),
              enabled: !off,
              child: Center(
                child: PolariscopeIcon(
                  details.step == RawPageStep.next
                      ? PolariscopeIcons.chevronEnd
                      : PolariscopeIcons.chevronStart,
                  size: 18,
                  color: off ? c.inkFaint : c.ink,
                  applyTextScaling: false,
                ),
              ),
            ),
          );
        },
        layoutBuilder: (context, parts) => Row(
          mainAxisSize: MainAxisSize.min,
          spacing: _kPageGap,
          children: [?parts.previous, ...parts.items, ?parts.next],
        ),
      ),
    );
  }

  /// The most pages that fit in [width], with buttons [key] wide.
  static RawPageWindow _windowFor(
    double width,
    double key,
    int page,
    int count,
  ) {
    const windows = [
      RawPageWindow(),
      RawPageWindow(siblings: 0),
      RawPageWindow(siblings: 0, boundaries: 0),
      // The arrows and the current page alone.
      RawPageWindow.from(_currentOnly),
    ];
    if (!width.isFinite) return windows.first;
    for (final window in windows) {
      final items = window.itemsFor(page, count);
      var row = 2 * 40 + (items.length + 1) * _kPageGap;
      for (final item in items) {
        row += item.isGap ? _kFold : key;
      }
      if (row <= width) return window;
    }
    return windows.last;
  }
}

const double _kPageGap = 6;

/// The width of the dots for pages that are left out.
const double _kFold = 32;

List<RawPageItem> _currentOnly(int page, int count) => [
  if (count > 0) RawPageItem.page(page),
];

/// The steps of a task, with those that are done, the current one and those to
/// come.
///
/// ```dart
/// const PolariscopeStepProgress(
///   steps: ['Details', 'Team', 'Review'],
///   current: 1,
/// )
/// ```
///
/// {@category Navigation}
class PolariscopeStepProgress extends StatelessWidget {
  /// Progress through [steps], at step [current], counted from 0.
  const PolariscopeStepProgress({
    super.key,
    required this.steps,
    required this.current,
    this.style,
  });

  /// The names of the steps, in order.
  final List<String> steps;

  /// The index of the current step; the length of [steps] when all are done.
  final int current;

  /// Its style, over [PolariscopeThemeData.stepProgressStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor` and `textStyle`, and
  /// [PolariscopeBands] and [PolariscopeEffects].
  ///
  /// `backgroundColor` is the colour of the steps that are done.
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    PolariscopeTheme.of(context).stepProgressStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final n = steps.length;
    final l = RawWidgetsLocalizations.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    Widget disc(int i) => Moulding(
      kind: PolariscopeStepProgress,
      mould: Mould(
        ground: groundOf(context),
        radius: 14,
        print: i < current ? MouldPrint(color: c.key) : null,
      ),
      child: Center(
        child: i < current
            ? Relief(
                ground: c.key,
                printed: true,
                child: PolariscopeIcon(
                  PolariscopeIcons.check,
                  size: 15,
                  color: c.onKey,
                  applyTextScaling: false,
                ),
              )
            : i == current
            // Under way: a dot printed in the key ink.
            ? SizedBox.square(
                dimension: 9,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.key,
                    shape: BoxShape.circle,
                  ),
                ),
              )
            : ReliefText(
                RawWidgetsLocalizations.of(context).formatDecimal(i + 1),
                style: theme.textTheme.caption.copyWith(color: c.inkSoft),
              ),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: SizedBox(
            height: 28,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                // Each disc stands over the middle of its step's column.
                double x(int i) {
                  final a = (i + 0.5) * w / n;
                  return rtl ? w - a : a;
                }

                return Stack(
                  children: [
                    for (var i = 0; i + 1 < n; i++)
                      Positioned(
                        left: (rtl ? x(i + 1) : x(i)) + 19,
                        width: math.max(0, (x(i + 1) - x(i)).abs() - 38),
                        top: 10,
                        height: 8,
                        child: _Link(done: i < current),
                      ),
                    for (var i = 0; i < n; i++)
                      Positioned(
                        left: x(i) - 14,
                        top: 0,
                        width: 28,
                        height: 28,
                        child: disc(i),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < n; i++)
              Expanded(
                child: RawValueSemantics(
                  label: steps[i],
                  value: i < current ? l.doneButtonLabel : null,
                  selected: i == current,
                  hint: l.positionLabel(i + 1, n),
                  excludeSemantics: true,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ReliefText(
                      steps[i],
                      style: theme.textTheme.small.copyWith(
                        color: i <= current ? c.ink : c.inkSoft,
                        fontVariations: [
                          FontVariation.weight(i == current ? 620 : 500),
                        ],
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// The line between two steps.
class _Link extends StatelessWidget {
  const _Link({required this.done});

  final bool done;

  @override
  Widget build(BuildContext context) {
    final c = PolariscopeTheme.of(context).colors;
    return Moulding(
      mould: Mould(
        ground: groundOf(context),
        radius: 4,
        print: done ? MouldPrint(color: c.key) : null,
      ),
    );
  }
}

/// A command of a [PolariscopeCommandPalette].
///
/// {@category Navigation}
@immutable
class PolariscopeCommand {
  /// A command with [label].
  const PolariscopeCommand({
    required this.label,
    this.onPressed,
    this.icon,
    this.group,
    this.keywords = const [],
    this.shortcut,
  });

  /// The label.
  final String label;

  /// Called when the command is chosen; null disables it.
  final VoidCallback? onPressed;

  /// An icon before the label.
  final Widget? icon;

  /// The heading it is listed under.
  final String? group;

  /// Other words that find it.
  final List<String> keywords;

  /// The keyboard shortcut to show at the end. It doesn't create the shortcut.
  final String? shortcut;

  RawCommand _raw() => RawCommand(
    label: label,
    leading: icon,
    onPressed: onPressed,
    group: group,
    keywords: keywords,
    shortcut: shortcut,
    enabled: onPressed != null,
  );
}

/// A search field over a list of commands, in groups.
///
/// The arrow keys move through them and Enter runs one. Open it with
/// [showPolariscopeCommandPalette].
///
/// {@category Navigation}
class PolariscopeCommandPalette extends StatelessWidget {
  /// A palette of [commands].
  const PolariscopeCommandPalette({
    super.key,
    required this.commands,
    this.hintText,
    this.onSelected,
    this.style,
  });

  /// The commands.
  final List<PolariscopeCommand> commands;

  /// Shown while the field is empty; "Search" in the app's language when null.
  final String? hintText;

  /// Called with the chosen command. When null, the command calls its own
  /// [PolariscopeCommand.onPressed].
  final ValueChanged<PolariscopeCommand>? onSelected;

  /// Its style, over [PolariscopeThemeData.commandPaletteStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `textStyle` and `borderRadius`,
  /// and [PolariscopeBands] and [PolariscopeEffects].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, PolariscopeTheme.of(context).commandPaletteStyle],
    _build,
    ground: DressedGround.plate,
  );

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final raws = [for (final command in commands) command._raw()];
    final chosen = onSelected;
    return Moulding(
      mould: Mould(ground: c.raised, radius: theme.shapes.plate, plate: true),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: RawCommandPalette(
            commands: raws,
            autofocus: true,
            focusedByKeysOnly: true,
            maxHeight: 360,
            onSelected: chosen == null
                ? null
                : (r) => chosen(commands[raws.indexOf(r)]),
            fieldBuilder: (context, field) => PolariscopeTextField(
              controller: field.controller,
              focusNode: field.focusNode,
              hintText:
                  hintText ??
                  RawWidgetsLocalizations.of(context).searchFieldLabel,
              leading: const PolariscopeIcon(PolariscopeIcons.search),
              onEditingComplete: field.submit,
            ),
            groupBuilder: (context, group) => Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(10, 12, 10, 4),
              child: ReliefText(
                upperCaseFor(group, Localizations.maybeLocaleOf(context)),
                semanticsLabel: group,
                style: theme.textTheme.caption.copyWith(
                  color: c.inkSoft,
                  letterSpacing: 0.8,
                ),
              ),
            ),
            itemBuilder: (context, command, states) => PolariscopeMenuItem(
              label: command.label,
              states: states,
              icon: command.leading,
              shortcut: command.shortcut,
            ),
            emptyBuilder: (context) => Padding(
              padding: const EdgeInsets.all(16),
              child: ReliefText(
                RawWidgetsLocalizations.of(context).noResultsLabel,
                style: theme.textTheme.body.copyWith(color: c.inkSoft),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens a [PolariscopeCommandPalette] with [commands] over the page.
///
/// Escape or a press outside closes it. The chosen command runs after it has
/// closed.
///
/// {@category Navigation}
Future<void> showPolariscopeCommandPalette(
  BuildContext context, {
  required List<PolariscopeCommand> commands,
  String? hintText,
}) async {
  final theme = PolariscopeTheme.of(context);
  final reduce = rawReduceMotionOf(context);
  final dressed = polariscopeRouteTheme(context);
  final chosen = await Navigator.of(context, rootNavigator: true)
      .push<PolariscopeCommand>(
        PolariscopeModalRoute<PolariscopeCommand>(
          semanticLabel: RawWidgetsLocalizations.of(context)
              .commandPaletteLabel,
          barrierColor: theme.colors.scrim,
          builder: (context, details) {
            Widget palette = PolariscopeCommandPalette(
              commands: commands,
              hintText: hintText,
              onSelected: (c) => Navigator.of(context).pop(c),
            );
            if (!reduce) {
              palette = OpeningPane(
                animation: details.animation,
                from: const Offset(0, -0.04),
                child: palette,
              );
            }
            return dressed(
              RawAboveKeyboard(
                child: SafeArea(
                  child: RawSteadyAlign(
                    alignment: const Alignment(0, -0.6),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: palette,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      );
  chosen?.onPressed?.call();
}
