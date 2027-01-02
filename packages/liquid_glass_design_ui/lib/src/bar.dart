import 'dart:async' show Timer;
import 'dart:math' as math;
import 'dart:ui' as ui show Image, lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart'
    show GestureBinding, PointerScrollEvent, PointerSignalEvent;
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart'
    show LogicalKeyboardKey, HardwareKeyboard;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'app.dart'
    show LargeTitle, bringsOut, markLargeTitle, markPage, setComesOut;
import 'badge_said.dart';
import 'bar_covers.dart';
import 'bar_flight.dart';
import 'beside.dart';
import 'built_in_words.dart';
import 'change.dart' show clearTurnsDark, lookOf;
import 'chosen.dart';
import 'customizable.dart' show GlassCustomizableGroup;
import 'style.dart' show isGlass;
import 'fields.dart' show BarNameField, BarNameFieldState;
import 'glass.dart';
import 'ground.dart' show Ground;
import 'group.dart' show GlassGroup;
import 'found_scroll.dart';
import 'hover.dart';
import 'keyboard_gate.dart';
import 'large_sign.dart';
import 'laws.dart';
import 'line.dart';
import 'lists.dart' show BadgesOff;
import 'margin.dart';
import 'menu.dart' show GlassMenu;
import 'menu_item.dart';
import 'motion.dart';
import 'moving_page.dart';
import 'page_follow.dart';
import 'press_reach.dart';
import 'return_presses.dart' show ReturnButton;
import 'ring.dart';
import 'run.dart';
import 'scroll_edge.dart';
import 'shade.dart';
import 'sizes.dart';
import 'source.dart' show WordsSource, fillOf;
import 'status_bar.dart';
import 'stuck_heads.dart'
    show BarHeads, BarHeadsScope, HeadsOver, coveredByHead;
import 'swap.dart';
import 'title_menu.dart';
import 'toggle_group.dart';
import 'tone.dart' show GlassStepFill, Toned;
import 'tones.dart';
import 'toolbar_search.dart'
    show
        SearchRoom,
        Follows,
        GlassToolbarSearch,
        ScopesRoom,
        SearchAtEnd,
        SearchBeside,
        SearchInMiddle,
        SearchRow,
        SearchScopes,
        TitleEdge,
        TitleField,
        TitleSearch;
import 'tooltip.dart' show GlassTooltip;
import 'unfold.dart' show GlassUnfold, PressSource, UnfoldHold;
import 'soft.dart';
import 'whole_glass.dart';
import 'window_active.dart' show calmAt, calmMark, calmSign, calmTitle;

// Every number here is measured on Apple's own bars, iOS 27.2.

/// Where a bar lies. Its glass and its buttons are as large as Apple's are there; on an iPad those along the bottom are as large as those along
/// the top.
enum GlassBarPlace {
  // Measured on Apple's.
  /// Along the top: buttons 44 points high (circles 44, buttons inside 36, 4 from the edge, 16 apart).
  top(height: 44, edge: 4, least: 36, apart: 16, words: 12.5, beside: 8),

  // Measured on Apple's.
  /// Along the bottom: buttons 48 points high (circles 48, buttons inside 38, 5 from the edge, 14 apart).
  bottom(height: 48, edge: 5, least: 38, apart: 14, words: 11.5, beside: 9);

  const GlassBarPlace({
    required this.height,
    required this.edge,
    required this.least,
    required this.apart,
    required this.words,
    required this.beside,
  });

  /// How high its glass is.
  final double height;

  /// How far a button lies inside the glass.
  @internal
  final double edge;

  /// How wide and high a button is at least.
  @internal
  final double least;

  /// How far apart two buttons on one glass are.
  @internal
  final double apart;

  /// The room on each side of words that have their glass to themselves; those that share it have [beside], as icons have.
  @internal
  final double words;

  // Measured on Apple's.
  /// The room on each side of an icon of 24 points. Apple's buttons are as wide as their symbol and about 10 points (top) or 11 (bottom) on
  /// each side of its ink (share 39 and 41, star 42.33, folder 46, book 45.67); an icon's ink is mostly 20 of its 24 points.
  @internal
  final double beside;
}

// Measured on Apple's.
/// How far apart two pieces of glass of one bar are (12 on both bars).
const double _between = 12;

// What a finger holds in a row of a bar's glass grows up to its neighbour and flows together with it, as Apple's does. With a mouse on a
// desktop nothing in a bar grows.
Widget _flowsHeld(BuildContext context, Widget row) =>
    GlassGroup.held(spacing: _betweenIn(context), child: row);

// The same in a Mac's bar, where the glass is lower: ours.
double _betweenIn(BuildContext context) => macSizesAt(context) ? 8 : _between;

// Measured on Apple's.
/// Words on bars grow with the text of the device, but no further than this: at accessibility2, Apple's titles and buttons are 21 points where
/// they are 17 at the usual size (1.23 and 1.23).
const double _mostText = 21 / 17;

/// How long a button stays in its bar where the bar is too narrow for all of its buttons, as iOS's visibility priority: low ones go into
/// the group's ··· menu first, wherever they stand, then standard ones, high ones last, and of two alike the later one first.
enum GlassBarItemPriority {
  /// Goes first.
  low,

  /// Goes after the low ones.
  standard,

  /// Stays longest.
  high,
}

/// One button of a bar: an icon, or words.
@immutable
class GlassBarItem {
  /// A button with [icon] or [label] on it, or both. Say what an icon does with [semanticLabel].
  const GlassBarItem({
    this.icon,
    this.label,
    required this.onPressed,
    this.selected = false,
    this.semanticLabel,
    this.tag,
    this.focusNode,
    this.autofocus = false,
    this.isDefaultAction = false,
    this.priority = GlassBarItemPriority.standard,
  }) : menu = null,
       _ownLabel = null,
       _pages = false,
       _toggles = false,
       _color = null,
       assert(
         icon != null || label != null,
         'A button shows an icon or words.',
       );

  /// The button that goes back: a chevron pointing to the start of the line.
  ///
  /// Held, it opens a menu of the pages before, by the titles in their bars, the nearest first, as iOS's does; a mouse's second button opens it
  /// too. One of them chosen, those over it go together; a page that a [PopScope] holds is the last one comes back to, and is asked as [onPressed] would ask it.
  /// It knows the pages of [GlassPageRoute] under its own, on the same navigator. Set [pagesBefore] to false where the button does something
  /// other than go back to the page before.
  const GlassBarItem.back({
    required this.onPressed,
    this.semanticLabel,
    bool pagesBefore = true,
    this.focusNode,
    this.autofocus = false,
  }) : _pages = pagesBefore,
       icon = const _Chevron(),
       label = null,
       menu = null,
       selected = false,
       isDefaultAction = false,
       priority = GlassBarItemPriority.high,
       tag = null,
       _toggles = false,
       _color = null,
       _ownLabel = _back;

  /// The button that shows a hidden sidebar: a window with a narrow pane at its start.
  const GlassBarItem.sidebar({
    required this.onPressed,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  }) : icon = const SidebarGlyph(),
       label = null,
       menu = null,
       selected = false,
       isDefaultAction = false,
       priority = GlassBarItemPriority.high,
       tag = null,
       _toggles = false,
       _pages = false,
       _color = null,
       _ownLabel = _showSidebar;

  /// A button that opens a menu of [menu] out of its group's glass, as More does where a bar's buttons have gone into it: the whole group
  /// grows into the menu and goes back into it, as on iPadOS. A [GlassButtonGroup] holds one at most, and takes no tint with it. Where the
  /// group's other buttons don't fit, they go into this menu, before its rows; it stays itself.
  ///
  /// With [onPressed] a tap does that, and the menu opens when the button is held, as Back's does: a new note, and held, a new list or a new
  /// folder. See [GlassMenu.onPressed]. [semanticLabel] says what the tap does.
  const GlassBarItem.menu({
    required Widget this.icon,
    required String this.semanticLabel,
    required List<GlassMenuItem> this.menu,
    this.onPressed,
    this.focusNode,
    this.autofocus = false,
    this.tag,
  }) : label = null,
       selected = false,
       isDefaultAction = false,
       priority = GlassBarItemPriority.high,
       _pages = false,
       _toggles = false,
       _color = null,
       _ownLabel = null;

  const GlassBarItem._toggle({
    this.icon,
    this.label,
    required this.onPressed,
    required this.selected,
    this.semanticLabel,
    Color? color,
  }) : menu = null,
       tag = null,
       focusNode = null,
       autofocus = false,
       isDefaultAction = false,
       priority = GlassBarItemPriority.standard,
       _ownLabel = null,
       _pages = false,
       _toggles = true,
       _color = color;

  /// Its icon. An [Icon] is 26 points large at the usual size of text, 20 with a Mac's sizes, and in the colour of the words.
  ///
  /// The button is as wide as the icon's box and a little on both sides. An [Icon]'s box is a square; for a sign much narrower than high give it
  /// one of the sign's own width, as an iPhone's bar does:
  ///
  /// ```dart
  /// icon: Align(widthFactor: .75, child: Icon(CupertinoIcons.map_pin)),
  /// ```
  final Widget? icon;

  /// Its words, mostly a [Text].
  final Widget? label;

  /// What a tap, Enter or Space does. It is faint and doesn't answer when null, unless it opens a [menu].
  final VoidCallback? onPressed;

  /// The rows of the menu it opens; null for a button that acts on its own.
  final List<GlassMenuItem>? menu;

  /// Whether what it turns on or off is on, such as a filter: it lies on the page's accent then, what is on it white, or on an iPhone or an
  /// iPad in dark mode dark where that reads better. A screen reader hears it.
  final bool selected;

  // Whether it is one of a [GlassToggleGroup]: the arrows reach it from the next one, and a screen reader hears too that it is off. And what
  // it lies on when it is on; the accent when null.
  final bool _toggles;
  final Color? _color;

  // Whether it opens a menu of the pages before, held.
  final bool _pages;

  /// How long it stays in its bar where the bar is too narrow for every button of its group: the others go into a ··· menu at the group's
  /// end first, or into the group's own [GlassBarItem.menu]. Back, Show Sidebar and a menu button stay longest.
  final GlassBarItemPriority priority;

  /// What a screen reader calls it; when null its words, or Show Sidebar in the app's language, and for Back the title of the page it goes to
  /// and the word: "Letters, Back". With a Mac's sizes a button without words also shows it to a mouse that rests on it, as a [GlassTooltip], so
  /// write it as one reads it.
  final String? semanticLabel;

  /// The same on two pages, or on one before and after it changes its bar, for what is one button on both, as Edit is that becomes Done: it
  /// changes at once. A button with the same icon, the same words and the same [semanticLabel] is one without it; any other blurs into the
  /// one in its place.
  final Object? tag;

  // What Back and Show Sidebar are called without a [semanticLabel].
  final String Function(BuildContext context)? _ownLabel;

  static String _back(BuildContext context) =>
      RawWidgetsLocalizations.of(context).backButtonTooltip;
  static String _showSidebar(BuildContext context) =>
      BuiltInWords.of(context).showSidebar;

  // What a screen reader calls it. Back goes by the title of the page it goes to, as Apple's does. That it goes back, a trait of its own says
  // of Apple's; here the word does.
  String? _said(BuildContext context) {
    final own = _ownLabel?.call(context);
    if (semanticLabel != null || _ownLabel != _back) {
      return semanticLabel ?? own;
    }
    final to = BarPage.titleBefore(context);
    return to == null ? own : '$to, $own';
  }

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Whether Return presses it wherever the keyboard is in the [GlassSheet] or [GlassPopover] its bar lies in, as a sheet's Done on a Mac and on
  /// an iPad with a keyboard, also while it is in the ··· menu. Return stays with a field where it has a use there, as with
  /// [GlassButton.isDefaultAction]. Of several the last one; it doesn't look different, so mostly give its group a tint.
  final bool isDefaultAction;

  BarSignId get _sign => BarSignId(
    tag: tag,
    icon: icon,
    label: label,
    name: semanticLabel ?? _ownLabel,
  );
}

/// A button of a [GlassToggleGroup] in a bar, on [color] when it is on, or on the accent. Not exported.
GlassBarItem barToggle({
  Widget? icon,
  Widget? label,
  required VoidCallback? onPressed,
  required bool selected,
  String? semanticLabel,
  Color? color,
}) => GlassBarItem._toggle(
  icon: icon,
  label: label,
  onPressed: onPressed,
  selected: selected,
  semanticLabel: semanticLabel,
  color: color,
);

/// What is on the buttons of [group] where it lies on glass that is there already, for a [BarPiece] with more on it. Not exported.
Map<int, BarSignId> sharedSigns(GlassButtonGroup group) => {
  for (final (i, item) in group.items.indexed)
    OnSharedGlass.signs + i: item._sign,
  if (_folds(group))
    OnSharedGlass.signs - 1: const BarSignId(icon: _Ellipsis()),
};

/// Glass that is there already for the buttons of a [GlassButtonGroup] in [child], such as a search's button beside them: the group has none of
/// its own then. Not exported.
class OnSharedGlass extends InheritedWidget {
  /// Creates it.
  const OnSharedGlass({super.key, required super.child});

  /// Where the signs of the group begin among those of the piece that has the glass (see [BarSign.index]).
  static const signs = 10;

  /// Whether [context] is on such glass.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OnSharedGlass>() != null;

  @override
  bool updateShouldNotify(OnSharedGlass old) => false;
}

// The place of the bar around a group, when it is in one. A finger keeps the press of what is in a bar's row as far as a bar's buttons
// keep it (barReach), and of what opens over the page from a bar as far as a page's buttons do.
class _Place extends StatelessWidget {
  const _Place({required this.place, required this.child});

  // Null in what opens over the page from a bar.
  final GlassBarPlace? place;

  final Widget child;

  static GlassBarPlace? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_PlaceScope>()?.place;

  @override
  Widget build(BuildContext context) => _PlaceScope(
    place: place,
    child: RawPressReachScope(
      reach: place == null ? buttonReach(context) : barReach,
      child: child,
    ),
  );
}

class _PlaceScope extends InheritedWidget {
  const _PlaceScope({required this.place, required super.child});

  final GlassBarPlace? place;

  @override
  bool updateShouldNotify(_PlaceScope old) => old.place != place;
}

// Whether the glass at [context] stands in a page's bar and stays over the pages as another one comes in: not on a Mac, nor without glass.
bool _flies(BuildContext context) =>
    isGlass(context) &&
    inGlassBar(context) &&
    !macSizesAt(context) &&
    BarSlot.of(context) != null;

/// Whether [context] lies in a bar's row of buttons ([GlassNavigationBar], [GlassToolbar]): what is there keeps the bar's size. Not exported.
bool inGlassBar(BuildContext context) => _Place.of(context) != null;

/// The place of one button on a bar's glass: a [GlassBadge] on its icon stands on this place's corner, as on iOS, and not on the icon's.
class BadgeRoom extends SingleChildRenderObjectWidget {
  /// Marks [child] as the button's place; [edge] is how far its glass reaches over it at the top.
  const BadgeRoom({super.key, required this.edge, super.child});

  /// How far the glass reaches over the place at its top.
  final double edge;

  @override
  RenderBadgeRoom createRenderObject(BuildContext context) =>
      RenderBadgeRoom(edge);

  @override
  void updateRenderObject(BuildContext context, RenderBadgeRoom renderObject) =>
      renderObject.edge = edge;
}

/// What a [BadgeRoom] lays out. The badges on it hear when it changes size.
class RenderBadgeRoom extends RenderProxyBox {
  /// A place whose glass reaches [edge] over its top.
  RenderBadgeRoom(this._edge);

  /// How far the glass reaches over the place at its top.
  double get edge => _edge;
  double _edge;
  set edge(double value) {
    if (value == _edge) return;
    _edge = value;
    _tell();
  }

  final _on = <RenderObject>{};

  /// A badge that stands on this place comes, or goes.
  void add(RenderObject badge) => _on.add(badge);

  /// See [add].
  void remove(RenderObject badge) => _on.remove(badge);

  void _tell() {
    for (final badge in _on) {
      badge.markNeedsPaint();
    }
  }

  @override
  void performLayout() {
    final was = hasSize ? size : null;
    super.performLayout();
    if (size != was) _tell();
  }
}

/// Whether [context] is in a bar at the top. Not exported.
bool inTopBar(BuildContext context) => _Place.of(context) == GlassBarPlace.top;

/// How high a [GlassSegmentedControl] is in a bar on an iPhone and an iPad, where the glass of the others may be lower. Not exported.
const barSegmentsHigh = 48.0;

/// How high the glass of the bar around [context] is. Not exported.
double glassBarHeight(BuildContext context) =>
    _Keys.of(context, _Place.of(context) ?? GlassBarPlace.bottom).height;

// Measured on Apple's: 6 points into a home indicator of 34 on a phone (880 to 928 of 956), and on its edge, 20, on an iPad. Where there is none,
// ours: 12 on a phone (the room between two pieces of glass), and on a Mac 14 and an iPad 10, as the keys of the bar at the top lie there.
/// How far a toolbar's glass lies over the foot of the screen, whose safe area is [safe] high there. Not exported.
double glassToolbarFoot(BuildContext context, double safe) {
  final desk = macSizesAt(context), pad = !desk && _isPad(context);
  if (safe > 0) return pad ? safe : math.max(safe - 6, 0);
  return desk
      ? 14
      : pad
      ? 10
      : _between;
}

bool _isPad(BuildContext context) =>
    MediaQuery.sizeOf(context).shortestSide >= 600;

// Whether a page's bar has an iPad's row, 64 high with its buttons 10 in: on an iPad, and with a Mac's sizes in every window, since a low or a
// narrow one is no phone.
bool _padRow(BuildContext context) => _isPad(context) || macSizesAt(context);

/// The same, asked once by something else on the page, which doesn't hear when that changes. Not exported.
bool liesInGlassBar(BuildContext context) =>
    context.getInheritedWidgetOfExactType<_PlaceScope>()?.place != null;

/// [child], which opens over the page from a bar, as in no bar: its parts have a page's sizes. Not exported.
Widget outOfGlassBar(Widget child) => _Place(place: null, child: child);

/// A row of buttons where a bar's would be, as in a sidebar's head: off glass ([GlassSettings.glass]) they have no background, as a bar's
/// buttons there, and a finger keeps their press as far as on a bar. Not exported.
class BarButtons extends StatelessWidget {
  /// Makes the buttons in [child] a bar's.
  const BarButtons({super.key, required this.child});

  /// The buttons.
  final Widget child;

  @override
  Widget build(BuildContext context) => _BarButtons(
    child: RawPressReachScope(reach: barReach, child: child),
  );
}

class _BarButtons extends InheritedWidget {
  const _BarButtons({required super.child});

  @override
  bool updateShouldNotify(_BarButtons oldWidget) => false;
}

/// Whether [context] lies in [BarButtons]. Not exported.
bool isBarButton(BuildContext context) =>
    context.dependOnInheritedWidgetOfExactType<_BarButtons>() != null;

/// Whether a button in [context] is a bar's while the parts are off glass ([GlassSettings.glass]): it has no background then, as Apple's
/// `hidesSharedBackground` leaves a bar's button; one in a colour of its own keeps that, flat. Not exported.
bool bareInBar(BuildContext context) =>
    !isGlass(context) && (inGlassBar(context) || isBarButton(context));

/// How far down a sidebar's head starts, 64 points high: where the row of the buttons of a page's [GlassNavigationBar] beside it is in its
/// middle, so that their titles stand on one line. Not exported.
double glassHeadTop(BuildContext context) {
  final top = GlassNavigationBar.topOf(context);
  return _padRow(context) ? math.max(top - 10, 0) : top - 10;
}

/// [child] with its words and symbols no larger than a bar's grow. Not exported.
Widget glassBarText(BuildContext context, Widget child) =>
    _capped(context, child);

// Words on bars, no larger than Apple lets them grow.
Widget _capped(BuildContext context, Widget child) {
  final scaler = MediaQuery.textScalerOf(context);
  if (scaler.scale(17) <= 17 * _mostText) return child;
  final capped = scaler.clamp(maxScaleFactor: _mostText);
  return _Capped(
    outer: scaler,
    capped: capped,
    child: MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: capped),
      child: child,
    ),
  );
}

// Where a bar caps its words: the size of text outside it, and the cap.
class _Capped extends InheritedWidget {
  const _Capped({
    required this.outer,
    required this.capped,
    required super.child,
  });

  final TextScaler outer, capped;

  @override
  bool updateShouldNotify(_Capped old) =>
      old.outer != outer || old.capped != capped;
}

/// The size of text at [context] without a bar's cap: what opens from a bar's button, as a menu does, takes the app's size of text. A size
/// that something else sets inside the bar stays. Not exported.
TextScaler glassScreenText(BuildContext context) {
  final cap = context.getInheritedWidgetOfExactType<_Capped>(),
      now = MediaQuery.textScalerOf(context);
  return cap != null && identical(now, cap.capped) ? cap.outer : now;
}

/// Buttons that share one capsule of glass, as the buttons of a bar do: the glass swells and stretches under a finger as one, and the words
/// or icon of the button that is held all but fade until it is let go.
///
/// A lone button is a group of one, a circle where it has an icon. With a [tint] the glass is dyed, for the one thing that matters most on the
/// screen (Done), and what is on it is white.
///
/// In a [GlassNavigationBar] or [GlassToolbar] it takes the size of that bar; elsewhere the size of [place]. Needs a [GlassScope] above it.
///
/// Where a bar is too narrow for all of its buttons, they go into a ··· menu by their [GlassBarItem.priority], as on iOS: at the group's end,
/// on its glass, in a bar at the top; on a circle of its own beside the glass in a toolbar at the bottom. The menu lists them in the bar's
/// order, then [overflow]. A group with a [GlassBarItem.menu] puts them in that menu instead.
///
/// On an iPhone and an iPad, as a page gives its bar other buttons, Select becomes Done on its glass, and a group beside it comes out of
/// that glass or goes into it. An icon that becomes another one on its button turns into it, on a Mac too. Of two icons that are neither an
/// [Icon] nor of different kinds only their [GlassBarItem.semanticLabel] tells that they aren't the same.
///
/// Glass that comes out of it, or turns into it, names it by its key: see [Glass.from].
///
/// ```dart
/// GlassButtonGroup(
///   items: [
///     GlassBarItem(icon: const Icon(Symbols.ios_share), semanticLabel: 'Share', onPressed: share),
///     GlassBarItem(icon: const Icon(Symbols.more_horiz), semanticLabel: 'More', onPressed: more),
///   ],
/// )
/// ```
class GlassButtonGroup extends StatefulWidget {
  /// Creates a group of [items].
  const GlassButtonGroup({
    super.key,
    required this.items,
    this.place,
    this.kind = GlassKind.regular,
    this.brightness,
    this.tint,
    this.overflow = const [],
    this.shown = true,
    this.from,
    this.union,
  }) : wrap = null,
       wrapLine = null,
       onFolded = null,
       carries = false;

  /// The buttons of a [GlassCustomizableGroup], each in what [wrap] puts round it.
  @internal
  const GlassButtonGroup.arranged({
    super.key,
    required this.items,
    this.place,
    this.kind = GlassKind.regular,
    this.brightness,
    this.overflow = const [],
    required this.wrap,
    required this.wrapLine,
    this.onFolded,
    this.carries = false,
  }) : tint = null,
       shown = true,
       from = null,
       union = null;

  /// What is put round the button at a place: with a key, by which the button is known in another place.
  @internal
  final Widget Function(int place, Widget button)? wrap;

  /// What is put round the line of its buttons, inside its glass.
  @internal
  final Widget Function(Widget line)? wrapLine;

  /// Told, as it is built, which of its buttons are in the ··· menu.
  @internal
  final ValueChanged<List<int>>? onFolded;

  /// Whether one of its buttons is carried: then the glass doesn't follow the pointer.
  @internal
  final bool carries;

  /// Its buttons, in reading order.
  final List<GlassBarItem> items;

  /// Rows of the group's ··· menu after the buttons that have gone into it, as iOS's toolbar overflow menu: where there are any, ··· is
  /// always there.
  final List<GlassMenuItem> overflow;

  /// How large it is; the bar's around it, or [GlassBarPlace.top], when null.
  final GlassBarPlace? place;

  /// Regular or clear glass.
  final GlassKind kind;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// A colour to dye the glass in. The words on it are white, or black on a light colour; on one that lets light through, whichever of the
  /// two reads better. For someone who asks for more contrast an opaque colour changes its tone until they read well.
  ///
  /// Off, the page's accent keeps a plain grey, and any other tint a grey as dark as itself, as a [GlassButton]'s does.
  final Color? tint;

  /// Whether it is there: see [Glass.shown]. While it isn't, no finger, key or screen reader finds its buttons. A group with a menu comes and
  /// goes at once.
  final bool shown;

  /// The glass it comes out of and goes back into, by its key: see [Glass.from].
  final Key? from;

  /// The glass it is drawn as one with in its [GlassGroup]: see [Glass.union].
  final Object? union;

  @override
  State<GlassButtonGroup> createState() => _GlassButtonGroupState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(IntProperty('overflow', overflow.length, defaultValue: 0))
      ..add(EnumProperty('place', place, defaultValue: null))
      ..add(EnumProperty('kind', kind))
      ..add(ColorProperty('tint', tint, defaultValue: null))
      ..add(FlagProperty('shown', value: shown, ifFalse: 'gone'));
  }
}

// The numbers of a group's buttons: those of the bar it lies in, on an iPad those of the bar at the top in both (iPadOS 27.2: glass 44 high along
// the bottom too, icons and words where the top's are), or a Mac's, the same in every bar.
class _Keys {
  const _Keys({
    required this.height,
    required this.edge,
    required this.least,
    required this.apart,
    required this.words,
    required this.beside,
    this.text = 17,
    this.icon = 26,
    this.room = 24,
  });

  factory _Keys.of(BuildContext context, GlassBarPlace place) {
    if (macSizesAt(context)) return _mac;
    final at = _isPad(context) ? GlassBarPlace.top : place;
    return _Keys(
      height: at.height,
      edge: at.edge,
      least: at.least,
      apart: at.apart,
      words: at.words,
      beside: at.beside,
    );
  }

  // A button 28 high in glass 36 high, as on a Mac's toolbar. Its place is a circle, so that a chosen one's mark and the glass's end have one
  // middle, and the next one's stands 8 from it, as far as the next glass: ours (Apple's marks a button on 30 by 28).
  static const _mac = _Keys(
    height: 36,
    edge: 4,
    least: 28,
    apart: 8,
    words: 10,
    beside: 4,
    text: 13,
    icon: 20,
    room: 20,
  );

  final double height, edge, least, apart, words, beside, text;

  // An icon's size, as Apple's symbols are drawn in a bar, and the room it has across with [beside] on each side: the places stand as far
  // from each other as Apple's do.
  final double icon, room;
}

class _GlassButtonGroupState extends State<GlassButtonGroup> {
  // The buttons that have gone into the menu, as the last layout folded them; and whether the line of buttons is new, where a menu has
  // come round it or gone: before its first layout it tells of none, and the menu stays as it was until it tells.
  List<int> _folded = const [];
  bool _fresh = false;

  // The focus of each button that stands, by its place in the group (··· at -1); where a menu comes round the glass or goes, the buttons
  // are built anew, and the one in the place that had the focus takes it again. And round the circle of ··· beside the glass, the focus a
  // button that goes with it hands on to.
  final _live = <int, Set<FocusNode>>{};
  final _circle = FocusNode(
    debugLabel: 'GlassButtonGroup ···',
    canRequestFocus: false,
    skipTraversal: true,
  );
  (bool, bool)? _wrapped;

  // What its menu is, or was as long as that folds back: the glass goes on into what has taken the place of the button that opened it.
  (List<GlassMenuItem>, String?)? _menu;

  // Whether it has got or lost its colour in this build.
  bool _dyes = false;

  @override
  void didUpdateWidget(GlassButtonGroup old) {
    super.didUpdateWidget(old);
    _dyes = (old.tint == null) != (widget.tint == null);
  }

  void _node(int place, FocusNode node, {required bool live}) =>
      live ? (_live[place] ??= {}).add(node) : _live[place]?.remove(node);

  bool _focused(int place) =>
      _live[place]?.any((node) => node.hasPrimaryFocus) ?? false;

  // Gives the button at [place] the focus again once it can take it: ··· only once the new line has been laid out.
  void _refocus(int place, [int tries = 3]) {
    if (!mounted) return;
    final node = _live[place]
        ?.where((node) => node.context != null && node.canRequestFocus)
        .firstOrNull;
    if (node != null) {
      node.requestFocus();
    } else if (tries > 0) {
      SchedulerBinding.instance
        ..addPostFrameCallback((_) => _refocus(place, tries - 1))
        ..ensureVisualUpdate();
    }
  }

  // The bar's, which hears whether some of the buttons are in the menu.
  _Folding? _folding;

  @override
  void dispose() {
    _circle.dispose();
    if (_folding case final folding?) {
      SchedulerBinding.instance.addPostFrameCallback(
        (_) => folding.tell(this, false),
      );
    }
    super.dispose();
  }

  void _fold(List<int> hidden) {
    widget.onFolded?.call(hidden);
    if (_fresh) {
      _fresh = false;
      if (hidden.isEmpty) return;
    }
    if (listEquals(hidden, _folded)) return;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted || listEquals(hidden, _folded)) return;
      (_folding = _FoldingScope.of(context))?.tell(this, hidden.isNotEmpty);
      // A button that goes with the focus hands it to ··· on a circle of its own; on the glass the line hands it on itself.
      final handOver = hidden.any(_focused);
      setState(() => _folded = hidden);
      if (handOver) {
        SchedulerBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          _circle.descendants
              .where((node) => node.canRequestFocus)
              .firstOrNull
              ?.requestFocus();
        });
      }
    });
  }

  Widget _lined(Widget line) => widget.wrapLine?.call(line) ?? line;

  Widget _dressed(int place, Widget button) => place < widget.items.length
      ? widget.wrap?.call(place, button) ?? button
      : button;

  // What its Back opens, held: the pages before, by their titles.
  List<GlassMenuItem> _pagesBefore(BuildContext context) => [
    if (widget.items.any((item) => item._pages && item.onPressed != null))
      for (final page in BarPage.allBefore(context))
        GlassMenuItem(
          label: page.title ?? GlassBarItem._back(context),
          // The open menu holds its page, until it has heard that it closes.
          onPressed: () => SchedulerBinding.instance
            ..addPostFrameCallback((_) => page.comeBack())
            ..ensureVisualUpdate(),
        ),
  ];

  // What a button that has gone into the menu is there.
  static GlassMenuItem _rowOf(BuildContext context, GlassBarItem item) {
    final words = item.label, menu = item.menu, own = item.icon;
    // A badge on it is left out of the row, as iOS leaves it out.
    final icon = own == null ? null : BadgesOff(child: own);
    final label =
        item.semanticLabel ??
        item._ownLabel?.call(context) ??
        (words is Text ? words.data : null) ??
        '';
    return menu != null
        ? GlassMenuItem.submenu(
            label: label,
            icon: icon,
            items: [
              if (item.onPressed case final act?) ...[
                GlassMenuItem(label: label, onPressed: act),
                const GlassMenuItem.divider(),
              ],
              ...menu,
            ],
          )
        : GlassMenuItem(
            label: label,
            icon: icon,
            onPressed: item.onPressed,
            checked: item._toggles || item.selected ? item.selected : null,
          );
  }

  // Off, a dye keeps a little grey, as on GlassButton (a private copy of its rule, button.dart).
  static double _darker(Color tint) =>
      .53 *
      math.max(
        153 - 255 * (.2126 * tint.r + .7152 * tint.g + .0722 * tint.b),
        0,
      );

  static Color _faded(Color tint, {required bool dark, double darker = 0}) {
    final v = dark
        ? .2126 * tint.r + .7152 * tint.g + .0722 * tint.b
        : math.max(.5 - darker / 91, 0.0);
    final strength = dark || darker <= 45.5
        ? (dark ? .34 : .3)
        : math.min(.3 + (darker - 45.5) / 232, 1.0);
    return Color.from(alpha: strength * tint.a, red: v, green: v, blue: v);
  }

  @override
  Widget build(BuildContext context) {
    final place = widget.place ?? _Place.of(context) ?? GlassBarPlace.top,
        keys = _Keys.of(context, place),
        items = widget.items,
        tint = widget.tint,
        overflow = widget.overflow,
        shared = OnSharedGlass.of(context);
    assert(items.isNotEmpty, 'A group has at least one button.');
    final menus = [for (final item in items) ?item.menu];
    assert(menus.length <= 1, 'A group opens one menu at most.');
    assert(
      menus.isEmpty && overflow.isEmpty || tint == null,
      'A group with a menu takes no tint.',
    );
    // Where the buttons don't all fit, those that go are rows of the group's own menu, or of a ··· menu at its end: on its glass, or in a
    // toolbar along the bottom of a phone or tablet on a circle of its own beside it, as on iOS.
    final host = items.where((item) => item.menu != null).firstOrNull,
            // The one that it had until now is still out, or on its way back.
            keeps =
            host == null &&
            widget.shown &&
            (_wrapped?.$1 ?? false) &&
            GlassUnfold.anyOpenIn(context),
        apart =
            host == null &&
            !keeps &&
            place == GlassBarPlace.bottom &&
            !macSizesAt(context),
        rows = [
          for (final i in _folded)
            if (i < items.length) _rowOf(context, items[i]),
          ...?host?.menu,
          ...overflow,
        ],
        more = host == null
            ? GlassBarItem.menu(
                icon: const _Ellipsis(),
                semanticLabel: RawWidgetsLocalizations.of(context)
                    .moreButtonTooltip,
                menu: rows,
              )
            : null,
        // ··· on the glass: always where the group has rows of its own, else once a button has gone.
        line = [
          ...items,
          if (more != null && !apart && overflow.isNotEmpty) more,
        ],
        control = more != null && !apart && overflow.isEmpty,
        // Back's own, where the group has no other.
        before = host == null && rows.isEmpty
            ? _pagesBefore(context)
            : const <GlassMenuItem>[];
    final on = items.any(
      (item) => item.onPressed != null || (item.menu?.isNotEmpty ?? false),
    );
    final dark =
        (widget.brightness ?? MediaQuery.platformBrightnessOf(context)) ==
        Brightness.dark;
    final accent = GlassScope.accentOf(context);
    final darker = tint == null || on || dark || tint == accent
        ? 0.0
        : _darker(tint);
    // Off glass its buttons have no background unless they are tinted, and are in the page's ink.
    final shade =
        clearTurnsDark(context, widget.kind) &&
        (isGlass(context) || tint != null);
    final words = tint == null
            ? null
            : wordsOn(tint, dark || shade ? Brightness.dark : Brightness.light),
        ink = words == Brightness.dark
            ? const Color(0xFFFFFFFF)
            : const Color(0xFF000000);
    final round = line.length == 1 && line.single.label == null;
    final shape = const GlassShape.capsule();
    final row = TonesChange(
      // On a dye the words are white; off, the dye is all but gone and they are as on any glass (137 on 215, 111 on 60). A light
      // dye takes dark words (a check of 27 on 89, 183, 255).
      brightness: tint != null && on
          ? words
          : (shade ? Brightness.dark : widget.brightness),
      // In a page's bar the new words come in as they will be, over the old ones.
      still: _dyes && !shared && _flies(context),
      builder: (context, night, strong) => SizedBox(
        height: keys.height,
        width: round && widget.wrapLine == null ? keys.height : null,
        child: WholeGlass(
          edge: keys.edge,
          apart: keys.apart,
          child: _New(
            onNew: () => _fresh = true,
            child: _lined(
              RawToolbarOverflow(
                spacing: keys.apart,
                // Beside the circle a button that has no room goes too, rather than be cut.
                squeezesLast: !apart,
                // A menu button, the group's own or ···, goes last.
                priorityOf: (i) => i < items.length && items[i].menu == null
                    ? items[i].priority.index
                    : GlassBarItemPriority.values.length,
                overflowBuilder: (context, hidden) {
                  _fold(hidden);
                  return control
                      ? _Button(
                          item: GlassBarItem.menu(
                            icon: const _Ellipsis(),
                            semanticLabel: more.semanticLabel!,
                            // From what folds now: the group hears it a frame later.
                            menu: [
                              for (final i in hidden)
                                if (i < items.length) _rowOf(context, items[i]),
                              ...overflow,
                            ],
                          ),
                          place: -1,
                          onNode: _node,
                          keys: keys,
                          round: false,
                          night: night,
                          strong: strong,
                          dyed: false,
                          first: false,
                          last: true,
                        )
                      : const SizedBox.shrink();
                },
                children: [
                  for (final (i, item) in line.indexed)
                    _dressed(
                      i,
                      _Button(
                        item: item,
                        place: i < items.length ? i : -1,
                        onNode: _node,
                        keys: keys,
                        round: round,
                        night: night,
                        strong: strong,
                        dyed: tint != null,
                        first: i == 0,
                        last: i == line.length - 1,
                        late: item.menu == null
                            ? item._pages && before.isNotEmpty
                            : item.onPressed != null && rows.isNotEmpty,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    // Off glass (GlassSettings.glass), the buttons have no background, as Apple's hidesSharedBackground leaves them; in a colour of
    // their own they keep it, flat and opaque and as deep as it is, as Apple's .borderedProminent does: deeper only for more contrast.
    final glassy = isGlass(context);
    final strongest = GlassScope.highContrastOf(context),
        dye = tint == null
            ? null
            : !on
            ? _faded(tint, dark: dark, darker: darker)
            : strongest
            ? strongTint(tint, ink)
            : tint,
        fade = tint == null || !on
            ? null
            : controlFade(context, tint, strongest ? ink : null);
    // With a menu the glass is the menu's: the button asks it to open, and the whole group grows into the menu and goes back into it.
    Widget group;
    final has =
            widget.shown &&
            (host != null ||
                before.isNotEmpty ||
                more != null &&
                    !apart &&
                    (overflow.isNotEmpty || _folded.isNotEmpty)),
        wrapped = has || keeps;
    if (has) {
      _menu = before.isNotEmpty
          ? (before, GlassBarItem._back(context))
          : (rows, (host ?? more)!.semanticLabel);
    }
    // Where a menu comes round the glass or goes, the buttons are built anew: the one that has the focus takes it again.
    final glass = (wrapped, shared);
    if (_wrapped != null && _wrapped != glass) {
      final had = _live.keys.where(_focused).firstOrNull;
      if (had != null) {
        SchedulerBinding.instance.addPostFrameCallback((_) => _refocus(had));
      }
    }
    _wrapped = glass;
    if (wrapped) {
      group = GlassMenu.internal(
        glass: !shared && glassy,
        items: _menu!.$1,
        kind: widget.kind,
        brightness: widget.brightness,
        semanticLabel: _menu!.$2,
        button: false,
        underAsker: true,
        tint: dye,
        fade: fade,
        touches: !widget.carries,
        // One that it had until now goes with it.
        onGone: has ? null : () => mounted ? setState(() {}) : null,
        child: row,
      );
    } else if (shared || !glassy && dye == null) {
      // Without glass of its own it has no way to come and go.
      group = Opacity(opacity: widget.shown ? 1 : 0, child: row);
      if (!shared) group = WordsSource(child: group);
    } else {
      group = Glass.internal(
        name: widget.key,
        shown: widget.shown,
        from: widget.from,
        union: widget.union,
        kind: widget.kind,
        shape: shape,
        brightness: widget.brightness,
        tint: dye,
        fade: fade,
        face: glassy || dye == null
            ? null
            : Color.alphaBlend(
                dye,
                dark ? const Color(0xFF000000) : const Color(0xFFFFFFFF),
              ),
        touch: on && !widget.carries ? const GlassTouch() : null,
        child: row,
      );
    }
    // Round the glass itself: a [BarPiece] and an [_Apart] know each other as parent and child.
    group = ExcludeSemantics(
      excluding: !widget.shown,
      child: KeyboardGate(
        open: widget.shown,
        child: IgnorePointer(ignoring: !widget.shown, child: group),
      ),
    );
    // In a page's bar it stays in its place as another page comes in, and becomes that page's.
    if (!shared && _flies(context)) {
      group = BarPiece(
        look: lookOf(context, widget.kind, widget.brightness, dye, null, fade),
        signs: {
          for (final (i, item) in items.indexed) i: item._sign,
          if (more != null && !apart) -1: more._sign,
        },
        press: (i) {
          if (i >= 0) items[i].onPressed?.call();
        },
        child: group,
      );
    }
    final whole = _capped(
      context,
      apart
          ? _Apart(
              gap: _betweenIn(context),
              always: overflow.isNotEmpty,
              children: [
                group,
                Focus(
                  focusNode: _circle,
                  canRequestFocus: false,
                  skipTraversal: true,
                  includeSemantics: false,
                  child: GlassButtonGroup(
                    items: [more!],
                    place: widget.place,
                    kind: widget.kind,
                    brightness: widget.brightness,
                    shown: widget.shown,
                  ),
                ),
              ],
            )
          : group,
    );
    // Round the group rather than the button, which isn't there while it is in the menu.
    final suggested = items.where((item) => item.isDefaultAction).lastOrNull;
    return suggested == null
        ? whole
        : ReturnButton(
            onPressed: widget.shown ? suggested.onPressed : null,
            child: whole,
          );
  }
}

// Tells [onNew] when it comes into the tree, before [child] is built.
class _New extends StatefulWidget {
  const _New({required this.onNew, required this.child});

  final VoidCallback onNew;
  final Widget child;

  @override
  State<_New> createState() => _NewState();
}

class _NewState extends State<_New> {
  @override
  void initState() {
    super.initState();
    widget.onNew();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

// What a button shows: another only where that can be told.
@immutable
class _Shown {
  const _Shown(this.sign);

  final BarSignId sign;

  @override
  bool operator ==(Object other) =>
      other is _Shown && other.sign.seemsIcon(sign);

  @override
  int get hashCode => 0;
}

// One button on a group's glass.
class _Button extends StatefulWidget {
  const _Button({
    required this.item,
    required this.keys,
    required this.round,
    required this.night,
    required this.strong,
    required this.dyed,
    required this.first,
    required this.last,
    this.place = 0,
    this.onNode,
    this.late = false,
  });

  final GlassBarItem item;
  // Its place in the group, and who hears of its focus: the group, which gives it the focus again where its glass changes.
  final int place;
  final void Function(int place, FocusNode node, {required bool live})? onNode;
  final _Keys keys;
  // A lone icon: a circle as high as the bar, whatever the icon's width.
  final bool round;
  final double night, strong;
  // Whether its group's glass opens a menu when it is held, and not when it is pressed.
  final bool dyed, first, last, late;

  @override
  State<_Button> createState() => _ButtonState();
}

class _ButtonState extends State<_Button>
    with TickerProviderStateMixin, Hovers {
  // Held, what is on it stays as it is: only the finger's light washes it, as words, icons and the back button in a UIKit bar. One without
  // glass has no light: it pales at once to .2, in the dark to .4, as UIKit's. One that turns something on or off pales a little, and one that
  // is on lets the glass through its mark. They come back on a spring without a swing.
  static const _heldSign = .9, _heldLift = .25;
  static final _back = spring(500, 0);

  // What a mouse's press lays on the place of such a one on a Mac: 8.7 % black in the light (254 to 232), 12.7 % white in the dark (69 to 93).
  static const _sunkLight = Color(0x16000000), _sunkDark = Color(0x20FFFFFF);

  // On an iPhone and an iPad: beside the words of one of a toggle group, and how high the mark round words is.
  static const _groupWords = 8.0, _wordsMark = 36.0;

  late final _shown = AnimationController.unbounded(vsync: this, value: 1);
  Set<WidgetState> _states = const {};
  final _press = PressSource();
  FocusNode? _own;
  FocusNode? _told;
  int? _toldPlace;

  // Its item's focus, or its own; the group hears of it.
  FocusNode get _focus {
    final node =
        widget.item.focusNode ??
        (_own ??= FocusNode(debugLabel: 'GlassBarItem'));
    if (node != _told || widget.place != _toldPlace) {
      _untell();
      widget.onNode?.call(widget.place, node, live: true);
      _told = node;
      _toldPlace = widget.place;
    }
    return node;
  }

  void _untell() {
    if (_told case final told?) {
      widget.onNode?.call(_toldPlace!, told, live: false);
    }
  }

  bool _clicked = false; // the last press was a mouse's on a Mac
  bool _bare = false; // without glass behind it
  bool _turnedOn = false; // since the last build

  @override
  void didUpdateWidget(_Button old) {
    super.didUpdateWidget(old);
    if (widget.item.selected && !old.item.selected) _turnedOn = true;
  }

  @override
  void dispose() {
    _untell();
    _own?.dispose();
    _shown.dispose();
    super.dispose();
  }

  void _changed(Set<WidgetState> states) {
    final was = _states;
    follow(states);
    if (setEquals(states, was)) return;
    final down = states.contains(WidgetState.pressed);
    if (down != was.contains(WidgetState.pressed) && !widget.dyed) {
      if (down || Moves.of(context) == Moves.none) {
        final item = widget.item;
        _shown.value = !down || _clicked
            ? 1
            : item._toggles || item.selected
            ? _heldSign
            : _bare
            ? .2 + .2 * widget.night
            : 1;
      } else {
        _shown.animateWith(
          SpringSimulation(
            _back,
            _shown.value,
            1,
            _shown.velocity,
            tolerance: const Tolerance(distance: 1e-3, velocity: 1e-2),
          ),
        );
      }
    }
    setState(() => _states = {...states});
  }

  void _opens() => GlassUnfold.ask(context, keys: _press.keys);

  // A button that does something else when it is pressed, and opens its group's menu when it is held. A screen reader has that among its
  // actions, and the keyboard the arrow down, where the menu is the button's own.
  Widget _holdable(Widget button) {
    final showMenu = RawWidgetsLocalizations.of(context).showMenuTooltip;
    void opens() => GlassUnfold.ask(context, keys: true);
    final held = RawControlActions(
      onLongPress: opens,
      onLongPressHint: showMenu,
      actions: {CustomSemanticsAction(label: showMenu): opens},
      child: widget.item.menu == null
          ? UnfoldHold.back(child: button)
          : UnfoldHold.late(child: button),
    );
    return widget.item.menu == null
        ? held
        : CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.arrowDown): opens,
            },
            child: held,
          );
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item, keys = widget.keys, menu = item.menu;
    _bare = !isGlass(context);
    // A menu's button asks its group's glass to open it, on its first row when the keyboard pressed it.
    final act =
        item.onPressed ?? (menu == null || menu.isEmpty ? null : _opens);
    final off = act == null;
    final night = widget.night, contrast = widget.strong;
    // Off, it lies 81 levels under light glass and 52 over dark glass (.32 and .23 of the ink).
    final faint = (.32 + (.23 - .32) * night) + .12 * contrast;
    final plain = Color.lerp(
      const Color(0xFF000000),
      const Color(0xFFFFFFFF),
      night,
    )!;
    final calm = !off && !widget.dyed && item._color == null && calmAt(context);
    final ChosenMark mark = calm
        ? (
            fill: calmMark.at(night, contrast),
            ink: calmSign.at(night, contrast),
            lit: false,
          )
        : chosenMark(
            context,
            plain: plain,
            night: night,
            strong: contrast,
            off: off,
            own: item._color,
          );
    final ink = item.selected || calm
        ? mark.ink
        : plain.withValues(alpha: off ? faint : 1);
    final label = item.label,
        // One icon turns into another as SF Symbols replace each other.
        icon = item.icon == null
            ? null
            : GlassSwap<_Shown>.symbol(
                value: _Shown(item._sign),
                // The same icon with another badge, or in another colour, is there at once.
                builder: (context, shown) =>
                    shown == _Shown(item._sign) ? item.icon! : shown.sign.icon!,
              ),
        lone = widget.first && widget.last,
        desk = macSizesAt(context);
    Widget face = DefaultTextStyle.merge(
      // Medium, as Apple's (stems of 5 to 6 pixels at 3x, where its semibold title has 6 to 7).
      style: TextStyle(
        fontSize: keys.text,
        fontWeight: widget.dyed ? FontWeight.w600 : FontWeight.w500,
        height: 1.2,
        leadingDistribution: TextLeadingDistribution.even,
        color: ink,
        decoration: TextDecoration.none,
      ),
      maxLines: 1,
      child: IconTheme.merge(
        data: IconThemeData(
          size: keys.icon,
          color: ink,
          applyTextScaling: true,
        ),
        child: label == null
            ? Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: widget.round
                      ? 0
                      // One of a toggle group is a circle.
                      : item._toggles
                      ? (keys.least - keys.icon) / 2
                      : keys.beside,
                ),
                child: widget.round || item._toggles
                    ? Center(widthFactor: 1, child: icon)
                    : _IconRoom(
                        keys,
                        child: Center(widthFactor: 1, child: icon),
                      ),
              )
            : Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: lone || desk
                      ? keys.words
                      : item._toggles
                      ? _groupWords
                      : keys.beside,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  // A letter is narrower than its place.
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 6,
                  children: [
                    ?icon,
                    Flexible(child: SystemLine(child: label)),
                  ],
                ),
              ),
      ),
    );
    face = BarSign(
      index:
          widget.place + (OnSharedGlass.of(context) ? OnSharedGlass.signs : 0),
      shown: _shown,
      child: face,
    );
    final room = BoxConstraints(
      minWidth: keys.least,
      minHeight: keys.least,
      maxHeight: keys.least,
    );
    // The ring follows the button's own share of the glass: the whole capsule for a lone button.
    final edge = keys.edge;
    // Under a pointer, on a desktop: a lone button darkens all over in the light and lightens in the dark, and in a group a capsule lies on the
    // button's own place (255 to 243.5, 69 to 78; 30 by 28 in a bar of 36, as ours of 40 by 36 in one of 44): a 4.6 % black, a 4.8 % white, at
    // once. On an iPad, as on an iPhone, nothing marks it before a press.
    final grow = lone ? EdgeInsets.all(edge) : EdgeInsets.zero;
    // On, a lone button is all accent on a Mac. On an iPhone and an iPad the mark stays inside its glass: 36 high round words, and round an icon
    // a circle, in the middle of its place where that is wider.
    final marked = desk
        ? grow
        : label != null
        ? EdgeInsets.symmetric(vertical: (_wordsMark - keys.least) / 2)
        : widget.round || item._toggles
        ? EdgeInsets.zero
        : EdgeInsets.symmetric(
            horizontal: (keys.least - keys.room) / 2 - keys.beside,
          );
    // Held with a mouse on a Mac, one of several that turns something on or off keeps its place marked under the light: a darker disc in the light, a
    // lighter one in the dark, there and gone at once.
    final sunk =
        !lone &&
        (item._toggles || item.selected) &&
        _states.contains(WidgetState.pressed) &&
        _clicked;
    final down = _states.contains(WidgetState.pressed) && !_clicked,
        still = desk || Moves.of(context) == Moves.none || _turnedOn;
    _turnedOn = false;
    final name = item.semanticLabel ?? item._ownLabel?.call(context);
    // A mouse keeps the press to the end of the glass.
    final reach = RawPressReach.of(context);
    Widget button = _press.wrap(
      RawButton(
        onPressed: act,
        reach: reach.fromEdge
            ? RawPressReach.beyondEdge(
                reach.distance,
                pointer: math.max(reach.pointer, edge),
              )
            : null,
        focusNode: _focus,
        autofocus: item.autofocus,
        semanticLabel: item._said(context),
        semanticSelected: item._toggles || item.selected ? item.selected : null,
        onStatesChanged: _changed,
        builder: (context, states, _) => Ring.along(
          shown: states.contains(WidgetState.focused),
          outline: (size, {required round}) =>
              ButtonCell.of(Offset.zero & size, EdgeInsets.all(edge)),
          // It is there at once, and fades where it stands when it goes; on a Mac it goes at once too.
          child: Eased(
            to: !item.selected
                ? 0
                : (down && !desk ? 1 - _heldLift * (1 - night) : 1),
            seconds: still ? 0 : (!item.selected ? .13 : (down ? .1 : .3)),
            curve: Curves.easeOut,
            builder: (context, there, child) => GlassStepFill(
              toned: item.selected && mark.lit,
              painter: ChosenDisc(
                marked,
                mark.fill,
                mark.lit ? night : null,
                there,
              ),
              child: child,
            ),
            child: PointerShade(
              over: sunk ? kAlwaysCompleteAnimation : hover,
              path: (size) => ButtonCell.of(Offset.zero & size, grow),
              color: sunk
                  ? Color.lerp(_sunkLight, _sunkDark, night)!
                  : shadeOver(night, dyed: widget.dyed, bar: true),
              held: lone
                  ? null
                  : _states.contains(WidgetState.pressed) && !sunk,
              // What is on it is told before the button that the mouse is the one pressing.
              child: Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: (event) =>
                    _clicked = isMouse(event.kind) && macSizesAt(context),
                child: BadgeRoom(
                  edge: keys.edge,
                  child: Toned(
                    on: item.selected && mark.lit,
                    child: ConstrainedBox(
                      constraints: room,
                      child: NameFirst(child: face),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    if (desk && item._ownLabel == GlassBarItem._back) {
      button = MetaData(metaData: off ? null : MovingPage.back, child: button);
    }
    // A Mac names a button without words to a pointer that rests on it.
    if (desk &&
        label == null &&
        name != null &&
        Overlay.maybeOf(context) != null) {
      button = GlassTooltip.internal(
        message: name,
        enabled: !off,
        child: button,
      );
    }
    final own = item.semanticLabel ?? item._ownLabel?.call(context);
    final whole = item._toggles
        ? RawRovingFocusItem(
            focusNode: _focus,
            enabled: !off,
            selected: item.selected,
            child: button,
          )
        : widget.late
        ? _holdable(button)
        : menu == null || menu.isEmpty
        ? button
        // A mouse gets a desktop's menu there, from its press. While a finger's press shows the button large, the menu opens as it lifts.
        : UnfoldHold(
            mouse: !desk,
            finger: !showsLargeSigns(context),
            child: button,
          );
    return LargeSigns.one(
      icon: item.icon,
      name: label ?? (own == null ? null : Text(own)),
      child: whole,
    );
  }
}

// Apple's back chevron: 11 by 19 points of ink in a 44 point circle. It points to the start of the line.
/// Tells a [GlassNavigationBar] inside a [GlassSplitView] how to show the split view's hidden sidebar (null while it shows), and in a narrow
/// split view's stack how to go back to the column before.
class SplitBarScope extends InheritedWidget {
  /// Hands [show] and [back] to the bars in [child].
  const SplitBarScope({
    super.key,
    required this.show,
    this.showLabel,
    this.back,
    this.backLabel,
    this.desktopRows,
    this.toggle,
    required super.child,
  }) : beyond = 0,
       under = null;

  /// Lets the bars in [child] go on [beyond] past the page's end, over a column there such as an inspector. Where the column lies over the page
  /// ([under]) they end where that does, and their buttons there come out over it.
  const SplitBarScope.over(
    this.beyond, {
    super.key,
    this.show,
    this.showLabel,
    this.back,
    this.backLabel,
    this.desktopRows,
    this.under,
    this.toggle,
    required super.child,
  });

  /// Shows the sidebar again; null where it is there.
  final VoidCallback? show;

  /// What a screen reader says for the button that calls [show]; the app's language's when null.
  final String? showLabel;

  /// Goes back to the column before, where a narrow split view stacks its columns; null elsewhere.
  final VoidCallback? back;

  /// What a screen reader says for the button that calls [back]; the app's language's when null.
  final String? backLabel;

  /// Around a list's column, whether its rows stand as a Mac's do, as its split view has them; null elsewhere.
  final bool? desktopRows;

  /// How far a bar goes on past the end of the page's padding.
  final double beyond;

  /// The column that lies over the page's end: how wide it is, and how much of its shade on the page there is, 0 to 1. Null where none does.
  final ({double wide, double share})? under;

  /// Where the split view's own Show Sidebar and Hide Sidebar ends, from the start of the column [child] is in: on a desktop it stands in one
  /// place in the window, open or closed, as a Mac's does. A bar's own Show Sidebar gives way to it, and what else the bar has at its start,
  /// and its title, keep off it. Below 0 the column starts after it. Null where there is none.
  final double? toggle;

  /// The [show] of the nearest split view around [context].
  static VoidCallback? showOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SplitBarScope>()?.show;

  /// The [showLabel] of the nearest scope around [context].
  static String? showLabelOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SplitBarScope>()?.showLabel;

  /// The [back] of the nearest split view around [context].
  static VoidCallback? backOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SplitBarScope>()?.back;

  /// The [backLabel] of the nearest scope around [context].
  static String? backLabelOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SplitBarScope>()?.backLabel;

  /// The [beyond] of the nearest scope around [context]; 0 where there is none.
  static double beyondOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SplitBarScope>()?.beyond ?? 0;

  /// The [under] of the nearest scope around [context].
  static ({double wide, double share})? underOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SplitBarScope>()?.under;

  /// The [desktopRows] of the nearest scope around [context].
  static bool? desktopRowsOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SplitBarScope>()?.desktopRows;

  /// The [toggle] of the nearest scope around [context]; null where there is none.
  static double? toggleOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SplitBarScope>()?.toggle;

  @override
  bool updateShouldNotify(SplitBarScope old) =>
      old.show != show ||
      old.showLabel != showLabel ||
      old.back != back ||
      old.backLabel != backLabel ||
      old.desktopRows != desktopRows ||
      old.beyond != beyond ||
      old.under != under ||
      old.toggle != toggle;
}

/// How the rows of a list in a column of its own stand on the page: the chosen one's fill [inset] from the column's sides with corners of
/// [round], the words [words] into it.
class ColumnRows {
  const ColumnRows._({
    required this.inset,
    required this.words,
    required this.round,
  });

  /// As in the middle column of an iPad's split view.
  static const pad = ColumnRows._(inset: 16, words: 8, round: 26);

  /// As the rows of a Mac's sidebar.
  static const desktop = ColumnRows._(inset: 10, words: 12, round: 8.5);

  /// Those of the list's column around [context]; outside a split view, as [GlassDevice] has them.
  static ColumnRows of(BuildContext context) =>
      SplitBarScope.desktopRowsOf(context) ?? macSizesAt(context)
      ? desktop
      : pad;

  /// The room beside a row's fill, that before its words, and its corners' radius.
  final double inset, words, round;

  /// Where the words start, from the column's side.
  double get start => inset + words;
}

/// Where a [GlassSplitView]'s sidebar of tabs that comes over the page grows from, and goes back to: the glass of its [GlassTabBar.strip],
/// which says where it lies and lies hidden while the sidebar is out.
class StripSource extends ChangeNotifier {
  /// Where the strip's glass lay on the screen when it was painted last; null until then.
  Rect? rect;

  /// The strip's kind of glass and its tint, which the sidebar's glass starts from and ends in.
  ({GlassKind kind, Color? tint}) glass = (kind: GlassKind.regular, tint: null);

  /// The strip's Show Sidebar, where the keyboard goes back to with the sidebar; null without one.
  FocusNode? button;

  // The layer that the strip's names and Show Sidebar are painted on.
  _RenderWords? _words;

  /// A picture of the strip's names and Show Sidebar as they were last painted, and where they lie on its glass; null until it is taken.
  ({ui.Image image, Rect at})? get words => _picture;
  ({ui.Image image, Rect at})? _picture;

  /// Takes [words] again from what was painted last, at [ratio] pixels a point, and says whether it could: not where they have not been
  /// painted as they are.
  bool takeWords(double ratio) {
    final box = _words, strip = rect;
    if (box == null || strip == null || !box.attached || !box.hasSize) {
      return false;
    }
    if (!box.painted) return false;
    final image = box.toImageSync(pixelRatio: ratio), old = _picture?.image;
    // The old one may be on the screen until the next frame.
    if (old != null) {
      SchedulerBinding.instance.addPostFrameCallback((_) => old.dispose());
    }
    _picture = (
      image: image,
      at: (box.localToGlobal(Offset.zero) - strip.topLeft) & box.size,
    );
    return true;
  }

  @override
  void dispose() {
    _picture?.image.dispose();
    _picture = null;
    super.dispose();
  }

  /// Whether the sidebar is out, the strip hidden under it.
  bool get hidden => _hidden;
  bool _hidden = false;
  set hidden(bool value) {
    if (value == _hidden) return;
    _hidden = value;
    notifyListeners();
  }

  /// The source of the nearest split view around [context].
  static StripSource? of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<StripScope>()?.source;
}

/// Hands a split view's [StripSource] to the strip in [child].
class StripScope extends InheritedWidget {
  /// Hands [source] to the strip in [child].
  const StripScope({super.key, required this.source, required super.child});

  /// Where the strip says it lies.
  final StripSource source;

  @override
  bool updateShouldNotify(StripScope old) => old.source != source;
}

/// A strip's glass: it tells the split view's [StripSource] where it lies and what it is, and hides while the sidebar is out.
class StripMark extends StatelessWidget {
  /// Marks [child], glass of [kind] and [tint], as the strip's glass.
  const StripMark({
    super.key,
    this.kind = GlassKind.regular,
    this.tint,
    required this.child,
  });

  /// The strip's kind of glass.
  final GlassKind kind;

  /// The strip's tint, if it has one.
  final Color? tint;

  /// The strip's glass.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final source = StripSource.of(context);
    if (source == null) return child;
    source.glass = (kind: kind, tint: tint);
    return _Spot(
      source: source,
      child: ListenableBuilder(
        listenable: source,
        // Hidden, it is still painted, all but unseen, so that the sidebar going back into it can take a picture of its names as they are.
        // The shade over the page keeps it from a screen reader meanwhile.
        builder: (context, child) => IgnorePointer(
          ignoring: source.hidden,
          child: Opacity(opacity: source.hidden ? 1 / 255 : 1, child: child),
        ),
        child: child,
      ),
    );
  }
}

/// What lies on a strip's glass, its names and Show Sidebar, on a layer of its own when [on]: a sidebar that grows out of the strip carries
/// a picture of them as they fade, and brings it back as it goes back in.
class StripWords extends StatelessWidget {
  /// Puts [child] on a layer of its own when [on].
  const StripWords({super.key, required this.on, required this.child});

  /// Whether it lies on a strip.
  final bool on;

  /// The names and Show Sidebar.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final source = StripSource.of(context);
    return on && source != null ? _Words(source: source, child: child) : child;
  }
}

class _Words extends SingleChildRenderObjectWidget {
  const _Words({required this.source, super.child});

  final StripSource source;

  @override
  _RenderWords createRenderObject(BuildContext context) => _RenderWords(source);

  @override
  void updateRenderObject(BuildContext context, _RenderWords renderObject) =>
      renderObject.source = source;
}

class _RenderWords extends RenderRepaintBoundary {
  _RenderWords(this._source);

  StripSource _source;
  set source(StripSource value) {
    if (value == _source) return;
    if (_source._words == this) _source._words = null;
    _source = value;
    if (attached) value._words = this;
  }

  // Whether it has a layer painted as it is now, to take a picture of.
  bool get painted {
    var painted = layer != null;
    assert(() {
      painted = painted && !debugNeedsPaint;
      return true;
    }());
    return painted;
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _source._words = this;
  }

  @override
  void detach() {
    if (_source._words == this) _source._words = null;
    super.detach();
  }
}

class _Spot extends SingleChildRenderObjectWidget {
  const _Spot({required this.source, super.child});

  final StripSource source;

  @override
  _RenderSpot createRenderObject(BuildContext context) => _RenderSpot(source);

  @override
  void updateRenderObject(BuildContext context, _RenderSpot renderObject) =>
      renderObject.source = source;
}

// Says where it lies each time it is painted, hidden or not.
class _RenderSpot extends RenderProxyBox {
  _RenderSpot(this.source);

  StripSource source;

  @override
  void paint(PaintingContext context, Offset offset) {
    source.rect = localToGlobal(Offset.zero) & size;
    super.paint(context, offset);
  }
}

// Lays its child out where it stands, and has it drawn and found in the overlay, above what lies over the page (an inspector's glass): so the
// bar places it by the size it has in the same picture.
class _Lift extends StatefulWidget {
  const _Lift({required this.child});

  final Widget child;

  @override
  State<_Lift> createState() => _LiftState();
}

class _LiftState extends State<_Lift> {
  final _link = LayerLink();
  final _shown = OverlayPortalController();
  final _place = GlobalKey();

  @override
  void initState() {
    super.initState();
    _shown.show();
  }

  @override
  Widget build(BuildContext context) => OverlayPortal(
    controller: _shown,
    overlayChildBuilder: (context) => _LiftedOver(link: _link, place: _place),
    child: CompositedTransformTarget(
      link: _link,
      child: _Lifted(
        key: _place,
        child: RepaintBoundary(child: widget.child),
      ),
    ),
  );
}

// The place of what [_LiftedOver] draws. Nothing is seen or touched here.
class _Lifted extends SingleChildRenderObjectWidget {
  const _Lifted({super.key, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderLifted();
}

class _RenderLifted extends RenderProxyBox {
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) => false;

  @override
  void paint(PaintingContext context, Offset offset) {}
}

// Draws what is laid out at [place] there, with the layer that [link] is on the page, and not at all while that isn't painted.
class _LiftedOver extends LeafRenderObjectWidget {
  const _LiftedOver({required this.link, required this.place});

  final LayerLink link;
  final GlobalKey place;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderLiftedOver(link, place);
}

class _RenderLiftedOver extends RenderBox {
  _RenderLiftedOver(this._link, this._place);

  final LayerLink _link;
  final GlobalKey _place;

  RenderBox? get _lifted => switch (_place.currentContext?.findRenderObject()) {
    final _RenderLifted place when place.attached && place.hasSize =>
      place.child,
    _ => null,
  };

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  bool get alwaysNeedsCompositing => true;

  // It lies elsewhere than its own box.
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final lifted = _link.leader == null ? null : _lifted;
    return lifted != null &&
        result.addWithPaintTransform(
          transform: lifted.getTransformTo(this),
          position: position,
          hitTest: (result, at) => lifted.hitTest(result, position: at),
        );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final lifted = _lifted;
    if (lifted == null) return layer = null;
    context.pushLayer(
      layer ??= FollowerLayer(link: _link, showWhenUnlinked: false),
      (context, offset) => context.paintChild(lifted, offset),
      Offset.zero,
      // Where it ends up isn't known here.
      childPaintBounds: Rect.largest,
    );
  }

  @override
  FollowerLayer? get layer => super.layer as FollowerLayer?;
}

/// The sidebar's symbol, drawn in the icon's colour: a window with a narrow pane at its start, the pane's three lines of words in it.
class SidebarGlyph extends StatelessWidget {
  /// Creates it.
  const SidebarGlyph({super.key, this.grown = 1});

  /// How large it is against its own size, where names beside it have grown with the text.
  final double grown;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context),
        size = theme.size ?? 24,
        across =
            grown *
            (theme.applyTextScaling ?? false
                ? MediaQuery.textScalerOf(context).scale(size)
                : size),
        scale = across / size * Sizes.of(context).sign;
    return CustomPaint(
      size: Size.square(across),
      painter: _SidebarPainter(
        theme.color ?? const Color(0xFF000000),
        Directionality.of(context) == TextDirection.rtl,
        scale,
      ),
    );
  }
}

class _SidebarPainter extends CustomPainter {
  const _SidebarPainter(this.color, this.rtl, this.scale);

  final Color color;
  final bool rtl;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    if (rtl) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    final c = size.center(Offset.zero),
        w = 11.5 * scale,
        h = 9 * scale,
        line = 1.8 * scale;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = line
      ..strokeCap = StrokeCap.round;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: c, width: 2 * w, height: 2 * h),
        Radius.circular(3.6 * scale),
      ),
      stroke,
    );
    final pane = c.dx - w + 7.6 * scale;
    canvas.drawLine(Offset(pane, c.dy - h), Offset(pane, c.dy + h), stroke);
    for (var i = 0; i < 3; i++) {
      final y = c.dy - h + (3.4 + 2.6 * i) * scale;
      canvas.drawLine(
        Offset(c.dx - w + 2.8 * scale, y),
        Offset(pane - 2.4 * scale, y),
        stroke..strokeWidth = line * .8,
      );
    }
  }

  @override
  bool shouldRepaint(_SidebarPainter old) =>
      old.color != color || old.rtl != rtl || old.scale != scale;
}

class _Chevron extends StatelessWidget {
  const _Chevron();

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context),
        size = theme.size ?? 24,
        across = theme.applyTextScaling ?? false
            ? MediaQuery.textScalerOf(context).scale(size)
            : size,
        scale = across / size * Sizes.of(context).sign;
    return CustomPaint(
      size: Size.square(across),
      painter: _ChevronPainter(
        theme.color ?? const Color(0xFF000000),
        Directionality.of(context) == TextDirection.rtl,
        scale,
      ),
    );
  }
}

class _ChevronPainter extends CustomPainter {
  const _ChevronPainter(this.color, this.rtl, this.scale);

  final Color color;
  final bool rtl;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero),
        w = 4.4 * scale,
        h = 8.3 * scale,
        s = rtl ? -1.0 : 1.0;
    canvas.drawPath(
      Path()
        ..moveTo(c.dx + s * w, c.dy - h)
        ..lineTo(c.dx - s * w, c.dy)
        ..lineTo(c.dx + s * w, c.dy + h),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4 * scale
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_ChevronPainter old) =>
      old.color != color || old.rtl != rtl || old.scale != scale;
}

// The sign of a bar's menu of the buttons that have gone. On iOS and iPadOS three dots 4 points across, 7.8 apart, as Apple's (12 pixels,
// 23.5 apart at 3x); with a Mac's sizes a », as a Mac's toolbar has, pointing to the end the bar runs out at.
class _Ellipsis extends StatelessWidget {
  const _Ellipsis();

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context),
        size = theme.size ?? 24,
        across = theme.applyTextScaling ?? false
            ? MediaQuery.textScalerOf(context).scale(size)
            : size,
        scale = across / size * Sizes.of(context).sign;
    return CustomPaint(
      size: Size.square(across),
      painter: _EllipsisPainter(
        theme.color ?? const Color(0xFF000000),
        scale,
        mac: macSizesAt(context),
        rtl: Directionality.of(context) == TextDirection.rtl,
      ),
    );
  }
}

class _EllipsisPainter extends CustomPainter {
  const _EllipsisPainter(
    this.color,
    this.scale, {
    required this.mac,
    required this.rtl,
  });

  final Color color;
  final double scale;
  final bool mac, rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero), paint = Paint()..color = color;
    if (!mac) {
      for (final i in const [-1, 0, 1]) {
        canvas.drawCircle(c.translate(i * 7.8 * scale, 0), 2 * scale, paint);
      }
      return;
    }
    // Two chevrons pointing to the end, at the weight of the bar's other signs.
    final w = 3 * scale, h = 4.6 * scale, s = rtl ? -1.0 : 1.0;
    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8 * scale
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final i in const [-1, 1]) {
      final x = c.dx + s * i * 2.6 * scale;
      canvas.drawPath(
        Path()
          ..moveTo(x - s * w / 2, c.dy - h)
          ..lineTo(x + s * w / 2, c.dy)
          ..lineTo(x - s * w / 2, c.dy + h),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_EllipsisPainter old) =>
      old.color != color ||
      old.scale != scale ||
      old.mac != mac ||
      old.rtl != rtl;
}

// A group's glass and the circle of its ··· beside it, [gap] apart, as in a toolbar along the bottom on iOS: the circle stands there where
// the buttons don't all fit in the room the group has, or [always]; the glass then has the room less the circle. Where none of them fits the
// circle stands alone.
class _Apart extends MultiChildRenderObjectWidget {
  const _Apart({
    required this.gap,
    required this.always,
    required super.children,
  });

  final double gap;
  final bool always;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderApart(
    gap: gap,
    always: always,
    rtl: Directionality.of(context) == TextDirection.rtl,
  );

  @override
  void updateRenderObject(BuildContext context, _RenderApart renderObject) {
    renderObject
      ..gap = gap
      ..always = always
      ..rtl = Directionality.of(context) == TextDirection.rtl;
  }
}

class _ApartData extends ContainerBoxParentData<RenderBox> {}

class _RenderApart extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ApartData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ApartData> {
  _RenderApart({required this._gap, required this._always, required this._rtl});

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  bool _always;
  set always(bool value) {
    if (value == _always) return;
    _always = value;
    markNeedsLayout();
  }

  bool _rtl;
  set rtl(bool value) {
    if (value == _rtl) return;
    _rtl = value;
    markNeedsLayout();
  }

  // Whether the circle stands, and whether it stands alone, as the last layout found.
  bool _shown = false, _alone = false;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ApartData) child.parentData = _ApartData();
  }

  RenderBox get _glass => firstChild!;
  RenderBox get _circle => lastChild!;

  bool _needs(double room, double height) =>
      _always ||
      _glass.getMaxIntrinsicWidth(height) > room + precisionErrorTolerance;

  // Glass is as wide as high at least; without a button on it there are only its edges.
  static bool _bare(Size glass) => glass.width < glass.height;

  @override
  void performLayout() {
    final loose = constraints.loosen();
    final circle = (_circle..layout(loose, parentUsesSize: true)).size;
    _shown = _needs(constraints.maxWidth, constraints.maxHeight);
    final glass =
        (_glass..layout(
              _shown
                  ? loose.copyWith(
                      maxWidth: math.max(
                        constraints.maxWidth - _gap - circle.width,
                        0,
                      ),
                    )
                  : loose,
              parentUsesSize: true,
            ))
            .size;
    _alone = _shown && _bare(glass);
    size = constraints.constrain(_whole(glass, circle, shown: _shown));
    (_glass.parentData! as _ApartData).offset = Offset(
      _rtl ? size.width - glass.width : 0,
      (size.height - glass.height) / 2,
    );
    (_circle.parentData! as _ApartData).offset = Offset(
      _rtl ? 0 : size.width - circle.width,
      (size.height - circle.height) / 2,
    );
  }

  Size _whole(Size glass, Size circle, {required bool shown}) => shown
      ? Size(
          circle.width + (_bare(glass) ? 0 : glass.width + _gap),
          math.max(glass.height, circle.height),
        )
      : glass;

  @override
  double computeMinIntrinsicWidth(double height) =>
      _circle.getMaxIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _glass.getMaxIntrinsicWidth(height) +
      (_always ? _gap + _circle.getMaxIntrinsicWidth(height) : 0);

  @override
  double computeMinIntrinsicHeight(double width) => math.max(
    _glass.getMinIntrinsicHeight(width),
    _circle.getMinIntrinsicHeight(width),
  );

  @override
  double computeMaxIntrinsicHeight(double width) => math.max(
    _glass.getMaxIntrinsicHeight(width),
    _circle.getMaxIntrinsicHeight(width),
  );

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final circle = _circle.getDryLayout(constraints.loosen());
    final shown = _needs(constraints.maxWidth, constraints.maxHeight);
    final glass = _glass.getDryLayout(
      shown
          ? constraints.loosen().copyWith(
              maxWidth: math.max(constraints.maxWidth - _gap - circle.width, 0),
            )
          : constraints.loosen(),
    );
    return constraints.constrain(_whole(glass, circle, shown: shown));
  }

  @override
  bool paintsChild(RenderBox child) => child == _circle ? _shown : !_alone;

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in [_glass, _circle]) {
      if (!paintsChild(child)) continue;
      context.paintChild(
        child,
        (child.parentData! as _ApartData).offset + offset,
      );
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in [_circle, _glass]) {
      if (!paintsChild(child)) continue;
      final at = (child.parentData! as _ApartData).offset;
      if (result.addWithPaintOffset(
        offset: at,
        position: position,
        hitTest: (result, p) => child.hitTest(result, position: p),
      )) {
        return true;
      }
    }
    return false;
  }

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) =>
      [_glass, _circle].where(paintsChild).forEach(visitor);
}

/// The bar at the top of a screen: a title in the middle, and buttons of glass at its start and end. The bar itself has no glass; what
/// scrolls under it shows between the buttons, as on iOS.
///
/// It lies under the top of the safe area and 20 points from the sides. With [large], the title stands large under the buttons, at the
/// start, and the bar is higher. Given the [controller] of what scrolls under it, the large title goes up with the page, and once it has
/// gone under the buttons the small title comes in its place, in the middle; it goes the other way back.
///
/// [leading] and [trailing] are mostly [GlassButtonGroup]s, 12 points apart; buttons in one group share their glass. Needs a [GlassScope] above it.
///
/// ```dart
/// GlassNavigationBar(
///   title: const Text('Coast'),
///   leading: [GlassButtonGroup(items: [GlassBarItem.back(onPressed: () => Navigator.pop(context))])],
///   trailing: [GlassButtonGroup(items: [share, more])],
/// )
/// ```
class GlassNavigationBar extends StatefulWidget {
  /// Creates a navigation bar.
  const GlassNavigationBar({
    super.key,
    this.title,
    this.subtitle,
    this.titleMenu = const [],
    this.rename,
    this.leading = const [],
    this.trailing = const [],
    this.large = false,
    this.titleInRow = false,
    this.smallTitle = true,
    this.controller,
    this.hidesOnScroll = false,
    this.backOnScrollUp = true,
    this.scrollEdge = true,
    GlassScrollEdgeStyle? scrollEdgeStyle,
    this.scrollEdgeColor,
    this.shown = true,
    this.search,
    this.searchStays = false,
    this.searchInMiddle = false,
    this.brightness,
  }) : _edgeStyle = scrollEdgeStyle;

  // [bar] over a page whose list its room has found by itself.
  GlassNavigationBar._over(GlassNavigationBar bar, FoundScroll this.controller)
    : title = bar.title,
      subtitle = bar.subtitle,
      titleMenu = bar.titleMenu,
      rename = bar.rename,
      leading = bar.leading,
      trailing = bar.trailing,
      large = bar.large,
      titleInRow = bar.titleInRow,
      smallTitle = bar.smallTitle,
      hidesOnScroll = bar.hidesOnScroll,
      backOnScrollUp = bar.backOnScrollUp,
      scrollEdge = bar.scrollEdge,
      _edgeStyle = bar._edgeStyle,
      scrollEdgeColor = bar.scrollEdgeColor,
      shown = bar.shown,
      search = bar.search,
      searchStays = bar.searchStays,
      searchInMiddle = bar.searchInMiddle,
      brightness = bar.brightness,
      super(key: bar.key);

  /// The title, mostly a [Text]: 17 points semibold, or 15 over a [subtitle]; 34 points bold when [large], or 22 over a [subtitle] with
  /// [titleInRow].
  final Widget? title;

  /// Words under the title in a soft grey, on one line: 12 points under the small title, 11 under a [large] one, which then stands a
  /// little lower in a bar a little higher, as iOS's navigation subtitle does.
  final Widget? subtitle;

  /// What can be done with what the [title] names, a document or a project, in a menu that the title opens: a disc with an arrow stands after
  /// it. As on iOS a [large] title has none; the small one that comes in its place has.
  final List<GlassMenuItem> titleMenu;

  /// Lets the title be renamed where it stands, by a row Rename at the head of its menu. On a phone the field takes the bar's whole row and
  /// the buttons are away meanwhile; on an iPad and with a Mac's sizes it stands in the title's place beside them.
  ///
  /// ```dart
  /// GlassNavigationBar(
  ///   title: Text(project.name),
  ///   rename: GlassRename(name: project.name, onRenamed: (name) => setState(() => project.name = name)),
  /// )
  /// ```
  final GlassRename? rename;

  /// What lies at the start: groups of buttons.
  final List<Widget> leading;

  /// What lies at the end: groups of buttons.
  final List<Widget> trailing;

  /// Whether the title stands large under the buttons, or with [titleInRow] beside them.
  ///
  /// Under the buttons it goes up with the page. Let go of halfway, the page moves on until the title is gone or whole again, whichever is
  /// nearer.
  final bool large;

  /// Whether a [large] title stands in the row of the buttons, at its start, rather than under them, as in Apple's Music and App Store: the
  /// page starts right under the row then. A title too long for the room the buttons leave is drawn smaller, then cut short. It stays where
  /// it is as the page moves: once the page leaves its top it gives way to the small title, and comes back there. In a bar that
  /// [hidesOnScroll] it goes and comes back with the bar.
  final bool titleInRow;

  /// Whether the small title shows in the middle of the bar; with [large], once the large one has gone under the buttons. Off where
  /// something else holds the middle, as an iPad's tabs along the top do: a page with a [large] title then goes under them with no title
  /// there, and one without has its title on a line of its own under the buttons, in the middle, the bar [lineHeight] higher.
  final bool smallTitle;

  /// What scrolls under the bar, for a [large] title to go up with it, and for the soft edge to come once something is under the bar. A tap on
  /// an iPhone's status bar takes it to its top.
  ///
  /// In a [GlassBarRoom] the bar finds it by itself: the list of the page that is in sight and begins under the bar. Give it where another list
  /// counts, or where the bar lies in no [GlassBarRoom].
  final ScrollController? controller;

  // Whether nothing is known to scroll under the bar.
  bool get _overNothing => switch (controller) {
    null => true,
    final FoundScroll found => found.none,
    _ => false,
  };

  /// Whether the bar goes away while the page of [controller] scrolls down, as on iOS, and comes back, by the rules a [GlassTabBar] that
  /// [GlassTabBar.shrinksOnScroll] follows its page by. Under a finger its title and buttons go up with the page, softening and fading as
  /// they go, and the soft edge under it goes with them; once a scroll down in one go has taken the bar's height, past a [large] title, it
  /// stays away, and let go of before that it comes back. It comes back once the page is scrolled up 16 points ([backOnScrollUp]), at the top,
  /// where a finger pulls the page on past its end, and when a key brings the focus to one of its buttons. It stays while one of its menus is
  /// open, while something in it has the focus, while another page or a sheet lies over its own, on a page too short to scroll the bar's
  /// height, and with a Mac's sizes, as Apple's bars do there. Off by default, as on iOS. With a [search] under its title, the search goes
  /// in first as the page is scrolled and the bar goes after it, and comes back without it; one that [searchStays] goes up with the bar to
  /// just under the status bar and stays there, as iOS's does.
  final bool hidesOnScroll;

  /// Whether a bar that [hidesOnScroll] comes back as soon as its page is scrolled up 16 points, as iOS's does; otherwise only at the top.
  /// On by default, where a tab bar's [GlassTabBar.backOnScrollUp] is off: iOS brings its bar at the top back on the way up, while the tab
  /// bar of Apple's own apps (Music, on an iPhone) comes back only at the top.
  final bool backOnScrollUp;

  /// Whether what scrolls under the bar is blurred and veiled, so that the bar stands clear of it, as on iOS. Without a [controller], and in a
  /// [GlassBarRoom] without a list, the edge is always there; over a page that doesn't scroll, turn it off.
  final bool scrollEdge;

  /// How what scrolls under the bar is veiled. Without one it is as an iPhone shows it by itself: [GlassScrollEdgeStyle.hard], an even veil
  /// down to the bar's foot, and [GlassScrollEdgeStyle.soft] with a [search] that stays under the title ([searchStays]) or is open. Take
  /// [GlassScrollEdgeStyle.soft] over a page of one colour or one picture that should run on unbroken up to the top: its veil is the page's own
  /// colour, and it thins out past the bar's foot. With a Mac's sizes it is as a Mac shows it: an even veil by itself, the same
  /// with [GlassScrollEdgeStyle.soft], and one that covers far more with [GlassScrollEdgeStyle.hard]: take that where words under the bar are
  /// in the way. This is hard where none was given.
  GlassScrollEdgeStyle get scrollEdgeStyle =>
      _edgeStyle ?? GlassScrollEdgeStyle.hard;
  final GlassScrollEdgeStyle? _edgeStyle;

  /// The colour what scrolls under the bar fades to. When null, a hard edge's is white on a light page and near black on a dark one, as iOS's is
  /// over a grouped list's grey too, and a soft edge's, and that of one you made hard with a Mac's sizes, is the colour that fills the page of the [GlassBarRoom], such as a [GlassList]'s grey,
  /// where the bar can tell it, and white or black where it can't. Give a page's own colour only where the page is painted in it.
  final Color? scrollEdgeColor;

  /// Whether it is there. While a [GlassToolbarSearch] is open, Apple's bar fades out, and back in as the search ends: give this what its
  /// `onOpenChanged` says. The page of a [GlassBarRoom] goes up into the bar's place. While the bar is away no finger, key
  /// or screen reader finds it.
  final bool shown;

  /// A search under the title, for a bar in a [GlassBarRoom]. Under a small title it is there at first and goes in as the page is
  /// scrolled; under a [large] one it lies hidden until the page is pulled down, as on iOS. A pull brings it out again. Used, it goes up
  /// into the bar's place, and the page with it. On a Mac it stands at the bar's end. Leave [shown] as it is.
  ///
  /// The page is pulled by what the [controller] scrolls, or by the list that the bar finds without one; where there is neither, the search is
  /// always there. With [searchStays] it is always there too.
  final GlassToolbarSearch? search;

  /// Whether the [search] is there without a pull, and stays under the bar's buttons as the page is scrolled. Under a bar that
  /// [hidesOnScroll] it is a flat grey capsule till it has gone up into the bar's place, and glass from there till the page is back at its top.
  /// What scrolls under such a bar fades to the page's own colour and thins out behind the field ([scrollEdgeStyle]), as on iOS.
  final bool searchStays;

  /// Whether on an iPad the [search] lies in the middle of the bar, in all the room between the title, which goes to the start, and the
  /// buttons at the end, as iOS's toolbar principal placement; the bar then needs no [GlassBarRoom] for it. On a phone it is under the
  /// title and on a Mac at the bar's end all the same.
  final bool searchInMiddle;

  // The search in the middle of the bar at [context], if it is there.
  GlassToolbarSearch? _middleSearch(BuildContext context) =>
      searchInMiddle &&
          !macSizesAt(context) &&
          MediaQuery.sizeOf(context).shortestSide >= 600
      ? search
      : null;

  /// Light or dark words; the platform's when null.
  final Brightness? brightness;

  // Measured on Apple's.
  /// How much higher the bar is with a large title on a phone, 10 points less on an iPad (168 against 116 under the safe area of 62; the
  /// title's words 13.67 under the buttons' row and 40.67 high). At a larger size of text it is [largeHeightOf].
  static const largeHeight = 62.0;

  /// [largeHeight] at [context]'s size of text: from the largest of the usual sizes on it is higher, as much as the title's letters need. A
  /// page that lays out room for the bar adds this for a large title, and nothing for one in the row of the buttons ([titleInRow]).
  static double largeHeightOf(BuildContext context) =>
      largeHeight + _LargeWords.of(context).more;
  static const _largeWords = 34.0;

  // Measured on Apple's: in the row of the buttons a large title over a subtitle is 22 points, the two of them 40 high in the row's middle.
  static const _overSubtitle = 22.0;

  // Measured on Apple's, over every kind of list: a subtitle under a large title makes the bar 19.33 higher (193.33 against 174 under a safe
  // area of 68) and the title stand 3 lower; the line of its 11 points starts 38.33 under the title's top, 16 in.
  static const _largeSub = 19.33;
  static double _largeSubOf(BuildContext context) =>
      _largeSub + (_LargeWords.of(context).under - 11) * 1.2;

  // Measured on Apple's.
  /// How much higher the bar is where its title has a line of its own under the buttons (the title's words 21.5 under the buttons and 21
  /// high, in the middle of the window).
  static const lineHeight = 44.0;

  // Measured on an iPhone on its side (iOS 27.2): with no status bar and nothing above it, iOS still keeps the bar's 44-point buttons
  // 24 points from the top (their circle 24 to 68); upright, they start right under the status bar.
  /// How far below the top of a phone's window the buttons start where the window has nothing above it, as a browser's has not.
  static const bareTop = 24.0;

  /// Where the bar's buttons start: under the safe area's top, or [bareTop] down on a phone whose window has none. A page that lays out
  /// room for the bar takes its top from here.
  static double topOf(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return top > 0 || _padRow(context) ? top : bareTop;
  }

  // Measured on Apple's, on a phone and on an iPad: a page starts 10 points under the buttons' row of 44 (122 under a safe area of 68, 86 under
  // 32), and 52 further down under a large title (174 and 138). An iPad's bar has 10 points over its buttons where there is no safe area.
  static double _buttonsTop(BuildContext context) =>
      math.max(topOf(context), _padRow(context) ? 10 : 0);
  double _roomIn(BuildContext context) =>
      _buttonsTop(context) +
      54 +
      (title == null || large && titleInRow
          ? 0
          : large
          ? largeHeightOf(context) -
                10 +
                (subtitle != null ? _largeSubOf(context) : 0)
          : smallTitle
          ? 0
          : lineHeight);

  @override
  State<GlassNavigationBar> createState() => _GlassNavigationBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('large', value: large, ifTrue: 'large'))
      ..add(
        IterableProperty(
          'titleMenu',
          titleMenu.map((item) => item.label),
          ifEmpty: null,
        ),
      )
      ..add(
        DiagnosticsProperty<GlassRename>('rename', rename, defaultValue: null),
      )
      ..add(FlagProperty('titleInRow', value: titleInRow, ifTrue: 'in the row'))
      ..add(
        FlagProperty('search', value: search != null, ifTrue: 'with a search'),
      )
      ..add(
        FlagProperty(
          'searchInMiddle',
          value: searchInMiddle,
          ifTrue: 'in the middle',
        ),
      )
      ..add(
        FlagProperty(
          'hidesOnScroll',
          value: hidesOnScroll,
          ifTrue: 'hides on scroll',
        ),
      )
      ..add(IntProperty('leading', leading.length))
      ..add(IntProperty('trailing', trailing.length));
  }
}

// The bar as one thing to a screen reader, without the [left] and [right] of it that lie beside the page.
class _Heard extends SingleChildRenderObjectWidget {
  const _Heard({required this.left, required this.right, super.child});

  final double left, right;

  @override
  _RenderHeard createRenderObject(BuildContext context) =>
      _RenderHeard(left, right);

  @override
  void updateRenderObject(BuildContext context, _RenderHeard renderObject) =>
      renderObject.keep(left, right);
}

class _RenderHeard extends RenderProxyBox {
  _RenderHeard(this._left, this._right);

  double _left, _right;
  void keep(double left, double right) {
    if (left == _left && right == _right) return;
    _left = left;
    _right = right;
    markNeedsSemanticsUpdate();
  }

  // Behind a sidebar a bar is wider than its page. The page's edges cut the whole of it to the same width all the way in from the side, and
  // Flutter tells what is in a node of a new cut only where that has another size: the buttons at the bar's end stayed cut off.
  @override
  Rect get semanticBounds => Rect.fromLTRB(
    _left,
    0,
    math.max(_left, size.width - _right),
    size.height,
  );

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config
      ..isSemanticBoundary = true
      ..explicitChildNodes = true;
  }
}

class _GlassNavigationBarState extends State<GlassNavigationBar>
    with TickerProviderStateMixin, NamedBar
    implements LargeTitle {
  // The first words in the title, whatever that is made of.
  @override
  String? get titleWords {
    final title = widget.title;
    String? words;
    void read(Element element) {
      if (words != null) return;
      switch (element.widget) {
        case Text(:final semanticsLabel?):
          words = semanticsLabel;
        case RichText(:final text):
          words = text.toPlainText();
        default:
          element.visitChildren(read);
      }
    }

    void find(Element element) {
      if (words != null) return;
      identical(element.widget, title)
          ? read(element)
          : element.visitChildren(find);
    }

    if (title != null) (context as Element).visitChildren(find);
    return words?.trim();
  }

  // The soft grey of a subtitle (138, 138, 142 on white, 141 on black; 99, 99, 105 and 164, 164, 171).
  static const _soft = Tones(
    Color(0x993C3C43),
    Color(0x99EBEBF5),
    Color(0xCC3C3C43),
    Color(0xB3EBEBF5),
  );

  // How much of the bar a search in it takes.
  final _searchRoom = SearchRoom();

  // The field the title is renamed in: its own key each time, while it is there, and while it fades out. What it began with.
  GlobalKey<BarNameFieldState>? _field;
  bool _renaming = false;
  String _named = '';
  // Around the title, to give it the keyboard back.
  final _titleKeys = FocusNode(
    debugLabel: 'GlassNavigationBar title',
    canRequestFocus: false,
    skipTraversal: true,
  );

  void _rename() => setState(() {
    _field = GlobalKey();
    _renaming = true;
    _named = widget.rename!.name;
  });

  // The app is told the name, and may build for it: not while it builds, as with another list under the bar.
  void _keepName() {
    void keep() => _field?.currentState?.keep();
    final scheduler = SchedulerBinding.instance;
    scheduler.schedulerPhase == SchedulerPhase.persistentCallbacks
        ? scheduler.addPostFrameCallback((_) => keep())
        : keep();
  }

  void _renamed(String? name, {required bool keys}) {
    if (!mounted || !_renaming) return;
    setState(() => _renaming = false);
    if (name != null && name != _named) widget.rename?.onRenamed(name);
    if (!keys) return;
    // The title is there again from the next frame on.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) _titleKeys.traversalDescendants.firstOrNull?.requestFocus();
    });
  }

  // How far the small title has come in place of the large one. In the row of the buttons the one fades into the other in .25 s, quickly at
  // first (half way after .08 s, nine tenths after .18 s, both ways).
  late final _small = AnimationController(
    vsync: this,
    value: widget.large ? 0 : 1,
  );

  // Measured on Apple's, under a slow finger: under the buttons the large title is gone in .16 s and back in .17, evenly. The small one comes on
  // a spring, half after .11 s and nine tenths after .25, and goes more slowly, half after .2 s and nine tenths after .45.
  static const _comes = Duration(milliseconds: 400),
      _goes = Duration(milliseconds: 700);
  late final _smallUnder = CurvedAnimation(
    parent: _small,
    curve: const _Settles(),
    reverseCurve: const _Settles().flipped,
  );
  late final _largeUnder = CurvedAnimation(
    parent: _small,
    curve: const Interval(0, .16 / .4, curve: Curves.easeInOut),
    reverseCurve: const Interval(0, .17 / .7, curve: Curves.easeInOut).flipped,
  );
  late final _smallInRow = CurvedAnimation(
    parent: _small,
    curve: Curves.easeOut,
    reverseCurve: Curves.easeIn,
  );

  // How much of the small title there is to see, and how much of the large one there isn't.
  Animation<double> get _smallSeen => _inRow ? _smallInRow : _smallUnder;
  Animation<double> get _largeGone => _inRow ? _smallInRow : _largeUnder;

  // How far a bar that hides on scroll has gone, from 0 there to 1 away. Under a finger it goes with the page; otherwise, and once let go of, it
  // goes in .18 s and comes back in .25 s (Apple's: gone 11 frames after it starts, back in 15). Whether it is away, as the page's
  // rules say ([PageFollow]).
  late final _ride = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
    reverseDuration: const Duration(milliseconds: 250),
  )..addListener(_rode);
  bool _gone = false;
  PageFollow? _page;
  // Whether it went with the page since it was last let go of; whether another page or a sheet lies over its own; what has the focus in
  // it.
  bool _followed = false, _covered = false;
  final _within = FocusNode(
    debugLabel: 'GlassNavigationBar',
    canRequestFocus: false,
    skipTraversal: true,
  );
  // How far the bar goes up. On an iPad too: 86 under a safe area of 32, gone it leaves the 32.
  static const _high = GlassScrollEdge.foot;

  // A column of an iPad's split view is 340 points wide; the least window, 375.
  static const _narrow = 420.0;

  // Whether a group of the bar's buttons has some in its menu: then the title goes.
  final _folding = _Folding();

  // On an iPad the large title stands 10 points higher, and the bar is 10 points less high under it (the title's words 76 to 100.5 down, the
  // list's rows from 116).
  double _largeHigh = GlassNavigationBar.largeHeight;
  double _offset = 0;
  bool _nothing = false;
  // How far down the bar goes without its large title.
  double _foot = 0;

  @override
  void initState() {
    super.initState();
    widget.controller?.addListener(_scrolled);
    FocusManager.instance.addListener(_uncover);
    _mark(widget, true);
    _start();
    // A page that is laid out after the bar has its place only then.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted && _at != _offset) setState(_start);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _covers = context.getInheritedWidgetOfExactType<_InRoom>()?.covers
      ?..away = _ride.value;
    _followPage();
  }

  // Over a page that is on its way down as it comes in, as one that comes back, the small title is there from the start.
  void _start() {
    _offset = _at;
    _small.value = _isSmall ? 1 : 0;
  }

  // How far the page under the bar is scrolled.
  double get _at {
    final controller = widget.controller;
    return controller != null &&
            controller.hasClients &&
            controller.positions.length == 1
        ? controller.offset
        : 0.0;
  }

  bool get _isSmall =>
      !widget.large ||
      (_inRow ? !widget.hidesOnScroll && _at > _stays : _at > _largeRoom - .5);

  // How far a page goes until it stands under the bar without the large title. Apple's is small there, as after a touch on the first letter of a
  // list's index.
  double _largeRoom = GlassNavigationBar.largeHeight - 10;

  @override
  double get goneAt => _largeRoom;

  // Whether the large title stands in the row of the buttons.
  bool get _inRow => widget.large && widget.titleInRow;

  // How far the page goes before a large title in the row gives way to the small one. Measured on Apple's: still there at 3 points and gone
  // at 6, and back as the page comes within 4 of its top.
  static const _stays = 4.0;

  // The least a large title in the row is drawn at, of its own size, before it is cut short (Apple's capitals 24.33 high, 14.67 at the least).
  static const _leastLarge = .6;

  // What scrolls under the bar is the page, and gives however short it is; where a large title rides on it, it gives more past its edge
  // (GlassBouncingScrollPhysics), and the page rests with that whole or gone.
  void _mark(GlassNavigationBar bar, bool on) {
    final controller = bar.controller;
    if (controller == null) return;
    markPage(controller, on);
    if (bar.large && !bar.titleInRow) markLargeTitle(controller, this, on);
  }

  @override
  void didUpdateWidget(GlassNavigationBar old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller?.removeListener(_scrolled);
      widget.controller?.addListener(_scrolled);
    }
    if (old.controller != widget.controller ||
        old.large != widget.large ||
        old.titleInRow != widget.titleInRow) {
      _mark(old, false);
      _mark(widget, true);
    }
    BarOwnFlight.before(context);
    // Another document in the bar: what was typed was for the one before.
    if (widget.rename?.name != old.rename?.name) _renaming = false;
    _scrolled();
    _followPage();
  }

  // A bar that hides on scroll follows its page by the rules a tab bar does; with a Mac's sizes it stays, as Apple's do.
  void _followPage() {
    final bar = widget, controller = bar.controller;
    if (!bar.hidesOnScroll || controller == null || macSizesAt(context)) {
      _page?.dispose();
      _page = null;
      _gone = false;
      _ride.value = 0;
      return;
    }
    (_page ??= PageFollow(
        away: _away,
        back: _back,
        moved: _moved,
        settled: _settled,
      ))
      ..down = _high
      ..up = bar.backOnScrollUp ? 16 : null
      ..start = bar.large ? _largeHigh : 0
      ..follow(controller);
  }

  void _rode() {
    setState(() {});
    _covers?.away = _ride.value;
    _tell();
  }

  // What the lists of the page hear of the bar.
  BarCovers? _covers;

  // A search under the title that stays goes up with the bar.
  TitleField? _searchField;
  void _tell() {
    final field = _searchField;
    if (field == null) return;
    void tell() {
      field.ridden = _high * _ride.value;
      // Measured on Apple's: flat while it goes up, it turns into glass once it has taken the bar's place (and flat again only at the top).
      if (widget.hidesOnScroll && field.stays && _ride.value >= 1) {
        field.stop(on: true, moves: Moves.of(context));
      }
    }

    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted && _searchField == field) tell();
      });
    } else {
      tell();
    }
  }

  // Under a finger, and in the throw it gives, the bar goes with the page; a wheel and the keys leave it to go in its own time.
  bool get _riding => _page != null && (_page!.held || _page!.thrown);

  // It stays while one of its menus is open, something in it has the focus, or another page or a sheet lies over its own.
  bool get _held =>
      !_gone &&
      (_within.hasFocus || _covered || GlassUnfold.anyOpenIn(context));

  void _moved(double step) {
    if (!_riding ||
        (_gone && step < 0 && !widget.backOnScrollUp) ||
        (step > 0 && _held)) {
      return;
    }
    _followed = true;
    _ride
      ..stop()
      ..value = (_ride.value + step / _high).clamp(0.0, 1.0);
  }

  void _away() {
    if (_gone || _held) return;
    setState(() => _gone = true);
    if (!_riding) _go(forward: true);
  }

  void _back() {
    if (!_gone && _ride.value == 0) return;
    _page?.restart();
    setState(() => _gone = false);
    if (!_riding) _go(forward: false);
  }

  // Let go of, or come to rest: it goes the rest of the way, as far as it went, or back.
  void _settled() {
    final page = widget.controller;
    if (_page == null ||
        _page!.held ||
        page == null ||
        page.positions.length != 1 ||
        page.position.isScrollingNotifier.value) {
      return;
    }
    // Taken all the way with the page, it stays away.
    if (_followed && _ride.value >= 1) _gone = true;
    _followed = false;
    _go(forward: _gone);
  }

  void _go({required bool forward}) {
    if (Moves.of(context) == Moves.none) {
      _ride.value = forward ? 1 : 0;
    } else if (forward ? _ride.value < 1 : _ride.value > 0) {
      forward ? _ride.forward() : _ride.reverse();
    }
  }

  @override
  void dispose() {
    _mark(widget, false);
    FocusManager.instance.removeListener(_uncover);
    widget.controller?.removeListener(_scrolled);
    _page?.dispose();
    _ride.dispose();
    _within.dispose();
    _titleKeys.dispose();
    _smallInRow.dispose();
    _smallUnder.dispose();
    _largeUnder.dispose();
    _small.dispose();
    _folding.dispose();
    super.dispose();
  }

  void _scrolled() {
    final offset = _at, small = _isSmall, nothing = widget._overNothing;
    if (mounted && (offset != _offset || nothing != _nothing)) {
      // As the page goes, the field does, and the name in it stays.
      final gone = offset != _offset && _renaming;
      setState(() {
        _offset = offset;
        _nothing = nothing;
      });
      if (gone) _keepName();
    }
    if (small ==
        (_small.status == AnimationStatus.forward ||
            _small.status == AnimationStatus.completed)) {
      return;
    }
    const inRow = Duration(milliseconds: 250);
    _small
      ..duration = _inRow ? inRow : _comes
      ..reverseDuration = _inRow ? inRow : _goes;
    if (!mounted || Moves.of(context) == Moves.none) {
      _small.value = small ? 1 : 0;
    } else {
      small ? _small.forward() : _small.reverse();
    }
  }

  // What a key brings the focus to under the bar comes out from under it.
  void _uncover() {
    final part = FocusManager.instance.primaryFocus?.context;
    if (part == null || HardwareKeyboard.instance.logicalKeysPressed.isEmpty) {
      return;
    }
    // The page has scrolled as far as it goes for the part by itself.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      final controller = widget.controller;
      if (!mounted ||
          !part.mounted ||
          controller == null ||
          controller.positions.length != 1) {
        return;
      }
      final page = controller.position, box = part.findRenderObject();
      var over = Scrollable.maybeOf(part);
      while (over != null && over.position != page) {
        over = Scrollable.maybeOf(over.context);
      }
      if (over == null ||
          page.axisDirection != AxisDirection.down ||
          box is! RenderBox) {
        return;
      }
      final foot = (context.findRenderObject()! as RenderBox)
              .localToGlobal(Offset(0, _foot + 8))
              .dy,
          // A plain list's head may stand under the bar.
          hidden = math.max(
            foot - box.localToGlobal(Offset.zero).dy,
            coveredByHead(box),
          );
      if (hidden <= 0 || foot + box.size.height > page.viewportDimension) {
        return;
      }
      page.jumpTo(math.max(page.pixels - hidden, page.minScrollExtent));
    });
  }

  // Each keeps its state by its place from the [end] where more come and go before it.
  static Widget _row(
    BuildContext context,
    List<Widget> children, {
    bool end = false,
  }) => _flowsHeld(context, _line(context, children, end: end));

  static Widget _line(
    BuildContext context,
    List<Widget> children, {
    bool end = false,
    double keep = 0,
  }) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: _betweenIn(context),
    children: [
      // A group whose buttons may go into a menu has the room the others leave.
      for (final (i, child) in children.indexed)
        Flexible(
          // Not a bare number, which an app may use itself.
          key: ValueKey(('group', end ? children.length - i : i)),
          flex: _folds(child) ? 1 : 0,
          child: BesideGlass(
            child: keep > 0 && _folds(child)
                ? LayoutBuilder(
                    builder: (context, room) => ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: math.max(
                          room.maxWidth - keep,
                          Sizes.of(context).key,
                        ),
                      ),
                      child: child,
                    ),
                  )
                : child,
          ),
        ),
    ],
  );

  // A Mac's search at the bar's end has the room that the buttons before it and the title leave.
  List<Widget> _macTrailing(BuildContext context) {
    final all = [...widget.trailing, ?widget.search];
    if (all.lastOrNull case final GlassToolbarSearch search) {
      all.removeLast();
      // Only the groups that can put buttons in a menu give up room for the search.
      final groups = all.where(_folds).length;
      return [
        SearchAtEnd(
          before: all.isEmpty
              ? null
              : (keep) => _line(
                  context,
                  all,
                  end: true,
                  keep: groups == 0 ? 0 : keep / groups,
                ),
          search: search,
          between: _betweenIn(context),
          titled: widget.title != null,
          room: _searchRoom,
        ),
      ];
    }
    _searchRoom.clear();
    return all;
  }

  @override
  Widget build(BuildContext context) {
    final bar = widget,
        room = context.dependOnInheritedWidgetOfExactType<_InRoom>(),
        shown = bar.shown && !(room?.searching ?? false),
        onMac = macSizesAt(context) ? bar.search : null,
        inMiddle = bar._middleSearch(context),
        trailing = macSizesAt(context)
            ? _macTrailing(context)
            : _shared(bar.trailing, _searchRoom),
        title = bar.title,
        searchAtEnd = title != null && trailing.lastOrNull is SearchAtEnd,
        subtitle = bar.subtitle,
        beyond = SplitBarScope.beyondOf(context),
        column = SplitBarScope.underOf(context),
        toggle = SplitBarScope.toggleOf(context);
    var safe = MediaQuery.paddingOf(context)
        .copyWith(top: GlassNavigationBar.topOf(context));
    if (beyond > 0) {
      safe = Directionality.of(context) == TextDirection.rtl
          ? safe.copyWith(left: math.max(safe.left - beyond, 0))
          : safe.copyWith(right: math.max(safe.right - beyond, 0));
    }
    // On an iPad the bar is 64 high, its buttons 10 from the top and from the sides, its title in the middle (circles 9.5 to 54.5 and 9.5
    // in, the title's ink 26 to 38). Under a status bar it starts 10 points higher, its buttons at the safe area's top, and all under it
    // with them (circles 31.5 to 76 under a safe area of 32). On a phone they and the large title keep the phone's side margin.
    final pad = _padRow(context),
        high = pad ? 64.0 : GlassBarPlace.top.height,
        side = pad ? 10.0 : sideMargin(context);
    if (pad) safe = safe.copyWith(top: math.max(safe.top - 10, 0));
    // A segmented control reaches over a phone's row of buttons, above and below: the row has the room for a finger to find all of it.
    final spare = pad ? 0.0 : math.min((barSegmentsHigh - high) / 2, safe.top);
    _foot = safe.top + high + (room?.search ?? 0);
    if (bar.search != null &&
        onMac == null &&
        inMiddle == null &&
        room == null) {
      throw FlutterError(
        "A GlassNavigationBar with a search must be a GlassBarRoom's bar.",
      );
    }
    // How much further down it goes with its search.
    final more = room?.search ?? 0.0;
    if (room?.under?.field != _searchField) {
      _searchField?.ridden = 0;
      _searchField = room?.under?.field;
      _tell();
    }
    _largeHigh = _inRow
        ? 0
        : GlassNavigationBar.largeHeightOf(context) -
              (pad ? 10 : 0) +
              (widget.subtitle != null
                  ? GlassNavigationBar._largeSubOf(context)
                  : 0);
    _largeRoom = _inRow ? 0 : _largeHigh - (pad ? 0 : 10);
    _covered = !(ModalRoute.isCurrentOf(context) ?? true);
    _page
      ?..down = _high
      ..start = bar.large ? _largeHigh : 0;
    // Over a column at the page's end the titles keep off it: the room the column takes at the end of the row of buttons.
    final keep = beyond > 0
        ? math.max(
            beyond -
                side -
                (Directionality.of(context) == TextDirection.rtl
                    ? safe.left
                    : safe.right),
            0.0,
          )
        : 0.0;
    // In a split view whose sidebar is hidden, the bar of the page starts with the button that shows it again; in a narrow one's stack the
    // bar of a column over another starts with Back.
    final show = SplitBarScope.showOf(context),
        back = SplitBarScope.backOf(context);
    // Over a list whose rows stand as a Mac's, the title starts where their words do.
    final over = back == null && (SplitBarScope.desktopRowsOf(context) ?? false)
        ? ColumnRows.desktop.start - side
        : null;
    final leading = [
      if (back != null)
        GlassButtonGroup(
          items: [
            GlassBarItem.back(
              onPressed: back,
              semanticLabel: SplitBarScope.backLabelOf(context),
              // Back to the column before, not to a page.
              pagesBefore: false,
            ),
          ],
        ),
      if (show != null)
        GlassButtonGroup(
          items: [
            GlassBarItem.sidebar(
              onPressed: show,
              semanticLabel: SplitBarScope.showLabelOf(context),
            ),
          ],
        ),
      // Where the split view keeps its own in one place, a key of the bar's that only shows the sidebar gives way to it.
      for (final item in bar.leading)
        if (toggle == null || !_showsSidebar(item)) item,
    ];
    // The room the split view's own Show Sidebar takes at the bar's start, with the gap after it: the bar's buttons and its title keep off it
    // while the page moves under it.
    final rtl = Directionality.of(context) == TextDirection.rtl,
        taken = toggle == null
            ? 0.0
            : math.max(
                toggle +
                    _betweenIn(context) -
                    side -
                    (rtl ? safe.right : safe.left),
                0.0,
              );
    // Measured on Apple's: .9, .55, .3 and .15 of it in the first pictures of leaving, and back within .2 s; over a search's field it waits for
    // that to be out of its place.
    const waits = Follows(.095);
    final waited = bar.search != null && inMiddle == null;
    return Eased(
      to: shown ? 1 : 0,
      seconds: switch (Moves.of(context)) {
        Moves.none => 0,
        _ when !shown => .18,
        _ => waited ? waits.seconds : .2,
      },
      curve: !shown
          ? const Cubic(.3, .5, 0, 1)
          : waited
          ? waits
          : Curves.easeOut,
      builder: (context, there, child) => Opacity(opacity: there, child: child),
      child: IgnorePointer(
        ignoring: !shown,
        child: ExcludeFocus(
          excluding: !shown,
          child: ExcludeSemantics(
            excluding: !shown,
            // One thing to a screen reader, so that it is read before the page, however wide that is.
            child: _Heard(
              left: safe.left,
              right: safe.right,
              child: _Place(
                place: GlassBarPlace.top,
                child: _capped(
                  context,
                  TonesChange(
                    brightness: bar.brightness,
                    builder: (context, dark, strong) {
                      final ink = pageInk(context).at(dark, strong),
                          // The title's own in a window that isn't in use.
                          said = calmAt(context)
                              ? calmTitle.at(dark, strong)
                              : null,
                          name = said ?? ink,
                          desk = macSizesAt(context);
                      // On a Mac as large as macOS's Title 3 (15), its second line as its Subheadline (11).
                      final double size = desk || subtitle != null ? 15 : 17,
                          second = desk ? 11 : 12;
                      final words = _LargeWords.of(context);
                      final opens =
                              bar.titleMenu.isNotEmpty || bar.rename != null,
                              // On a phone the field takes the whole row.
                              alone =
                              _renaming && !pad && !desk;
                      Widget? middle, line;
                      if (title != null && (bar.smallTitle || !bar.large)) {
                        middle = Semantics(
                          // With a menu it is one thing with what opens that.
                          container: !opens,
                          header: true,
                          child: _TitleLines(
                            start: over != null,
                            children: [
                              DefaultTextStyle.merge(
                                style: TextStyle(
                                  fontSize: size,
                                  fontWeight: FontWeight.w600,
                                  height: _TitleLines.line(size),
                                  leadingDistribution:
                                      TextLeadingDistribution.even,
                                  color: name,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                // Over a subtitle each line has a box of its own width, laid out by [_TitleLines]; one cut short
                                // starts at its box's start, flush with the other.
                                textAlign: subtitle != null
                                    ? TextAlign.start
                                    : TextAlign.center,
                                child: opens
                                    ? TitleWords(
                                        title: title,
                                        brightness: bar.brightness,
                                      )
                                    : title,
                              ),
                              if (subtitle != null)
                                DefaultTextStyle.merge(
                                  style: TextStyle(
                                    fontSize: second,
                                    height: _TitleLines.line(second),
                                    leadingDistribution:
                                        TextLeadingDistribution.even,
                                    color: _soft.at(dark, strong),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.start,
                                  child: subtitle,
                                ),
                            ],
                          ),
                        );
                        if (opens) {
                          middle = _Away(
                            on: _renaming,
                            child: Focus(
                              focusNode: _titleKeys,
                              includeSemantics: false,
                              child: TitleMenu(
                                items: bar.titleMenu,
                                onRename: bar.rename == null ? null : _rename,
                                renaming: _renaming,
                                brightness: bar.brightness,
                                child: middle,
                              ),
                            ),
                          );
                        }
                        // Its words are a part of the bar as what is beside them ([_ground]).
                        if (!opens && !desk) {
                          middle = GestureDetector(
                            excludeFromSemantics: true,
                            onTap: _toTop,
                            child: middle,
                          );
                        }
                        // With a large title the small one is there only once the large one has gone; a screen reader hears the one that shows.
                        if (bar.large) {
                          middle = ListenableBuilder(
                            listenable: _small,
                            builder: (context, child) => IgnorePointer(
                              ignoring: _small.value < .5,
                              child: ExcludeFocus(
                                excluding: _small.value < .5,
                                child: ExcludeSemantics(
                                  excluding: _small.value < .5,
                                  child: child!,
                                ),
                              ),
                            ),
                            child: FadeTransition(
                              opacity: _smallSeen,
                              child: middle,
                            ),
                          );
                        }
                        if (pad) {
                          middle = _GoesUnder(
                            under: column,
                            bar: this.context,
                            child: middle,
                          );
                        }
                        // Where something else holds the middle, a title that isn't large has a line of its own under the buttons.
                        if (!bar.smallTitle) (line, middle) = (middle, null);
                      }
                      final row = Positioned(
                        left: 0,
                        right: 0,
                        top: 0,
                        height: high + 2 * spare,
                        child: _FoldingScope(
                          folding: _folding,
                          child: CustomMultiChildLayout(
                            delegate: _TitleRow(
                              Directionality.of(context),
                              keep: keep,
                              from: over,
                              taken: taken,
                              between: _betweenIn(context),
                              folds: trailing.any(_folds),
                              searchAtEnd: searchAtEnd,
                              field: _searchRoom,
                              first: pad ? 10 : 0,
                              alone: !pad && !desk,
                              opens: opens,
                            ),
                            children: [
                              if (title != null && _inRow)
                                LayoutId(
                                  id: #large,
                                  child: _largeTitle(
                                    ink: name,
                                    soft: _soft.at(dark, strong),
                                    under: room?.under,
                                  ),
                                ),
                              if (leading.isNotEmpty)
                                LayoutId(
                                  id: #leading,
                                  child: BarSlot(
                                    end: BarEnd.leading,
                                    shown: shown,
                                    // Words an app puts there are mostly the page's name.
                                    child: DefaultTextStyle.merge(
                                      style: TextStyle(color: said),
                                      child: IconTheme.merge(
                                        data: IconThemeData(color: said),
                                        child: _besideName(
                                          _row(context, leading),
                                          alone,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              if (middle != null)
                                LayoutId(
                                  id: #title,
                                  child: BarTitle(
                                    shown: shown,
                                    child: BesideGlass(
                                      child: _TitleFit(
                                        // A Mac's search leaves room for the title even beside a menu.
                                        folding: searchAtEnd ? null : _folding,
                                        least: _TitleRow.least - _TitleRow.gap,
                                        child: middle,
                                      ),
                                    ),
                                  ),
                                ),
                              if (inMiddle != null)
                                LayoutId(
                                  id: #search,
                                  child: BarSlot(
                                    end: BarEnd.trailing,
                                    shown: shown,
                                    child: BesideGlass(
                                      child: SearchInMiddle(search: inMiddle),
                                    ),
                                  ),
                                ),
                              // Where the bar goes on over a column at the page's end, its buttons lie over that column too.
                              if (trailing.isNotEmpty)
                                LayoutId(
                                  id: #trailing,
                                  child: BarSlot(
                                    end: BarEnd.trailing,
                                    shown: shown,
                                    child: _besideName(
                                      beyond > 0 || column != null
                                          ? _Lift(
                                              child: _row(
                                                context,
                                                trailing,
                                                end: true,
                                              ),
                                            )
                                          : _row(context, trailing, end: true),
                                      alone,
                                    ),
                                  ),
                                ),
                              if (bar.rename != null && title != null)
                                LayoutId(
                                  id: #field,
                                  child: _nameField(
                                    context,
                                    alone: !pad && !desk,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                      final large = bar.large && title != null,
                          rise = math.max(_offset, 0.0);
                      // Under a field that stays the edge is soft, and keeps its place as it fades out while a search opens. Apple's (iOS 27.2):
                      // nothing has an edge until a large title has gone and the field stands, and then it ends at the field.
                      final stays = room?.under?.field.stays ?? false,
                          veiled = stays ? room!.under!.field.whole : more,
                              // With a Mac's sizes the one a bar has by itself is its soft one.
                              edge =
                              bar._edgeStyle ??
                              (stays || desk
                                  ? GlassScrollEdgeStyle.soft
                                  : GlassScrollEdgeStyle.hard),
                          soft = !desk && edge == GlassScrollEdgeStyle.soft;
                      // The soft edge comes in over the first 6 points that go under the bar; where no list is known it is always there. Under a bar
                      // that hides on scroll only what has gone under it counts: the page follows the large title as it folds and the bar as it goes,
                      // as iOS's does, so neither has an edge on the way, and once the bar has gone there is none.
                      // A search that stays under the bar has the page going under it as soon as a large title has gone, and once the bar has
                      // gone too.
                      if (bar.controller case final FoundScroll found) {
                        found.look();
                      }
                      _nothing = bar._overNothing;
                      final under = _nothing
                          ? 1.0
                          : stays
                          ? ((rise - room!.under!.docks) /
                                    GlassScrollEdge.comesIn)
                                .clamp(0.0, 1.0)
                          : _page == null || veiled > 0
                          ? (rise / GlassScrollEdge.comesIn).clamp(0.0, 1.0)
                          : _gone && _ride.value >= 1
                          ? 0.0
                          : ((rise -
                                        (bar.large
                                            ? math.min(rise, _largeHigh)
                                            : 0.0) -
                                        _high * _ride.value) /
                                    GlassScrollEdge.comesIn)
                                .clamp(0.0, 1.0);
                      // With less transparency or more contrast, what lies under the bar is blurred all but flat, scrolled or not. With more
                      // contrast alone only a bar with buttons does so (over a photograph, one with buttons blurred, one with only a title not).
                      // At rest nothing lies under a large title: there it comes with the first scroll, as the soft edge does.
                      final dense = GlassScope.reduceTransparencyOf(context);
                      final contrast =
                          GlassScope.highContrastOf(context) &&
                          (leading.isNotEmpty || trailing.isNotEmpty);
                      // Under a large title the band goes as the title does: up with the page, and pulled down it leaves the gap clear, where the
                      // refresh spinner shows (nothing of the page lies there).
                      final lined = line == null
                          ? 0.0
                          : GlassNavigationBar.lineHeight;
                      // It ends 10 under the buttons: 54 under the safe area on a phone and on an iPad, whose bar starts 10 higher, and as far
                      // under a Mac's lower glass.
                      final foot =
                          safe.top +
                          (desk
                              ? (high + _Keys._mac.height) / 2 +
                                    GlassScrollEdge.foot -
                                    GlassBarPlace.top.height
                              : pad
                              ? high
                              : GlassScrollEdge.foot);
                      final band =
                          foot +
                          lined +
                          veiled +
                          (large
                              ? math.max(
                                  (stays ? room!.under!.docks : _largeHigh) -
                                      _offset.abs(),
                                  0.0,
                                )
                              : 0.0) -
                          _high * _ride.value +
                          (stays
                              ? (soft ? GlassScrollEdge.past : 0.0) -
                                    TitleSearch.under
                              : soft
                              ? GlassScrollEdge.beyond
                              : 0.0);
                      return DefaultTextStyle.merge(
                        style: const TextStyle(decoration: TextDecoration.none),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            // Under the status bar's room, which has to be reached to answer. What lies still right under the glass is free
                            // to its top: it reaches past it, as the edge does, only once the page has gone under the bar.
                            if (!_gone && _ride.value < .5)
                              Positioned(
                                left: 0,
                                right: 0,
                                top: 0,
                                height:
                                    foot +
                                    lined -
                                    (_nothing || under == 0
                                        ? GlassScrollEdge.foot -
                                              GlassBarPlace.top.height
                                        : 0),
                                child: _ground(desk: desk),
                              ),
                            if (bar.controller case final list?)
                              StatusBarTop(controller: list),
                            if (!NoScrollEdge.of(context) &&
                                (under > 0 ||
                                        (BarHeadsScope.of(context)?.any ??
                                            false)
                                    ? bar.scrollEdge || dense || contrast
                                    : !large && (dense || contrast)))
                              Positioned(
                                left: 0,
                                right: 0,
                                top: 0,
                                height: band,
                                child: GlassScrollEdge.field(
                                  field: stays,
                                  alone: bar._edgeStyle == null,
                                  mac: desk,
                                  ground: room?.ground,
                                  dark: dark,
                                  shown: bar.scrollEdge ? under : 0,
                                  color: bar.scrollEdgeColor,
                                  flat: dense || contrast,
                                  lift: contrast && !dense,
                                  style: edge,
                                ),
                              ),
                            _rides(
                              Padding(
                                // The safe area is by sides, not by the way the words go: in right to left a sidebar's room is on the right.
                                padding: EdgeInsets.only(
                                  top: safe.top - spare,
                                  left: side + safe.left,
                                  right: side + safe.right,
                                ),
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    // It goes up with the page, under the buttons, and fades as the small title comes.
                                    if (large && !_inRow)
                                      PositionedDirectional(
                                        // From the foot of the buttons' glass, 10 up where an iPad's row goes on under it.
                                        top: spare + high - (pad ? 10 : 0),
                                        start: 0,
                                        end: keep,
                                        height: _largeHigh + (pad ? 10 : 0),
                                        child: LayoutBuilder(
                                          builder: (_, box) => OverflowBox(
                                            alignment:
                                                AlignmentDirectional.topStart,
                                            maxHeight: double.infinity,
                                            child: Padding(
                                              padding: EdgeInsetsDirectional.only(
                                                top:
                                                    10 +
                                                    words.top +
                                                    (subtitle != null
                                                        ? words.lower
                                                        : 0),
                                                // On an iPad the title stands over the rows of a list: 20 in, and 16 in a narrow column.
                                                start: over != null
                                                    ? over
                                                    : !pad
                                                    ? 0
                                                    : (box.maxWidth +
                                                                      keep +
                                                                      2 * side <
                                                                  _narrow
                                                              ? 16
                                                              : 20) -
                                                          side,
                                              ),
                                              child: _largeTitle(
                                                ink: name,
                                                soft: _soft.at(dark, strong),
                                                under: room?.under,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    row,
                                    Positioned.fill(
                                      child: BarOwnFlight(
                                        bar: bar,
                                        ends: const {
                                          BarEnd.leading,
                                          BarEnd.trailing,
                                        },
                                      ),
                                    ),
                                    Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        SizedBox(height: spare + high),
                                        if (line != null)
                                          SizedBox(
                                            height:
                                                GlassNavigationBar.lineHeight,
                                            child: Center(
                                              child: BesideGlass(child: line),
                                            ),
                                          ),
                                        SizedBox(
                                          height: large && !_inRow
                                              ? _largeHigh
                                              : 10,
                                        ),
                                      ],
                                    ),
                                  ],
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
        ),
      ),
    );
  }

  // Measured on Apple's: the buttons go at once, and the field comes in .3 s behind the menu as that folds. On its way out Apple's slips aside
  // for a quarter of a second; ours fades where it stands.
  Widget _nameField(BuildContext context, {required bool alone}) => Eased(
    to: _renaming ? 1 : 0,
    seconds: Moves.of(context) == Moves.none
        ? 0
        : _renaming
        ? .3
        : .25,
    curve: Curves.easeInOut,
    builder: (context, there, child) => there == 0 && !_renaming
        ? const SizedBox.shrink()
        : IgnorePointer(
            ignoring: !_renaming,
            child: ExcludeFocus(
              excluding: !_renaming,
              child: ExcludeSemantics(
                excluding: !_renaming,
                child: Opacity(opacity: there, child: child),
              ),
            ),
          ),
    child: _field == null
        ? null
        : BarNameField(
            key: _field,
            name: _named,
            centred: alone,
            brightness: widget.brightness,
            onDone: _renamed,
          ),
  );

  // The large title, which goes up with the page and fades as the small one comes. In the row of the buttons it stays where it is, and is
  // drawn smaller where they leave it too little room.
  Widget _largeTitle({
    required Color ink,
    required Color soft,
    required TitleSearch? under,
  }) {
    final title = widget.title!, subtitle = widget.subtitle;
    final size = _inRow && subtitle != null
        ? GlassNavigationBar._overSubtitle
        : GlassNavigationBar._largeWords;
    // Measured on Apple's: with larger text both lines in the row grow by as many points as words of 17 do, by 4 at the most.
    final more = (glassScreenText(context).scale(17) - 17).clamp(0.0, 4.0),
        sizes = _LargeWords.of(context);
    Widget line(
      double size,
      double drawn,
      FontWeight weight,
      Color ink,
      Widget words,
    ) {
      final styled = DefaultTextStyle.merge(
        style: TextStyle(
          fontSize: size,
          fontWeight: weight,
          height: _TitleLines.line(size),
          leadingDistribution: TextLeadingDistribution.even,
          color: ink,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        child: words,
      );
      return Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(drawn / size)),
          child: styled,
        ),
      );
    }

    final high = _inRow ? size + more : sizes.title;
    var name = line(size, high, FontWeight.w700, ink, title);
    if (_inRow) {
      // Too long, it is drawn smaller in the middle of its line, and a subtitle under it stays as it is.
      final full = name;
      name = LayoutBuilder(
        builder: (context, room) => ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: (high * _TitleLines.line(size)).floorToDouble(),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: room.maxWidth / _leastLarge,
              ),
              child: full,
            ),
          ),
        ),
      );
    }
    final words = Semantics(
      header: true,
      child: subtitle == null
          ? name
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                name,
                // Measured on Apple's: 11 points in the subtitle grey, its line 2.67 into the title's, in the row 1.
                Transform.translate(
                  offset: Offset(0, _inRow ? -1 : -sizes.into),
                  child: line(
                    11,
                    _inRow ? 11 + more : sizes.under,
                    FontWeight.w400,
                    soft,
                    subtitle,
                  ),
                ),
              ],
            ),
    );
    // Pulled down, it comes down with the page too ("Inbox" 128 to 324.67 as the list goes 196.67); in the row it stays there as well.
    final up = _inRow ? 0.0 : _offset;
    return ListenableBuilder(
      listenable: Listenable.merge([under?.field]),
      // Measured on Apple's: over a search's field it goes up with that, and comes back with it.
      builder: (context, child) => Transform.translate(
        offset: Offset(0, -up - (under?.up ?? 0)),
        child: child,
      ),
      child: BesideGlass(
        child: ListenableBuilder(
          listenable: _small,
          // Faded in the row, it takes no touch.
          builder: (context, child) => IgnorePointer(
            ignoring: _small.value >= .5,
            child: ExcludeSemantics(
              excluding: _small.value >= .5,
              child: child!,
            ),
          ),
          child: FadeTransition(
            opacity: ReverseAnimation(_largeGone),
            child: words,
          ),
        ),
      ),
    );
  }

  // What lies under the bar is out of reach there, as on Apple's: a press beside its title and its buttons comes to no row, a drag or a wheel
  // doesn't move the page. On an iPhone and an iPad a tap takes the page to its top (iOS 27.2), on a Mac it does nothing (macOS 27.3).
  Widget _ground({required bool desk}) => MouseRegion(
    cursor: SystemMouseCursors.basic,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: desk ? null : _toTop,
    ),
  );

  // As a tap on the status bar. A bar that isn't told of its list takes the page's own, which that tap takes too, where it lies in the bar's
  // column.
  void _toTop() {
    final known = widget.controller;
    final lists = known != null && known.hasClients
        ? [...known.positions]
        : [
            for (final list
                in PrimaryScrollController.maybeOf(context)?.positions ??
                    const <ScrollPosition>[])
              if (_overList(list)) list,
          ];
    for (final list in lists) {
      list.animateTo(
        0,
        duration: const Duration(seconds: 1),
        curve: Curves.easeOutCirc,
      );
    }
  }

  bool _overList(ScrollPosition list) {
    final bar = context.findRenderObject(),
        under = list.context.notificationContext?.findRenderObject();
    if (bar is! RenderBox || under is! RenderBox || !under.hasSize) {
      return false;
    }
    final middle = bar.globalToLocal(
      under.localToGlobal(under.size.center(Offset.zero)),
    );
    return middle.dx > 0 && middle.dx < bar.size.width;
  }

  // A bar that hides on scroll: its title and buttons go up with the page, softening and fading as they go, as on iOS. Away it takes neither
  // touches nor a screen reader; a key that brings the focus to one of its buttons brings it back.
  Widget _rides(Widget bar) {
    if (_page == null) return bar;
    final ride = _ride.value, rise = _high * ride;
    final soft = Soft.points(rise / _softBy);
    Widget content = Opacity(
      opacity: 1 - math.pow(math.min(1.0, rise / _fadeBy), 1.3).toDouble(),
      child: bar,
    );
    if (soft > .05) {
      content = ImageFiltered(imageFilter: Soft.filter(soft), child: content);
    }
    return Focus(
      focusNode: _within,
      onFocusChange: (on) {
        if (on && _gone) _back();
      },
      child: IgnorePointer(
        ignoring: _gone || ride >= .5,
        child: ExcludeSemantics(
          excluding: _gone,
          child: Transform.translate(offset: Offset(0, -rise), child: content),
        ),
      ),
    );
  }

  // A bar's buttons, which are away while its name's field stands [alone] in the row.
  Widget _besideName(Widget row, bool alone) =>
      widget.rename == null ? row : _Away(on: alone, child: row);

  // Its title and buttons are gone once the page has gone this far, and soften by a point (the blur's sigma) for each this many.
  static const _fadeBy = 46.0, _softBy = 18.0;
}

// Leaves [child] its place but nothing of it to see, to touch or to hear while [on].
class _Away extends StatelessWidget {
  const _Away({required this.on, required this.child});

  final bool on;
  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: on,
    child: ExcludeFocus(
      excluding: on,
      child: ExcludeSemantics(
        excluding: on,
        child: Opacity(opacity: on ? 0 : 1, child: child),
      ),
    ),
  );
}

// Which groups of a bar's buttons have some in their menu now. While one has, the bar's title goes, as on iOS, where it gives way before a
// button does; rows of a group's own don't count, they are always in the menu.
class _Folding extends ChangeNotifier {
  final _groups = <Object>{};
  bool _done = false;

  bool get any => _groups.isNotEmpty;

  void tell(Object group, bool folds) {
    if (_done || (folds ? !_groups.add(group) : !_groups.remove(group))) {
      return;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _done = true;
    super.dispose();
  }
}

class _FoldingScope extends InheritedWidget {
  const _FoldingScope({required this.folding, required super.child});

  final _Folding folding;

  static _Folding? of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_FoldingScope>()?.folding;

  @override
  bool updateShouldNotify(_FoldingScope old) => old.folding != folding;
}

// The room across that a button's sign has between what it keeps free on both sides: its own width less what it reaches over that on both
// sides, as much for a narrow sign as for a wide one.
class _IconRoom extends SingleChildRenderObjectWidget {
  const _IconRoom(this.keys, {required super.child});

  final _Keys keys;

  @override
  _RenderIconRoom createRenderObject(BuildContext context) =>
      _RenderIconRoom(keys);

  @override
  void updateRenderObject(BuildContext context, _RenderIconRoom render) =>
      render.keys = keys;
}

class _RenderIconRoom extends RenderShiftedBox {
  _RenderIconRoom(this._keys) : super(null);

  _Keys _keys;
  set keys(_Keys value) {
    if (value.icon != _keys.icon || value.room != _keys.room) {
      markNeedsLayout();
    }
    _keys = value;
  }

  // How far a sign of [width] reaches over its room, both sides together.
  double _over(double width) => math.min(width, _keys.icon - _keys.room);

  double _own(double width) => width - _over(width);

  @override
  double computeMinIntrinsicWidth(double height) =>
      _own(super.computeMinIntrinsicWidth(height));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _own(super.computeMaxIntrinsicWidth(height));

  BoxConstraints _wider(BoxConstraints room) =>
      room.loosen().copyWith(maxWidth: room.maxWidth + _keys.icon - _keys.room);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final sign = child!.getDryLayout(_wider(constraints));
    return constraints.constrain(Size(_own(sign.width), sign.height));
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => child!.getDryBaseline(_wider(constraints), baseline);

  @override
  void performLayout() {
    child!.layout(_wider(constraints), parentUsesSize: true);
    size = constraints.constrain(
      Size(_own(child!.size.width), child!.size.height),
    );
    (child!.parentData! as BoxParentData).offset = Offset(
      (size.width - child!.size.width) / 2,
      0,
    );
  }
}

// A bar's title that a column over the page's end would cover in part, as an inspector: it goes as the page's shade comes, and comes back with
// the light. Ours: of Apple's only a large title is known, which the column doesn't reach.
class _GoesUnder extends SingleChildRenderObjectWidget {
  const _GoesUnder({
    required this.under,
    required this.bar,
    required super.child,
  });

  final ({double wide, double share})? under;
  final BuildContext bar;

  @override
  _RenderGoesUnder createRenderObject(BuildContext context) =>
      _RenderGoesUnder(bar, Directionality.of(context))..under = under;

  @override
  void updateRenderObject(BuildContext context, _RenderGoesUnder render) =>
      render
        ..way = Directionality.of(context)
        ..under = under;
}

class _RenderGoesUnder extends RenderProxyBox {
  _RenderGoesUnder(this._bar, this._way);

  final BuildContext _bar;

  TextDirection _way;
  set way(TextDirection value) {
    if (value == _way) return;
    _way = value;
    markNeedsPaint();
  }

  ({double wide, double share})? _under;
  set under(({double wide, double share})? value) {
    if (value == _under) return;
    final was = alwaysNeedsCompositing;
    _under = value;
    if (was != alwaysNeedsCompositing) markNeedsCompositingBitsUpdate();
    markNeedsPaint();
  }

  @override
  bool get alwaysNeedsCompositing => child != null && _under != null;

  // How much of it shows.
  double get _there {
    final under = _under;
    if (under == null) return 1;
    final bar = _bar.findRenderObject()! as RenderBox,
        place = MatrixUtils.transformRect(
          getTransformTo(bar),
          Offset.zero & size,
        );
    final reached = switch (_way) {
      TextDirection.ltr => place.right > bar.size.width - under.wide,
      TextDirection.rtl => place.left < under.wide,
    };
    return reached ? 1 - under.share : 1;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final there = _there;
    if (there == 1) {
      layer = null;
      return super.paint(context, offset);
    }
    layer = context.pushOpacity(
      offset,
      (there * 255).round(),
      super.paint,
      oldLayer: layer as OpacityLayer?,
    );
  }
}

// A bar's title where the buttons leave it too little room, as on iOS: one wider than [least] goes once it has less than that, a narrower
// one once less than half of it would show; and it goes while the bar's buttons have some in their menu. A screen reader still reads it:
// it names the page.
class _TitleFit extends SingleChildRenderObjectWidget {
  const _TitleFit({
    required this.folding,
    required this.least,
    required super.child,
  });

  final _Folding? folding;
  final double least;

  @override
  _RenderTitleFit createRenderObject(BuildContext context) =>
      _RenderTitleFit(folding, least);

  @override
  void updateRenderObject(BuildContext context, _RenderTitleFit render) =>
      render
        ..folding = folding
        ..least = least;
}

class _RenderTitleFit extends RenderProxyBox {
  _RenderTitleFit(this._folding, this._least);

  _Folding? _folding;
  set folding(_Folding? value) {
    if (value == _folding) return;
    if (attached) {
      _folding?.removeListener(markNeedsPaint);
      value?.addListener(markNeedsPaint);
    }
    _folding = value;
    markNeedsPaint();
  }

  double _least;
  set least(double value) {
    if (value == _least) return;
    _least = value;
    markNeedsLayout();
  }

  // Too little room for the title.
  bool _cut = false;

  bool get _gone => _cut || (_folding?.any ?? false);

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _folding?.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _folding?.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  void performLayout() {
    super.performLayout();
    final room = constraints.maxWidth,
        whole = child?.getMaxIntrinsicWidth(double.infinity) ?? 0;
    _cut = whole > room + .5 && room < (whole > _least ? _least : whole / 2);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!_gone) super.paint(context, offset);
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      !_gone && super.hitTest(result, position: position);
}

class _TitleRow extends MultiChildLayoutDelegate {
  _TitleRow(
    this.way, {
    this.keep = 0,
    this.from,
    this.taken = 0,
    this.between = _between,
    this.folds = true,
    this.searchAtEnd = false,
    this.field,
    this.first = 0,
    this.alone = true,
    this.opens = false,
  });

  final TextDirection way;

  // Room at the end that the title keeps off, where the bar goes on over a column of its own (an inspector's); its buttons may lie there.
  final double keep;

  // Where the title starts; in the middle of the bar when null.
  final double? from;

  // Room at the start that a button of the split view's own takes, which stands over the bar.
  final double taken;

  // How far apart the buttons at the start and those at the end are at the least.
  final double between;

  // Whether buttons at the end may go into a menu.
  final bool folds;

  // A Mac's search leaves room for the title from where its words start.
  final bool searchAtEnd;

  // How much a search among the buttons at the end takes.
  final SearchRoom? field;

  // How much further in than the buttons a title at the start is where no button stands before it. Measured on Apple's: 20 points from the
  // side of an iPad, whose buttons are 10 from it.
  final double first;

  // Whether a field the title is renamed in has the whole row, as a phone's; otherwise it stands where the title does.
  final bool alone;

  // Whether the title has a menu. Measured on Apple's: the disc after it keeps [beside] from the buttons at the end.
  final bool opens;

  // Measured on Apple's, on an iPad: the field is 280 wide, and its name starts 7 in, where the title's words did.
  static const _named = 280.0, _nameIn = 7.0;

  // How close the title comes to the buttons.
  static const gap = 8.0;

  // How far the title keeps from the buttons' glass beside it, as on iOS 27.2: it stands this far after a button at the start, and it is in
  // the middle of the bar only while it keeps as much from the buttons on both sides; otherwise it stands at the start.
  static const beside = 12.0;

  // A title cut short keeps at least this much room from its start to the buttons' glass, or it goes, as on iOS 27.2 (a long title still
  // there 89.7 points from the glass, gone at 87.7); a title narrower than that is cut down further instead. See [_TitleFit].
  static const least = 88.0;

  // How wide a search between the title and the buttons is at the least, before the title is cut short: as wide as one at the bar's end.
  static const _field = 240.0;

  @override
  void performLayout(Size size) {
    final rtl = way == TextDirection.rtl,
        search = hasChild(#search) ? _field + beside : 0.0;
    Size side(Object id, [double off = 0]) => hasChild(id)
        ? layoutChild(
            id,
            BoxConstraints.loose(
              Size(math.max(size.width - off, 0), size.height),
            ),
          )
        : Size.zero;
    // Buttons at the end that may go into a menu have the room those at the start leave, and the title at least [gap]: they go there where
    // they don't fit, as on iOS, where the title gives way to them. Others are as wide as they want.
    final lead = side(#leading, taken),
        start = math.max(
          lead.width == 0
              ? (taken == 0 ? first : taken)
              : taken + lead.width + beside,
          this.from ?? 0,
        ),
        after = opens ? beside : gap,
        trail = side(
          #trailing,
          searchAtEnd
              ? start + (hasChild(#large) ? beside : after)
              : folds
              ? (lead.width == 0 ? taken : taken + lead.width + between) +
                    (search == 0 ? gap : beside + search)
              : 0,
        );
    if (hasChild(#leading)) {
      positionChild(
        #leading,
        Offset(
          rtl ? size.width - taken - lead.width : taken,
          (size.height - lead.height) / 2,
        ),
      );
    }
    if (hasChild(#trailing)) {
      positionChild(
        #trailing,
        Offset(
          rtl ? 0 : size.width - trail.width,
          (size.height - trail.height) / 2,
        ),
      );
    }
    final end = math.max(
      trail.width == 0 ? 0 : trail.width + after,
      keep == 0 ? 0 : keep + gap,
    );
    final clear = math.max(
      trail.width == 0 ? 0.0 : trail.width + beside,
      keep == 0 ? 0.0 : keep + beside,
    );
    if (hasChild(#large)) {
      final title = layoutChild(
        #large,
        BoxConstraints(maxWidth: math.max(size.width - start - clear, 0)),
      );
      positionChild(
        #large,
        Offset(
          rtl ? size.width - start - title.width : start,
          (size.height - title.height) / 2,
        ),
      );
    }
    // Measured on Apple's: with a search in the middle the title stands at the start, and the field fills the rest, 12 points from both; a long
    // title is cut short where the two are as wide.
    var from = start, titleAt = start;
    if (hasChild(#title)) {
      final room = math.max(
        search == 0
            ? size.width - start - end
            : math.min(
                size.width - start - clear - search,
                (size.width - start - clear - beside) / 2,
              ),
        0.0,
      );
      final title = layoutChild(
        #title,
        BoxConstraints(maxWidth: room, maxHeight: size.height),
      );
      // In the middle of the bar where it keeps clear of the buttons on both sides, and at the start where it doesn't.
      // Where that changes as a search opens or closes, it goes from the one to the other.
      final half = (size.width - title.width) / 2;
      double at(double clear) =>
          this.from == null &&
              search == 0 &&
              half >= start &&
              half + title.width <= size.width - clear
          ? half
          : start;
      final field = this.field;
      var x = field == null || field.now == 0
          ? at(clear)
          : ui.lerpDouble(
              at(clear + field.rest - field.now),
              at(clear + field.used - field.now),
              field.title,
            )!;
      if (title.width > 0) from = x + title.width + beside;
      titleAt = x;
      if (rtl) x = size.width - x - title.width;
      positionChild(#title, Offset(x, (size.height - title.height) / 2));
    }
    if (hasChild(#field)) {
      final least = alone ? 0.0 : start - _nameIn,
          room = math.max(size.width - (alone ? 0 : clear) - least, 0.0),
          field = layoutChild(
            #field,
            BoxConstraints(
              maxWidth: alone ? room : math.min(room, _named),
              maxHeight: size.height,
            ),
          ),
          x = alone
              ? 0.0
              : (titleAt - _nameIn).clamp(least, least + room - field.width);
      positionChild(
        #field,
        Offset(
          rtl ? size.width - x - field.width : x,
          (size.height - field.height) / 2,
        ),
      );
    }
    if (hasChild(#search)) {
      final field = layoutChild(
        #search,
        BoxConstraints(
          minWidth: math.max(size.width - clear - from, 0),
          maxWidth: math.max(size.width - clear - from, 0),
          maxHeight: size.height,
        ),
      );
      positionChild(
        #search,
        Offset(rtl ? clear : from, (size.height - field.height) / 2),
      );
    }
  }

  @override
  bool shouldRelayout(_TitleRow old) =>
      old.way != way ||
      old.keep != keep ||
      old.from != from ||
      old.taken != taken ||
      old.between != between ||
      old.folds != folds ||
      old.searchAtEnd != searchAtEnd ||
      old.field != field ||
      old.first != first ||
      old.alone != alone ||
      old.opens != opens;
}

// Whether [item] of a bar is a group whose buttons may go into a menu where they don't fit, or has one on its glass.
bool _folds(Widget item) => switch (item) {
  GlassButtonGroup(:final items, :final overflow) =>
    items.length > 1 || overflow.isNotEmpty,
  GlassCustomizableGroup() => true,
  // Its buttons are a bar's own but on a trough.
  GlassToggleGroup(:final children, trackColor: null) => children.length > 1,
  SearchBeside(:final group?) => _folds(group),
  SearchAtEnd() => true,
  _ => false,
};

// Measured on Apple's: the button of a search shares the glass of the buttons right before it, unless a spacer parts them.
// What a search takes of the bar it says in [room].
List<Widget> _shared(List<Widget> items, SearchRoom room) {
  final all = <Widget>[];
  if (!items.any((item) => item is GlassToolbarSearch)) room.clear();
  Widget? before;
  for (final item in items) {
    if (item is GlassToolbarSearch) {
      final group =
          before is GlassButtonGroup &&
              SearchBeside.folds(item) &&
              SearchBeside.shares(before, item)
          ? before
          : null;
      if (group != null) all.removeLast();
      all.add(
        SearchBeside(key: item.key, search: item, group: group, room: room),
      );
    } else if (item is! GlassBarSpacer) {
      // A spacer only parts the two, and has no room of its own in this bar.
      all.add(item);
    }
    before = item;
  }
  return all;
}

// Whether [item] of a bar is a group of Show Sidebar alone.
bool _showsSidebar(Widget item) =>
    item is GlassButtonGroup &&
    item.items.isNotEmpty &&
    item.items.every(
      (key) => key._ownLabel == GlassBarItem._showSidebar && key.menu == null,
    );

/// A split view's own Show Sidebar and Hide Sidebar in one, where a [GlassNavigationBar] of its page has Show Sidebar: on a desktop it stays
/// there, open or closed, while the sidebar slides out under it and back, as a Mac's does. It says how far from the start of the window it
/// ends once it is laid out. Not exported.
class SidebarToggle extends StatelessWidget {
  /// Creates it.
  const SidebarToggle({
    super.key,
    required this.open,
    required this.onPressed,
    required this.label,
    required this.onEnd,
  });

  /// Whether the sidebar is out, or coming out.
  final bool open;

  /// Shows or hides the sidebar.
  final VoidCallback onPressed;

  /// What a screen reader says for it.
  final String label;

  /// Hears where it ends, from the window's start.
  final ValueChanged<double> onEnd;

  @override
  Widget build(BuildContext context) {
    // As a page's bar lays out its first button (see GlassNavigationBar's build).
    final media = MediaQuery.of(context),
        pad = _padRow(context),
        side = pad ? 10.0 : sideMargin(context),
        top = pad
            ? math.max(GlassNavigationBar.topOf(context) - 10, 0.0)
            : GlassNavigationBar.topOf(context),
        rtl = Directionality.of(context) == TextDirection.rtl,
        start = side + (rtl ? media.padding.right : media.padding.left);
    return Padding(
      padding: EdgeInsetsDirectional.only(top: top, start: start),
      child: SizedBox(
        height: pad ? 64 : GlassBarPlace.top.height,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: _Place(
            place: GlassBarPlace.top,
            child: _capped(
              context,
              _Ends(
                start: start,
                onEnd: onEnd,
                child: GlassButtonGroup(
                  items: [
                    GlassBarItem.sidebar(
                      onPressed: onPressed,
                      semanticLabel: label,
                    ),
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

// Says where its child ends, [start] and its width, once laid out, when that changes.
class _Ends extends SingleChildRenderObjectWidget {
  const _Ends({required this.start, required this.onEnd, super.child});

  final double start;
  final ValueChanged<double> onEnd;

  @override
  _RenderEnds createRenderObject(BuildContext context) =>
      _RenderEnds(start, onEnd);

  @override
  void updateRenderObject(BuildContext context, _RenderEnds renderObject) =>
      renderObject
        ..start = start
        ..onEnd = onEnd;
}

class _RenderEnds extends RenderProxyBox {
  _RenderEnds(this._start, this.onEnd);

  ValueChanged<double> onEnd;
  double? _told;

  double _start;
  set start(double value) {
    if (value == _start) return;
    _start = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    super.performLayout();
    final end = _start + size.width;
    if (end == _told) return;
    _told = end;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (attached) onEnd(end);
    });
  }
}

// A spring without a swing, from 0 to 1.
class _Settles extends Curve {
  const _Settles();

  @override
  double transformInternal(double t) =>
      (1 - (1 + 6 * t) * math.exp(-6 * t)) / (1 - 7 * math.exp(-6));
}

// Measured on Apple's, in the light and with Reduce Motion alike: a list goes up the bar's 54 points on this spring, .7 past them, and comes back
// down from one picture to the next. It keeps its place in the page, scrolled or not.
class _Rises extends Curve {
  const _Rises();

  static const seconds = .5;
  static final _run = SpringSimulation(spring(340, .19), 0, 1, 0);

  @override
  double transformInternal(double t) => _run.x(t * seconds);
}

/// A page with a [GlassNavigationBar] over it, which tells the page how far down it starts.
///
/// The bar follows the list of the page by itself, without a [GlassNavigationBar.controller]: the one that scrolls up and down, is in sight and
/// begins under the bar.
///
/// As the bar goes ([GlassNavigationBar.shown]), the page slides up into its place; as it comes back, the page stands under it at once and
/// the bar fades in over it, as on iOS. Scrolled, the page keeps its place meanwhile.
///
/// ```dart
/// GlassBarRoom(
///   bar: GlassNavigationBar(title: const Text('Trees'), large: true, shown: !searching),
///   builder: (context, top) => ListView(
///     padding: EdgeInsets.only(top: top),
///     children: rows,
///   ),
/// )
/// ```
class GlassBarRoom extends StatefulWidget {
  /// Creates it.
  const GlassBarRoom({super.key, required this.bar, required this.builder});

  /// The bar over the page.
  final GlassNavigationBar bar;

  /// Builds the page. `top` is how far down it starts now: under the bar with its title and its search, or under the safe area alone while
  /// the bar is away.
  final Widget Function(BuildContext context, double top) builder;

  @override
  State<GlassBarRoom> createState() => _GlassBarRoomState();
}

/// How much of the page a bar at the top covers, for what lies on the page. Not exported.
class UnderBar extends InheritedWidget {
  const UnderBar._({
    required this.covers,
    required this.reaches,
    required State room,
    required super.child,
  }) : _room = room as _GlassBarRoomState;

  /// How far down the bar reaches over a page that has scrolled.
  final double covers;

  /// The same with what stays under the bar there: a search field, its scopes, a find bar.
  final double reaches;

  final _GlassBarRoomState _room;

  /// The heads on the page that stand still under the bar.
  BarHeads get heads => _room._heads;

  /// The page with its bar, from whose top [reaches] is told.
  RenderBox? get page => switch (_room.context.findRenderObject()) {
    final RenderBox box => box,
    _ => null,
  };

  /// The nearest around [context].
  static UnderBar? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<UnderBar>();

  /// Where that is on the screen.
  double get edge => switch (_room.context.findRenderObject()) {
    final RenderBox box when box.hasSize =>
      box.localToGlobal(Offset(0, covers)).dy,
    _ => covers,
  };

  /// Has the page start [room] further down, for something that stands right under the bar. Not while anything is built.
  void ask(double room) => _room._strip(room);

  @override
  bool updateShouldNotify(UnderBar old) =>
      old.covers != covers || old.reaches != reaches;
}

class _GlassBarRoomState extends State<GlassBarRoom>
    with TickerProviderStateMixin
    implements ScopesRoom {
  final _heads = BarHeads();

  // The room of a find bar under the bar.
  double _stripped = 0;
  void _strip(double room) {
    if (mounted && room != _stripped) setState(() => _stripped = room);
  }

  // What scrolls under a bar that was given no controller, and where the page is that it is on.
  FoundScroll? _found;
  bool _nothing = false;
  Element? _pageAt;
  double _covers = 0;
  // The same for the lists on the page, as it is at each moment.
  final _covered = BarCovers();

  // The bar, with the controller of the page's list where it has none.
  GlassNavigationBar _barOver() {
    final bar = widget.bar;
    if (bar.controller != null) return bar;
    final found = _found ??= FoundScroll(
      page: () => _pageAt,
      under: () => _covers,
    )..addListener(_foundOther);
    _nothing = found.none;
    return GlassNavigationBar._over(bar, found);
  }

  Color? _ground() => switch (_pageAt) {
    final page? when page.mounted => fillOf(page) ?? _around,
    _ => _around,
  };
  // What the page lies on, where it is filled with no colour of its own.
  Color? _around;

  void _foundOther() {
    if (_nothing != _found!.none) setState(() {});
  }

  // [under]: what stays under the bar's buttons once the page has scrolled.
  Widget _page(BuildContext context, double top, {double under = 0}) {
    _pageAt = context as Element;
    _around = Ground.of(context);
    _covers = math.min(top, GlassNavigationBar._buttonsTop(context) + 54);
    final reaches = math.min(top, _covers + under) + _stripped,
        safe = MediaQuery.paddingOf(context);
    _covered.update(
      rest: safe.copyWith(top: top + _stripped),
      least: reaches,
      goes: math.max(0, _covers - safe.top),
      scroll: widget.bar.controller ?? _found,
    );
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (told) {
        _found?.heard(Scrollable.maybeOf(told.context, axis: Axis.vertical));
        return false;
      },
      child: UnderBar._(
        room: this,
        covers: _covers,
        reaches: reaches,
        child: RawScrollPadding(
          padding: safe.copyWith(top: top + _stripped),
          scrolled: safe.copyWith(top: reaches),
          current: _covered,
          child: widget.builder(context, top + _stripped),
        ),
      ),
    );
  }

  // The scopes of a search in the bar or at the page's foot.
  final _scopes = ValueNotifier<GlassToolbarSearch?>(null);
  Object? _from;

  @override
  void showScopes(Object from, GlassToolbarSearch? search) {
    if (!mounted || search == null && from != _from) return;
    // They are still seen as they go.
    if (search != null) _scopes.value = search;
    if (search != null && _from != null) {
      _from = from;
    } else {
      setState(() => _from = search == null ? null : from);
    }
  }

  // How its search is on its way, while the bar has one under its title, and how far the page scrolls until it stops under the buttons.
  TitleField? _field;
  double _stop = double.infinity;
  // Whether the bar hides on scroll and the field goes up with it: the bar says when it is glass.
  bool _rides = false;
  ScrollController? _scroll;
  Timer? _wheel;

  void _follow(ScrollController? scroll) {
    if (scroll == _scroll) return;
    if (_scroll case final old?) {
      old.removeListener(_scrolled);
      setComesOut(old, null);
    }
    _scroll = scroll;
    if (scroll == null) return;
    scroll.addListener(_scrolled);
    // Whether a finger brings it out is known once the page is there.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scroll == scroll) setState(() {});
    });
  }

  ScrollPosition? get _scrolls {
    final scroll = _scroll;
    return scroll != null && scroll.positions.length == 1
        ? scroll.position
        : null;
  }

  // What scrolls the page without a finger takes the field in first.
  void _scrolled() {
    final field = _field!, page = _scrolls;
    if (page != null && !_rides) {
      field.stop(on: page.pixels >= _stop, moves: Moves.of(context));
    } else if (page != null && page.pixels <= page.minScrollExtent) {
      // Measured on Apple's: glass since the bar went, it stays so under the bar come back, till the page is at its top again.
      field.stop(on: false, moves: Moves.of(context));
    }
    if (!field.pulls || page == null || field.out <= 0) return;
    final past = page.pixels - page.minScrollExtent;
    if (past <= 0) return;
    final taken = math.min(past, field.out);
    page.correctPixels(page.pixels - taken);
    field.out -= taken;
  }

  // A wheel at the top of the page brings the field out, and takes it in where the page itself is too short to scroll.
  void _wheeled(PointerSignalEvent event) {
    final field = _field, page = _scrolls;
    if (event is! PointerScrollEvent ||
        field == null ||
        page == null ||
        !field.pulls ||
        page.pixels > page.minScrollExtent) {
      return;
    }
    final to = (field.out - event.scrollDelta.dy).clamp(0.0, field.whole);
    if (to == field.out) return;
    GestureBinding.instance.pointerSignalResolver.register(event, (_) {
      field.out = to;
      _wheel?.cancel();
      _wheel = Timer(const Duration(milliseconds: 150), () {
        // Wholly out or in, by which is nearer, as a finger that lets go leaves it.
        if (_scrolls case final ScrollActivityDelegate page when mounted) {
          page.goBallistic(0);
        }
      });
    });
  }

  @override
  void initState() {
    super.initState();
    ScopesRoom.add(this, context);
  }

  @override
  void dispose() {
    ScopesRoom.remove(this);
    _scopes.dispose();
    _wheel?.cancel();
    _follow(null);
    _covered.dispose();
    _found?.dispose();
    _field?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Eased(
    to: _from == null ? 0 : 1,
    seconds: switch (Moves.of(context)) {
      Moves.none || Moves.calm => 0,
      _ => _Rises.seconds,
    },
    curve: const _Rises(),
    builder: (context, seen, _) => switch (_scopes.value) {
      final search? when seen > 0 => _laid(
        context,
        scopes: TitleSearch.scopesOf(context, search) * seen,
        over: Opacity(
          opacity: seen.clamp(0.0, 1.0),
          child: IgnorePointer(
            ignoring: _from == null,
            child: ExcludeSemantics(
              excluding: _from == null,
              child: ExcludeFocus(
                excluding: _from == null,
                child: ValueListenableBuilder(
                  valueListenable: _scopes,
                  builder: (context, search, _) =>
                      SearchScopes(search: search!),
                ),
              ),
            ),
          ),
        ),
      ),
      _ => _laid(context),
    },
  );

  // The page and its bar, with [scopes] of a search's under the bar.
  Widget _laid(BuildContext context, {double scopes = 0, Widget? over}) {
    final bar = _barOver(),
        gone = GlassNavigationBar.topOf(context),
        high = bar._roomIn(context),
        search = macSizesAt(context) || bar._middleSearch(context) != null
            ? null
            : bar.search;
    if (search == null) {
      _follow(null);
      _field?.dispose();
      _field = null;
      return Stack(
        fit: StackFit.expand,
        children: [
          _there(
            bar,
            (context, there) => _page(
              context,
              gone + (high - gone) * there + scopes,
              under: scopes,
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: _InRoom(
              covers: _covered,
              searching: false,
              search: bar.shown ? scopes : 0,
              ground: _ground,
              child: BarHeadsScope(heads: _heads, child: bar),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(child: HeadsOver(heads: _heads)),
          ),
          if (over != null)
            _ScopesPlace(
              scroll: bar.controller,
              rest: bar.shown ? high : gone,
              top: bar.shown
                  ? GlassNavigationBar._buttonsTop(context) + 54
                  : gone,
              child: over,
            ),
        ],
      );
    }
    final made = _field == null,
        field = _field ??= TitleField(this),
        used = GlassNavigationBar._buttonsTop(context);
    _follow(bar.controller);
    final page = _scrolls;
    field
      ..whole = TitleSearch.highOf(context) + TitleSearch.under
      ..stays =
          bar.searchStays ||
          bar._overNothing ||
          MediaQuery.accessibleNavigationOf(context) ||
          page != null && !bringsOut(page);
    if (_scroll case final scroll?) setComesOut(scroll, field);
    // Measured on Apple's: under a small title it is out at first and goes in as the page is scrolled; under a large one it lies hidden.
    if (made && !bar.large && !field.stays) field.out = field.whole;
    _rides = bar.hidesOnScroll && field.stays;
    // Under a small title it is glass from the start, unless the bar hides on scroll.
    _stop = !field.stays || _rides
        ? double.infinity
        : bar.large
        // Right under the row it stands still from the first scroll.
        ? math.max(high - used - GlassScrollEdge.foot, 1)
        : double.negativeInfinity;
    if (!_rides) {
      field.stop(on: (page?.pixels ?? 0) >= _stop, moves: null);
    } else if (page == null || page.pixels <= page.minScrollExtent) {
      field.stop(on: false, moves: null);
    }
    final under = TitleSearch(
      bar: bar,
      search: search,
      field: field,
      rest: high,
      top: used,
      edge: bar._edgeStyle,
      ground: _ground,
    );
    return Listener(
      onPointerSignal: _wheeled,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _there(
            bar,
            (context, there) => ListenableBuilder(
              listenable: field,
              builder: (context, _) {
                if (field.searching) {
                  field.scopes = TitleSearch.scopesOf(context, search);
                }
                final rest = gone + (high + field.out - gone) * there,
                    top = used + field.whole + field.scopes;
                return _page(
                  context,
                  rest + (top - rest) * field.rise,
                  under: field.searching
                      ? double.infinity
                      : field.stays
                      ? field.whole
                      : 0,
                );
              },
            ),
          ),
          Positioned.fill(
            child: Visibility(
              visible: bar.shown,
              child: BarHeadsScope(
                heads: _heads,
                child: TitleEdge(search: under),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: ListenableBuilder(
              listenable: field,
              builder: (context, child) => _InRoom(
                covers: _covered,
                searching: field.searching,
                under: under,
                ground: _ground,
                search: field.searching
                    ? TitleSearch.scopesOf(context, search)
                    : field.stays
                    ? field.whole
                    : 0,
                child: child!,
              ),
              child: BarHeadsScope(heads: _heads, child: bar),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(child: HeadsOver(heads: _heads)),
          ),
          Positioned.fill(
            child: Visibility.maintain(visible: bar.shown, child: under),
          ),
        ],
      ),
    );
  }

  Widget _there(
    GlassNavigationBar bar,
    Widget Function(BuildContext context, double there) page,
  ) => Eased(
    to: bar.shown ? 1 : 0,
    seconds: bar.shown || Moves.of(context) == Moves.none ? 0 : _Rises.seconds,
    curve: const _Rises(),
    builder: (context, there, _) => page(context, there),
  );
}

// Where the scopes of a search in the bar or at the page's foot stand: under the bar and its large title, and with the page up to the bar's
// buttons; in the bar's place while it is away.
class _ScopesPlace extends StatelessWidget {
  const _ScopesPlace({
    required this.scroll,
    required this.rest,
    required this.top,
    required this.child,
  });

  final ScrollController? scroll;
  final double rest, top;
  final Widget child;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([scroll]),
    builder: (context, child) {
      final at = scroll != null && scroll!.positions.length == 1
          ? scroll!.offset
          : 0.0;
      return Positioned(
        left: 0,
        right: 0,
        top: math.max(rest - at, top),
        child: child!,
      );
    },
    child: child,
  );
}

// Tells a room's bar that its search has taken its place, or how much further down it goes with it.
class _InRoom extends InheritedWidget {
  const _InRoom({
    required this.covers,
    required this.searching,
    required this.search,
    this.under,
    required this.ground,
    required super.child,
  });

  // The colour that fills the page under the bar, where that is known.
  final Color? Function() ground;

  // What its bar covers of the page, as the page's lists hear of it.
  final BarCovers covers;

  final bool searching;
  final double search;

  // The search under its title.
  final TitleSearch? under;

  @override
  bool updateShouldNotify(_InRoom old) =>
      old.searching != searching || old.search != search || old.under != under;
}

/// Room that grows in a [GlassToolbar], to push the groups on either side of it apart.
///
/// ```dart
/// GlassToolbar(
///   children: [
///     GlassButtonGroup(items: [GlassBarItem(icon: const Icon(Symbols.filter_list), semanticLabel: 'Filter', onPressed: filter)]),
///     const GlassBarSpacer(),
///     const GlassBarStatus(child: Text('Updated just now')),
///     const GlassBarSpacer(),
///     GlassButtonGroup(items: [GlassBarItem(icon: const Icon(Symbols.edit_square), semanticLabel: 'Compose', onPressed: compose)]),
///   ],
/// )
/// ```
class GlassBarSpacer extends StatelessWidget {
  /// Creates it.
  const GlassBarSpacer({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

// Measured on Apple's.
/// Words on a toolbar's glass, such as when the page was last brought up to date: 13 points, 5 points inside the glass. Between a toolbar's only
/// two [GlassBarSpacer]s they stand in the middle of it, whatever is at its ends.
///
/// ```dart
/// const GlassBarStatus(child: Text('Updated just now'))
/// ```
class GlassBarStatus extends StatelessWidget {
  /// Shows [child] on glass.
  const GlassBarStatus({
    super.key,
    required this.child,
    this.kind = GlassKind.regular,
    this.brightness,
  });

  /// Mostly a [Text].
  final Widget child;

  /// Regular or clear glass.
  final GlassKind kind;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) {
    final keys = _Keys.of(context, _Place.of(context) ?? GlassBarPlace.bottom);
    final shade = clearTurnsDark(context, kind);
    Widget status = Glass(
      kind: kind,
      brightness: brightness,
      child: TonesChange(
        brightness: shade ? Brightness.dark : brightness,
        builder: (context, night, _) => SizedBox(
          height: keys.height,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: keys.edge),
            child: Center(
              widthFactor: 1,
              child: DefaultTextStyle.merge(
                style: TextStyle(
                  fontSize: 13,
                  height: 1.2,
                  leadingDistribution: TextLeadingDistribution.even,
                  color: Color.lerp(
                    const Color(0xFF000000),
                    const Color(0xFFFFFFFF),
                    night,
                  ),
                  decoration: TextDecoration.none,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                child: BarSign(index: 0, child: child),
              ),
            ),
          ),
        ),
      ),
    );
    // As the page changes them they change through each other, and their glass with them, as a group's buttons do.
    if (_flies(context)) {
      status = BarPiece(
        look: lookOf(context, kind, brightness, null, null, null),
        signs: {0: BarSignId(label: child)},
        press: (_) {},
        words: true,
        child: status,
      );
    }
    return _capped(context, status);
  }
}

// A toolbar's line: its groups and words, [gap] apart where no spacer stands between them, and the room left shared by the spacers, or
// round them in the middle where there are none. A group whose buttons may go into a menu has the room the others leave.
class _ToolbarRow extends MultiChildRenderObjectWidget {
  const _ToolbarRow({
    required this.gap,
    required this.before,
    required this.after,
    required this.folds,
    required this.middle,
    required super.children,
  });

  final double gap;
  final List<int> before;
  final int after;
  final List<bool> folds;

  // Which child stands in the middle of the line where there is room, or null.
  final int? middle;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderToolbarRow(
    gap: gap,
    before: before,
    after: after,
    folds: folds,
    middle: middle,
    rtl: Directionality.of(context) == TextDirection.rtl,
  );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderToolbarRow renderObject,
  ) {
    renderObject
      ..gap = gap
      ..before = before
      ..after = after
      ..folds = folds
      ..middle = middle
      ..rtl = Directionality.of(context) == TextDirection.rtl;
  }
}

class _ToolbarRowData extends ContainerBoxParentData<RenderBox> {}

class _RenderToolbarRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ToolbarRowData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ToolbarRowData> {
  _RenderToolbarRow({
    required this._gap,
    required this._before,
    required this._after,
    required this._folds,
    required this._middle,
    required this._rtl,
  });

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  List<int> _before;
  set before(List<int> value) {
    if (listEquals(value, _before)) return;
    _before = value;
    markNeedsLayout();
  }

  int _after;
  set after(int value) {
    if (value == _after) return;
    _after = value;
    markNeedsLayout();
  }

  List<bool> _folds;
  set folds(List<bool> value) {
    if (listEquals(value, _folds)) return;
    _folds = value;
    markNeedsLayout();
  }

  int? _middle;
  set middle(int? value) {
    if (value == _middle) return;
    _middle = value;
    markNeedsLayout();
  }

  bool _rtl;
  set rtl(bool value) {
    if (value == _rtl) return;
    _rtl = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ToolbarRowData) {
      child.parentData = _ToolbarRowData();
    }
  }

  int _spaced(int i) => i < _before.length ? _before[i] : 0;
  bool _folding(int i) => i < _folds.length && _folds[i];

  // The least room between all neighbours: with a spacer between them no less than without one.
  double _gaps(int n) => math.max(n - 1, 0) * _gap;

  int get _spacers => _before.fold(_after, (sum, n) => sum + n);

  List<Size> _sizes(BoxConstraints constraints, {required bool dry}) {
    final children = getChildrenAsList(), n = children.length;
    final loose = constraints.loosen(), sizes = List.filled(n, Size.zero);
    Size lay(RenderBox child, BoxConstraints c) => dry
        ? child.getDryLayout(c)
        : (child..layout(c, parentUsesSize: true)).size;
    var used = _gaps(n);
    var folding = 0;
    for (var i = 0; i < n; i++) {
      if (_folding(i)) {
        folding++;
      } else {
        sizes[i] = lay(children[i], loose);
        used += sizes[i].width;
      }
    }
    if (folding > 0) {
      final each = math.max(constraints.maxWidth - used, 0.0) / folding;
      for (var i = 0; i < n; i++) {
        if (_folding(i)) {
          sizes[i] = lay(children[i], loose.copyWith(maxWidth: each));
        }
      }
    }
    return sizes;
  }

  Size _size(BoxConstraints constraints, List<Size> sizes) {
    final along =
        sizes.fold(0.0, (sum, s) => sum + s.width) + _gaps(sizes.length);
    final high = sizes.fold(0.0, (m, s) => math.max(m, s.height));
    return constraints.constrain(
      Size(constraints.hasBoundedWidth ? constraints.maxWidth : along, high),
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _size(constraints, _sizes(constraints, dry: true));

  @override
  void performLayout() {
    final sizes = _sizes(constraints, dry: false);
    size = _size(constraints, sizes);
    final spacers = _spacers,
        // The spacers between neighbours, and the places they are in.
        between = _before
            .skip(1)
            .fold(0, (sum, n) => sum + n),
        joints = _before.skip(1).where((n) => n > 0).length;
    var free = math.max(
      size.width -
          sizes.fold(0.0, (sum, s) => sum + s.width) -
          _gaps(sizes.length) +
          joints * _gap,
      0.0,
    );
    // Where an even share is too narrow to stand between two, those have the least room and the spacers at the ends share the rest.
    final tight = joints > 0 && free / spacers < _gap;
    if (tight) free = math.max(free - joints * _gap, 0);
    final sharing = tight ? spacers - between : spacers,
        each = sharing > 0 ? free / sharing : 0.0;
    var at = spacers > 0 ? 0.0 : free / 2;
    final starts = <double>[];
    for (final (i, s) in sizes.indexed) {
      at += i > 0 && (tight || _spaced(i) == 0) ? _gap : _spaced(i) * each;
      starts.add(at);
      at += s.width;
    }
    final middle = _middle;
    if (middle != null && !tight) {
      final wide = sizes[middle].width,
          first = middle == 0
              ? 0.0
              : starts[middle - 1] + sizes[middle - 1].width + _gap,
          last =
              (middle + 1 < starts.length
                  ? starts[middle + 1] - _gap
                  : size.width) -
              wide;
      if (last > first) {
        starts[middle] = ((size.width - wide) / 2).clamp(first, last);
      }
    }
    var child = firstChild;
    for (var i = 0; child != null; i++) {
      final s = sizes[i];
      (child.parentData! as _ToolbarRowData).offset = Offset(
        _rtl ? size.width - starts[i] - s.width : starts[i],
        (size.height - s.height) / 2,
      );
      child = childAfter(child);
    }
  }

  double _intrinsic(double height, {required bool least}) {
    var sum = 0.0;
    var n = 0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      sum += least
          ? child.getMinIntrinsicWidth(height)
          : child.getMaxIntrinsicWidth(height);
      n++;
    }
    return sum + _gaps(n);
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _intrinsic(height, least: true);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _intrinsic(height, least: false);

  double _high(double width) {
    var high = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      high = math.max(high, child.getMaxIntrinsicHeight(width));
    }
    return high;
  }

  @override
  double computeMinIntrinsicHeight(double width) => _high(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _high(width);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

/// The bar at the bottom of a screen: groups of glass buttons, 12 points apart, and words on glass. A [GlassBarSpacer] between them pushes
/// them apart; without one they stand together in the middle.
///
/// Its glass is 48 points high and lies 28 points from the sides and from the foot of the screen where there is a home indicator, as on an iPhone.
/// On an iPad it is 44 high, 10 from the sides and on the edge of the safe area. The keyboard reaches it once with Tab and moves along it with the
/// arrows. From a search field or a slider in it, Tab goes on to the next control. A [GlassToolbarSearch] among its children is a search that
/// opens over the keyboard. Needs a [GlassScope] above it.
///
/// ```dart
/// GlassToolbar(
///   children: [
///     GlassButtonGroup(items: [delete]),
///     const GlassBarSpacer(),
///     GlassButtonGroup(items: [move, reply]),
///     const GlassBarSpacer(),
///     GlassButtonGroup(items: [compose]),
///   ],
/// )
/// ```
class GlassToolbar extends StatelessWidget {
  /// Creates a toolbar.
  const GlassToolbar({super.key, required this.children, this.semanticLabel});

  /// Its groups, words and spacers, in reading order.
  final List<Widget> children;

  /// The name for a screen reader.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final safe = MediaQuery.paddingOf(context);
    // Its groups and words, and how many spacers stand before each.
    final row = <Widget>[], before = <int>[];
    var spacers = 0;
    for (final child in children) {
      if (child is GlassBarSpacer) {
        spacers++;
      } else {
        row.add(child);
        before.add(spacers);
        spacers = 0;
      }
    }
    // Words between the only two spacers stand in the middle of the bar, as what iOS has at a toolbar's status placement: 201 of 402 and 417 of
    // 834, with 112 of buttons before them and 75 after.
    final middle = before.fold(spacers, (sum, n) => sum + n) == 2
        ? row.indexed
              .where(
                (it) =>
                    it.$2 is GlassBarStatus &&
                    before[it.$1] == 1 &&
                    (it.$1 + 1 < row.length ? before[it.$1 + 1] : spacers) == 1,
              )
              .map((it) => it.$1)
              .firstOrNull
        : null;
    final desk = macSizesAt(context),
        onKeys = KeyboardRowScope.on(context),
        low = onKeys && KeyboardRowScope.lowOf(context),
        place = low ? GlassBarPlace.top : GlassBarPlace.bottom,
        // On a Mac as far from the window's edges as the keys of its bar at the top, 10 and 14. Over the keyboard 16, as iOS 27.2's row
        // (its first button 21 in, 5 inside the glass); on a phone on its side 10 from the safe area (the first button 14 in, 4 inside).
        // On an iPad 10, and over the keyboard 20; on a phone 28.
        beside = desk || low
            ? 10.0
            : switch ((_isPad(context), onKeys)) {
                (true, true) => 20.0,
                (true, false) => 10.0,
                (false, true) => 16.0,
                (false, false) => 28.0,
              };
    final searches = children.whereType<GlassToolbarSearch>().length;
    assert(searches < 2, 'A toolbar has one search at most.');
    assert(
      !onKeys || searches == 0,
      'The row over the keyboard has no search of its own.',
    );
    // On a Mac it is a field like any other.
    final searched = searches > 0 && !desk,
        // How far segments among them reach over the line of the others.
        over = searched
            ? math.max(
                (barSegmentsHigh -
                        _Keys.of(context, GlassBarPlace.bottom).height) /
                    2,
                0.0,
              )
            : 0.0;
    final row0 = searched
        ? SearchRow(
            semanticLabel: semanticLabel,
            high: _Keys.of(context, GlassBarPlace.bottom).height,
            over: over,
            beside: beside,
            apart: _betweenIn(context),
            children: children,
          )
        : Padding(
            padding: EdgeInsets.only(
              left: beside + safe.left,
              right: beside + safe.right,
            ),
            child: _Foot(
              under: onKeys ? 0 : glassToolbarFoot(context, safe.bottom),
              line: _Keys.of(context, place).height,
              child: RawToolbar(
                semanticLabel: semanticLabel,
                child: _ToolbarRow(
                  gap: _betweenIn(context),
                  before: before,
                  after: spacers,
                  folds: [for (final child in row) _folds(child)],
                  middle: middle,
                  children: row,
                ),
              ),
            ),
          );
    final bar = BarOwnFlight(
      bar: this,
      ends: const {BarEnd.foot},
      child: _flowsHeld(context, row0),
    );
    return _Place(
      place: place,
      child: BarSlot(
        end: BarEnd.foot,
        // With less transparency, what lies under the toolbar is blurred all but flat, from 12 points over its glass to the foot (868 to
        // 956); with more contrast alone it is left as it is.
        child:
            GlassScope.reduceTransparencyOf(context) &&
                !onKeys &&
                !NoScrollEdge.of(context)
            ? Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    top: over - _between,
                    bottom: 0,
                    child: const GlassScrollEdge.backing(),
                  ),
                  bar,
                ],
              )
            : bar,
      ),
    );
  }
}

// Room [under] a toolbar's row. Its glass, [line] high, keeps its place there when one of the row is higher, as segments are on an iPad: that
// one reaches into the room by as much as over the line.
class _Foot extends SingleChildRenderObjectWidget {
  const _Foot({required this.under, required this.line, required super.child});

  final double under, line;

  @override
  _RenderFoot createRenderObject(BuildContext context) =>
      _RenderFoot(under, line);

  @override
  void updateRenderObject(BuildContext context, _RenderFoot renderObject) =>
      renderObject
        ..under = under
        ..line = line;
}

class _RenderFoot extends RenderShiftedBox {
  _RenderFoot(this._under, this._line) : super(null);

  double _under;
  set under(double value) {
    if (value == _under) return;
    _under = value;
    markNeedsLayout();
  }

  double _line;
  set line(double value) {
    if (value == _line) return;
    _line = value;
    markNeedsLayout();
  }

  double _high(double row) =>
      row + math.max(_under - math.max((row - _line) / 2, 0), 0);

  BoxConstraints _room(BoxConstraints constraints) =>
      constraints.deflate(EdgeInsets.only(bottom: _under));

  Size _size(BoxConstraints constraints, Size row) =>
      constraints.constrain(Size(row.width, _high(row.height)));

  @override
  double computeMinIntrinsicHeight(double width) =>
      _high(super.computeMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _high(super.computeMaxIntrinsicHeight(width));

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _size(constraints, child?.getDryLayout(_room(constraints)) ?? Size.zero);

  @override
  void performLayout() {
    final child = this.child?..layout(_room(constraints), parentUsesSize: true);
    size = _size(constraints, child?.size ?? Size.zero);
  }
}

// A large title under the buttons and the line under it at the device's size of text, measured on Apple's (iOS 27.2, an iPhone Air and an
// iPad Pro 11-inch): they grow at the accessibility sizes too, where the small title and the buttons stop.
class _LargeWords {
  _LargeWords.of(BuildContext context)
    : _body = glassScreenText(context).scale(17);

  // The size of words of 17 points.
  final double _body;

  static const _bodies = [
        14.0,
        17.0,
        19.0,
        21.0,
        23.0,
        28.0,
        33.0,
        40.0,
        47.0,
        53.0,
      ],
      _titles = [31.0, 34.0, 36.0, 38.0, 40.0, 44.0, 48.0, 52.0, 56.0, 60.0],
      _unders = [11.0, 11.0, 13.0, 15.0, 17.0, 20.0, 24.0, 29.0, 34.0, 40.0],
      _tops = [6.33, 3.67, 1.67, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, -.67],
      _lowers = [2.33, 2.33, 2.67, 3.67, 4.33, 5.0, 5.2, 6.5, 7.8, 10.0];

  double _of(List<double> sizes) {
    if (_body <= _bodies.first) return sizes.first;
    final i = _bodies.indexWhere((b) => _body <= b);
    if (i < 0) return sizes.last;
    final from = _bodies[i - 1];
    return sizes[i - 1] +
        (sizes[i] - sizes[i - 1]) * (_body - from) / (_bodies[i] - from);
  }

  // The sizes of the two.
  double get title => _of(_titles);
  double get under => _of(_unders);

  // How far under the buttons' room of 54 the title's line starts, and how much lower over a subtitle: as leaves the letters on Apple's line,
  // which stays where it is until the title starts right under that room. From there on the bar is higher, by `more`, and the page keeps its
  // distance from the letters.
  double get top => _of(_tops);
  double get lower => _of(_lowers);
  double get more => math.max(0, (title - 38) * .955);

  // How far the line under the title goes into the title's.
  double get into => 2.67 + (title - 34) * .244;
}

// The title over its subtitle: one over the other in the middle of each other, as on iOS, and both at the start where one of them is cut
// short (iOS 27.2: "Inbox" over a subtitle cut at the buttons, both 16 in).
class _TitleLines extends MultiChildRenderObjectWidget {
  const _TitleLines({required this.start, required super.children});

  // A line's height for its size: 41, 27, 21, 18, 15 and 13 points at 34, 22, 17, 15, 12 and 11, and as much over that as leaves the letters where Apple's
  // stand, in a browser's font too. [SystemTextStyle] says why.
  static double line(double size) => switch (size) {
    GlassNavigationBar._largeWords => 41 / 34,
    GlassNavigationBar._overSubtitle => 27 / 22,
    17 => 21 / 17,
    15 => 18.4 / 15,
    12 => 14.9 / 12,
    _ => 13.49 / 11,
  };

  // At the start whether cut or not.
  final bool start;

  @override
  _RenderTitleLines createRenderObject(BuildContext context) =>
      _RenderTitleLines(start, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderTitleLines render) =>
      render
        ..start = start
        ..way = Directionality.of(context);
}

class _TitleLinesData extends ContainerBoxParentData<RenderBox> {}

class _RenderTitleLines extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _TitleLinesData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _TitleLinesData> {
  _RenderTitleLines(this._start, this._way);

  bool _start;
  set start(bool to) {
    if (to == _start) return;
    _start = to;
    markNeedsLayout();
  }

  TextDirection _way;
  set way(TextDirection to) {
    if (to == _way) return;
    _way = to;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _TitleLinesData) {
      child.parentData = _TitleLinesData();
    }
  }

  // A subtitle cut short keeps [_TitleRow.beside] from the buttons' glass where the title comes [_TitleRow.gap] from it, as on iOS 27.2
  // (cut 12 before the glass, its title not cut).
  static const _subtitleKeeps = _TitleRow.beside - _TitleRow.gap;

  Size _lay(BoxConstraints constraints, {required bool place}) {
    var wide = 0.0, high = 0.0, cut = false;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      final loose = BoxConstraints(
        maxWidth: child == firstChild
            ? constraints.maxWidth
            : math.max(constraints.maxWidth - _subtitleKeeps, 0),
      );
      final size = place
          ? (child..layout(loose, parentUsesSize: true)).size
          : child.getDryLayout(loose);
      wide = math.max(wide, size.width);
      high += size.height;
      if (place &&
          child.getMaxIntrinsicWidth(double.infinity) > loose.maxWidth + .01) {
        cut = true;
      }
    }
    final size = constraints.constrain(Size(wide, high));
    if (!place) return size;
    final atStart = _start || cut, rtl = _way == TextDirection.rtl;
    var y = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      final free = size.width - child.size.width;
      (child.parentData! as _TitleLinesData).offset = Offset(
        atStart ? (rtl ? free : 0) : free / 2,
        y,
      );
      y += child.size.height;
    }
    return size;
  }

  @override
  void performLayout() => size = _lay(constraints, place: true);

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _lay(constraints, place: false);

  @override
  double computeMinIntrinsicWidth(double height) {
    var wide = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      wide = math.max(wide, child.getMinIntrinsicWidth(double.infinity));
    }
    return wide;
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    var wide = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      wide = math.max(wide, child.getMaxIntrinsicWidth(double.infinity));
    }
    return wide;
  }

  @override
  double computeMinIntrinsicHeight(double width) {
    var high = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      high += child.getMinIntrinsicHeight(width);
    }
    return high;
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    var high = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      high += child.getMaxIntrinsicHeight(width);
    }
    return high;
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToFirstActualBaseline(baseline);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

/// Marks a [GlassToolbar] that stands on the keyboard ([GlassKeyboardToolbar]): its glass on the keyboard's top, 16 points from the sides;
/// on a phone turned on its side as low as a bar at the top, 10 from the sides, as iOS 27.2's row there (44 high, buttons 36).
class KeyboardRowScope extends InheritedWidget {
  /// Marks the toolbars in [child]; [low] on a phone on its side.
  const KeyboardRowScope({super.key, this.low = false, required super.child});

  /// Whether the row takes a bar at the top's sizes.
  final bool low;

  /// Whether a toolbar at [context] stands on the keyboard.
  static bool on(BuildContext context) =>
      context.getInheritedWidgetOfExactType<KeyboardRowScope>() != null;

  /// Whether a toolbar at [context] stands on the keyboard as low as a bar at the top.
  static bool lowOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<KeyboardRowScope>()?.low ?? false;

  @override
  bool updateShouldNotify(KeyboardRowScope oldWidget) => low != oldWidget.low;
}
