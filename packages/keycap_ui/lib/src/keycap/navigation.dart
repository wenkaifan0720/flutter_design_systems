/// Keycap's bar at the top of a page, and the navigation of an app: a bar, a rail, a sidebar and the scaffold that
/// chooses between them.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'cap.dart';
import 'theme.dart';

/// The bar at the top of a page, with a back button, the [title] and [actions].
///
/// ```dart
/// KeycapAppBar(title: const Text('Settings'), onBack: () => Navigator.pop(context))
/// ```
class KeycapAppBar extends StatelessWidget {
  /// An app bar with [title].
  const KeycapAppBar({
    super.key,
    this.title,
    this.onBack,
    this.leading,
    this.actions = const [],
    this.bottom,
    this.style,
  });

  /// The title of the page.
  final Widget? title;

  /// Called by the back button; null shows no back button.
  final VoidCallback? onBack;

  /// A widget at the start, if there is no back button.
  final Widget? leading;

  /// Buttons at the end.
  final List<Widget> actions;

  /// A widget below the title, such as tabs or a search field.
  final Widget? bottom;

  /// The style; it overrides [KeycapThemeData.appBarStyle]. `foregroundColor` and `textStyle` are for the title. Uses
  /// only `backgroundColor`, `foregroundColor`, `padding`, `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final KeycapStyle? style;

  /// The height, without the space for the phone's status bar.
  static const double height = 60;

  /// The width and height of a button in the bar.
  static const double keySide = 40;

  /// The back button, for a bar of your own.
  static Widget backKey(BuildContext context, VoidCallback onBack) =>
      KeycapIconButton(
        icon: keycapGlyph(context, RawGlyph.back),
        semanticLabel: RawWidgetsLocalizations.of(context).backButtonTooltip,
        onPressed: onBack,
        style: const RawStyle(
          minimumSize: WidgetStatePropertyAll(Size.square(keySide)),
        ),
      );

  /// The close button, for a bar of your own.
  static Widget closeKey(BuildContext context, VoidCallback onClose) =>
      KeycapIconButton(
        icon: keycapGlyph(context, RawGlyph.close),
        semanticLabel: RawWidgetsLocalizations.of(context).closeButtonLabel,
        onPressed: onClose,
        style: const RawStyle(
          minimumSize: WidgetStatePropertyAll(Size.square(keySide)),
        ),
      );

  /// The button for the start of a bar at [context]: back on a page that was opened, close in a sheet, and null on the
  /// first page.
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
    final theme = KeycapTheme.of(context);
    final layered = RawStyleOf([style, theme.appBarStyle], const {});
    final media = MediaQuery.of(context);
    final margin = KeycapSpacing.pageMargin(media.size.width);
    final start = onBack != null ? backKey(context, onBack!) : leading;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: ColoredBox(
        color: layered.backgroundColor ?? theme.colors.background,
        child: Padding(
          padding:
              layered.padding(Directionality.of(context)) ??
              EdgeInsets.fromLTRB(margin, media.padding.top, margin, 0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: keycapControlSize(
                  layered,
                  const Size(0, height),
                ).height,
                child: Row(
                  children: [
                    if (start != null) ...[
                      start,
                      const SizedBox(width: KeycapSpacing.medium),
                    ],
                    Expanded(
                      child: title == null
                          ? const SizedBox()
                          : Semantics(
                              header: true,
                              child: _barTitle(
                                title!,
                                theme.textTheme.heading
                                    .merge(layered.textStyle)
                                    .copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: layered.foregroundColor,
                                    ),
                              ),
                            ),
                    ),
                    for (final (i, action) in actions.indexed) ...[
                      SizedBox(
                        width: i == 0
                            ? KeycapSpacing.medium
                            : KeycapMetrics.keyGap * 2,
                      ),
                      KeycapKeyLine(keys: actions, child: action),
                    ],
                  ],
                ),
              ),
              if (bottom != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: KeycapSpacing.medium),
                  child: bottom,
                ),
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
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(FlagProperty('back', value: onBack != null, ifTrue: 'back'))
      ..add(IntProperty('actions', actions.length));
  }
}

// A bar's title, its middle on its keys': a line of words by its capitals, a
// widget (a name over a line of facts) by its box.
Widget _barTitle(Widget title, TextStyle style) {
  final words = keycapText(
    title,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: style,
  );
  return title is Text ? RawCapCenter(child: words) : words;
}

// What ui_core's shell is handed for a place's glyph, which it never draws:
// Keycap's keys draw the destination's own widget.
const Widget _drawnByTheDestination = SizedBox.shrink();

/// A destination of an app, for a [KeycapNavigationBar], a [KeycapNavigationRail], a [KeycapSideNavigation] or a
/// [KeycapScaffold].
///
/// ```dart
/// const KeycapDestination(icon: Icon(LucideIcons.notebook), label: Text('Notes'))
/// ```
@immutable
class KeycapDestination {
  /// A destination with [icon] and [label].
  const KeycapDestination({
    required this.icon,
    required this.label,
    this.key,
    this.semanticLabel,
  });

  /// The icon.
  final Widget icon;

  /// The label, usually a [Text].
  final Widget label;

  /// The name for a screen reader; null uses the text of [label].
  final String? semanticLabel;

  /// The name for a screen reader.
  String get labelText => semanticLabel ?? keycapTextOf(label) ?? '';

  /// The key of its button, to find it in a test.
  final Key? key;
}

/// A place's legend: printed on the case, a modifier key latched under it
/// when it is the current place, a key going down under it while pressed. The
/// printed ones stand as low as the one on the latched key, all on one line.
/// Quieter keys ([KeycapStrength]) stand up, in the case's own colour.
KeycapCapDecoration keycapPlaceFace(
  KeycapThemeData theme,
  Set<WidgetState> states,
  bool current,
  KeycapStrength strength,
) {
  final c = theme.colors;
  final full = strength == KeycapStrength.full;
  final pressed = states.contains(WidgetState.pressed);
  final off = states.contains(WidgetState.disabled);
  final face = keycapKeyDecoration(
    theme,
    full ? KeycapKind.modifier : KeycapKind.alpha,
    {
      if (pressed) WidgetState.pressed,
      if (states.contains(WidgetState.focused)) WidgetState.focused,
    },
    latched: full && current,
    chosen: current,
    strength: strength,
    ground: KeycapGround.plate,
  );
  if (current) return face.copyWith(legend: c.latchedLegend);
  if (pressed) return face.copyWith(legend: c.text);
  return face
      .printed(legend: off ? c.textDisabled : c.textMuted)
      .copyWith(travel: full ? keycapLatchTravel : 0);
}

Widget _stackedLegend(
  BuildContext context,
  KeycapDestination d,
  List<KeycapDestination> among,
  KeycapCapDecoration face,
  bool current,
  double? cap, [
  RawStyleOf? s,
]) {
  final theme = KeycapTheme.of(context);
  final name = theme.textTheme.legend
      .merge(s?.textStyle)
      .copyWith(
        letterSpacing: s?.textStyle?.letterSpacing ?? 0.2,
        color: face.legend,
      );
  final scaler = _placeNameScaler(context, cap);
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconTheme.merge(
        data: IconThemeData(size: s?.iconSize ?? 20, color: face.legend),
        child: d.icon,
      ),
      const SizedBox(height: KeycapSpacing.tight),
      // A name is never cut short: where one is wider than its key all of them
      // print smaller, as much as the widest needs.
      Flexible(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: _widestName(
                context,
                among,
                name.copyWith(fontWeight: FontWeight.w600),
                scaler,
              ),
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaler: scaler),
                child: keycapText(
                  d.label,
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  style: name.copyWith(
                    fontWeight: current
                        ? FontWeight.w600
                        : s?.textStyle?.fontWeight ?? FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

// How wide the widest of the places' names is on one line.
double _widestName(
  BuildContext context,
  List<KeycapDestination> places,
  TextStyle style,
  TextScaler scaler,
) {
  final painter = TextPainter(
    textDirection: Directionality.of(context),
    textScaler: scaler,
    maxLines: 1,
  );
  var widest = 0.0;
  for (final place in places) {
    painter
      ..text = TextSpan(text: keycapTextOf(place.label) ?? '', style: style)
      ..layout();
    widest = math.max(widest, painter.width);
  }
  painter.dispose();
  return widest;
}

Widget _rowLegend(
  BuildContext context,
  KeycapDestination d,
  KeycapCapDecoration face,
  bool current, [
  RawStyleOf? s,
]) {
  final theme = KeycapTheme.of(context);
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: KeycapSpacing.medium),
    child: Row(
      children: [
        IconTheme.merge(
          data: IconThemeData(size: s?.iconSize ?? 20, color: face.legend),
          child: d.icon,
        ),
        const SizedBox(width: KeycapSpacing.medium),
        Expanded(
          child: RawCapCenter(
            child: keycapText(
              d.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.label
                  .merge(s?.textStyle)
                  .copyWith(
                    color: current
                        ? face.legend
                        : s?.textStyle?.color ?? theme.colors.text,
                    fontWeight: current
                        ? FontWeight.w600
                        : s?.textStyle?.fontWeight ?? FontWeight.w500,
                  ),
            ),
          ),
        ),
      ],
    ),
  );
}

// A place's name in a bar or a rail grows a third at most: five names share
// a phone's width, and each stays whole, printing smaller past its key's
// width (the side column carries them at full size from 1024).
TextScaler _placeNameScaler(BuildContext context, double? cap) => cap == null
    ? MediaQuery.textScalerOf(context)
    : MediaQuery.textScalerOf(context).clamp(maxScaleFactor: cap);

// A place's key in a phone's bar: its glyph over its name.
Widget _barKey(
  BuildContext context,
  KeycapDestination d,
  List<KeycapDestination> among,
  Set<WidgetState> states,
  bool current,
  double? cap, [
  List<KeycapStyle?> styles = const [],
]) => RawTapTargetPadding(
  child: _placeKey(
    context,
    states,
    current,
    KeycapNavigationBar.keyHeight,
    (KeycapCapDecoration face, RawStyleOf s) =>
        _stackedLegend(context, d, among, face, current, cap, s),
    cap: cap,
    styles: styles,
  ),
);

// The place style on a key: its outline, depth and shadows. Its colours,
// edge and padding stay the strip's.
KeycapCapDecoration _placeStyled(
  KeycapThemeData theme,
  RawStyleOf s,
  Set<WidgetState> states,
  KeycapCapDecoration face,
) {
  var out = face;
  if (keycapShaped(s)) {
    final shape = s.shape;
    final radius = s.borderRadius;
    final corners = s.corners;
    out = RawStyleOf([
      KeycapStyle(
        shape: shape == null ? null : WidgetStatePropertyAll(shape),
        borderRadius: radius == null ? null : WidgetStatePropertyAll(radius),
        corners: corners == null ? null : WidgetStatePropertyAll(corners),
      ),
    ], states).on(out, theme.shapeScheme.corners);
  }
  if (s.depth case final deep?) out = out.copyWith(depth: deep);
  if (s.shadows case final cast?) out = out.copyWith(shadows: cast);
  return out;
}

Widget _placeKey(
  BuildContext context,
  Set<WidgetState> states,
  bool current,
  double height,
  Widget Function(KeycapCapDecoration face, RawStyleOf s) legend, {
  double? width,
  bool stacked = true,
  double? cap,
  List<KeycapStyle?> styles = const [],
}) {
  final theme = KeycapTheme.of(context);
  final s = RawStyleOf(styles, states);
  final strength = keycapStrengthOf(theme, s);
  final face = _placeStyled(
    theme,
    s,
    states,
    keycapPlaceFace(theme, states, current, strength),
  );
  // Taller as its name grows: a stacked name (a bar's, a rail's) grows a
  // third at most, a side column's row of words grows in full.
  final grown = stacked
      ? KeycapMetrics.grown(
          context,
          height,
          theme.textTheme.legend,
          scaler: _placeNameScaler(context, cap),
        )
      : KeycapMetrics.grown(context, height, theme.textTheme.label);
  final box = keycapControlSize(s, Size(width ?? 0, grown));
  final tall = box.height;
  // A deeper profile's walls stand round the face, not over it: a stacked
  // key grows by the wall the classic profile does not show.
  final walls = keycapWalls(theme, tall, strength);
  final classic = KeycapProfile.classic.walls(tall);
  final deeper = stacked
      ? math.max(0.0, walls.front + walls.back - classic.front - classic.back)
      : 0.0;
  return SizedBox(
    width: width == null ? null : box.width,
    height: tall + deeper,
    child: AnimatedKeycapCap(
      decoration: face,
      walls: walls,
      child: Center(child: legend(face, s)),
    ),
  );
}

/// A bar with the app's destinations, for the bottom of a phone. A [KeycapScaffold] has it already.
///
/// ```dart
/// KeycapNavigationBar(destinations: places, selectedIndex: at, onDestinationSelected: go)
/// ```
class KeycapNavigationBar extends StatelessWidget {
  /// A bar with [destinations], of which [selectedIndex] is selected.
  const KeycapNavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.style,
    this.maxTextScale = 1.3,
  }) : _keys = null;

  // The strip round keys [KeycapScaffold]'s shell has built.
  const KeycapNavigationBar._shell(List<Widget> this._keys, {this.style})
    : maxTextScale = 1.3,
      destinations = const [],
      selectedIndex = 0,
      onDestinationSelected = KeycapNavigationRail._ignore;

  final List<Widget>? _keys;

  /// The destinations, in order.
  final List<KeycapDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the pressed destination.
  final ValueChanged<int> onDestinationSelected;

  /// The style; it overrides [KeycapThemeData.navigationStyle]. `backgroundColor` is for the bar.
  ///
  /// Also uses `iconSize`.
  final KeycapStyle? style;

  /// The most the labels grow with the user's text size, as a multiple; null has no limit.
  final double? maxTextScale;

  /// The height of a button.
  static const double keyHeight = 52;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final layered = RawStyleOf([style, theme.navigationStyle], const {});
    final media = MediaQuery.of(context);
    final keys =
        _keys ??
        [
          for (final (i, d) in destinations.indexed)
            KeyedSubtree(
              key: d.key,
              child: RawNavigationItem(
                index: i,
                child: RawButton(
                  onPressed: () => onDestinationSelected(i),
                  selected: i == selectedIndex,
                  semanticSelected: i == selectedIndex,
                  semanticLabel: d.labelText,
                  excludeSemantics: true,
                  builder: (context, states, _) => _barKey(
                    context,
                    d,
                    destinations,
                    states,
                    i == selectedIndex,
                    maxTextScale,
                    [style, theme.navigationStyle],
                  ),
                ),
              ),
            ),
        ];
    final room = layered.padding(Directionality.of(context));
    final Widget strip = DecoratedBox(
      decoration: BoxDecoration(
        color: layered.backgroundColor ?? theme.colors.background,
        border: Border(
          top: layered.side ?? BorderSide(color: theme.colors.hairline),
        ),
      ),
      child: Padding(
        padding: room == null
            ? EdgeInsets.fromLTRB(
                KeycapSpacing.small,
                KeycapSpacing.small,
                KeycapSpacing.small,
                KeycapSpacing.small + media.padding.bottom,
              )
            : room + EdgeInsets.only(bottom: media.padding.bottom),
        child: Row(
          children: [
            for (final k in keys)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: KeycapMetrics.keyGap / 2,
                  ),
                  child: k,
                ),
              ),
          ],
        ),
      ),
    );
    // In the shell the strip is ui_core's tab bar, its keys its tabs; alone
    // it keeps its keys' nodes together.
    if (_keys != null) return strip;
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

/// A narrow column with the app's destinations, for the side of a tablet. For a wide window, use a
/// [KeycapSideNavigation]. A [KeycapScaffold] has both already.
///
/// ```dart
/// KeycapNavigationRail(destinations: places, selectedIndex: at, onDestinationSelected: go)
/// ```
class KeycapNavigationRail extends StatelessWidget {
  /// A rail with [destinations], of which [selectedIndex] is selected.
  const KeycapNavigationRail({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.action,
    this.style,
    this.maxTextScale = 1.3,
  }) : _keys = null;

  const KeycapNavigationRail._shell(
    List<Widget> this._keys, {
    this.action,
    this.style,
  }) : maxTextScale = 1.3,
       destinations = const [],
       selectedIndex = 0,
       onDestinationSelected = _ignore;

  static void _ignore(int _) {}

  /// The destinations, in order.
  final List<KeycapDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the pressed destination.
  final ValueChanged<int> onDestinationSelected;

  /// A button above the destinations, for the app's main action.
  final Widget? action;

  /// The style; it overrides [KeycapThemeData.navigationRailStyle] and [KeycapThemeData.navigationStyle].
  /// `backgroundColor` is for the rail, and `sideColor` for the line beside it.
  ///
  /// Also uses `iconSize` and `mouseCursor`.
  final KeycapStyle? style;

  final List<Widget>? _keys;

  /// The most the labels grow with the user's text size, as a multiple; null has no limit.
  final double? maxTextScale;

  /// The width.
  static const double width = 88;

  /// The size of a button.
  static const Size keySize = Size(68, 56);

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final media = MediaQuery.of(context);
    final keys =
        _keys ??
        [
          for (final (i, d) in destinations.indexed)
            KeyedSubtree(
              key: d.key,
              child: RawNavigationItem(
                index: i,
                child: RawButton(
                  mouseCursor: keycapCursor([
                    style,
                    theme.navigationRailStyle,
                    theme.navigationStyle,
                  ]),
                  onPressed: () => onDestinationSelected(i),
                  selected: i == selectedIndex,
                  semanticSelected: i == selectedIndex,
                  semanticLabel: d.labelText,
                  excludeSemantics: true,
                  builder: (context, states, _) => _placeKey(
                    context,
                    states,
                    i == selectedIndex,
                    keySize.height,
                    (KeycapCapDecoration face, RawStyleOf s) => _stackedLegend(
                      context,
                      d,
                      destinations,
                      face,
                      i == selectedIndex,
                      maxTextScale,
                      s,
                    ),
                    width: keySize.width,
                    cap: maxTextScale,
                    styles: [
                      style,
                      theme.navigationRailStyle,
                      theme.navigationStyle,
                    ],
                  ),
                ),
              ),
            ),
        ];
    final layered = RawStyleOf([
      style,
      theme.navigationRailStyle,
      theme.navigationStyle,
    ], const {});
    final room = layered.padding(Directionality.of(context));
    return RawNavigationGroup(
      mode: RawNavigationMode.rail,
      selectedIndex: selectedIndex,
      count: destinations.length,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: layered.backgroundColor ?? theme.colors.background,
          border: BorderDirectional(
            end:
                layered.side ??
                BorderSide(color: layered.sideColor ?? theme.colors.hairline),
          ),
        ),
        child: RawNavigationSafeArea(
          child: SizedBox(
            width: width,
            // In a low window, as a phone held sideways, the keys scroll.
            child: PrimaryScrollController.none(
              child: RawScrollingBody(
                expand: true,
                minChildHeight: 64,
                child: Padding(
                  padding: room == null
                      ? EdgeInsets.only(
                          top: media.padding.top + KeycapSpacing.regular,
                          bottom: media.padding.bottom + KeycapSpacing.regular,
                        )
                      : room +
                            EdgeInsets.only(
                              top: media.padding.top,
                              bottom: media.padding.bottom,
                            ),
                  child: Column(
                    children: [
                      if (action != null) ...[
                        action!,
                        const SizedBox(height: KeycapSpacing.large),
                      ],
                      for (final (i, k) in keys.indexed) ...[
                        if (i > 0)
                          const SizedBox(height: KeycapMetrics.keyGap * 2),
                        k,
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
}

/// A wide column with the app's destinations, for the side of a desktop window. A [KeycapScaffold] has it already.
///
/// ```dart
/// KeycapSideNavigation(destinations: places, selectedIndex: at, onDestinationSelected: go, header: Text('Shelf'))
/// ```
class KeycapSideNavigation extends StatelessWidget {
  /// A column with [destinations], of which [selectedIndex] is selected.
  const KeycapSideNavigation({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.header,
    this.action,
    this.footer,
    this.style,
  }) : _keys = null;

  const KeycapSideNavigation._shell(
    List<Widget> this._keys, {
    this.header,
    this.action,
    this.footer,
    this.style,
  }) : destinations = const [],
       selectedIndex = 0,
       onDestinationSelected = KeycapNavigationRail._ignore;

  /// The destinations, in order.
  final List<KeycapDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the pressed destination.
  final ValueChanged<int> onDestinationSelected;

  /// A widget at the top, such as the app's name.
  final Widget? header;

  /// A button below the [header], for the app's main action.
  final Widget? action;

  /// A widget at the bottom, such as the user's account.
  final Widget? footer;

  /// The style; it overrides [KeycapThemeData.sideNavigationStyle] and [KeycapThemeData.navigationStyle].
  /// `backgroundColor` is for the column, `sideColor` for the line beside it, and `padding` for the space round its
  /// buttons.
  ///
  /// Also uses `iconSize` and `mouseCursor`.
  final KeycapStyle? style;

  final List<Widget>? _keys;

  /// The width.
  static const double width = 264;

  /// The height of a button.
  static const double keyHeight = 44;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final media = MediaQuery.of(context);
    final keys =
        _keys ??
        [
          for (final (i, d) in destinations.indexed)
            KeyedSubtree(
              key: d.key,
              child: RawNavigationItem(
                index: i,
                child: RawButton(
                  mouseCursor: keycapCursor([
                    style,
                    theme.sideNavigationStyle,
                    theme.navigationStyle,
                  ]),
                  onPressed: () => onDestinationSelected(i),
                  selected: i == selectedIndex,
                  semanticSelected: i == selectedIndex,
                  semanticLabel: d.labelText,
                  excludeSemantics: true,
                  builder: (context, states, _) => _placeKey(
                    context,
                    states,
                    i == selectedIndex,
                    keyHeight,
                    (KeycapCapDecoration face, RawStyleOf s) =>
                        _rowLegend(context, d, face, i == selectedIndex, s),
                    stacked: false,
                    styles: [
                      style,
                      theme.sideNavigationStyle,
                      theme.navigationStyle,
                    ],
                  ),
                ),
              ),
            ),
        ];
    final layered = RawStyleOf([
      style,
      theme.sideNavigationStyle,
      theme.navigationStyle,
    ], const {});
    final room = layered.padding(Directionality.of(context));
    return RawNavigationGroup(
      mode: RawNavigationMode.sidebar,
      selectedIndex: selectedIndex,
      count: destinations.length,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: layered.backgroundColor ?? theme.colors.background,
          border: BorderDirectional(
            end:
                layered.side ??
                BorderSide(color: layered.sideColor ?? theme.colors.hairline),
          ),
        ),
        child: RawNavigationSafeArea(
          child: SizedBox(
            width: width,
            // In a low window the keys scroll between what is above and below.
            child: PrimaryScrollController.none(
              child: RawScrollingBody(
                expand: true,
                minChildHeight: 96,
                padding: room == null
                    ? EdgeInsets.fromLTRB(
                        KeycapSpacing.regular,
                        // A name at the head starts where a desk's app bar does.
                        media.padding.top +
                            (header == null ? KeycapSpacing.large : 0),
                        KeycapSpacing.regular,
                        media.padding.bottom + KeycapSpacing.regular,
                      )
                    : room +
                          EdgeInsets.only(
                            top: media.padding.top,
                            bottom: media.padding.bottom,
                          ),
                top: header == null && action == null
                    ? null
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (header != null)
                            Padding(
                              padding: const EdgeInsetsDirectional.only(
                                start: KeycapSpacing.medium,
                                bottom: KeycapSpacing.large,
                              ),
                              // The app's name in a band as tall as a desk's app bar,
                              // its capitals on the band's middle as the bar title's
                              // are: it reads on one line with the page's title beside
                              // it.
                              child: SizedBox(
                                height: KeycapAppBar.height,
                                child: Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: RawCapCenter(child: header!),
                                ),
                              ),
                            ),
                          if (action != null) ...[
                            action!,
                            const SizedBox(height: KeycapSpacing.large),
                          ],
                        ],
                      ),
                bottom: footer,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, k) in keys.indexed) ...[
                      if (i > 0) const SizedBox(height: KeycapMetrics.keyGap),
                      k,
                    ],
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

/// The frame of an app with several destinations: a bar at the bottom of a phone, a rail from a width of 600, and a
/// wide column at the side from 1024, with the page beside it. [modeForWidth] changes these widths.
///
/// [KeycapScaffold.branches] gives each destination a navigator of its own, so that a page opened there keeps the
/// navigation. With [KeycapScaffold], you change the [body] yourself, such as with a router.
///
/// ```dart
/// KeycapScaffold.branches(destinations: const [KeycapDestination(icon: Icon(LucideIcons.notebook), label: Text('Notes')), KeycapDestination(icon: Icon(LucideIcons.tag), label: Text('Tags'))], selectedIndex: place, onDestinationSelected: (i) => setState(() => place = i), branches: [(context) => const NotesPage(), (context) => const TagsPage()])
/// ```
class KeycapScaffold extends StatelessWidget {
  /// The navigation round a [body] of your own.
  const KeycapScaffold({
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
    this.modeForWidth = KeycapScaffold.modeFor,
    this.style,
    this.maxTextScale = 1.3,
  }) : branches = null,
       navigatorKeys = null,
       backBehavior = RawBranchBackBehavior.firstDestination,
       hideBarOnPush = false;

  /// A frame with a navigator for each destination, which begins with its page in [branches]. A page opened there keeps
  /// the rail or the side column beside it.
  const KeycapScaffold.branches({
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
    this.modeForWidth = KeycapScaffold.modeFor,
    this.style,
    this.maxTextScale = 1.3,
  }) : body = null;

  /// A bar below a width of 600, a rail below 1024, and a side column from there on.
  static RawNavigationMode modeFor(double width) => width < 600
      ? RawNavigationMode.bar
      : width < 1024
      ? RawNavigationMode.rail
      : RawNavigationMode.sidebar;

  /// The destinations, in order.
  final List<KeycapDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the pressed destination.
  final ValueChanged<int> onDestinationSelected;

  /// The content of the page; null with [branches].
  final Widget? body;

  /// Builds the first page of each destination; null with [body].
  final List<WidgetBuilder>? branches;

  /// Keys for the navigators, to open a page from outside; null uses its own.
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// Where going back leads from the first page of a destination.
  final RawBranchBackBehavior backBehavior;

  /// Whether the bar of a phone is hidden while a page is open over the first page of a destination.
  final bool hideBarOnPush;

  /// A widget at the top of the side column, such as the app's name.
  final Widget? header;

  /// A button above the destinations of the rail, for the app's main action.
  final Widget? action;

  /// The button for the same action in the side column, where there is space for a label.
  final Widget? wideAction;

  /// A widget at the bottom of the side column, such as the user's account.
  final Widget? sideFooter;

  /// Whether the bar on a phone shows. Set it to false while a page is open over the first page of a destination. The
  /// rail and the side column always show.
  final bool showNavigation;

  /// Chooses the bar, the rail or the side column for a width; [modeFor] by default.
  final RawNavigationModeForWidth modeForWidth;

  /// The most the labels in the bar and the rail grow with the user's text size, as a multiple; null has no limit. In
  /// the side column there is none.
  final double? maxTextScale;

  /// The style of the navigation; see [KeycapNavigationBar.style], [KeycapNavigationRail.style] and
  /// [KeycapSideNavigation.style].
  final KeycapStyle? style;

  Widget _destination(
    BuildContext context,
    RawNavigationDestination _,
    RawDestinationDetails details,
  ) {
    final d = destinations[details.index];
    final current = details.index == selectedIndex;
    final theme = KeycapTheme.of(context);
    return KeyedSubtree(
      key: d.key,
      child: switch (details.mode) {
        RawNavigationMode.bar => _barKey(
          context,
          d,
          destinations,
          details.states,
          current,
          maxTextScale,
          [style, theme.navigationStyle],
        ),
        RawNavigationMode.rail || RawNavigationMode.top => _placeKey(
          context,
          details.states,
          current,
          KeycapNavigationRail.keySize.height,
          (KeycapCapDecoration face, RawStyleOf s) => _stackedLegend(
            context,
            d,
            destinations,
            face,
            current,
            maxTextScale,
            s,
          ),
          width: KeycapNavigationRail.keySize.width,
          cap: maxTextScale,
          styles: [style, theme.navigationRailStyle, theme.navigationStyle],
        ),
        RawNavigationMode.sidebar => _placeKey(
          context,
          details.states,
          current,
          KeycapSideNavigation.keyHeight,
          (KeycapCapDecoration face, RawStyleOf s) =>
              _rowLegend(context, d, face, current, s),
          stacked: false,
          styles: [style, theme.sideNavigationStyle, theme.navigationStyle],
        ),
      },
    );
  }

  Widget _navigation(BuildContext context, RawNavigationDetails details) =>
      switch (details.mode) {
        RawNavigationMode.bar => KeycapNavigationBar._shell(
          details.destinations,
          style: style,
        ),
        RawNavigationMode.rail ||
        RawNavigationMode.top => KeycapNavigationRail._shell(
          details.destinations,
          action: action,
          style: style,
        ),
        RawNavigationMode.sidebar => KeycapSideNavigation._shell(
          details.destinations,
          header: header,
          action: wideAction ?? action,
          footer: sideFooter,
          style: style,
        ),
      };

  @override
  Widget build(BuildContext context) {
    final destinations = [
      for (final d in this.destinations)
        RawNavigationDestination(
          label: d.labelText,
          icon: _drawnByTheDestination,
          data: d,
        ),
    ];
    final branches = this.branches;
    if (branches != null) {
      return RawAdaptiveShell.branches(
        navigationMotion: RawMotion.spring(
          dampingRatio: KeycapTheme.of(context).motion.panelSpring.dampingRatio,
          stiffness: KeycapTheme.of(context).motion.panelSpring.stiffness,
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
        dampingRatio: KeycapTheme.of(context).motion.panelSpring.dampingRatio,
        stiffness: KeycapTheme.of(context).motion.panelSpring.stiffness,
      ),
      modeForWidth: modeForWidth,
      showNavigation: showNavigation,
      destinations: destinations,
      selectedIndex: selectedIndex,
      onDestinationSelected: onDestinationSelected,
      destinationBuilder: _destination,
      navigationBuilder: _navigation,
      // The body keeps its children's nodes apart. A Navigator here would
      // otherwise hang its route's node off this one, and a list opening
      // over the route gives the route a node between them: on the web the
      // focused field's input moves into it and the browser blurs it, so the
      // tap that opened the list loses focus.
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
        EnumProperty<RawBranchBackBehavior>(
          'backBehavior',
          backBehavior,
          defaultValue: RawBranchBackBehavior.firstDestination,
        ),
      )
      ..add(
        FlagProperty(
          'showNavigation',
          value: showNavigation,
          ifFalse: 'navigation hidden',
        ),
      );
  }
}

/// A page with a [topBar], a [body] that scrolls and a [footer] for its buttons. In a wide window the content is at
/// most [maxWidth] wide.
///
/// ```dart
/// KeycapScreen(topBar: const KeycapAppBar(title: Text('Settings')), body: settings)
/// ```
class KeycapScreen extends StatelessWidget {
  /// A page with [body].
  const KeycapScreen({
    super.key,
    required this.body,
    this.topBar,
    this.footer,
    this.scroll = true,
    this.fullBleed = false,
    this.maxWidth = pageWidth,
    this.alignment = Alignment.topCenter,
    this.scrollController,
    this.style,
  });

  /// The style; it overrides [KeycapThemeData.screenStyle]. `backgroundColor` is for the page, and `sideColor` for the
  /// lines below the bar and above the footer. Doesn't use `foregroundColor`, `shape`, `borderRadius`, `corners`,
  /// `textStyle`, `depth` and `shadows`.
  final KeycapStyle? style;

  /// The page's content.
  final Widget body;

  /// The bar at the top, usually a [KeycapAppBar].
  final Widget? topBar;

  /// The buttons at the bottom, such as Save. On a phone they are as wide as the page.
  final Widget? footer;

  /// Whether the page scrolls. If false, [body] gets the height that is left and can scroll by itself.
  final bool scroll;

  /// Whether [body] fills the width, without the margins of the page.
  final bool fullBleed;

  /// The largest width of the content; [pageWidth] by default.
  final double maxWidth;

  /// Where the content is in a window that is wider than it; in the middle by default.
  final AlignmentGeometry alignment;

  /// The scroll controller of the page.
  final ScrollController? scrollController;

  /// The largest width of a page's content by default.
  static const double pageWidth = 1040;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final media = MediaQuery.of(context);
    final margin = KeycapSpacing.pageMargin(media.size.width);
    final bar = topBar;
    final foot = footer;
    final top = bar == null ? media.padding.top : 0.0;
    final bottom = foot == null ? media.padding.bottom : 0.0;
    final layered = RawStyleOf([style, theme.screenStyle], const {});
    final room = layered.padding(Directionality.of(context));
    final Widget page = fullBleed
        ? body
        : Padding(
            padding: room == null
                ? EdgeInsets.fromLTRB(
                    margin,
                    (bar == null ? KeycapSpacing.large : KeycapSpacing.small) +
                        top,
                    margin,
                    // A scrolling page's last row clears the foot by a huge
                    // step; a page that fills the window ends a large step
                    // above it.
                    (scroll ? KeycapSpacing.huge : KeycapSpacing.large) +
                        bottom,
                  )
                : room + EdgeInsets.only(top: top, bottom: bottom),
            child: body,
          );
    final Widget column = fullBleed
        ? page
        // Under the top bar's title: one column from the bar to the last
        // row, whatever the window's width.
        : Align(
            alignment: alignment,
            heightFactor: scroll ? 1 : null,
            child: ConstrainedBox(
              constraints: keycapConstraints(
                layered,
                maxWidth: maxWidth + 2 * margin,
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
    return RawStatusBarScrollToTop(
      child: ColoredBox(
        color: layered.backgroundColor ?? theme.colors.background,
        child: Padding(
          padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
          child: _UnderBar(
            rule: layered.sideColor ?? theme.colors.hairline,
            // The bar's title and keys stand over the content's column.
            bar: bar == null
                ? null
                : fullBleed
                ? bar
                : Align(
                    alignment: alignment,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: maxWidth + 2 * margin,
                      ),
                      child: bar,
                    ),
                  ),
            content: content,
            // The foot, ruled along its top. A toast stands above it, as a
            // Scaffold keeps a snackbar above its persistent footer buttons.
            foot: foot == null
                ? null
                : RawToasterKeepClear(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: theme.colors.background,
                        border: Border(
                          top:
                              layered.side ??
                              BorderSide(
                                color:
                                    layered.sideColor ?? theme.colors.hairline,
                              ),
                        ),
                      ),
                      // Its keys stand on the content's column: from 600 wide at
                      // the column's end, under the last field, not the window's.
                      child: Align(
                        alignment: alignment,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: fullBleed
                                ? double.infinity
                                : maxWidth + 2 * margin,
                          ),
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              margin,
                              KeycapSpacing.medium,
                              margin,
                              KeycapSpacing.medium + media.padding.bottom,
                            ),
                            child: media.size.width >= 600
                                ? Align(
                                    alignment: AlignmentDirectional.centerEnd,
                                    child: foot,
                                  )
                                : SizedBox(width: double.infinity, child: foot),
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
      ..add(FlagProperty('scroll', value: scroll, ifTrue: 'scroll'))
      ..add(FlagProperty('fullBleed', value: fullBleed, ifTrue: 'fullBleed'));
  }
}

// A page's bar over its content and its foot under it. While the content
// has scrolled under the bar, the bar is ruled along its foot, as the foot
// is along its top, so a row cut at the bar's edge reads as going on above.
class _UnderBar extends StatefulWidget {
  const _UnderBar({
    required this.rule,
    required this.bar,
    required this.content,
    required this.foot,
  });

  final Color rule;
  final Widget? bar;
  final Widget content;
  final Widget? foot;

  @override
  State<_UnderBar> createState() => _UnderBarState();
}

class _UnderBarState extends State<_UnderBar> {
  final GlobalKey _content = GlobalKey();
  bool _under = false;

  // Whether the content has told where it is. It does so after its first frame,
  // and a page may come back as far down as it was left: that frame asks it.
  bool _hasTold = false;

  bool _opensUnder() {
    var under = false;
    void look(Element element) {
      if (under || element.widget is EditableText) return;
      if (element case StatefulElement(
        state: ScrollableState(:final position),
      )) {
        under =
            position.axis == Axis.vertical &&
            position.hasPixels &&
            position.pixels > 0;
        return;
      }
      element.visitChildren(look);
    }

    look(_content.currentContext! as Element);
    return under;
  }

  bool _scrolled(Notification notification) {
    final metrics = switch (notification) {
      ScrollUpdateNotification(depth: 0, :final metrics) => metrics,
      ScrollMetricsNotification(depth: 0, :final metrics) => metrics,
      _ => null,
    };
    if (metrics != null && metrics.axis == Axis.vertical) {
      _hasTold = true;
      final under = metrics.extentBefore > 0;
      if (under != _under) setState(() => _under = under);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final bar = widget.bar;
    final foot = widget.foot;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?bar,
        Expanded(
          child: Stack(
            fit: StackFit.passthrough,
            clipBehavior: Clip.none,
            children: [
              NotificationListener<Notification>(
                onNotification: _scrolled,
                child: KeyedSubtree(key: _content, child: widget.content),
              ),
              // The bar's last line. It is built after the content.
              if (bar != null)
                Positioned(
                  left: 0,
                  right: 0,
                  top: -1,
                  height: 1,
                  child: IgnorePointer(
                    child: Builder(
                      builder: (context) {
                        if (!_hasTold) _under = _opensUnder();
                        return ColoredBox(
                          color: _under
                              ? widget.rule
                              : widget.rule.withValues(alpha: 0),
                        );
                      },
                    ),
                  ),
                ),
            ],
          ),
        ),
        ?foot,
      ],
    );
  }
}

/// The title of a page above its content, for a page whose bar has no title.
///
/// ```dart
/// const KeycapPageTitle(Text('Notes'), subtitle: Text('42 notes in 5 folders'))
/// ```
class KeycapPageTitle extends StatelessWidget {
  /// A title with [text].
  const KeycapPageTitle(
    this.text, {
    super.key,
    this.subtitle,
    this.trailing,
    this.style,
  });

  /// The style; it overrides [KeycapThemeData.pageTitleStyle]. Uses only `foregroundColor`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `textStyle`.
  final KeycapStyle? style;

  /// The title, usually a [Text].
  final Widget text;

  /// A second line below the title.
  final Widget? subtitle;

  /// A widget at the end, such as a button.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final words = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: keycapText(
            text,
            style: _titled(
              theme.textTheme.title,
              RawStyleOf([style, theme.pageTitleStyle], const {}),
            ),
          ),
        ),
        if (subtitle != null)
          Padding(
            padding: const EdgeInsets.only(top: KeycapSpacing.tight),
            child: keycapText(subtitle!, style: theme.textTheme.secondary),
          ),
      ],
    );
    final sized = RawStyleOf([style, theme.pageTitleStyle], const {});
    final room = sized.padding(Directionality.of(context));
    Widget out = trailing == null
        ? words
        : Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: words),
              const SizedBox(width: KeycapSpacing.regular),
              trailing!,
            ],
          );
    if (room != null) out = Padding(padding: room, child: out);
    return keycapSized(sized, out);
  }
}

// [base] with a style's text style and foreground over it.
TextStyle _titled(TextStyle base, RawStyleOf s) {
  final merged = base.merge(s.textStyle);
  final ink = s.foregroundColor;
  return ink == null ? merged : merged.copyWith(color: ink);
}
