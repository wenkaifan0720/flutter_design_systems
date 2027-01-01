/// Navigation: [StudioScaffold], which chooses between [StudioNavigationBar],
/// [StudioNavigationRail] and [StudioSideNavigation] by the width, with
/// [StudioAppBar] and [StudioTabBar].
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'button.dart';
import 'parts/control_light.dart';
import 'parts/page_measure.dart';
import 'surface.dart';
import 'theme.dart';
import 'lettering.dart';
import 'glyphs.dart';
import 'pointer_light.dart';

/// A destination of the app's navigation.
@immutable
class StudioDestination {
  /// A destination with [icon] and [label].
  const StudioDestination({
    required this.icon,
    required this.label,
    this.selectedIcon,
    this.key,
  });

  /// The key of its button, to find it in a test.
  final Key? key;

  /// The icon.
  final Widget icon;

  /// The icon while selected; null uses [icon].
  final Widget? selectedIcon;

  /// The label.
  final Widget label;
}

// The metal of a bar: full bleed, brushed, its edge toward the content
// catching the light (top) or casting its shadow (bottom).
class _Faceplate extends StatelessWidget {
  const _Faceplate({required this.child, this.style});

  final Widget child;
  final RawStyleOf? style;

  @override
  Widget build(BuildContext context) {
    final c = StudioTheme.of(context).colors;
    final face = StudioDecoration(
      fill: c.bar,
      fillLow: c.barLow,
      depth: StudioDepth.level,
      radius: 0,
      foreground: c.legend,
      brushed: true,
    );
    return RepaintBoundary(
      child: StudioSurface(decoration: style?.on(face) ?? face, child: child),
    );
  }
}

// An app bar's height in [theme]: a control with room above and below.
double _barHeight(StudioThemeData theme) =>
    theme.controlHeight + 2 * StudioSpacing.small + 4;

/// The bar at the top of a page, with its title, a button to go back and other
/// actions.
///
/// ```dart
/// StudioAppBar(title: Text('Library'), actions: [StudioIconButton(icon: const Icon(LucideIcons.search), tooltip: 'Search', onPressed: search)])
/// ```
class StudioAppBar extends StatelessWidget {
  /// An app bar with [title].
  const StudioAppBar({
    super.key,
    this.title,
    this.leading,
    this.actions = const [],
    this.bottom,
    this.automaticallyImplyLeading = true,
    this.style,
  });

  /// The button for [leading] that the route needs: back on a page that was
  /// opened from another, close in a sheet, and null on the first page. [key]
  /// is the key of the button, to find it in a test.
  ///
  /// ```dart
  /// StudioAppBar(title: Text('Episode'), leading: StudioAppBar.autoLeading(context))
  /// ```
  static Widget? autoLeading(BuildContext context, {Key? key}) {
    final words = RawWidgetsLocalizations.of(context);
    return switch (RawRoutePresentation.of(context)) {
      RawRoutePresentation.root => null,
      RawRoutePresentation.pushed => StudioIconButton(
        key: key,
        icon: const StudioGlyph(RawGlyph.back),
        tooltip: words.backButtonTooltip,
        onPressed: () => Navigator.maybePop(context),
      ),
      RawRoutePresentation.sheet => StudioIconButton(
        key: key,
        icon: const StudioGlyph(RawGlyph.close),
        tooltip: words.closeButtonLabel,
        onPressed: () => Navigator.maybePop(context),
      ),
    };
  }

  /// The title of the page.
  final Widget? title;

  /// A widget at the start, in place of the button to go back.
  final Widget? leading;

  /// Buttons at the end.
  final List<Widget> actions;

  /// A widget below the title, usually a [StudioTabBar].
  final Widget? bottom;

  /// Whether it shows [autoLeading] when [leading] is null.
  final bool automaticallyImplyLeading;

  /// Its style, over [StudioComponentThemes.appBar].
  ///
  /// Doesn't use `alignment`, `mouseCursor`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final layered = RawStyleOf([style, theme.components.appBar], const {});
    final height = layered.heightOf(_barHeight(theme));
    final margin = StudioSpacing.pageMargin(MediaQuery.widthOf(context));
    final lead =
        leading ?? (automaticallyImplyLeading ? autoLeading(context) : null);
    return _Faceplate(
      style: layered,
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: height,
              child: Padding(
                padding:
                    layered.padding(Directionality.of(context)) ??
                    EdgeInsets.symmetric(horizontal: margin),
                // On a page's measure: the title over the body's start, the
                // actions over its end.
                child: StudioPageMeasure.hold(
                  context,
                  IconTheme.merge(
                    data: IconThemeData(size: layered.iconSize),
                    child: Row(
                      children: [
                        if (lead != null) ...[
                          lead,
                          const SizedBox(width: StudioSpacing.medium),
                        ],
                        Expanded(
                          child: title == null
                              ? const SizedBox.shrink()
                              : Semantics(
                                  header: true,
                                  child: RawCapCenter(
                                    capHeightFactor: theme.capHeightFactor,
                                    child: StudioSlotText(
                                      title!,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: layered.text(
                                        theme.textTheme.title.copyWith(
                                          fontSize: 18,
                                          height: 24 / 18,
                                          color:
                                              layered.foregroundColor ??
                                              theme.colors.legend,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                        ),
                        for (final (i, a) in actions.indexed) ...[
                          if (i > 0) const SizedBox(width: StudioSpacing.small),
                          a,
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // In the bar's content column: the tabs' first legend under the
            // title's start, the strip's groove ending under the actions'.
            if (bottom case final bottom?)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: margin),
                child: StudioPageMeasure.hold(context, bottom),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('title', studioPlainText(title), defaultValue: null))
      ..add(
        FlagProperty(
          'automaticallyImplyLeading',
          value: automaticallyImplyLeading,
          ifFalse: 'no implied leading',
        ),
      )
      ..add(
        DiagnosticsProperty<StudioStyle>('style', style, defaultValue: null),
      );
  }
}

// A key of a navigation bank: its glyph over its name, its lamp at its top
// corner. Chosen, it is latched in, its lamp lit, its glyph and name lit.
class _BankKey extends StatelessWidget {
  const _BankKey({
    super.key,
    required this.destination,
    required this.selected,
    required this.onPressed,
    required this.style,
  });

  final StudioDestination destination;
  final bool selected;
  final VoidCallback onPressed;
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    selected: selected,
    semanticSelected: selected,
    semanticLabel: studioPlainText(destination.label),
    excludeSemantics: true,
    builder: (context, states, _) => _BankFace(
      destination: destination,
      selected: selected,
      states: states,
      style: style,
    ),
  );
}

// A bank key's face, in its states: the standalone bar's and rail's keys and
// the shell's places paint it.
class _BankFace extends StatelessWidget {
  const _BankFace({
    required this.destination,
    required this.selected,
    required this.states,
    required this.style,
  });

  final StudioDestination destination;
  final bool selected;
  final Set<WidgetState> states;
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf(
      [style],
      {...states, if (selected) WidgetState.selected},
    );
    final pressed = states.contains(WidgetState.pressed);
    final ink = layered.foregroundColor ?? (selected ? c.litLegend : c.onKey);
    final face = layered.on(
      c.keyDecoration
          .copyWith(
            radius: theme.radiusBank - StudioMetrics.recessInset,
            travel: selected || pressed ? 1 : 0,
            foreground: ink,
            // A mouse lays no light round a place's name; the keyboard does.
            focus: studioEdgeLight(
              c,
              states.difference(const {WidgetState.hovered}),
            ),
          )
          .backlitIf(
            c,
            selected,
            focused: states.contains(WidgetState.focused),
          ),
    );
    return AnimatedStudioSurface.inBank(
      style: layered,
      states: states,
      decoration: face,
      child: Stack(
        children: [
          PositionedDirectional(
            top: 6,
            end: 6,
            child: StudioLamp(on: selected, size: 5),
          ),
          Center(
            child: Padding(
              // Room between the legend and the key's walls.
              padding:
                  layered.padding(Directionality.of(context)) ??
                  const EdgeInsets.symmetric(horizontal: StudioSpacing.small),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconTheme.merge(
                    data: IconThemeData(
                      size: layered.iconSize ?? StudioIconSizes.regular,
                      color: ink,
                    ),
                    child: selected
                        ? destination.selectedIcon ?? destination.icon
                        : destination.icon,
                  ),
                  const SizedBox(height: StudioSpacing.hair),
                  // A bank key's legend is engraved: it grows with the
                  // reader's text to half again its size, no more (the
                  // key's height is the bank's), and a word wider than
                  // its key is set smaller, never cut. A screen reader
                  // reads it whole.
                  MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.5,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: StudioSlotText(
                        destination.label,
                        maxLines: 1,
                        textAlign: TextAlign.center,
                        style: layered.text(
                          theme.textTheme.caption.copyWith(
                            fontSize: 12,
                            height: 16 / 12,
                            color: ink,
                            fontWeight: selected
                                ? FontWeight.w600
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// A bank key's height: a key and a little more, or as tall as its glyph and
// its legend at the reader's text size (the legend grows to half again its
// size) need with room round them and a latched key's travel.
double _bankKeyHeight(BuildContext context, StudioThemeData theme) {
  final legend =
      MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.5).scale(12) *
      16 /
      12;
  return math.max(
    theme.controlHeight + 8,
    StudioIconSizes.regular +
        StudioSpacing.hair +
        legend +
        2 * StudioSpacing.tight +
        StudioSpacing.hair,
  );
}

/// A bar with the app's destinations, for the bottom of a phone. The selected
/// one stays down, with its light on.
///
/// ```dart
/// StudioNavigationBar(destinations: places, selectedIndex: tab, onDestinationSelected: go)
/// ```
class StudioNavigationBar extends StatelessWidget {
  /// A bar with [destinations].
  const StudioNavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.style,
  }) : _places = null;

  // A bar round the places ui_core's shell presses ([StudioScaffold]).
  const StudioNavigationBar._shell(this._places, {required this.selectedIndex})
    : destinations = const [],
      onDestinationSelected = _ignore,
      style = null;

  final List<Widget>? _places;

  /// The destinations, in order.
  final List<StudioDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the destination the user pressed.
  final ValueChanged<int> onDestinationSelected;

  /// Its style, over [StudioComponentThemes.navigationBar].
  ///
  /// Also uses `motion`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final layered = RawStyleOf([
      style,
      theme.components.navigationBar,
    ], const {});
    final key = layered.heightOf(_bankKeyHeight(context, theme));
    const inset = StudioMetrics.recessInset;
    final places =
        _places ??
        [
          for (final (i, d) in destinations.indexed)
            RawNavigationItem(
              index: i,
              child: _BankKey(
                key: d.key,
                destination: d,
                selected: i == selectedIndex,
                onPressed: () => onDestinationSelected(i),
                style: style ?? theme.components.navigationBar,
              ),
            ),
        ];
    return _Faceplate(
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            StudioSpacing.medium,
            StudioSpacing.small,
            StudioSpacing.medium,
            StudioSpacing.small,
          ),
          child: RawNavigationGroup(
            mode: RawNavigationMode.bar,
            selectedIndex: selectedIndex,
            count: destinations.length,
            child: StudioSurface(
              decoration: theme.colors.recessDecoration.copyWith(
                radius: StudioTheme.of(context).radiusBank,
              ),
              child: Padding(
                padding: const EdgeInsets.all(inset),
                child: SizedBox(
                  height: key,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (i, place) in places.indexed) ...[
                        if (i > 0) const SizedBox(width: inset),
                        Expanded(child: place),
                      ],
                    ],
                  ),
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
      ..add(IterableProperty<StudioDestination>('destinations', destinations))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onDestinationSelected',
          onDestinationSelected,
        ),
      )
      ..add(
        DiagnosticsProperty<StudioStyle>('style', style, defaultValue: null),
      );
  }
}

/// A narrow column with the app's destinations, for the side of a tablet.
///
/// ```dart
/// StudioNavigationRail(destinations: places, selectedIndex: tab, onDestinationSelected: go)
/// ```
class StudioNavigationRail extends StatelessWidget {
  /// A rail with [destinations].
  const StudioNavigationRail({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.leading,
    this.style,
  }) : _places = null;

  // A rail round the places ui_core's shell presses ([StudioScaffold]).
  const StudioNavigationRail._shell(
    this._places, {
    required this.selectedIndex,
    this.leading,
  }) : destinations = const [],
       onDestinationSelected = _ignore,
       style = null;

  final List<Widget>? _places;

  /// The destinations, in order.
  final List<StudioDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the destination the user pressed.
  final ValueChanged<int> onDestinationSelected;

  /// A widget above the destinations, as a logo.
  final Widget? leading;

  /// Its style, over [StudioComponentThemes.navigationRail].
  ///
  /// Also uses `motion`.
  final StudioStyle? style;

  /// The width.
  static const double width = 92;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final layered = RawStyleOf([
      style,
      theme.components.navigationRail,
    ], const {});
    final key = layered.heightOf(60.0);
    const inset = StudioMetrics.recessInset;
    final places =
        _places ??
        [
          for (final (i, d) in destinations.indexed)
            RawNavigationItem(
              index: i,
              child: _BankKey(
                key: d.key,
                destination: d,
                selected: i == selectedIndex,
                onPressed: () => onDestinationSelected(i),
                style: style ?? theme.components.navigationRail,
              ),
            ),
        ];
    return SizedBox(
      width: width + RawNavigationSafeArea.widthOf(context),
      child: _Faceplate(
        child: RawNavigationSafeArea(
          child: SafeArea(
            // In a low window, as a phone held sideways, the keys scroll.
            child: PrimaryScrollController.none(
              child: RawScrollingBody(
                expand: true,
                minChildHeight: key,
                child: Padding(
                  padding: const EdgeInsets.all(StudioSpacing.medium),
                  child: Column(
                    children: [
                      if (leading != null) ...[
                        leading!,
                        const SizedBox(height: StudioSpacing.large),
                      ],
                      RawNavigationGroup(
                        mode: RawNavigationMode.rail,
                        selectedIndex: selectedIndex,
                        count: destinations.length,
                        child: StudioSurface(
                          decoration: theme.colors.recessDecoration.copyWith(
                            radius: StudioTheme.of(context).radiusBank,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(inset),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (final (i, place) in places.indexed) ...[
                                  if (i > 0) const SizedBox(height: inset),
                                  SizedBox(height: key, child: place),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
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
      ..add(IterableProperty<StudioDestination>('destinations', destinations))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onDestinationSelected',
          onDestinationSelected,
        ),
      )
      ..add(
        DiagnosticsProperty<StudioStyle>('style', style, defaultValue: null),
      );
  }
}

/// A wide column with the app's destinations, for the side of a desktop window.
///
/// ```dart
/// StudioSideNavigation(header: const Text('Roomtone'), destinations: places, selectedIndex: tab, onDestinationSelected: go)
/// ```
class StudioSideNavigation extends StatelessWidget {
  /// A side navigation with [destinations].
  const StudioSideNavigation({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.header,
    this.footer,
    this.style,
  }) : _places = null;

  // Side navigation round the places ui_core's shell presses
  // ([StudioScaffold]).
  const StudioSideNavigation._shell(
    this._places, {
    required this.selectedIndex,
    this.header,
    this.footer,
  }) : destinations = const [],
       onDestinationSelected = _ignore,
       style = null;

  final List<Widget>? _places;

  /// The destinations, in order.
  final List<StudioDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the destination the user pressed.
  final ValueChanged<int> onDestinationSelected;

  /// The app's name or logo, at the top.
  final Widget? header;

  /// A widget at the bottom, as the user's account.
  final Widget? footer;

  /// Its style, over [StudioComponentThemes.sideNavigation].
  ///
  /// Also uses `motion`.
  final StudioStyle? style;

  /// The width.
  static const double width = 248;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([
      style,
      theme.components.sideNavigation,
    ], const {});
    final row = layered.heightOf(theme.controlHeight);
    final places =
        _places ??
        [
          for (final (i, d) in destinations.indexed)
            RawNavigationItem(
              index: i,
              child: _SideRow(
                key: d.key,
                destination: d,
                selected: i == selectedIndex,
                height: row,
                onPressed: () => onDestinationSelected(i),
                style: style ?? theme.components.sideNavigation,
              ),
            ),
        ];
    return SizedBox(
      width: width + RawNavigationSafeArea.widthOf(context),
      child: _Faceplate(
        child: RawNavigationSafeArea(
          child: SafeArea(
            // In a low window the keys scroll between the header and the footer.
            child: PrimaryScrollController.none(
              child: RawScrollingBody(
                expand: true,
                minChildHeight: 96,
                padding: EdgeInsets.fromLTRB(
                  StudioSpacing.medium,
                  header == null ? StudioSpacing.large : 0,
                  StudioSpacing.medium,
                  StudioSpacing.medium,
                ),
                // The header stands in a band as tall as an app bar, so the
                // app's name sits on the line of the page title beside it.
                top: header == null
                    ? null
                    : Padding(
                        padding: const EdgeInsets.only(
                          bottom: StudioSpacing.small,
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: _barHeight(theme),
                          ),
                          child: Padding(
                            padding: const EdgeInsetsDirectional.only(
                              start: StudioSpacing.medium,
                            ),
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              widthFactor: 1,
                              child: DefaultTextStyle.merge(
                                style: theme.textTheme.title.copyWith(
                                  color: c.legend,
                                ),
                                child: header!,
                              ),
                            ),
                          ),
                        ),
                      ),
                bottom: footer,
                child: RawNavigationGroup(
                  mode: RawNavigationMode.sidebar,
                  selectedIndex: selectedIndex,
                  count: destinations.length,
                  child: StudioSurface(
                    decoration: c.recessDecoration.copyWith(
                      radius: StudioTheme.of(context).radiusBank,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(StudioMetrics.recessInset),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final (i, place) in places.indexed)
                            Padding(
                              padding: EdgeInsets.only(
                                bottom: i == places.length - 1
                                    ? 0
                                    : StudioMetrics.recessInset,
                              ),
                              child: place,
                            ),
                        ],
                      ),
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

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<StudioDestination>('destinations', destinations))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onDestinationSelected',
          onDestinationSelected,
        ),
      )
      ..add(
        DiagnosticsProperty<StudioStyle>('style', style, defaultValue: null),
      );
  }
}

class _SideRow extends StatelessWidget {
  const _SideRow({
    super.key,
    required this.destination,
    required this.selected,
    required this.height,
    required this.onPressed,
    required this.style,
  });

  final StudioDestination destination;
  final bool selected;
  final double height;
  final VoidCallback onPressed;
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    selected: selected,
    semanticSelected: selected,
    semanticLabel: studioPlainText(destination.label),
    excludeSemantics: true,
    builder: (context, states, _) => _SideFace(
      destination: destination,
      selected: selected,
      states: states,
      height: height,
      style: style,
    ),
  );
}

// A side row's face, in its states: the standalone side navigation's rows
// and the shell's places paint it.
class _SideFace extends StatelessWidget {
  const _SideFace({
    required this.destination,
    required this.selected,
    required this.states,
    required this.height,
    required this.style,
  });

  final StudioDestination destination;
  final bool selected;
  final Set<WidgetState> states;
  final double height;
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf(
      [style],
      {...states, if (selected) WidgetState.selected},
    );
    final pressed = states.contains(WidgetState.pressed);
    // A key of the column: latched in and lit when chosen, as the bank's
    // and the rail's are.
    final ink = layered.foregroundColor ?? (selected ? c.litLegend : c.onKey);
    final face = layered.on(
      c.keyDecoration
          .copyWith(
            radius: theme.radiusBank - StudioMetrics.recessInset,
            travel: selected || pressed ? 1 : 0,
            foreground: ink,
            focus: studioEdgeLight(c, states),
          )
          .backlitIf(
            c,
            selected,
            focused: states.contains(WidgetState.focused),
          ),
    );
    return SizedBox(
      height: height,
      child: AnimatedStudioSurface.inBank(
        style: layered,
        states: states,
        decoration: face,
        child: Padding(
          padding:
              layered.padding(Directionality.of(context)) ??
              const EdgeInsets.symmetric(horizontal: StudioSpacing.medium),
          child: Row(
            children: [
              IconTheme.merge(
                data: IconThemeData(
                  size: layered.iconSize ?? StudioIconSizes.regular,
                  color: ink,
                ),
                child: selected
                    ? destination.selectedIcon ?? destination.icon
                    : destination.icon,
              ),
              const SizedBox(width: StudioSpacing.medium),
              Expanded(
                child: RawCapCenter(
                  capHeightFactor: theme.capHeightFactor,
                  child: StudioSlotText(
                    destination.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: layered.text(
                      theme.textTheme.label.copyWith(
                        color: ink,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
              StudioLamp(on: selected, size: StudioMetrics.lampSize),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tabs side by side. A light below the selected one slides to the next. The
/// left and right arrow keys move between them.
///
/// A tab is a [Text] or any widget, as a [Row] of an [Icon] and a [Text].
///
/// ```dart
/// StudioTabBar(tabs: const [Text('Notes'), Text('Chapters')], selectedIndex: tab, onChanged: (i) => setState(() => tab = i))
/// ```
class StudioTabBar extends StatefulWidget {
  /// A tab bar with [tabs].
  const StudioTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
    this.style,
  });

  /// The labels, in order: each a [Text] or any widget.
  final List<Widget> tabs;

  /// The index of the selected tab.
  final int selectedIndex;

  /// Called with the index of the tab the user pressed.
  final ValueChanged<int> onChanged;

  /// Its style, over [StudioComponentThemes.tabBar].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize` and `tapTargetSize`.
  final StudioStyle? style;

  @override
  State<StudioTabBar> createState() => _StudioTabBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<Widget>('tabs', tabs))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(ObjectFlagProperty<ValueChanged<int>>.has('onChanged', onChanged))
      ..add(
        DiagnosticsProperty<StudioStyle>('style', style, defaultValue: null),
      );
  }
}

class _StudioTabBarState extends State<StudioTabBar>
    with TickerProviderStateMixin {
  late RawTabController _controller = _make();
  final List<GlobalKey> _keys = [];
  final GlobalKey _row = GlobalKey();
  final ValueNotifier<double> _scrollOffset = ValueNotifier(0);

  RawTabController _make() => RawTabController(
    motion: RawMotion.spring(
      dampingRatio: StudioTheme.of(context).motion.move.dampingRatio,
      stiffness: StudioTheme.of(context).motion.move.stiffness,
    ),
    length: widget.tabs.length,
    initialIndex: widget.selectedIndex,
    vsync: this,
  )..addListener(_chosen);

  @override
  void didUpdateWidget(StudioTabBar old) {
    super.didUpdateWidget(old);
    if (widget.tabs.length != _controller.length) {
      final gone = _controller..removeListener(_chosen);
      _controller = _make();
      WidgetsBinding.instance.addPostFrameCallback((_) => gone.dispose());
    } else if (_controller.index != widget.selectedIndex) {
      // A choice made elsewhere (a page swiped, a parent): the bar of light
      // slides to it on its spring.
      _controller.animateTo(widget.selectedIndex);
    }
  }

  @override
  void dispose() {
    _scrollOffset.dispose();
    _controller
      ..removeListener(_chosen)
      ..dispose();
    super.dispose();
  }

  // The bar chose a tab (a press, the arrows): the page hears it; a page
  // that keeps its own choice puts the bar back.
  void _chosen() {
    final i = _controller.index;
    if (i == widget.selectedIndex) return;
    widget.onChanged(i);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _controller.index != widget.selectedIndex) {
        _controller.index = widget.selectedIndex;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    while (_keys.length < widget.tabs.length) {
      _keys.add(GlobalKey());
    }
    final layered = RawStyleOf([
      widget.style,
      theme.components.tabBar,
    ], const {});
    // One weight chosen or not: choosing never moves the legends beside it.
    final words = layered.text(
      theme.textTheme.label.copyWith(fontWeight: FontWeight.w600),
    );
    // Larger text grows the tabs, its line clear of the lit bar.
    final height = math.max(
      layered.heightOf(theme.controlHeight),
      MediaQuery.textScalerOf(context).scale(words.fontSize!) *
              (words.height ?? 1.2) +
          2 * StudioSpacing.tight,
    );
    // The gap from a legend's words to its neighbour's is twice this.
    const half = StudioSpacing.regular;
    final bar = layered.backgroundColor ?? c.indicator;
    return SizedBox(
      height: height + 2,
      child: NotificationListener<ScrollNotification>(
        onNotification: (notice) {
          if (notice.depth == 0 && notice.metrics.axis == Axis.horizontal) {
            _scrollOffset.value = notice.metrics.pixels;
          }
          return false;
        },
        child: Stack(
          key: _row,
          clipBehavior: Clip.none,
          children: [
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: StudioGroove(),
            ),
            // The lit bar, under the chosen legend, on the tabs' spring.
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _TabLightPainter(
                    at: _controller.animation,
                    scrollOffset: _scrollOffset,
                    tabs: _keys.take(widget.tabs.length).toList(),
                    row: _row,
                    color: bar,
                  ),
                ),
              ),
            ),
            // The tabs stand in the content column: the first legend's words
            // start on its edge, with room for the indicator beneath them.
            LayoutBuilder(
              builder: (context, constraints) => SizedBox(
                width: constraints.hasBoundedWidth
                    ? constraints.maxWidth
                    : null,
                child: RawTabBar(
                  isScrollable: true,
                  scrollInsets: EdgeInsets.zero,
                  controller: _controller,
                  tabs: [
                    for (final tab in widget.tabs)
                      RawTab(label: studioPlainText(tab) ?? ''),
                  ],
                  tabBuilder: (context, tab, details) {
                    final i = details.index;
                    final chosen = i == widget.selectedIndex;
                    final states = details.states;
                    final pressed = states.contains(WidgetState.pressed);
                    // A press brings an unlit legend up to full ink and dims
                    // a lit one a little, as a backlit legend under a thumb.
                    final Color ink;
                    if (chosen) {
                      ink = pressed
                          ? Color.lerp(c.litLegend, c.legend, 0.4)!
                          : c.litLegend;
                    } else {
                      // An unlit legend warms under a pointer and lights with the keyboard on it; the line under
                      // it is the keyboard's alone.
                      ink = pressed
                          ? c.legend
                          : layered.foregroundColor ??
                                Color.lerp(
                                  c.legendMuted,
                                  c.litLegend,
                                  studioControlLight(states),
                                )!;
                    }
                    return RawTapTargetPadding(
                      minSize: studioMinTapTargetSize(
                        context,
                        RawStyleOf([
                          widget.style,
                          theme.components.tabBar,
                        ], states).tapTargetSize,
                      ),
                      child: SizedBox(
                        height: height,
                        child: Padding(
                          padding:
                              layered.padding(Directionality.of(context)) ??
                              EdgeInsetsDirectional.only(
                                start: i == 0 ? 0 : half,
                                end: half,
                              ),
                          child: Center(
                            widthFactor: 1,
                            child: CustomPaint(
                              key: _keys[i],
                              painter: _TabKeysLight(
                                color: bar,
                                on: states.contains(WidgetState.focused),
                                height: height,
                              ),
                              foregroundPainter: _TabLegendLight(
                                color: Color.lerp(
                                  bar,
                                  const Color(0xFFFFFFFF),
                                  0.5,
                                )!,
                                amount: studioControlLight(
                                  states.difference(const {
                                    WidgetState.hovered,
                                  }),
                                ),
                                height: height,
                              ),
                              child: TweenAnimationBuilder<Color?>(
                                tween: ColorTween(end: ink),
                                duration: rawReduceMotionOf(context)
                                    ? Duration.zero
                                    : const Duration(milliseconds: 140),
                                builder: (context, color, _) {
                                  return IconTheme.merge(
                                    data: IconThemeData(
                                      color: color,
                                      size:
                                          layered.iconSize ??
                                          StudioIconSizes.small,
                                    ),
                                    child: Directionality(
                                      textDirection: RawTabBar.labelDirectionOf(
                                        context,
                                        tab.label,
                                      ),
                                      child: StudioSlotText(
                                        widget.tabs[i],
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: words.copyWith(color: color),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// The keyboard's light on a tab: it rises out of the groove under the legend, as it does along a row's front edge.
class _TabKeysLight extends CustomPainter {
  const _TabKeysLight({
    required this.color,
    required this.on,
    required this.height,
  });
  final Color color;
  final bool on;
  final double height;

  @override
  void paint(Canvas canvas, Size size) {
    if (!on) return;
    final foot = (height + size.height) / 2;
    final light = Rect.fromLTRB(
      -StudioSpacing.tight,
      foot - math.min(18, height * .45),
      size.width + StudioSpacing.tight,
      foot,
    );
    canvas
      ..drawRect(
        light,
        Paint()
          ..shader = RawLinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color.withValues(alpha: 0), color.withValues(alpha: .6)],
          ).createShader(light),
      )
      ..drawRect(
        Rect.fromLTRB(light.left, foot - 3, light.right, foot + 2),
        Paint()
          ..color = color
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );
  }

  @override
  bool shouldRepaint(_TabKeysLight old) =>
      old.color != color || old.on != on || old.height != height;
}

// The brighter centre of the indicator lies in the groove beneath the legend.
class _TabLegendLight extends CustomPainter {
  const _TabLegendLight({
    required this.color,
    required this.amount,
    required this.height,
  });
  final Color color;
  final double amount;
  final double height;

  @override
  void paint(Canvas canvas, Size size) {
    if (amount == 0) return;
    final y = (height + size.height) / 2 - 0.5;
    canvas.drawLine(
      Offset(-StudioSpacing.tight + 1, y),
      Offset(size.width + StudioSpacing.tight - 1, y),
      Paint()
        ..strokeWidth = 1.5
        ..color = color.withValues(alpha: amount),
    );
  }

  @override
  bool shouldRepaint(_TabLegendLight old) =>
      old.color != color || old.amount != amount || old.height != height;
}

class _TabLightPainter extends CustomPainter {
  _TabLightPainter({
    required this.at,
    required Listenable scrollOffset,
    required this.tabs,
    required this.row,
    required this.color,
  }) : super(repaint: Listenable.merge([at, scrollOffset]));

  // Where the selection stands: a tab's index at rest, between two as the
  // spring runs.
  final Animation<double> at;
  final List<GlobalKey> tabs;
  final GlobalKey row;
  final Color color;

  // The tabs' boxes in the painter's frame, read at paint time, after
  // layout: the bar stands under the legends as they are laid out now.
  List<Rect> _rects() {
    final stack = row.currentContext?.findRenderObject() as RenderBox?;
    if (stack == null || !stack.hasSize) {
      return const [];
    }
    final rects = <Rect>[];
    for (final key in tabs) {
      final tab = key.currentContext?.findRenderObject() as RenderBox?;
      if (tab == null || !tab.hasSize || !tab.attached) return const [];
      rects.add(tab.localToGlobal(Offset.zero, ancestor: stack) & tab.size);
    }
    return rects;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final rects = _rects();
    if (rects.isEmpty) return;
    // Keep a scrolled-away legend's glow inside the same focus margin as
    // StudioStrip. A strip that fits can still paint its light past the edge.
    if (rects.any((r) => r.left < 0 || r.right > size.width)) {
      canvas.clipRect((Offset.zero & size).inflate(3.5));
    }
    final at = this.at.value;
    final i = at.floor().clamp(0, rects.length - 1);
    final j = (i + 1).clamp(0, rects.length - 1);
    final t = (at - i).clamp(0.0, 1.0);
    final a = rects[i].inflate(StudioSpacing.tight);
    final b = rects[j].inflate(StudioSpacing.tight);
    final left = a.left + (b.left - a.left) * t;
    final right = a.right + (b.right - a.right) * t;
    final r = RRect.fromLTRBR(
      left,
      size.height - 4,
      right,
      size.height - 1,
      const Radius.circular(1.5),
    );
    paintSoftShadow(
      canvas,
      r.inflate(1),
      color: color.withValues(alpha: 0.45),
      sigma: 3,
    );
    canvas.drawRRect(r, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_TabLightPainter old) => true;
}

/// A page with an app bar and the app's navigation, which follows the width of
/// the window: a [StudioNavigationBar] below 600, a [StudioNavigationRail]
/// below 1024 and a [StudioSideNavigation] above.
///
/// The navigation is one Tab stop. The arrow keys move in it, and F6 moves
/// between it and the page. With [StudioScaffold.branches] each destination
/// keeps its own pages.
///
/// ```dart
/// StudioScaffold(destinations: places, selectedIndex: tab, onDestinationSelected: go, appBar: const StudioAppBar(title: Text('Home')), body: page)
/// ```
class StudioScaffold extends StatelessWidget {
  /// A page with [body].
  const StudioScaffold({
    super.key,
    required Widget this.body,
    this.appBar,
    this.destinations = const [],
    this.selectedIndex = 0,
    this.onDestinationSelected,
    this.header,
    this.navigationFooter,
    this.bottom,
    this.style,
  }) : branches = null,
       navigatorKeys = null,
       backBehavior = RawBranchBackBehavior.firstDestination;

  /// Its style, over [StudioComponentThemes.screen].
  final StudioStyle? style;

  /// A page whose destinations each have a navigator, which begins with a page
  /// of [branches]. A page opened there keeps the rail or the side navigation
  /// beside it, but covers the bar of a phone.
  ///
  /// ```dart
  /// StudioScaffold.branches(destinations: places, selectedIndex: tab, onDestinationSelected: go, branches: [(context) => const HomePage(), (context) => const LibraryPage()])
  /// ```
  const StudioScaffold.branches({
    super.key,
    required List<WidgetBuilder> this.branches,
    required this.destinations,
    required ValueChanged<int> this.onDestinationSelected,
    this.selectedIndex = 0,
    this.navigatorKeys,
    this.backBehavior = RawBranchBackBehavior.firstDestination,
    this.header,
    this.navigationFooter,
    this.style,
  }) : body = null,
       appBar = null,
       bottom = null;

  /// The content; null with [branches].
  final Widget? body;

  /// The first page of each destination; null with [body].
  final List<WidgetBuilder>? branches;

  /// Keys for the navigators, to open a page from outside; null uses its own.
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// Where going back leads from the first page of a destination.
  final RawBranchBackBehavior backBehavior;

  /// The bar at the top, usually a [StudioAppBar].
  final Widget? appBar;

  /// The destinations of the app; empty shows no navigation.
  final List<StudioDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the destination the user pressed.
  final ValueChanged<int>? onDestinationSelected;

  /// The app's name or logo, at the top of the rail or the side navigation.
  final Widget? header;

  /// A widget at the bottom of the side navigation.
  final Widget? navigationFooter;

  /// A widget at the bottom of the page, above the navigation bar, as buttons
  /// to play a recording.
  final Widget? bottom;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.screen,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final width = MediaQuery.widthOf(context);
    final places = destinations.isNotEmpty && onDestinationSelected != null;
    final branches = this.branches;
    Widget pageOf(Widget body) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?appBar,
        Expanded(
          child: RepaintBoundary(
            child: StudioSurface(
              decoration:
                  RawStyleOf([
                    style,
                    StudioTheme.of(context).components.screen,
                  ], const {}).reliefOn(
                    StudioDecoration(
                      fill: c.panel,
                      fillLow: c.panelLow,
                      depth: StudioDepth.level,
                      radius: 0,
                      brushed: true,
                      foreground: c.legend,
                    ),
                  ),
              // The body a semantics container of its own: a navigator in it
              // (a desk's pages) puts a modal barrier over its routes, which
              // would otherwise hide the places beside it from a screen
              // reader. Its routes keep nodes of their own, as the app's
              // navigator's do: merged into the body, a route gains a node
              // only when a list opens over it, and on the web the focused
              // field's input moves into that node and loses its focus.
              child: SizedBox.expand(
                child: Semantics(
                  container: true,
                  explicitChildNodes: true,
                  child: body,
                ),
              ),
            ),
          ),
        ),
        ?bottom,
      ],
    );
    if (!places && branches == null) {
      return ColoredBox(color: c.chassis, child: pageOf(body!));
    }
    // Studio's own widths: the rail from 600, the side navigation from 1024
    // (ui_core's classes open the sidebar at 1200).
    final mode = width < StudioMetrics.tablet
        ? RawNavigationMode.bar
        : width < StudioMetrics.desk
        ? RawNavigationMode.rail
        : RawNavigationMode.sidebar;
    // The chassis between two modules: a seam, dark, its far lip lit.
    final seam = SizedBox(
      width: 3,
      child: Row(
        children: [
          Expanded(flex: 2, child: ColoredBox(color: c.chassisLow)),
          Expanded(
            child: ColoredBox(
              color: c.edgeLight.withValues(alpha: c.edgeLight.a * 0.5),
            ),
          ),
        ],
      ),
    );
    final shellPlaces = [
      for (final d in destinations)
        RawNavigationDestination(
          label: (studioPlainText(d.label) ?? ''),
          // ui_core's shell reads no glyph (Studio paints its own); the
          // place's own widgets are passed on.
          icon: d.icon,
          selectedIcon: d.selectedIcon,
          data: d,
        ),
    ];
    Widget destinationBuilder(
      BuildContext context,
      RawNavigationDestination destination,
      RawDestinationDetails details,
    ) {
      final d = destination.data! as StudioDestination;
      final selected = details.states.contains(WidgetState.selected);
      return KeyedSubtree(
        key: d.key,
        child: details.mode == RawNavigationMode.sidebar
            ? _SideFace(
                destination: d,
                selected: selected,
                states: details.states,
                height:
                    RawStyleOf([
                      theme.components.sideNavigation,
                    ], const {}).minimumSize?.height ??
                    theme.controlHeight,
                style: theme.components.sideNavigation,
              )
            : _BankFace(
                destination: d,
                selected: selected,
                states: details.states,
                style: details.mode == RawNavigationMode.bar
                    ? theme.components.navigationBar
                    : theme.components.navigationRail,
              ),
      );
    }

    Widget navigationBuilder(
      BuildContext context,
      RawNavigationDetails details,
    ) => switch (details.mode) {
      // The shell never asks for a header across the top (it keeps
      // ui_core's widths); were it to, the bar would stand for it.
      RawNavigationMode.bar ||
      RawNavigationMode.top => StudioNavigationBar._shell(
        details.destinations,
        selectedIndex: details.selectedIndex,
      ),
      RawNavigationMode.rail => Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StudioNavigationRail._shell(
            details.destinations,
            selectedIndex: details.selectedIndex,
            leading: header == null
                ? null
                : DefaultTextStyle.merge(
                    style: theme.textTheme.caption.copyWith(color: c.legend),
                    child: header!,
                  ),
          ),
          seam,
        ],
      ),
      RawNavigationMode.sidebar => Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StudioSideNavigation._shell(
            details.destinations,
            selectedIndex: details.selectedIndex,
            header: header,
            footer: navigationFooter,
          ),
          seam,
        ],
      ),
    };
    return ColoredBox(
      color: c.chassis,
      child: branches == null
          ? RawAdaptiveShell(
              navigationMotion: RawMotion.spring(
                dampingRatio: StudioTheme.of(context).motion.move.dampingRatio,
                stiffness: StudioTheme.of(context).motion.move.stiffness,
              ),
              mode: mode,
              destinations: shellPlaces,
              selectedIndex: selectedIndex,
              onDestinationSelected: onDestinationSelected,
              destinationBuilder: destinationBuilder,
              navigationBuilder: navigationBuilder,
              body: pageOf(body!),
            )
          // Each route draws its own screen's panel.
          : RawAdaptiveShell.branches(
              navigationMotion: RawMotion.spring(
                dampingRatio: StudioTheme.of(context).motion.move.dampingRatio,
                stiffness: StudioTheme.of(context).motion.move.stiffness,
              ),
              mode: mode,
              destinations: shellPlaces,
              selectedIndex: selectedIndex,
              onDestinationSelected: onDestinationSelected,
              destinationBuilder: destinationBuilder,
              navigationBuilder: navigationBuilder,
              branches: branches,
              navigatorKeys: navigatorKeys,
              backBehavior: backBehavior,
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<StudioDestination>('destinations', destinations))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onDestinationSelected',
          onDestinationSelected,
        ),
      );
  }
}

// What a standalone part's unused callback is: the shell's places press
// themselves.
void _ignore(int _) {}

// A glyph's data for ui_core's destination: an [Icon]'s, else none (Studio
// paints its destinations' glyphs itself).
