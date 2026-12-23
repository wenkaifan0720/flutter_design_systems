import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawButton, RawPalette;

import 'bar.dart'
    show SidebarGlyph, SplitBarScope, StripMark, StripSource, StripWords;
import 'built_in_words.dart';
import 'choice.dart';
import 'dim.dart' show TintFade;
import 'faint.dart';
import 'fonts.dart';
import 'glass.dart';
import 'laws.dart';
import 'motion.dart';
import 'ring.dart';
import 'sizes.dart';
import 'style.dart' show BarFrost, GlassStyle, pageStyle;
import 'tones.dart';
import 'whole.dart';

/// One tab of a [GlassTabBar].
@immutable
class GlassTab {
  /// A tab named [label], with an [icon] above it in a bar along the bottom and on a rail.
  const GlassTab({required this.label, this.icon});

  /// Its name, which a screen reader says too.
  final String label;

  /// Shown above the [label] in a bar along the bottom and on a rail; a strip leaves it out.
  ///
  /// An iPhone's tab bar shows a symbol in its filled form where it has one, as a sun, a check in a circle or a clock filled in: give that
  /// form here.
  final Widget? icon;
}

/// The tabs of an app, on glass: along the bottom of a phone, along the top of a wide screen ([GlassTabBar.strip]), or upright at the side of a
/// tablet's or a desktop's window ([GlassTabBar.rail]).
///
/// The chosen one lies on a mark; touched, the mark rises into a clear lens that can be pulled to another tab, and a touch on another tab calls
/// it there. The arrows move along the tabs, Home and End go to the ends.
///
/// Its words keep their size at every text size of the device, as on iOS. Where a word has no room, the tabs share the room by their words.
/// Needs a [GlassScope] above it.
///
/// ```dart
/// GlassTabBar(
///   index: tab,
///   onChanged: (i) => setState(() => tab = i),
///   tabs: const [GlassTab(label: 'Today', icon: Icon(Symbols.home)), GlassTab(label: 'Search', icon: Icon(Symbols.search))],
/// )
/// ```
class GlassTabBar extends StatelessWidget {
  /// A bar along the bottom of a phone: an icon above each name, 62 points high. With four tabs or more it is as wide as it may be; with
  /// two or three it is as wide as its tabs, in the middle of its room: each tab 86 points wide, or as wide as the longest name and 16
  /// points on each side of it. An iPhone's stands 21 points from the sides and the foot of the screen.
  const GlassTabBar({
    super.key,
    required this.tabs,
    required this.index,
    required this.onChanged,
    this.kind = GlassKind.regular,
    this.brightness,
    this.color,
    this.tint,
    this.semanticLabel,
  }) : _strip = false,
       _rail = false,
       onShowSidebar = null,
       showSidebarLabel = null,
       leading = null,
       trailing = null,
       shape = null;

  /// A strip of names along the top of a wide screen, as on an iPad: each tab as wide as its name, the chosen one in bold. It is 44 points high
  /// and as wide as its names, unless it is given its width. Its names follow the text size from 17 points up to 21, and the strip grows with
  /// them to 49 points high. With a Mac's sizes ([GlassSizes]) it is 36 high, its names 13 points and up to 16.
  const GlassTabBar.strip({
    super.key,
    required this.tabs,
    required this.index,
    required this.onChanged,
    this.kind = GlassKind.regular,
    this.brightness,
    this.color,
    this.tint,
    this.semanticLabel,
    this.onShowSidebar,
    this.showSidebarLabel,
  }) : _strip = true,
       _rail = false,
       leading = null,
       trailing = null,
       shape = null;

  /// A bar that stands upright at the side of a tablet's or a desktop's window, its tabs one under another: an icon above each name, all
  /// of one height. It is as wide as its longest name with 12 points on each side, 72 at least and 120 at most, and as high as its tabs, or as
  /// its room where that is given; its names are 12 points and follow the text size up to 15. [leading] lies on it above the tabs, as an
  /// app's mark, and [trailing] at its foot, as a button or a picture of the person; they never move. The arrows up and down move along it. Its
  /// chosen name and icon are made as much darker or lighter as they need to read at 4.5:1 on what lies under them, which over a photo can be
  /// light or dark.
  ///
  /// As high as what it holds, its ends are round about its first and last tab; with a [leading] and a [trailing] and up to three tabs between
  /// them it is a capsule. In a place that makes it higher than that, it has a card's corners. [shape] gives it another outline. To stretch it
  /// along the whole window, give it its height from the row it stands in:
  ///
  /// With a Mac's sizes ([GlassSizes]) its names are 11 points, up to 14, with 10 on each side of the longest, and it is 60 to 104 wide.
  ///
  /// ```dart
  /// Row(
  ///   crossAxisAlignment: CrossAxisAlignment.stretch,
  ///   children: [
  ///     Padding(
  ///       padding: const EdgeInsets.all(12),
  ///       child: GlassTabBar.rail(
  ///         index: tab,
  ///         onChanged: (i) => setState(() => tab = i),
  ///         tabs: const [GlassTab(label: 'Today', icon: Icon(Symbols.home)), GlassTab(label: 'Search', icon: Icon(Symbols.search))],
  ///       ),
  ///     ),
  ///     Expanded(child: pages[tab]),
  ///   ],
  /// )
  /// ```
  const GlassTabBar.rail({
    super.key,
    required this.tabs,
    required this.index,
    required this.onChanged,
    this.kind = GlassKind.regular,
    this.brightness,
    this.color,
    this.tint,
    this.semanticLabel,
    this.leading,
    this.trailing,
    this.shape,
  }) : _strip = false,
       _rail = true,
       onShowSidebar = null,
       showSidebarLabel = null;

  /// The tabs, at least two.
  final List<GlassTab> tabs;

  /// The chosen tab.
  final int index;

  /// Called when a finger, a key or a screen reader chooses another tab. The tabs are faint and don't answer when null. Unless [index] follows,
  /// the mark goes back.
  final ValueChanged<int>? onChanged;

  /// Regular or clear glass. Clear glass over a photo mostly wants [brightness] dark, for white names.
  final GlassKind kind;

  /// Light or dark; the platform's when null. Give it the page's where that differs, as dark on a page that is always black: names on light
  /// glass over black, or on dark glass over white, read less well.
  final Brightness? brightness;

  /// The colour of the chosen tab: the page's accent when null, and on a [tint] of at least half its strength the names' colour. On a rail,
  /// and on a [tint], it is made as much darker or lighter as it needs to read at 4.5:1 on a page of the glass's own [brightness].
  final Color? color;

  /// What a screen reader calls the bar.
  final String? semanticLabel;

  /// Called by Show Sidebar, a button with the sidebar's symbol at the start of a strip, as an iPad's tab bar has while the sidebar of its
  /// tabs ([GlassSidebar.tabs]) is hidden; no such button when null, and none on a bar along the bottom.
  final VoidCallback? onShowSidebar;

  /// What a screen reader says for Show Sidebar; the words of the app's language when null.
  final String? showSidebarLabel;

  /// The colour of the glass; plain glass when null. On an opaque one the names are white, or black on a light colour, and the chosen tab's
  /// mark is a lighter step of the colour, or a darker one where white names need that. On one that lets light through the names are black or
  /// white, whichever reads better on the glass it makes; give the bar the page's [brightness], as light glass on a black page has black
  /// names. Below half its strength, as an accent at 16 percent, a tint only shades the glass: the mark and the chosen tab's colour are those
  /// of plain glass.
  final Color? tint;

  /// What lies on a rail above its tabs.
  final Widget? leading;

  /// What lies on a rail at its foot.
  final Widget? trailing;

  /// A rail's outline; when null, as [GlassTabBar.rail] says.
  final GlassShape? shape;

  final bool _strip, _rail;

  // A rail's measures for a finger and for a pointer: its names and how far they grow, the icon over them, how high a tab is and how much of
  // that stays when the names grow, the room beside the longest name, over and under what lies at its ends, and how wide it is.
  static const _railTouch = (
        name: 12.0,
        nameMost: 15.0,
        icon: 24.0,
        place: 54.0,
        room: 14.0,
        beside: 12.0,
        end: 10.0,
        least: 72.0,
        most: 120.0,
      ),
      _railDesktop = (
        name: 11.0,
        nameMost: 14.0,
        icon: 20.0,
        place: 44.0,
        room: 11.0,
        beside: 10.0,
        end: 8.0,
        least: 60.0,
        most: 104.0,
      );

  // A rail's name under its icon, read at arm's length.
  static const _railName = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 1.2,
  );

  // The names on glass that is [dark] or light, as on a group of bar buttons where it has a tint.
  Brightness? _namesOn(BuildContext context, Brightness? dark) {
    final tint = this.tint;
    return tint == null
        ? dark
        : wordsOn(tint, dark ?? MediaQuery.platformBrightnessOf(context));
  }

  // The mark at rest on [glass] of a colour of its own: a lighter step of what the eye gets, as light as [ink] still reads on it at 4.5:1. A
  // tint of less than half its strength only shades the glass, which keeps the mark of plain glass.
  Color? _mark(Color ink, Brightness glass) {
    final tint = this.tint;
    if (tint == null || tint.a < .5) return null;
    final seen = dyedGlass(tint, glass);
    for (var k = .24; k > .01; k -= .02) {
      final step = Color.lerp(seen, const Color(0xFFFFFFFF), k)!;
      if (RawPalette.contrastRatio(ink, step) >= 4.5) return step;
    }
    // Where white names read on no lighter step, a darker one, dark enough for them.
    var step = seen;
    for (
      var k = .18;
      k < .4 && RawPalette.contrastRatio(ink, step) < 4.5;
      k += .02
    ) {
      step = Color.lerp(seen, const Color(0xFF000000), k)!;
    }
    return step;
  }

  // The chosen tab's colour: on a [mark] of a colour the names' [ink] unless one is given, and on any tint as much darker or lighter as it needs
  // to read there. On a rail the lens sees to that where its mark is the plain one.
  Color _chosen(Color faded, Color ink, Color? mark, Brightness glass) {
    final tint = this.tint, own = color ?? faded;
    if (tint == null || tint.a == 0 || (_rail && mark == null)) return own;
    if (mark != null && color == null) return ink;
    final seen = dyedGlass(tint, glass);
    return RawPalette.readableTone(
      own,
      // The plain mark is a little darker than the glass.
      on: mark == null
          ? [seen, Color.lerp(seen, const Color(0xFF000000), .06)!]
          : [mark],
      ratio: 4.5,
    );
  }

  // A name under its icon: medium, chosen or not, as an iPhone's names are.
  static const _name = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w500,
    height: 1.2,
  );

  // Two or three tabs along the bottom: each 86 wide, or its name and 16 on each side where that is more, all as wide as the widest, the first
  // and the last 8.15 from the ends (Apple's two tabs 188 wide and three 274 on phones 402 and 440 wide, with names of any length up to the
  // 86; two named Neighbourhood and Favourites 234). The lens reaches 4 from the ends, as with more tabs.
  static const _least = 86.0, _beside = 16.0, _ends = 8.15;

  double _compactWidth(BuildContext context) {
    Fonts.follow(context);
    final style = DefaultTextStyle.of(context).style.merge(_name);
    var widest = _least;
    for (final tab in tabs) {
      final words = TextPainter(
        text: TextSpan(text: tab.label, style: style),
        textDirection: Directionality.of(context),
        maxLines: 1,
      )..layout();
      widest = math.max(widest, words.width + 2 * _beside);
      words.dispose();
    }
    return 2 * _ends + tabs.length * widest;
  }

  static const _ink = Tones(
    Color(0xFF000000),
    Color(0xFFFFFFFF),
    Color(0xFF000000),
    Color(0xFFFFFFFF),
  );

  // The chosen tab's colour: the accent, as on an iPhone. A style's glass may be dyed, or clearer than Apple's, so on it the chosen tab
  // takes the accent's Increase Contrast tone, deepened by day and lightened by night until it reads at 4.5:1 on its pill over a page of
  // middling tone.
  static Color _chosenTone(BuildContext context, double night, double strong) {
    final style = pageStyle(context), tones = pageAccent(context).tones;
    if (style == GlassStyle.standard) return tones.at(night, strong);
    return Color.lerp(
      _legible(tones.at(0, 1), night: false),
      _legible(tones.at(1, 1), night: true),
      night,
    )!;
  }

  // [tone] deepened towards black by day, or lightened towards white by night, until it reads at 4.5:1 on a pill of luminance .4 by day
  // or .1 by night. Glass draws its words a little deeper by day and paler by night than their colour, so that over the gallery's
  // photographs, whose pills come to .3 by day, every style's chosen tab reads at 5:1 or more.
  static Color _legible(Color tone, {required bool night}) {
    const day = (.4 + .05) / 4.5 - .05, dusk = 4.5 * (.1 + .05) - .05;
    final towards = Color(night ? 0xFFFFFFFF : 0xFF000000);
    bool reads(Color c) =>
        night ? c.computeLuminance() >= dusk : c.computeLuminance() <= day;
    if (reads(tone)) return tone;
    var lo = 0.0, hi = 1.0;
    for (var i = 0; i < 16; i++) {
      final mid = (lo + hi) / 2;
      if (reads(Color.lerp(tone, towards, mid)!)) {
        hi = mid;
      } else {
        lo = mid;
      }
    }
    return Color.lerp(tone, towards, hi)!;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('index', index))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      )
      ..add(IterableProperty('tabs', tabs.map((tab) => tab.label)))
      ..add(EnumProperty('kind', kind))
      ..add(ColorProperty('color', color, defaultValue: null));
  }

  Widget _tab(
    BuildContext context,
    int i,
    bool chosen,
    Color ink,
    double name,
  ) {
    final tab = tabs[i];
    if (_strip) {
      return Center(
        widthFactor: 1,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: GlassSizes.isDesktopOf(context) ? 14 : 16,
          ),
          child: WholeWords(
            child: Text(
              tab.label,
              maxLines: 1,
              style: TextStyle(
                fontSize: name,
                fontWeight: chosen ? FontWeight.w600 : FontWeight.w500,
                color: ink,
              ),
            ),
          ),
        ),
      );
    }
    final icon = tab.icon;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null)
          SizedBox.square(
            dimension: 26,
            child: Center(
              child: IconTheme.merge(
                data: IconThemeData(size: 24, color: ink),
                child: icon,
              ),
            ),
          ),
        WholeWords(
          child: Text(
            tab.label,
            maxLines: 1,
            style: _name.copyWith(color: ink),
          ),
        ),
      ],
    );
  }

  /// The text size of the page around the tab bar that [context] lies in; null outside a tab bar.
  ///
  /// The names keep one size at every text size, as on iOS, but a badge on a tab's icon still grows with the page's text: it reads that size
  /// here.
  static TextScaler? pageTextScalerOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_PageText>()?.scaler;

  @override
  Widget build(BuildContext context) {
    assert(tabs.length > 1, 'There must be something to choose from.');
    assert(
      index >= 0 && index < tabs.length,
      'The index must be one of a tab.',
    );
    final choose = onChanged;
    // Clear glass is dark for everyone who asks for less transparency or more contrast, and so are the lens and the names on it.
    final shade =
        kind == GlassKind.clear &&
        (GlassScope.reduceTransparencyOf(context) ||
            GlassScope.highContrastOf(context));
    final dark = shade ? Brightness.dark : brightness,
        on = _namesOn(context, dark),
        glassy = dark ?? MediaQuery.platformBrightnessOf(context),
        compact = !_strip && tabs.length <= 3;
    if (_rail) return _buildRail(context, choose, dark);
    // A strip's names follow the text size from 17 points to 21 and no further (as large's below it, as xxLarge's above), each tab 36 high at
    // 17, 38.5 at 19 and 41 at 21, Show Sidebar 56, 59 and 61.5 wide with its symbol grown as the names. With a Mac's sizes the strip is as high
    // as the bar's keys, and its names go from 13 as far in proportion.
    final sizes = Sizes.of(context),
        least = sizes.body,
        name = _strip
            ? MediaQuery.textScalerOf(context)
                  .scale(least)
                  .clamp(least, least * 21 / 17)
            : least,
        grow = name - least;
    final glass = BarFrost(
      child: Glass(
        kind: kind,
        brightness: brightness,
        tint: tint,
        touch: const GlassTouch.bar(),
        child: StripWords(
          on: _strip,
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: SizedBox(
              height: _strip ? sizes.key - 8 + grow * 1.25 : 54,
              child: Faint(
                off: choose == null,
                // What grows with the page's text on a tab, as a badge does, finds its size here.
                child: _PageText(
                  scaler: MediaQuery.textScalerOf(context),
                  child: MediaQuery.withNoTextScaling(
                    child: TonesChange(
                      brightness: on,
                      // The chosen tab greys under what is presented, fading as an iPhone's does.
                      builder: (context, night, strong) => TintFade(
                        tint: _chosenTone(context, night, strong),
                        bar: true,
                        builder: (context, faded) {
                          final ink = _ink.at(night, strong),
                              mark = _mark(ink, glassy),
                              accent = _chosen(faded, ink, mark, glassy);
                          Widget item(
                            BuildContext context,
                            int i,
                            bool chosen,
                          ) => _tab(
                            context,
                            i,
                            chosen,
                            chosen ? accent : ink,
                            name,
                          );
                          if (!_strip) {
                            return GlassChoice.tabs(
                              count: tabs.length,
                              chosen: index,
                              onChosen: choose,
                              fill: mark,
                              tinted: mark != null,
                              brightness: on,
                              semanticLabel: semanticLabel,
                              itemBuilder: item,
                              overlap: compact
                                  ? 2 * (_ends - 4)
                                  : GlassChoice.overlap,
                            );
                          }
                          final strip = GlassChoice.strip(
                            count: tabs.length,
                            chosen: index,
                            onChosen: choose,
                            fill: mark,
                            tinted: mark != null,
                            brightness: on,
                            semanticLabel: semanticLabel,
                            itemBuilder: item,
                          );
                          // On a desktop the split view has one of its own.
                          final show = SplitBarScope.toggleOf(context) == null
                              ? onShowSidebar
                              : null;
                          if (show == null) return strip;
                          return Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _ShowSidebar(
                                onPressed: show,
                                label:
                                    showSidebarLabel ??
                                    BuiltInWords.of(context).showSidebar,
                                ink: ink,
                                width: (56 * sizes.sign).round() + grow * 1.375,
                                grown: name / least,
                              ),
                              Flexible(child: strip),
                            ],
                          );
                        },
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
    if (compact) {
      return Center(
        heightFactor: 1,
        child: SizedBox(width: _compactWidth(context), child: glass),
      );
    }
    // The sidebar of tabs that comes over the page under 1,024 points grows out of a strip's glass, and goes back into it.
    return _strip ? StripMark(kind: kind, tint: tint, child: glass) : glass;
  }

  Widget _buildRail(
    BuildContext context,
    ValueChanged<int>? choose,
    Brightness? dark,
  ) {
    // A rail is as wide as its longest name: measured again once fonts that the names need have come.
    Fonts.follow(context);
    final on = _namesOn(context, dark),
        glassy = dark ?? MediaQuery.platformBrightnessOf(context);
    final size = GlassSizes.isDesktopOf(context) ? _railDesktop : _railTouch,
        scaler = MediaQuery.textScalerOf(context),
        name = scaler.scale(size.name).clamp(size.name, size.nameMost),
        grow = name / size.name,
        place = size.room + (size.place - size.room) * grow,
        style = DefaultTextStyle.of(context).style
            .merge(GlassTabBar._railName)
            .copyWith(fontSize: name);
    var widest = 0.0;
    for (final tab in tabs) {
      final words = TextPainter(
        text: TextSpan(text: tab.label, style: style),
        textDirection: Directionality.of(context),
        maxLines: 1,
      )..layout();
      widest = math.max(widest, words.width);
      words.dispose();
    }
    final width = (widest.ceilToDouble() + 2 * size.beside).clamp(
      size.least,
      size.most,
    );
    Widget item(BuildContext context, int i, bool chosen, Color ink) {
      final icon = tabs[i].icon;
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: size.beside / 2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null)
              SizedBox.square(
                dimension: (size.icon + 2) * grow,
                child: Center(
                  child: IconTheme.merge(
                    data: IconThemeData(size: size.icon * grow, color: ink),
                    child: icon,
                  ),
                ),
              ),
            SizedBox(height: 2 * grow),
            WholeWords(
              child: Text(
                tabs[i].label,
                maxLines: 1,
                textAlign: TextAlign.center,
                style: GlassTabBar._railName.copyWith(
                  fontSize: name,
                  color: ink,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return _RailShape(
      // Where a tab lies at an end, its mark has the same 4 points to the glass all the way round, which a capsule doesn't leave it.
      own: leading != null && trailing != null && tabs.length <= 3
          ? const GlassShape.capsule()
          : GlassShape.rounded(place / 2 + 4),
      builder: (context, shape, height) => BarFrost(
        child: Glass(
          kind: kind,
          brightness: brightness,
          tint: tint,
          touch: const GlassTouch.bar(),
          shape: this.shape ?? shape,
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: SizedBox(
              width: width,
              child: TonesChange(
                brightness: on,
                builder: (context, night, strong) {
                  final ink = GlassTabBar._ink.at(night, strong),
                      mark = _mark(ink, glassy);
                  Widget end(Widget? child) => child == null
                      ? const SizedBox.shrink()
                      : Padding(
                          padding: EdgeInsets.symmetric(vertical: size.end),
                          child: IconTheme.merge(
                            data: IconThemeData(color: ink),
                            child: child,
                          ),
                        );
                  final choice = SizedBox(
                    width: width,
                    height: tabs.length * place,
                    child: Faint(
                      off: choose == null,
                      child: _PageText(
                        scaler: scaler,
                        child: MediaQuery.withNoTextScaling(
                          // The chosen tab greys under what is presented, as on the other bars.
                          child: TintFade(
                            tint: pageAccent(context).tones.at(night, strong),
                            bar: true,
                            builder: (context, faded) {
                              final accent = _chosen(faded, ink, mark, glassy);
                              return GlassChoice.rail(
                                grows: size.place / _railTouch.place,
                                count: tabs.length,
                                chosen: index,
                                onChosen: choose,
                                fill: mark,
                                tinted: mark != null,
                                brightness: on,
                                semanticLabel: semanticLabel,
                                itemBuilder: (context, i, chosen) => item(
                                  context,
                                  i,
                                  chosen,
                                  chosen ? accent : ink,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  );
                  // Given its room, it fills it, and what lies at its foot goes to the foot.
                  return _RailColumn(
                    height: height,
                    children: [
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [end(leading), choice],
                      ),
                      end(trailing),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Whether a rail is higher than what it holds, known once that is laid out and read when the glass is painted.
class _RailHeight {
  bool stretched = false;
}

// The outline of a rail: [own] as high as what it holds, a card's where its place makes it higher.
class _RailOutline extends GlassShape {
  const _RailOutline(this.own, this.height, this.corner) : super.capsule();

  final GlassShape own;
  final _RailHeight height;
  final double corner;

  @override
  double? get radius => height.stretched ? corner : own.radius;

  @override
  bool operator ==(Object other) =>
      other is _RailOutline &&
      other.own == own &&
      other.height == height &&
      other.corner == corner;

  @override
  int get hashCode => Object.hash(own, height, corner);
}

class _RailShape extends StatefulWidget {
  const _RailShape({required this.own, required this.builder});

  final GlassShape own;
  final Widget Function(
    BuildContext context,
    GlassShape shape,
    _RailHeight height,
  )
  builder;

  @override
  State<_RailShape> createState() => _RailShapeState();
}

class _RailShapeState extends State<_RailShape> {
  final _height = _RailHeight();

  @override
  Widget build(BuildContext context) => widget.builder(
    context,
    _RailOutline(widget.own, _height, Sizes.of(context).corner),
    _height,
  );
}

// What a rail holds: its tabs at the top, and what goes to its foot. Laid out again, it has the glass under it painted again too.
class _RailColumn extends Column {
  const _RailColumn({required this.height, required super.children})
    : super(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
      );

  final _RailHeight height;

  @override
  RenderFlex createRenderObject(BuildContext context) => _RenderRailColumn(
    height,
    mainAxisAlignment: mainAxisAlignment,
    mainAxisSize: mainAxisSize,
    textDirection: getEffectiveTextDirection(context),
  );
}

class _RenderRailColumn extends RenderFlex {
  _RenderRailColumn(
    this._height, {
    super.mainAxisAlignment,
    super.mainAxisSize,
    super.textDirection,
  }) : super(direction: Axis.vertical);

  final _RailHeight _height;

  @override
  void performLayout() {
    super.performLayout();
    final held = getChildrenAsList().fold(
      0.0,
      (sum, child) => sum + child.size.height,
    );
    // Half a point, which a place's own rounding can add, makes no other outline.
    _height.stretched = size.height > held + .5;
  }
}

// Show Sidebar at the start of a strip whose tabs' sidebar is hidden (56 wide, 46 with a Mac's sizes, and as high as a tab, the sidebar's symbol in its middle;
// right to left at the strip's right end). As on the tabs beside it, nothing marks it under a pointer.
class _ShowSidebar extends StatefulWidget {
  const _ShowSidebar({
    required this.onPressed,
    required this.label,
    required this.ink,
    required this.width,
    required this.grown,
  });
  final String label;
  final double width;
  // How large the strip's names are, against their least.
  final double grown;

  final VoidCallback onPressed;
  final Color ink;

  @override
  State<_ShowSidebar> createState() => _ShowSidebarState();
}

class _ShowSidebarState extends State<_ShowSidebar> {
  // Told to the split view, which gives it the keyboard back when its sidebar goes back over the page.
  final _node = FocusNode(debugLabel: 'Show Sidebar');
  StripSource? _source;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final source = StripSource.of(context);
    if (source != _source && _source?.button == _node) _source?.button = null;
    _source = source?..button = _node;
  }

  @override
  void dispose() {
    if (_source?.button == _node) _source?.button = null;
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: widget.onPressed,
    focusNode: _node,
    semanticLabel: widget.label,
    builder: (context, states, _) => Ring(
      shown: states.contains(WidgetState.focused),
      shape: const GlassShape.capsule(),
      child: SizedBox(
        width: widget.width,
        child: Center(
          child: IconTheme.merge(
            data: IconThemeData(size: 24, color: widget.ink),
            child: SidebarGlyph(grown: widget.grown),
          ),
        ),
      ),
    ),
  );
}

// The page's text size, kept for what grows with it inside the bar.
class _PageText extends InheritedWidget {
  const _PageText({required this.scaler, required super.child});

  final TextScaler scaler;

  @override
  bool updateShouldNotify(_PageText old) => old.scaler != scaler;
}
