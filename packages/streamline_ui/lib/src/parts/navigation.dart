import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../icons.dart';
import '../material/metal.dart';
import '../material/paint.dart';
import '../material/part.dart';
import '../material/touch.dart';
import '../theme/theme.dart';
import '../theme/style.dart';
import 'button.dart';
import 'overlays.dart' show StreamlineTooltip;
import 'common.dart';
import 'groups.dart';

// An app bar's band; a side column's name stands in one as tall.
const double _barHeight = 46;

// Whether [key] is drawn out to its own edge, as a key with words is: at the
// bar's end it stands on the page's margin. A sign alone, and words without a
// ground, keep clear room round themselves, which stands in the margin.
bool _reachesItsEdge(Widget key) => switch (key) {
  StreamlineButton(:final isDrawnRound) => isDrawnRound,
  StreamlineButtonGroup() || StreamlineSplitButton() => true,
  StreamlineTooltip(:final child) => _reachesItsEdge(child),
  _ => false,
};

/// The bar at the top of a page, with the [title] in capitals and [actions] at
/// the end. On a page that can go back, it has a back button.
///
/// {@category Navigation}
class StreamlineAppBar extends StatelessWidget {
  /// A bar with [title].
  const StreamlineAppBar({
    super.key,
    this.title,
    this.leading,
    this.actions = const [],
    this.automaticallyImplyLeading = true,
    this.titleSpacing = 20,
    this.style,
  });

  /// The page's name.
  final Widget? title;

  /// A button before the title; null shows a back button on a page that can go
  /// back.
  final Widget? leading;

  /// Buttons after the title.
  final List<Widget> actions;

  /// Whether it shows a back button when [leading] is null.
  final bool automaticallyImplyLeading;

  /// The space before the title when no button is there.
  final double titleSpacing;

  /// Its style, over [StreamlineThemeData.appBarStyle]. Uses `backgroundColor`,
  /// `foregroundColor`, `textStyle` and its effects
  /// ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, StreamlineTheme.of(context).appBarStyle],
    _build,
    ground: DressedGround.plate,
  );

  Widget _build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final l = RawWidgetsLocalizations.of(context);
    final back =
        (leading == null ? null : AppContent(child: leading!)) ??
        (automaticallyImplyLeading && (ModalRoute.canPopOf(context) ?? false)
            ? StreamlineIconButton(
                flat: true,
                icon: const StreamlineIcon(StreamlineIcons.back),
                semanticLabel: l.backButtonTooltip,
                onPressed: () => Navigator.maybePop(context),
              )
            : null);
    final name = title;
    return StreamlinePaint(
      painter: _BarPainter(m),
      child: StreamlineSeat(
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            back == null ? titleSpacing : 10,
            14 + MediaQuery.paddingOf(context).top,
            actions.isNotEmpty && _reachesItsEdge(actions.last)
                ? titleSpacing
                : 12,
            12,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _barHeight),
            child: Row(
              children: [
                if (back != null) ...[back, const Gap(8)],
                Expanded(
                  child: name == null
                      ? const SizedBox.shrink()
                      : Semantics(
                          header: true,
                          child: legendOf(
                            context,
                            name,
                            theme.textTheme.title.copyWith(
                              fontSize: 17,
                              letterSpacing: 2.4,
                            ),
                            caps: theme.textTheme.capitals,
                          ),
                        ),
                ),
                for (final action in actions) ...[
                  const Gap(6),
                  AppContent(child: action),
                ],
              ],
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
      ..add(IntProperty('actions', actions.length))
      ..add(DoubleProperty('titleSpacing', titleSpacing, defaultValue: 20));
  }
}

class _BarPainter extends CustomPainter {
  _BarPainter(this.m);

  final Metal m;

  @override
  void paint(Canvas c, Size s) {
    final night = m.night;
    final r = Offset.zero & s;
    softShadow(
      c,
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, s.height - 10, s.width, 10),
        Radius.zero,
      ),
      blur: 12,
      dy: 5,
      color: Color.fromRGBO(0, 0, 0, night ? 0.55 : 0.2),
    );
    c.rect(r, vgrad(r, [lighten(m.enamel, night ? 0.05 : 0.35), m.enamel]));
    if (m.effects.ornament) {
      m.speedLines(c, Rect.fromLTWH(0, 5, s.width, 0));
    }
    m.rod(c, Rect.fromLTWH(0, s.height - 6, s.width, 6));
  }

  @override
  bool shouldRepaint(_BarPainter old) => old.m != m;
}

/// One of an app's main pages, in a [StreamlineScaffold], a
/// [StreamlineNavigationBar] or a [StreamlineNavigationRail].
///
/// {@category Navigation}
@immutable
class StreamlineDestination {
  /// A page called [label], with [icon].
  const StreamlineDestination({
    required this.icon,
    required this.label,
    this.semanticLabel,
  });

  /// Its icon, usually a [StreamlineIcon].
  final Widget icon;

  /// Its name.
  final String label;

  /// The name for a screen reader, when its [icon] says more than its name, as
  /// "Today, 3 questions"; null uses [label].
  final String? semanticLabel;
}

/// An app's navigation round its pages: a bar at the bottom on a phone, a rail
/// at the side on a tablet and a sidebar on a desktop.
///
/// While a phone's keyboard is open, the page ends above it. The bar stays
/// where it is, behind the keyboard.
///
/// {@category Navigation}
class StreamlineScaffold extends StatelessWidget {
  /// Navigation with [destinations] for the page in [body].
  const StreamlineScaffold({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.body,
    this.header,
    this.action,
    this.footer,
    this.showNavigation = true,
    this.modeForWidth = StreamlineScaffold.modeFor,
    this.style,
  });

  /// A bar below a width of 600, a rail below 1024 and a sidebar from there on.
  static RawNavigationMode modeFor(double width) => width < 600
      ? RawNavigationMode.bar
      : width < 1024
      ? RawNavigationMode.rail
      : RawNavigationMode.sidebar;

  /// The destinations, in order.
  final List<StreamlineDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the destination the user pressed.
  final ValueChanged<int> onDestinationSelected;

  /// The page of the selected destination.
  final Widget body;

  /// The app's name, at the top of the sidebar.
  final Widget? header;

  /// The app's main action, above the destinations in the rail and the sidebar.
  final Widget? action;

  /// What stands at the bottom of the sidebar, as the account.
  final Widget? footer;

  /// Whether the navigation shows.
  final bool showNavigation;

  /// Chooses a bar, a rail or a sidebar for a width.
  final RawNavigationModeForWidth modeForWidth;

  /// The style of its navigation, over [StreamlineThemeData.scaffoldStyle] and
  /// [StreamlineThemeData.navigationStyle]. Uses the same as
  /// [StreamlineNavigationRail.style]. The pages don't change.
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => RawAdaptiveShell(
    resizeToAvoidBottomInset: true,
    modeForWidth: modeForWidth,
    showNavigation: showNavigation,
    destinations: [
      for (final d in destinations)
        RawNavigationDestination(
          label: d.semanticLabel ?? d.label,
          icon: d.icon,
        ),
    ],
    selectedIndex: selectedIndex,
    onDestinationSelected: onDestinationSelected,
    destinationBuilder: (context, _, details) {
      final d = destinations[details.index];
      return _Place(
        destination: d,
        states: details.states,
        current: details.index == selectedIndex,
        mode: details.mode,
      );
    },
    // Tab goes through the places' side and then the page, however the two
    // stand beside each other.
    navigationBuilder: (context, details) => dressed(
      context,
      [
        style,
        StreamlineTheme.of(context).scaffoldStyle,
        StreamlineTheme.of(context).navigationStyle,
      ],
      (context) => FocusTraversalGroup(
        policy: RawReadingOrderTraversalPolicy(
          requestFocusCallback: FocusTraversalGroup.maybeOf(context)
              ?.requestFocusCallback,
        ),
        child: switch (details.mode) {
          RawNavigationMode.bar => _BottomBar(
            places: details.destinations,
            names: [for (final d in destinations) d.label],
          ),
          RawNavigationMode.rail || RawNavigationMode.top => _Side(
            wide: false,
            action: action,
            places: details.destinations,
            names: [for (final d in destinations) d.label],
          ),
          RawNavigationMode.sidebar => _Side(
            wide: true,
            header: header,
            action: action,
            footer: footer,
            places: details.destinations,
            names: [for (final d in destinations) d.label],
          ),
        },
      ),
      ground: DressedGround.plate,
      oneInk: true,
    ),
    body: FocusTraversalGroup(
      policy: RawReadingOrderTraversalPolicy(
        requestFocusCallback: FocusTraversalGroup.maybeOf(context)
            ?.requestFocusCallback,
      ),
      child: body,
    ),
  );
}

/// One destination. The selected one is pressed in, with its icon and name in
/// the accent colour. In a bar or a rail the name stands under the icon.
class _Place extends StatelessWidget {
  const _Place({
    required this.destination,
    required this.states,
    required this.current,
    required this.mode,
  });

  final StreamlineDestination destination;
  final Set<WidgetState> states;
  final bool current;
  final RawNavigationMode mode;

  static const Size _plate = Size(62, 34);

  /// The style of a name under its icon.
  static TextStyle nameStyle(StreamlineThemeData theme) =>
      theme.textTheme.small.copyWith(fontSize: 12, fontWeight: FontWeight.w600);

  static Rect _plateIn(Size s) => Rect.fromLTWH(
    (s.width - _plate.width) / 2,
    4,
    _plate.width,
    _plate.height,
  );

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final c = theme.colors;
    final wide = mode == RawNavigationMode.sidebar;
    return MetalPart(
      states: states,
      on: current ? 1 : 0,
      onDuration: const Duration(milliseconds: 200),
      onCurve: Curves.easeOut,
      // A mouse lays no light round the sign over a name; a sidebar's row is
      // lit as any row is.
      reactive: wide,
      travel: wide ? (v) => v.press : null,
      paint: wide
          ? (cv, s, v) => m.flush(
              cv,
              m.key(Offset.zero & s),
              v,
              latch: v.on.clamp(0.0, 1.0),
            )
          : (cv, s, v) {
              final r = _plateIn(s);
              m.flush(cv, m.key(r), v, latch: v.on.clamp(0.0, 1.0));
              // In dark mode the lamp behind the icon: a soft bloom, no edge.
              final lamp = v.on.clamp(0.0, 1.0);
              if (lamp > 0 && m.night) {
                final o = r.center;
                cv.disc(
                  o,
                  20,
                  radial(o, 20, [
                    withA(m.accent, 0.34 * lamp * m.effects.lampGlow),
                    withA(m.accent, 0),
                  ]),
                );
              }
            },
      builder: (context, v) {
        final lamp = v.on.clamp(0.0, 1.0);
        final ink = Color.lerp(c.inkSoft, c.accent, lamp)!;
        final weight = lamp > 0.5 ? FontWeight.w600 : FontWeight.w500;
        if (wide) {
          return SizedBox(
            height: 42,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [
                  IconTheme.merge(
                    data: IconThemeData(color: ink, size: 21),
                    child: destination.icon,
                  ),
                  const Gap(12),
                  Expanded(
                    child: Text(
                      destination.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.body.copyWith(
                        fontWeight: weight,
                        color: Color.lerp(c.ink, c.accent, lamp),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        return Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox.fromSize(
                size: _plate,
                child: Center(
                  child: Transform.translate(
                    offset: Offset(0, v.press),
                    child: KeyIcon(
                      size: 22,
                      most: 27,
                      color: ink,
                      child: destination.icon,
                    ),
                  ),
                ),
              ),
              const Gap(5),
              Text(
                destination.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: legendAt(
                  nameStyle(theme),
                  _NameScale.of(context),
                ).copyWith(fontWeight: weight, color: ink),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The scale of all names in a bar or a rail, below 1 when the longest wouldn't
/// fit at a large text size.
class _NameScale extends InheritedWidget {
  const _NameScale({required this.scale, required super.child});

  /// The scale at which [names] fit in [room], but not below a size that can
  /// still be read.
  factory _NameScale.fit(
    BuildContext context, {
    required List<String> names,
    required double room,
    required Widget child,
  }) {
    final style = _Place.nameStyle(StreamlineTheme.of(context));
    final size = MediaQuery.textScalerOf(context).scale(style.fontSize!);
    final widest = math.max(1, widestLabel(context, names, style, 0));
    return _NameScale(
      scale: math.min(1, math.max(room / widest, 10 / size)),
      child: child,
    );
  }

  final double scale;

  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_NameScale>()?.scale ?? 1;

  @override
  bool updateShouldNotify(_NameScale old) => old.scale != scale;
}

/// The bar at the bottom of a phone.
class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.places, required this.names});

  final List<Widget> places;

  /// The names of the destinations.
  final List<String> names;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    return StreamlinePaint(
      painter: _FootPainter(m),
      child: StreamlineSeat(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            8,
            10,
            8,
            math.max(8, MediaQuery.paddingOf(context).bottom),
          ),
          child: LayoutBuilder(
            builder: (context, box) => _NameScale.fit(
              context,
              names: names,
              // Two names side by side keep a space between them.
              room: box.maxWidth / math.max(1, places.length) - 6,
              child: Row(
                children: [for (final p in places) Expanded(child: p)],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FootPainter extends CustomPainter {
  _FootPainter(this.m);

  final Metal m;

  @override
  void paint(Canvas c, Size s) {
    final night = m.night;
    final r = Offset.zero & s;
    softShadow(
      c,
      RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, s.width, 10), Radius.zero),
      blur: 12,
      dy: -4,
      color: Color.fromRGBO(0, 0, 0, night ? 0.5 : 0.16),
    );
    c.rect(r, vgrad(r, [lighten(m.enamel, night ? 0.05 : 0.35), m.enamel]));
    m.rod(c, Rect.fromLTWH(0, 0, s.width, 6));
  }

  @override
  bool shouldRepaint(_FootPainter old) => old.m != m;
}

/// A rail or a sidebar.
class _Side extends StatelessWidget {
  const _Side({
    required this.wide,
    required this.places,
    required this.names,
    this.header,
    this.action,
    this.footer,
  });

  final bool wide;
  final List<Widget> places;

  /// The names of the destinations.
  final List<String> names;
  final Widget? header;
  final Widget? action;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final pad = MediaQuery.paddingOf(context);
    // A rail widens for its longest name in large type, so far; past that the
    // names are set smaller.
    const sides = 26.0;
    final width = wide
        // At most the screen less a strip of the page to press on.
        ? math.min(272.0, math.max(0.0, MediaQuery.widthOf(context) - 56))
        : widestLabel(
            context,
            names,
            _Place.nameStyle(theme),
            sides + 2,
          ).clamp(96.0, 168.0);
    return SizedBox(
      width: width + RawNavigationSafeArea.widthOf(context),
      child: StreamlinePaint(
        painter: _SidePainter(m, rtl),
        child: StreamlineSeat(
          child: RawNavigationSafeArea(
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                wide ? 20 : 10,
                // A name at the head starts where an app bar's band does.
                (wide ? (header == null ? 32 : 14) : 20) + pad.top,
                wide ? 26 : 16,
                20 + pad.bottom,
              ),
              child: _NameScale.fit(
                context,
                names: wide ? const [] : names,
                room: width - sides,
                child: Column(
                  crossAxisAlignment: wide
                      ? CrossAxisAlignment.stretch
                      : CrossAxisAlignment.center,
                  children: [
                    if (header case final h?) ...[
                      Padding(
                        padding: const EdgeInsetsDirectional.only(start: 6),
                        // The app's name in a band as tall as an app bar's, on
                        // its middle as the bar's title is: it reads on one
                        // line with the page's title beside it.
                        child: SizedBox(
                          height: _barHeight,
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: legendOf(
                              context,
                              h,
                              theme.textTheme.display,
                              caps: theme.textTheme.capitals,
                            ),
                          ),
                        ),
                      ),
                      const Gap(24),
                    ],
                    if (action case final a?) ...[
                      AppContent(child: a),
                      const Gap(20),
                    ],
                    Expanded(
                      child: SingleChildScrollView(
                        primary: false,
                        child: Column(
                          crossAxisAlignment: wide
                              ? CrossAxisAlignment.stretch
                              : CrossAxisAlignment.center,
                          children: [
                            for (final p in places) ...[p, Gap(wide ? 4 : 8)],
                          ],
                        ),
                      ),
                    ),
                    if (footer case final f?) AppContent(child: f),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SidePainter extends CustomPainter {
  _SidePainter(this.m, this.rtl);

  final Metal m;
  final bool rtl;

  @override
  void paint(Canvas c, Size s) {
    final night = m.night;
    final r = Offset.zero & s;
    c.rect(r, vgrad(r, [lighten(m.enamel, night ? 0.02 : 0.1), m.enamel]));
    final x = rtl ? 0.0 : s.width - 6;
    final strip = Rect.fromLTWH(x, 0, 6, s.height);
    final ch = m.chrome;
    c.drawRect(
      strip,
      Paint()
        ..shader = LinearGradient(colors: [ch[2], ch[0], ch[3]])
            .createShader(strip),
    );
    if (!m.effects.ornament) return;
    for (var y = 22.0; y < s.height; y += 30) {
      final o = Offset(x + 3, y);
      c
        ..disc(o + const Offset(0, 0.8), 1.9, Ink(const Color(0x66000000)))
        ..disc(o, 1.8, radial(o - const Offset(0.6, 0.6), 2.2, [ch[0], ch[2]]));
    }
  }

  @override
  bool shouldRepaint(_SidePainter old) => old.m != m || old.rtl != rtl;
}

/// One page in a [StreamlineBreadcrumb].
///
/// {@category Navigation}
@immutable
class StreamlineCrumb {
  /// A page called [label], which [onPressed] opens.
  const StreamlineCrumb({required this.label, this.onPressed});

  /// The page's name.
  final String label;

  /// Opens the page; null for the last one, the current page.
  final VoidCallback? onPressed;
}

/// The way to the current page: links to the pages above it, and its own name
/// last. It wraps to a second line when it is too long.
///
/// ```dart
/// StreamlineBreadcrumb(
///   crumbs: [
///     StreamlineCrumb(label: 'Trips', onPressed: openTrips),
///     StreamlineCrumb(label: 'Porto', onPressed: openPorto),
///     const StreamlineCrumb(label: 'Tickets'),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class StreamlineBreadcrumb extends StatelessWidget {
  /// A breadcrumb of [crumbs], the current page last.
  const StreamlineBreadcrumb({
    super.key,
    required this.crumbs,
    this.semanticLabel,
    this.style,
  });

  /// The pages, from the top one to the current one.
  final List<StreamlineCrumb> crumbs;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [StreamlineThemeData.breadcrumbStyle]. Uses
  /// `foregroundColor`, `textStyle` and its effects
  /// ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    StreamlineTheme.of(context).breadcrumbStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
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
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: IgnorePointer(
                    child: ExcludeSemantics(
                      child: StreamlineIcon(
                        StreamlineIcons.chevronEnd,
                        size: 16,
                        color: c.engraved,
                      ),
                    ),
                  ),
                ),
              if (i == crumbs.length - 1 || crumb.onPressed == null)
                Semantics(
                  // The current page, as aria-current marks it.
                  selected: i == crumbs.length - 1,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: RawCapCenter(
                      child: Text(
                        crumb.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.body.copyWith(
                          color: c.ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                )
              else
                StreamlineLink(
                  onPressed: crumb.onPressed,
                  child: RawCapCenter(child: Text(crumb.label, maxLines: 1)),
                ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('crumbs', crumbs.length));
  }
}

// A page bank's height, its keys' gap, and an ellipsis's room.
const double _pageBank = 48;
const double _pageGap = 3;
const double _fold = 26;
const double _stepKey = 42;

List<RawPageItem> _currentOnly(int page, int count) => [
  if (count > 0) RawPageItem.page(page),
];

/// Numbered buttons for the pages of a list, with arrows for the previous and
/// the next one. When there is too little space, it shows fewer, with an
/// ellipsis for the rest.
///
/// ```dart
/// StreamlinePagination(
///   page: page,
///   count: 12,
///   onChanged: (p) => setState(() => page = p),
/// )
/// ```
///
/// {@category Navigation}
class StreamlinePagination extends StatelessWidget {
  /// Buttons for [count] pages, of which [page] is the current one.
  const StreamlinePagination({
    super.key,
    required this.page,
    required this.count,
    required this.onChanged,
    this.semanticLabel,
    this.style,
  });

  /// The current page, from 0.
  final int page;

  /// How many pages there are.
  final int count;

  /// Called with the page to go to; null disables the buttons.
  final ValueChanged<int>? onChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [StreamlineThemeData.paginationStyle]. Uses
  /// `foregroundColor`, `textStyle` and its effects
  /// ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, StreamlineTheme.of(context).paginationStyle],
    _build,
    oneInk: true,
  );

  Widget _build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final c = theme.colors;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final figures = m
        .pianoLegend(0, size: 13)
        .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    // A page key hugs its number, 9 px either side, 34 at least; figures
    // are tabular, so the last page's number is the widest.
    final words = RawWidgetsLocalizations.of(context);
    final widest = TextPainter(
      text: TextSpan(text: words.formatDecimal(count), style: figures),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    // ...and at least the reach a finger or a pointer needs: the keys
    // stand joined, so each is its own whole target.
    final key = math.max(
      math.max(34.0, widest.width + 18),
      RawTapTargets.of(context).sizeOn().width,
    );
    widest.dispose();
    // The ellipsis's room grows with the reader's text.
    final fold = MediaQuery.textScalerOf(context).scale(_fold);
    return LayoutBuilder(
      builder: (context, constraints) {
        final window = _windowFor(constraints.maxWidth, key, fold, page, count);
        final items = window.itemsFor(page, count);
        return RawPagination(
          page: page,
          count: count,
          onChanged: onChanged,
          semanticLabel: semanticLabel,
          window: window,
          itemBuilder: (context, details) {
            final i = items.indexOf(details.item);
            final first = i == 0;
            final last = i == items.length - 1;
            if (details.item.isGap) {
              return SizedBox(
                width: fold,
                // Printed on the dark bank between the keys, not engraved in
                // the plate: cream reads there in light and dark mode.
                child: Center(
                  child: Text(
                    '…',
                    style: m
                        .engraved(size: 14)
                        .copyWith(color: m.colors.cream, shadows: const []),
                  ),
                ),
              );
            }
            return SizedBox(
              width: key,
              child: MetalPart(
                states: details.states,
                on: details.current ? 1 : 0,
                onDuration: const Duration(milliseconds: 120),
                offDuration: const Duration(milliseconds: 380),
                onCurve: Curves.easeOutCubic,
                offCurve: Curves.easeOutBack,
                travel: (v) => Metal.keyDepth(v, v.on).clamp(0.0, 7.0) - 4,
                paint: (cv, s, v) => m.pianoKey(
                  cv,
                  Offset.zero & s,
                  v,
                  v.on,
                  first: rtl ? last : first,
                  last: rtl ? first : last,
                ),
                builder: (context, v) => Center(
                  child: Text(
                    words.formatDecimal(details.item.first + 1),
                    maxLines: 1,
                    style: m
                        .pianoLegend(v.on.clamp(0.0, 1.0), size: 13)
                        .copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                  ),
                ),
              ),
            );
          },
          stepBuilder: (context, details) {
            final off = details.states.contains(WidgetState.disabled);
            return SizedBox.square(
              dimension: _stepKey,
              child: MetalPart(
                states: details.states,
                travel: Metal.plateTravel,
                paint: (cv, s, v) =>
                    m.chromeKey(cv, rr(Offset.zero & s, m.corner(10)), v),
                child: Center(
                  child: StreamlineIcon(
                    details.step == RawPageStep.next
                        ? StreamlineIcons.chevronEnd
                        : StreamlineIcons.chevronStart,
                    size: 18,
                    color: off ? c.inkSoft : c.engraved,
                    applyTextScaling: false,
                  ),
                ),
              ),
            );
          },
          layoutBuilder: (context, parts) => Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              ?parts.previous,
              StreamlinePaint(
                painter: _PageBankPainter(
                  m,
                  streamlineSeated(context, StreamlinePagination),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(5, 4, 5, 4),
                  child: SizedBox(
                    height: _pageBank - 8,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: _pageGap,
                      children: parts.items,
                    ),
                  ),
                ),
              ),
              ?parts.next,
            ],
          ),
        );
      },
    );
  }

  static RawPageWindow _windowFor(
    double width,
    double key,
    double fold,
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
      var row = 2 * _stepKey + 2 * 8 + 10 + (items.length - 1) * _pageGap;
      for (final item in items) {
        row += item.isGap ? fold : key;
      }
      if (row <= width) return window;
    }
    return windows.last;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('page', page))
      ..add(IntProperty('count', count));
  }
}

class _PageBankPainter extends CustomPainter {
  _PageBankPainter(this.m, this.seated);

  final Metal m;
  final bool seated;

  @override
  void paint(Canvas c, Size s) => m.pianoBank(c, Offset.zero & s, seated);

  @override
  bool shouldRepaint(_PageBankPainter old) =>
      old.m != m || old.seated != seated;
}

/// The buttons of a [StreamlineNavigationBar] or a [StreamlineNavigationRail].
/// A screen reader reads them as tabs, with their name and position.
List<Widget> _placeButtons(
  BuildContext context,
  List<StreamlineDestination> destinations,
  int selectedIndex,
  ValueChanged<int>? onDestinationSelected,
  RawNavigationMode mode,
) {
  return [
    for (var i = 0; i < destinations.length; i++)
      RawNavigationItem(
        index: i,
        child: RawButton(
          onPressed: onDestinationSelected == null
              ? null
              : () => onDestinationSelected(i),
          selected: i == selectedIndex,
          builder: (context, states, _) => Semantics(
            label: destinations[i].label,
            child: ExcludeSemantics(
              child: _Place(
                destination: destinations[i],
                states: states,
                current: i == selectedIndex,
                mode: mode,
              ),
            ),
          ),
        ),
      ),
  ];
}

/// The navigation bar at the bottom of a phone, for an app that lays out its
/// pages without a [StreamlineScaffold].
///
/// ```dart
/// StreamlineNavigationBar(
///   destinations: const [
///     StreamlineDestination(icon: StreamlineIcon(StreamlineIcons.home), label: 'Today'),
///     StreamlineDestination(icon: StreamlineIcon(StreamlineIcons.calendar), label: 'Trips'),
///   ],
///   selectedIndex: place,
///   onDestinationSelected: (i) => setState(() => place = i),
/// )
/// ```
///
/// {@category Navigation}
class StreamlineNavigationBar extends StatelessWidget {
  /// A bar with [destinations], of which the one at [selectedIndex] is
  /// selected.
  const StreamlineNavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.style,
  });

  /// The destinations, in order.
  final List<StreamlineDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the destination the user pressed; null disables
  /// them.
  final ValueChanged<int>? onDestinationSelected;

  /// Its style, over [StreamlineThemeData.navigationStyle]. Uses
  /// `backgroundColor` for the surface and, for [WidgetState.selected], for the
  /// icon and name of the selected one, `foregroundColor`, `textStyle` and its
  /// effects ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => RawNavigationGroup(
    mode: RawNavigationMode.bar,
    selectedIndex: selectedIndex,
    count: destinations.length,
    child: dressed(
      context,
      [style, StreamlineTheme.of(context).navigationStyle],
      _build,
      ground: DressedGround.plate,
      oneInk: true,
    ),
  );

  Widget _build(BuildContext context) => _BottomBar(
    names: [for (final d in destinations) d.label],
    places: _placeButtons(
      context,
      destinations,
      selectedIndex,
      onDestinationSelected,
      RawNavigationMode.bar,
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('destinations', destinations.length))
      ..add(IntProperty('selectedIndex', selectedIndex));
  }
}

/// The navigation at the side of a tablet or a desktop window, for an app that
/// lays out its pages without a [StreamlineScaffold]: a rail, or with
/// [extended] a sidebar.
///
/// {@category Navigation}
class StreamlineNavigationRail extends StatelessWidget {
  /// A rail with [destinations], of which the one at [selectedIndex] is
  /// selected.
  const StreamlineNavigationRail({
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
  final List<StreamlineDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the destination the user pressed; null disables
  /// them.
  final ValueChanged<int>? onDestinationSelected;

  /// Whether it is a sidebar, with the names beside the icons.
  final bool extended;

  /// What stands above the destinations in a sidebar, as the app's name.
  final Widget? header;

  /// A button above the destinations, as a [StreamlineFloatingActionButton].
  final Widget? action;

  /// What stands at the bottom of a sidebar.
  final Widget? footer;

  /// Its style, over [StreamlineThemeData.navigationStyle]. Uses
  /// `backgroundColor` for the surface and, for [WidgetState.selected], for the
  /// icon and name of the selected one, `foregroundColor`, `textStyle` and its
  /// effects ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => RawNavigationGroup(
    mode: extended ? RawNavigationMode.sidebar : RawNavigationMode.rail,
    selectedIndex: selectedIndex,
    count: destinations.length,
    child: dressed(
      context,
      [style, StreamlineTheme.of(context).navigationStyle],
      _build,
      ground: DressedGround.plate,
      oneInk: true,
    ),
  );

  Widget _build(BuildContext context) => _Side(
    wide: extended,
    names: [for (final d in destinations) d.label],
    header: extended ? header : null,
    action: action,
    footer: extended ? footer : null,
    places: _placeButtons(
      context,
      destinations,
      selectedIndex,
      onDestinationSelected,
      extended ? RawNavigationMode.sidebar : RawNavigationMode.rail,
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('destinations', destinations.length))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(FlagProperty('extended', value: extended, ifTrue: 'extended'));
  }
}

/// The steps of a task along a line: those done have a check mark, and the line
/// is lit up to the current one.
///
/// ```dart
/// StreamlineStepProgress(
///   steps: const ['Route', 'Seats', 'Pay'],
///   current: 1,
/// )
/// ```
///
/// {@category Navigation}
class StreamlineStepProgress extends StatelessWidget {
  /// The [steps] of a task, of which [current] is the current one.
  const StreamlineStepProgress({
    super.key,
    required this.steps,
    required this.current,
    this.style,
  });

  /// The names of the steps, in order.
  final List<String> steps;

  /// The current step, from 0. Those before it are done; the length of [steps]
  /// means that all are.
  final int current;

  static const double _stud = 30;

  /// Its style, over [StreamlineThemeData.stepProgressStyle]. Uses
  /// `foregroundColor`, `textStyle` and its effects
  /// ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    StreamlineTheme.of(context).stepProgressStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final c = theme.colors;
    final n = steps.length;
    final l = RawWidgetsLocalizations.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final seated = streamlineSeated(context, StreamlineStepProgress);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: SizedBox(
            height: _stud + 4,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                double x(int i) {
                  final a = (i + 0.5) * w / n;
                  return rtl ? w - a : a;
                }

                return StreamlinePaint(
                  painter: _StepsPainter(
                    m: m,
                    seated: seated,
                    xs: [for (var i = 0; i < n; i++) x(i)],
                    current: current,
                    rtl: rtl,
                  ),
                  child: Stack(
                    children: [
                      for (var i = 0; i < n; i++)
                        Positioned(
                          left: x(i) - _stud / 2,
                          top: i < current ? 3.2 : 2,
                          width: _stud,
                          height: _stud,
                          child: Center(
                            child: i < current
                                ? StreamlineIcon(
                                    StreamlineIcons.check,
                                    size: 16,
                                    color: c.onNeutral,
                                    applyTextScaling: false,
                                  )
                                : Text(
                                    RawWidgetsLocalizations.of(context)
                                        .formatDecimal(i + 1),
                                    textScaler: TextScaler.noScaling,
                                    style: theme.textTheme.small.copyWith(
                                      color: c.onNeutral,
                                      fontWeight: i == current
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      height: 1,
                                    ),
                                  ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
        const Gap(6),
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
                    child: Text(
                      steps[i],
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.small.copyWith(
                        color: i <= current ? c.ink : c.inkSoft,
                        fontWeight: i == current
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('steps', steps.length))
      ..add(IntProperty('current', current));
  }
}

class _StepsPainter extends CustomPainter {
  _StepsPainter({
    required this.m,
    required this.seated,
    required this.xs,
    required this.current,
    required this.rtl,
  });

  final Metal m;
  final bool seated;
  final List<double> xs;
  final int current;
  final bool rtl;

  @override
  void paint(Canvas c, Size s) {
    if (xs.isEmpty) return;
    const d = StreamlineStepProgress._stud;
    final mid = 2 + d / 2;
    final a = math.min(xs.first, xs.last);
    final b = math.max(xs.first, xs.last);
    if (xs.length > 1) {
      final last = xs.length - 1;
      m.slot(
        c,
        stadium(Rect.fromLTRB(a - 6, mid - 5, b + 6, mid + 5)),
        seated,
        lit: current > 0 ? 1 : 0,
        litTo: xs[math.min(current, last)],
        fromEnd: rtl,
      );
    }
    for (var i = 0; i < xs.length; i++) {
      final stud = stadium(
        Rect.fromCircle(center: Offset(xs[i], mid), radius: d / 2),
      );
      m.catalin(
        c,
        m.frame(c, stud, 2.6, true),
        m.colors.neutral,
        PV.rest,
        latch: i < current ? 1 : 0,
      );
    }
  }

  @override
  bool shouldRepaint(_StepsPainter old) =>
      old.m != m ||
      old.seated != seated ||
      old.current != current ||
      old.rtl != rtl ||
      !listEquals(old.xs, xs);
}
