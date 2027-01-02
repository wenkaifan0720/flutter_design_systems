// Only for this package, so its small members go without a comment.
// ignore_for_file: public_member_api_docs

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/row.dart';
import '../theme/colors.dart';
import '../theme/fonts.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'badge.dart';
import 'bevel_button.dart';
import 'common.dart';
import 'list.dart';

/// A main page of an app, for its [MacOs9NavigationBar], its
/// [MacOs9NavigationRail] or its [MacOs9NavigationDrawer].
///
/// {@category Navigation}
@immutable
class MacOs9Destination {
  /// A destination with [label].
  const MacOs9Destination({
    required this.icon,
    required this.label,
    this.badge,
    this.semanticLabel,
  });

  /// The icon, 16 pixels wide and high.
  final Widget icon;

  /// The label.
  final String label;

  /// A short text such as the number of new messages.
  final String? badge;

  /// What a screen reader says; null for the [label] and the [badge].
  final String? semanticLabel;
}

/// What a screen reader says for [place].
String macOs9PlaceLabel(MacOs9Destination place) =>
    place.semanticLabel ?? [place.label, ?place.badge].join(', ');

/// The buttons of [destinations] in a [RawNavigationGroup].
List<Widget> macOs9Places(
  List<MacOs9Destination> destinations, {
  required int selectedIndex,
  required ValueChanged<int>? onSelected,
  required List<MacOs9Style?> layers,
  required Widget Function(MacOs9Destination place, Set<WidgetState> states)
  builder,
}) => [
  for (final (index, place) in destinations.indexed)
    RawNavigationItem(
      index: index,
      child: RawButton(
        onPressed: onSelected == null ? null : () => onSelected(index),
        selected: index == selectedIndex,
        semanticLabel: macOs9PlaceLabel(place),
        excludeSemantics: true,
        mouseCursor: macOs9Cursor(layers),
        builder: (context, states, _) => builder(place, states),
      ),
    ),
];

// The style of the labels in a bar.
class _BarWords extends InheritedWidget {
  const _BarWords({required this.words, required super.child});

  final TextStyle words;

  static TextStyle of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_BarWords>()!.words;

  @override
  bool updateShouldNotify(_BarWords old) => old.words != words;
}

/// The bar at the bottom of a page, from which the tabs in [places] hang.
class MacOs9BarFrame extends StatelessWidget {
  const MacOs9BarFrame({
    super.key,
    required this.destinations,
    required this.layers,
    required this.group,
    required this.places,
  });

  final List<MacOs9Destination> destinations;
  final List<MacOs9Style?> layers;
  final Widget Function(Widget places) group;
  final List<Widget> places;

  // The widest a tab gets, on a tablet.
  static const int _widest = 120;

  @override
  Widget build(BuildContext context) {
    final c = MacOs9Theme.of(context).colors;
    final grid = MacOs9Grid.of(context);
    final inset = grid.ceil(MediaQuery.viewPaddingOf(context).bottom);
    final bar = MacOs9Paint(
      painter: (canvas) => canvas
        ..rect(0, 0, canvas.width, canvas.height, c.desktop)
        ..rect(0, 0, canvas.width, 1, c.shades[9])
        ..rect(0, 1, canvas.width, 1, c.shades[0]),
      child: SafeArea(
        top: false,
        bottom: false,
        child: macOs9Padding(
          context,
          LayoutBuilder(
            builder: (context, room) {
              final width = math.min(
                _widest,
                grid.round(room.maxWidth) ~/ math.max(1, places.length),
              );
              return SizedBox(
                width: room.maxWidth,
                child: MacOs9Align(
                  alignment: Alignment.topCenter,
                  child: _BarWords(
                    words: _wordsFor(context, layers, width),
                    child: group(
                      IntrinsicHeight(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final place in places)
                              SizedBox(width: grid.size(width), child: place),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          bottom: math.max(6, inset),
        ),
      ),
    );
    return RawToasterKeepClear(child: bar);
  }

  // The labels all have the same size, in which the longest one has room.
  TextStyle _wordsFor(
    BuildContext context,
    List<MacOs9Style?> layers,
    int width,
  ) {
    final look = MacOs9StyleOf(layers, const {});
    final grid = MacOs9Grid.of(context), ratio = grid.devicePixelRatio;
    final small = macOs9LettersAt(context, macOs9SmallFontFamily, 10);
    final styles = [
      look.text(macOs9SmallTitle(context)),
      look.text(MacOs9Theme.of(context).textTheme.caption),
      look.text(macOs9LettersAt(context, macOs9SmallFontFamily, 12)),
      look.text(small),
      // With large pixels, letters in smaller ones, before a name is cut.
      for (var pixel = grid.devicePixels - 1; pixel >= ratio; pixel--)
        look.text(small.copyWith(fontSize: 10 * pixel / ratio)),
    ];
    return styles.firstWhere(
      (words) => destinations.every(
        (place) => macOs9WidthOf(context, place.label, words) <= width - 14,
      ),
      orElse: () => styles.last,
    );
  }
}

/// A tab of the bar: its icon over its name.
class MacOs9BarPlace extends StatelessWidget {
  const MacOs9BarPlace({
    super.key,
    required this.destination,
    required this.states,
    required this.layers,
  });

  final MacOs9Destination destination;

  final Set<WidgetState> states;
  final List<MacOs9Style?> layers;

  @override
  Widget build(BuildContext context) {
    final c = MacOs9Theme.of(context).colors;
    final words = _BarWords.of(context);
    final grid = MacOs9Grid.of(context);
    final look = MacOs9StyleOf(layers, states);
    final selected = states.contains(WidgetState.selected);
    final disabled = states.contains(WidgetState.disabled);
    final times = macOs9TimesOf(context, macOs9SmallTitle(context));
    return MacOs9Paint(
      painter: (canvas) {
        // The tab of the page is longer than the others.
        final h = canvas.height - (selected ? 1 : 5);
        _paintTab(canvas, c, h, states, look.backgroundColor);
        if (states.contains(WidgetState.focused)) {
          macOs9FocusLines(canvas, 15, 5, canvas.width - 30, h - 13, c.focus);
        }
      },
      child: macOs9Padding(
        context,
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MacOs9Align(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  macOs9Icon(
                    context,
                    destination.icon,
                    times: times,
                    disabled: disabled,
                  ),
                  if (destination.badge case final badge?)
                    PositionedDirectional(
                      start: grid.size(16 * times - 4),
                      top: grid.size(-4),
                      child: MacOs9Badge(badge),
                    ),
                ],
              ),
            ),
            macOs9Padding(
              context,
              macOs9Label(
                Text(destination.label),
                style: words,
                color: disabled
                    ? c.disabledText
                    : look.foregroundColor ?? c.text,
                alignment: Alignment.center,
              ),
              top: 2,
            ),
          ],
        ),
        start: 5,
        top: 7,
        end: 5,
        bottom: 11,
      ),
    );
  }
}

// How far the sides of a tab come in, in its lowest rows.
const List<int> _slope = [
  0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 2, 3, 3, 3, 3, 3, 3, 4, 4, 4, 4, //
  4, 4, 4, 5, 5, 5, 5, 5, 5, 6, 6, 6, 6, 6, 7, 7, 7, 8, 8, 9, 10, 12,
];

void _paintTab(
  MacOs9Canvas canvas,
  MacOs9Colors c,
  int h,
  Set<WidgetState> states,
  Color? ground,
) {
  final s = c.shades;
  final w = canvas.width;
  final selected = states.contains(WidgetState.selected);
  final pressed = states.contains(WidgetState.pressed) && !selected;
  final face =
      ground ??
      s[selected
          ? 13
          : pressed
          ? 9
          : 11];
  final light =
      s[selected
          ? 15
          : pressed
          ? 8
          : 12];
  final shade = s[selected ? 9 : 8];
  // The one of the page has no line above it.
  for (var y = selected ? 0 : 1; y < h; y++) {
    final row = y - (h - _slope.length);
    final x = row < 0 ? 0 : _slope[row];
    final wide = w - 2 * x;
    canvas.rect(x, y, wide, 1, s[0]);
    if (y == h - 1 || y == 1 && !selected) continue;
    // The page throws a shadow on the others.
    final Color color = y == h - 2
        ? shade
        : selected || y > 3
        ? face
        : s[y == 2 ? 7 : 9];
    canvas
      ..rect(x + 1, y, wide - 2, 1, color)
      ..rect(x + 1, y, 1, 1, light)
      ..rect(x + wide - 2, y, 1, 1, shade);
  }
  canvas.rect(10, h, w - 18, 1, const Color(0x55000000));
}

/// A rail's [width], or more where a word of the destinations' names is longer, as
/// in large letters.
double macOs9RailWidth(
  BuildContext context,
  double width,
  List<MacOs9Destination> destinations,
) {
  final grid = MacOs9Grid.of(context);
  final style = macOs9SmallTitle(context);
  final words = [for (final place in destinations) ...place.label.split(' ')]
      .fold(
        0,
        (most, word) => math.max(most, macOs9WidthOf(context, word, style)),
      );
  return math.max(width, grid.size(words + 2 * 4 + 6 + 8));
}

/// The column of buttons at the side of a window.
class MacOs9RailFrame extends StatelessWidget {
  const MacOs9RailFrame({
    super.key,
    required this.width,
    required this.leading,
    required this.trailing,
    required this.group,
    required this.places,
  });

  final double width;
  final Widget? leading, trailing;
  final Widget Function(Widget places) group;
  final List<Widget> places;

  @override
  Widget build(BuildContext context) {
    final c = MacOs9Theme.of(context).colors;
    final grid = MacOs9Grid.of(context);
    return SizedBox(
      width: width,
      child: MacOs9Paint(
        painter: (canvas) => canvas
          ..rect(0, 0, canvas.width, canvas.height, c.face)
          ..rect(canvas.width - 2, 0, 1, canvas.height, c.shades[9])
          ..rect(canvas.width - 1, 0, 1, canvas.height, c.shades[15]),
        child: SafeArea(
          right: Directionality.of(context) == TextDirection.rtl,
          left: Directionality.of(context) == TextDirection.ltr,
          child: macOs9Padding(
            context,
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: grid.size(8),
              children: [
                ?leading,
                Expanded(
                  child: SingleChildScrollView(
                    primary: false,
                    child: group(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: grid.size(4),
                        children: places,
                      ),
                    ),
                  ),
                ),
                ?trailing,
              ],
            ),
            start: 6,
            top: 6,
            end: 8,
            bottom: 6,
          ),
        ),
      ),
    );
  }
}

/// A button of the rail: its icon over its name.
class MacOs9RailPlace extends StatelessWidget {
  const MacOs9RailPlace({
    super.key,
    required this.place,
    required this.states,
    required this.layers,
  });

  final MacOs9Destination place;
  final Set<WidgetState> states;
  final List<MacOs9Style?> layers;

  @override
  Widget build(BuildContext context) {
    final c = MacOs9Theme.of(context).colors;
    final grid = MacOs9Grid.of(context);
    final look = MacOs9StyleOf(layers, states);
    final selected = states.contains(WidgetState.selected);
    final pressed = states.contains(WidgetState.pressed);
    final disabled = states.contains(WidgetState.disabled);
    final ink =
        look.foregroundColor ??
        (disabled
            ? c.disabledText
            : pressed
            ? c.onPressed
            : c.text);
    final words = look.text(macOs9SmallTitle(context));
    final times = macOs9TimesOf(context, words);
    return MacOs9Paint(
      minSize: (0, 44),
      painter: (canvas) {
        macOs9BevelFace(
          canvas,
          c,
          disabled: disabled,
          pressed: pressed,
          selected: selected,
        );
        if (look.backgroundColor case final color?) {
          canvas.rect(3, 3, canvas.width - 6, canvas.height - 6, color);
        }
        if (states.contains(WidgetState.focused)) {
          macOs9FocusLines(canvas, 0, 0, canvas.width, canvas.height, c.focus);
        }
      },
      child: macOs9Padding(
        context,
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MacOs9Align(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  DefaultTextStyle.merge(
                    style: TextStyle(color: ink),
                    child: macOs9Icon(
                      context,
                      place.icon,
                      times: times,
                      disabled: disabled,
                    ),
                  ),
                  if (place.badge case final badge?)
                    PositionedDirectional(
                      start: grid.size(16 * times - 4),
                      top: grid.size(-4),
                      child: MacOs9Badge(badge),
                    ),
                ],
              ),
            ),
            SizedBox(height: grid.size(2)),
            macOs9Label(
              Text(place.label),
              style: words,
              color: ink,
              maxLines: 2,
              textAlign: TextAlign.center,
              alignment: Alignment.center,
            ),
          ],
        ),
        start: 4,
        top: 6,
        end: 4,
        bottom: 5,
      ),
    );
  }
}

/// The list of pages at the side of a window.
class MacOs9DrawerFrame extends StatelessWidget {
  const MacOs9DrawerFrame({
    super.key,
    required this.width,
    required this.layers,
    required this.header,
    required this.footer,
    required this.group,
    required this.rows,
  });

  final double width;
  final List<MacOs9Style?> layers;
  final Widget? header, footer;
  final Widget Function(Widget rows) group;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final look = MacOs9StyleOf(layers, const {});
    return SizedBox(
      width: width,
      child: ColoredBox(
        color: c.face,
        child: SafeArea(
          right: Directionality.of(context) == TextDirection.rtl,
          left: Directionality.of(context) == TextDirection.ltr,
          child: macOs9Padding(
            context,
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: grid.size(8),
              children: [
                if (header case final top?)
                  DefaultTextStyle.merge(
                    style: theme.textTheme.heading.copyWith(color: c.text),
                    child: top,
                  ),
                Expanded(
                  child: MacOs9Paint(
                    painter: (canvas) => macOs9ListFrame(
                      canvas,
                      c,
                      ground: look.backgroundColor ?? c.list,
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(grid.size(2)),
                      child: SingleChildScrollView(
                        primary: false,
                        child: group(
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: rows,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                ?footer,
              ],
            ),
            start: 8,
            top: 8,
            end: 8,
            bottom: 8,
          ),
        ),
      ),
    );
  }
}

/// A row of the drawer: its icon before its name.
class MacOs9DrawerPlace extends StatelessWidget {
  const MacOs9DrawerPlace({
    super.key,
    required this.place,
    required this.states,
    required this.layers,
  });

  final MacOs9Destination place;
  final Set<WidgetState> states;
  final List<MacOs9Style?> layers;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final look = MacOs9StyleOf(layers, states);
    final disabled = states.contains(WidgetState.disabled);
    final lit =
        states.contains(WidgetState.selected) ||
        states.contains(WidgetState.pressed);
    final ink = disabled ? c.disabledText : look.foregroundColor ?? c.text;
    final words = look.text(theme.textTheme.list);
    final times = macOs9TimesOf(context, words);
    return MacOs9Paint(
      minSize: (0, macOs9RowHeight(context, 20)),
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        if (lit) canvas.rect(0, 0, w, h, c.selection);
        if (states.contains(WidgetState.focused)) {
          canvas
            ..outline(0, 0, w, h, c.focus)
            ..outline(1, 1, w - 2, h - 2, c.focus);
        }
      },
      child: macOs9Padding(
        context,
        MacOs9Row(
          children: [
            DefaultTextStyle.merge(
              style: TextStyle(color: ink),
              child: macOs9Icon(
                context,
                place.icon,
                times: times,
                disabled: disabled,
              ),
            ),
            SizedBox(width: grid.size(7)),
            Expanded(
              child: macOs9Label(
                Text(place.label),
                style: words,
                color: ink,
                // Large letters get a second line.
                maxLines: times > 1 ? 3 : 1,
              ),
            ),
            if (place.badge case final badge?) MacOs9Badge(badge),
          ],
        ),
        start: 7,
        top: 2,
        end: 6,
        bottom: 2,
      ),
    );
  }
}
