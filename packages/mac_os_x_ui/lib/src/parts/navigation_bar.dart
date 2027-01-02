import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../paint/canvas.dart';
import '../paint/gel.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'bar_surface.dart';
import 'common.dart';

/// A main page of an app, for its [MacOsXNavigationBar].
///
/// {@category Navigation}
@immutable
class MacOsXDestination {
  /// A destination with [label].
  const MacOsXDestination({
    required this.icon,
    required this.label,
    this.badge,
  });

  /// The picture, 32 pixels wide and high.
  final Widget icon;

  /// The label.
  final String label;

  /// A short text such as the number of new messages.
  final String? badge;
}

/// The main pages of an app in a bar at the foot of the screen, as on a phone. The
/// current one lies a little deeper, and has a small triangle below it.
///
/// ```dart
/// MacOsXNavigationBar(
///   destinations: const [
///     MacOsXDestination(
///       icon: MacOsXIcon(MacOsXIcons.calendar),
///       label: 'Today',
///     ),
///     MacOsXDestination(
///       icon: MacOsXIcon(MacOsXIcons.chat),
///       label: 'Chats',
///       badge: '1',
///     ),
///   ],
///   selectedIndex: place,
///   onDestinationSelected: (next) => setState(() => place = next),
/// )
/// ```
///
/// {@category Navigation}
class MacOsXNavigationBar extends StatelessWidget {
  /// A bar with [destinations].
  const MacOsXNavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.style,
  });

  /// The destinations, in order.
  final List<MacOsXDestination> destinations;

  /// The index of the current destination.
  final int selectedIndex;

  /// Called with the index of the pressed destination; null disables all of
  /// them.
  final ValueChanged<int>? onDestinationSelected;

  /// The style of the destinations, over [MacOsXThemeData.navigationStyle].
  ///
  /// Uses only `backgroundColor`, which is that of the current one,
  /// `foregroundColor`, `textStyle` and `mouseCursor`.
  final MacOsXStyle? style;

  // The widest a destination gets, on a tablet.
  static const double _widest = 110;

  @override
  Widget build(BuildContext context) {
    final theme = MacOsXTheme.of(context);
    final layers = [style, theme.navigationStyle];
    final change = onDestinationSelected;
    final small = theme.textTheme.caption;
    final plain = small
        .copyWith(fontSize: small.fontSize! * 11 / 13)
        .merge(RawStyleOf(layers, const {}).textStyle);
    return RawToasterKeepClear(
      child: MacOsXBarSurface(
        child: SafeArea(
          top: false,
          bottom: false,
          child: Padding(
            padding: EdgeInsets.only(
              top: 3,
              bottom: math.max(
                3,
                MediaQuery.viewPaddingOf(context).bottom - 16,
              ),
            ),
            child: RawNavigationGroup(
              mode: RawNavigationMode.bar,
              selectedIndex: selectedIndex,
              count: destinations.length,
              child: LayoutBuilder(
                builder: (context, room) {
                  final width = math.min(
                    _widest,
                    (room.maxWidth / destinations.length).floorToDouble(),
                  );
                  // The labels all have the same size, in which the longest one
                  // has room.
                  var words = plain;
                  for (final place in destinations) {
                    words = macOsXFitting(
                      context,
                      place.label,
                      words.copyWith(fontWeight: FontWeight.w700),
                      width - 10,
                    );
                  }
                  return Center(
                    heightFactor: 1,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final (index, place) in destinations.indexed)
                          SizedBox(
                            width: width,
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
                                mouseCursor: macOsXCursor(layers),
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
                  );
                },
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
      ..add(IntProperty('destinations', destinations.length))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(
        DiagnosticsProperty<MacOsXStyle>('style', style, defaultValue: null),
      );
  }
}

// One destination: its picture over its name, and the triangle of the current one.
class _Place extends StatelessWidget {
  const _Place({
    required this.destination,
    required this.words,
    required this.states,
    required this.layers,
  });

  final MacOsXDestination destination;

  // The style of the label, in bold letters.
  final TextStyle words;
  final Set<WidgetState> states;
  final List<MacOsXStyle?> layers;

  // How high the triangle is, with the room over it.
  static const double _foot = 7;

  @override
  Widget build(BuildContext context) {
    final theme = MacOsXTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf(layers, states);
    final open = states.contains(WidgetState.selected);
    final pressed = states.contains(WidgetState.pressed);
    final disabled = states.contains(WidgetState.disabled);
    final ink = macOsXInk(look.foregroundColor ?? c.text, disabled: disabled);
    final line = macOsXLineOf(context, words);
    // The picture grows with the label, but less.
    final side = (32 * math.sqrt((line / 13.5).clamp(1, 2))).roundToDouble();
    final badge = destination.badge;
    return MacOsXPaint(
      painter: (canvas) {
        final width = canvas.size.width - 12;
        final height = canvas.size.height - _foot;
        if (open || pressed) {
          _sunk(
            canvas,
            width,
            height,
            look.backgroundColor ??
                canvas.either(const Color(0x21000000), const Color(0x21FFFFFF)),
          );
        }
        if (states.contains(WidgetState.focused)) {
          canvas.ring(6, 0, width, height, MacOsXRing(c.focus, radius: 6));
        }
        if (!open) return;
        canvas.fill(
          macOsXTriangle(canvas.size.width / 2, height + 2, 8, 5),
          ink,
        );
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(5, 2, 5, 4 + _foot),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Opacity(
                  opacity: disabled ? .5 : 1,
                  child: SizedBox.square(
                    dimension: side,
                    child: FittedBox(child: destination.icon),
                  ),
                ),
                if (badge != null)
                  PositionedDirectional(
                    start: side / 2 + 6,
                    top: -2,
                    child: MacOsXBadge(badge),
                  ),
              ],
            ),
            const SizedBox(height: 2),
            macOsXLabel(
              Text(destination.label),
              style: words.copyWith(
                fontWeight: open ? null : FontWeight.w400,
                shadows: macOsXCut(c),
              ),
              color: ink,
            ),
          ],
        ),
      ),
    );
  }

  // A hollow with a shadow at its upper edge.
  static void _sunk(
    MacOsXCanvas canvas,
    double width,
    double height,
    Color color,
  ) {
    const round = BorderRadius.all(Radius.circular(6));
    final box = round.toRRect(Rect.fromLTWH(6, 0, width, height));
    canvas.canvas
      ..drawRRect(box, Paint()..color = color)
      ..save()
      ..clipRRect(box);
    for (final (width, alpha) in const [(1.0, .16), (2.5, .1), (5.0, .05)]) {
      canvas.canvas.drawRRect(
        box.shift(const Offset(0, .5)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..color = Color.from(alpha: alpha, red: 0, green: 0, blue: 0),
      );
    }
    canvas.canvas.restore();
  }
}

/// A short text on a red gem, such as the number of new messages.
///
/// ```dart
/// const MacOsXBadge('3')
/// ```
///
/// {@category Status}
class MacOsXBadge extends StatelessWidget {
  /// A badge that says [text].
  const MacOsXBadge(this.text, {super.key});

  /// The text, usually a number.
  final String text;

  static const List<Color> _red = [
    Color(0xFFF08070),
    Color(0xFFD22C14),
    Color(0xFFBB1C0A),
    Color(0xFFD5442A),
  ];
  static const MacOsXShadow _shadow = MacOsXShadow([
    (alpha: .5, down: 1, soft: 1.2, radius: 9),
  ], corner: 9);

  @override
  Widget build(BuildContext context) {
    final touched = MacOsXTheme.isTouched(context);
    final small = MacOsXTheme.of(context).textTheme.caption;
    final words = small.copyWith(
      fontSize: small.fontSize! * (touched ? 12 / 13 : 10 / 11),
      fontWeight: FontWeight.w700,
      color: const Color(0xFFFFFFFF),
    );
    final high = math.max(
      touched ? 18.0 : 15.0,
      macOsXLineOf(context, words) + 2,
    );
    return MacOsXPaint(
      minSize: Size.square(high),
      painter: (canvas) {
        final Size(:width, :height) = canvas.size;
        final round = BorderRadius.circular(height / 2);
        canvas
          ..shadow(0, 0, width, height, _shadow)
          ..canvas.drawRRect(
            round.toRRect(Offset.zero & canvas.size).inflate(1.5),
            Paint()..color = const Color(0xFFFFFFFF),
          )
          ..blend(
            0,
            0,
            width,
            height,
            _red,
            stops: const [0, .46, .52, 1],
            corners: round,
          );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Text(text, maxLines: 1, style: words),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('text', text));
  }
}
