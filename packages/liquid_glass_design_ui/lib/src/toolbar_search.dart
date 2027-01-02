import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'app.dart' show ComesOut;
import 'bar.dart'
    show
        GlassBarSpacer,
        GlassButtonGroup,
        GlassNavigationBar,
        GlassToolbar,
        OnSharedGlass,
        glassToolbarFoot,
        inTopBar,
        sharedSigns;
import 'bar_flight.dart' show BarEnd, BarPiece, BarSign, BarSignId, BarSlot;
import 'button.dart';
import 'change.dart' show lookOf;
import 'choice.dart';
import 'faint.dart';
import 'fields.dart' show SearchPill, searchCloseGlyph, searchMost;
import 'glass.dart';
import 'group.dart';
import 'keyboard_ride.dart';
import 'laws.dart' show GlassKind;
import 'margin.dart';
import 'motion.dart' show OpenSignal, Opener;
import 'presence.dart';
import 'ring.dart';
import 'run.dart' show Moves, Run, spring;
import 'scroll_edge.dart' show GlassScrollEdge, GlassScrollEdgeStyle;
import 'search_tokens.dart';
import 'sizes.dart';
import 'soft.dart';
import 'tones.dart';
import 'whole.dart' show WholeWords, WordGroup, WordRoom;

/// The search among the buttons of a [GlassToolbar], as Apple's in the bar at the foot of a screen: a field in the room its neighbours
/// leave, or with [GlassToolbarSearch.button] a round button until it is used. The page stays the app's own; `GlassBarSearch` fades a field over
/// a whole bar and shows the results in the page's place.
///
/// Used, it becomes a field over the keyboard with a round button beside it that ends the search; the toolbar's other buttons leave
/// meanwhile. It is one field the whole way: its words, its cursor and its focus stay as it moves, and it rides on the keyboard. The
/// keyboard's search key puts the keyboard away, and the field stays at the foot of the screen with its words until the search is ended, or
/// left empty. Escape ends it too, and so does Android's back.
///
/// Put the toolbar at the foot of the whole screen, where the keyboard comes over it. Meanwhile show what is found, and leave out the
/// bar at the top, as [onOpenChanged] says. To open it yourself, ask [focusNode] for the focus.
///
/// Suggestions are rows of the page. Put a [TextFieldTapRegion] round them: a touch anywhere else ends a search without words on an iPad
/// and a Mac.
///
/// On an iPad and a Mac put it last in [GlassNavigationBar.trailing], where their search is, and leave that bar and the page as they are.
/// It stays there, [width] wide. On an iPad it widens while it is used, or comes out of its round button, and ends as it loses the focus
/// without words. On a Mac (see [macSizesAt]) it is a field, and gives way to the title and the other buttons in a narrow window, down to 160
/// points; where there is less it is a round button that the field comes out of.
///
/// ```dart
/// GlassToolbar(
///   children: [
///     GlassButtonGroup(items: [filter]),
///     GlassToolbarSearch(
///       onChanged: (words) => setState(() => query = words),
///       onOpenChanged: (open) => setState(() => searching = open),
///     ),
///     GlassButtonGroup(items: [compose]),
///   ],
/// )
/// ```
class GlassToolbarSearch extends StatelessWidget {
  /// A field that takes the room its neighbours leave.
  const GlassToolbarSearch({
    super.key,
    this.controller,
    this.focusNode,
    this.hintText,
    this.onChanged,
    this.onSubmitted,
    this.onOpenChanged,
    this.closeLabel,
    this.clearLabel,
    this.tokens = const [],
    this.onTokenRemoved,
    this.scopes = const [],
    this.scope = 0,
    this.onScopeChanged,
    this.enabled = true,
    this.width = 240,
    this.kind = GlassKind.regular,
    this.brightness,
  }) : _button = false;

  /// A round button with a lens, that the field comes out of and goes back into. In the bar at the top it shares the glass of the
  /// [GlassButtonGroup] right before it, if both are of the same kind and that has no tint, and the two part as the search opens; put a
  /// [GlassBarSpacer] between them for glass of its own.
  const GlassToolbarSearch.button({
    super.key,
    this.controller,
    this.focusNode,
    this.hintText,
    this.onChanged,
    this.onSubmitted,
    this.onOpenChanged,
    this.closeLabel,
    this.clearLabel,
    this.tokens = const [],
    this.onTokenRemoved,
    this.scopes = const [],
    this.scope = 0,
    this.onScopeChanged,
    this.enabled = true,
    this.width = 240,
    this.kind = GlassKind.regular,
    this.brightness,
  }) : _button = true;

  final bool _button;

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Shown while it is empty; "Search", in the app's language, when null.
  final String? hintText;

  /// Called on every change of the words.
  final ValueChanged<String>? onChanged;

  /// Called by the keyboard's search key.
  final ValueChanged<String>? onSubmitted;

  /// Called as the search begins and as it ends. On a phone it begins as the keyboard sets off, so that what your page does then goes with it.
  final ValueChanged<bool>? onOpenChanged;

  /// What a screen reader calls the round button that ends the search; "Close", in the app's language, when null.
  final String? closeLabel;

  /// What a screen reader calls the button that clears the words; "Clear text", in the app's language, when null.
  final String? clearLabel;

  /// What it searches by besides the words, each a small plate before them. The cursor and the selection take a token for one letter.
  /// Backspace behind one chooses it, and the next one deletes it.
  final List<GlassSearchToken> tokens;

  /// Called with a token that was deleted, or with each as the search is cleared: leave it out of [tokens] then.
  final ValueChanged<GlassSearchToken>? onTokenRemoved;

  /// Where to search, side by side on glass of their own while the search is on; mostly a word each. None when empty: give them only once
  /// there are words, and they come with the first letter.
  final List<Widget> scopes;

  /// The chosen one of the [scopes].
  final int scope;

  /// Called as another one of the [scopes] is chosen.
  final ValueChanged<int>? onScopeChanged;

  /// Whether it can be used; it is faint when not.
  final bool enabled;

  /// How wide it is in a bar at the top, 240 as an iPad's unless you say otherwise. While it is used on an iPad it is 40 wider. In a
  /// [GlassToolbar] at the foot of a phone or an iPad it takes the room its neighbours leave instead.
  final double width;

  /// Regular or clear glass, the same as its neighbours'.
  final GlassKind kind;

  /// Light or dark, the same as its neighbours'; the platform's when null.
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) => macSizesAt(context) || inTopBar(context)
      ? _InPlace(
          this,
          beside: _Spot.of(context)?.beside,
          room: _Spot.of(context)?.room,
          fills: _Spot.of(context)?.fills ?? false,
          title: _Spot.of(context)?.title,
        )
      : throw FlutterError(
          'A GlassToolbarSearch must be one of the children of a GlassToolbar itself, not inside another widget there, or in '
          "GlassNavigationBar.trailing. Only with a Mac's sizes can it be anywhere else.",
        );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(EnumProperty('kind', kind));
  }
}

/// Where a search shows its scopes that has no room for them itself: under the page's bar. Not exported.
abstract interface class ScopesRoom {
  static final _all = <(ScopesRoom, Element)>[];

  /// Says that [room] is on the screen at [context].
  static void add(ScopesRoom room, BuildContext context) =>
      _all.add((room, context as Element));

  /// Says that [room] is gone.
  static void remove(ScopesRoom room) =>
      _all.removeWhere((entry) => entry.$1 == room);

  // The nearest one on the page of [context].
  static ScopesRoom? _near(BuildContext context) {
    final above = <Element, int>{context as Element: 0};
    context.visitAncestorElements((element) {
      if (element.widget is Overlay) return false;
      above[element] = above.length;
      return true;
    });
    ScopesRoom? near;
    var steps = above.length;
    for (final (room, element) in _all) {
      element.visitAncestorElements((element) {
        final at = above[element];
        if (at != null && at < steps) {
          near = room;
          steps = at;
        }
        return at == null;
      });
    }
    return near;
  }

  /// Shows the scopes of [search], which is [from]'s, or none.
  void showScopes(Object from, GlassToolbarSearch? search);
}

// A search under way: its words, its focus, and when it begins and ends.
mixin _Searches<T extends StatefulWidget> on State<T> {
  GlassToolbarSearch get _search;
  TextEditingController? _ownText;
  FocusNode? _ownFocus;
  bool _open = false;

  TextEditingController get _text =>
      _search.controller ?? (_ownText ??= TextEditingController());
  // The words with the tokens before them, where there may be some.
  TokenText? _withTokens;
  TextEditingController get _typed {
    final search = _search;
    if (search.tokens.isEmpty && search.onTokenRemoved == null) return _text;
    if (_withTokens?.words != _text) {
      _withTokens?.dispose();
      _withTokens = TokenText(_text);
    }
    return _withTokens!
      ..tokens = search.tokens
      ..onRemoved = (token) => _search.onTokenRemoved?.call(token);
  }

  bool get _empty => _text.text.isEmpty && _search.tokens.isEmpty;

  FocusNode get _focus =>
      _search.focusNode ??
      (_ownFocus ??= FocusNode(debugLabel: 'GlassToolbarSearch'));

  // Tells its round button that it goes: Apple's is dark in the first frame of that, and then fades where it stands.
  final _ends = OpenSignal();

  void _set(bool open) {
    if (open == _open) return;
    if (!open) _ends.speak();
    setState(() => _open = open);
    _search.onOpenChanged?.call(open);
    _tellScopes();
  }

  // Whether its scopes stand with it, and not in the page's room.
  bool get _hasScopes => false;
  ScopesRoom? _room;

  void _tellScopes() {
    if (_hasScopes || _room == null && (!_open || _search.scopes.isEmpty)) {
      return;
    }
    // The room is another part of the page, which may be built already.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final shown = _open && _search.scopes.isNotEmpty,
          room = _room ??= ScopesRoom._near(context);
      assert(
        room != null || !shown,
        'A GlassToolbarSearch with scopes needs a GlassBarRoom on its page, which shows them.',
      );
      room?.showScopes(this, shown ? _search : null);
      if (!shown) _room = null;
    });
  }

  @override
  void didUpdateWidget(T old) {
    super.didUpdateWidget(old);
    _tellScopes();
  }

  // Apple's: the search goes on without the keyboard while there are words.
  void _focusChanged(bool on) {
    if (on || _empty) _set(on);
  }

  // Whether it ends as it loses the focus without words, for want of a round button: on an iPad, as Apple's.
  bool get _endsAlone => false;

  void _changed(String words) {
    _search.onChanged?.call(words);
    // Apple's: words cleared once the keyboard is away end it too.
    if (_endsAlone && _empty && !_focus.hasFocus) _set(false);
  }

  // Apple's: a touch anywhere else ends a search without words, as the finger goes up: a row it was on may bring the next page in, with the
  // field as it is.
  void _touchedElsewhere(PointerEvent _) {
    if (_endsAlone && _open && _empty) _focus.unfocus();
  }

  // The button it may come out of.
  final _button = FocusNode(debugLabel: 'GlassToolbarSearch button');
  bool _byKey = false;

  void _start() {
    _byKey =
        _button.hasFocus &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    _focus.requestFocus();
  }

  void _end() {
    if (!_open) return;
    _focus.unfocus();
    if (!_empty) {
      final words = _text.text.isNotEmpty;
      _typed.clear();
      if (words) _search.onChanged?.call('');
    }
    _set(false);
    if (!_byKey) return;
    _byKey = false;
    // Back to the button it came from, once that can be reached again.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_open) _button.requestFocus();
    });
  }

  @override
  void dispose() {
    if (_room case final room?) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => room.showScopes(this, null),
      );
    }
    _ends.dispose();
    _withTokens?.dispose();
    _ownText?.dispose();
    _ownFocus?.dispose();
    _button.dispose();
    super.dispose();
  }

  // The round button that ends it.
  Widget _close(BuildContext context, double high, {required double sign}) =>
      Builder(
        builder: (context) => BarPiece(
          look: lookOf(context, _search.kind, _search.brightness),
          signs: const {0: BarSignId(tag: #close)},
          press: (_) => _end(),
          open: _open,
          child: Opener(
            opened: _ends,
            atOnce: true,
            child: GlassButton.round(
              onPressed: _end,
              diameter: high,
              kind: _search.kind,
              brightness: _search.brightness,
              semanticLabel:
                  _search.closeLabel ??
                  RawWidgetsLocalizations.of(context).closeButtonLabel,
              icon: BarSign(
                index: 0,
                child: Builder(
                  builder: (context) => searchCloseGlyph(
                    IconTheme.of(context).color ?? const Color(0xFF000000),
                    sign,
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  // What lies on its glass, for the flight from page to page, and what a press on one of them does meanwhile.
  Map<int, BarSignId> get _signs => const {
    0: BarSignId(tag: #lens),
    1: BarSignId(tag: #words),
    2: BarSignId(tag: #clear),
    _onButton: BarSignId(tag: #lens),
  };
  // The lens on the button, while the field's own may still be seen.
  static const _onButton = 3;
  void _press(int sign) => _start();

  // Whether nothing but the search lies on its glass.
  bool get _alone => true;

  // Whether a search that folds is more its button than the field.
  bool get _isButton => !_open;

  // What is on the glass of one that folds into its button, and that button with the `lens`.
  Widget _unfolded(_Way way, double high, Widget lens, Widget words) => _Room(
    high: high,
    least: 120,
    child: Row(
      children: [
        BarSign(
          index: 0,
          child: ListenableBuilder(
            listenable: way,
            builder: (context, child) => Opacity(
              opacity: way.lens,
              child: _Larger(by: 1 - way.open, child: child!),
            ),
            child: lens,
          ),
        ),
        Expanded(
          child: _words(
            ListenableBuilder(
              listenable: way,
              // The hint fades by itself.
              builder: (context, child) => Opacity(
                opacity: _typed.text.isEmpty ? 1 : way.words,
                child: child,
              ),
              child: words,
            ),
          ),
        ),
      ],
    ),
  );
  Widget _folded(
    BuildContext context,
    double high,
    Widget lens,
    Widget Function(Widget child) button,
  ) => button(const SizedBox.expand());

  // The words of one that folds, which are out of reach while it is a button.
  Widget _words(Widget words) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    descendantsAreTraversable: _open,
    child: ExcludeSemantics(
      excluding: !_open,
      child: IgnorePointer(
        ignoring: !_open,
        child: BarSign(index: 1, wide: true, child: words),
      ),
    ),
  );

  // The field in a page's bar: as another page comes in it stays in its place there, with the buttons, and becomes that page's.
  Widget _piece(
    BuildContext context,
    _Way way, {
    required double high,
    required bool folds,
  }) => Builder(
    builder: (context) => BarPiece(
      look: lookOf(context, _search.kind, _search.brightness),
      signs: _signs,
      press: _press,
      search: true,
      button: folds && _isButton,
      // Measured on Apple's: in the bar at the top it is taken over even with words in it.
      open: _open && !inTopBar(context),
      child: _field(context, way, high: high, folds: folds),
    ),
  );

  // The field keeps its keyboard as a change of width puts it in a different row.
  final _editor = GlobalKey();

  // The field, `high` at rest; where it `folds` it is a button until it is open.
  Widget _field(
    BuildContext context,
    _Way way, {
    required double high,
    required bool folds,
    bool flat = false,
    double most = searchMost,
  }) {
    final search = _search, folded = folds && !_open;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: most,
      child: Faint(
        off: !search.enabled && _alone,
        child: SearchPill(
          controller: _typed,
          focusNode: _focus,
          high: high,
          hintText: search.hintText,
          clearLabel: search.clearLabel,
          enabled: search.enabled,
          kind: search.kind,
          brightness: search.brightness,
          onChanged: _changed,
          onSubmitted: search.onSubmitted,
          onFocusChange: _focusChanged,
          onEscape: _end,
          // Apple's: a touch on the page leaves it the keyboard. Flutter's fields let go of it in a browser. With a Mac's sizes it does so itself.
          onTapOutside: macSizesAt(context) ? null : (_) {},
          glows: way.glows,
          hintWay: folds ? way : null,
          hintLook: folds ? () => way.hint : null,
          caret: way.caret,
          flat: flat,
          button: !folded
              ? null
              : (context, lens) => _folded(
                  context,
                  high,
                  lens,
                  (child) => RawButton(
                    focusNode: _button,
                    onPressed: search.enabled ? _start : null,
                    semanticLabel: RawWidgetsLocalizations.of(context)
                        .searchFieldLabel,
                    builder: (context, states, _) => Ring(
                      shown: states.contains(WidgetState.focused),
                      child: child,
                    ),
                  ),
                ),
          arrange: (context, lens, words) {
            final field = KeyedSubtree(key: _editor, child: words);
            if (folds) return _unfolded(way, high, lens, field);
            return Row(
              children: [
                BarSign(index: 0, child: lens),
                Expanded(child: BarSign(index: 1, wide: true, child: field)),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// What comes after something else has set off: nothing for [wait] seconds, then there within a quarter of one.
class Follows extends Curve {
  /// Creates it.
  const Follows(this.wait);

  /// How long it waits.
  final double wait;

  /// How long all of it takes.
  double get seconds => wait + .3;

  // Measured on Apple's: a spring of .25 s that doesn't swing.
  @override
  double transformInternal(double t) {
    final x = 8 * math.pi * math.max(t * seconds - wait, 0);
    return 1 - (1 + x) * math.exp(-x);
  }
}

/// The search under a page's title: how far it is out there, and how far on its way to the bar's place. Not exported.
class TitleField extends ChangeNotifier implements ComesOut, _Way {
  /// Creates it.
  TitleField(TickerProvider vsync) {
    _ticker = vsync.createTicker(_tick);
  }

  late final Ticker _ticker;
  Duration _last = Duration.zero;
  final _run = Run(), _slide = Run(points: true);

  // Measured on Apple's: the same spring as the page's under it.
  static final _rises = spring(340, .19), _slides = spring(350, 0);

  @override
  double whole = 54;

  /// Whether it is always out.
  bool stays = false;

  /// Whether the search is on.
  bool searching = false;

  /// How far a bar that hides on scroll has gone up, in points: a field that stays goes up with it.
  double get ridden => _ridden;
  double _ridden = 0;
  set ridden(double points) {
    if (points == _ridden) return;
    _ridden = points;
    notifyListeners();
  }

  /// How much room the search's scopes take while it is on, and take back on its way out.
  double scopes = 0;

  // How long ago the search began or ended, in seconds.
  double _since = 0;

  // Measured on Apple's: the scopes set off this long after the field, and as it goes back they are gone at once.
  static const _late = Follows(.13);

  /// How much there is of the scopes.
  double get follows => searching && _run.x != 0
      ? _late.transform((_since / _late.seconds).clamp(0.0, 1.0))
      : 0;

  @override
  bool get pulls => !stays && !searching;

  double _out = 0;
  @override
  double get out => stays ? whole : _out;
  @override
  set out(double points) {
    if (points == _out) return;
    _slide.put(points);
    _put(points);
  }

  void _put(double points) {
    // Laid out again, the list asks for the same place.
    if ((points - _out).abs() < 1e-6) return;
    _out = points;
    notifyListeners();
  }

  /// How far it is on its way to the bar's place, 0 to 1 and a little past.
  double get rise => _run.x;

  @override
  double get open => _run.x.clamp(0.0, 1.0);
  @override
  double get lens => 1;
  @override
  double get words => 1;
  @override
  (double, double) get hint => (words, 0);
  @override
  bool get caret => true;
  @override
  bool get glows => _glows;
  bool _glows = false;

  // Whether it has stopped under the bar's buttons, with the page going under it, and how far it is glass for that.
  bool? _stopped;
  final _stops = Run();
  // Measured on Apple's: it turns by the clock and not with the page, as the small title comes.
  static final _turns = spring(250, 0);

  /// Says whether it stands still while the page goes under it: flat till then, it turns into glass. [moves] is null while the page is built.
  void stop({required bool on, required Moves? moves}) {
    if (on == _stopped) return;
    if (_stopped == null || moves == null || moves == Moves.none) {
      _stops.put(on ? 1 : 0);
    } else {
      _stops.go(on ? 1 : 0, _turns, null);
      _start();
    }
    _stopped = on;
    if (moves != null) notifyListeners();
  }

  /// How much of it is glass.
  // Measured on Apple's: as a search begins all of it by a third of the way up, and as it ends it goes with the way.
  double get glass =>
      math.max(_stops.x, searching ? (_run.x * 3).clamp(0.0, 1.0) : open);

  /// Begins the search or ends it.
  void go({required bool open, required bool atTop, required Moves moves}) {
    searching = open;
    _glows = open && _stops.x == 1 && moves == Moves.all;
    // The list has scrolled where the field would be.
    if (!open && !atTop) out = 0;
    if (open && !stays) out = _out;
    if (moves == Moves.none || moves == Moves.calm) {
      _run.put(open ? 1 : 0);
      _since = _late.seconds;
      if (open || atTop) _put(whole);
    } else {
      _run.go(open ? 1 : 0, _rises, null);
      _since = 0;
      if (atTop) _slide.go(whole, _slides, null);
      _start();
    }
    notifyListeners();
  }

  void _start() {
    if (_ticker.isActive) return;
    _last = Duration.zero;
    _ticker.start();
  }

  void _tick(Duration now) {
    final dt = math.min((now - _last).inMicroseconds / 1e6, .1);
    _last = now;
    final rises = _run.step(dt),
        slides = _slide.step(dt),
        turns = _stops.step(dt);
    _since += dt;
    if (open > _Move._dark) _glows = false;
    if (slides) _put(_slide.x);
    if (rises || turns) notifyListeners();
    if (!rises && !slides && !turns) _ticker.stop();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }
}

/// The search of a [GlassNavigationBar] over a page, in its place under the title or, used, in the bar's. Not exported.
class TitleSearch extends StatefulWidget {
  /// Creates it.
  const TitleSearch({
    super.key,
    required this.bar,
    required this.search,
    required this.field,
    required this.rest,
    required this.top,
    required this.edge,
    required this.ground,
  });

  /// How an app wants the page veiled while the search is open, and the colour that fills it, where that is known.
  final GlassScrollEdgeStyle? edge;

  /// See [edge].
  final Color? Function() ground;

  /// The bar, for its look and what scrolls under it.
  final GlassNavigationBar bar;

  /// The search itself.
  final GlassToolbarSearch search;

  /// Where it is.
  final TitleField field;

  /// How far down it stands at rest, and used.
  final double rest, top;

  // Measured on Apple's: 44 high round words of 17 points, 58 round 23 and 96 round 40.
  /// How high the field is.
  static double highOf(BuildContext context) =>
      44 + 2.28 * math.max(MediaQuery.textScalerOf(context).scale(17) - 17, 0);

  // Measured on Apple's.
  /// The room between the field and what is under it: the scopes, or the page.
  static const under = 10.0;

  // Apple's scopes are 36 high at every size of the words; ours grow with them, by up to a half. On a Mac they are as its segments.
  static double _scopesHigh(BuildContext context) {
    final (high, size, _) = _scopeSizes(context);
    return high +
        1.2 *
            (MediaQuery.textScalerOf(context)
                    .clamp(maxScaleFactor: _scopeMost)
                    .scale(size) -
                size);
  }

  static const _scopeMost = 1.5;

  // How high they are, how large their words, and how wide each. Measured on Apple's: 178 points on an iPad.
  static (double, double, double) _scopeSizes(BuildContext context) =>
      macSizesAt(context)
      ? (Sizes.desktop.segments, Sizes.desktop.body, 138)
      : (36, 15, 178);

  /// How much room [search]'s scopes take over the page.
  static double scopesOf(BuildContext context, GlassToolbarSearch search) =>
      search.scopes.isEmpty ? 0 : _scopesHigh(context);

  // How far the page is scrolled.
  double get _at => switch (bar.controller) {
    final scroll? when scroll.hasClients && scroll.positions.length == 1 =>
      scroll.offset,
    _ => 0,
  };

  /// How far the page is scrolled as it comes to stand under the bar's buttons: a large title has gone then.
  double get docks => math.max(rest - top - GlassScrollEdge.foot, 0);

  // How far down it stands: it goes with the page as far as the bar's buttons, and up with a bar that hides on scroll.
  double get _stands =>
      math.max(rest - _at, top + GlassScrollEdge.foot) - field.ridden;

  // Used it goes up.
  double get _y => _stands - up;

  /// How far it has gone up. The large title goes with it.
  double get up => (_stands - top) * field.rise;

  @override
  State<TitleSearch> createState() => _TitleSearchState();
}

/// The soft edge that the page goes under with a [search] on, and the ground there with less transparency. The bar's title and buttons come
/// back over it. Not exported.
class TitleEdge extends StatelessWidget {
  /// Creates it.
  const TitleEdge({super.key, required this.search});

  /// The search.
  final TitleSearch search;

  @override
  Widget build(BuildContext context) {
    final bar = search.bar,
        field = search.field,
        dense = GlassScope.reduceTransparencyOf(context),
        contrast = GlassScope.highContrastOf(context);
    return Align(
      alignment: Alignment.topCenter,
      child: TonesChange(
        brightness: search.search.brightness ?? bar.brightness,
        builder: (context, dark, _) => ListenableBuilder(
          listenable: Listenable.merge([field, bar.controller]),
          builder: (context, _) {
            final under = bar.scrollEdge
                ? (search._at / 8).clamp(0.0, 1.0) * field.open
                : 0.0;
            if (field.open == 0 || under == 0 && !dense && !contrast) {
              return const SizedBox.shrink();
            }
            final flat = dense || contrast,
                style = search.edge ?? GlassScrollEdgeStyle.soft,
                soft = style == GlassScrollEdgeStyle.soft && !flat,
                scopes = field.searching ? field.scopes : 0.0,
                    // Measured on Apple's: the page goes on as it is behind the field, and is veiled by three quarters under the status bar alone.
                    above =
                    soft && scopes == 0;
            return SizedBox(
              height: above
                  ? GlassNavigationBar.topOf(context)
                  : search._y +
                        TitleSearch.highOf(context) +
                        TitleSearch.under +
                        scopes +
                        (soft ? GlassScrollEdge.past : 0),
              child: GlassScrollEdge.field(
                dark: dark,
                shown: above ? .76 * under : under,
                color: bar.scrollEdgeColor,
                ground: search.ground,
                flat: flat,
                lift: contrast && !dense,
                style: style,
                alone: search.edge == null,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TitleSearchState extends State<TitleSearch> with _Searches {
  @override
  GlassToolbarSearch get _search => widget.search;
  @override
  bool get _hasScopes => true;
  @override
  bool get _endsAlone => MediaQuery.sizeOf(context).shortestSide >= 600;

  @override
  void _set(bool open) {
    if (open == _open) return;
    widget.field.go(
      open: open,
      atTop: widget._at <= 0,

      moves: Moves.of(context),
    );
    super._set(open);
  }

  // Measured on Apple's: flat at rest, as its system's third fill.
  static const _flat = Tones(
    Color(0x1F767680),
    Color(0x3D767680),
    Color(0x33767680),
    Color(0x52767680),
  );

  @override
  Widget build(BuildContext context) {
    final bar = widget.bar,
        field = widget.field,
        search = widget.search,
        high = TitleSearch.highOf(context),
        safe = MediaQuery.paddingOf(context),
        rtl = Directionality.of(context) == TextDirection.rtl,
            // Measured on Apple's: an iPad's field keeps its width, with no round button beside it.
            pad =
            _endsAlone,
        margin = pad ? 20.0 : sideMargin(context),
        // Measured on Apple's: used it is at most 896 wide, in the middle.
        narrows = pad
            ? math.max(MediaQuery.sizeOf(context).width - 2 * margin - 896, 0) /
                  2
            : 0.0,
        start = margin + (rtl ? safe.right : safe.left),
        end = margin + (rtl ? safe.left : safe.right);
    // Built again only as it turns into glass or back, and as the finger's light goes.
    Widget? pill;
    (bool, bool)? built;
    Widget pillOf({required bool flat}) {
      if (built != (flat, field.glows)) {
        built = (flat, field.glows);
        pill = _field(
          context,
          field,
          high: high,
          folds: false,
          flat: flat,
          most: double.infinity,
        );
      }
      return pill!;
    }

    return PopScope(
      canPop: !_open || defaultTargetPlatform != TargetPlatform.android,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _end();
      },
      child: TonesChange(
        brightness: search.brightness ?? bar.brightness,
        builder: (context, dark, strong) => ListenableBuilder(
          listenable: Listenable.merge([field, bar.controller]),
          builder: (context, _) {
            final open = field.open,
                rise = field.rise,
                glass = field.glass,
                y = widget._y,
                seen = math.min(field.out, high),
                tall = seen + (high - seen) * open,
                row = high + TitleSearch.under,
                scopes = field.searching
                    ? TitleSearch.scopesOf(context, search)
                    : 0.0;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                // Measured on Apple's: the two flow out of and into each other, as at a page's foot.
                Positioned.fill(
                  child: GlassGroup.internal(
                    spacing: 12,
                    lean: false,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        PositionedDirectional(
                          start: start + narrows * rise,
                          // Measured on Apple's: 11 between it and its round button.
                          end: end + (pad ? narrows : high + 11) * rise,
                          top: y,
                          height: tall,
                          child: TapRegion(
                            groupId: EditableText,
                            onTapOutside: _touchedElsewhere,
                            child: ExcludeSemantics(
                              excluding: tall == 0,
                              child: DecoratedBox(
                                decoration: ShapeDecoration(
                                  shape: const StadiumBorder(),
                                  color: Color.lerp(
                                    _flat.at(dark, strong),
                                    const Color(0x00767680),
                                    glass,
                                  ),
                                ),
                                child: OverflowBox(
                                  minHeight: high,
                                  maxHeight: high,
                                  child: GlassShared(
                                    share: glass == 1 && tall == high
                                        ? null
                                        : (
                                            glass: glass,
                                            // Measured on Apple's: gone at 32 of its 44 points, there at the whole of them.
                                            words:
                                                ((tall / high - 32 / 44) *
                                                        44 /
                                                        12)
                                                    .clamp(0.0, 1.0),
                                          ),
                                    child: pillOf(flat: glass == 0),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (open > 0 && !pad)
                          PositionedDirectional(
                            end: end,
                            top: y,
                            child: _Gone(
                              gone: !_open,
                              child: GlassShared(
                                share: open == 1
                                    ? null
                                    : (glass: open, words: open),
                                // Measured on Apple's: as it goes it ends at .89 of its size.
                                child: Transform.scale(
                                  scale: _open ? 1 : .89 + .11 * open,
                                  // It is as large as the field at every size of the words, and its cross with it.
                                  child: MediaQuery.withNoTextScaling(
                                    child: Builder(
                                      builder: (context) => _close(
                                        context,
                                        high,
                                        sign: 24 * high / 44,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                // Measured on Apple's: they come up with the field.
                if (scopes > 0 && field.follows > 0)
                  Positioned(
                    left: 0,
                    right: 0,
                    top: y + row,
                    height: scopes,
                    child: Opacity(
                      opacity: field.follows,
                      child: SearchScopes(search: search),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Where a search looks: its scopes on glass of their own, between the sides of the page and on a wide one in the middle. Not exported.
class SearchScopes extends StatefulWidget {
  /// Creates it.
  const SearchScopes({super.key, required this.search});

  /// The search.
  final GlassToolbarSearch search;

  @override
  State<SearchScopes> createState() => _SearchScopesState();
}

class _SearchScopesState extends State<SearchScopes> {
  final _words = WordGroup();

  @override
  Widget build(BuildContext context) {
    final search = widget.search,
        dark =
            (search.brightness ?? MediaQuery.platformBrightnessOf(context)) ==
            Brightness.dark,
        ink = dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000),
        safe = MediaQuery.paddingOf(context),
        pad = MediaQuery.sizeOf(context).shortestSide >= 600,
        side = pad ? 20.0 : sideMargin(context),
        count = search.scopes.length;
    final (high, size, each) = TitleSearch._scopeSizes(context);
    // A touch on them is no touch outside the field, which would end a search without words.
    final scopes = TextFieldTapRegion(
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: TitleSearch._scopeMost,
        child: Glass(
          kind: search.kind,
          brightness: search.brightness,
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: DefaultTextStyle.merge(
              style: TextStyle(
                fontSize: size,
                height: 1.2,
                leadingDistribution: TextLeadingDistribution.even,
                color: ink,
                decoration: TextDecoration.none,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              child: WordRoom(
                group: _words,
                count: count,
                beside: 16,
                height: high - 4,
                child: GlassChoice.segments(
                  count: count,
                  chosen: search.scope,
                  onChosen: search.enabled ? search.onScopeChanged : null,
                  brightness: search.brightness,
                  itemBuilder: (context, i, chosen) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Center(
                      child: WholeWords(group: _words, child: search.scopes[i]),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return Padding(
      padding: EdgeInsets.only(
        left: safe.left + side,
        right: safe.right + side,
      ),
      child: SizedBox(
        height: TitleSearch._scopesHigh(context),
        child: !pad || count > 4
            ? scopes
            : Center(
                child: ConstrainedBox(
                  // Measured on Apple's: up to four are as wide as that, and five take all of the width.
                  constraints: BoxConstraints(maxWidth: each * count),
                  child: SizedBox.expand(child: scopes),
                ),
              ),
      ),
    );
  }
}

// How far a search is on its way from its place at rest, and what is seen of it there.
abstract interface class _Way implements Listenable {
  /// How far it is open, 0 to 1.
  double get open;

  /// How strong the lens is.
  double get lens;

  /// How strong the words are.
  double get words;

  /// How strong and how blurred, in points, the hint is.
  (double, double) get hint;

  /// Whether the caret shows.
  bool get caret;

  /// Whether the light of the finger that opened it is still on it.
  bool get glows;
}

// Measured on Apple's: the lens is 21 points across on the button, 16.4 in the field.
class _Larger extends StatelessWidget {
  const _Larger({required this.by, this.grown = 1, required this.child});

  // How much of it, 0 to 1.
  final double by;

  // How much larger than that the text's size has made it, which the button doesn't follow.
  final double grown;
  final Widget child;

  @override
  Widget build(BuildContext context) => Transform.scale(
    scale: (1 + .28 * by) / grown,
    alignment: const AlignmentDirectional(-.57, -.24),
    child: child,
  );
}

/// A search's button in the bar at the top with the [group] before it. As Apple's they lie on one piece of glass until the search opens; then
/// the field comes out of its own end of that glass, and the group has glass of its own before it. Not exported.
class SearchBeside extends StatelessWidget {
  /// Creates it.
  const SearchBeside({super.key, required this.search, this.group, this.room});

  /// The search.
  final GlassToolbarSearch search;

  /// Where it says how much of the bar it takes.
  final SearchRoom? room;

  /// What shares its glass; nothing when null.
  final GlassButtonGroup? group;

  /// Whether [search] is a button until it is used.
  static bool folds(GlassToolbarSearch search) => search._button;

  /// Whether [group] can share the glass of [search]: both are made of the same.
  static bool shares(GlassButtonGroup group, GlassToolbarSearch search) =>
      group.tint == null &&
      group.kind == search.kind &&
      group.brightness == search.brightness;

  @override
  Widget build(BuildContext context) =>
      _Spot(beside: group, room: room, child: search);
}

/// A Mac's [search] at the end of the bar at the top, with the other buttons [before] it. Not exported.
class SearchAtEnd extends StatelessWidget {
  /// Creates it.
  const SearchAtEnd({
    super.key,
    this.before,
    required this.search,
    required this.between,
    required this.titled,
    required this.room,
  });

  /// The bar's other buttons at its end, told what to leave besides the search button.
  final Widget Function(double keep)? before;

  /// The search.
  final GlassToolbarSearch search;

  /// How far apart the two are.
  final double between;

  /// Whether the bar has a title.
  final bool titled;

  /// Where it says how much of the bar it takes.
  final SearchRoom room;

  // Measured on a Mac's (AppKit's and SwiftUI's toolbars, macOS 27.3, in windows from 900 down to 300 wide): what a title has beside a search,
  // however short or long it is.
  static const _title = 160.0;

  @override
  Widget build(BuildContext context) {
    final button = Sizes.of(context).key,
        field = math.min(_InPlaceState._leastField, search.width);
    return _AtEnd(
      between: between,
      least: button,
      children: [
        ?before?.call(titled ? _title : math.max(field - button, 0)),
        _Spot(room: room, title: titled ? _title : 0, child: search),
      ],
    );
  }
}

// The search last, in the room that what is before it leaves. That has all the room but a button's.
class _AtEnd extends MultiChildRenderObjectWidget {
  const _AtEnd({
    required this.between,
    required this.least,
    required super.children,
  });

  final double between, least;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderAtEnd(between, least, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderAtEnd renderObject) =>
      renderObject
        ..between = between
        ..least = least
        ..rtl = Directionality.of(context) == TextDirection.rtl;
}

class _AtEndData extends ContainerBoxParentData<RenderBox> {}

class _RenderAtEnd extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _AtEndData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _AtEndData> {
  _RenderAtEnd(this._between, this._least, TextDirection direction)
    : _rtl = direction == TextDirection.rtl;

  double _between;
  set between(double value) {
    if (value == _between) return;
    _between = value;
    markNeedsLayout();
  }

  double _least;
  set least(double value) {
    if (value == _least) return;
    _least = value;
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
    if (child.parentData is! _AtEndData) child.parentData = _AtEndData();
  }

  @override
  void performLayout() {
    final search = lastChild!, before = childCount > 1 ? firstChild! : null;
    var start = 0.0;
    BoxConstraints within(double keep) => constraints.loosen().copyWith(
      maxWidth: math.max(constraints.maxWidth - keep, 0),
    );
    if (before != null) {
      before.layout(within(_least + _between), parentUsesSize: true);
      start = before.size.width + _between;
    }
    search.layout(within(start), parentUsesSize: true);
    size = constraints.constrain(
      Size(
        start + search.size.width,
        math.max(before?.size.height ?? 0, search.size.height),
      ),
    );
    for (final (child, at) in [
      if (before != null) (before, 0.0),
      (search, start),
    ]) {
      (child.parentData! as _AtEndData).offset = Offset(
        _rtl ? size.width - at - child.size.width : at,
        (size.height - child.size.height) / 2,
      );
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}

/// How much of a bar's width a search in its place takes, with what lies on its glass, once it is laid out: now, at rest and while it is
/// used, and how far the bar's title is on its way from its place beside the one to its place beside the other. Not exported.
class SearchRoom {
  /// How wide it is.
  double now = 0;

  /// How wide it is at rest.
  double rest = 0;

  /// How wide it is while it is used.
  double used = 0;

  /// How far the title is on its way, 0 at rest; its spring may go a little past either end.
  double title = 0;

  /// There is no search.
  void clear() => now = rest = used = title = 0;
}

/// A search in the middle of an iPad's bar, as wide as the bar makes it, used or not. Not exported.
class SearchInMiddle extends StatelessWidget {
  /// Creates it.
  const SearchInMiddle({super.key, required this.search});

  /// The search; always a field here.
  final GlassToolbarSearch search;

  @override
  Widget build(BuildContext context) => _Spot(fills: true, child: search);
}

// What the bar around a search says of its place: the group that shares its glass, whether it is as wide as there is room, and at a Mac's bar's
// end what the title has of that.
class _Spot extends InheritedWidget {
  const _Spot({
    this.beside,
    this.room,
    this.fills = false,
    this.title,
    required super.child,
  });

  final GlassButtonGroup? beside;
  final SearchRoom? room;
  final bool fills;
  final double? title;

  static _Spot? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Spot>();

  @override
  bool updateShouldNotify(_Spot old) =>
      old.beside != beside ||
      old.room != room ||
      old.fills != fills ||
      old.title != title;
}

// The search where it stays in its place: in the bar at the top of an iPad, and anywhere on a Mac.
class _InPlace extends StatefulWidget {
  const _InPlace(
    this.search, {
    this.beside,
    this.room,
    this.fills = false,
    this.title,
  });

  final GlassToolbarSearch search;

  // The group that shares the glass of its button.
  final GlassButtonGroup? beside;

  // Where it says how much of the bar it takes.
  final SearchRoom? room;

  // Whether it is as wide as there is room.
  final bool fills;

  // At the end of a Mac's bar, what the title has of the room there is.
  final double? title;

  @override
  State<_InPlace> createState() => _InPlaceState();
}

class _InPlaceState extends State<_InPlace>
    with SingleTickerProviderStateMixin, _Searches {
  late final _stretch = _Stretch(this)..onTurn = () => setState(() {});
  late final _parted = _Parted(_stretch);
  // The group goes from the shared glass to glass of its own and back.
  final _beside = GlobalKey();

  @override
  GlassToolbarSearch get _search => widget.search;

  @override
  void _set(bool open) {
    super._set(open);
    _stretch.go(open: open, button: _stretch.button, moves: Moves.of(context));
  }

  @override
  bool get _endsAlone => true;

  @override
  bool get _alone => widget.beside == null || _open;

  @override
  bool get _isButton => !_open && _stretch.open <= .5;

  @override
  Map<int, BarSignId> get _signs => {
    ...super._signs,
    if (widget.beside case final group? when !_open) ...sharedSigns(group),
  };

  @override
  void _press(int sign) => sign < OnSharedGlass.signs
      ? _start()
      : widget.beside?.items
            .elementAtOrNull(sign - OnSharedGlass.signs)
            ?.onPressed
            ?.call();

  // Measured on Apple's: as it opens, what lay on the shared glass is gone at once, and the field's lens and words come up blurred. On the way
  // back these slide to the glass's end as they go, and the buttons come up blurred at its start.
  @override
  Widget _unfolded(_Way way, double high, Widget lens, Widget words) {
    Widget soft(Widget child, [TextEditingController? typed]) =>
        _Soft(_stretch, field: true, typed: typed, child: child);
    return ListenableBuilder(
      listenable: _stretch,
      builder: (context, child) => _Room(
        high: high,
        // Where even the open field has less room, a Mac's lens and clear mark fit in 60 points.
        least: widget.title != null && _open && !_stretch.opens
            ? 60
            : 120 + _stretch.slid,
        child: Padding(
          padding: EdgeInsetsDirectional.only(start: _stretch.slid),
          child: child,
        ),
      ),
      child: Row(
        children: [
          BarSign(index: 0, child: soft(lens)),
          Expanded(child: _words(soft(words, _typed))),
        ],
      ),
    );
  }

  @override
  Widget _folded(
    BuildContext context,
    double high,
    Widget lens,
    Widget Function(Widget child) button,
  ) {
    // The bar's other signs keep their size with larger text.
    final body = Sizes.of(context).body,
        grown = MediaQuery.textScalerOf(context).scale(body) / body,
        desk = macSizesAt(context);
    return _Room(
      high: high,
      child: _Soft(
        _stretch,
        field: false,
        child: _Halves(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.beside != null) ...[
                Flexible(child: OnSharedGlass(child: _group)),
                const SizedBox(width: _Stretch.apart),
              ],
              _Short(
                _stretch,
                child: SizedBox.square(
                  dimension: high,
                  child: button(
                    Align(
                      alignment: desk
                          ? Alignment.center
                          : AlignmentDirectional.centerStart,
                      child: Padding(
                        // The lens is where the field's is; in a Mac's smaller button in the middle.
                        padding: desk
                            // What the glyph has free before the words.
                            ? const EdgeInsetsDirectional.only(end: 3)
                            : EdgeInsetsDirectional.only(
                                start: 12.2 - 4.3 * (grown - 1),
                              ),
                        child: BarSign(
                          index: _Searches._onButton,
                          child: Faint(
                            off: !_search.enabled && !_alone,
                            child: _Larger(by: 1, grown: grown, child: lens),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // With the bar's size of text, not the field's.
  Widget get _group => KeyedSubtree(
    key: _beside,
    child: MediaQuery(data: MediaQuery.of(context), child: widget.beside!),
  );

  @override
  void dispose() {
    _parted.dispose();
    _stretch.dispose();
    super.dispose();
  }

  // How narrow a field in a Mac's bar gets before it is a button (160 and 174 wide it was a field, for 159 a button; see [SearchAtEnd]).
  static const _leastField = 160.0;

  @override
  Widget build(BuildContext context) {
    final title = widget.title;
    if (title == null) return _build(context, double.infinity, double.infinity);
    return LayoutBuilder(
      builder: (context, room) =>
          _build(context, room.maxWidth - title, room.maxWidth),
    );
  }

  // [room] is what it may take in the bar at the end of a Mac's, and [most] what it may take while it is used as well.
  Widget _build(BuildContext context, double room, double most) {
    final sizes = Sizes.of(context),
        desk = macSizesAt(context),
        high = !desk || inTopBar(context) ? sizes.key : sizes.field,
        folds = desk
            ? room < math.min(_leastField, _search.width)
            : _search._button && !widget.fills,
        field = _piece(context, _stretch, high: high, folds: folds);
    if (desk && widget.title == null) {
      return GlassGroup(
        spacing: 0,
        child: SizedBox(width: _search.width, height: high, child: field),
      );
    }
    final touched = TapRegion(
      key: const ValueKey('field'),
      // As the field's own, and its scopes'.
      groupId: EditableText,
      // A Mac's field keeps the keyboard; one that came out of a button goes back into it.
      onTapUpOutside: desk && !folds ? null : _touchedElsewhere,
      child: field,
    );
    if (widget.fills) {
      return GlassGroup(
        spacing: 0,
        child: SizedBox(height: high, child: touched),
      );
    }
    final wide = math.min(_search.width, folds ? most : room);
    // It keeps apart from the glass beside it.
    return GlassGroup(
      spacing: 0,
      child: _Together(
        way: _stretch,
        room: widget.room,
        high: high,
        widths: (
          button: folds,
          cell: folds ? high : wide,
          // A Mac's field is as wide used as not.
          used: wide + (desk ? 0 : _Stretch._more),
        ),
        children: [
          if (folds && _open && widget.beside != null)
            GlassLed(presence: _parted, child: _group),
          touched,
        ],
      ),
    );
  }
}

// [child] as strong and as sharp as what is on the glass of a search is on its [way]: the [field]'s lens and words, or the buttons.
class _Soft extends StatelessWidget {
  const _Soft(this.way, {required this.field, this.typed, required this.child});

  final _Stretch way;
  final bool field;

  // What was typed, where [child] is the words: as long as that is nothing, only the hint is there, which fades and blurs by itself.
  final TextEditingController? typed;
  final Widget child;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([way, typed]),
    builder: (context, child) {
      final (strength, blur) = typed?.text.isEmpty ?? false
          ? (1.0, 0.0)
          : field
          ? way.unfolded
          : way.folded;
      final sigma = Soft.points(blur);
      return Opacity(
        opacity: strength,
        child: ImageFiltered(
          enabled: strength > 0 && sigma > .1,
          imageFilter: Soft.filter(sigma),
          child: child,
        ),
      );
    },
    child: child,
  );
}

// Measured on Apple's: a press between the two ends of a row on one glass is the nearer one's.
class _Halves extends SingleChildRenderObjectWidget {
  const _Halves({required Row super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderHalves();
}

class _RenderHalves extends RenderProxyBox {
  // Further in than the rim a group of buttons keeps around them.
  static const _in = 5.0;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final row = child! as RenderFlex;
    Rect of(RenderBox end) =>
        (end.parentData! as BoxParentData).offset & end.size;
    final a = of(row.firstChild!),
        b = of(row.lastChild!),
        left = math.min(a.right, b.right),
        right = math.max(a.left, b.left);
    if (position.dx < left || position.dx >= right) {
      return super.hitTest(result, position: position);
    }
    final off = position.dx < (left + right) / 2
        ? position.dx - left + _in
        : position.dx - right - _in;
    return result.addWithPaintOffset(
      offset: Offset(off, 0),
      position: position,
      hitTest: (result, position) => super.hitTest(result, position: position),
    );
  }
}

// The button of a search as far from its place as it is on its [way] back.
class _Short extends StatelessWidget {
  const _Short(this.way, {required this.child});

  final _Stretch way;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final to = Directionality.of(context) == TextDirection.rtl ? 1.0 : -1.0;
    return ListenableBuilder(
      listenable: way,
      builder: (context, child) =>
          Transform.translate(offset: Offset(to * way.short, 0), child: child),
      child: child,
    );
  }
}

// Lays out a search in its place, as wide as it is on its [way]: at rest a button as wide as what is on its glass; open after the group that
// shared that glass, which is then the first of the children.
class _Together extends MultiChildRenderObjectWidget {
  const _Together({
    required this.way,
    required this.room,
    required this.high,
    required this.widths,
    required super.children,
  });

  final _Stretch way;
  final SearchRoom? room;
  final double high;
  final ({bool button, double cell, double used}) widths;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTogether(way, room, high, Directionality.of(context))
        ..widths = widths;

  @override
  void updateRenderObject(BuildContext context, _RenderTogether renderObject) =>
      renderObject
        ..room = room
        ..high = high
        ..widths = widths
        ..rtl = Directionality.of(context) == TextDirection.rtl;
}

class _TogetherData extends ContainerBoxParentData<RenderBox> {}

class _RenderTogether extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _TogetherData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _TogetherData> {
  _RenderTogether(this._way, this._room, this._high, TextDirection direction)
    : _rtl = direction == TextDirection.rtl;

  final _Stretch _way;

  set widths(({bool button, double cell, double used}) value) {
    if (value == (button: _way.button, cell: _way.cell, used: _way.used)) {
      return;
    }
    _way
      ..button = value.button
      ..cell = value.cell
      ..used = value.used;
    markNeedsLayout();
  }

  SearchRoom? _room;
  set room(SearchRoom? value) {
    if (value == _room) return;
    _room = value;
    markNeedsLayout();
  }

  double _high;
  set high(double value) {
    if (value == _high) return;
    _high = value;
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
    if (child.parentData is! _TogetherData) child.parentData = _TogetherData();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _way.addListener(markNeedsLayout);
  }

  @override
  void detach() {
    _way.removeListener(markNeedsLayout);
    super.detach();
  }

  // How wide all of it is, where in that the field starts, and how much of it is the group's.
  (double, double, double) _lay(BoxConstraints room, ChildLayouter lay) {
    final field = lastChild!, before = childCount > 1 ? firstChild! : null;
    var start = 0.0, shared = _way.shared;
    if (before != null) {
      final group = lay(
        before,
        BoxConstraints(
          maxWidth: math.max(room.maxWidth - _Stretch.apart - _way.wide, 0),
          maxHeight: _high,
        ),
      );
      start = shared = group.width + _Stretch.apart;
    } else if (_way.isButton) {
      final all = lay(
        field,
        BoxConstraints(
          maxWidth: room.maxWidth,
          minHeight: _high,
          maxHeight: _high,
        ),
      ).width;
      return (all, 0, all - _way.cell);
    }
    lay(
      field,
      BoxConstraints.tightFor(
        width: _way.wide + _way.swell,
        height: _high + _way.swell,
      ),
    );
    return (start + _way.wide, start, shared);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.constrain(
    Size(_lay(constraints, ChildLayoutHelper.dryLayoutChild).$1, _high),
  );

  @override
  void performLayout() {
    final (wide, start, shared) = _lay(
      constraints,
      ChildLayoutHelper.layoutChild,
    );
    _way.shared = shared;
    size = constraints.constrain(Size(wide, _high));
    _room
      ?..now = size.width
      ..rest = shared + _way.cell
      ..used = shared + _way.used
      ..title = _way.title;
    for (final (child, at) in [
      if (childCount > 1) (firstChild!, 0.0),
      (lastChild!, start),
    ]) {
      (child.parentData! as _TogetherData).offset = Offset(
        // Measured on Apple's: the field's far end leans out by as much as it swells.
        _rtl ? size.width - at - child.size.width : at,
        (_high - child.size.height) / 2,
      );
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}

/// The row of a [GlassToolbar] with a search in it. Not exported.
class SearchRow extends StatefulWidget {
  /// Creates it.
  const SearchRow({
    super.key,
    required this.children,
    required this.high,
    required this.over,
    required this.beside,
    required this.apart,
    this.semanticLabel,
  });

  /// See [GlassToolbar.children].
  final List<Widget> children;

  /// How high its glass is.
  final double high;

  /// How far a piece may reach over that glass, above it and below.
  final double over;

  /// How far it lies from the sides of the screen.
  final double beside;

  /// How far apart its pieces of glass are.
  final double apart;

  /// See [GlassToolbar.semanticLabel].
  final String? semanticLabel;

  @override
  State<SearchRow> createState() => _SearchRowState();
}

// Measured on Apple's: over the keyboard the field and its round button lie 8 points from the sides and 8 from the keyboard.
const _near = 8.0;

class _SearchRowState extends State<SearchRow>
    with SingleTickerProviderStateMixin, _Searches {
  late final _move = _Move(this)..onTurn = () => setState(() {});
  late final _others = _Led(_move, close: false),
      _cross = _Led(_move, close: true);
  bool _focused = false;

  @override
  GlassToolbarSearch get _search =>
      widget.children.whereType<GlassToolbarSearch>().single;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _aim();
    if (!_move.awaits || MediaQuery.viewInsetsOf(context).bottom == 0) return;
    // The keyboard has set off, and the field with it in this frame. The app hears of it after the frame, in which it can't change.
    _move.awaitNone();
    _open = true;
    _aim();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _open) _search.onOpenChanged?.call(true);
    });
    _tellScopes();
  }

  @override
  void didUpdateWidget(SearchRow old) {
    super.didUpdateWidget(old);
    _aim();
  }

  // Sends the pieces to where they belong now.
  void _aim() => _move.go(
    open: _open,
    keyboard: MediaQuery.viewInsetsOf(context).bottom,
    typing: _focused,
    button: _search._button,
    beside: widget.beside,
    // The room under it is the same with the keyboard over it.
    foot: glassToolbarFoot(
      context,
      math.max(
        MediaQuery.viewPaddingOf(context).bottom,
        MediaQuery.paddingOf(context).bottom,
      ),
    ),
    moves: Moves.of(context),
  );

  @override
  void _set(bool open) {
    super._set(open);
    _aim();
  }

  @override
  void _focusChanged(bool on) {
    _focused = on;
    // The search, the page with it ([GlassToolbarSearch.onOpenChanged]) and the keyboard set off as one, as Apple's do. A phone stands still for
    // some seventy milliseconds as its keyboard comes: what set off before that would stop on its way.
    final phone =
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.android;
    if (on &&
        phone &&
        !_open &&
        _move.closed &&
        Moves.of(context) != Moves.none &&
        MediaQuery.viewInsetsOf(context).bottom == 0) {
      return _move.await(() => super._focusChanged(true));
    }
    _move.awaitNone();
    super._focusChanged(on);
    _aim();
  }

  @override
  void dispose() {
    _others.dispose();
    _cross.dispose();
    _move.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final search = _search,
        at = widget.children.indexOf(search),
        desk = macSizesAt(context),
        high = widget.high,
        ends = _open || !_move.closed;
    _others.rtl = Directionality.of(context) == TextDirection.rtl;
    return PopScope(
      canPop: !_open || defaultTargetPlatform != TargetPlatform.android,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _end();
      },
      child: RawToolbar(
        semanticLabel: widget.semanticLabel,
        child: RepaintBoundary(
          child: GlassGroup.internal(
            // As a search field's: 12 points between it and its round button. The buttons come out of it without leaning it.
            spacing: 12,
            lean: false,
            child: CustomMultiChildLayout(
              delegate: _RowLayout(
                _move,
                high: high,
                over: widget.over,
                apart: widget.apart,
                sides: MediaQuery.paddingOf(context),
                rtl: Directionality.of(context) == TextDirection.rtl,
                kinds: [
                  for (final child in widget.children)
                    child is GlassBarSpacer
                        ? _Kind.space
                        : child == search
                        ? (search._button ? _Kind.button : _Kind.field)
                        : _Kind.piece,
                ],
              ),
              children: [
                for (final (i, child) in widget.children.indexed)
                  if (child is! GlassBarSpacer && i != at)
                    LayoutId(
                      key: child.key ?? ValueKey(i),
                      id: i,
                      child: GlassLed(
                        presence: _others,
                        child: _Gone(
                          gone: _open,
                          child: BarSlot(
                            end: BarEnd.foot,
                            shown: !_open,
                            // Beside a field they come and go over and under its glass; out of a button's they part from it.
                            child: search._button
                                ? child
                                : GlassGroup(spacing: 0, child: child),
                          ),
                        ),
                      ),
                    ),
                if (ends)
                  LayoutId(
                    key: const ValueKey('close'),
                    id: _Kind.close,
                    child: GlassLed(
                      presence: _cross,
                      child: _Gone(
                        gone: !_open,
                        child: _close(
                          context,
                          high,
                          sign: desk ? 24 * high / 44 : 24,
                        ),
                      ),
                    ),
                  ),
                LayoutId(
                  key: const ValueKey('field'),
                  id: _Kind.field,
                  child: _piece(
                    context,
                    _move,
                    high: high,
                    folds: search._button,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// What has left the bar: neither touched, reached by the keyboard nor heard. Its glass goes by its [GlassLed].
class _Gone extends StatelessWidget {
  const _Gone({required this.gone, required this.child});

  final bool gone;
  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: gone,
    child: ExcludeFocus(
      excluding: gone,
      child: ExcludeSemantics(excluding: gone, child: child),
    ),
  );
}

// The field's place and width, and all that comes and goes with it.
typedef _Spring = GlideSpring;

// How much higher the glass is than at rest while a button becomes a field: by how fast it widens, and it swings back a little under its
// height (fitted to four of Apple's).
class _Swell {
  double x = 0, _v = 0;

  bool get still => x == 0 && _v == 0;

  void put(double to) {
    x = to;
    _v = 0;
  }

  void step(double h, double push) {
    _v += (1815 * (push - x) - 30.8 * _v) * h;
    x += _v * h;
  }

  /// Ends it once hardly anything of it is left.
  void rest() {
    if (x.abs() < .02 && _v.abs() < .5) put(0);
  }
}

// Measured on Apple's: an iPad's bar at the top.
// How far a search there has widened: from 240 points, or from its button, to 280 (40 more than its own width). The field gives back what it
// took from one picture to the next, the button takes the field in on a spring. A button that shares its glass opens from its own end of it,
// and on the way back the field turns into all of it.
class _Stretch extends ChangeNotifier implements _Way {
  _Stretch(TickerProvider vsync) {
    _ticker = vsync.createTicker(_tick);
  }

  // How much wider than its own width it is while it is used.
  static const _more = 40.0;

  /// How far apart the group and the search are, on one glass or not.
  static const apart = 12.0;

  /// Whether it is a button until it is used.
  bool button = false;

  /// How wide it is by itself, how wide while it is used, and how much of the glass of its button is the group's.
  double cell = 0, used = 0, shared = 0;
  static final _opens = SpringDescription.withDampingRatio(
        mass: 1,
        stiffness: 260,
        ratio: .77,
      ),
      _closes = SpringDescription.withDampingRatio(
        mass: 1,
        stiffness: 235,
        ratio: .88,
      );

  late final Ticker _ticker;
  Duration _last = Duration.zero;
  final _run = Run(), _high = _Swell();
  // Measured on Apple's: the bar's title goes to the start, where the open field leaves it no room in the middle, and back, on the spring that
  // opens the field, both ways.
  final _title = Run();
  bool _open = false, _swells = false;

  /// How far the bar's title is on its way to its place beside the open field.
  double get title => _title.x;

  /// Called as it comes to rest, half way back, and as [glows] ends.
  VoidCallback? onTurn;

  @override
  bool get glows => _glows;
  bool _glows = false;

  @override
  double get open => _run.x.clamp(0.0, 1.0);
  @override
  double get lens => 1;
  @override
  double get words => 1;
  @override
  (double, double) get hint => unfolded;

  // Measured on Apple's: it comes as the field has come to rest, .68 s after it set off.
  @override
  bool get caret => !(button && opens);

  /// Whether it is its button and at rest.
  bool get isButton => button && !_open && _run.x == 0 && _high.still;

  /// Whether it is on its way open.
  bool get opens => _open && _ticker.isActive;

  /// Whether glass comes and goes in its place, without growing.
  bool get calm => !_swells;

  double get _rest => _open ? cell : cell + shared;

  /// How wide its glass is; as a button never narrower than what is on it, where its spring goes too far by half a point.
  double get wide =>
      _rest + (used - _rest) * (_open ? _run.x : math.max(_run.x, 0));

  static double _part(double x, double from, double to) =>
      ((x - from) / (to - from)).clamp(0.0, 1.0);

  // Measured on Apple's: what is on the field comes evenly in .17 s, from .065 s after it has set off, and is as good as gone before the glass
  // is half way back.
  static const _wait = .065, _comes = .17;
  double _since = 0, _seen = 0;

  // How strong and how blurred it was as the glass turned back, and how far open that was.
  (double, double, double) _left = (1, 0, 1);

  /// How strong and how blurred what is on it as a field is.
  (double, double) get unfolded {
    if (_open) return (_seen, calm ? 0 : 8 * (1 - _seen) * (1 - _seen));
    final (strength, blur, from) = _left;
    final back = from <= 0 ? 1.0 : (1 - open / from).clamp(0.0, 1.0);
    return (
      strength * (1 - _part(back, 0, .45)),
      calm ? 0 : blur + (10 - blur) * back,
    );
  }

  /// The same of what is on it as a button.
  (double, double) get folded => _open
      ? (0, 0)
      : (
          math.pow(_part(1 - open, .12, .95), 1.3).toDouble(),
          calm ? 0 : 8 * open,
        );

  /// How far the field's lens and words have slid towards the end of the glass, before the group that comes back. They are gone before that
  /// ends.
  double get slid => _open || calm ? 0 : shared * _part(1 - open, 0, .6) * 1.6;

  /// How far the button still is from its place, towards the group before it, out of which it comes.
  double get short =>
      _open || calm ? 0 : shared * (1 - _part(1 - open, .1, .9));

  /// How much higher its glass is than at rest.
  double get swell => _high.x;

  void go({required bool open, required bool button, required Moves moves}) {
    if (open == _open) return;
    final was = wide, had = _rest;
    final (strength, blur) = unfolded;
    if (open) {
      _seen = strength;
      _since = 0;
    } else {
      _left = (strength, blur, this.open);
    }
    _open = open;
    // Turned back on its way, it goes on from as wide as it is.
    if (_run.x != 0 && used != _rest) {
      _run
        ..x = (was - _rest) / (used - _rest)
        ..v *= (used - had) / (used - _rest);
    }
    _swells = button && moves == Moves.all;
    _glows = open && moves != Moves.none;
    if (moves == Moves.none || !open && !button) {
      _run.put(open ? 1 : 0);
      _title.put(open ? 1 : 0);
      _high.put(0);
      _seen = 1;
    } else {
      _run.go(open ? 1 : 0, open ? _opens : _closes, null);
      _title.go(open ? 1 : 0, _opens, null);
      if (!_ticker.isActive) {
        _last = Duration.zero;
        _ticker.start();
      }
    }
    notifyListeners();
  }

  void _tick(Duration now) {
    final dt = math.min((now - _last).inMicroseconds / 1e6, .1);
    _last = now;
    final was = open, moved = _run.step(dt), titled = _title.step(dt);
    for (var left = dt; left > 1e-9; left -= .001) {
      if (!_swells && _high.still) break;
      _high.step(
        math.min(left, .001),
        _swells ? (_open ? 1.7 : 1.22) * _run.v.abs() : 0,
      );
    }
    _since += dt;
    if (_since > _wait) {
      _seen = math.min(_seen + math.min(dt, _since - _wait) / _comes, 1);
    }
    if (!moved) _high.rest();
    final rests = !moved && !titled && _high.still;
    if (rests) _ticker.stop();
    final dark = _glows && (rests || open > _Move._dark);
    if (dark) _glows = false;
    final half = !_open && was > .5 && open <= .5;
    if (dark || rests || half) onTurn?.call();
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }
}

// The way from the bar to the keyboard and back.
class _Move extends ChangeNotifier implements _Way {
  _Move(TickerProvider vsync) {
    _ticker = vsync.createTicker(_tick);
  }

  late final Ticker _ticker;
  Duration _last = Duration.zero;

  // How far it is open, how near it is to the sides, how far the toolbar's other buttons ride with it, and in points how far the keyboard
  // lifts it and how far its round button lies over it.
  final _out = _Spring(),
      _side = _Spring(),
      _ride = _Spring(),
      _cross = _Spring();
  final _lift = KeyboardRide();
  final _high = _Swell();
  double _beside = 28, _foot = 28;
  bool _swells = false, _open = false, _button = false, _held = false;

  // How long it still waits for the keyboard to set off, in seconds, and what opens it then.
  double _wait = 0;
  VoidCallback? _opens;

  // Where the round button stays as the search ends.
  ({double under, double near})? _stays;

  /// Called when all of it has come to rest, and as [glows] ends.
  VoidCallback? onTurn;

  @override
  bool get glows => _glows;
  bool _glows = false;

  @override
  double get open => _out.x.clamp(0.0, 1.0);

  /// Whether nothing of the open field is left.
  bool get closed => !_open && _out.still;

  /// How far from the sides it lies when it is open.
  double get near => _beside + (math.min(_near, _beside) - _beside) * _side.x;

  /// How far over the foot of the screen its glass lies.
  double get under => _foot + (_near - _foot) * _side.x + _lift.x;

  /// How far over the foot of the screen the other buttons lie.
  double get ride => _foot + (under - _foot) * _ride.x;

  /// How much further out the other buttons lie than at rest.
  double get out => (_beside - near) * _ride.x;

  /// Where the round button lies: over the foot of the screen, and from its side.
  ({double under, double near}) get cross =>
      _stays ?? (under: under + _cross.x, near: near);

  /// Whether what comes and goes is drawn larger meanwhile.
  bool swelling = true;

  /// How much higher than 48 points its glass is while a button becomes a field.
  double get swell => _high.x;

  /// Whether it is on its way back, or there.
  bool get back => !_open;

  /// Whether it is a button at rest.
  bool get button => _button;

  // Measured on Apple's: it goes with the words as the search ends, and is back as the field has all but become the button.
  @override
  double get lens => _open || !_button ? 1 : ((.45 - open) / .35).clamp(0, 1);

  @override
  double get words => !_open && _button ? 0 : ((open - .25) / .4).clamp(0, 1);
  @override
  (double, double) get hint => (words, 0);
  @override
  bool get caret => true;

  // The search and the keyboard set off as one, as Apple's do; one that hasn't moved within this time isn't coming, or late. A picture that
  // took longer than two of a 60 a second screen counts as those: the phone stood still.
  static const _patience = .08, _picture = 1 / 30;

  /// Whether it is to open and waits for the keyboard.
  bool get awaits => _opens != null;

  /// Calls [open] once no keyboard is to be expected any more, unless [awaitNone] comes first.
  void await(VoidCallback open) {
    _opens = open;
    _wait = _patience;
    _start();
  }

  /// Forgets what waits.
  void awaitNone() {
    if (_opens == null) return;
    _opens = null;
    _wait = 0;
  }

  void _start() {
    if (_ticker.isActive) return;
    _last = Duration.zero;
    _ticker.start();
  }

  // Measured on Apple's: the finger's light stays on the field until this much of its way, and is gone from one frame to the next.
  static const _dark = .97;

  void go({
    required bool open,
    required double keyboard,
    required bool typing,
    required bool button,
    required double beside,
    required double foot,
    required Moves moves,
  }) {
    _beside = beside;
    _foot = foot;
    if (open && !_open) {
      _held = true;
      // Turned back on its way, the round button comes to the field from where it was left.
      _cross.put((_stays?.under ?? under) - under);
      _cross.goal = 0;
      _stays = null;
    } else if (!open && _open) {
      _stays = cross;
    }
    if (open != _open) {
      _ride.goal = open ? 0 : 1;
      // At either end the others are where they belong already: at the foot, or out of sight.
      if (_out.still) _ride.put(_ride.goal);
    }
    if (open != _open) {
      _wait = !open && _out.still && keyboard > 0 ? _patience : 0;
    }
    if (open != _open) _glows = open && moves != Moves.none;
    _open = open;
    _button = button;
    swelling = moves == Moves.all;
    _swells = button && swelling;
    _out.goal = open ? 1 : 0;
    _side.goal = open && typing && keyboard > 0 ? 1 : 0;
    // The keyboard is another field's unless it came for this one.
    if (!open && _out.still && keyboard == 0) _held = false;
    final to = _held ? keyboard : 0.0;
    if (to != _lift.goal) _wait = 0;
    if (moves == Moves.none) {
      _out.put(_out.goal);
      _side.put(_side.goal);
      _ride.put(_ride.goal);
      _cross.put(0);
    }
    _lift.follow(to, moves: moves != Moves.none);
    if (!_still) _start();
    notifyListeners();
  }

  bool get _still =>
      [_out, _side, _ride, _cross].every((s) => s.still) &&
      _lift.still &&
      _high.still;

  void _tick(Duration now) {
    final dt = math.min((now - _last).inMicroseconds / 1e6, .1);
    _last = now;
    if (_wait > 0) {
      _wait -= math.min(dt, _picture);
      if (_wait > 0) return;
      final open = _opens;
      _opens = null;
      open?.call();
      return;
    }
    if (_still) return _ticker.stop();
    // 9.6 points at most.
    for (var left = dt; left > 1e-9; left -= .001) {
      final h = math.min(left, .001);
      _out.step(h, 5e-4);
      if (!_swells && _high.still) continue;
      _high.step(h, _swells ? .803 * _out.v.abs() : 0);
    }
    _side.step(dt, 5e-4);
    _ride.step(dt, 5e-4);
    _lift.step(dt);
    _cross.step(dt, .05);
    if (_out.still) _high.rest();
    if (_still) {
      _ticker.stop();
      _glows = false;
      onTurn?.call();
    } else if (_glows && open > _dark) {
      _glows = false;
      onTurn?.call();
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }
}

// Measured on Apple's.
// How the toolbar's other buttons and the field's round button come and go, on the field's own spring: x1.2 to 1 as they come, what is on
// them from blurred to sharp. Out of a field that becomes a button the others come at full strength, through the field's own glass, what is
// on them from .55 of its size, about a point 16 up and to the start of its middle.
class _Led extends _Moved {
  _Led(this._move, {required this.close}) {
    _move.addListener(notifyListeners);
  }

  final _Move _move;

  // Whether it is the round button's.
  final bool close;

  /// Whether the toolbar runs from right to left.
  bool rtl = false;

  bool get _through => !close && _move.back && _move.button;
  double get _there => !close
      ? 1 - _move.open
      // Into a button the field goes without it.
      : _move.back && _move.button
      ? 0
      : _move.open;

  @override
  bool get shown => close != _move.back;
  @override
  bool get changing => _there > 0 && _there < 1 && !_through;
  @override
  bool get gone => _there <= 0 && !_through;
  @override
  double get fade => _there;
  @override
  double get far => _through ? 1 : _there;
  // What is on it is as strong as the glass, blurred by up to 11 points.
  @override
  double get farWords => far;
  @override
  double get farSharp => _through ? 1 : 1 - 11 / 6 * (1 - _there);
  @override
  double get reach => _through ? 1 : 0;
  @override
  double get over => _through || !_move.swelling ? 0 : .2 * (1 - _there);
  @override
  double get clear => _through ? 1 : _there;
  @override
  ({double scale, Offset about}) get sign => (
    scale: _through ? 1 - .45 * _move.open : 1,
    about: Offset(rtl ? 16 : -16, -16),
  );

  @override
  void dispose() {
    _move.removeListener(notifyListeners);
    super.dispose();
  }
}

// Measured on Apple's.
// How the group that has shared the glass of a search's button comes on glass of its own as that opens: from the first picture on there is a
// dot of it, 8 points across, which grows with the field, and what is on it comes up blurred.
class _Parted extends _Moved {
  _Parted(this._way) {
    _way.addListener(notifyListeners);
  }

  final _Stretch _way;

  // How large a circle of 44 is, by how far the field is open.
  static const _sizes = [(0, 8), (.1, 8), (.72, 37), (.9, 46), (1, 44)];
  double get _size {
    final x = _way.open;
    var (at, size) = _sizes.first;
    for (final (next, to) in _sizes.skip(1)) {
      if (x <= next) return (size + (to - size) * (x - at) / (next - at)) / 44;
      (at, size) = (next, to);
    }
    return 1;
  }

  double get _there =>
      _way.calm ? _way.open : _Stretch._part(_way.open, .4, .8);

  @override
  bool get shown => true;
  @override
  bool get changing => _way.opens;
  @override
  bool get gone => false;
  @override
  double get fade => 1;
  @override
  double get far => _way.calm ? _way.open : 1;
  @override
  double get farWords => _there;
  @override
  double get farSharp => _way.calm ? 1 : _Stretch._part(_way.open, .4, 1);
  @override
  double get reach => 0;
  @override
  double get over => _way.calm ? 0 : _size - 1;
  @override
  double get clear => _there;
  @override
  ({double scale, Offset about}) get sign =>
      (scale: _way.calm ? 1 : _size, about: Offset.zero);

  @override
  void dispose() {
    _way.removeListener(notifyListeners);
    super.dispose();
  }
}

// The presence of glass that a search moves: it comes with all its light, out of no neighbour.
abstract class _Moved extends ChangeNotifier implements GlassPresence {
  @override
  double get farLight => 1;
  @override
  double get soft => 0;
  @override
  double get way => 1;
  @override
  double get size => 1;
  @override
  double get wide => 0;
  @override
  double get high => 0;
  @override
  double get lean => 0;
  @override
  Object? get host => null;
  @override
  bool get placed => true;
  @override
  bool get handed => false;
  @override
  double get hand => 1;
  @override
  void place(Object? host, {bool hand = false, bool cross = false}) {}
  @override
  bool get steady => false;
  @override
  void go({required bool shown, bool still = false, bool steady = false}) {}
  @override
  Offset? side;
}

enum _Kind { piece, space, field, button, close }

// The pieces of the toolbar: at rest as in a row, open the field over the keyboard with its round button beside it.
class _RowLayout extends MultiChildLayoutDelegate {
  _RowLayout(
    this.move, {
    required this.high,
    required this.over,
    required this.apart,
    required this.sides,
    required this.rtl,
    required this.kinds,
  }) : super(relayout: move);

  final _Move move;
  final double high, over, apart;
  final EdgeInsets sides;
  final bool rtl;
  final List<_Kind> kinds;

  @override
  Size getSize(BoxConstraints constraints) => constraints.constrain(
    Size(constraints.maxWidth, over + high + move.under),
  );

  @override
  void performLayout(Size size) {
    final wide = size.width - sides.horizontal,
        beside = move._beside,
        near = move.near,
        top = size.height - move.under - high;
    void put(Object id, double left, double wide, double y) => positionChild(
      id,
      Offset(
        rtl ? size.width - sides.right - left - wide : sides.left + left,
        y,
      ),
    );

    // At rest: the row, with the room that is left for the field, else for the spacers.
    final sizes = [
      for (final (i, kind) in kinds.indexed)
        kind == _Kind.piece
            ? layoutChild(i, BoxConstraints(maxHeight: high + 2 * over))
            : Size(kind == _Kind.button ? high : 0, high),
    ];
    var taken = sizes.fold(0.0, (sum, s) => sum + s.width), spaces = 0;
    for (final (i, kind) in kinds.indexed) {
      if (kind == _Kind.space) {
        spaces++;
      } else if (i > 0 && kinds[i - 1] != _Kind.space) {
        taken += apart;
      }
    }
    final room = wide - 2 * beside - taken,
        button = kinds.contains(_Kind.button);
    var x = beside + (button && spaces == 0 ? math.max(room, 0) / 2 : 0.0);
    final lefts = <double>[];
    var field = (left: 0.0, wide: high), after = false;
    for (final (i, kind) in kinds.indexed) {
      if (i > 0 && kind != _Kind.space && kinds[i - 1] != _Kind.space) {
        x += apart;
      }
      lefts.add(x);
      switch (kind) {
        case _Kind.space:
          x += button ? math.max(room, 0) / spaces : 0;
        case _Kind.field:
          field = (left: x, wide: math.max(room, high));
          x += field.wide;
        case _Kind.button:
          field = (left: x, wide: high);
          x += high;
        default:
          x += sizes[i].width;
      }
    }

    // Open: the field and its round button from side to side, nearer to them by the keyboard.
    final t = move.open,
        left = field.left + (near - field.left) * t,
        right = field.left + field.wide,
        end = right + (wide - near - high - apart - right) * t,
        swollen = high + move.swell * high / 48;
    layoutChild(
      _Kind.field,
      BoxConstraints.tightFor(
        width: math.max(end - left, high),
        height: swollen,
      ),
    );
    put(
      _Kind.field,
      left,
      math.max(end - left, high),
      top + (high - swollen) / 2,
    );
    if (hasChild(_Kind.close)) {
      layoutChild(_Kind.close, BoxConstraints.tight(Size.square(high)));
      // It comes along with the field, and stays where it is as the search ends.
      final cross = move.cross;
      put(
        _Kind.close,
        wide - cross.near - high,
        high,
        size.height - cross.under - high,
      );
    }

    // The others stay at the foot as the search opens, and come back riding down with the field, at its ends.
    for (final (i, kind) in kinds.indexed) {
      if (kind == _Kind.field || kind == _Kind.button) after = true;
      if (kind != _Kind.piece) continue;
      put(
        i,
        lefts[i] + (after ? move.out : -move.out),
        sizes[i].width,
        size.height - move.ride - high + (high - sizes[i].height) / 2,
      );
    }
  }

  @override
  bool shouldRelayout(_RowLayout old) => true;
}

// What is on the glass, laid out for the bar's own height and at least as wide as its lens and a few words, and drawn as much larger as
// the glass is higher.
class _Room extends SingleChildRenderObjectWidget {
  const _Room({required this.high, this.least, required super.child});

  final double high;

  // How wide it is at the least, however narrow the glass is, which is then not as wide for its sake. Without it, glass that may be is as wide
  // as it is.
  final double? least;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderRoom(high, least, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderRoom)
        ..high = high
        ..least = least
        ..way = Directionality.of(context);
}

class _RenderRoom extends RenderProxyBox {
  _RenderRoom(this._high, this._least, this._way);

  double? _least;
  set least(double? value) {
    if (value == _least) return;
    _least = value;
    markNeedsLayout();
  }

  double _high;
  set high(double value) {
    if (value == _high) return;
    _high = value;
    markNeedsLayout();
  }

  TextDirection _way;
  set way(TextDirection value) {
    if (value == _way) return;
    _way = value;
    markNeedsPaint();
  }

  double _by = 1;

  BoxConstraints _inner(BoxConstraints room, double by) => BoxConstraints(
    minWidth: room.hasTightWidth || _least != null
        ? math.max(room.minWidth / by, _least ?? 0)
        : 0,
    maxWidth: math.max(
      (_least != null ? room.minWidth : room.maxWidth) / by,
      _least ?? 0,
    ),
    minHeight: _high,
    maxHeight: _high,
  );

  Size _outer(BoxConstraints room, Size inner, double by) => Size(
    room.hasTightWidth || _least != null ? room.minWidth : inner.width * by,
    room.maxHeight,
  );

  @override
  void performLayout() {
    _by = constraints.maxHeight / _high;
    child!.layout(_inner(constraints, _by), parentUsesSize: true);
    size = _outer(constraints, child!.size, _by);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final by = constraints.maxHeight / _high;
    return _outer(
      constraints,
      child!.getDryLayout(_inner(constraints, by)),
      by,
    );
  }

  Matrix4 get _matrix => Matrix4.diagonal3Values(_by, _by, 1)
    ..setTranslationRaw(
      _way == TextDirection.rtl ? size.width - child!.size.width * _by : 0,
      0,
      0,
    );

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) =>
      transform.multiply(_matrix);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      result.addWithPaintTransform(
        transform: _matrix,
        position: position,
        hitTest: (result, at) => super.hitTestChildren(result, position: at),
      );

  @override
  void paint(PaintingContext context, Offset offset) =>
      layer = context.pushTransform(
        needsCompositing,
        offset,
        _matrix,
        super.paint,
        oldLayer: layer as TransformLayer?,
      );
}
