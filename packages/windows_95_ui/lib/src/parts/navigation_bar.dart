import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'menu.dart';

/// A main page of an app, for its [Win95NavigationBar].
///
/// {@category Navigation}
@immutable
class Win95Destination {
  /// A destination with [label].
  const Win95Destination({required this.icon, required this.label, this.badge});

  /// The icon, 16 pixels wide and high.
  final Widget icon;

  /// The label.
  final String label;

  /// A short text such as the number of new messages.
  final String? badge;
}

/// A menu as the first button of a [Win95NavigationBar], for what has no page of
/// its own there.
///
/// {@category Navigation}
@immutable
class Win95NavigationMenu {
  /// A menu with [entries].
  const Win95NavigationMenu({
    required this.icon,
    required this.label,
    required this.entries,
    this.banner,
  });

  /// The icon, 16 pixels wide and high.
  final Widget icon;

  /// The label.
  final String label;

  /// The rows of the menu, in order.
  final List<Win95MenuEntry> entries;

  /// As [Win95Menu.banner].
  final Widget? banner;
}

/// The main pages of an app as buttons in a bar at the bottom of the screen, as
/// on a phone. The button of the current one stays pressed.
///
/// ```dart
/// Win95NavigationBar(
///   destinations: const [
///     Win95Destination(icon: Win95Icon(Win95Icons.check), label: 'Today'),
///     Win95Destination(icon: Win95Icon(Win95Icons.more), label: 'Chats'),
///   ],
///   selectedIndex: place,
///   onDestinationSelected: (next) => setState(() => place = next),
/// )
/// ```
///
/// {@category Navigation}
class Win95NavigationBar extends StatefulWidget {
  /// A bar with [destinations].
  const Win95NavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.menu,
    this.style,
  });

  /// A menu before the destinations; null for none.
  final Win95NavigationMenu? menu;

  /// The destinations, in order.
  final List<Win95Destination> destinations;

  /// The index of the current destination.
  final int selectedIndex;

  /// Called with the index of the pressed destination; null disables all of
  /// them.
  final ValueChanged<int>? onDestinationSelected;

  /// The style of the destinations, over [Win95ThemeData.navigationStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `textStyle` and
  /// `mouseCursor`.
  final Win95Style? style;

  @override
  State<Win95NavigationBar> createState() => _Win95NavigationBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('destinations', destinations.length))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(StringProperty('menu', menu?.label, defaultValue: null))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}

class _Win95NavigationBarState extends State<Win95NavigationBar> {
  // While the menu is open, its button is the one that is pressed.
  bool _menuOpen = false;

  // The widest a button gets, on a tablet.
  static const int _widest = 120;

  @override
  Widget build(BuildContext context) {
    final Win95NavigationBar(:destinations, :selectedIndex, :menu, :style) =
        widget;
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final layers = [style, theme.navigationStyle];
    final change = widget.onDestinationSelected;
    final inset = grid.ceil(MediaQuery.viewPaddingOf(context).bottom);
    final bar = Win95Paint(
      painter: (canvas) => canvas
        ..rect(0, 0, canvas.width, canvas.height, c.face)
        ..rect(0, 1, canvas.width, 1, c.light),
      child: SafeArea(
        top: false,
        bottom: false,
        child: win95Padding(
          context,
          RawNavigationGroup(
            mode: RawNavigationMode.bar,
            selectedIndex: selectedIndex,
            count: destinations.length,
            child: LayoutBuilder(
              builder: (context, room) {
                final count = destinations.length + (menu == null ? 0 : 1);
                final width = math.min(
                  _widest,
                  ((room.maxWidth / grid.unit).floor() - 4 * (count - 1)) ~/
                      count,
                );
                final words = _wordsFor(context, layers, width);
                return SizedBox(
                  width: room.maxWidth,
                  child: Win95Align(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (menu != null) ...[
                          SizedBox(
                            width: grid.size(width),
                            child: _menuButton(menu, width, words, layers),
                          ),
                          SizedBox(width: grid.size(4)),
                        ],
                        for (final (index, place) in destinations.indexed) ...[
                          if (index > 0) SizedBox(width: grid.size(4)),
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
                                mouseCursor: win95Cursor(layers),
                                builder: (context, states, _) => _Place(
                                  destination: place,
                                  width: width,
                                  words: words,
                                  states: {
                                    for (final state in states)
                                      if (state != WidgetState.selected) state,
                                    if (index == selectedIndex && !_menuOpen)
                                      WidgetState.selected,
                                  },
                                  layers: layers,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          start: 4,
          top: 5,
          end: 4,
          // Close to the system's line at the edge, which has space of its own.
          bottom: math.max(5, inset - 3),
        ),
      ),
    );
    return RawToasterKeepClear(child: bar);
  }

  Widget _menuButton(
    Win95NavigationMenu menu,
    int width,
    TextStyle words,
    List<Win95Style?> layers,
  ) => Win95Menu(
    entries: menu.entries,
    banner: menu.banner,
    semanticLabel: menu.label,
    onOpenChanged: (open) => setState(() => _menuOpen = open),
    builder: (context, anchor) => RawButton(
      onPressed: anchor.toggle,
      semanticLabel: menu.label,
      excludeSemantics: true,
      mouseCursor: win95Cursor(layers),
      builder: (context, states, _) => _Place(
        destination: Win95Destination(icon: menu.icon, label: menu.label),
        width: width,
        words: words,
        states: {...states, if (anchor.isOpen) WidgetState.selected},
        layers: layers,
      ),
    ),
  );

  // The labels all have the same size, in which the longest one has room.
  TextStyle _wordsFor(
    BuildContext context,
    List<Win95Style?> layers,
    int width,
  ) {
    final bold = Win95StyleOf(layers, const {})
        .text(Win95Theme.of(context).textTheme.caption)
        .copyWith(fontWeight: FontWeight.w700);
    var words = bold;
    for (final label in [
      ?widget.menu?.label,
      for (final place in widget.destinations) place.label,
    ]) {
      words = win95Fitting(context, label, words, width - 6);
    }
    return words;
  }
}

// One button: its icon over its name.
class _Place extends StatelessWidget {
  const _Place({
    required this.destination,
    required this.width,
    required this.words,
    required this.states,
    required this.layers,
  });

  final Win95Destination destination;
  final int width;

  // The style of the label, in bold letters.
  final TextStyle words;
  final Set<WidgetState> states;
  final List<Win95Style?> layers;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final look = Win95StyleOf(layers, states);
    final open = states.contains(WidgetState.selected);
    final down = open || states.contains(WidgetState.pressed);
    final disabled = states.contains(WidgetState.disabled);
    final times = win95TimesOf(context, words);
    final badge = destination.badge;
    final Widget face = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Win95Align(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              win95Icon(
                context,
                destination.icon,
                times: times,
                disabled: disabled,
              ),
              if (badge != null)
                PositionedDirectional(
                  start: Win95Grid.of(context).size(16 * times - 2),
                  top: Win95Grid.of(context).size(-2),
                  child: _Badge(badge, words),
                ),
            ],
          ),
        ),
        win95Padding(
          context,
          win95Label(
            context,
            Text(destination.label),
            style: open ? words : words.copyWith(fontWeight: FontWeight.w400),
            color: disabled ? c.disabledText : look.foregroundColor ?? c.text,
            alignment: Alignment.center,
          ),
          top: 4,
        ),
      ],
    );
    return Win95Paint(
      minSize: (width, 46),
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        canvas.rect(0, 0, w, h, look.backgroundColor ?? c.face);
        if (open) {
          win95StaysPressed(canvas, c);
        } else {
          canvas.edge(down ? Win95Edge.pressed : Win95Edge.button, c);
        }
        if (states.contains(WidgetState.focused)) {
          canvas.dots(3, 3, w - 6, h - 6, c.text);
        }
      },
      child: win95Padding(
        context,
        down ? win95Shift(context, 1, 1, face) : face,
        start: 3,
        top: 5,
        end: 3,
        bottom: 5,
      ),
    );
  }
}

// A number on a small white plate.
class _Badge extends StatelessWidget {
  const _Badge(this.text, this.words);

  final String text;
  final TextStyle words;

  @override
  Widget build(BuildContext context) {
    final c = Win95Theme.of(context).colors;
    return Win95Paint(
      minSize: (15, 15),
      painter: (canvas) => canvas
        ..rect(0, 0, canvas.width, canvas.height, c.onSelection)
        ..outline(0, 0, canvas.width, canvas.height, c.darkShadow),
      child: win95Padding(
        context,
        win95Label(
          context,
          Text(text),
          style: words,
          color: c.title,
          alignment: Alignment.center,
        ),
        start: 3,
        end: 3,
      ),
    );
  }
}
