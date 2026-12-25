import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawButton, RawPalette, RawTabGroupTab, RawWidgetsLocalizations;

import 'bar.dart'
    show SidebarGlyph, SplitBarScope, StripMark, StripSource, StripWords;
import 'built_in_words.dart';
import 'choice.dart';
import 'concentric.dart';
import 'dim.dart' show Tinted, greyed;
import 'faint.dart';
import 'button.dart' show GlassButton;
import 'fields.dart' show GlassSearchField, searchCloseGlyph;
import 'page_follow.dart';
import 'group.dart';
import 'fonts.dart';
import 'glass.dart';
import 'laws.dart';
import 'lens.dart' show LensFeel, LensMotion, LensPane, LensPlaces, LensRoom;
import 'motion.dart';
import 'ring.dart';
import 'run.dart' show Moves;
import 'sizes.dart';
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
    this.controller,
    this.shrinksOnScroll = false,
    this.backOnScrollUp = false,
    this.accessory,
    this.search,
  }) : assert(
         !shrinksOnScroll || controller != null,
         'A bar that shrinks on scroll needs the controller of its page.',
       ),
       _strip = false,
       _rail = false,
       onShowSidebar = null,
       showSidebarLabel = null,
       leading = null,
       trailing = null,
       shape = null;

  /// A strip of names along the top of a wide screen, as on an iPad: each tab as wide as its name, the chosen one in bold. It is 44 points high
  /// and as wide as its names, unless it is given its width. Its names follow the text size from 17 points up to 21, and the strip grows with
  /// them to 49 points high. With a Mac's sizes ([GlassSizes]) it is 36 high, its names 13 points and up to 16.
  ///
  /// Where its tabs don't fit, they come in pages, as an iPad's do: from Previous Page to Next Page the strip is no wider than its screen less
  /// 300 points, and 600 at most; on a screen narrower than 600 it has the room it is given. Next Page goes on from the first tab that had no
  /// room, the last page is filled back from the end, and the page with the chosen tab comes up whenever a tab is chosen or the room changes.
  /// [search] stands at the end of every page, a magnifier chosen as the tab after the last.
  ///
  /// A section of an app's sidebar ([GlassSidebarSection]) is one tab of the strip, named as the section, as an iPad's: chosen, the app shows
  /// the section's first place, and the tab stays chosen while any of its places is.
  ///
  /// ```dart
  /// GlassTabBar.strip(
  ///   index: switch (place) { Place.coast || Place.hills => 2, Place.today => 0, Place.places => 1, Place.search => 3 },
  ///   onChanged: (i) => open([Place.today, Place.places, Place.coast, Place.search][i]),
  ///   tabs: const [GlassTab(label: 'Today'), GlassTab(label: 'Places'), GlassTab(label: 'Collections')],
  ///   search: const GlassSearchTab(),
  /// )
  /// ```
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
    this.search,
  }) : _strip = true,
       _rail = false,
       leading = null,
       trailing = null,
       shape = null,
       controller = null,
       shrinksOnScroll = false,
       backOnScrollUp = false,
       accessory = null;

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
       showSidebarLabel = null,
       controller = null,
       shrinksOnScroll = false,
       backOnScrollUp = false,
       accessory = null,
       search = null;

  /// The tabs, at least two.
  final List<GlassTab> tabs;

  /// The chosen tab.
  final int index;

  /// Called when a finger, a key or a screen reader chooses another tab. The tabs are faint and don't answer when null. Unless [index] follows,
  /// the mark goes back.
  final ValueChanged<int>? onChanged;

  /// Regular or clear glass. Clear glass over photos wants [brightness] dark: white names read over all of them, black ones not over a dark
  /// one.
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

  /// The page over which the bar lies, for [shrinksOnScroll]. The bar only listens: the controller stays the app's, to give each tab's page its
  /// own.
  final ScrollController? controller;

  /// Whether a bar along the bottom gets small as the page of [controller] scrolls down, as [GlassNavigationBar.hidesOnScroll] lets the bar at
  /// the top go. Scrolled down 64 points in one go (by a finger and the fling it throws, a wheel, a trackpad, the keys or the scroll bar), it
  /// shrinks to a circle of the chosen tab at its start, its [accessory] comes down beside it
  /// and the [search] tab stands apart at its end. As Apple Music's, it comes back whole when the page gets to its top at speed: a finger let
  /// go of there moving towards it at 450 points a second or more, or a throw that runs there; scrolled up to the top slowly, it stays small
  /// until a tap of the circle. A wheel, a trackpad's wheel or the keys bring it back at the top as fast as a finger would. It is whole
  /// again too when a finger pulls the page on past its end and when another tab is chosen; with [backOnScrollUp] also as soon as the page is
  /// scrolled back up. Where the page cannot scroll it stays whole; the app moving the page at once leaves it as it is, but at the top. Off
  /// by default, as on iOS.
  final bool shrinksOnScroll;

  // The page it shrinks for.
  ScrollController? get _shrinksFor => shrinksOnScroll ? controller : null;

  /// Whether a bar that [shrinksOnScroll] comes back whole as soon as its page is scrolled back up 16 points, as Apple's documentation has it,
  /// and not only at the top. Off by default, where a [GlassNavigationBar]'s [GlassNavigationBar.backOnScrollUp] is on: the tab bar of
  /// Apple's own apps (Music, on an iPhone) comes back only at the top, while iOS brings its bar at the top back on the way up.
  final bool backOnScrollUp;

  /// What stands on glass of its own over a bar along the bottom, as wide as it, as a player of what is playing: 48 points high, 8 over the
  /// bar. When the bar shrinks it comes down into the bar's row, between the chosen tab and search; [accessoryPlaceOf] tells it where it is, as
  /// it may show less there, and [accessoryInlineOf] how far it has come, to fade what it leaves out while it moves.
  final Widget? accessory;

  /// A search tab at the end of a bar along the bottom. [index] is [tabs]' length while it is chosen.
  final GlassSearchTab? search;

  /// Where the [accessory] of the tab bar that [context] lies in stands: over the bar, or in the row of a bar that has shrunk. It changes
  /// halfway down and halfway back up.
  static GlassAccessoryPlace accessoryPlaceOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Place>()?.place ??
      GlassAccessoryPlace.above;

  /// How far the [accessory] of the tab bar that [context] lies in has come down into the row of a bar that shrinks: 0 over the bar, 1 in its
  /// row. What the accessory shows only over the bar can fade by it while it moves, as Apple's does:
  ///
  /// ```dart
  /// FadeTransition(opacity: ReverseAnimation(GlassTabBar.accessoryInlineOf(context)), child: const Text('Field Notes'))
  /// ```
  static Animation<double> accessoryInlineOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Place>()?.inline ??
      kAlwaysDismissedAnimation;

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
    GlassTab tab,
    bool chosen,
    Color ink,
    double name,
  ) {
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
      !_strip || !(search?.opensField ?? false),
      'A strip\'s search is a tab; GlassSearchTab.field is for a bar along the bottom.',
    );
    assert(
      index >= 0 && index < tabs.length + (search == null ? 0 : 1),
      'The index must be one of a tab.',
    );
    final choose = onChanged;
    // Clear glass is dark for everyone who asks for less transparency or more contrast, and so are the lens and the names on it.
    final shade =
        kind == GlassKind.clear &&
        (GlassScope.reduceTransparencyOf(context) ||
            GlassScope.highContrastOf(context));
    final dark = shade ? Brightness.dark : brightness,
        compact = !_strip && tabs.length <= 3;
    if (_rail) return _buildRail(context, choose, dark);
    if (!_strip && (shrinksOnScroll || accessory != null || search != null)) {
      return _Shrinking(bar: this, dark: dark);
    }
    final glass = Glass(
      kind: kind,
      brightness: brightness,
      tint: tint,
      touch: const GlassTouch.bar(),
      child: _body(context, index, choose, dark),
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

  // What lies on the glass of a bar along the bottom or a strip, the tab [at] on the mark.
  Widget _body(
    BuildContext context,
    int at,
    ValueChanged<int>? choose,
    Brightness? dark, {
    List<GlassTab>? all,
  }) {
    final list = all ?? tabs,
        on = _namesOn(context, dark),
        glassy = dark ?? MediaQuery.platformBrightnessOf(context),
        compact = !_strip && list.length <= 3;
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
    return StripWords(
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
                  builder: (context, night, strong) {
                    final tone = accentTone(context, night, strong),
                        ink = _ink.at(night, strong),
                        mark = _mark(ink, glassy),
                        // The chosen tab greys under what is presented, as an iPhone's does; an iPad's at the top keeps its colour.
                        accent = _chosen(
                          _strip ? tone : greyed(context, tone, Tinted.tab),
                          ink,
                          mark,
                          glassy,
                        );
                    Widget item(BuildContext context, int i, bool chosen) =>
                        _tab(
                          context,
                          list[i],
                          chosen,
                          chosen ? accent : ink,
                          name,
                        );
                    if (!_strip) {
                      return GlassChoice.tabs(
                        count: list.length,
                        chosen: at,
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
                    // On a desktop the split view has one of its own.
                    final show = SplitBarScope.toggleOf(context) == null
                            ? onShowSidebar
                            : null,
                        toggle = (56 * sizes.sign).round() + grow * 1.375,
                        grown = name / least,
                        desk = GlassSizes.isDesktopOf(context),
                        words = DefaultTextStyle.of(context).style;
                    return _Pages(
                      chosen: at,
                      widths: [
                        for (final (i, tab) in tabs.indexed)
                          _nameWidth(
                                tab.label,
                                words.merge(
                                  TextStyle(
                                    fontSize: name,
                                    fontWeight: i == at
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                  ),
                                ),
                                Directionality.of(context),
                              ) +
                              2 * (desk ? 14 : 16),
                      ],
                      fixed:
                          (show == null ? 0 : toggle) +
                          (search == null
                              ? 0
                              : _Pages.search * sizes.sign + grow * 1.25),
                      sign: sizes.sign,
                      grown: grown,
                      ink: ink,
                      toggle: show == null
                          ? null
                          : _ShowSidebar(
                              onPressed: show,
                              label:
                                  showSidebarLabel ??
                                  BuiltInWords.of(context).showSidebar,
                              ink: ink,
                              width: toggle,
                              grown: grown,
                            ),
                      choice: (share, ahead, staying) => GlassChoice.strip(
                        count: tabs.length + (search == null ? 0 : 1),
                        chosen: at,
                        onChosen: choose,
                        // As an iPad's, the chosen tab's mark is gone as soon as its page turns away, and back once it is whole.
                        fill:
                            at < tabs.length && (share(at) < 1 || !staying(at))
                            ? const Color(0x00000000)
                            : mark,
                        tinted: mark != null,
                        brightness: on,
                        semanticLabel: semanticLabel,
                        itemBuilder: (context, i, chosen) => i == tabs.length
                            ? _SearchPlace(
                                label:
                                    search!.label ??
                                    RawWidgetsLocalizations.of(context)
                                        .searchFieldLabel,
                                ink: chosen ? accent : ink,
                                width: _Pages.search * sizes.sign + grow * 1.25,
                                grown: grown * sizes.sign,
                              )
                            : _Share(
                                share: share(i),
                                ahead: ahead(i),
                                child: item(context, i, chosen),
                              ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // How wide [label] is in [style] on one line, at no text scaling (the strip's names have theirs in their size).
  static double _nameWidth(String label, TextStyle style, TextDirection way) {
    final painter = TextPainter(
      text: TextSpan(text: label, style: style),
      textDirection: way,
      maxLines: 1,
      textScaler: TextScaler.noScaling,
    )..layout();
    final width = painter.maxIntrinsicWidth;
    painter.dispose();
    return width;
  }

  // A tab's icon alone, in the chosen tab's colour or not, as in the circles of a bar that has shrunk.
  Widget _chosenIcon(
    BuildContext context,
    Brightness? dark,
    Widget icon, {
    bool chosen = true,
  }) {
    final on = _namesOn(context, dark),
        glassy = dark ?? MediaQuery.platformBrightnessOf(context);
    return MediaQuery.withNoTextScaling(
      child: TonesChange(
        brightness: on,
        builder: (context, night, strong) {
          final ink = _ink.at(night, strong),
              accent = _chosen(
                greyed(context, accentTone(context, night, strong), Tinted.tab),
                ink,
                _mark(ink, glassy),
                glassy,
              );
          final sign = SizedBox.square(
            dimension: 26,
            child: Center(
              child: IconTheme.merge(
                data: IconThemeData(size: 24, color: chosen ? accent : ink),
                child: icon,
              ),
            ),
          );
          // In the accent it reads on what is under the circle as the chosen tab's words do on the bar.
          return chosen ? _Held(dark: night, child: sign) : sign;
        },
      ),
    );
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
        // The chosen tab's mark is as much higher than its place as a tab bar's is wider than its 86, in whole points: the rail keeps
        // whole points, and the chosen words in the lens stay sharp.
        overlap = (place * GlassChoice.overlap / _least)
            .roundToDouble(),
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
          : GlassShape.rounded((place + overlap) / 2 + 4),
      asked: shape,
      builder: (context, shape, height) => Glass(
        kind: kind,
        brightness: brightness,
        tint: tint,
        touch: const GlassTouch.bar(),
        shape: shape,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: SizedBox(
            width: width,
            child: TonesChange(
              brightness: on,
              builder: (context, night, strong) {
                final ink = GlassTabBar._ink.at(night, strong),
                    mark = _mark(ink, glassy),
                    // The chosen tab greys under what is presented, as on the other bars.
                    accent = _chosen(
                      greyed(
                        context,
                        accentTone(context, night, strong),
                        Tinted.tab,
                      ),
                      ink,
                      mark,
                      glassy,
                    );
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
                  height: tabs.length * place + overlap,
                  child: Faint(
                    off: choose == null,
                    child: _PageText(
                      scaler: scaler,
                      child: MediaQuery.withNoTextScaling(
                        child: GlassChoice.rail(
                          grows: size.place / _railTouch.place,
                          overlap: overlap,
                          count: tabs.length,
                          chosen: index,
                          onChosen: choose,
                          fill: mark,
                          tinted: mark != null,
                          brightness: on,
                          semanticLabel: semanticLabel,
                          itemBuilder: (context, i, chosen) =>
                              item(context, i, chosen, chosen ? accent : ink),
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
  const _RailShape({
    required this.own,
    required this.asked,
    required this.builder,
  });

  // The rail's own outline, and the app's.
  final GlassShape own;
  final GlassShape? asked;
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
  Widget build(BuildContext context) {
    final own = _RailOutline(widget.own, _height, Sizes.of(context).corner);
    return placedGlass(
      context,
      widget.asked ?? own,
      without: own,
      builder: (shape) => widget.builder(context, shape, _height),
    );
  }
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

// Show Sidebar at the start of a strip whose tabs' sidebar is hidden (56 wide, 46 with a Mac's sizes, and as high as a tab, the sidebar's
// symbol in its middle; right to left at the strip's right end). As on the tabs beside it, nothing marks it under a pointer.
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
            // As an iPad's on its strip: 19.5 by 15.5, smaller than a bar's.
            child: SidebarGlyph(grown: widget.grown * .78),
          ),
        ),
      ),
    ),
  );
}

// A strip's tabs in pages, as an iPad's tab bar: from Previous Page to Next Page no wider than its room, and on a screen from 600 points on no
// wider than that less 300 and 600 at most (iPadOS 27.2: 744 points wide fits 425 and not 479, 834 fits 497.5 and not 540.5, 1,133 and 1,210
// fit 587 and not 615.5). Show Sidebar and search stand on every page. The next page begins with the first tab that had no room, the last is
// filled back from the end, and the page follows the chosen tab whenever one is chosen or the room changes. Paging, the tabs go to nothing at
// the row's ends and come out of them, the glass growing and shrinking to the page: a spring with no bounce of about a quarter of a second, as
// Apple's; with less motion at once.
class _Pages extends StatefulWidget {
  const _Pages({
    required this.chosen,
    required this.widths,
    required this.fixed,
    required this.sign,
    required this.grown,
    required this.ink,
    required this.toggle,
    required this.choice,
  });

  // A search place's width with names of 17, and a page button's (Apple's 48.5 and 26.5), and the gap beside a page button.
  static const search = 48.5, button = 26.5, gap = 4.0;

  final int chosen;

  // The tabs' widths at rest, search not among them.
  final List<double> widths;

  // What every page has: Show Sidebar and search.
  final double fixed;

  final double sign, grown;
  final Color ink;
  final Widget? toggle;

  // The row of tabs, each as wide as its share, whether it goes or comes at the row's start, and whether it is on the page the row goes to.
  final Widget Function(
    double Function(int) share,
    bool Function(int) ahead,
    bool Function(int) staying,
  )
  choice;

  @override
  State<_Pages> createState() => _PagesState();
}

typedef _Page = ({int from, int to});

class _PagesState extends State<_Pages> with SingleTickerProviderStateMixin {
  // A spring with no bounce: Friends' 145 points on Apple's next page went 46 % of the way in 50 ms, 80 % in 117 and 96 % in 183.
  static const _spring = SpringDescription(
    mass: 1,
    stiffness: 655,
    damping: 51.2,
  );
  late final _move = AnimationController.unbounded(vsync: this, value: 1);
  _Page? _page;
  final _back = <int>[];
  // Each tab's share of its width, and Previous Page's and Next Page's, before and after the move.
  List<double> _was = const [], _now = const [];
  int _wasFrom = 0;
  List<double>? _widths;
  double? _most;
  int? _chosen;

  @override
  void dispose() {
    _move.dispose();
    super.dispose();
  }

  int get _count => widget.widths.length;

  double get _chevron => _Pages.button * widget.sign + _Pages.gap;

  bool _fits(int from, int to, {required bool next}) {
    var width =
        widget.fixed + (from > 0 ? _chevron : 0) + (next ? _chevron : 0);
    for (var i = from; i <= to; i++) {
      width += widget.widths[i];
    }
    return width <= _most! + .01;
  }

  // The page that begins at [from]: as many tabs as fit beside Next Page, or the last page once the rest fit without it.
  _Page _forward(int from) {
    if (_fits(from, _count - 1, next: false)) return _last();
    var to = from;
    while (to + 2 < _count && _fits(from, to + 1, next: true)) {
      to++;
    }
    return (from: from, to: to);
  }

  // The last page, filled back from the end.
  _Page _last() {
    var from = _count - 1;
    while (from > 0 && _fits(from - 1, _count - 1, next: false)) {
      from--;
    }
    return (from: from, to: _count - 1);
  }

  // The page the tab [at] is on, counting from the first.
  _Page _holding(int at) {
    var page = _forward(0);
    _back.clear();
    while (at > page.to) {
      _back.add(page.from);
      page = _forward(page.to + 1);
    }
    return page;
  }

  List<double> _shares(_Page page) => [
    for (var i = 0; i < _count; i++) i >= page.from && i <= page.to ? 1 : 0,
    page.from > 0 ? 1 : 0,
    page.to < _count - 1 ? 1 : 0,
  ];

  // The shares as they are now, on the way.
  List<double> _at() {
    // A spring ends within a hair of its end: at rest the shares are whole.
    final t = _move.isAnimating ? _move.value : 1.0;
    return [
      for (var i = 0; i < _now.length; i++)
        i < _was.length ? _was[i] + (_now[i] - _was[i]) * t : _now[i],
    ];
  }

  void _go(_Page page, {required bool moves}) {
    final was = _page;
    _page = page;
    if (was == null || !moves || Moves.of(context) == Moves.none) {
      _was = _now = _shares(page);
      _wasFrom = page.from;
      _move.value = 1;
      return;
    }
    _was = _at();
    _wasFrom = was.from;
    _now = _shares(page);
    _move.animateWith(SpringSimulation(_spring, 0, 1, 0));
  }

  void _next() {
    final page = _page!;
    if (page.to >= _count - 1) return;
    setState(() {
      _back.add(page.from);
      _go(_forward(page.to + 1), moves: true);
    });
  }

  void _previous() {
    final page = _page!;
    if (page.from == 0) return;
    setState(() {
      final from = _back.isEmpty ? 0 : _back.removeLast();
      _go(_forward(from), moves: true);
    });
  }

  // Keeps the page right for the tabs, the room and the chosen tab: as it was where it still fits and holds the chosen tab, else the one that
  // holds it.
  void _follow(double space) {
    // As an iPad's: the tabs between the chevrons within 300 less than the window and 600 at most. In a compact width an iPad has its bar
    // along the bottom instead; a strip an app keeps there is as wide as its names, in pages only where they don't fit its room. Its places
    // are never squeezed.
    final wide = MediaQuery.sizeOf(context).width,
        widths = widget.widths,
        most = math.min(
          wide < 600 ? double.infinity : math.min(wide - 300, 600.0),
          space,
        ),
        chosen = widget.chosen,
        room = !listEquals(widths, _widths) || most != _most,
        chose = chosen != _chosen;
    if (_page != null && !room && !chose) return;
    _widths = widths;
    _most = most;
    _chosen = chosen;
    final page = _page,
        shown = page == null || room ? null : page,
        searched = chosen >= _count;
    if (shown != null &&
        (searched || (chosen >= shown.from && chosen <= shown.to))) {
      return;
    }
    // Search is on every page: it keeps the one shown.
    final keep = page == null ? null : _forward(page.from);
    _go(
      searched
          ? keep ?? _forward(0)
          : keep != null && chosen >= keep.from && chosen <= keep.to
          ? keep
          : _holding(chosen),
      moves: chose && !room,
    );
  }

  @override
  Widget build(BuildContext context) {
    Fonts.follow(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        _follow(constraints.maxWidth);
        return _row(context);
      },
    );
  }

  Widget _row(BuildContext context) {
    return AnimatedBuilder(
      animation: _move,
      builder: (context, _) {
        final shares = _at(), page = _page!;
        final start = math.max(_wasFrom, page.from);
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _pageButton(context, next: false, share: shares[_count]),
            ?widget.toggle,
            Flexible(
              child: widget.choice(
                (i) => shares[i],
                (i) => i < start,
                (i) => _now[i] >= 1,
              ),
            ),
            _pageButton(context, next: true, share: shares[_count + 1]),
          ],
        );
      },
    );
  }

  Widget _pageButton(
    BuildContext context, {
    required bool next,
    required double share,
  }) {
    if (share <= 0) return const SizedBox.shrink();
    final words = RawWidgetsLocalizations.of(context),
        width = _Pages.button * widget.sign;
    final button = RawButton(
      onPressed: next ? _next : _previous,
      semanticLabel: next ? words.nextPageTooltip : words.previousPageTooltip,
      builder: (context, states, _) => Ring(
        shown: states.contains(WidgetState.focused),
        shape: const GlassShape.capsule(),
        // The gap beside it is its own: a press there turns the page too.
        child: SizedBox(
          width: width + _Pages.gap,
          height: double.infinity,
          child: CustomPaint(
            painter: _PageChevron(
              widget.ink,
              next: next,
              rtl: Directionality.of(context) == TextDirection.rtl,
              scale: widget.grown * widget.sign,
              gap: _Pages.gap,
            ),
          ),
        ),
      ),
    );
    return _Share(
      share: share,
      ahead: !next,
      child: share < 1
          ? ExcludeFocus(child: ExcludeSemantics(child: button))
          : button,
    );
  }
}

// A page button's chevron, as Apple's 9 by 15 points, its middle 9 points from the side the tabs are on; pointing to the end of the
// reading for Next Page.
class _PageChevron extends CustomPainter {
  const _PageChevron(
    this.color, {
    required this.next,
    required this.rtl,
    required this.scale,
    required this.gap,
  });

  final Color color;
  final bool next, rtl;
  final double scale;

  // The room between it and the tabs, which is the button's too.
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    // Pointing right: Next Page left to right, Previous Page right to left.
    final right = next != rtl,
        inner = right ? gap + 9 * scale : size.width - gap - 9 * scale,
        c = Offset(inner, size.height / 2),
        w = 3.5 * scale,
        h = 6.5 * scale,
        s = right ? 1.0 : -1.0;
    canvas.drawPath(
      Path()
        ..moveTo(c.dx - s * w, c.dy - h)
        ..lineTo(c.dx + s * w, c.dy)
        ..lineTo(c.dx - s * w, c.dy + h),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2 * scale
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_PageChevron old) =>
      old.color != color ||
      old.next != next ||
      old.rtl != rtl ||
      old.scale != scale ||
      old.gap != gap;
}

// Search at the end of a strip's every page: a magnifier, as Apple's 16.5 points across.
class _SearchPlace extends StatelessWidget {
  const _SearchPlace({
    required this.label,
    required this.ink,
    required this.width,
    required this.grown,
  });

  final String label;
  final Color ink;
  final double width, grown;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    child: SizedBox(
      width: width,
      child: Center(
        child: SizedBox.square(
          dimension: 19.6 * grown,
          child: CustomPaint(painter: _LensGlyph(ink, line: .089)),
        ),
      ),
    ),
  );
}

// A place of a strip's row [share] as wide as what is on it, which keeps its own width and is cut off at the side it goes to or comes from,
// fading as it goes: at the row's start where [ahead], else at its end. Out of the screen reader's and the keys' way while it is not whole.
class _Share extends StatelessWidget {
  const _Share({required this.share, required this.ahead, required this.child});

  final double share;
  final bool ahead;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (share >= 1) return child;
    return ExcludeFocus(
      child: ExcludeSemantics(
        child: IgnorePointer(
          // A tab on no page shown is offstage: laid out, never drawn, and not there for what looks for the parts on screen.
          child: Offstage(
            offstage: share <= 0,
            child: _Cut(share: share, ahead: ahead, child: child),
          ),
        ),
      ),
    );
  }
}

class _Cut extends SingleChildRenderObjectWidget {
  const _Cut({required this.share, required this.ahead, super.child});

  final double share;
  final bool ahead;

  @override
  _RenderCut createRenderObject(BuildContext context) =>
      _RenderCut(share, ahead, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderCut renderObject) =>
      renderObject
        ..share = share
        ..ahead = ahead
        ..way = Directionality.of(context);
}

class _RenderCut extends RenderProxyBox {
  _RenderCut(this._share, this._ahead, this._way);

  double _share;
  set share(double value) {
    if (value == _share) return;
    _share = value;
    markNeedsLayout();
  }

  bool _ahead;
  set ahead(bool value) {
    if (value == _ahead) return;
    _ahead = value;
    markNeedsLayout();
  }

  TextDirection _way;
  set way(TextDirection value) {
    if (value == _way) return;
    _way = value;
    markNeedsLayout();
  }

  final _clip = LayerHandle<ClipRectLayer>();
  final _fade = LayerHandle<OpacityLayer>();
  double _shift = 0;

  @override
  double computeMinIntrinsicWidth(double height) =>
      (child?.getMaxIntrinsicWidth(height) ?? 0) * _share;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      (child?.getMaxIntrinsicWidth(height) ?? 0) * _share;

  BoxConstraints _whole(BoxConstraints constraints) {
    // Where even a whole place has no room (a tab wider than its page), it is laid out in the room it has, its words getting smaller.
    final room = _share > 0 ? constraints.maxWidth / _share : double.infinity,
        width = math.min(
          child!.getMaxIntrinsicWidth(constraints.maxHeight),
          room,
        );
    return BoxConstraints(
      minWidth: width,
      maxWidth: width,
      minHeight: constraints.minHeight,
      maxHeight: constraints.maxHeight,
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    if (child == null) return constraints.smallest;
    final whole = child!.getDryLayout(_whole(constraints));
    return constraints.constrain(Size(whole.width * _share, whole.height));
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(_whole(constraints), parentUsesSize: true);
    size = constraints.constrain(
      Size(child.size.width * _share, child.size.height),
    );
    // Its end lies on the place's end where it goes at the row's start, as the row moves past it.
    final atEnd = _ahead != (_way == TextDirection.rtl);
    _shift = atEnd ? size.width - child.size.width : 0;
  }

  // Composited from the start: what is on a place (its words on layers of their own) is cut and faded with it.
  @override
  bool get alwaysNeedsCompositing => true;

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null || _share <= 0) {
      _clip.layer = null;
      _fade.layer = null;
      return;
    }
    _clip.layer = context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      (context, offset) {
        _fade.layer = context.pushOpacity(
          offset,
          (_share * 255).round(),
          (context, offset) =>
              context.paintChild(child, offset + Offset(_shift, 0)),
          oldLayer: _fade.layer,
        );
      },
      oldLayer: _clip.layer,
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) =>
      transform.translateByDouble(_shift, 0, 0, 1);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      false;

  @override
  void dispose() {
    _clip.layer = null;
    _fade.layer = null;
    super.dispose();
  }
}

// The page's text size, kept for what grows with it inside the bar.
class _PageText extends InheritedWidget {
  const _PageText({required this.scaler, required super.child});

  final TextScaler scaler;

  @override
  bool updateShouldNotify(_PageText old) => old.scaler != scaler;
}

/// Where the [GlassTabBar.accessory] stands.
enum GlassAccessoryPlace {
  /// Over the whole bar, as wide as the bar and its search button.
  above,

  /// In the row of a bar that has shrunk, between the chosen tab and search: as high as the tab's circle, and narrower.
  inline,
}

/// The search tab of a [GlassTabBar] along the bottom, chosen as the tab after the last of its tabs.
///
/// As Apple Music's, it is the last tab of the whole bar and stands apart as a round button at the bar's end once the bar has shrunk; chosen,
/// the app shows its search page. [GlassSearchTab.field] opens a search field in the bar instead.
@immutable
class GlassSearchTab {
  /// Search as the last tab of the bar.
  const GlassSearchTab({this.label})
    : opensField = false,
      controller = null,
      focusNode = null,
      hintText = null,
      onChanged = null,
      onSubmitted = null;

  /// Search in the bar: a round button of its own at the bar's end, which opens into a search field with the keyboard when chosen, the tabs
  /// folding into the circle of the tab chosen before. Its round Close button, or a tap on that circle, goes back to that tab.
  const GlassSearchTab.field({
    this.label,
    this.controller,
    this.focusNode,
    this.hintText,
    this.onChanged,
    this.onSubmitted,
  }) : opensField = true;

  /// What the tab is called, and what a screen reader calls its button; "Search", in the app's language, when null.
  final String? label;

  /// Whether it opens a search field in the bar, as one made by [GlassSearchTab.field] does.
  final bool opensField;

  /// The words searched for in the field; the field keeps its own when null.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Shown in the field while it is empty; "Search", in the app's language, when null.
  final String? hintText;

  /// Called on every change of the words in the field.
  final ValueChanged<String>? onChanged;

  /// Called by the keyboard's search key.
  final ValueChanged<String>? onSubmitted;
}

// Where the accessory stands, for what is on it, and how far it has come down into the row.
class _Place extends InheritedWidget {
  const _Place({
    required this.place,
    required this.inline,
    required super.child,
  });

  final GlassAccessoryPlace place;
  final Animation<double> inline;

  @override
  bool updateShouldNotify(_Place old) =>
      old.place != place || old.inline != inline;
}

// How far the accessory has come down into the row: it goes once the tabs have made room, and goes back up over the bar as search opens,
// as fast as the field widens into its place.
class _Into extends CompoundAnimation<double> {
  _Into(Animation<double> shrunk, Animation<double> open)
    : super(first: shrunk, next: open);

  @override
  double get value =>
      _Places.after.transform(first.value) *
      (1 - _Places.early.transform(next.value));
}

enum _Piece { tabs, search, accessory }

// A bar along the bottom that shrinks while its page scrolls, with an accessory over it and a search button at its end. One set of glass
// through every state: only where the pieces lie changes, so nothing on them is built again and the page under them is not painted again.
class _Shrinking extends StatefulWidget {
  const _Shrinking({required this.bar, required this.dark});

  final GlassTabBar bar;
  final Brightness? dark;

  @override
  State<_Shrinking> createState() => _ShrinkingState();
}

class _ShrinkingState extends State<_Shrinking> with TickerProviderStateMixin {
  // Apple's: 0.24 s to shrink, 0.18 to come back.
  static const _goes = Duration(milliseconds: 240),
      _comes = Duration(milliseconds: 180);

  // Shrinks after 64 points down in one go (Apple's: after 60 not yet, after 70 always, at any speed); back after 16 up where asked. The
  // rest of the rules are PageFollow's.
  static const _down = 64.0, _up = 16.0;

  late final _shrunk = AnimationController(
    vsync: this,
    duration: _goes,
    reverseDuration: _comes,
  );
  late final _open = AnimationController(
    vsync: this,
    duration: _goes,
    reverseDuration: _comes,
    value: _searching ? 1 : 0,
  );
  // The tabs fold and search opens in the first three quarters; the accessory comes down in the last two thirds, once the tabs have made
  // room, and goes back up first.
  late final _o = CurvedAnimation(parent: _open, curve: _Places.early),
      _fold = CurvedAnimation(
        parent: AnimationMax<double>(_shrunk, _open),
        curve: _Places.early,
      );
  late final _tabsSeen = CurvedAnimation(
        parent: ReverseAnimation(_fold),
        curve: const Interval(.5, 1),
      ),
      _circleSeen = CurvedAnimation(
        parent: _fold,
        curve: const Interval(.35, 1),
      );
  late final _lensSize = Tween(begin: 1.0, end: 20 / 24).animate(_o);
  late final _into = _Into(_shrunk, _open);
  late final _crossSeen = CurvedAnimation(
    parent: _open,
    curve: const Interval(.5, 1),
  );
  bool _inline = false;

  // The tab chosen before search.
  late int _last = _bar.index < _bar.tabs.length ? _bar.index : 0;
  bool _small = false;

  // The page followed.
  late final _page = PageFollow(away: _shrink, back: _grow)..down = _down;

  // The keys on the tabs, on the small bar's circle and on search apart from it.
  final _onTabs = FocusNode(debugLabel: 'Tabs'),
      _onCircle = FocusNode(debugLabel: 'Tabs, small'),
      _onSearch = FocusNode(debugLabel: 'Search, small');

  GlassTabBar get _bar => widget.bar;
  bool get _searchChosen =>
      _bar.search != null && _bar.index == _bar.tabs.length;
  // Search opened into a field in the bar.
  bool get _searching => _searchChosen && _bar.search!.opensField;
  // Search as the bar's last tab.
  bool get _inBar => _bar.search != null && !_bar.search!.opensField;

  @override
  void initState() {
    super.initState();
    _shrunk.addStatusListener(_settled);
    _open.addStatusListener(_settled);
    _into.addListener(_halfway);
    _page
      ..up = _bar.backOnScrollUp ? _up : null
      ..paused = _searching
      ..follow(_bar._shrinksFor);
  }

  @override
  void didUpdateWidget(_Shrinking old) {
    super.didUpdateWidget(old);
    _page
      ..up = _bar.backOnScrollUp ? _up : null
      ..paused = _searching;
    if (old.bar._shrinksFor != _bar._shrinksFor) {
      _page.follow(_bar._shrinksFor);
    }
    if (old.bar.index != _bar.index) {
      if (_bar.index < _bar.tabs.length) _last = _bar.index;
      // Another tab has the bar whole; search that opens into a field opens from the bar as it is, the tabs' circle staying where it is.
      if (!_searching) _grow();
      _go(_open, forward: _searching);
    }
  }

  @override
  void dispose() {
    _page.dispose();
    _into.removeListener(_halfway);
    for (final a in [_tabsSeen, _circleSeen, _crossSeen, _o, _fold]) {
      a.dispose();
    }
    for (final n in [_onTabs, _onCircle, _onSearch]) {
      n.dispose();
    }
    _shrunk.dispose();
    _open.dispose();
    super.dispose();
  }

  // Whether the bar is as it is at the top of the page: its circle and search apart from it are gone.
  bool get _whole => !_small && _shrunk.isDismissed;

  void _settled(AnimationStatus _) {
    // The keys go on from the circle to the chosen tab.
    if (_whole &&
        _open.isDismissed &&
        (_onCircle.hasFocus || (_inBar && _onSearch.hasFocus))) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        for (final tab in _onTabs.traversalDescendants) {
          final place = tab.context
              ?.findAncestorWidgetOfExactType<RawTabGroupTab<int>>()
              ?.value;
          if (place == _bar.index) return tab.requestFocus();
        }
      });
    }
    setState(() {});
  }

  // The accessory is told it stands in the row once it is halfway there.
  void _halfway() {
    final inline = _into.value >= .5;
    if (inline != _inline) setState(() => _inline = inline);
  }

  void _go(AnimationController c, {required bool forward}) {
    if (Moves.of(context) == Moves.none) {
      c.value = forward ? 1 : 0;
    } else if (forward) {
      c.forward();
    } else {
      c.reverse();
    }
  }

  void _shrink() {
    // It stays while the keys are on a tab.
    if (_small || _searching || _onTabs.hasFocus) return;
    setState(() => _small = true);
    _go(_shrunk, forward: true);
  }

  void _grow() {
    if (!_small) return;
    // Whatever the page still does counts from here: a fling still going does not shrink it again at once.
    _page.restart();
    setState(() => _small = false);
    _go(_shrunk, forward: false);
  }

  @override
  Widget build(BuildContext context) {
    final bar = _bar,
        choose = bar.onChanged,
        rtl = Directionality.of(context) == TextDirection.rtl,
        shown = bar.index < bar.tabs.length ? bar.index : _last;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
                constraints.maxWidth -
                (bar.search == null || _inBar ? 0 : _Places.bar + _Places.gap),
            n = bar.tabs.length + (_inBar ? 1 : 0),
            place = rtl ? n - 1 - shown : shown;
        // One group: where pieces cross on their way, their glass runs together, as Apple's does.
        return RepaintBoundary(
          child: GlassGroup.melting(
            melt: 4,
            child: CustomMultiChildLayout(
              delegate: _Places(
                _shrunk,
                _open,
                _into,
                accessory: bar.accessory != null,
                search: bar.search != null,
                inBar: _inBar,
                rtl: rtl,
              ),
              children: [
                if (bar.accessory != null)
                  LayoutId(id: _Piece.accessory, child: _accessory()),
                LayoutId(
                  id: _Piece.tabs,
                  child: _tabs(
                    context,
                    shown,
                    choose,
                    width,
                    4 + (place + .5) * (width - 8) / n,
                  ),
                ),
                if (bar.search != null)
                  LayoutId(
                    id: _Piece.search,
                    child: _inBar
                        ? _searchCircle(context, choose)
                        : _search(context, choose),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _tabs(
    BuildContext context,
    int shown,
    ValueChanged<int>? choose,
    double width,
    double centre,
  ) {
    final bar = _bar,
        whole = _whole && _open.isDismissed,
        icon = bar.tabs[shown].icon;
    return Glass(
      kind: bar.kind,
      brightness: bar.brightness,
      tint: bar.tint,
      touch: const GlassTouch.bar(),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_Places.bar / 2),
        child: Stack(
          fit: StackFit.expand,
          children: [
            FadeTransition(
              opacity: _tabsSeen,
              child: _reached(
                _onTabs,
                when: whole,
                child: CustomSingleChildLayout(
                  delegate: _Folding(_fold, width, centre),
                  child: _inBar
                      ? bar._body(
                          context,
                          bar.index,
                          choose,
                          widget.dark,
                          all: [...bar.tabs, _searchTab(context)],
                        )
                      : bar._body(context, shown, choose, widget.dark),
                ),
              ),
            ),
            FadeTransition(
              opacity: _circleSeen,
              child: _reached(
                _onCircle,
                when: !whole,
                child: RawButton(
                  onPressed: choose == null
                      ? null
                      : _searching
                      ? () => choose(_last)
                      : _grow,
                  semanticLabel: bar.tabs[shown].label,
                  builder: (context, states, _) => Ring(
                    shown: states.contains(WidgetState.focused),
                    shape: const GlassShape.capsule(),
                    child: Center(
                      child: icon == null
                          ? const SizedBox.shrink()
                          // With search chosen, the tab chosen before keeps its place uncoloured.
                          : bar._chosenIcon(
                              context,
                              widget.dark,
                              icon,
                              chosen: !_searchChosen,
                            ),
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

  // A part of the bar that a pointer, the keys and a screen reader find only [when] it shows.
  Widget _reached(FocusNode on, {required bool when, required Widget child}) =>
      Focus(
        focusNode: on,
        canRequestFocus: false,
        skipTraversal: true,
        includeSemantics: false,
        descendantsAreFocusable: when,
        child: IgnorePointer(
          ignoring: !when,
          child: ExcludeSemantics(excluding: !when, child: child),
        ),
      );

  Widget _search(BuildContext context, ValueChanged<int>? choose) {
    final bar = _bar,
        search = bar.search!,
        close = choose == null ? null : () => choose(_last);
    // Opened, the button is the field: the field's own glass takes its place where it lies, with the keyboard, its round button out.
    if (_searching && _open.isCompleted) {
      return GlassSearchField(
        controller: search.controller,
        focusNode: search.focusNode,
        hintText: search.hintText,
        onChanged: search.onChanged,
        onSubmitted: search.onSubmitted,
        onClose: close,
        autofocus: true,
        kind: bar.kind,
        brightness: bar.brightness,
        opened: true,
      );
    }
    // On the way the field's round button comes out of its end while it widens, as the field's own does (12 apart), so that both are there
    // together; it is there only on the way, under the field's end at first.
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: _searchButton(context, choose)),
        if (close != null && !_open.isDismissed)
          AnimatedBuilder(
            animation: _o,
            builder: (context, child) => SizedBox(
              width: _o.value * (_Places.row + 12),
              child: OverflowBox(
                alignment: AlignmentDirectional.centerEnd,
                minWidth: _Places.row + 12,
                maxWidth: _Places.row + 12,
                child: child,
              ),
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 12),
              child: GlassButton.round(
                onPressed: close,
                diameter: _Places.row,
                kind: bar.kind,
                brightness: bar.brightness,
                semanticLabel: RawWidgetsLocalizations.of(context)
                    .closeButtonLabel,
                // Its cross shows once it is out of the field.
                icon: Builder(
                  builder: (context) => FadeTransition(
                    opacity: _crossSeen,
                    child: searchCloseGlyph(
                      IconTheme.of(context).color ?? const Color(0xFF000000),
                      24,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  GlassTab _searchTab(BuildContext context) => GlassTab(
    label:
        _bar.search!.label ??
        RawWidgetsLocalizations.of(context).searchFieldLabel,
    icon: const _LensIcon(),
  );

  // Search as the bar's last tab: shrunk, it stands apart as a circle at the bar's end, its lens in the chosen tab's colour while it is
  // chosen. Whole, the circle is the end of the bar, empty, and the bar's own search tab takes the touch.
  Widget _searchCircle(BuildContext context, ValueChanged<int>? choose) {
    final bar = _bar, tab = _searchTab(context);
    return _reached(
      _onSearch,
      when: !_whole,
      child: Glass(
        kind: bar.kind,
        brightness: bar.brightness,
        tint: bar.tint,
        touch: const GlassTouch.bar(),
        child: RawButton(
          onPressed: choose == null ? null : () => choose(bar.tabs.length),
          semanticLabel: tab.label,
          builder: (context, states, _) => Ring(
            shown: states.contains(WidgetState.focused),
            shape: const GlassShape.capsule(),
            child: FadeTransition(
              opacity: _circleSeen,
              child: Center(
                child: bar._chosenIcon(
                  context,
                  widget.dark,
                  tab.icon!,
                  chosen: _searchChosen,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _searchButton(BuildContext context, ValueChanged<int>? choose) {
    final bar = _bar, search = bar.search!;
    return Glass(
      kind: bar.kind,
      brightness: bar.brightness,
      tint: bar.tint,
      touch: const GlassTouch.bar(),
      child: RawButton(
        onPressed: choose == null ? null : () => choose(bar.tabs.length),
        semanticLabel:
            search.label ??
            RawWidgetsLocalizations.of(context).searchFieldLabel,
        builder: (context, states, _) => Ring(
          shown: states.contains(WidgetState.focused),
          shape: const GlassShape.capsule(),
          child: AlignTransition(
            alignment: AlignmentTween(
              begin: Alignment.center,
              end: Directionality.of(context) == TextDirection.rtl
                  ? Alignment.centerRight
                  : Alignment.centerLeft,
            ).animate(_o),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: ScaleTransition(
                scale: _lensSize,
                alignment: AlignmentDirectional.centerStart.resolve(
                  Directionality.of(context),
                ),
                child: TonesChange(
                  brightness: bar._namesOn(context, widget.dark),
                  builder: (context, night, strong) => SizedBox.square(
                    dimension: 24,
                    child: CustomPaint(
                      painter: _LensGlyph(GlassTabBar._ink.at(night, strong)),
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

  Widget _accessory() {
    final bar = _bar;
    final place = _inline
        ? GlassAccessoryPlace.inline
        : GlassAccessoryPlace.above;
    return Glass(
      kind: bar.kind,
      brightness: bar.brightness,
      tint: bar.tint,
      touch: const GlassTouch.bar(),
      child: _Place(place: place, inline: _into, child: bar.accessory!),
    );
  }
}

// Where the pieces lie: whole, a bar of tabs with search beside it and the accessory over both; shrunk, three pieces 48 high in one row,
// 7 in from the bar's ends and foot, 14 apart (Apple's on a 402-point phone: the circle at 28, the accessory 222 wide, search at 326). Search
// open, its button becomes a field from the tabs' circle to the bar's end. Search as the bar's last tab is the end of the bar while whole.
class _Places extends MultiChildLayoutDelegate {
  _Places(
    this.shrunk,
    this.open,
    this.into, {
    required this.accessory,
    required this.search,
    required this.inBar,
    required this.rtl,
  }) : super(relayout: Listenable.merge([shrunk, open]));

  final Animation<double> shrunk, open, into;
  final bool accessory, search, inBar, rtl;

  static const bar = 62.0, gap = 8.0, row = 48.0, inset = 7.0, apart = 14.0;
  static const early = Interval(0, .75, curve: Curves.easeInOut),
      after = Interval(.35, 1, curve: Curves.easeInOut);

  static double heightOf({required bool accessory}) =>
      (accessory ? row + gap : 0) + bar;

  @override
  Size getSize(BoxConstraints constraints) => Size(
    constraints.maxWidth,
    constraints.constrainHeight(heightOf(accessory: accessory)),
  );

  @override
  void performLayout(Size size) {
    final w = size.width,
        top = accessory ? row + gap : 0.0,
        t = shrunk.value,
        o = open.value,
        fold = early.transform(math.max(t, o)),
        small = early.transform(t),
        wide = early.transform(o),
        down = into.value;
    void lay(_Piece piece, Rect r) {
      layoutChild(piece, BoxConstraints.tight(r.size));
      positionChild(piece, rtl ? Offset(w - r.right, r.top) : r.topLeft);
    }

    final circle = Rect.fromLTWH(inset, top + inset, row, row),
        tabs = Rect.fromLTWH(
          0,
          top,
          w - (search && !inBar ? bar + gap : 0),
          bar,
        );
    lay(_Piece.tabs, Rect.lerp(tabs, circle, fold)!);
    final rowEnd = search ? w - inset - row - apart : w - inset;
    if (search) {
      final whole = Rect.fromLTWH(w - bar, top, bar, bar),
          shrunkSearch = Rect.fromLTWH(w - inset - row, top + inset, row, row),
          field = Rect.fromLTRB(
            circle.right + apart,
            top + inset,
            w - inset,
            top + inset + row,
          );
      lay(
        _Piece.search,
        Rect.lerp(Rect.lerp(whole, shrunkSearch, small)!, field, wide)!,
      );
    }
    if (accessory) {
      final over = Rect.fromLTWH(0, 0, w, row),
          inline = Rect.fromLTRB(
            circle.right + apart,
            top + inset,
            rowEnd,
            top + inset + row,
          );
      lay(_Piece.accessory, Rect.lerp(over, inline, down)!);
    }
  }

  @override
  bool shouldRelayout(_Places old) =>
      old.shrunk != shrunk ||
      old.open != open ||
      old.into != into ||
      old.accessory != accessory ||
      old.search != search ||
      old.inBar != inBar ||
      old.rtl != rtl;
}

// The tabs laid out as on the whole bar while their glass folds into the circle, the chosen one going to the circle's middle.
class _Folding extends SingleChildLayoutDelegate {
  _Folding(this.fold, this.width, this.centre) : super(relayout: fold);

  final Animation<double> fold;
  final double width, centre;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.tight(Size(width, _Places.bar));

  @override
  Offset getPositionForChild(Size size, Size childSize) => Offset(
    (size.width / 2 - centre) * fold.value,
    (size.height - _Places.bar) / 2,
  );

  @override
  bool shouldRelayout(_Folding old) =>
      old.fold != fold || old.width != width || old.centre != centre;
}

// A sign in the accent on a circle's own glass, held against the page under it: 3:1, as for a symbol, by day and night (the words of the
// chosen tab on the whole bar hold [chosenHold]). Drawn by a lens that shows nothing of its own.
const _signHold = 3.0;

class _Held extends StatefulWidget {
  const _Held({required this.dark, required this.child});

  final double dark;
  final Widget child;

  @override
  State<_Held> createState() => _HeldState();
}

class _HeldState extends State<_Held> with SingleTickerProviderStateMixin {
  late final _motion = LensMotion(this);

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LensPlaces(
    motion: _motion,
    place: () => 0,
    make: (size) => LensRoom(
      size: size,
      rest: size,
      margin: 0,
      pitch: size.width,
      count: 1,
      feel: const LensFeel.flat(),
      rtl: false,
    ),
    child: LensPane(
      motion: _motion,
      fill: null,
      contrast: heldInTint(context, _signHold),
      dark: widget.dark,
      dpr: MediaQuery.devicePixelRatioOf(context),
      only: true,
      child: widget.child,
    ),
  );
}

// The lens of a search tab, in the colour of the icons around it.
class _LensIcon extends StatelessWidget {
  const _LensIcon();

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context), size = theme.size ?? 24;
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _LensGlyph(theme.color ?? const Color(0xFF000000)),
      ),
    );
  }
}

// A lens, as the search field's.
class _LensGlyph extends CustomPainter {
  const _LensGlyph(this.color, {this.line = .11});

  final Color color;

  // Its line against its size.
  final double line;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide,
        c = size.center(Offset.zero),
        r = s * .3,
        o = c + Offset(-s * .07, -s * .07);
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = s * line
      ..color = color;
    canvas
      ..drawCircle(o, r, pen)
      ..drawLine(o + Offset(r, r) * .7071, c + Offset(s * .38, s * .38), pen);
  }

  @override
  bool shouldRepaint(_LensGlyph old) => old.color != color || old.line != line;
}
