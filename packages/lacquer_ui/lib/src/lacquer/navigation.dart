/// Lacquer's navigation: the top bar (its title in Marcellus over the
/// theme's frame band), the places at a phone's foot, down a rail on a
/// tablet and in a side column on a desk, the current one on the lacquer
/// plaque a chosen tab stands on (behind its glyph in the bar and the rail,
/// along its row in the column), the scaffold that chooses between them by
/// width, and the screen a page stands in.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'border.dart';
import 'corners.dart';
import 'paint.dart';
import 'plate.dart';
import 'states.dart';
import 'tracking.dart';
import 'ornaments.dart';
import 'theme.dart';

/// A page's top bar: a back button when [onBack] is given, then [leading]
/// when given, its [title] in Marcellus, its [actions] at its end, and under it the theme's frame
/// band ([LacquerFrameBand]).
///
/// ```dart
/// LacquerAppBar(title: const Text('Shelf'), actions: [LacquerIconButton(icon: const Icon(LucideIcons.search), semanticLabel: 'Search', onPressed: search)])
/// ```
class LacquerAppBar extends StatelessWidget {
  /// A top bar.
  const LacquerAppBar({
    super.key,
    required this.title,
    this.onBack,
    this.backLabel,
    this.closes = false,
    this.leading,
    this.actions = const [],
    this.style,
  });

  /// The page's name.
  final Widget title;

  /// What the back button does; null, none.
  final VoidCallback? onBack;

  /// The back button's name to a screen reader; when null, the locale's
  /// (`RawWidgetsLocalizations.backButtonTooltip`). A button that [closes]
  /// is named by the locale's close label.
  final String? backLabel;

  /// Whether the back button closes (a cross) rather than goes back.
  final bool closes;

  /// Before the title, after the back button when there is one: an app's
  /// mark or an avatar.
  final Widget? leading;

  /// Buttons at its end.
  final List<Widget> actions;

  /// Overrides, over [LacquerThemeData.appBarStyle]: fill, foreground,
  /// padding, text style.
  ///
  /// Also `padding` the space inside it; and `fixedSize`, `minimumSize` or
  /// `maximumSize` its size.
  ///
  /// Reads only `fill`, `foreground`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and the band's frame slots
  /// ([LacquerFrameSlots]: its band, pitch and structure).
  final LacquerStyle? style;

  /// Its height before its text grows, the band under it apart.
  static const double height = 64;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.appBarStyle], const {});
    final media = MediaQuery.of(context);
    final margin = LacquerSpacing.pageMargin(media.size.width);
    final back = onBack;
    final lead = leading;
    final words = RawWidgetsLocalizations.of(context);
    final wide = media.size.width >= 600;
    // In a screen, the bar's fill and band span the pane while its title
    // and actions keep to the screen's column.
    final column = _ScreenColumn.maybeOf(context);
    final bar = ColoredBox(
      color: layered.backgroundColor ?? c.background,
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: column == null ? double.infinity : column + 2 * margin,
          ),
          child: Padding(
            padding: switch (layered.padding(Directionality.of(context))) {
              final pad? => pad.add(EdgeInsets.only(top: media.padding.top)),
              null => EdgeInsetsDirectional.only(
                top: media.padding.top,
                start: back == null ? margin : margin - 10,
                end: margin - 8,
              ),
            },
            child: ConstrainedBox(
              constraints: lacquerConstraints(layered, minHeight: height),
              child: Row(
                children: [
                  if (back != null) ...[
                    LacquerIconButton(
                      icon: lacquerGlyph(
                        context,
                        closes ? RawGlyph.close : RawGlyph.back,
                      ),
                      semanticLabel: closes
                          ? words.closeButtonLabel
                          : backLabel ?? words.backButtonTooltip,
                      onPressed: back,
                    ),
                    const SizedBox(width: LacquerSpacing.tight),
                  ],
                  if (lead != null) ...[
                    lead,
                    const SizedBox(width: LacquerSpacing.small),
                  ],
                  Expanded(
                    child: Padding(
                      // 12 under the title: at twice the size its
                      // descenders stay clear of the band.
                      padding: const EdgeInsets.only(
                        top: LacquerSpacing.small,
                        bottom: LacquerSpacing.medium,
                      ),
                      child: Semantics(
                        header: true,
                        child: RawWholeLetters(
                          child: lacquerText(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style:
                                (wide
                                        ? theme.textTheme.display
                                        : theme.textTheme.display.copyWith(
                                            fontSize: 27,
                                          ))
                                    .copyWith(
                                      color: layered.foregroundColor ?? c.text,
                                    )
                                    .merge(layered.textStyle),
                          ),
                        ),
                      ),
                    ),
                  ),
                  for (final a in actions) a,
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        bar,
        ColoredBox(
          color: layered.backgroundColor ?? c.background,
          child: LacquerFrameBand(
            fill: layered.backgroundColor ?? c.background,
            style: LacquerStyle(
              slots: LacquerFrameChoice.of(theme.ornament, layered).slots,
            ),
          ),
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<Widget>('title', title));
  }
}

// The column a [LacquerScreen] keeps its content to, for its top bar's
// title and actions.
class _ScreenColumn extends InheritedWidget {
  const _ScreenColumn({required this.maxWidth, required super.child});

  final double maxWidth;

  static double? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ScreenColumn>()?.maxWidth;

  @override
  bool updateShouldNotify(_ScreenColumn old) => old.maxWidth != maxWidth;
}

/// One of an app's places.
@immutable
class LacquerDestination {
  /// A place.
  const LacquerDestination({required this.icon, required this.label, this.key});

  /// Its glyph.
  final Widget icon;

  /// Its name: a [Text] is what a screen reader says for it; any other
  /// widget speaks for itself.
  final Widget label;

  /// A key for its surface, for a test to find it by.
  final Key? key;
}

// A place in the bar or the rail: its glyph and name stacked; the current
// one's glyph on the tabs' lacquer plaque, light on it, its name in brass.
Widget _stacked(
  BuildContext context,
  LacquerDestination d,
  Set<WidgetState> states,
  bool current, [
  LacquerStyle? style,
]) {
  final theme = LacquerTheme.of(context);
  return LacquerStateSprings(
    states: states,
    selected: current,
    builder: (context, v, _) {
      final c = theme.colors;
      final off = states.contains(WidgetState.disabled);
      final t = v.select.clamp(0.0, 1.0);
      final layered = RawStyleOf([style, theme.navigationStyle], states);
      final rest =
          layered.foregroundColor ?? Color.lerp(c.textMuted, c.text, v.hover)!;
      final ink = off ? c.textDisabled : Color.lerp(rest, c.accent, t)!;
      final glyph = off ? c.textDisabled : Color.lerp(rest, c.onLacquer, t)!;
      final dir = Directionality.of(context);
      return lacquerTarget(
        layered,
        lacquerSized(
          layered,
          CustomPaint(
            painter: _PlacePainter(
              theme,
              v,
              t,
              outline: _placeOutline(theme, layered),
              direction: dir,
            ),
            child: Padding(
              padding:
                  layered.padding(dir) ??
                  const EdgeInsets.fromLTRB(4, 14, 4, 5),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Transform.translate(
                    offset: Offset(0, v.press),
                    child: IconTheme.merge(
                      data: IconThemeData(
                        size: layered.iconSize ?? 21,
                        color: glyph,
                      ),
                      child: d.icon,
                    ),
                  ),
                  const SizedBox(height: 7),
                  lacquerText(
                    d.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.body
                        .copyWith(
                          fontSize: 11.5,
                          height: 1.2,
                          fontWeight: FontWeight.w500,
                          letterSpacing: lacquerTracking(context, 0.3),
                          color: ink,
                        )
                        .merge(layered.textStyle),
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

// The plaque of lacquer behind the current place's glyph (its filet arch in
// light brass, flat, no sheen or stringing: quieter than a page's primary),
// and keyboard focus as the end lines either side of it.
class _PlacePainter extends CustomPainter {
  const _PlacePainter(
    this.theme,
    this.v,
    this.t, {
    this.outline,
    this.direction = TextDirection.ltr,
  });

  final LacquerThemeData theme;
  final LacquerStateValues v;
  final double t;

  /// The style's outline for the plaque; null, Lacquer's.
  final ShapeBorder? outline;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final plaque = Rect.fromCenter(
      center: Offset(size.width / 2, 24.5),
      width: 56,
      height: 28,
    );
    lacquerPaintPlaque(
      canvas,
      plaque,
      theme,
      t,
      outline: outline,
      direction: direction,
    );
    lacquerPaintEndLines(
      canvas,
      plaque.inflate(7),
      theme.colors.accent,
      v.focus,
      inset: 0,
      reach: 0.8,
    );
  }

  @override
  bool shouldRepaint(_PlacePainter old) =>
      old.theme != theme ||
      old.t != t ||
      old.v.focus != v.focus ||
      old.outline != outline ||
      old.direction != direction;
}

// A place in the side column: its glyph and name in a row; the current one
// on the tabs' lacquer plaque, its words light on it.
Widget _row(
  BuildContext context,
  LacquerDestination d,
  Set<WidgetState> states,
  bool current, [
  LacquerStyle? style,
]) {
  final theme = LacquerTheme.of(context);
  return LacquerStateSprings(
    states: states,
    selected: current,
    builder: (context, v, _) {
      final c = theme.colors;
      final off = states.contains(WidgetState.disabled);
      final t = v.select.clamp(0.0, 1.0);
      final layered = RawStyleOf([style, theme.navigationStyle], states);
      final ink = off
          ? c.textDisabled
          : Color.lerp(layered.foregroundColor ?? c.text, c.onLacquer, t)!;
      return lacquerTarget(
        layered,
        CustomPaint(
          painter: LacquerPlatePainter(
            LacquerPlate(
              shape: lacquerShape(
                theme,
                RawCorner.extraSmall,
                corners: layered.corners,
                shape: layered.shape,
                borderRadius: layered.borderRadius,
              ),
              colors: c,
              fill: c.lacquer.withValues(alpha: t),
              side: layered.side,
              overlay: lacquerPlateOverlay(
                v,
                ink,
                metal: c.metal,
                sheen: theme.ornament.polish,
              ),
              lines: Color.lerp(c.accent, c.onLacquer, t)!,
              linesT: v.focus,
              linesInset: 4,
              stroke: theme.stroke,
              trim: theme.trim,
              trimColor: c.lineOnLacquer.withValues(alpha: t),
              trimShape: LacquerTrimShape.arch,
            ),
            Directionality.of(context),
          ),
          child: ConstrainedBox(
            constraints: lacquerConstraints(layered, minHeight: 44),
            child: Padding(
              padding:
                  layered.padding(Directionality.of(context)) ??
                  const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  IconTheme.merge(
                    data: IconThemeData(
                      size: layered.iconSize ?? 19,
                      color: ink,
                    ),
                    child: d.icon,
                  ),
                  const SizedBox(width: LacquerSpacing.medium),
                  Expanded(
                    child: lacquerText(
                      d.label,
                      style: theme.textTheme.body
                          .copyWith(
                            color: ink,
                            fontWeight: current
                                ? FontWeight.w500
                                : FontWeight.w400,
                          )
                          .merge(layered.textStyle),
                    ),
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

/// Where a one-line app bar title's baseline stands below the bar's top
/// inset on a desk, at the text size in effect: the side column's header
/// stands its own there.
double _barTitleBaseline(BuildContext context) {
  final theme = LacquerTheme.of(context);
  final media = MediaQuery.of(context);
  final layered = RawStyleOf([theme.appBarStyle], const {});
  final painter = TextPainter(
    text: TextSpan(
      text: 'Hx',
      style:
          (media.size.width >= 600
                  ? theme.textTheme.display
                  : theme.textTheme.display.copyWith(fontSize: 27))
              .merge(layered.textStyle),
    ),
    textDirection: Directionality.of(context),
    textScaler: media.textScaler,
    maxLines: 1,
  )..layout();
  final baseline = painter.computeDistanceToActualBaseline(
    TextBaseline.alphabetic,
  );
  // The title's padding in the bar: 8 above, 12 below, centred in its 64.
  final words = painter.height + LacquerSpacing.small + LacquerSpacing.medium;
  painter.dispose();
  final row = words > LacquerAppBar.height ? words : LacquerAppBar.height;
  return (row - words) / 2 + LacquerSpacing.small + baseline;
}

/// The places' frame for [mode]: a bar at the foot, a rail or a side column
/// holding [keys]; the side column's [header] and [footer].
Widget _placesFrame(
  BuildContext context,
  RawNavigationMode mode,
  List<Widget> keys, {
  Widget? header,
  Widget? footer,
  LacquerStyle? style,
}) {
  final theme = LacquerTheme.of(context);
  final c = theme.colors;
  final media = MediaQuery.of(context);
  final nav = RawStyleOf([style, theme.navigationStyle], const {});
  final line =
      nav.side ??
      BorderSide(color: nav.sideColor ?? c.line, width: theme.stroke);
  final ground = nav.backgroundColor ?? c.background;
  switch (mode) {
    case RawNavigationMode.bar:
      return DecoratedBox(
        decoration: BoxDecoration(
          color: ground,
          border: Border(top: line),
        ),
        child: Padding(
          padding: EdgeInsets.only(bottom: media.padding.bottom),
          child: Row(children: [for (final k in keys) Expanded(child: k)]),
        ),
      );
    case RawNavigationMode.rail:
    case RawNavigationMode.top:
      return DecoratedBox(
        decoration: BoxDecoration(
          color: ground,
          border: BorderDirectional(end: line),
        ),
        child: Padding(
          padding: EdgeInsets.only(
            top: media.padding.top + LacquerSpacing.large,
            bottom: media.padding.bottom,
          ),
          // A short window at large text may not hold every place: the
          // rail scrolls to the last one rather than cut it off.
          child: SingleChildScrollView(
            child: Column(
              children: [
                for (final k in keys) ...[
                  k,
                  const SizedBox(height: LacquerSpacing.tight),
                ],
              ],
            ),
          ),
        ),
      );
    case RawNavigationMode.sidebar:
      return DecoratedBox(
        decoration: BoxDecoration(
          color: ground,
          border: BorderDirectional(end: line),
        ),
        child: SizedBox(
          width: 256,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              LacquerSpacing.regular,
              media.padding.top + (header == null ? LacquerSpacing.large : 0),
              LacquerSpacing.regular,
              media.padding.bottom + LacquerSpacing.regular,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (header != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: 14,
                      bottom: LacquerSpacing.large,
                    ),
                    // The app's name in the title's face, its baseline on
                    // the app bar title's: a plain Text reads as the
                    // column's name beside the page's.
                    child: DefaultTextStyle.merge(
                      style: theme.textTheme.title.copyWith(
                        color: c.text,
                        letterSpacing: lacquerTracking(
                          context,
                          theme.textTheme.title.letterSpacing ?? 0,
                        ),
                      ),
                      child: Baseline(
                        baseline: _barTitleBaseline(context),
                        baselineType: TextBaseline.alphabetic,
                        child: header,
                      ),
                    ),
                  ),
                for (final (i, k) in keys.indexed) ...[
                  if (i > 0) const SizedBox(height: LacquerSpacing.tight),
                  k,
                ],
                const Spacer(),
                ?footer,
              ],
            ),
          ),
        ),
      );
  }
}

List<Widget> _placeKeys(
  RawNavigationMode mode,
  List<LacquerDestination> destinations,
  int selectedIndex,
  ValueChanged<int> onDestinationSelected, [
  LacquerStyle? style,
]) => [
  for (final (i, d) in destinations.indexed)
    KeyedSubtree(
      key: d.key,
      child: RawButton(
        onPressed: () => onDestinationSelected(i),
        semanticLabel: lacquerTextOf(d.label),
        semanticSelected: i == selectedIndex,
        role: RawButtonRole.tab,
        excludeSemantics: lacquerTextOf(d.label) != null,
        builder: (context, states, _) => switch (mode) {
          RawNavigationMode.bar => RawTapTargetPadding(
            child: _stacked(context, d, states, i == selectedIndex, style),
          ),
          RawNavigationMode.rail || RawNavigationMode.top => SizedBox(
            width: 80,
            child: _stacked(context, d, states, i == selectedIndex, style),
          ),
          RawNavigationMode.sidebar => _row(
            context,
            d,
            states,
            i == selectedIndex,
            style,
          ),
        },
      ),
    ),
];

/// The phone's bar of places on its own, as [LacquerScaffold] sets it at a
/// phone's foot: each place's glyph and name, the current one's glyph on a
/// lacquer plaque. For a frame of your own; [LacquerScaffold] switches it
/// for a rail and a side column as the window widens.
///
/// ```dart
/// LacquerNavigationBar(
///   destinations: const [
///     LacquerDestination(icon: const Icon(LucideIcons.bookOpen), label: Text('Books')),
///     LacquerDestination(icon: const Icon(LucideIcons.settings), label: Text('Settings')),
///   ],
///   selectedIndex: 0,
///   onDestinationSelected: (i) {},
/// )
/// ```
class LacquerNavigationBar extends StatelessWidget {
  /// A bar of [destinations].
  const LacquerNavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.style,
  });

  /// The places.
  final List<LacquerDestination> destinations;

  /// The current place.
  final int selectedIndex;

  /// Called with the place chosen.
  final ValueChanged<int> onDestinationSelected;

  /// Overrides, over [LacquerThemeData.navigationStyle]: `fill` the background,
  /// `edge` the rule beside it, `foreground` a place's text and glyph at rest
  /// (the current one stays on its lacquer plaque) and `textStyle` over its
  /// text.
  ///
  /// Also `shape`, `borderRadius` or `corners` its outline, the lines inside it
  /// concentric; `side` its border; `padding` the space inside it; `iconSize` its
  /// glyphs; and `fixedSize`, `minimumSize` or `maximumSize` its size.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `iconSize`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    child: _placesFrame(
      context,
      RawNavigationMode.bar,
      style: style,
      _placeKeys(
        RawNavigationMode.bar,
        destinations,
        selectedIndex,
        onDestinationSelected,
        style,
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

/// The tablet's rail of places on its own, as [LacquerScaffold] sets it
/// down a window's start from 600 wide: each place's glyph over its name,
/// the current one's glyph on a lacquer plaque. It takes the height it is
/// given and scrolls when the places do not fit.
///
/// ```dart
/// LacquerNavigationRail(
///   destinations: const [
///     LacquerDestination(icon: const Icon(LucideIcons.bookOpen), label: Text('Books')),
///     LacquerDestination(icon: const Icon(LucideIcons.settings), label: Text('Settings')),
///   ],
///   selectedIndex: 0,
///   onDestinationSelected: (i) {},
/// )
/// ```
class LacquerNavigationRail extends StatelessWidget {
  /// A rail of [destinations].
  const LacquerNavigationRail({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.style,
  });

  /// The places.
  final List<LacquerDestination> destinations;

  /// The current place.
  final int selectedIndex;

  /// Called with the place chosen.
  final ValueChanged<int> onDestinationSelected;

  /// Overrides, over [LacquerThemeData.navigationStyle]: `fill` the background,
  /// `edge` the rule beside it, `foreground` a place's text and glyph at rest
  /// (the current one stays on its lacquer plaque) and `textStyle` over its
  /// text.
  ///
  /// Also `shape`, `borderRadius` or `corners` its outline, the lines inside it
  /// concentric; `side` its border; `padding` the space inside it; `iconSize` its
  /// glyphs; and `fixedSize`, `minimumSize` or `maximumSize` its size.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `iconSize`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    child: _placesFrame(
      context,
      RawNavigationMode.rail,
      style: style,
      _placeKeys(
        RawNavigationMode.rail,
        destinations,
        selectedIndex,
        onDestinationSelected,
        style,
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

/// The desk's side column of places on its own, as [LacquerScaffold] sets
/// it from 1024 wide: a [header], each place's glyph and name in a row (the
/// current one on a lacquer plaque) and a [footer] at its foot. It needs a
/// bounded height, as a column down a window has.
///
/// ```dart
/// LacquerNavigationDrawer(
///   header: const Text('Library'),
///   destinations: const [
///     LacquerDestination(icon: const Icon(LucideIcons.bookOpen), label: Text('Books')),
///     LacquerDestination(icon: const Icon(LucideIcons.settings), label: Text('Settings')),
///   ],
///   selectedIndex: 0,
///   onDestinationSelected: (i) {},
/// )
/// ```
class LacquerNavigationDrawer extends StatelessWidget {
  /// A side column of [destinations].
  const LacquerNavigationDrawer({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.header,
    this.footer,
    this.style,
  });

  /// The places.
  final List<LacquerDestination> destinations;

  /// The current place.
  final int selectedIndex;

  /// Called with the place chosen.
  final ValueChanged<int> onDestinationSelected;

  /// What stands above the places: the app's name. Its text stands in
  /// [LacquerTextTheme.title] in the text colour unless they say otherwise, the first
  /// baseline on an app bar title's, so `Text('Shelf')` is enough.
  final Widget? header;

  /// What stands at the column's foot.
  final Widget? footer;

  /// Overrides, over [LacquerThemeData.navigationStyle]: `fill` the background,
  /// `edge` the rule beside it, `foreground` a place's text and glyph at rest
  /// (the current one stays on its lacquer plaque) and `textStyle` over its
  /// text.
  ///
  /// Also `shape`, `borderRadius` or `corners` its outline, the lines inside it
  /// concentric; `side` its border; `padding` the space inside it; `iconSize` its
  /// glyphs; and `fixedSize`, `minimumSize` or `maximumSize` its size.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `iconSize`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    child: _placesFrame(
      context,
      RawNavigationMode.sidebar,
      style: style,
      _placeKeys(
        RawNavigationMode.sidebar,
        destinations,
        selectedIndex,
        onDestinationSelected,
        style,
      ),
      header: header,
      footer: footer,
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

/// An app's frame: its places in a bar at a phone's foot below 600 wide,
/// down a rail to 1024, in a side column wider, and its pages beside them,
/// on ui_core's `RawAdaptiveShell`. A screen reader hears the places as
/// tabs; the arrows move along them and F6 moves between them and the page.
///
/// [LacquerScaffold.branches] keeps a stack of pages for each place.
///
/// ```dart
/// LacquerScaffold.branches(destinations: const [LacquerDestination(icon: const Icon(LucideIcons.bookOpen), label: Text('Books')), LacquerDestination(icon: const Icon(LucideIcons.settings), label: Text('Settings'))], selectedIndex: place, onDestinationSelected: (i) => setState(() => place = i), branches: [(context) => const BooksPage(), (context) => const SettingsPage()])
/// ```
class LacquerScaffold extends StatelessWidget {
  /// The app's places round its own [body].
  const LacquerScaffold({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required Widget this.body,
    this.header,
    this.sideFooter,
    this.showNavigation = true,
    this.modeForWidth = LacquerScaffold.modeFor,
  }) : branches = null,
       navigatorKeys = null,
       backBehavior = RawBranchBackBehavior.firstDestination,
       hideBarOnPush = false;

  /// The app's places, each with a stack of pages of its own.
  const LacquerScaffold.branches({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required List<WidgetBuilder> this.branches,
    this.navigatorKeys,
    this.backBehavior = RawBranchBackBehavior.firstDestination,
    this.hideBarOnPush = true,
    this.header,
    this.sideFooter,
    this.showNavigation = true,
    this.modeForWidth = LacquerScaffold.modeFor,
  }) : body = null;

  /// Lacquer's places for a shell [width] wide: the bar under 600, the
  /// rail to 1024, the side column past it.
  static RawNavigationMode modeFor(double width) => width < 600
      ? RawNavigationMode.bar
      : width < 1024
      ? RawNavigationMode.rail
      : RawNavigationMode.sidebar;

  /// The places.
  final List<LacquerDestination> destinations;

  /// The current place.
  final int selectedIndex;

  /// Called with the place chosen.
  final ValueChanged<int> onDestinationSelected;

  /// The app's own pages; null for [LacquerScaffold.branches].
  final Widget? body;

  /// Each place's first page; null round a [body].
  final List<WidgetBuilder>? branches;

  /// The places' navigators.
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// Where back goes from a place's first page.
  final RawBranchBackBehavior backBehavior;

  /// Whether the phone's bar steps away while a page is pushed.
  final bool hideBarOnPush;

  /// The side column's header (from 1024): the app's name. Its text stands
  /// in [LacquerTextTheme.title] in the text colour unless they say otherwise, the
  /// first baseline on the app bar title's beside it, so `Text('Shelf')`
  /// is enough. The app bar's band keeps to the page: the column is its own
  /// lacquer, closed by its brass string.
  final Widget? header;

  /// The side column's foot.
  final Widget? sideFooter;

  /// Whether a phone's bar stands.
  final bool showNavigation;

  /// How the places show for the shell's width.
  final RawNavigationModeForWidth modeForWidth;

  Widget _destination(
    BuildContext context,
    RawNavigationDestination _,
    RawDestinationDetails details,
  ) {
    final d = destinations[details.index];
    final current = details.index == selectedIndex;
    return KeyedSubtree(
      key: d.key,
      child: switch (details.mode) {
        RawNavigationMode.bar => RawTapTargetPadding(
          child: _stacked(context, d, details.states, current),
        ),
        RawNavigationMode.rail || RawNavigationMode.top => SizedBox(
          width: 80,
          child: _stacked(context, d, details.states, current),
        ),
        RawNavigationMode.sidebar => _row(context, d, details.states, current),
      },
    );
  }

  Widget _navigation(BuildContext context, RawNavigationDetails details) =>
      _placesFrame(
        context,
        details.mode,
        details.destinations,
        header: header,
        footer: sideFooter,
      );

  @override
  Widget build(BuildContext context) {
    final destinations = [
      for (final d in this.destinations)
        RawNavigationDestination(
          label: lacquerTextOf(d.label) ?? '',
          icon: _noGlyph,
          data: d,
        ),
    ];
    final branches = this.branches;
    if (branches != null) {
      return RawAdaptiveShell.branches(
        navigationMotion: RawMotion.spring(
          dampingRatio: LacquerMotion.of(context).panelSpring.dampingRatio,
          stiffness: LacquerMotion.of(context).panelSpring.stiffness,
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
        dampingRatio: LacquerMotion.of(context).panelSpring.dampingRatio,
        stiffness: LacquerMotion.of(context).panelSpring.stiffness,
      ),
      modeForWidth: modeForWidth,
      showNavigation: showNavigation,
      destinations: destinations,
      selectedIndex: selectedIndex,
      onDestinationSelected: onDestinationSelected,
      destinationBuilder: _destination,
      navigationBuilder: _navigation,
      body: Semantics(container: true, explicitChildNodes: true, child: body),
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

/// A page on the lacquer: its [topBar], its [body] inside the page margin
/// (16 on a phone, 24 on a tablet, 32 on a desk) and 24 below the top bar's
/// band, at most [maxWidth] wide on its start edge, scrolling, and a
/// [footer] of buttons at its foot.
///
/// [maxWidth] is [pageWidth] (1040) unless given: a list's or a set of
/// panes' measure. A form on a desk reads better narrower, its fields about
/// a line of text long: give it `maxWidth: 640`.
///
/// ```dart
/// LacquerScreen(topBar: const LacquerAppBar(title: Text('Settings')), body: settings)
/// ```
class LacquerScreen extends StatelessWidget {
  /// A page.
  const LacquerScreen({
    super.key,
    required this.body,
    this.topBar,
    this.footer,
    this.scroll = true,
    this.fullBleed = false,
    this.maxWidth = pageWidth,
    this.scrollController,
  });

  /// The page's content.
  final Widget body;

  /// Its top bar.
  final Widget? topBar;

  /// Buttons at its foot.
  final Widget? footer;

  /// Whether the page scrolls the body. A body that holds its own scroll
  /// view (`scroll: false`) stands down to the page's foot, so its rows run
  /// under the pane's edge rather than stop short of it; the room at its end
  /// is its own to keep.
  final bool scroll;

  /// Whether the body runs edge to edge.
  final bool fullBleed;

  /// The widest the body stands: [pageWidth] for a list or panes, 640 for
  /// a form on a desk.
  final double maxWidth;

  /// The body's scroll controller.
  final ScrollController? scrollController;

  /// The widest a page's content stands by default.
  static const double pageWidth = 1040;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final media = MediaQuery.of(context);
    final margin = LacquerSpacing.pageMargin(media.size.width);
    final bar = topBar;
    final foot = footer;
    final top = bar == null ? media.padding.top : 0.0;
    final bottom = foot == null ? media.padding.bottom : 0.0;
    final Widget page = fullBleed
        ? body
        : Padding(
            padding: EdgeInsets.fromLTRB(
              margin,
              // 24 under the bar's band, as at the top of a page with none:
              // a form's first label stands clear of the brass.
              LacquerSpacing.large + top,
              margin,
              (scroll ? LacquerSpacing.huge : 0) + bottom,
            ),
            child: body,
          );
    final Widget column = fullBleed
        ? page
        : Align(
            alignment: AlignmentDirectional.topStart,
            heightFactor: scroll ? 1 : null,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth + 2 * margin),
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
    return ColoredBox(
      color: theme.colors.background,
      child: Padding(
        padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The bar spans the pane, its band clean to both edges; its
            // words keep to the column.
            if (bar != null)
              fullBleed ? bar : _ScreenColumn(maxWidth: maxWidth, child: bar),
            Expanded(child: content),
            if (foot != null)
              RawToasterKeepClear(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: theme.colors.background,
                    border: Border(
                      top: BorderSide(
                        color: theme.colors.line,
                        width: theme.stroke,
                      ),
                    ),
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.topStart,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: fullBleed
                            ? double.infinity
                            : maxWidth + 2 * margin,
                      ),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          margin,
                          LacquerSpacing.medium,
                          margin,
                          LacquerSpacing.medium + media.padding.bottom,
                        ),
                        child: media.size.width >= 600
                            ? Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: foot,
                              )
                            : foot,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ui_core's destination asks for an icon it never draws: Lacquer's builders
// draw each [LacquerDestination.icon] widget, carried as the destination's
// data.
const Widget _noGlyph = SizedBox.shrink();

// The current place's plaque outline from its style: `shape` as given,
// else `borderRadius` or `corners`; null, Lacquer's own.
OutlinedBorder? _placeOutline(LacquerThemeData theme, RawStyleOf style) =>
    style.shape != null || style.borderRadius != null || style.corners != null
    ? lacquerShape(
        theme,
        RawCorner.extraSmall,
        corners: style.corners,
        shape: style.shape,
        borderRadius: style.borderRadius,
      )
    : null;
