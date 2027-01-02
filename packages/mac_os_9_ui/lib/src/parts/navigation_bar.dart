import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/colors.dart';
import '../theme/fonts.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A main page of an app, for its [MacOs9NavigationBar].
///
/// {@category Navigation}
@immutable
class MacOs9Destination {
  /// A destination with [label].
  const MacOs9Destination({
    required this.icon,
    required this.label,
    this.badge,
  });

  /// The icon, 16 pixels wide and high.
  final Widget icon;

  /// The label.
  final String label;

  /// A short text such as the number of new messages.
  final String? badge;
}

/// The main pages of an app as tabs that hang from the foot of the page, as on a
/// phone. The tab of the current one is a part of the page.
///
/// ```dart
/// MacOs9NavigationBar(
///   destinations: const [
///     MacOs9Destination(icon: Calendar(), label: 'Today'),
///     MacOs9Destination(icon: People(), label: 'Chats'),
///   ],
///   selectedIndex: place,
///   onDestinationSelected: (next) => setState(() => place = next),
/// )
/// ```
///
/// {@category Navigation}
class MacOs9NavigationBar extends StatelessWidget {
  /// A bar with [destinations].
  const MacOs9NavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.style,
  });

  /// The destinations, in order.
  final List<MacOs9Destination> destinations;

  /// The index of the current destination.
  final int selectedIndex;

  /// Called with the index of the pressed destination; null disables all of
  /// them.
  final ValueChanged<int>? onDestinationSelected;

  /// The style of the destinations, over [MacOs9ThemeData.navigationStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `textStyle` and
  /// `mouseCursor`.
  final MacOs9Style? style;

  // The widest a tab gets, on a tablet.
  static const int _widest = 120;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final layers = [style, theme.navigationStyle];
    final change = onDestinationSelected;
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
          RawNavigationGroup(
            mode: RawNavigationMode.bar,
            selectedIndex: selectedIndex,
            count: destinations.length,
            child: LayoutBuilder(
              builder: (context, room) {
                final width = math.min(
                  _widest,
                  grid.round(room.maxWidth) ~/ math.max(1, destinations.length),
                );
                final words = _wordsFor(context, layers, width);
                return SizedBox(
                  width: room.maxWidth,
                  child: MacOs9Align(
                    alignment: Alignment.topCenter,
                    child: IntrinsicHeight(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final (index, place) in destinations.indexed)
                            SizedBox(
                              width: grid.size(width),
                              child: RawNavigationItem(
                                index: index,
                                child: RawButton(
                                  onPressed: change == null
                                      ? null
                                      : () => change(index),
                                  selected: index == selectedIndex,
                                  semanticLabel: place.badge == null
                                      ? place.label
                                      : '${place.label}, ${place.badge}',
                                  excludeSemantics: true,
                                  mouseCursor: macOs9Cursor(layers),
                                  builder: (context, states, _) => _Place(
                                    destination: place,
                                    words: words,
                                    states: states,
                                    layers: layers,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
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
    final styles = [
      look.text(macOs9SmallTitle(context)),
      look.text(MacOs9Theme.of(context).textTheme.caption),
      look.text(macOs9LettersAt(context, macOs9SmallFontFamily, 12)),
      look.text(macOs9LettersAt(context, macOs9SmallFontFamily, 10)),
    ];
    return styles.firstWhere(
      (words) => destinations.every(
        (place) => macOs9WidthOf(context, place.label, words) <= width - 14,
      ),
      orElse: () => styles.last,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('destinations', destinations.length))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}

// One tab: its icon over its name.
class _Place extends StatelessWidget {
  const _Place({
    required this.destination,
    required this.words,
    required this.states,
    required this.layers,
  });

  final MacOs9Destination destination;

  // The style of the label.
  final TextStyle words;
  final Set<WidgetState> states;
  final List<MacOs9Style?> layers;

  @override
  Widget build(BuildContext context) {
    final c = MacOs9Theme.of(context).colors;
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

/// A number on a small plate in the accent, such as how many messages are new.
class MacOs9Badge extends StatelessWidget {
  /// A plate that says [text].
  const MacOs9Badge(this.text, {super.key});

  /// The number.
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = MacOs9Theme.of(context).colors;
    final words = macOs9SmallTitle(context);
    return MacOs9Paint(
      minSize: (16, 16),
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        canvas
          ..rect(2, 0, w - 4, h, c.shades[0])
          ..rect(0, 2, w, h - 4, c.shades[0])
          ..rect(1, 1, w - 2, h - 2, c.shades[0])
          ..rect(2, 1, w - 4, h - 2, c.highlight)
          ..rect(1, 2, w - 2, h - 4, c.highlight)
          ..rect(3, 2, w - 6, 1, c.accent.dark);
      },
      child: macOs9Padding(
        context,
        macOs9Label(
          Text(text),
          style: words,
          color: const Color(0xFFFFFFFF),
          alignment: Alignment.center,
        ),
        start: 4,
        end: 4,
      ),
    );
  }
}
