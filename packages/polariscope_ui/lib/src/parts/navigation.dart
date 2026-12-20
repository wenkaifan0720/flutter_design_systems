import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons.dart';
import '../material/item.dart';
import '../material/moulding.dart';
import '../material/relief.dart';
import '../material/selection.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'choices.dart';
import 'common.dart';
import 'field.dart';

// An app bar's band, as tall as a bar with keys; a sidebar's name stands in
// one as tall.
const double _barHeight = 48;

/// A page's bar on the stage: a way back at its start, the page's [title]
/// and its [actions] at its end. It is no part of its own: the page's
/// words and keys stand on the stage.
///
/// On a pushed page the way back is a back key unless [leading] stands
/// there or [automaticallyImplyLeading] is false.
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
  /// A bar titled [title].
  const PolariscopeAppBar({
    super.key,
    this.title,
    this.leading,
    this.actions = const [],
    this.automaticallyImplyLeading = true,
    this.titleSpacing = 20,
  });

  /// The page's name, one line.
  final Widget? title;

  /// What stands at the start, over the back key.
  final Widget? leading;

  /// The page's keys, at the end.
  final List<Widget> actions;

  /// Whether a pushed page gets a back key when [leading] is null.
  final bool automaticallyImplyLeading;

  /// The space before the title when nothing stands at the start: a page's
  /// own margin, so its name lines up with the page under it.
  final double titleSpacing;

  @override
  Widget build(BuildContext context) {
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
        12,
        8,
      ),
      child: ConstrainedBox(
        // As tall as a bar with keys, so a root page's bar and a pushed
        // page's are one height.
        constraints: const BoxConstraints(minHeight: _barHeight),
        child: Row(
          children: [
            if (back != null) ...[back, const Gap(6)],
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
            for (final action in actions) ...[const Gap(4), action],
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

/// The plate a navigation bar or rail is moulded as: its places in a row or
/// a column, the current one printed in the key ink and sliding to the next.
class _Plate extends StatelessWidget {
  const _Plate({
    required this.places,
    required this.selected,
    required this.vertical,
    required this.extent,
    required this.focused,
  });

  final List<Widget> places;
  final int selected;
  final bool vertical;

  /// A place's height in a column; the plate's height in a row.
  final double extent;

  /// The place keyboard focus is on, or null.
  final int? focused;

  static const double radius = 22;
  static const double pad = 6;

  @override
  Widget build(BuildContext context) {
    final c = PolariscopeTheme.of(context).colors;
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
            mould: Mould(ground: c.plate, radius: radius, plate: true),
            focused: f != null,
            focusBox: f == null ? null : at(f),
            child: Stack(
              children: [
                if (selected >= 0 && selected < n)
                  SelectionSlide(
                    rect: at(selected),
                    builder: (context, rect) => rect == null
                        ? const SizedBox.shrink()
                        : Positioned.fromRect(
                            rect: rect,
                            child: const SelectionPrint(
                              radius: radius - pad,
                              inset: 0,
                            ),
                          ),
                  ),
                Padding(
                  padding: const EdgeInsets.all(pad),
                  child: vertical
                      ? Column(
                          children: [
                            for (final p in places)
                              SizedBox(height: extent, child: p),
                          ],
                        )
                      : Row(
                          children: [
                            for (final p in places) Expanded(child: p),
                          ],
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// How much taller a place grows with the text, over its height at 100%.
double _growth(BuildContext context, double size, double factor) =>
    (MediaQuery.textScalerOf(context).scale(size) - size) * factor;

/// One place's face: its icon over its name in a bar or a narrow rail, or
/// beside it in a wide rail.
Widget _placeFace(
  BuildContext context,
  PolariscopeDestination d, {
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
            // A name wider than its place shrinks to fit it rather than lose
            // its end, and keeps clear of the place's sides: its halo (the
            // print's colour) would spill past the print onto the plate.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: ReliefText(
                  d.label,
                  style: theme.textTheme.caption.copyWith(
                    color: ink,
                    fontVariations: [weight],
                  ),
                  maxLines: 1,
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

/// A place's height in a rail: icon over name when narrow, one line when
/// [wide]; both grow with the text.
double _railExtent(BuildContext context, bool wide) {
  final t = PolariscopeTheme.of(context).textTheme;
  return wide
      ? 44 + _growth(context, t.body.fontSize ?? 15, 1.3)
      : 62 + _growth(context, t.caption.fontSize ?? 12, 1.4);
}

/// The app's places down its side, on a tablet or a desktop: a plate of
/// places with the current one printed in the key ink, its icon over its
/// name, or beside it when [extended] (a sidebar). [header] stands above
/// the plate, [action] between them and [footer] at the foot.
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
  /// A rail of [destinations] showing [selectedIndex].
  const PolariscopeNavigationRail({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.extended = false,
    this.header,
    this.action,
    this.footer,
  });

  /// The places, top to bottom.
  final List<PolariscopeDestination> destinations;

  /// The current place.
  final int selectedIndex;

  /// Called with the place chosen; null disables the rail.
  final ValueChanged<int>? onDestinationSelected;

  /// Whether names stand beside the icons (a sidebar), rather than under
  /// them.
  final bool extended;

  /// Above the places: the app's name.
  final Widget? header;

  /// Between the header and the places: the page's main action.
  final Widget? action;

  /// At the foot.
  final Widget? footer;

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
  Widget build(BuildContext context) {
    final n = widget.destinations.length;
    final choose = widget.onDestinationSelected;
    final places = [
      for (var i = 0; i < n; i++)
        RawButton(
          onPressed: choose == null ? null : () => choose(i),
          selected: i == widget.selectedIndex,
          semanticSelected: i == widget.selectedIndex,
          semanticLabel: widget.destinations[i].label,
          excludeSemantics: true,
          builder: (context, states, _) {
            _focus(i, focusedIn(states));
            return _placeFace(
              context,
              widget.destinations[i],
              current: i == widget.selectedIndex,
              focused: focusedIn(states),
              wide: widget.extended,
              enabled: choose != null,
            );
          },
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
          extent: _railExtent(context, widget.extended),
          focused: keyboard ? _focused : null,
        ),
      ),
    );
  }
}

/// A rail's column: header, action, the plate of places, the footer at the
/// foot.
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
    // words on one line at large text (248 at 100%, 304 at 200%); a narrow
    // rail's names shrink to fit instead.
    final grow = (MediaQuery.textScalerOf(context).scale(16) / 16).clamp(
      1.0,
      2.0,
    );
    return SizedBox(
      width: wide ? 248 + 56 * (grow - 1) : 92,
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
                      child: head,
                    ),
                  ),
                ),
              ),
            if (action != null) ...[
              wide ? action! : Center(child: action),
              const SizedBox(height: 12),
            ],
            Expanded(child: SingleChildScrollView(child: plate)),
            ?footer,
          ],
        ),
      ),
    );
  }
}

/// An app's frame: its places in a navigation bar on a phone, a rail on a
/// tablet and a sidebar on a desktop (by [modeForWidth]), round the current
/// [body]. [PolariscopeScaffold.branches] keeps a navigator for each place.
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
  /// A frame round [body].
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
  }) : branches = null,
       navigatorKeys = null,
       backBehavior = RawBranchBackBehavior.firstDestination;

  /// A frame keeping one navigator for each place, built by [branches]:
  /// pushing inside a place keeps the other places where they were.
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
  }) : body = null;

  /// The frame for a window [width] wide: a bar under 600, a rail under
  /// 1024, a sidebar from there.
  static RawNavigationMode modeFor(double width) => width < 600
      ? RawNavigationMode.bar
      : width < 1024
      ? RawNavigationMode.rail
      : RawNavigationMode.sidebar;

  /// The app's places.
  final List<PolariscopeDestination> destinations;

  /// The current place.
  final int selectedIndex;

  /// Called with the place chosen.
  final ValueChanged<int> onDestinationSelected;

  /// The current place's page.
  final Widget? body;

  /// A page for each place, each in a navigator of its own.
  final List<WidgetBuilder>? branches;

  /// The places' navigators' keys, when the app pushes into them.
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// What the back key does at a place's first page.
  final RawBranchBackBehavior backBehavior;

  /// The app's name, above the places in a sidebar.
  final Widget? header;

  /// The main action, above the places in a rail or a sidebar.
  final Widget? action;

  /// At the foot of a sidebar.
  final Widget? footer;

  /// Whether the places show (a full-screen task can hide them).
  final bool showNavigation;

  /// Which frame a window's width gets.
  final RawNavigationModeForWidth modeForWidth;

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
      current: i == widget.selectedIndex,
      wide: details.mode == RawNavigationMode.sidebar,
      enabled: !disabledIn(details.states),
      focused: has,
    );
  }

  Widget _navigation(BuildContext context, RawNavigationDetails details) {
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
        RawNavigationDestination(label: d.label, icon: d.icon),
    ];
    final pages = widget.branches;
    if (pages != null) {
      return RawAdaptiveShell.branches(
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

/// One step of a [PolariscopeBreadcrumb]: a place and how to go back to it.
///
/// {@category Navigation}
@immutable
class PolariscopeCrumb {
  /// A crumb reading [label]; [onPressed] goes there (null on the last).
  const PolariscopeCrumb({required this.label, this.onPressed});

  /// Its words.
  final String label;

  /// Goes back to it.
  final VoidCallback? onPressed;
}

/// Where a page sits: its parents as links, then the page itself, apart by
/// chevrons that turn with the reading direction.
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
  /// A trail of [crumbs], the current page last.
  const PolariscopeBreadcrumb({
    super.key,
    required this.crumbs,
    this.semanticLabel,
  });

  /// The places, the current page last.
  final List<PolariscopeCrumb> crumbs;

  /// What a screen reader calls the trail.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    return Semantics(
      container: true,
      label: semanticLabel,
      explicitChildNodes: true,
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        runSpacing: 4,
        children: [
          for (final (i, crumb) in crumbs.indexed) ...[
            if (i > 0)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ExcludeSemantics(
                  child: PolariscopeIcon(
                    PolariscopeIcons.chevronEnd,
                    size: 16,
                    color: c.inkFaint,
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
                    radius: 6,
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
    );
  }
}

/// A link's words, underlined while the pointer, a finger or the keyboard is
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

/// Pages of a long list: the previous and next keys round the page numbers,
/// the current one printed in the key ink, far pages folded into an
/// ellipsis.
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
  /// Page [page] (from 0) of [count]; it reads from 1.
  const PolariscopePagination({
    super.key,
    required this.page,
    required this.count,
    required this.onChanged,
    this.semanticLabel,
  });

  /// The current page, from 0.
  final int page;

  /// How many pages there are.
  final int count;

  /// Called with the page chosen; null disables it.
  final ValueChanged<int>? onChanged;

  /// What a screen reader calls it.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    // A page key hugs its number, 10 px either side, 40 at least; figures
    // are tabular, so the last page's number is the widest.
    final figures = theme.textTheme.label.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final widest = TextPainter(
      text: TextSpan(text: '$count', style: figures),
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
            '${details.item.first + 1}',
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
                radius: 12,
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
                radius: 20,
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

  /// The roomiest window whose row fits in [width]: the two arrows, a key
  /// [key] wide for each page shown, a fold for each gap, and the gaps
  /// between them.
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

/// A fold's width: the room for a gap's ellipsis.
const double _kFold = 32;

List<RawPageItem> _currentOnly(int page, int count) => [
  if (count > 0) RawPageItem.page(page),
];

/// Progress through a task's steps: a disc for each step on a moulded bar,
/// the steps done printed with a check, the current one pinned, the ones to
/// come clear.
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
  /// [steps], at [current] (from 0).
  const PolariscopeStepProgress({
    super.key,
    required this.steps,
    required this.current,
  });

  /// The steps' names, in order.
  final List<String> steps;

  /// The step under way, from 0; [steps].length when all are done.
  final int current;

  @override
  Widget build(BuildContext context) {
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
                '${i + 1}',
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
                child: Semantics(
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

/// The bar between two step discs: printed once the step before is done.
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

/// A command for a [PolariscopeCommandPalette].
///
/// {@category Navigation}
@immutable
class PolariscopeCommand {
  /// A command reading [label] that does [onPressed].
  const PolariscopeCommand({
    required this.label,
    this.onPressed,
    this.icon,
    this.group,
    this.keywords = const [],
    this.shortcut,
  });

  /// Its words.
  final String label;

  /// What it does; null disables it.
  final VoidCallback? onPressed;

  /// An icon before the words.
  final Widget? icon;

  /// The heading it is listed under.
  final String? group;

  /// Other words that find it.
  final List<String> keywords;

  /// The keys that do it too, as words.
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

/// Every command a search away: a field over the commands that match it,
/// grouped under their headings, on a raised plate. Show it with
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
  });

  /// The commands.
  final List<PolariscopeCommand> commands;

  /// The field's hint; the platform's word for search when null.
  final String? hintText;

  /// Takes the command chosen; when null, the command runs its own
  /// [PolariscopeCommand.onPressed].
  final ValueChanged<PolariscopeCommand>? onSelected;

  @override
  Widget build(BuildContext context) {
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
              onSubmitted: (_) => field.submit(),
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

/// Shows a [PolariscopeCommandPalette] of [commands] over the page, near its
/// top; Escape or a press outside closes it. The chosen command runs once
/// the palette has closed and focus is back where it was.
///
/// {@category Navigation}
Future<void> showPolariscopeCommandPalette(
  BuildContext context, {
  required List<PolariscopeCommand> commands,
  String? hintText,
}) async {
  final theme = PolariscopeTheme.of(context);
  final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  final chosen = await Navigator.of(context, rootNavigator: true)
      .push<PolariscopeCommand>(
        RawModalDialogRoute<PolariscopeCommand>(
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
              // It drops into place rather than fading: the material is
              // never drawn translucent.
              palette = SlideTransition(
                position: details.animation.drive(
                  Tween(begin: const Offset(0, -0.04), end: Offset.zero),
                ),
                child: palette,
              );
            }
            return PolariscopeTheme(
              data: theme,
              child: SafeArea(
                child: Align(
                  alignment: const Alignment(0, -0.6),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: palette,
                  ),
                ),
              ),
            );
          },
        ),
      );
  chosen?.onPressed?.call();
}
