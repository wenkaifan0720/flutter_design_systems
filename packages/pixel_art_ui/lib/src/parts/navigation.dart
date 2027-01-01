import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/device_box.dart';
import '../grid/grid.dart';
import '../grid/shape.dart';
import '../icons/icons.dart';
import '../theme/fonts.dart';
import '../theme/materials.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'actions.dart';
import 'button.dart';
import 'common.dart';
import 'dialog.dart';
import 'focus.dart';
import 'kit.dart';
import 'overlays.dart';
import 'route_theme.dart';
import 'select.dart';
import 'text_field.dart';

/// The height of the row in an app bar, the same with and without a back
/// button.
double _barBand(BuildContext context, PixelThemeData theme) =>
    PixelGrid.of(context).art(pixelKeyFace(context, theme) + theme.relief.band);

/// How many art pixels the title of a bar is moved up, so that it is level with
/// the buttons beside it.
int _titleLift(BuildContext context, PixelThemeData theme, TextStyle title) {
  final face = PixelFace.ofFamily(title.fontFamily);
  final size = title.fontSize;
  if (face == null || size == null) return 0;
  // Art pixels a font pixel.
  final k = math.max(
    1,
    (size / (face.em * PixelGrid.of(context).unit)).round(),
  );
  final line = pixelLineArt(context, title);
  final key = pixelKeyFace(context, theme);
  final band = theme.relief.band;
  // Both middles below the row's middle, in half art pixels.
  final glyph = -(key + band) + 2 * ((key - 12) ~/ 2) + 11;
  final caps =
      (line - (face.ascent + face.descent) * k) +
      (2 * face.ascent - face.cap) * k -
      line;
  return ((caps - glyph) / 2).round();
}

/// The bar at the top of a page, with its [title] and [actions].
///
/// On a page that was opened from another one it has a back button.
///
/// {@category Navigation}
class PixelAppBar extends StatelessWidget {
  /// An app bar with [title].
  const PixelAppBar({
    super.key,
    this.title,
    this.leading,
    this.actions = const [],
    this.automaticallyImplyLeading = true,
    this.style,
  });

  /// The title of the page, on one line.
  final Widget? title;

  /// Something before the title, instead of the back button.
  final Widget? leading;

  /// Buttons at the end.
  final List<Widget> actions;

  /// Whether it has a back button when there is a page to go back to.
  final bool automaticallyImplyLeading;

  /// Its style, over [PixelThemeData.appBarStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `sideColor`, `padding`,
  /// `textStyle` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final l = RawWidgetsLocalizations.of(context);
    final look = PixelStyleOf([style, theme.appBarStyle], const {});
    final room =
        look.artPadding(grid, Directionality.of(context)) ??
        (left: 4, top: 3, right: 4, bottom: 4);
    final ramp = look.ramp(c.surface);
    final back =
        leading ??
        (automaticallyImplyLeading && (ModalRoute.canPopOf(context) ?? false)
            ? PixelIconButton(
                flat: true,
                icon: const PixelIcon(PixelIcons.back),
                semanticLabel: l.backButtonTooltip,
                onPressed: () => Navigator.maybePop(context),
              )
            : null);
    final name = title;
    return PixelPaint(
      painter: (canvas) => canvas
        ..rect(0, 0, canvas.width, canvas.height, ramp.face)
        ..rect(0, canvas.height - 1, canvas.width, 1, look.outline(c.edge)),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          grid.art(room.left),
          grid.art(room.top) +
              grid.ceilExtent(MediaQuery.paddingOf(context).top),
          grid.art(room.right),
          grid.art(room.bottom),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: _barBand(context, theme)),
          child: Row(
            children: [
              if (back != null) ...[back, const PixelGapX(3)],
              Expanded(
                child: name == null
                    ? const SizedBox.shrink()
                    : Transform.translate(
                        offset: Offset(
                          0,
                          -grid.art(
                            _titleLift(
                              context,
                              theme,
                              look.text(theme.textTheme.title),
                            ),
                          ),
                        ),
                        child: Semantics(
                          header: true,
                          child: pixelLabel(
                            name,
                            style: look.text(theme.textTheme.title),
                            color: look.words(c.text),
                            maxLines: 1,
                          ),
                        ),
                      ),
              ),
              for (final action in actions) ...[const PixelGapX(2), action],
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
      ..add(IntProperty('actions', actions.length))
      ..add(
        FlagProperty(
          'automaticallyImplyLeading',
          value: automaticallyImplyLeading,
          ifFalse: 'no implied back key',
        ),
      );
  }
}

/// A destination of the app's navigation.
///
/// {@category Navigation}
@immutable
class PixelDestination {
  /// A destination with [icon] and [label].
  const PixelDestination({required this.icon, required this.label, this.key});

  /// The icon.
  final Widget icon;

  /// The label.
  final String label;

  /// The key of its button, to find it in a test.
  final Key? key;
}

// A place in a bar or a rail: its glyph over its name. The current place's
// glyph stands in a sunk plate lit by a lamp of the fill colour. A mouse lays
// nothing under either.
Widget _stackedPlace(
  BuildContext context,
  PixelDestination d,
  Set<WidgetState> states,
  bool current,
  List<PixelStyle?> layers,
) {
  final theme = PixelTheme.of(context);
  final c = theme.colors;
  final grid = PixelGrid.of(context);
  final look = PixelStyleOf(layers, {
    ...states,
    if (current) WidgetState.selected,
  });
  final off = states.contains(WidgetState.disabled);
  final pressed = states.contains(WidgetState.pressed);
  final ink = off ? c.textFaint : look.words(current ? c.text : c.textMuted);
  final lamp = look.ramp(c.fill);
  return PixelFocusMark(
    shown: states.contains(WidgetState.focused),
    child: PixelPaint(
      minSize: (26, 0),
      painter: (canvas) {
        const w = 22;
        final x = (canvas.width - w) ~/ 2;
        if (current) {
          canvas
            ..well(
              colors: c,
              effects: look.relief(theme.relief),
              corner: PixelCorners.small,
              x: x,
              y: 1,
              w: w,
              h: 17,
            )
            ..rect(x + 4, 15, w - 8, 1, lamp.face);
        } else if (!off && pressed) {
          canvas.dither(x, 1, w, 17, c.well.band, 16);
        }
      },
      child: Padding(
        padding: EdgeInsets.only(top: grid.art(2), bottom: grid.art(2)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: grid.art(13),
              child: Center(child: pixelTinted(d.icon, look.glyph(ink))),
            ),
            if (_PlaceNames.shownIn(context)) ...[
              const PixelGapY(4),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: _PlaceNames.cutIn(context)
                      ? grid.art(_nameGap ~/ 2)
                      : 0,
                ),
                child: PixelText(
                  d.label,
                  fit: !_PlaceNames.cutIn(context),
                  maxLines: _PlaceNames.cutIn(context) ? 1 : null,
                  overflow: _PlaceNames.cutIn(context)
                      ? TextOverflow.ellipsis
                      : null,
                  textAlign: TextAlign.center,
                  style: look
                      .text(theme.textTheme.caption)
                      .copyWith(
                        color: ink,
                        fontSize: _PlaceNames.sizeIn(context),
                      ),
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

// A place in a wide rail: its glyph beside its name, the current one in a
// sunk row with the lamp at its start.
Widget _rowPlace(
  BuildContext context,
  PixelDestination d,
  Set<WidgetState> states,
  bool current,
  List<PixelStyle?> layers,
) {
  final theme = PixelTheme.of(context);
  final c = theme.colors;
  final grid = PixelGrid.of(context);
  final look = PixelStyleOf(layers, {
    ...states,
    if (current) WidgetState.selected,
  });
  final off = states.contains(WidgetState.disabled);
  final pressed = states.contains(WidgetState.pressed);
  final hovered = states.contains(WidgetState.hovered);
  final ink = off ? c.textFaint : look.words(current ? c.text : c.textMuted);
  final lamp = look.ramp(c.fill);
  return PixelFocusMark(
    shown: states.contains(WidgetState.focused),
    child: PixelPaint(
      minSize: (0, 16),
      painter: (canvas) {
        if (current) {
          canvas
            ..well(
              colors: c,
              effects: look.relief(theme.relief),
              corner: PixelCorners.small,
            )
            // A marker down the row's start, inside the frame.
            ..startRect(1, 2, 2, canvas.height - 4, lamp.face);
        } else if (!off && (pressed || hovered)) {
          canvas.dither(
            0,
            0,
            canvas.width,
            canvas.height,
            pressed ? c.well.band : c.well.light,
            pressed ? 16 : 8,
          );
        }
      },
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          grid.art(7),
          grid.art(3),
          grid.art(5),
          grid.art(3),
        ),
        child: Row(
          children: [
            pixelTinted(d.icon, look.glyph(ink)),
            const PixelGapX(4),
            Expanded(
              child: pixelLabel(
                Text(d.label),
                style: look.text(theme.textTheme.label),
                color: ink,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

// The least art pixels between two names of a bar.
const int _nameGap = 4;

// The one size a bar gives its places' names, whether it shows them, and
// whether the longest are cut.
class _PlaceNames extends InheritedWidget {
  const _PlaceNames({
    required this.size,
    required this.shown,
    required this.cut,
    required super.child,
  });

  final double? size;
  final bool shown, cut;

  static _PlaceNames? _of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_PlaceNames>();

  static double? sizeIn(BuildContext context) => _of(context)?.size;

  static bool shownIn(BuildContext context) => _of(context)?.shown ?? true;

  static bool cutIn(BuildContext context) => _of(context)?.cut ?? false;

  @override
  bool updateShouldNotify(_PlaceNames old) =>
      size != old.size || shown != old.shown || cut != old.cut;
}

// How wide each of [words] is on a line, in art pixels.
List<int> _wordWidths(
  BuildContext context,
  Iterable<String> words,
  TextStyle style,
  double size,
) {
  final grid = PixelGrid.of(context);
  final base = DefaultTextStyle.of(context).style
      .merge(style)
      .copyWith(fontSize: size);
  return [
    for (final word in words)
      () {
        final painter = TextPainter(
          text: TextSpan(text: word, style: base),
          textDirection: Directionality.of(context),
          maxLines: 1,
        )..layout();
        final width = grid.ceil(painter.width);
        painter.dispose();
        return width;
      }(),
  ];
}

// Each place's share of a bar (or a step's of a row), in art pixels: even,
// unless a name and its [padding] are wider than an even share at the one
// size the names take. Then each takes its name's width and the room left
// is shared evenly, so no name breaks inside a word while the row can hold
// them all on a line. Null where it can't.
List<int>? _placeShares(
  BuildContext context,
  List<String> names,
  TextStyle style,
  double? size,
  int room,
  int count, {
  int padding = 0,
}) {
  final even = [for (var i = 0; i < count; i++) 1];
  if (size == null || names.length != count) return even;
  final widths = [
    for (final width in _wordWidths(context, names, style, size))
      width + padding,
  ];
  if (widths.every((width) => width <= room ~/ count)) return even;
  final need = widths.fold(0, (sum, width) => sum + width);
  if (need > room) return null;
  final rest = (room - need) ~/ count;
  return [for (final width in widths) width + rest];
}

// Each place's share of a bar too narrow for its names and the gaps between
// them: the widest give way, down to two thirds of themselves. Null where that
// is not enough.
List<int>? _cutShares(List<int> names, int room) {
  final shares = [for (final width in names) width + _nameGap];
  var over = shares.fold(0, (sum, share) => sum + share) - room;
  while (over > 0) {
    var widest = 0;
    for (var i = 1; i < shares.length; i++) {
      if (shares[i] > shares[widest]) widest = i;
    }
    shares[widest]--;
    if ((shares[widest] - _nameGap) * 3 < names[widest] * 2) return null;
    over--;
  }
  return shares;
}

// The places as keys of their own, for a bar or a rail outside a scaffold.
List<Widget> _ownPlaces(
  List<PixelDestination> destinations,
  int selectedIndex,
  ValueChanged<int> onSelected,
  List<PixelStyle?> layers,
  Widget Function(BuildContext, PixelDestination, Set<WidgetState>, bool) face,
) => [
  for (final (i, d) in destinations.indexed)
    KeyedSubtree(
      key: d.key,
      child: RawNavigationItem(
        index: i,
        child: RawButton(
          mouseCursor: pixelPressCursor(layers),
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

/// The navigation bar at the bottom of a phone.
///
/// {@category Navigation}
class PixelNavigationBar extends StatelessWidget {
  /// A bar with [destinations].
  const PixelNavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.style,
  }) : _items = null;

  const PixelNavigationBar._shell(
    List<Widget> this._items, {
    this.destinations = const [],
    this.style,
  }) : selectedIndex = 0,
       onDestinationSelected = _ignore;

  final List<Widget>? _items;

  /// The destinations, in order.
  final List<PixelDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the destination the user pressed.
  final ValueChanged<int> onDestinationSelected;

  /// Its style, over [PixelThemeData.navigationStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `iconColor`, `sideColor`,
  /// `textStyle`, `mouseCursor` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final layers = [style, theme.navigationStyle];
    final look = PixelStyleOf(layers, const {});
    final face =
        (look.backgroundColor != null ? look.ramp(c.surface) : c.surface).face;
    final items =
        _items ??
        _ownPlaces(
          destinations,
          selectedIndex,
          onDestinationSelected,
          layers,
          (context, d, states, current) => RawTapTargetPadding(
            child: _stackedPlace(context, d, states, current, layers),
          ),
        );
    final Widget strip = PixelPaint(
      painter: (canvas) => canvas
        ..rect(0, 0, canvas.width, canvas.height, face)
        ..rect(0, 0, canvas.width, 1, look.outline(c.edge)),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          grid.art(2),
          grid.art(3),
          grid.art(2),
          grid.art(1) + grid.ceilExtent(MediaQuery.paddingOf(context).bottom),
        ),
        // Whole art pixels to each place. Their names step down together,
        // to the one size the longest fits: none stands larger than the rest.
        child: LayoutBuilder(
          builder: (context, constraints) {
            final names = [for (final d in destinations) d.label];
            final style = look.text(theme.textTheme.caption);
            final room = grid.floor(constraints.maxWidth);
            final size = names.isEmpty
                ? null
                : pixelFitSize(
                    context,
                    names,
                    style,
                    grid.art(room ~/ items.length),
                  );
            final whole = _placeShares(
              context,
              names,
              style,
              size,
              room,
              items.length,
              padding: _nameGap,
            );
            // Too narrow for them all on a line, a name wraps at its spaces.
            // Where a word would break, the longest names are cut, and where
            // too little of them would be left the glyphs stand alone.
            final wraps =
                whole == null &&
                _wordWidths(
                  context,
                  [for (final name in names) ...name.split(' ')],
                  style,
                  size!,
                ).every((width) => width + _nameGap <= room ~/ items.length);
            final cut = whole == null && !wraps
                ? _cutShares(_wordWidths(context, names, style, size!), room)
                : null;
            return _PlaceNames(
              size: size,
              shown: whole != null || wraps || cut != null,
              cut: cut != null,
              child: PixelFlexRow(
                crossAxisAlignment: CrossAxisAlignment.start,
                flexes: whole ?? cut ?? [for (final _ in items) 1],
                children: items,
              ),
            );
          },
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

/// The navigation at the side of a tablet or a desktop, with an icon and a
/// label for each destination.
///
/// {@category Navigation}
class PixelNavigationRail extends StatelessWidget {
  /// A rail with [destinations].
  const PixelNavigationRail({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.extended = false,
    this.header,
    this.action,
    this.footer,
    this.style,
  }) : _items = null;

  const PixelNavigationRail._shell(
    List<Widget> this._items, {
    this.extended = false,
    this.header,
    this.action,
    this.footer,
    this.style,
    this.destinations = const [],
  }) : selectedIndex = 0,
       onDestinationSelected = _ignore;

  final List<Widget>? _items;

  /// The destinations, in order.
  final List<PixelDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the destination the user pressed.
  final ValueChanged<int> onDestinationSelected;

  /// Whether the labels are beside the icons, as in a sidebar.
  final bool extended;

  /// Something above the destinations, such as the name of the app. It is shown
  /// only when [extended].
  final Widget? header;

  /// A button above the destinations, for the app's main action.
  final Widget? action;

  /// Shown at the bottom.
  final Widget? footer;

  /// Its style, as in [PixelNavigationBar.style].
  final PixelStyle? style;

  /// The width in art pixels, without and with [extended]. It is larger for
  /// large text.
  static const (int, int) artWidths = (34, 96);

  // The art pixels of the longest place's name: a rail is never narrower
  // than its words.
  int _widestName(BuildContext context) {
    final theme = PixelTheme.of(context);
    final grid = PixelGrid.of(context);
    final look = PixelStyleOf([style, theme.navigationStyle], const {});
    var widest = 0;
    for (final place in destinations) {
      final painter = TextPainter(
        text: TextSpan(
          text: place.label,
          style: look.text(theme.textTheme.caption),
        ),
        textDirection: Directionality.of(context),
        maxLines: 1,
      )..layout();
      widest = math.max(widest, grid.ceil(painter.width));
      painter.dispose();
    }
    return widest;
  }

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final layers = [style, theme.navigationStyle];
    final look = PixelStyleOf(layers, const {});
    final face =
        (look.backgroundColor != null ? look.ramp(c.surface) : c.surface).face;
    // The rail widens with its words: a name is never cut by a larger text
    // size. Extended, it leaves a phone a strip of the page to press on.
    final em = theme.textTheme.caption.fontSize ?? 0;
    final width = extended
        ? math.min(
            math.max(artWidths.$2, grid.ceil(12 * em)),
            grid.floor(math.max(0, MediaQuery.widthOf(context) - 56)),
          )
        : math.max(
            artWidths.$1,
            math.max(grid.ceil(4.5 * em), _widestName(context) + 9),
          );
    final items =
        _items ??
        _ownPlaces(
          destinations,
          selectedIndex,
          onDestinationSelected,
          layers,
          (context, d, states, current) => extended
              ? RawTapTargetPadding(
                  minSize: Size(0, RawTapTargets.of(context).sizeOn().height),
                  child: _rowPlace(context, d, states, current, layers),
                )
              : RawTapTargetPadding(
                  child: _stackedPlace(context, d, states, current, layers),
                ),
        );
    final media = MediaQuery.paddingOf(context);
    // Whole pixels of the picture, so that what is beside the notch stays on them.
    final notch = grid.ceilExtent(RawNavigationSafeArea.widthOf(context));
    final Widget rail = PixelPaint(
      painter: (canvas) => canvas
        ..rect(0, 0, canvas.width, canvas.height, face)
        ..startRect(
          canvas.width - 1,
          0,
          1,
          canvas.height,
          look.outline(c.edge),
        ),
      child: SizedBox(
        width: grid.art(width) + notch,
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            grid.art(3) + notch,
            // A name at the head starts where an app bar's band does.
            grid.art(extended && header != null ? 3 : 4) +
                grid.ceilExtent(media.top),
            grid.art(4),
            grid.art(4) + grid.ceilExtent(media.bottom),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (extended && header != null) ...[
                Padding(
                  padding: EdgeInsetsDirectional.only(start: grid.art(4)),
                  // The app's name in a band as tall as an app bar's, lifted
                  // as the bar's title is: it reads on one line with the
                  // page's title beside it.
                  child: SizedBox(
                    height: _barBand(context, theme),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Transform.translate(
                        offset: Offset(
                          0,
                          -grid.art(
                            _titleLift(context, theme, theme.textTheme.title),
                          ),
                        ),
                        child: pixelLabel(
                          header!,
                          style: theme.textTheme.title,
                          color: look.words(c.text),
                          maxLines: 1,
                        ),
                      ),
                    ),
                  ),
                ),
                const PixelGapY(6),
              ],
              if (action != null) ...[
                Align(
                  alignment: extended
                      ? AlignmentDirectional.centerStart
                      : Alignment.center,
                  child: action,
                ),
                const PixelGapY(6),
              ],
              Expanded(
                child: SingleChildScrollView(
                  primary: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (i, item) in items.indexed) ...[
                        if (i > 0) const PixelGapY(2),
                        item,
                      ],
                    ],
                  ),
                ),
              ),
              if (footer != null) ...[const PixelGapY(4), footer!],
            ],
          ),
        ),
      ),
    );
    if (_items != null) return rail;
    return RawNavigationGroup(
      mode: extended ? RawNavigationMode.sidebar : RawNavigationMode.rail,
      selectedIndex: selectedIndex,
      count: destinations.length,
      child: rail,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('destinations', destinations.length))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(FlagProperty('extended', value: extended, ifTrue: 'extended'));
  }
}

/// An app's navigation round its pages: a bar at the bottom on a phone, a rail
/// at the side on a tablet and a sidebar on a desktop.
///
/// While a phone's keyboard is open, the page ends above it. The bar stays
/// where it is, behind the keyboard.
///
/// {@category Navigation}
class PixelScaffold extends StatelessWidget {
  /// The navigation around [body].
  const PixelScaffold({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required Widget this.body,
    this.header,
    this.action,
    this.wideAction,
    this.footer,
    this.showNavigation = true,
    this.modeForWidth = PixelScaffold.modeFor,
    this.style,
  }) : branches = null,
       navigatorKeys = null,
       backBehavior = RawBranchBackBehavior.firstDestination,
       hideBarOnPush = false;

  /// The navigation, with pages of its own for each destination.
  const PixelScaffold.branches({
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
    this.footer,
    this.showNavigation = true,
    this.modeForWidth = PixelScaffold.modeFor,
    this.style,
  }) : body = null;

  /// In a bar below a width of 600, in a rail below 1024, and in a sidebar from
  /// there on.
  static RawNavigationMode modeFor(double width) => width < 600
      ? RawNavigationMode.bar
      : width < 1024
      ? RawNavigationMode.rail
      : RawNavigationMode.sidebar;

  /// The destinations, in order.
  final List<PixelDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the destination the user pressed.
  final ValueChanged<int> onDestinationSelected;

  /// The page; null with [PixelScaffold.branches].
  final Widget? body;

  /// Builds the first page of each destination; null with a [body].
  final List<WidgetBuilder>? branches;

  /// The navigators of the destinations, to push a page from outside.
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// Where going back leads from the first page of a destination.
  final RawBranchBackBehavior backBehavior;

  /// Whether the bar at the bottom is hidden while a page is open over the
  /// first one of a destination.
  final bool hideBarOnPush;

  /// Something above the destinations in the sidebar, such as the name of the
  /// app.
  final Widget? header;

  /// A button for the app's main action, above the destinations in the rail and
  /// in the sidebar. The bar at the bottom doesn't have it.
  final Widget? action;

  /// The same button for the sidebar, where there is space for a label;
  /// [action] when null.
  final Widget? wideAction;

  /// Something at the bottom of the sidebar, such as the settings or an
  /// account.
  final Widget? footer;

  /// Whether the navigation is shown.
  final bool showNavigation;

  /// Which navigation shows at which width.
  final RawNavigationModeForWidth modeForWidth;

  /// Its style, over [PixelThemeData.scaffoldStyle], then
  /// [PixelThemeData.navigationStyle], as in [PixelNavigationBar.style].
  ///
  /// The `backgroundColor` is also that of the page.
  final PixelStyle? style;

  PixelStyle? _own(PixelThemeData theme) =>
      style?.merge(theme.scaffoldStyle) ?? theme.scaffoldStyle;

  Widget _destination(
    BuildContext context,
    RawNavigationDestination _,
    RawDestinationDetails details,
  ) {
    final d = destinations[details.index];
    final current = details.index == selectedIndex;
    final theme = PixelTheme.of(context);
    final layers = [style, theme.scaffoldStyle, theme.navigationStyle];
    return KeyedSubtree(
      key: d.key,
      child: switch (details.mode) {
        RawNavigationMode.bar => RawTapTargetPadding(
          child: _stackedPlace(context, d, details.states, current, layers),
        ),
        RawNavigationMode.rail || RawNavigationMode.top => RawTapTargetPadding(
          child: _stackedPlace(context, d, details.states, current, layers),
        ),
        RawNavigationMode.sidebar => RawTapTargetPadding(
          minSize: Size(0, RawTapTargets.of(context).sizeOn().height),
          child: _rowPlace(context, d, details.states, current, layers),
        ),
      },
    );
  }

  Widget _navigation(BuildContext context, RawNavigationDetails details) {
    final own = _own(PixelTheme.of(context));
    return switch (details.mode) {
      RawNavigationMode.bar => PixelNavigationBar._shell(
        details.destinations,
        destinations: destinations,
        style: own,
      ),
      RawNavigationMode.rail ||
      RawNavigationMode.top => PixelNavigationRail._shell(
        details.destinations,
        destinations: destinations,
        action: action,
        style: own,
      ),
      RawNavigationMode.sidebar => PixelNavigationRail._shell(
        details.destinations,
        destinations: destinations,
        extended: true,
        header: header,
        action: wideAction ?? action,
        footer: footer,
        style: own,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final look = PixelStyleOf([style, theme.scaffoldStyle], const {});
    final page = look.backgroundColor ?? theme.colors.background;
    final places = [
      for (final d in destinations)
        RawNavigationDestination(label: d.label, icon: d.icon),
    ];
    final pages = branches;
    final Widget shell = pages != null
        ? RawAdaptiveShell.branches(
            resizeToAvoidBottomInset: true,
            navigationMotion: theme.motion.travel(4),
            modeForWidth: modeForWidth,
            showNavigation: showNavigation,
            hideBarOnPush: hideBarOnPush,
            backBehavior: backBehavior,
            navigatorKeys: navigatorKeys,
            destinations: places,
            selectedIndex: selectedIndex,
            onDestinationSelected: onDestinationSelected,
            destinationBuilder: _destination,
            navigationBuilder: _navigation,
            mouseCursor: pixelPressCursor([
              style,
              theme.scaffoldStyle,
              theme.navigationStyle,
            ]),
            branches: pages,
          )
        : RawAdaptiveShell(
            resizeToAvoidBottomInset: true,
            navigationMotion: theme.motion.travel(4),
            modeForWidth: modeForWidth,
            showNavigation: showNavigation,
            destinations: places,
            selectedIndex: selectedIndex,
            onDestinationSelected: onDestinationSelected,
            destinationBuilder: _destination,
            navigationBuilder: _navigation,
            mouseCursor: pixelPressCursor([
              style,
              theme.scaffoldStyle,
              theme.navigationStyle,
            ]),
            // The body keeps its children's nodes apart.
            body: Semantics(
              container: true,
              explicitChildNodes: true,
              child: body,
            ),
          );
    return ColoredBox(color: page, child: shell);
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

/// A page in a [PixelBreadcrumb].
///
/// {@category Navigation}
@immutable
class PixelCrumb {
  /// A page with [label].
  const PixelCrumb({required this.label, this.onPressed});

  /// Its label.
  final String label;

  /// Called when pressed; null for a page without a link. The last page, which
  /// is the current one, is never a link.
  final VoidCallback? onPressed;
}

/// The path from the first page to the current one, with a link to each page.
///
/// {@category Navigation}
class PixelBreadcrumb extends StatelessWidget {
  /// A breadcrumb with [crumbs].
  const PixelBreadcrumb({super.key, required this.crumbs, this.style});

  /// The pages, from the top one to the current one.
  final List<PixelCrumb> crumbs;

  /// Its style, over [PixelThemeData.breadcrumbStyle].
  ///
  /// Uses only `foregroundColor`, `iconColor` and `textStyle`. The links keep
  /// their own colour.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final look = PixelStyleOf([style, theme.breadcrumbStyle], const {});
    final words = look.text(theme.textTheme.body);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: RawTapTargetScope(
        // An arrow stands as far from a short step as from a long one.
        targets: RawTapTargets.of(context).inLine,
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          // A letter keeps an empty pixel after it, whichever way the steps go.
          spacing: grid.art(rtl ? 3 : 2),
          runSpacing: grid.art(2),
          children: [
            for (final (i, crumb) in crumbs.indexed)
              // The chevron stays with the step it leads to.
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (i > 0) ...[
                    IgnorePointer(
                      child: ExcludeSemantics(
                        child: Padding(
                          // One pixel lower: in the middle of the capitals.
                          padding: EdgeInsets.only(top: grid.art(2)),
                          child: PixelIcon(
                            PixelIcons.chevronEnd,
                            color: look.iconColor ?? c.textMuted,
                          ),
                        ),
                      ),
                    ),
                    PixelGapX(rtl ? 2 : 3),
                  ],
                  Flexible(
                    child: i < crumbs.length - 1 && crumb.onPressed != null
                        ? PixelLink(
                            Text(
                              crumb.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onPressed: crumb.onPressed,
                            style: PixelStyle(
                              textStyle: WidgetStatePropertyAll(words),
                            ),
                          )
                        : Semantics(
                            selected: i == crumbs.length - 1,
                            child: Padding(
                              // Level with the links, which keep a line under
                              // them.
                              padding: EdgeInsets.only(bottom: grid.unit),
                              child: PixelText(
                                crumb.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: words.copyWith(
                                  color: look.words(
                                    i == crumbs.length - 1
                                        ? c.text
                                        : c.textMuted,
                                  ),
                                ),
                              ),
                            ),
                          ),
                  ),
                ],
              ),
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

// A pagination's key: a raised key, the current page's latched in the fill
// colour.
class _PageKey extends StatelessWidget {
  const _PageKey({
    required this.states,
    required this.layers,
    required this.child,
    required this.line,
    this.current = false,
  });

  // The art pixels of a line of the keys' figures: a chevron's key stands
  // as tall as a figure's.
  final int line;
  final Set<WidgetState> states;
  final List<PixelStyle?> layers;
  final bool current;
  final Widget Function(Color ink) child;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final look = PixelStyleOf(layers, {
      ...states,
      if (current) WidgetState.selected,
    });
    final band = look.band(look.relief(theme.relief).band);
    final off = states.contains(WidgetState.disabled) && !current;
    final ramp = look.ramp(current ? c.fill : c.key);
    final state = off
        ? PixelKeyState.disabled
        : current
        ? PixelKeyState.latched
        : states.contains(WidgetState.pressed)
        ? PixelKeyState.pressed
        : states.contains(WidgetState.hovered)
        ? PixelKeyState.hover
        : PixelKeyState.rest;
    final sink = off ? band : pixelSink(state, band);
    final ink = off ? c.textFaint : look.words(ramp.onFace);
    return RawTapTargetPadding(
      child: PixelFocusMark(
        shown: states.contains(WidgetState.focused),
        child: PixelPaint(
          minSize: (13, math.max(8, line) + 4 + band),
          painter: (canvas) => canvas.keyShape(
            PixelShape.box(
              canvas.width,
              canvas.height - band,
              PixelCorners.small,
            ),
            ramp,
            colors: c,
            effects: look.relief(theme.relief),
            state: state,
            front: band,
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              grid.art(3),
              grid.art(2 + sink),
              grid.art(3),
              grid.art(2 + band - sink),
            ),
            child: Center(widthFactor: 1, heightFactor: 1, child: child(ink)),
          ),
        ),
      ),
    );
  }
}

/// Buttons for the pages of a long list, and for the previous and the next one.
///
/// Without space for all pages it leaves some out.
///
/// {@category Navigation}
class PixelPagination extends StatelessWidget {
  /// Buttons for [pageCount] pages, of which [page] is the current one.
  const PixelPagination({
    super.key,
    required this.page,
    required this.pageCount,
    required this.onPageChanged,
    this.semanticLabel,
    this.style,
  }) : assert(pageCount >= 0, 'pageCount is not negative'),
       assert(
         pageCount == 0 || (page >= 0 && page < pageCount),
         'page is one of the pages',
       );

  /// The current page, from 0.
  final int page;

  /// The number of pages.
  final int pageCount;

  /// Called with the page to go to; null disables it.
  final ValueChanged<int>? onPageChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [PixelThemeData.paginationStyle]. The current page has
  /// [WidgetState.selected] there.
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `sideColor`, `textStyle`,
  /// `depth`, `mouseCursor` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final l = RawWidgetsLocalizations.of(context);
    final layers = [style, theme.paginationStyle];
    final words = PixelStyleOf(layers, const {}).text(theme.textTheme.label);
    final em = words.fontSize ?? 0;
    return LayoutBuilder(
      builder: (context, box) => RawPagination(
        page: page,
        count: pageCount,
        onChanged: onPageChanged,
        semanticLabel: semanticLabel,
        mouseCursor: pixelPressCursor(layers),
        // Nine keys of two figures: where they don't fit, the current page
        // stands alone between the ends.
        window: RawPageWindow(
          siblings:
              box.maxWidth >=
                  9 *
                      (math.max(grid.art(13), 1.3 * em + grid.art(6)) +
                          grid.art(2))
              ? 1
              : 0,
        ),
        itemBuilder: (context, d) => d.item.isGap
            ? PixelPaint(
                size: (9, 12),
                painter: (canvas) {
                  for (final x in const [1, 4, 7]) {
                    canvas.rect(x, 8, 1, 1, c.textMuted);
                  }
                },
              )
            : _PageKey(
                states: d.states,
                layers: layers,
                line: pixelLineArt(context, words),
                current: d.current,
                child: (ink) => PixelText(
                  l.formatDecimal(d.item.page! + 1),
                  maxLines: 1,
                  style: words.copyWith(color: ink),
                ),
              ),
        stepBuilder: (context, d) => _PageKey(
          states: d.states,
          layers: layers,
          line: pixelLineArt(context, words),
          child: (ink) => PixelIcon(
            d.step == RawPageStep.previous
                ? PixelIcons.chevronStart
                : PixelIcons.chevronEnd,
            color: ink,
          ),
        ),
        layoutBuilder: (context, parts) => Wrap(
          spacing: grid.art(2),
          runSpacing: grid.art(2),
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [?parts.previous, ...parts.items, ?parts.next],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('page', page))
      ..add(IntProperty('pageCount', pageCount));
  }
}

// [style] at the largest whole size of its pixel face at which every one of
// [words] fits [width] on one line: a row of names steps down together.
TextStyle _fitAll(
  BuildContext context,
  List<String> words,
  TextStyle style,
  double width,
) {
  final face = PixelFace.ofFamily(style.fontFamily);
  final size = style.fontSize;
  if (face == null || size == null || words.isEmpty) return style;
  final step = face.em * PixelGrid.of(context).unit;
  final whole = (size / step).round();
  var widest = 0.0;
  for (final word in words) {
    final painter = TextPainter(
      text: TextSpan(text: word, style: style),
      textDirection: Directionality.of(context),
      maxLines: 1,
    )..layout();
    widest = math.max(widest, painter.width);
    painter.dispose();
  }
  var k = whole;
  while (k > 1 && widest * k / whole > width + 1e-6) {
    k--;
  }
  return k == whole ? style : style.copyWith(fontSize: step * k);
}

/// The steps of a longer task, with a number each; those that are done have a
/// check mark.
///
/// Without space for a row, they are below each other.
///
/// {@category Navigation}
class PixelStepProgress extends StatelessWidget {
  /// Progress through [steps], at [currentStep] (from 0).
  const PixelStepProgress({
    super.key,
    required this.steps,
    required this.currentStep,
    this.style,
  }) : assert(currentStep >= 0, 'a step from 0');

  /// The names of the steps, in order.
  final List<String> steps;

  /// The index of the current step; the number of steps when all are done.
  final int currentStep;

  /// Its style, over [PixelThemeData.stepProgressStyle].
  ///
  /// Uses only `backgroundColor`, `sideColor` and `slots` for the steps that
  /// are done, and `foregroundColor` and `textStyle` for the names.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final l = RawWidgetsLocalizations.of(context);
    final look = PixelStyleOf([style, theme.stepProgressStyle], const {});
    final done = look.ramp(c.fill);
    final names = look.text(theme.textTheme.caption);
    // The box holds its figure at every text size; odd, so its line runs
    // through its middle.
    final side = math.max(11, grid.ceil(1.5 * (names.fontSize ?? 0))) | 1;

    // Step [i]'s box at [at] across [canvas]: ticked in the done colour,
    // raised for the step in hand, sunk for one to come.
    void paintBox(PixelCanvas canvas, int i, int at) {
      final box = PixelShape.box(side, side, PixelCorners.small);
      if (i < currentStep) {
        canvas
          ..shape(box, done.face, dx: at)
          ..runs(box.outline(), done.edge, dx: at);
      } else if (i == currentStep) {
        canvas
          ..shape(box, c.surface.light, dx: at)
          ..runs(box.outline(), c.edge, dx: at)
          ..runs(box.erode().outline(), done.face, dx: at);
      } else {
        canvas
          ..shape(box, c.well.face, dx: at)
          ..runs(box.outline(), c.textMuted, dx: at);
      }
    }

    // Step [i]'s figure in its box: a tick once done, else its number.
    Widget figure(int i) => SizedBox(
      height: grid.art(side),
      child: Center(
        child: i < currentStep
            ? PixelIcon(PixelIcons.check, color: done.onFace)
            : PixelText(
                l.formatDecimal(i + 1),
                maxLines: 1,
                style: names.copyWith(
                  color: i == currentStep ? c.text : c.textMuted,
                ),
              ),
      ),
    );

    Widget step(int i, Widget child) => Semantics(
      label: [
        steps[i],
        l.positionLabel(i + 1, steps.length),
      ].join(l.listSeparator),
      selected: i == currentStep,
      excludeSemantics: true,
      child: child,
    );

    Color ink(int i) => look.words(i == currentStep ? c.text : c.textMuted);

    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: LayoutBuilder(
        builder: (context, box) {
          final room = grid.floor(box.maxWidth);
          // The names step down a size together before one breaks a word.
          final shown = steps.isEmpty
              ? names
              : _fitAll(
                  context,
                  steps,
                  names,
                  grid.art(room ~/ steps.length - 2),
                );
          // Each step an even share of the row, or, where a name is wider
          // than that, its name's width and the room left shared: a name
          // never breaks inside a word.
          final shares = _placeShares(
            context,
            steps,
            shown,
            shown.fontSize,
            room,
            steps.length,
            padding: 2,
          );
          if (shares == null) {
            // Too narrow for the names on a line even so (large text on a
            // phone): the steps stand in a column, each name beside its box
            // and a line from each box to the next.
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, name) in steps.indexed) ...[
                  if (i > 0)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: PixelPaint(
                        minSize: (side, 4),
                        painter: (canvas) {
                          final mid = side ~/ 2;
                          if (i <= currentStep) {
                            canvas.startRect(
                              mid,
                              0,
                              1,
                              canvas.height,
                              done.face,
                            );
                          } else {
                            for (var y = 0; y < canvas.height; y += 2) {
                              canvas.startRect(mid, y, 1, 1, c.textMuted);
                            }
                          }
                        },
                        child: SizedBox(
                          width: grid.art(side),
                          height: grid.art(4),
                        ),
                      ),
                    ),
                  step(
                    i,
                    Row(
                      children: [
                        PixelPaint(
                          minSize: (side, side),
                          painter: (canvas) => paintBox(
                            canvas,
                            i,
                            canvas.rtl ? canvas.width - side : 0,
                          ),
                          child: SizedBox(
                            width: grid.art(side),
                            child: figure(i),
                          ),
                        ),
                        const PixelGapX(3),
                        Expanded(
                          child: PixelText(
                            name,
                            style: names.copyWith(color: ink(i)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            );
          }
          return PixelFlexRow(
            crossAxisAlignment: CrossAxisAlignment.start,
            flexes: shares,
            children: [
              for (final (i, name) in steps.indexed)
                step(
                  i,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      PixelPaint(
                        minSize: (side, side),
                        painter: (canvas) {
                          final x = (canvas.width - side) ~/ 2;
                          final mid = side ~/ 2;
                          void rule(int from, int to, bool solid) {
                            if (to <= from) return;
                            if (solid) {
                              canvas.startRect(
                                from,
                                mid,
                                to - from,
                                1,
                                done.face,
                              );
                            } else {
                              canvas.dots(from, mid, to - from, c.textMuted);
                            }
                          }

                          if (i > 0) rule(0, x - 2, i <= currentStep);
                          if (i < steps.length - 1) {
                            rule(x + side + 2, canvas.width, i < currentStep);
                          }
                          paintBox(
                            canvas,
                            i,
                            canvas.rtl ? canvas.width - x - side : x,
                          );
                        },
                        child: figure(i),
                      ),
                      const PixelGapY(2),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: grid.art(1)),
                        child: PixelText(
                          name,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          style: shown.copyWith(color: ink(i)),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('steps', steps.length))
      ..add(IntProperty('currentStep', currentStep));
  }
}

/// A dot for each page, the current one filled. With [onPageChanged] each goes
/// to its page.
///
/// {@category Navigation}
class PixelPageDots extends StatelessWidget {
  /// Dots for [pageCount] pages.
  const PixelPageDots({
    super.key,
    required this.pageCount,
    required this.page,
    this.onPageChanged,
    this.style,
  }) : assert(page >= 0 && page < pageCount, 'page is one of them');

  /// The number of pages.
  final int pageCount;

  /// The index of the current page. The first is 0.
  final int page;

  /// Called with the page of the pressed dot; when null, the dots only show the
  /// page.
  final ValueChanged<int>? onPageChanged;

  /// Its style, over [PixelThemeData.pageDotsStyle].
  ///
  /// Uses only `backgroundColor` and `slots` for the current dot, `sideColor`
  /// for all, and `mouseCursor`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final l = RawWidgetsLocalizations.of(context);
    final layers = [style, theme.pageDotsStyle];
    Widget dot(int i, Set<WidgetState> states) {
      final look = PixelStyleOf(layers, {
        ...states,
        if (i == page) WidgetState.selected,
      });
      final on = look.ramp(c.fill);
      final pressed = states.contains(WidgetState.pressed);
      final hovered = states.contains(WidgetState.hovered);
      return PixelFocusMark(
        shown: states.contains(WidgetState.focused),
        child: PixelPaint(
          size: (9, 9),
          painter: (canvas) {
            if (i == page) {
              canvas
                ..rect(2, 2, 5, 5, on.edge)
                ..rect(3, 3, 3, 3, pressed ? on.shade : on.face);
            } else {
              if (pressed || hovered) {
                canvas.rect(2, 2, 5, 5, pressed ? c.well.band : c.well.light);
              }
              canvas.rect(3, 3, 3, 3, look.outline(c.textMuted));
            }
          },
        ),
      );
    }

    final change = onPageChanged;
    return Semantics(
      container: true,
      label: l.positionLabel(page + 1, pageCount),
      explicitChildNodes: change != null,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < pageCount; i++)
            change == null
                ? ExcludeSemantics(child: dot(i, const {}))
                : RawButton(
                    // The shown page's dot stays a key among the others: a
                    // press on it changes nothing.
                    onPressed: i == page ? () {} : () => change(i),
                    semanticLabel: l.positionLabel(i + 1, pageCount),
                    semanticSelected: i == page,
                    excludeSemantics: true,
                    mouseCursor: pixelPressCursor(layers),
                    builder: (context, states, _) =>
                        RawTapTargetPadding(child: dot(i, states)),
                  ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('pageCount', pageCount))
      ..add(IntProperty('page', page));
  }
}

/// A command in a [PixelMenuBarMenu].
///
/// {@category Navigation}
@immutable
class PixelMenuBarItem {
  /// A command with [label].
  const PixelMenuBarItem({
    required this.label,
    required this.onPressed,
    this.leading,
    this.shortcut,
    this.checked,
    this.isDestructiveAction = false,
  }) : _divider = false;

  /// A line between groups of commands.
  const PixelMenuBarItem.divider()
    : label = '',
      onPressed = null,
      leading = null,
      shortcut = null,
      checked = null,
      isDestructiveAction = false,
      _divider = true;

  final bool _divider;

  /// The label.
  final String label;

  /// Called when it is chosen; null disables it.
  final VoidCallback? onPressed;

  /// An icon before the label.
  final Widget? leading;

  /// The shortcut, shown at the end. It is only a text: the app has to listen
  /// for the keys itself.
  final String? shortcut;

  /// Whether it has a check mark; null for a command that isn't switched on and
  /// off.
  final bool? checked;

  /// Whether the action is destructive, such as deleting. It is then red.
  final bool isDestructiveAction;
}

/// A menu of a [PixelMenuBar], with its title and its commands.
///
/// {@category Navigation}
@immutable
class PixelMenuBarMenu {
  /// A menu with the title [label].
  const PixelMenuBarMenu({required this.label, required this.items});

  /// The title in the bar.
  final String label;

  /// The commands.
  final List<PixelMenuBarItem> items;
}

/// A row of menus for a desktop window. While one is open, moving the pointer
/// along the bar or pressing left and right opens the others.
///
/// {@category Navigation}
class PixelMenuBar extends StatelessWidget {
  /// A menu bar with [menus].
  const PixelMenuBar({
    super.key,
    required this.menus,
    this.semanticLabel,
    this.style,
  });

  /// The menus.
  final List<PixelMenuBarMenu> menus;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [PixelThemeData.menuBarStyle]. The title of the open menu
  /// has [WidgetState.selected] there.
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `sideColor`, `textStyle`,
  /// `mouseCursor` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final layers = [style, theme.menuBarStyle];
    final rest = PixelStyleOf(layers, const {});
    return RawMenuBar(
      semanticLabel: semanticLabel,
      mouseCursor: pixelPressCursor(layers),
      menus: [
        for (final menu in menus)
          RawMenuEntry(
            label: menu.label,
            children: [
              for (final item in menu.items)
                if (item._divider)
                  const RawMenuEntry.divider()
                else
                  RawMenuEntry(
                    label: item.label,
                    onPressed: item.onPressed,
                    shortcut: item.shortcut,
                    checked: item.checked,
                    leading: item.leading,
                    isDestructiveAction: item.isDestructiveAction,
                  ),
            ],
          ),
      ],
      barBuilder: (context, items) => PixelPaint(
        painter: (canvas) => canvas
          ..rect(0, 0, canvas.width, canvas.height, c.surface.face)
          ..rect(0, canvas.height - 1, canvas.width, 1, rest.outline(c.edge)),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            grid.art(2),
            grid.art(1),
            grid.art(2),
            grid.art(2),
          ),
          child: Wrap(children: items),
        ),
      ),
      dividerBuilder: pixelMenuDivider,
      itemBuilder: (context, entry, level, states) {
        if (level == RawMenuLevel.menu) {
          return pixelMenuEntryRow(
            context,
            entry,
            states,
            // A glyph on one row gives every row its room.
            reserveLeading: menus.any(
              (menu) => menu.items.any((item) => item.leading != null),
            ),
          );
        }
        final look = PixelStyleOf(layers, states);
        final open =
            states.contains(WidgetState.selected) ||
            states.contains(WidgetState.pressed);
        final plate = look.ramp(c.fill);
        final off = states.contains(WidgetState.disabled);
        return RawTapTargetPadding(
          child: PixelFocusMark(
            shown: states.contains(WidgetState.focused) && !open,
            child: PixelPaint(
              minSize: (0, 13),
              painter: (canvas) {
                if (open) {
                  canvas.rect(0, 0, canvas.width, canvas.height, plate.face);
                } else if (states.contains(WidgetState.hovered) && !off) {
                  canvas.dither(
                    0,
                    0,
                    canvas.width,
                    canvas.height,
                    c.well.band,
                    8,
                  );
                }
              },
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: grid.art(5),
                  vertical: grid.art(2),
                ),
                child: pixelLabel(
                  Text(entry.label),
                  style: look.text(theme.textTheme.label),
                  color: off
                      ? c.textFaint
                      : open
                      ? plate.onFace
                      : look.words(c.text),
                  maxLines: 1,
                ),
              ),
            ),
          ),
        );
      },
      surfaceBuilder: (context, info, items) => ConstrainedBox(
        constraints: BoxConstraints(minWidth: grid.art(64)),
        child: PixelMenuWindow(
          animation: info.animation,
          child: IntrinsicWidth(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: items,
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('menus', menus.length));
  }
}

/// A command of a [PixelCommandPalette].
///
/// {@category Navigation}
@immutable
class PixelCommand {
  /// A command with [label].
  const PixelCommand({
    required this.label,
    required this.onPressed,
    this.group,
    this.icon,
    this.shortcut,
    this.keywords = const [],
  });

  /// The label.
  final String label;

  /// Called when the command is chosen; null disables it.
  final VoidCallback? onPressed;

  /// The heading above it, shared by the commands of a group.
  final String? group;

  /// An icon before the label.
  final Widget? icon;

  /// The keyboard shortcut to show at the end. It doesn't create the shortcut.
  final String? shortcut;

  /// Other words that find it.
  final List<String> keywords;
}

/// A search field over a list of commands, the best matches first. The arrow
/// keys move through them and Enter runs one.
///
/// Open one over the page with [showPixelCommandPalette].
///
/// {@category Navigation}
class PixelCommandPalette extends StatelessWidget {
  /// A palette of [commands].
  const PixelCommandPalette({
    super.key,
    required this.commands,
    this.onSelected,
    this.hintText,
    this.emptyText,
    this.autofocus = false,
    this.style,
  });

  /// The commands.
  final List<PixelCommand> commands;

  /// Called with the command the user chose, in place of its own
  /// [PixelCommand.onPressed].
  final ValueChanged<PixelCommand>? onSelected;

  /// Shown while the field is empty; "Search" in the app's language when null.
  final String? hintText;

  /// The text when nothing matches; "No results" in the app's language when
  /// null.
  final String? emptyText;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [PixelThemeData.commandPaletteStyle].
  ///
  /// Uses only `backgroundColor`, `sideColor`, `mouseCursor` and `slots`.
  final PixelStyle? style;

  RawCommandPalette _body(BuildContext context, ValueChanged<RawCommand>? run) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final l = RawWidgetsLocalizations.of(context);
    final said = hintText ?? l.searchFieldLabel;
    final layers = [style, theme.commandPaletteStyle];
    return RawCommandPalette(
      mouseCursor: pixelPressCursor(layers),
      commands: [
        for (final command in commands)
          RawCommand(
            label: command.label,
            onPressed: command.onPressed,
            group: command.group,
            keywords: command.keywords,
            shortcut: command.shortcut,
            enabled: command.onPressed != null,
            leading: command.icon,
            data: command,
          ),
      ],
      autofocus: autofocus,
      onSelected: run,
      fieldBuilder: (context, field) => PixelTextField(
        controller: field.controller,
        focusNode: field.focusNode,
        hintText: said,
        semanticLabel: said,
        leading: const PixelIcon(PixelIcons.search),
        onEditingComplete: field.submit,
      ),
      itemBuilder: (context, command, states) => PixelMenuRow(
        label: Text(command.label),
        // A long name wraps under itself, never cut by its shortcut.
        maxLines: null,
        leading: command.leading,
        trailing: command.shortcut == null
            ? null
            : pixelLabel(
                Text(command.shortcut!),
                style: theme.textTheme.caption,
                color: c.textMuted,
              ),
        states: {...states, if (!command.enabled) WidgetState.disabled},
      ),
      groupBuilder: (context, group) => Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          grid.art(6),
          grid.art(4),
          grid.art(5),
          grid.art(1),
        ),
        child: Semantics(
          header: true,
          child: PixelText(
            group,
            maxLines: 1,
            style: theme.textTheme.caption.copyWith(color: c.textMuted),
          ),
        ),
      ),
      emptyBuilder: (context) => Padding(
        padding: EdgeInsets.all(grid.art(6)),
        child: PixelText(
          emptyText ?? l.noResultsLabel,
          style: theme.textTheme.body.copyWith(color: c.textMuted),
        ),
      ),
      layoutBuilder: (context, field, results) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          field,
          const PixelGapY(3),
          Flexible(child: results),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => _paletteWindow(
    context,
    style,
    _body(
      context,
      onSelected == null ? null : (c) => onSelected!(c.data! as PixelCommand),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('commands', commands.length))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

Widget _paletteWindow(BuildContext context, PixelStyle? style, Widget child) {
  final theme = PixelTheme.of(context);
  final c = theme.colors;
  final grid = PixelGrid.of(context);
  final look = PixelStyleOf([style, theme.commandPaletteStyle], const {});
  return ConstrainedBox(
    constraints: BoxConstraints(maxWidth: grid.art(220)),
    child: PixelPaint(
      painter: (canvas) => canvas.window(
        colors: c,
        effects: look.relief(theme.relief),
        ramp: look.ramp(c.surface),
        edge: look.sideColor,
        corner: PixelCorners.medium,
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          grid.art(5),
          grid.art(5),
          grid.art(5),
          grid.art(5 + (look.relief(theme.relief).drop)),
        ),
        child: child,
      ),
    ),
  );
}

/// Opens a [PixelCommandPalette] with [commands] over the page.
///
/// Choosing a command closes it and runs the command. Escape or a press outside
/// only closes it.
///
/// {@category Navigation}
Future<void> showPixelCommandPalette(
  BuildContext context, {
  required List<PixelCommand> commands,
  String? hintText,
  String? emptyText,
  PixelStyle? style,
}) async {
  final theme = PixelTheme.of(context);
  final l = RawWidgetsLocalizations.of(context);
  final dressed = pixelRouteTheme(context);
  final chosen = await Navigator.of(context, rootNavigator: true)
      .push<RawCommand>(
        PixelModalRoute<RawCommand>(
          motion: theme.motion.travel(4),
          semanticLabel: l.commandPaletteLabel,
          barrierBuilder: (context, animation) => dressed(
            Builder(
              builder: (context) => PixelScrim(
                animation: animation,
                theme: PixelTheme.of(context),
              ),
            ),
          ),
          builder: (context, details) => dressed(
            RawAboveKeyboard(
              child: SafeArea(
                child: RawSteadyAlign(
                  alignment: const Alignment(0, -0.6),
                  child: Padding(
                    padding: EdgeInsets.all(PixelGrid.of(context).art(8)),
                    child: PixelUnroll(
                      animation: details.animation,
                      child: Builder(
                        builder: (context) => _paletteWindow(
                          context,
                          style,
                          PixelCommandPalette(
                            commands: commands,
                            hintText: hintText,
                            emptyText: emptyText,
                            autofocus: true,
                            style: style,
                          )._body(context, (c) => Navigator.of(context).pop(c)),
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
  chosen?.onPressed?.call();
}
