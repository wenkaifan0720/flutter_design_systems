import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'bar.dart' show GlassBarRoom, UnderBar;
import 'glass.dart';
import 'lists.dart' show GlassList, GlassListSection, GlassSliverListSection;
import 'sizes.dart';
import 'tones.dart';
import 'type.dart';

/// An index of letters at the side of a long list, as beside an iPhone's contacts. A touch on a letter shows its section at once, and a finger
/// that slides along the letters goes from section to section, with a tick for each.
///
/// [child] is a [CustomScrollView] with a [GlassSliverListSection] for each letter, its [GlassSliverListSection.indexLabel]. A [GlassList]
/// needs none: it has an index by itself where its sections have a [GlassListSection.indexLabel].
///
/// The letters stand in the margin beside the cards, in the middle of the height that the bars and the keyboard leave, and keep their size at
/// every text size, as Apple's do. Where there is too little room for all of them, every other one is a dot, and the finger still finds each
/// section. As Apple advises, leave the chevron and other controls at the end of the rows out where there is an index.
///
/// With a Mac's sizes ([GlassSizes.desktop]) there is none, as on a Mac.
///
/// ```dart
/// GlassListIndex(
///   child: CustomScrollView(
///     slivers: [
///       for (final letter in people.keys)
///         GlassSliverListSection<String>(
///           indexLabel: letter,
///           header: Text(letter),
///           items: people[letter]!,
///           itemBuilder: (context, name) => GlassListRow(title: Text(name)),
///         ),
///     ],
///   ),
/// )
/// ```
class GlassListIndex extends StatelessWidget {
  /// Creates an index beside [child].
  const GlassListIndex({
    super.key,
    this.padding,
    this.brightness,
    required this.child,
  });

  /// The room at the top and the bottom of [child] that bars take, which the letters keep clear of: what the list itself leaves there, such as
  /// the `top` of a [GlassBarRoom]. The system bars' when null. A keyboard's needn't be told.
  final EdgeInsetsGeometry? padding;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// The scroll view.
  final Widget child;

  // Measured on Apple's (iOS 27.2, public frames and ink): the letters are 11 points semibold, 7.75 high, and the dots 6, always 6 apart; the
  // touch reaches 15 from the side, and further for longer words. On an iPad the same letters stand 24 from one to the next, and the touch
  // reaches 30.
  static const _letter = 13.75, _dot = 12.0, _wide = 15.0, _beside = 2.0;
  static const _padLetter = 24.0, _padDot = 22.0, _padWide = 30.0;
  // A line of 11 points as high as this has its letters on a whole point, 10 under its top, and them in its middle.
  static const _words = SystemTextStyle(
    fontSize: 11,
    leadingDistribution: TextLeadingDistribution.even,
  );
  static const _line = 12.18 / 11;

  @override
  Widget build(BuildContext context) {
    final way = Directionality.of(context);
    final bars = (padding ?? MediaQuery.paddingOf(context)).resolve(way);
    final desk = GlassSizes.isDesktopOf(context),
        bar = UnderBar.of(context)?.reaches,
        pad = MediaQuery.sizeOf(context).shortestSide >= 600;
    return TonesChange(
      brightness: brightness,
      builder: (context, dark, strong) {
        final ink = accentTone(context, dark, strong);
        return RawListIndex(
          enabled: !desk,
          markExtent: pad ? _padLetter : _letter,
          dotExtent: pad ? _padDot : _dot,
          minWidth: pad ? _padWide : _wide,
          padding: bars,
          // Under a large title the list has more room at first than the bar takes once it is scrolled.
          landing: bar == null ? null : math.min(bar, bars.top),
          markBuilder: (context, mark) => switch (mark.label) {
            final label? => Padding(
              padding: const EdgeInsets.symmetric(horizontal: _beside),
              child: Text(
                label,
                maxLines: 1,
                textScaler: TextScaler.noScaling,
                style: _words.merge(
                  TextStyle(
                    color: ink,
                    fontWeight: FontWeight.w600,
                    height: _line,
                    leadingDistribution: TextLeadingDistribution.even,
                    fontFamily: SystemTextStyle.nameFor(way),
                  ),
                ),
              ),
            ),
            null => DecoratedBox(
              decoration: BoxDecoration(color: ink, shape: BoxShape.circle),
              child: const SizedBox.square(dimension: 6),
            ),
          },
          child: BesideIndex(
            room: desk
                ? 0
                : pad
                ? _padWide
                : _wide,
            child: child,
          ),
        );
      },
    );
  }
}

/// The room an index of letters takes at the end of the list in [child], which the rows leave free: on an iPad they end where it begins. A
/// phone's stand further in anyway. Not exported.
class BesideIndex extends InheritedWidget {
  /// Tells the rows in [child] of an index [room] wide.
  const BesideIndex({super.key, required this.room, required super.child});

  /// How wide it is, from the list's side.
  final double room;

  /// [margin], and at the end at least the room of the index beside the rows at [context].
  static EdgeInsetsGeometry keepOff(
    BuildContext context,
    EdgeInsetsDirectional margin,
  ) {
    final room =
        context.dependOnInheritedWidgetOfExactType<BesideIndex>()?.room ?? 0;
    return margin.end < room ? margin.copyWith(end: room) : margin;
  }

  @override
  bool updateShouldNotify(BesideIndex old) => room != old.room;
}
