/// Claymorphism's navigation: the bar at the top of a page, the bar, the rail
/// and the sidebar with an app's destinations, the scaffold that chooses
/// between them, and tabs.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'fonts.dart';
import 'shared/corners.dart';
import 'shared/glyph_slot.dart';
import 'shared/mound.dart';
import 'shared/page_column.dart';
import 'shared/slot.dart';
import 'surface.dart';
import 'theme.dart';

/// The bar at the top of a page, with a back button, the [title] and buttons,
/// [actions]. With [large] the title is below the bar in a larger size, except
/// on a desktop.
///
/// It is as wide as the content of its [ClayScreen].
///
/// ```dart
/// ClayTopBar(title: const Text('Habits'), onBack: () {})
/// ```
class ClayTopBar extends StatelessWidget {
  /// A bar with [title].
  const ClayTopBar({
    super.key,
    required this.title,
    this.onBack,
    this.leading,
    this.actions = const [],
    this.large = false,
    this.bottom,
    this.style,
  });

  /// A back button for a page that was opened, a close button for one in a
  /// sheet, and null for the first page of an app. For [leading].
  ///
  /// ```dart
  /// ClayTopBar(title: const Text('Edit habit'), leading: ClayTopBar.autoLeading(context))
  /// ```
  static Widget? autoLeading(BuildContext context, {Key? key}) {
    final presentation = RawRoutePresentation.of(context);
    if (presentation == RawRoutePresentation.root) return null;
    final close = presentation == RawRoutePresentation.sheet;
    final words = RawWidgetsLocalizations.of(context);
    return _way(
      context,
      key: key,
      onPressed: () => Navigator.of(context).maybePop(),
      tooltip: close ? words.closeButtonLabel : words.backButtonTooltip,
      close: close,
    );
  }

  static Widget _way(
    BuildContext context, {
    Key? key,
    required VoidCallback? onPressed,
    required String tooltip,
    bool close = false,
  }) {
    return ClayIconButton(
      key: key,
      onPressed: onPressed,
      tooltip: tooltip,
      icon: clayGlyph(
        context,
        close ? RawGlyph.close : RawGlyph.back,
        size: 20,
      ),
    );
  }

  /// The title.
  final Widget title;

  /// Called by the back button; null shows none, unless you set [leading].
  final VoidCallback? onBack;

  /// A widget at the start, in place of the back button.
  final Widget? leading;

  /// Buttons at the end, usually [ClayIconButton]s.
  final List<Widget> actions;

  /// Whether the title is below the bar in a larger size, for the first page of
  /// a destination.
  final bool large;

  /// A widget below the title, such as a search field or tabs.
  final Widget? bottom;

  /// The style; it overrides [ClayThemeData.topBarStyle]. Uses only
  /// `backgroundColor`, `foregroundColor`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `textStyle`.
  final ClayStyle? style;

  /// The height, without the space for the phone's status bar.
  static const double height = 64;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.topBarStyle], const {});
    final top = MediaQuery.paddingOf(context).top;
    final width = MediaQuery.sizeOf(context).width;
    final margin = ClaySpacing.pageMargin(width);
    final own = ClayPageColumn.maxWidthOf(context);
    final large = this.large && width < ClayMetrics.sidebarBreakpoint;
    final ink = layered.foregroundColor ?? c.text;
    final lead =
        leading ??
        (onBack == null
            ? null
            : _way(
                context,
                onPressed: onBack,
                tooltip: RawWidgetsLocalizations.of(context).backButtonTooltip,
              ));
    // The title's padding, in the row and under it when large.
    final pad = layered.padding(Directionality.of(context));
    final row = ConstrainedBox(
      constraints: layered.boxOf(const BoxConstraints.tightFor(height: height)),
      child: Row(
        children: [
          if (lead != null)
            Padding(
              padding: EdgeInsetsDirectional.only(start: margin),
              child: lead,
            ),
          Expanded(
            child: large
                ? const SizedBox.shrink()
                : Padding(
                    padding:
                        pad ??
                        EdgeInsetsDirectional.only(
                          start: lead == null ? margin : ClaySpacing.medium,
                          end: ClaySpacing.small,
                        ),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Semantics(
                        header: true,
                        child: claySlot(
                          title,
                          theme.textTheme.title
                              .copyWith(color: ink)
                              .merge(layered.textStyle),
                          (w, s) => RawCapCenter(
                            capHeightFactor: ClayTheme.of(context)
                                .capHeightFactor,
                            child: Text(
                              w,
                              textScaler: MediaQuery.textScalerOf(context)
                                  .clamp(maxScaleFactor: 1.5),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: s,
                            ),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
          ),
          for (final (i, action) in actions.indexed) ...[
            if (i > 0) const SizedBox(width: ClaySpacing.small),
            action,
          ],
          SizedBox(width: actions.isEmpty ? 0 : margin),
        ],
      ),
    );
    return ColoredBox(
      color: layered.backgroundColor ?? c.background,
      child: Padding(
        padding: EdgeInsets.only(top: top),
        // On a tablet and a desk the bar stands on the page's column
        // ([ClayMetrics.pageWidth] in its margins), as the page's body does.
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: ClayMetrics.pageWidth + 2 * margin,
            ),
            // On a page held to a column of its own, at that column.
            child: clayOwnColumn(
              margin: margin,
              maxWidth: own,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  row,
                  if (large)
                    Padding(
                      padding:
                          pad ??
                          EdgeInsetsDirectional.only(
                            start: margin,
                            end: margin,
                            bottom: ClaySpacing.medium,
                          ),
                      child: Semantics(
                        header: true,
                        child: claySlot(
                          title,
                          theme.textTheme.display
                              .copyWith(color: ink)
                              .merge(layered.textStyle),
                          (w, s) => Text(
                            w,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: s,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  if (bottom != null)
                    Padding(
                      padding: EdgeInsetsDirectional.only(
                        start: margin,
                        end: margin,
                        bottom: ClaySpacing.medium,
                      ),
                      child: bottom,
                    ),
                ],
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
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(FlagProperty('large', value: large, ifTrue: 'large'))
      ..add(FlagProperty('back', value: onBack != null, ifTrue: 'back'));
  }
}

// What ui_core's destination carries for a glyph Clay's places draw from their
// own widget.
/// A destination of an app, for a [ClayNavigationBar], a [ClayNavigationRail],
/// a [ClaySidebar] or a [ClayScaffold].
@immutable
class ClayDestination {
  /// A destination with [icon] and [label].
  const ClayDestination({
    required this.icon,
    required this.label,
    this.selectedIcon,
    this.key,
  });

  /// The key of its button, to find it in a test.
  final Key? key;

  /// The icon.
  final Widget icon;

  /// The icon while the destination is selected; null uses [icon].
  final Widget? selectedIcon;

  /// The label.
  final Widget label;
}

// A place's control: one press target.
class _Place extends StatelessWidget {
  const _Place({
    required this.destination,
    required this.chosen,
    required this.onPressed,
    required this.face,
  });

  final ClayDestination destination;
  final bool chosen;
  final VoidCallback onPressed;
  final Widget Function(Set<WidgetState> states) face;

  @override
  Widget build(BuildContext context) => KeyedSubtree(
    key: destination.key,
    child: RawButton(
      onPressed: onPressed,
      selected: chosen,
      semanticSelected: chosen,
      semanticLabel: clayTextOf(destination.label),
      excludeSemantics: true,
      builder: (context, states, _) => face(states),
    ),
  );
}

// How wide the widest of [names] is at the reader's text size, chosen.
double _widestOf(BuildContext context, List<Widget> names, TextStyle style) {
  final painter = TextPainter(
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(context),
  );
  var widest = 0.0;
  for (final name in names) {
    painter
      ..text = TextSpan(
        text: clayDrawnTextOf(name) ?? '',
        style: style.copyWith(
          fontWeight: FontWeight.w600,
          fontVariations: clayWeight(FontWeight.w600),
        ),
      )
      ..layout();
    widest = math.max(widest, painter.width);
  }
  painter.dispose();
  return widest;
}

// One of a row of names. It takes as much width as the [widest], so that where
// that one has no room all of them shrink by the same.
class _OneSize extends StatelessWidget {
  const _OneSize({required this.widest, required this.child});

  final double widest;
  final Widget child;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: ConstrainedBox(
      constraints: BoxConstraints(minWidth: widest),
      child: Center(widthFactor: 1, heightFactor: 1, child: child),
    ),
  );
}

// A dock place: glyph over name; the chosen one on a warm raised pill.
class _DockFace extends StatelessWidget {
  const _DockFace({
    required this.destination,
    required this.states,
    required this.style,
    required this.among,
    this.within,
  });

  // All the bar's places, for one size of name.
  final List<ClayDestination> among;

  // The pill's corners under a bar whose style outlines it: the bar's less
  // the inset (family rule 8).
  final ClaySurfaceDecoration? within;

  final ClayDestination destination;
  final Set<WidgetState> states;
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final chosen = states.contains(WidgetState.selected);
    final layered = RawStyleOf([style, theme.navigationBarStyle], states);
    final ink = chosen ? (layered.foregroundColor ?? c.text) : c.textSecondary;
    final weight = chosen ? FontWeight.w600 : FontWeight.w500;
    final name = theme.textTheme.caption.merge(layered.textStyle);
    final pill = layered.backgroundColor ?? clayChosenFill(c);
    // The pill in the style's outline, line, depth and shadows.
    return RawTapTargetPadding(
      child: Padding(
        padding: const EdgeInsets.all(ClaySpacing.tight),
        child: AnimatedClaySurface(
          decoration:
              clayStyledDecoration(
                chosen
                    ? ClaySurfaceDecoration.raised(c, color: pill, radius: 22)
                    : clayMound(c, clayStill(states), radius: 22),
                theme,
                layered,
                RawCorner.full,
              ).copyWith(
                radius: within?.radius,
                shape: within?.shape,
                press: states.contains(WidgetState.pressed) ? 1 : 0,
                focus: states.contains(WidgetState.focused) ? 1 : 0,
              ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ClayGlyphSlot(
                chosen
                    ? destination.selectedIcon ?? destination.icon
                    : destination.icon,
                size: layered.iconSize ?? 22,
                color: ink,
              ),
              const SizedBox(height: ClaySpacing.hairline),
              // Where a name is too wide for its place (large text) all of the
              // bar's shrink as much, so each is whole and none is smaller than
              // the next. They keep clear of the pill's round ends.
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: ClaySpacing.tight,
                ),
                child: _OneSize(
                  widest: _widestOf(context, [
                    for (final d in among) d.label,
                  ], name),
                  child: claySlot(
                    destination.label,
                    theme.textTheme.caption
                        .copyWith(
                          fontWeight: weight,
                          fontVariations: clayWeight(weight),
                        )
                        .merge(layered.textStyle)
                        .copyWith(color: ink),
                    (w, s) => Text(w, maxLines: 1, style: s),
                    maxLines: 1,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// A rail place: a pill round the glyph, the name under it; the chosen pill
// rises as white clay out of the ground.
class _RailFace extends StatelessWidget {
  const _RailFace({
    required this.destination,
    required this.states,
    required this.style,
  });

  final ClayDestination destination;
  final Set<WidgetState> states;
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final chosen = states.contains(WidgetState.selected);
    final layered = RawStyleOf([style, theme.navigationRailStyle], states);
    final ink = chosen ? (layered.foregroundColor ?? c.text) : c.textSecondary;
    final weight = chosen ? FontWeight.w600 : FontWeight.w500;
    // The pill in the style's outline, line, depth and shadows.
    final face =
        clayStyledDecoration(
          chosen
              ? ClaySurfaceDecoration.raised(
                  c,
                  color: layered.backgroundColor ?? c.risen,
                  radius: 18,
                )
              : clayMound(c, clayStill(states), radius: 18),
          theme,
          layered,
          RawCorner.full,
        ).copyWith(
          press: states.contains(WidgetState.pressed) ? 1 : 0,
          focus: states.contains(WidgetState.focused) ? 1 : 0,
        );
    final pill = layered.sizeOf(const Size(60, 36));
    return RawTapTargetPadding(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: pill.width,
            height: pill.height,
            child: AnimatedClaySurface(
              decoration: face,
              child: Center(
                child: ClayGlyphSlot(
                  chosen
                      ? destination.selectedIcon ?? destination.icon
                      : destination.icon,
                  size: layered.iconSize ?? 22,
                  color: ink,
                ),
              ),
            ),
          ),
          const SizedBox(height: ClaySpacing.tight),
          claySlot(
            destination.label,
            theme.textTheme.caption
                .copyWith(
                  fontWeight: weight,
                  fontVariations: clayWeight(weight),
                )
                .merge(layered.textStyle)
                .copyWith(color: ink),
            (w, s) => Text(
              w,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: s,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// A sidebar place: a row, glyph and name; the chosen row rises as white
// clay out of the ground.
class _SideFace extends StatelessWidget {
  const _SideFace({
    required this.destination,
    required this.states,
    required this.style,
  });

  final ClayDestination destination;
  final Set<WidgetState> states;
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final chosen = states.contains(WidgetState.selected);
    final layered = RawStyleOf([style, theme.sidebarStyle], states);
    final ink = chosen ? (layered.foregroundColor ?? c.text) : c.textSecondary;
    final weight = chosen ? FontWeight.w600 : FontWeight.w500;
    // The row in the style's outline, line, depth and shadows.
    final face =
        clayStyledDecoration(
          chosen
              ? ClaySurfaceDecoration.raised(
                  c,
                  color: layered.backgroundColor ?? c.risen,
                  radius: theme.shapeScheme.corners.medium,
                )
              : clayMound(c, states, radius: theme.shapeScheme.corners.medium),
          theme,
          layered,
          RawCorner.medium,
        ).copyWith(
          press: states.contains(WidgetState.pressed) ? 1 : 0,
          focus: states.contains(WidgetState.focused) ? 1 : 0,
        );
    return RawTapTargetPadding(
      child: ConstrainedBox(
        constraints: layered.boxOf(
          BoxConstraints.tightFor(height: theme.density.height(44, least: 16)),
        ),
        child: AnimatedClaySurface(
          decoration: face,
          child: Padding(
            padding:
                layered.padding(Directionality.of(context)) ??
                const EdgeInsets.symmetric(horizontal: ClaySpacing.medium),
            child: Row(
              children: [
                ClayGlyphSlot(
                  chosen
                      ? destination.selectedIcon ?? destination.icon
                      : destination.icon,
                  size: layered.iconSize ?? 20,
                  // The chosen place's glyph in the accent's ink.
                  color: chosen ? c.accentText : ink,
                ),
                const SizedBox(width: ClaySpacing.medium),
                Expanded(
                  child: claySlot(
                    destination.label,
                    theme.textTheme.label
                        .copyWith(
                          fontSize: 15,
                          fontWeight: weight,
                          fontVariations: clayWeight(weight),
                        )
                        .merge(layered.textStyle)
                        .copyWith(color: ink),
                    (w, s) => RawCapCenter(
                      capHeightFactor: ClayTheme.of(context).capHeightFactor,
                      child: Text(
                        w,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: s,
                      ),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void _ignore(int _) {}

Widget _clamped(Widget child) =>
    MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3, child: child);

/// A bar with the app's destinations, for the bottom of a phone. A
/// [ClayScaffold] has it already.
///
/// ```dart
/// ClayNavigationBar(destinations: const [ClayDestination(icon: Icon(LucideIcons.sun), label: Text('Today')), ClayDestination(icon: Icon(LucideIcons.listChecks), label: Text('Habits'))], selectedIndex: 0, onDestinationSelected: (index) {})
/// ```
class ClayNavigationBar extends StatelessWidget {
  /// A bar with [destinations], of which [selectedIndex] is selected.
  const ClayNavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.action,
    this.style,
  }) : _places = null,
       _group = null;

  const ClayNavigationBar._shell(
    this._places,
    this._group, {
    required this.selectedIndex,
    this.action,
  }) : destinations = const [],
       onDestinationSelected = _ignore,
       style = null;

  final List<Widget>? _places;

  // The shell's tab bar, round the places alone (the action stands apart).
  final Widget Function(Widget places)? _group;

  /// The destinations, in order.
  final List<ClayDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the pressed destination.
  final ValueChanged<int> onDestinationSelected;

  /// The button for the app's main action, at the end of the bar.
  final Widget? action;

  /// The style; it overrides [ClayThemeData.navigationBarStyle]. It is for the
  /// selected destination.
  final ClayStyle? style;

  /// The height, without the safe area at the bottom of the phone.
  static const double height = 68;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final width = MediaQuery.sizeOf(context).width;
    final margin = ClaySpacing.pageMargin(width) - 4;
    // The dock in the style's outline, line, depth, shadows, sizes and
    // padding; under an outline of the style's, or in a theme that holds
    // round ends, the pills keep to its corners less their inset (family
    // rule 8).
    final frame = RawStyleOf([style, theme.navigationBarStyle], const {});
    final dock = clayStyledDecoration(
      ClaySurfaceDecoration.raised(c, radius: clayHeldCorner(theme, 26)),
      theme,
      frame,
      RawCorner.extraLarge,
    );
    final pad =
        frame.padding(Directionality.of(context)) ??
        const EdgeInsets.all(ClaySpacing.tight);
    final within =
        clayOutlines(frame) || theme.shapeScheme.corners.fullMaxRadius != null
        ? clayNestedIn(
            ClaySurfaceDecoration.raised(c),
            dock,
            pad + const EdgeInsets.all(ClaySpacing.tight),
          )
        : null;
    final places =
        _places ??
        [
          for (final (i, d) in destinations.indexed)
            RawNavigationItem(
              index: i,
              child: _Place(
                destination: d,
                chosen: i == selectedIndex,
                onPressed: () => onDestinationSelected(i),
                face: (states) => _DockFace(
                  destination: d,
                  states: states,
                  style: style,
                  among: destinations,
                  within: within,
                ),
              ),
            ),
        ];
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (final place in places) Expanded(child: place)],
    );
    return _clamped(
      ColoredBox(
        color: c.background,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            margin,
            ClaySpacing.small,
            margin,
            math.max(bottom, ClaySpacing.medium),
          ),
          child: Row(
            children: [
              Expanded(
                child: ConstrainedBox(
                  constraints: frame.boxOf(
                    const BoxConstraints.tightFor(height: height),
                  ),
                  child: ClaySurface(
                    decoration: dock,
                    child: Padding(
                      padding: pad,
                      child:
                          _group?.call(row) ??
                          RawNavigationGroup(
                            mode: RawNavigationMode.bar,
                            selectedIndex: selectedIndex,
                            count: destinations.length,
                            child: row,
                          ),
                    ),
                  ),
                ),
              ),
              if (action != null) ...[
                const SizedBox(width: ClaySpacing.regular),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        IterableProperty<String>(
          'destinations',
          destinations.map((d) => clayTextOf(d.label) ?? ''),
        ),
      )
      ..add(IntProperty('selectedIndex', selectedIndex));
  }
}

/// A narrow column with the app's destinations, for the side of a tablet. For a
/// wide window, use a [ClaySidebar]. A [ClayScaffold] has both already.
///
/// ```dart
/// ClayNavigationRail(destinations: const [ClayDestination(icon: Icon(LucideIcons.sun), label: Text('Today')), ClayDestination(icon: Icon(LucideIcons.listChecks), label: Text('Habits'))], selectedIndex: 0, onDestinationSelected: (index) {})
/// ```
class ClayNavigationRail extends StatelessWidget {
  /// A rail with [destinations], of which [selectedIndex] is selected.
  const ClayNavigationRail({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.leading,
    this.style,
  }) : _places = null;

  const ClayNavigationRail._shell(
    this._places, {
    required this.selectedIndex,
    this.leading,
  }) : destinations = const [],
       onDestinationSelected = _ignore,
       style = null;

  final List<Widget>? _places;

  /// The destinations, in order.
  final List<ClayDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the pressed destination.
  final ValueChanged<int> onDestinationSelected;

  /// A widget at the top, such as a logo or a button.
  final Widget? leading;

  /// The style; it overrides [ClayThemeData.navigationRailStyle].
  final ClayStyle? style;

  /// The width.
  static const double width = ClayMetrics.railWidth;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final top = MediaQuery.paddingOf(context).top;
    // The padding round the places, below the system's top inset.
    final pad =
        RawStyleOf([
          style,
          theme.navigationRailStyle,
        ], const {}).padding(Directionality.of(context)) ??
        const EdgeInsets.only(top: ClaySpacing.regular);
    final places =
        _places ??
        [
          for (final (i, d) in destinations.indexed)
            RawNavigationItem(
              index: i,
              child: _Place(
                destination: d,
                chosen: i == selectedIndex,
                onPressed: () => onDestinationSelected(i),
                face: (states) =>
                    _RailFace(destination: d, states: states, style: style),
              ),
            ),
        ];
    return RawNavigationGroup(
      mode: RawNavigationMode.rail,
      selectedIndex: selectedIndex,
      count: destinations.length,
      child: _clamped(
        ColoredBox(
          color: c.background,
          child: RawNavigationSafeArea(
            child: SizedBox(
              width: width,
              // In a low window, as a phone held sideways, the places scroll.
              child: PrimaryScrollController.none(
                child: RawScrollingBody(
                  expand: true,
                  minChildHeight: 76,
                  child: Padding(
                    padding: EdgeInsets.only(top: top) + pad,
                    child: Column(
                      children: [
                        if (leading != null) ...[
                          leading!,
                          const SizedBox(height: ClaySpacing.large),
                        ],
                        for (final place in places)
                          SizedBox(height: 76, child: place),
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

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        IterableProperty<String>(
          'destinations',
          destinations.map((d) => clayTextOf(d.label) ?? ''),
        ),
      )
      ..add(IntProperty('selectedIndex', selectedIndex));
  }
}

/// The wide navigation at the side of a desktop window, with a row for each
/// destination. A [ClayScaffold] has it already.
///
/// ```dart
/// ClaySidebar(destinations: const [ClayDestination(icon: Icon(LucideIcons.sun), label: Text('Today')), ClayDestination(icon: Icon(LucideIcons.listChecks), label: Text('Habits'))], selectedIndex: 0, onDestinationSelected: (index) {})
/// ```
class ClaySidebar extends StatelessWidget {
  /// A sidebar with [destinations], of which [selectedIndex] is selected.
  const ClaySidebar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.header,
    this.footer,
    this.style,
  }) : _places = null;

  const ClaySidebar._shell(
    this._places, {
    required this.selectedIndex,
    this.header,
    this.footer,
  }) : destinations = const [],
       onDestinationSelected = _ignore,
       style = null;

  final List<Widget>? _places;

  /// The destinations, in order.
  final List<ClayDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the pressed destination.
  final ValueChanged<int> onDestinationSelected;

  /// A widget at the top, such as a logo or a button.
  final Widget? header;

  /// A widget at the bottom, such as the user's account.
  final Widget? footer;

  /// The style; it overrides [ClayThemeData.sidebarStyle].
  final ClayStyle? style;

  /// The width. With a larger text size the sidebar gets wider, up to 360, but
  /// it always leaves 56 of the screen.
  static const double width = ClayMetrics.sidebarWidth;

  /// The width in the user's text size.
  static double _widthFor(BuildContext context) {
    final grown = MediaQuery.textScalerOf(context).scale(16) / 16 - 1;
    return math.min(
      (width + 96 * grown).clamp(width, width + 96),
      math.max(0, MediaQuery.widthOf(context) - 56),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final top = MediaQuery.paddingOf(context).top;
    final places =
        _places ??
        [
          for (final (i, d) in destinations.indexed)
            RawNavigationItem(
              index: i,
              child: _Place(
                destination: d,
                chosen: i == selectedIndex,
                onPressed: () => onDestinationSelected(i),
                face: (states) =>
                    _SideFace(destination: d, states: states, style: style),
              ),
            ),
        ];
    return RawNavigationGroup(
      mode: RawNavigationMode.sidebar,
      selectedIndex: selectedIndex,
      count: destinations.length,
      child: ColoredBox(
        color: c.background,
        child: RawNavigationSafeArea(
          child: SizedBox(
            width: _widthFor(context),
            // In a low window the places scroll between the header and the footer.
            child: PrimaryScrollController.none(
              child: RawScrollingBody(
                expand: true,
                minChildHeight: 96,
                padding: EdgeInsets.fromLTRB(
                  ClaySpacing.regular,
                  // The first place stands on the top bar's line, level with the
                  // page's title and its back ball.
                  top +
                      ((ClayTopBar.height -
                                  theme.density.height(44, least: 16)) /
                              2)
                          .clamp(0.0, ClaySpacing.roomy),
                  ClaySpacing.regular,
                  ClaySpacing.regular,
                ),
                top: header == null
                    ? null
                    : Padding(
                        padding: const EdgeInsetsDirectional.only(
                          start: ClaySpacing.medium,
                          bottom: ClaySpacing.large,
                        ),
                        child: DefaultTextStyle(
                          style: theme.textTheme.title.copyWith(color: c.text),
                          child: header!,
                        ),
                      ),
                bottom: footer,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final place in places)
                      Padding(
                        padding: const EdgeInsets.only(
                          bottom: ClaySpacing.tight,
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
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        IterableProperty<String>(
          'destinations',
          destinations.map((d) => clayTextOf(d.label) ?? ''),
        ),
      )
      ..add(IntProperty('selectedIndex', selectedIndex));
  }
}

/// The frame of an app with several destinations: a bar at the bottom of a
/// phone, a rail on a tablet, and a sidebar in a window of 1024 or wider, with
/// the page beside it.
///
/// [ClayScaffold.branches] gives each destination a navigator of its own, so
/// that a page opened there keeps the navigation. With [ClayScaffold], you
/// change the [body] yourself, such as with a router.
///
/// ```dart
/// ClayScaffold.branches(destinations: const [ClayDestination(icon: Icon(LucideIcons.sun), label: Text('Today')), ClayDestination(icon: Icon(LucideIcons.listChecks), label: Text('Habits'))], selectedIndex: 0, onDestinationSelected: (index) {}, branches: [(context) => const Text('Today'), (context) => const Text('Habits')])
/// ```
class ClayScaffold extends StatelessWidget {
  /// The navigation round a [body] of your own.
  const ClayScaffold({
    super.key,
    required Widget this.body,
    this.topBar,
    this.destinations = const [],
    this.selectedIndex = 0,
    this.onDestinationSelected,
    this.brand,
    this.action,
    this.sideFooter,
    this.showNavigation = true,
    this.style,
  }) : branches = null,
       navigatorKeys = null,
       backBehavior = RawBranchBackBehavior.firstDestination,
       hideBarOnPush = false;

  /// A frame with a navigator for each destination, which begins with its page
  /// in [branches]. A page opened there keeps the rail or the sidebar beside
  /// it.
  const ClayScaffold.branches({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required ValueChanged<int> this.onDestinationSelected,
    required List<WidgetBuilder> this.branches,
    this.navigatorKeys,
    this.backBehavior = RawBranchBackBehavior.firstDestination,
    this.hideBarOnPush = true,
    this.brand,
    this.action,
    this.sideFooter,
    this.style,
  }) : body = null,
       topBar = null,
       showNavigation = true;

  /// The content of the page; null with [branches].
  final Widget? body;

  /// The bar above the [body]; null with [branches], where each page has its
  /// own.
  final Widget? topBar;

  /// The destinations, in order; without any, the page has no navigation.
  final List<ClayDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the pressed destination, also if it is selected
  /// already.
  final ValueChanged<int>? onDestinationSelected;

  /// Builds the first page of each destination; null with [body].
  final List<WidgetBuilder>? branches;

  /// Keys for the navigators, to open a page from outside; null uses its own.
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// Where going back leads from the first page of a destination.
  final RawBranchBackBehavior backBehavior;

  /// Whether the bar of a phone is hidden while a page is open over the first
  /// page of a destination.
  final bool hideBarOnPush;

  /// The app's name or logo at the top of the rail and the sidebar. The rail is
  /// 96 wide and the sidebar 264; use a [LayoutBuilder] to show the name only
  /// where there is space for it.
  final Widget? brand;

  /// The button for the app's main action: at the end of the bar on a phone,
  /// and below the [brand] in the rail and the sidebar.
  final Widget? action;

  /// A widget at the bottom of the sidebar, such as the user's account.
  final Widget? sideFooter;

  /// Whether the bar on a phone shows. Set it to false while a page is open
  /// over the first page of a destination. The rail and the sidebar always
  /// show.
  final bool showNavigation;

  /// The style; it overrides [ClayThemeData.scaffoldStyle]. Uses only
  /// `backgroundColor`. The navigation has styles of its own in the theme.
  final ClayStyle? style;

  static RawNavigationMode _modeFor(double width) =>
      width < ClayMetrics.railBreakpoint
      ? RawNavigationMode.bar
      : width >= ClayMetrics.sidebarBreakpoint
      ? RawNavigationMode.sidebar
      : RawNavigationMode.rail;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final ground =
        RawStyleOf([style, theme.scaffoldStyle], const {}).backgroundColor ??
        theme.colors.background;
    final open = body;
    final places = destinations.isNotEmpty && onDestinationSelected != null;
    if (!places) {
      return ColoredBox(
        color: ground,
        child: _page(context, open ?? const SizedBox.shrink()),
      );
    }
    final raw = [
      for (final d in destinations)
        RawNavigationDestination(
          label: clayTextOf(d.label) ?? '',
          labelWidget: d.label,
          icon: d.icon,
          selectedIcon: d.selectedIcon,
          data: d,
        ),
    ];
    Widget face(
      BuildContext context,
      RawNavigationDestination destination,
      RawDestinationDetails details,
    ) {
      final d = destination.data! as ClayDestination;
      return KeyedSubtree(
        key: d.key,
        child: switch (details.mode) {
          RawNavigationMode.sidebar => _SideFace(
            destination: d,
            states: details.states,
            style: null,
          ),
          RawNavigationMode.rail => _RailFace(
            destination: d,
            states: details.states,
            style: null,
          ),
          RawNavigationMode.bar || RawNavigationMode.top => _DockFace(
            destination: d,
            states: details.states,
            style: null,
            among: destinations,
          ),
        },
      );
    }

    Widget navigation(BuildContext context, RawNavigationDetails details) =>
        switch (details.mode) {
          RawNavigationMode.sidebar => ClaySidebar._shell(
            details.destinations,
            selectedIndex: details.selectedIndex,
            header: _head(true),
            footer: sideFooter,
          ),
          RawNavigationMode.rail => ClayNavigationRail._shell(
            details.destinations,
            selectedIndex: details.selectedIndex,
            leading: _head(false),
          ),
          RawNavigationMode.bar || RawNavigationMode.top => _Dock(
            ground: ground,
            visibility: details.visibility,
            child: ClayNavigationBar._shell(
              details.destinations,
              details.group,
              selectedIndex: details.selectedIndex,
              action: action,
            ),
          ),
        };
    // The width the window gives, as Clay's dock, its page margins and its
    // action read it.
    final mode = _modeFor(MediaQuery.sizeOf(context).width);
    final stacks = branches;
    return ColoredBox(
      color: ground,
      child: stacks == null
          ? RawAdaptiveShell(
              destinations: raw,
              selectedIndex: selectedIndex,
              onDestinationSelected: onDestinationSelected,
              destinationBuilder: face,
              navigationBuilder: navigation,
              mode: mode,
              showNavigation: showNavigation,
              body: _page(context, open!),
            )
          : RawAdaptiveShell.branches(
              destinations: raw,
              selectedIndex: selectedIndex,
              onDestinationSelected: onDestinationSelected,
              destinationBuilder: face,
              navigationBuilder: navigation,
              mode: mode,
              branches: stacks,
              navigatorKeys: navigatorKeys,
              backBehavior: backBehavior,
              hideBarOnPush: hideBarOnPush,
            ),
    );
  }

  // The top bar over the page; the page keeps its children's nodes apart.
  // A Navigator here would otherwise hang its route's node off this one,
  // and a list opening over the route gives the route a node between them:
  // on the web the focused field's input moves into it and the browser
  // blurs it, so the tap that opened the list loses focus.
  Widget _page(BuildContext context, Widget page) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ?topBar,
      Expanded(
        // Its own context: inside the shell, which says what of the window
        // the page has.
        child: Builder(
          builder: (context) => MediaQuery.removePadding(
            context: context,
            removeTop: topBar != null,
            child: Semantics(
              container: true,
              explicitChildNodes: true,
              child: page,
            ),
          ),
        ),
      ),
    ],
  );

  Widget? _head(bool wide) {
    // The mark keeps its own size: a sidebar's head would stretch it across.
    final own = brand;
    final mark = own == null || !wide ? own : _SideMark(own);
    final act = action;
    if (act == null) return mark;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: wide
          ? CrossAxisAlignment.stretch
          : CrossAxisAlignment.center,
      children: [
        ?mark,
        Padding(
          padding: EdgeInsets.only(top: brand == null ? 0 : ClaySpacing.large),
          child: wide
              ? Align(alignment: AlignmentDirectional.centerStart, child: act)
              : act,
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        IterableProperty<String>(
          'destinations',
          destinations.map((d) => clayTextOf(d.label) ?? ''),
        ),
      )
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(IntProperty('branches', branches?.length, defaultValue: null))
      ..add(
        IterableProperty<GlobalKey<NavigatorState>>(
          'navigatorKeys',
          navigatorKeys,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<RawBranchBackBehavior>(
          'backBehavior',
          backBehavior,
          defaultValue: RawBranchBackBehavior.firstDestination,
        ),
      )
      ..add(
        FlagProperty(
          'hideBarOnPush',
          value: hideBarOnPush,
          ifTrue: 'dock hidden on push',
        ),
      )
      ..add(
        FlagProperty(
          'showNavigation',
          value: showNavigation,
          ifFalse: 'hidden',
        ),
      );
  }
}

// A sidebar's mark, at its own size, stands where the sidebar's first place
// would: centred in a place's height from the head's top, so on the top bar's
// line, level with the page's title, at every density.
class _SideMark extends StatelessWidget {
  const _SideMark(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(
      minHeight: ClayTheme.of(context).density.height(44, least: 16),
    ),
    child: Align(alignment: AlignmentDirectional.centerStart, child: child),
  );
}

// A phone's dock in the frame: the page fades into the ground above it,
// rather than stopping at a line, and the fade goes as the dock steps away.
class _Dock extends StatelessWidget {
  const _Dock({
    required this.ground,
    required this.visibility,
    required this.child,
  });

  final Color ground;
  final Animation<double> visibility;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      child,
      PositionedDirectional(
        start: 0,
        end: 0,
        top: -ClaySpacing.large,
        height: ClaySpacing.large,
        child: IgnorePointer(
          child: AnimatedBuilder(
            animation: visibility,
            builder: (context, fade) =>
                Opacity(opacity: visibility.value.clamp(0.0, 1.0), child: fade),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RawLinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [ground.withValues(alpha: 0), ground],
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

/// Tabs side by side, of which one is selected. The arrow keys move between
/// them.
///
/// ```dart
/// ClayTabBar(tabs: const [Text('Week'), Text('Month'), Text('Year')], selectedIndex: 0, onTap: (index) {})
/// ```
class ClayTabBar extends StatefulWidget {
  /// Tabs called [tabs], of which [selectedIndex] is selected.
  const ClayTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onTap,
    this.expand,
    this.style,
  });

  /// The labels of the tabs, two or more.
  final List<Widget> tabs;

  /// The index of the selected tab.
  final int selectedIndex;

  /// Called with the index of the pressed tab.
  final ValueChanged<int> onTap;

  /// Whether it fills the available width; null does so in a window under 600
  /// wide.
  final bool? expand;

  /// The style; it overrides [ClayThemeData.tabBarStyle]. It is for the
  /// selected tab.
  ///
  /// Doesn't use `iconSize`.
  final ClayStyle? style;

  @override
  State<ClayTabBar> createState() => _ClayTabBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('tabs', tabs.length))
      ..add(IntProperty('selectedIndex', selectedIndex));
  }
}

class _ClayTabBarState extends State<ClayTabBar> with TickerProviderStateMixin {
  late RawTabController _tabs = _controller();
  late int _reported = widget.selectedIndex;

  RawTabController _controller() => RawTabController(
    motion: RawMotion.spring(
      dampingRatio: ClayTheme.of(context).motion.slideSpring.dampingRatio,
      stiffness: ClayTheme.of(context).motion.slideSpring.stiffness,
    ),
    length: widget.tabs.length,
    initialIndex: widget.selectedIndex,
    vsync: this,
  )..addListener(_chosen);

  void _chosen() {
    if (_tabs.index == _reported) return;
    _reported = _tabs.index;
    widget.onTap(_tabs.index);
  }

  @override
  void didUpdateWidget(ClayTabBar old) {
    super.didUpdateWidget(old);
    _reported = widget.selectedIndex;
    if (old.tabs.length != widget.tabs.length) {
      _tabs.dispose();
      _tabs = _controller();
    } else if (_tabs.index != widget.selectedIndex) {
      _tabs.animateTo(widget.selectedIndex);
    }
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1.5,
    child: Builder(builder: _build),
  );

  Widget _build(BuildContext context) {
    final tabs = widget.tabs;
    assert(tabs.length >= 2, 'A tab bar has two tabs or more.');
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final fill = widget.expand ?? MediaQuery.sizeOf(context).width < 600;
    final layered = RawStyleOf(
      [widget.style, theme.tabBarStyle],
      const {WidgetState.selected},
    );
    // The bar's height, and its pill in the style's outline, line, depth
    // and shadows.
    final height = layered
        .sizeOf(Size(double.infinity, theme.controlHeight - 4))
        .height;
    final pill = clayStyledDecoration(
      ClaySurfaceDecoration.raised(
        c,
        color: layered.backgroundColor ?? c.risen,
        radius: height / 2,
      ),
      theme,
      layered,
      RawCorner.full,
    );
    final widest = _widestOf(context, tabs, theme.textTheme.label);
    final slot = widest + 2 * ClaySpacing.roomy;
    return LayoutBuilder(
      builder: (context, box) {
        final width = fill && box.hasBoundedWidth
            ? box.maxWidth
            : math.min(
                slot * tabs.length,
                box.hasBoundedWidth ? box.maxWidth : double.infinity,
              );
        return Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          heightFactor: 1,
          child: SizedBox(
            width: width,
            height: height,
            child: RawTabBar(
              controller: _tabs,
              tabs: [
                for (final t in tabs)
                  RawTab(label: clayTextOf(t) ?? '', data: t),
              ],
              indicatorBuilder: (context, details) =>
                  ClaySurface(decoration: pill),
              tabBuilder: (context, tab, details) =>
                  _tab(context, tab, details, height, pill.radius, widest),
            ),
          ),
        );
      },
    );
  }

  Widget _tab(
    BuildContext context,
    RawTab tab,
    RawTabDetails details,
    double height,
    double radius,
    double widest,
  ) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final chosen = details.selection >= 0.5;
    final layered = RawStyleOf(
      [widget.style, theme.tabBarStyle],
      {...details.states, if (chosen) WidgetState.selected},
    );
    final weight = chosen ? FontWeight.w600 : FontWeight.w500;
    final focused = details.states.contains(WidgetState.focused);
    return RawTapTargetPadding(
      child: SizedBox(
        height: height,
        // The chosen tab stands on the thumb; another's clay comes up
        // under the keys and sinks under a press, and lies still under a
        // mouse. Focused,
        // its rim (the thumb's, when chosen) catches the focus glow.
        child: AnimatedClaySurface(
          decoration: clayMound(
            c,
            chosen ? const {} : clayStill(details.states),
            ground: c.well,
            edge: theme.edge,
            radius: radius,
          ).copyWith(focus: focused ? 1 : 0, focusColor: c.focus),
          child: Center(
            child: Padding(
              padding:
                  layered.padding(Directionality.of(context)) ??
                  const EdgeInsets.symmetric(horizontal: ClaySpacing.small),
              child: _OneSize(
                widest: widest,
                child: switch (claySlot(
                  tab.data! as Widget,
                  theme.textTheme.label
                      .copyWith(
                        color:
                            layered.foregroundColor ??
                            (chosen ? c.text : c.textSecondary),
                        fontWeight: weight,
                        fontVariations: clayWeight(weight),
                      )
                      .merge(layered.textStyle),
                  (w, s) => RawCapCenter(
                    capHeightFactor: ClayTheme.of(context).capHeightFactor,
                    child: Text(
                      w,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: s,
                    ),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                )) {
                  // Words in a span stand on the other tabs' line.
                  final slot
                      when clayTextOf(tab.data! as Widget) != null &&
                          (tab.data! as Text).data == null =>
                    RawCapCenter(
                      capHeightFactor: theme.capHeightFactor,
                      child: slot,
                    ),
                  final slot => slot,
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
