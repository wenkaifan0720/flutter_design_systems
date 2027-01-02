// Only for this package, so its small members go without a comment.
// ignore_for_file: public_member_api_docs

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'badge.dart';
import 'common.dart';

/// A main page of an app, for its [Win95NavigationBar], its
/// [Win95NavigationRail] or its [Win95NavigationDrawer].
///
/// {@category Navigation}
@immutable
class Win95Destination {
  /// A destination with [label].
  const Win95Destination({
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
String win95PlaceLabel(Win95Destination place) =>
    place.semanticLabel ?? [place.label, ?place.badge].join(', ');

/// The buttons of [destinations] in a [RawNavigationGroup].
List<Widget> win95Places(
  List<Win95Destination> destinations, {
  required int selectedIndex,
  required ValueChanged<int>? onSelected,
  required List<Win95Style?> layers,
  required Widget Function(Win95Destination place, Set<WidgetState> states)
  builder,
}) => [
  for (final (index, place) in destinations.indexed)
    RawNavigationItem(
      index: index,
      child: RawButton(
        onPressed: onSelected == null ? null : () => onSelected(index),
        selected: index == selectedIndex,
        semanticLabel: win95PlaceLabel(place),
        excludeSemantics: true,
        mouseCursor: win95Cursor(layers),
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

/// The bar at the bottom of a page, with the buttons in [places].
class Win95BarFrame extends StatelessWidget {
  const Win95BarFrame({
    super.key,
    required this.labels,
    required this.layers,
    required this.group,
    required this.places,
  });

  // The words of the buttons, which all have letters of one size.
  final List<String> labels;
  final List<Win95Style?> layers;
  final Widget Function(Widget places) group;
  final List<Widget> places;

  // The widest a button gets, on a tablet.
  static const int _widest = 120;

  @override
  Widget build(BuildContext context) {
    final c = Win95Theme.of(context).colors;
    final grid = Win95Grid.of(context);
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
          LayoutBuilder(
            builder: (context, room) {
              final count = math.max(1, places.length);
              final width = math.min(
                _widest,
                ((room.maxWidth / grid.unit).floor() - 4 * (count - 1)) ~/
                    count,
              );
              return SizedBox(
                width: room.maxWidth,
                child: Win95Align(
                  child: _BarWords(
                    words: _wordsFor(context, width),
                    child: group(
                      IntrinsicHeight(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: grid.size(4),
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

  // The size in which the longest label has room.
  TextStyle _wordsFor(BuildContext context, int width) {
    var words = Win95StyleOf(layers, const {})
        .text(Win95Theme.of(context).textTheme.caption)
        .copyWith(fontWeight: FontWeight.w700);
    for (final label in labels) {
      words = win95Fitting(context, label, words, width - 6);
    }
    return words;
  }
}

/// A button of the bar at the bottom: its icon over its name.
class Win95BarPlace extends StatelessWidget {
  const Win95BarPlace({
    super.key,
    required this.destination,
    required this.states,
    required this.layers,
  });

  final Win95Destination destination;
  final Set<WidgetState> states;
  final List<Win95Style?> layers;

  @override
  Widget build(BuildContext context) {
    final c = Win95Theme.of(context).colors;
    final look = Win95StyleOf(layers, states);
    final words = _BarWords.of(context);
    final open = states.contains(WidgetState.selected);
    final down = open || states.contains(WidgetState.pressed);
    final disabled = states.contains(WidgetState.disabled);
    final times = win95TimesOf(context, words);
    final badge = destination.badge;
    // No higher than the icon, so that the name is free.
    final number = win95LineOf(context, words) > 16 * times
        ? win95LettersOf(context, words, 13)
        : words;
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
                  child: Win95BadgePlate(Text(badge), style: number),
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
      minSize: (0, 46),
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

// The dark ground of the column at the side, and its letters.
(Color, Color) _railColors(Win95Colors c) => (
  c.isDark ? c.field : const Color(0xFF707070),
  c.isDark ? c.fieldText : const Color(0xFFFFFFFF),
);

/// A rail's [width], or more where a word of the destinations' names is longer, as
/// in large letters.
double win95RailWidth(
  BuildContext context,
  double width,
  List<Win95Destination> destinations,
) {
  final grid = Win95Grid.of(context);
  final style = Win95Theme.of(context).textTheme.caption;
  final words = [
    for (final place in destinations) ...place.label.split(' '),
  ].fold(0, (most, word) => math.max(most, win95WidthOf(context, word, style)));
  return math.max(width, grid.size(words + 2 * 4 + 6));
}

// What the system covers at the side where the places are, such as a camera.
double _covered(BuildContext context) {
  final padding = MediaQuery.paddingOf(context);
  return Directionality.of(context) == TextDirection.ltr
      ? padding.left
      : padding.right;
}

/// The column of icons at the side of a window.
class Win95RailFrame extends StatelessWidget {
  const Win95RailFrame({
    super.key,
    required this.width,
    required this.layers,
    required this.leading,
    required this.trailing,
    required this.group,
    required this.places,
  });

  final double width;
  final List<Win95Style?> layers;
  final Widget? leading, trailing;
  final Widget Function(Widget places) group;
  final List<Widget> places;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final (ground, ink) = _railColors(c);
    return SizedBox(
      width: width + _covered(context),
      child: Win95Paint(
        painter: (canvas) => canvas
          ..rect(
            0,
            0,
            canvas.width,
            canvas.height,
            Win95StyleOf(layers, const {}).backgroundColor ?? ground,
          )
          ..edge(Win95Edge.field, c),
        child: SafeArea(
          right: Directionality.of(context) == TextDirection.rtl,
          left: Directionality.of(context) == TextDirection.ltr,
          child: win95Padding(
            context,
            DefaultTextStyle.merge(
              style: theme.textTheme.caption.copyWith(color: ink),
              child: Column(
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
                          spacing: grid.size(6),
                          children: places,
                        ),
                      ),
                    ),
                  ),
                  ?trailing,
                ],
              ),
            ),
            start: 3,
            top: 8,
            end: 3,
            bottom: 6,
          ),
        ),
      ),
    );
  }
}

/// A place in the rail: an icon that rises under the mouse, and its name below.
class Win95RailPlace extends StatelessWidget {
  const Win95RailPlace({
    super.key,
    required this.place,
    required this.states,
    required this.layers,
  });

  final Win95Destination place;
  final Set<WidgetState> states;
  final List<Win95Style?> layers;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final look = Win95StyleOf(layers, states);
    final down =
        states.contains(WidgetState.selected) ||
        states.contains(WidgetState.pressed);
    final disabled = states.contains(WidgetState.disabled);
    final ink = look.foregroundColor ?? _railColors(c).$2;
    final words = look.text(theme.textTheme.caption);
    final times = win95TimesOf(context, words);
    final raised = down || states.contains(WidgetState.hovered);
    final icon = win95Icon(
      context,
      place.icon,
      times: times,
      disabled: disabled,
      color: raised ? null : ink,
    );
    return Win95Paint(
      minSize: (0, 44),
      painter: (canvas) {
        if (states.contains(WidgetState.focused)) {
          canvas.dots(0, 0, canvas.width, canvas.height, ink);
        }
      },
      child: win95Padding(
        context,
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Win95Align(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Win95Paint(
                    painter: (canvas) {
                      if (!raised) return;
                      final w = canvas.width, h = canvas.height;
                      final top = down ? c.darkShadow : c.light;
                      final foot = down ? c.light : c.darkShadow;
                      canvas
                        ..rect(0, 0, w, h, c.face)
                        ..rect(0, 0, w, 1, top)
                        ..rect(0, 0, 1, h, top)
                        ..rect(0, h - 1, w, 1, foot)
                        ..rect(w - 1, 0, 1, h, foot);
                    },
                    child: win95Padding(
                      context,
                      down ? win95Shift(context, 1, 1, icon) : icon,
                      start: 5,
                      top: 4,
                      end: 5,
                      bottom: 4,
                    ),
                  ),
                  if (place.badge case final badge?)
                    PositionedDirectional(
                      start: grid.size(16 * times + 4),
                      top: grid.size(-4),
                      child: Win95Badge(badge),
                    ),
                ],
              ),
            ),
            SizedBox(height: grid.size(3)),
            win95Label(
              context,
              Text(place.label),
              style: words,
              color: disabled ? Color.lerp(ink, c.shadow, .5)! : ink,
              maxLines: 2,
              textAlign: TextAlign.center,
              alignment: Alignment.center,
            ),
          ],
        ),
        start: 3,
        top: 3,
        end: 3,
        bottom: 3,
      ),
    );
  }
}

/// The list of pages at the side of a window.
class Win95DrawerFrame extends StatelessWidget {
  const Win95DrawerFrame({
    super.key,
    required this.width,
    required this.layers,
    required this.header,
    required this.footer,
    required this.group,
    required this.rows,
  });

  final double width;
  final List<Win95Style?> layers;
  final Widget? header, footer;
  final Widget Function(Widget rows) group;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final look = Win95StyleOf(layers, const {});
    return SizedBox(
      width: width + _covered(context),
      child: ColoredBox(
        color: c.face,
        child: SafeArea(
          right: Directionality.of(context) == TextDirection.rtl,
          left: Directionality.of(context) == TextDirection.ltr,
          child: win95Padding(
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
                  child: Win95Paint(
                    painter: (canvas) => win95ListFrame(
                      canvas,
                      c,
                      ground: look.backgroundColor ?? c.field,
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
class Win95DrawerPlace extends StatelessWidget {
  const Win95DrawerPlace({
    super.key,
    required this.place,
    required this.states,
    required this.layers,
  });

  final Win95Destination place;
  final Set<WidgetState> states;
  final List<Win95Style?> layers;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final look = Win95StyleOf(layers, states);
    final disabled = states.contains(WidgetState.disabled);
    final lit =
        states.contains(WidgetState.selected) ||
        states.contains(WidgetState.pressed);
    final ink = disabled
        ? c.disabledText
        : look.foregroundColor ?? (lit ? c.onSelection : c.fieldText);
    final words = look.text(theme.textTheme.body);
    final times = win95TimesOf(context, words);
    return Win95Paint(
      minSize: (0, win95RowHeight(context, 20)),
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        if (lit) canvas.rect(0, 0, w, h, c.selection);
        if (states.contains(WidgetState.focused)) {
          canvas.dots(
            0,
            0,
            w,
            h,
            lit ? c.focusOnSelection : c.fieldText,
            lit ? c.selection : c.field,
          );
        }
      },
      child: win95Padding(
        context,
        Row(
          children: [
            DefaultTextStyle.merge(
              style: TextStyle(color: ink),
              child: win95Icon(
                context,
                place.icon,
                times: times,
                disabled: disabled,
                color: lit ? c.onSelection : null,
              ),
            ),
            SizedBox(width: grid.size(5)),
            Expanded(
              child: win95Label(
                context,
                Text(place.label),
                style: words,
                color: ink,
                // Large letters get a second line.
                maxLines: times > 1 ? 3 : 1,
              ),
            ),
            if (place.badge case final badge?) Win95Badge(badge),
          ],
        ),
        start: 4,
        top: 1,
        end: 4,
        bottom: 1,
      ),
    );
  }
}
