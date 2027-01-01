import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawButton,
        RawTapTargetScope,
        RawTapTargets,
        RawToolbar,
        RawWidgetsLocalizations;

import 'bar.dart' show UnderBar;
import 'built_in_words.dart';
import 'button.dart';
import 'enter.dart' show isField;
import 'fields.dart'
    show FilledStep, GlassCheckbox, SearchPill, findCloseGlyph, firstLetterWay;
import 'find.dart';
import 'float.dart' show MenuChevron;
import 'glass.dart';
import 'group.dart';
import 'menu.dart';
import 'menu_item.dart';
import 'motion.dart';
import 'over_all.dart';
import 'ring.dart';
import 'run.dart';
import 'sizes.dart';
import 'tone.dart';
import 'tones.dart';

/// Finds words in the text of a page: a bar of glass with a field, how many there are and buttons to the next and the one before, while the
/// page is dimmed but for the words that were found. Apple's `findNavigator`.
///
/// It finds what is built in [child] when it looks: every [Text], [RichText], [SelectableText] and text field, but no password. A lazy list,
/// as [ListView.builder] is, builds only the rows on the screen and a little round them, so that "1 of 14" counts those alone, and more as it
/// scrolls. To find words anywhere in a long text, show it in one [SelectableText], or its paragraphs in a [Column], in a
/// [SingleChildScrollView].
///
/// Capitals and accents don't count: "cafe" finds "Café". The lens in the field opens a menu with Whole Words and Match Case and, where
/// [child] has a text field that can be edited, Find & Replace.
///
/// On a phone and an iPad it stands on the keyboard, or at the foot of the screen; leave out the page's own toolbar there meanwhile. On a
/// desktop it stands over the text: under the [GlassNavigationBar] of a [GlassBarRoom], or else on top of [child]. Put it round what is to
/// be searched, inside [GlassBarRoom.builder].
///
/// On a keyboard Command F (Control F but on Apple's systems) opens it while the focus is on its page, in a browser in place of the browser's
/// own find, which can't see Flutter's text; Command G and Shift Command G go on and back (on Windows and Linux F3 and Shift F3 too), and
/// Escape closes it. Needs a [GlassScope] and an [Overlay] above it.
///
/// ```dart
/// GlassBarRoom(
///   bar: GlassNavigationBar(title: const Text('Guide'), trailing: [find]),
///   builder: (context, top) => GlassFindBar(
///     open: finding,
///     onOpenChanged: (open) => setState(() => finding = open),
///     child: SingleChildScrollView(padding: EdgeInsets.only(top: top), child: SelectableText(guide)),
///   ),
/// )
/// ```
class GlassFindBar extends StatefulWidget {
  /// Creates it.
  const GlassFindBar({
    super.key,
    required this.open,
    required this.onOpenChanged,
    required this.child,
  });

  /// Whether the bar is there.
  final bool open;

  /// Called with false as its Close button or Escape is pressed, and with true for Command F.
  final ValueChanged<bool> onOpenChanged;

  /// What is searched.
  final Widget child;

  @override
  State<GlassFindBar> createState() => _GlassFindBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(FlagProperty('open', value: open, ifTrue: 'open'));
  }
}

// What was found, and which of it is the current one.
class _Found extends ChangeNotifier {
  List<FindMatch> all = const [];
  int? at;

  // The last ones there were: they fade with the dim.
  List<FindMatch> seen = const [];
  int? seenAt;

  // How often another one has become the current one.
  int turns = 0;

  FindMatch? get current => switch (at) {
    final at? => all[at],
    null => null,
  };

  void set(List<FindMatch> all, int? at) {
    final next = at == null ? null : all[at];
    if (listEquals(all, this.all) && at == this.at) return;
    if (next != null && next != current) turns++;
    this.all = all;
    this.at = at;
    if (all.isNotEmpty) {
      seen = all;
      seenAt = at;
    }
    notifyListeners();
  }
}

class _GlassFindBarState extends State<GlassFindBar>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final _portal = OverlayPortalController(debugLabel: 'GlassFindBar');
  final _page = GlobalKey(), _bar = GlobalKey(), _pill = GlobalKey();
  final _words = TextEditingController(), _by = TextEditingController();
  final _field = FocusNode(debugLabel: 'GlassFindBar'),
      _byField = FocusNode(debugLabel: 'GlassFindBar replace');
  final _found = _Found(), _moved = _Moved();
  late final _way = AnimationController(
    vsync: this,
    duration: _Keyboard.time,
    animationBehavior: AnimationBehavior.preserve,
  )..addListener(_makeRoom);

  bool _wholeWords = false,
      _matchCase = false,
      _replaces = false,
      _edits = false;

  // What has been looked for, a little after what is typed.
  String _sought = '';
  Timer? _soon;

  // Where the search goes on from: the current match, or the end of the one it was closed at.
  (RenderBox, int)? _from;

  // Whether the current match is kept in sight, until the page is scrolled by hand.
  bool _shows = false;
  Timer? _settles;
  Rect? _tried;
  FocusNode? _back;
  UnderBar? _under;
  bool _desk = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    FocusManager.instance.addLateKeyEventHandler(_key);
    if (widget.open) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.open) _begin();
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _under = UnderBar.of(context);
    _desk = macSizesAt(context);
  }

  @override
  void didUpdateWidget(GlassFindBar old) {
    super.didUpdateWidget(old);
    if (widget.open == old.open) return;
    // What opens it is still being built.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.open ? _begin() : _end();
    });
  }

  @override
  void didChangeMetrics() {
    // The keyboard comes or goes, also where the page doesn't hear of it.
    if (!_portal.isShowing) return;
    setState(() {});
    _tried = null;
    _keep(Duration.zero);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    FocusManager.instance.removeLateKeyEventHandler(_key);
    _soon?.cancel();
    _later?.cancel();
    _settles?.cancel();
    _way.dispose();
    if (_under case final under?) {
      SchedulerBinding.instance.addPostFrameCallback((_) => under.ask(0));
    }
    _words.dispose();
    _by.dispose();
    _field.dispose();
    _byField.dispose();
    _found.dispose();
    _moved.dispose();
    _covered.dispose();
    super.dispose();
  }

  bool get _still => Moves.of(context) == Moves.none;

  // It opens and closes.

  bool _watching = false;

  void _begin() {
    final now = FocusManager.instance.primaryFocus;
    if (now != _field && now != _byField) _back = now;
    setState(_portal.show);
    if (_still) {
      _way.value = 1;
    } else {
      _way.forward();
    }
    _look();
    // The words are still there, and are looked for at once.
    if (_words.text.isNotEmpty) _seek();
    _typeAnew();
    if (!_watching) {
      _watching = true;
      _watch();
    }
  }

  void _typeAnew() {
    _field.requestFocus();
    if (_desk) {
      _words.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _words.text.length,
      );
    }
  }

  void _end() {
    _soon?.cancel();
    final current = _found.current, back = _back;
    _back = null;
    _field.unfocus();
    _byField.unfocus();
    if (current != null) {
      _from = (current.text.box, current.range.end);
      current.text.select(current.range);
    }
    _sought = '';
    _found.set(const [], null);
    _shows = false;
    // A field on the page would have its own keyboard come up as this one goes.
    if (back != null && back.context != null && (_desk || !isField(back))) {
      back.requestFocus();
    }
    void gone() {
      if (mounted && !widget.open && _portal.isShowing) {
        setState(_portal.hide);
        _covered.value = 0;
      }
    }

    if (_still) {
      _way.value = 0;
      gone();
    } else {
      _way.reverse().whenComplete(gone);
    }
  }

  void _close() => widget.onOpenChanged(false);

  // It looks.

  void _typed(String text) {
    _soon?.cancel();
    if (text.isEmpty) return _seek();
    // Measured on Apple's.
    _soon = Timer(const Duration(milliseconds: 300), _seek);
  }

  void _seek() {
    _soon?.cancel();
    _sought = _words.text;
    _look(goes: true);
    if (_found.current != null) _follow();
  }

  void _follow() {
    _shows = true;
    _tried = null;
    _show();
  }

  // Looks for the words in what is there now. Where the search [goes] on, the first match from where it was is the current one; otherwise the
  // same one stays it, if it is still there.
  void _look({bool goes = false}) {
    final page = _page.currentContext?.findRenderObject();
    if (page == null || !page.attached) return;
    final texts = textsOf(page),
        all = matchesOf(
          texts,
          FindQuery(_sought, matchCase: _matchCase, wholeWords: _wholeWords),
        );
    final edits = texts.any((text) => text.edits);
    if (edits != _edits) {
      setState(() => _edits = edits);
      _makeRoom();
    }
    int? at;
    if (all.isNotEmpty) {
      final from = _from,
          order = {for (final (i, text) in texts.indexed) text.box: i};
      if (goes) {
        at = 0;
        if (order[from?.$1] case final text?) {
          at = math.max(
            0,
            all.indexWhere((match) {
              final its = order[match.text.box]!;
              return its > text || its == text && match.range.start >= from!.$2;
            }),
          );
        }
      } else if (from != null) {
        at = all.indexWhere(
          (match) => match.text.box == from.$1 && match.range.start == from.$2,
        );
        if (at < 0) at = null;
      }
    }
    _take(all, at);
  }

  void _take(List<FindMatch> all, int? at) {
    if (at != null) _from = (all[at].text.box, all[at].range.start);
    _found.set(all, at);
  }

  void _go(int by) {
    if (_soon?.isActive ?? false) return _seek();
    final all = _found.all;
    if (all.isEmpty) return;
    _take(all, switch (_found.at) {
      final at? => (at + by) % all.length,
      null => _firstInSight(all),
    });
    _follow();
  }

  int _firstInSight(List<FindMatch> all) {
    final (top, _) = _sight;
    return math.max(0, all.indexWhere((match) => _placeOf(match).top >= top));
  }

  // While it is open: rows come and go, and what is found can move without a scroll view. It looks a little after a frame, so that the count
  // is right once nothing moves any more.
  Timer? _later;
  void _watch([Duration _ = Duration.zero]) {
    if (!mounted || !_portal.isShowing) {
      _watching = false;
      return;
    }
    _moved.check();
    _cover();
    if (widget.open) {
      _later ??= Timer(const Duration(milliseconds: 100), () {
        _later = null;
        if (mounted && widget.open) _look();
      });
    }
    SchedulerBinding.instance.addPostFrameCallback(_watch);
  }

  bool _heard(Notification note) {
    final metrics = switch (note) {
      ScrollNotification(depth: 0, :final metrics) => metrics,
      ScrollMetricsNotification(depth: 0, :final metrics) => metrics,
      _ => null,
    };
    if (metrics != null && metrics.axis == Axis.vertical) {
      final ends = metrics.extentAfter - (_covered.value - _keys) < .5;
      if (ends != _ends) {
        _ends = ends;
        SchedulerBinding.instance.ensureVisualUpdate();
      }
    }
    if (note is ScrollNotification) {
      _moved.move();
      if (note is ScrollStartNotification && note.dragDetails != null ||
          note is UserScrollNotification) {
        _shows = false;
      }
    }
    return false;
  }

  // How much shorter the page is at its foot: by what the keyboard covers of it, and scrolled to its end by the bar as well, so that its last
  // lines come out from under both.
  final _covered = ValueNotifier<double>(0);
  double _keys = 0;
  bool _ends = false;
  void _cover() {
    final own = context.findRenderObject(),
        bar = _bar.currentContext?.findRenderObject();
    if (own is! RenderBox || !own.hasSize) return;
    final foot = own.localToGlobal(Offset(0, own.size.height)).dy,
        screen = MediaQueryData.fromView(View.of(context)).size.height;
    _keys = math.max(0, foot - screen + _keyboard);
    if (_keyboard == 0) _keys = 0;
    _covered.value = _ends && !_desk && bar is RenderBox && bar.hasSize
        ? math.max(_keys, foot - bar.localToGlobal(Offset.zero).dy + 8)
        : _keys;
  }

  // It replaces.

  bool get _canReplace => _found.current?.text.edits ?? false;
  // Whichever the current one is.
  bool get _canReplaceAll => _found.all.any((match) => match.text.edits);

  void _replace() {
    final current = _found.current;
    if (current == null || !current.text.edits) return;
    current.text.replace(current.range, _by.text);
    _from = (current.text.box, current.range.start + _by.text.length);
    _afterwards();
  }

  void _replaceAll() {
    final ranges = <FindText, List<TextRange>>{};
    for (final match in _found.all) {
      if (match.text.edits) (ranges[match.text] ??= []).add(match.range);
    }
    for (final MapEntry(key: text, value: its) in ranges.entries) {
      text.replaceAll(its, _by.text);
    }
    _afterwards();
  }

  // The field has its new words with the next frame.
  void _afterwards() => SchedulerBinding.instance
    ..addPostFrameCallback((_) {
      if (mounted && widget.open) _seek();
    })
    ..ensureVisualUpdate();

  // It shows the current one.

  Rect _placeOf(FindMatch match) {
    final boxes = match.boxes;
    if (boxes.isEmpty || !match.text.box.attached) return Rect.zero;
    return MatrixUtils.transformRect(
      match.text.box.getTransformTo(null),
      boxes.reduce((a, b) => a.expandToInclude(b)),
    );
  }

  // From where to where the page can be seen on the screen.
  (double, double) get _sight {
    final top = _under?.edge ?? MediaQuery.paddingOf(context).top,
        media = MediaQueryData.fromView(View.of(context)),
        own = _bar.currentContext?.findRenderObject();
    if (own is! RenderBox || !own.hasSize) return (top, media.size.height);
    return _desk
        ? (top + own.size.height + _deskApart, media.size.height)
        : (top, own.localToGlobal(Offset.zero).dy);
  }

  // Shows it once more when all has come to rest, where it isn't in sight yet: the page may have become shorter meanwhile.
  void _keep(Duration time) {
    _settles?.cancel();
    if (!_shows) return;
    _settles = Timer(time + const Duration(milliseconds: 50), () {
      final match = _found.current;
      if (!mounted || !widget.open || !_shows || match == null) return;
      final at = _placeOf(match);
      final (top, foot) = _sight;
      if (at == _tried || at.top >= top && at.bottom <= foot) return;
      _tried = at;
      _show();
    });
  }

  void _show() {
    final match = _found.current;
    if (match == null) return;
    var at = _placeOf(match);
    if (at.isEmpty) return;
    final (top, foot) = _sight;
    final time = _still ? Duration.zero : const Duration(milliseconds: 300);
    _keep(time);
    const curve = Curves.easeInOut;
    // Measured on Apple's, as the time and the easing are: one below comes up to about 130 points over the bar, one above only just under the
    // bar at the top.
    final up = at.bottom > foot, down = at.top < top;
    if (!up && !down) {
      // It may still be out of sight in a view of its own.
      match.text.box.showOnScreen(
        rect: _local(match, at.inflate(2)),
        duration: time,
        curve: curve,
      );
      return;
    }
    final to = up
        ? math.max(foot - 130, top + 8) - at.bottom
        : top + 8 - at.top;
    // First by its own scrolling, as far as that goes.
    final (back, on) = match.text.room;
    final own = (-to).clamp(back, on);
    if (own != 0) {
      match.text.scroll(own, duration: time, curve: curve);
      at = at.shift(Offset(0, -own));
    }
    final left = to + own;
    if (left.abs() < .5) return;
    // The view round it stops where the match with this much room round it is in sight.
    final view = RenderAbstractViewport.maybeOf(match.text.box),
        seen = view is RenderBox && (view! as RenderBox).hasSize
            ? MatrixUtils.transformRect(
                view.getTransformTo(null),
                Offset.zero & (view as RenderBox).size,
              )
            : Rect.fromLTRB(0, 0, 0, foot);
    match.text.box.showOnScreen(
      rect: _local(
        match,
        up
            ? Rect.fromLTRB(
                at.left,
                at.top,
                at.right,
                at.bottom + math.max(0, seen.bottom - (at.bottom + left)),
              )
            : Rect.fromLTRB(
                at.left,
                at.top - math.max(0, at.top + left - seen.top),
                at.right,
                at.bottom,
              ),
      ),
      duration: time,
      curve: curve,
    );
  }

  Rect _local(FindMatch match, Rect screen) => MatrixUtils.inverseTransformRect(
    match.text.box.getTransformTo(null),
    screen,
  );

  // Its keys.

  // Whether the focus is on its page: in what it searches, in itself, or on nothing on that page.
  bool get _here {
    final focus = FocusManager.instance.primaryFocus, at = focus?.context;
    if (at == null || !mounted) return false;
    if (_field.hasFocus || _byField.hasFocus) return true;
    final near = at.findAncestorStateOfType<_GlassFindBarState>(),
        page = FocusScope.of(context, createDependency: false);
    return near == this ||
        near == null && (focus == page || focus!.enclosingScope == page);
  }

  KeyEventResult _key(KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final keys = HardwareKeyboard.instance,
        apple = switch (defaultTargetPlatform) {
          TargetPlatform.macOS || TargetPlatform.iOS => true,
          _ => false,
        },
        held =
            (apple ? keys.isMetaPressed : keys.isControlPressed) &&
            !(apple ? keys.isControlPressed : keys.isMetaPressed) &&
            !keys.isAltPressed;
    final VoidCallback act;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.keyF when held && !keys.isShiftPressed:
        act = widget.open ? _typeAnew : () => widget.onOpenChanged(true);
      case LogicalKeyboardKey.keyG when held && widget.open:
      case LogicalKeyboardKey.f3
          when !apple &&
              widget.open &&
              !keys.isControlPressed &&
              !keys.isAltPressed &&
              !keys.isMetaPressed:
        act = () => _go(keys.isShiftPressed ? -1 : 1);
      case LogicalKeyboardKey.escape when widget.open:
        act = _close;
      default:
        return KeyEventResult.ignored;
    }
    if (!_here) return KeyEventResult.ignored;
    act();
    return KeyEventResult.handled;
  }

  // The key of the keyboard on the screen puts that away and looks at once; a real one goes on to the next.
  void _submitted(String _) {
    if (_keyboard > 0) {
      _field.unfocus();
      _seek();
    } else if (_soon?.isActive ?? false) {
      _seek();
    } else {
      _go(HardwareKeyboard.instance.isShiftPressed ? -1 : 1);
    }
  }

  // Its room.

  double get _keyboard {
    final view = View.of(context);
    return math.max(
      MediaQuery.viewInsetsOf(context).bottom,
      view.viewInsets.bottom / view.devicePixelRatio,
    );
  }

  // A desktop's bar, 8 points under the one at the top: ours, see doc/provenance.md.
  static const _deskApart = 4.0;
  double get _deskRoom => 3 * _deskApart + (_replaces && _edits ? 74 : 40);

  // On a desktop the text starts further down, by as much of the bar as is there.
  void _makeRoom() => _under?.ask(
    _desk ? _Keyboard.curve.transform(_way.value) * _deskRoom : 0,
  );

  void _choose({bool? wholeWords, bool? matchCase, bool? replaces}) {
    setState(() {
      _wholeWords = wholeWords ?? _wholeWords;
      _matchCase = matchCase ?? _matchCase;
      _replaces = replaces ?? _replaces;
    });
    if (replaces == null) return _seek();
    _makeRoom();
  }

  @override
  Widget build(BuildContext context) {
    final marked = NotificationListener<Notification>(
      onNotification: _heard,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          ValueListenableBuilder(
            valueListenable: _covered,
            child: KeyedSubtree(key: _page, child: widget.child),
            builder: (context, covered, child) {
              final media = MediaQuery.of(context), keys = media.viewInsets;
              return Padding(
                padding: EdgeInsets.only(bottom: covered),
                child: MediaQuery(
                  data: media.copyWith(
                    viewInsets: keys.copyWith(
                      bottom: math.max(0, keys.bottom - covered),
                    ),
                  ),
                  child: child!,
                ),
              );
            },
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: _Marked(found: _found, moved: _moved, page: _page),
              ),
            ),
          ),
        ],
      ),
    );
    return PopScope(
      canPop: !widget.open || defaultTargetPlatform != TargetPlatform.android,
      onPopInvokedWithResult: (popped, _) {
        if (!popped && widget.open) _close();
      },
      child: OverlayPortal(
        controller: _portal,
        overlayLocation: placeOver(context),
        overlayChildBuilder: _desk
            ? (_) => const SizedBox.shrink()
            : (_) => OverScreen(builder: _overKeyboard),
        child: _desk ? _overText(marked) : marked,
      ),
    );
  }

  // A desktop's: under the bar at the top, or with the text under it.
  Widget _overText(Widget page) => ListenableBuilder(
    listenable: _way,
    builder: (context, _) {
      final there = _Keyboard.curve.transform(_way.value);
      return Stack(
        fit: StackFit.passthrough,
        children: [
          Padding(
            key: const ValueKey('page'),
            padding: EdgeInsets.only(
              top: _under == null ? there * _deskRoom : 0,
            ),
            child: page,
          ),
          if (_portal.isShowing)
            Positioned(
              top: _under?.covers ?? _deskApart,
              left: 10,
              right: 10,
              child: Opacity(
                opacity: there,
                child: _live(
                  _Bar(key: _bar, state: this, place: _Place.desktop),
                ),
              ),
            ),
        ],
      );
    },
  );

  Widget _overKeyboard(BuildContext context) {
    final safe = MediaQuery.paddingOf(context),
        keyboard = _keyboard,
        place = MediaQuery.sizeOf(context).shortestSide >= 600
            ? _Place.tablet
            : _Place.phone,
        below = MediaQuery.viewPaddingOf(context).bottom,
        // Measured on Apple's: 13 points over the foot of the screen, with the line of 34 that swipes home. Buttons at the foot, as Android has
        // them, are higher.
        foot = below > 34
            ? below - 6
            : 13.0,
        over = foot + (place.over - foot) * math.min(keyboard / 100, 1);
    return ListenableBuilder(
      listenable: _way,
      // It comes from under the foot of the screen, as far as the keyboard does.
      builder: (context, child) => Positioned(
        left: place.beside + safe.left,
        right: place.beside + safe.right,
        bottom:
            keyboard +
            over -
            (1 - _Keyboard.curve.transform(_way.value)) * (over + 100),
        child: child!,
      ),
      child: Align(
        alignment: Alignment.bottomCenter,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _Place.widest),
          child: _live(_Bar(key: _bar, state: this, place: place)),
        ),
      ),
    );
  }

  // As it goes it answers nothing more.
  Widget _live(Widget bar) => ExcludeSemantics(
    excluding: !widget.open,
    child: ExcludeFocus(
      excluding: !widget.open,
      child: IgnorePointer(ignoring: !widget.open, child: bar),
    ),
  );
}

// Tells the marks that what they mark has moved.
class _Moved extends ChangeNotifier {
  // Whether the places are still those that were painted.
  bool Function()? stays;

  void move() => notifyListeners();
  void check() {
    if (!(stays?.call() ?? true)) notifyListeners();
  }
}

// The keyboard's own way up and down, which the bar keeps to: critically damped at 24 a second, over in .383 s.
class _Keyboard extends Curve {
  const _Keyboard();
  static const curve = _Keyboard(), time = Duration(milliseconds: 383);

  static double _at(double t) =>
      1 - (1 + 24 * .383 * t) * math.exp(-24 * .383 * t);

  @override
  double transformInternal(double t) => _at(t) / _at(1);
}

// Measured on Apple's, on an iPhone and on an iPad.
enum _Place {
  phone(high: 48, apart: 9, beside: 17, half: 40, over: 11.7),
  tablet(high: 43, apart: 8, beside: 17, half: 43, over: 12),
  // Ours: on a pane 40 high, everything on it 28.
  desktop(high: 28, apart: 6, beside: 10, half: 28, over: 0);

  const _Place({
    required this.high,
    required this.apart,
    required this.beside,
    required this.half,
    required this.over,
  });

  // How high its glass is, how far apart, how far from the sides, how wide each arrow is, and how far over the keyboard it stands.
  final double high, apart, beside, half, over;

  // How wide the bar is at most, on an iPad.
  static const widest = 567.0;
}

// The bar's pieces of glass.
class _Bar extends StatelessWidget {
  const _Bar({super.key, required this.state, required this.place});

  final _GlassFindBarState state;
  final _Place place;

  @override
  Widget build(BuildContext context) {
    final words = BuiltInWords.of(context),
        l = RawWidgetsLocalizations.of(context);
    return FocusTraversalGroup(
      child: RawToolbar(
        semanticLabel: words.find,
        child: GlassGroup(
          spacing: 0,
          child: ListenableBuilder(
            listenable: Listenable.merge([
              state._found,
              state._words,
              state._field,
            ]),
            builder: (context, _) => switch (place) {
              _Place.desktop => _desk(context, words, l),
              _ => _touch(context, words, l),
            },
          ),
        ),
      ),
    );
  }

  Widget _touch(
    BuildContext context,
    BuiltInWords words,
    RawWidgetsLocalizations l,
  ) {
    final replaces = state._replaces && state._edits,
        apart = place.apart,
        // It keeps its size, and its cross grows with the text.
        close = MediaQuery.withNoTextScaling(
          child: GlassButton.round(
            diameter: place.high,
            onPressed: state._close,
            semanticLabel: l.closeButtonLabel,
            icon: Builder(
              builder: (inside) => findCloseGlyph(
                IconTheme.of(inside).color ?? const Color(0xFF000000),
                20 * _scaleOf(context),
              ),
            ),
          ),
        );
    // Measured on Apple's: with larger text the arrows leave the field some of their room.
    final half = place == _Place.phone && _scaleOf(context) > 1.15
        ? 28.0
        : place.half;
    Widget row(List<Widget> children) => Row(
      spacing: apart,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: children,
    );
    if (!replaces) {
      return row([
        close,
        Expanded(child: _find(context, words, high: place.high)),
        _Arrows(state: state, high: place.high, half: half),
      ]);
    }
    if (place == _Place.tablet) {
      return row([
        close,
        Expanded(child: _find(context, words, high: place.high, counts: false)),
        Expanded(child: _replacement(context, words, high: place.high)),
        SizedBox(
          width: 2 * place.half,
          child: _replace(
            context,
            words.replace,
            state._canReplace ? state._replace : null,
            high: place.high,
          ),
        ),
        _Arrows(state: state, high: place.high, half: place.half),
      ]);
    }
    // Measured on Apple's: everything on the pane 32 high, 9 from its edge and 9 apart.
    const high = 32.0;
    return row([
      close,
      Expanded(
        child: Glass(
          shape: const GlassShape.rounded(high / 2 + 14),
          child: Padding(
            padding: EdgeInsets.all(apart),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: apart,
              children: [
                row([
                  Expanded(
                    child: _find(context, words, high: high, filled: true),
                  ),
                  _Arrows(
                    state: state,
                    high: high,
                    half: place.half,
                    filled: true,
                  ),
                ]),
                row([
                  Expanded(
                    child: _replacement(
                      context,
                      words,
                      high: high,
                      filled: true,
                    ),
                  ),
                  SizedBox(
                    width: 2 * place.half,
                    child: _replace(
                      context,
                      words.replace,
                      state._canReplace ? state._replace : null,
                      high: high,
                    ),
                  ),
                ]),
              ],
            ),
          ),
        ),
      ),
    ]);
  }

  Widget _desk(
    BuildContext context,
    BuiltInWords words,
    RawWidgetsLocalizations l,
  ) {
    final replaces = state._replaces && state._edits, high = place.high;
    return Glass(
      shape: const GlassShape.rounded(20),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: place.apart,
          children: [
            Row(
              spacing: place.apart,
              children: [
                Expanded(
                  child: _find(context, words, high: high, filled: true),
                ),
                _Arrows(
                  state: state,
                  high: high,
                  half: place.half,
                  filled: true,
                ),
                if (state._edits)
                  GlassCheckbox(
                    value: state._replaces,
                    onChanged: (on) => state._choose(replaces: on),
                    label: Text(words.replace),
                  ),
                _replace(context, l.doneButtonLabel, state._close, high: high),
              ],
            ),
            if (replaces)
              Row(
                spacing: place.apart,
                children: [
                  Expanded(
                    child: _replacement(
                      context,
                      words,
                      high: high,
                      filled: true,
                    ),
                  ),
                  _replace(
                    context,
                    words.replace,
                    state._canReplace ? state._replace : null,
                    high: high,
                  ),
                  _replace(
                    context,
                    words.replaceAll,
                    state._canReplaceAll ? state._replaceAll : null,
                    high: high,
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _find(
    BuildContext context,
    BuiltInWords words, {
    required double high,
    bool filled = false,
    bool counts = true,
  }) {
    final desk = place == _Place.desktop,
        scale = _scaleOf(context),
        typing = state._field.hasFocus,
        // Apple's count goes where there is no room for it.
        count = counts && scale < 1.5
            ? _count(context, words, filled)
            : null;
    return _capped(
      context,
      SearchPill(
        key: state._pill,
        controller: state._words,
        focusNode: state._field,
        high: high,
        filled: filled,
        hintText: words.find,
        onChanged: state._typed,
        onSubmitted: state._submitted,
        onEditingComplete: () {},
        onEscape: state._close,
        // A touch on the page changes nothing.
        onTapOutside: (_) {},
        clears: typing || desk,
        finds: true,
        room: EdgeInsetsDirectional.only(end: typing || desk ? 10.4 : 16),
        note: count,
        arrange: (context, lens, text) => Row(
          children: [
            _options(words, lens, scale, high),
            Expanded(child: text),
          ],
        ),
      ),
    );
  }

  Widget? _count(BuildContext context, BuiltInWords words, bool short) {
    final found = state._found, l = RawWidgetsLocalizations.of(context);
    if (state._sought.isEmpty || state._words.text.isEmpty) return null;
    final all = l.formatDecimal(found.all.length),
        at = found.at == null ? null : l.formatDecimal(found.at! + 1),
        whole = at == null ? all : words.resultOf(at, all);
    return Semantics(
      liveRegion: true,
      label: whole,
      excludeSemantics: true,
      child: DefaultGlassTextTone(
        tone: GlassTextTone.secondary,
        // Smaller rather than cut off, which would tell another number.
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: place != _Place.phone
                ? 160
                : short
                ? 76
                : 96 * _scaleOf(context),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              at != null && short && place == _Place.phone ? '$at/$all' : whole,
              maxLines: 1,
              softWrap: false,
              // Its digits don't turn it round where the page goes the other way.
              textDirection: firstLetterWay(whole),
              // The field's own line height, so that both stand on one line.
              style: TextStyle(
                fontSize: Sizes.of(context).body,
                height: 1.2,
                leadingDistribution: TextLeadingDistribution.even,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // How far the words are from the field's start, but for the lens's own room: measured on Apple's, 62.3 points, with words of 23 9.7 more and
  // with the largest 21 more.
  double _start(double scale) =>
      place == _Place.desktop ? 36 : 54 + 30 * (scale - 1);

  // The menu grows out of the field's start and covers the field, down to its foot.
  Widget _options(BuiltInWords words, Widget lens, double scale, double high) {
    final desk = place == _Place.desktop,
        signs = desk ? 13 / 17 : scale,
        // Measured on Apple's: the menu begins 4.3 points before the field.
        before = desk
            ? 0.0
            : 4.3,
        width = _start(scale),
            // Apple's: words stand in by a tick's room only where there is one.
            ticks =
            state._edits || state._wholeWords || state._matchCase;
    final menu = GlassMenu.internal(
      glass: false,
      fixedOrder: true,
      semanticLabel: words.searchOptions,
      items: [
        GlassMenuItem(
          label: words.wholeWords,
          checked: ticks ? state._wholeWords : null,
          onPressed: () => state._choose(wholeWords: !state._wholeWords),
        ),
        GlassMenuItem(
          label: words.matchCase,
          checked: ticks ? state._matchCase : null,
          onPressed: () => state._choose(matchCase: !state._matchCase),
        ),
        if (state._edits) ...[
          const GlassMenuItem.divider(),
          GlassMenuItem(
            label: words.findReplace,
            checked: state._replaces,
            onPressed: () => state._choose(replaces: true),
          ),
          GlassMenuItem(
            label: words.find,
            checked: !state._replaces,
            onPressed: () => state._choose(replaces: false),
          ),
        ],
      ],
      child: SizedBox(
        height: high,
        // Measured on Apple's: the arrow begins in the corner over the lens's handle.
        child: Padding(
          padding: EdgeInsetsDirectional.only(start: desk ? 8 : before + 16.2),
          child: Stack(
            alignment: AlignmentDirectional.centerStart,
            children: [
              lens,
              Padding(
                padding: EdgeInsetsDirectional.only(start: 16.8 * signs),
                child: _Ink(
                  builder: (ink) => MenuChevron.inked(
                    way: AxisDirection.down,
                    ink: ink,
                    height: 6.45 * signs,
                    weight: 1.45 * signs,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return SizedBox(
      width: width,
      height: high,
      child: OverflowBox(
        alignment: AlignmentDirectional.centerEnd,
        minWidth: width + before,
        maxWidth: width + before,
        child: menu,
      ),
    );
  }

  Widget _replacement(
    BuildContext context,
    BuiltInWords words, {
    required double high,
    bool filled = false,
  }) {
    final desk = place == _Place.desktop, scale = _scaleOf(context);
    return _capped(
      context,
      SearchPill(
        controller: state._by,
        focusNode: state._byField,
        high: high,
        filled: filled,
        hintText: words.replace,
        clears: state._byField.hasFocus,
        action: desk ? TextInputAction.done : TextInputAction.next,
        // A phone's key goes on to the other field.
        onSubmitted: (_) =>
            desk ? state._replace() : state._field.requestFocus(),
        onEditingComplete: () {},
        onEscape: state._close,
        onTapOutside: (_) {},
        finds: true,
        room: const EdgeInsetsDirectional.only(end: 10.4),
        arrange: (context, _, text) => Row(
          children: [
            ExcludeSemantics(
              child: SizedBox(
                width: _start(scale),
                child: Align(
                  alignment: const AlignmentDirectional(-.1, 0),
                  child: _Ink(
                    tone: GlassTextTone.tertiary,
                    opacity: .5,
                    builder: (ink) => CustomPaint(
                      size: Size.square((desk ? 11 : 14) * scale),
                      painter: PencilPainter(ink),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(child: text),
          ],
        ),
      ),
    );
  }

  Widget _replace(
    BuildContext context,
    String label,
    VoidCallback? act, {
    required double high,
  }) {
    final desk = place == _Place.desktop, text = desk ? 13.0 : 15.0;
    // It reaches no further than its row, which would grow otherwise.
    return RawTapTargetScope(
      targets: RawTapTargets.of(context).copyWith(touch: Size(40, high)),
      child: GlassButton(
        onPressed: act,
        size: GlassButtonSize(
          text: text,
          padding: EdgeInsets.symmetric(horizontal: desk ? 12 : 8),
        ),
        child: SizedBox(
          height: high,
          child: Center(
            widthFactor: 1,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Measured on Apple's: it keeps its height, and its words grow to 28 points at most.
  static const _most = 28 / 17;
  double _scaleOf(BuildContext context) => place == _Place.desktop
      ? 1
      : math.min(MediaQuery.textScalerOf(context).scale(17) / 17, _most);
  Widget _capped(BuildContext context, Widget child) =>
      MediaQuery.withClampedTextScaling(
        maxScaleFactor: place == _Place.desktop ? 1 : _most,
        child: child,
      );
}

// To the match before and to the next one: two halves of one piece of glass.
class _Arrows extends StatelessWidget {
  const _Arrows({
    required this.state,
    required this.high,
    required this.half,
    this.filled = false,
  });

  final _GlassFindBarState state;
  final double high, half;

  // On the pane it is a step in its glass.
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final words = BuiltInWords.of(context),
        some = state._found.all.isNotEmpty,
        scale = math.min(
          MediaQuery.textScalerOf(context).scale(17) / 17,
          _Bar._most,
        );
    Widget arrow(String label, AxisDirection way, int by) => RawButton(
      onPressed: some ? () => state._go(by) : null,
      semanticLabel: label,
      builder: (context, states, _) => Ring(
        shown: states.contains(WidgetState.focused),
        child: SizedBox(
          width: half,
          height: high,
          child: Center(
            child: _Ink(
              tone: GlassTextTone.secondary,
              opacity: states.contains(WidgetState.pressed) ? .3 : 1,
              // Measured on Apple's: 16 across and 1.45 thick.
              builder: (ink) => MenuChevron.inked(
                way: way,
                ink: ink,
                height: high < 32 ? 10 : math.min(14.55 * scale, half - 3),
                weight: high < 32 ? 1.4 : 1.45 * scale,
              ),
            ),
          ),
        ),
      ),
    );
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        arrow(words.previousResult, AxisDirection.up, -1),
        arrow(words.nextResult, AxisDirection.down, 1),
      ],
    );
    return filled
        ? FilledStep(child: row)
        : Glass(touch: some ? const GlassTouch() : null, child: row);
  }
}

// What a sign on the glass is drawn with, in the words' tones.
class _Ink extends StatelessWidget {
  const _Ink({
    this.tone = GlassTextTone.primary,
    this.opacity = 1,
    required this.builder,
  });

  final GlassTextTone tone;
  final double opacity;
  final Widget Function(Paint ink) builder;

  @override
  Widget build(BuildContext context) => DefaultGlassTextTone(
    tone: tone,
    opacity: opacity,
    child: Builder(
      builder: (context) {
        final words = DefaultTextStyle.of(context).style;
        return builder(words.foreground ?? (Paint()..color = words.color!));
      },
    ),
  );
}

/// A pencil, as a find bar's replacement and a title's Rename show it. Not exported.
class PencilPainter extends CustomPainter {
  /// Draws it in [ink].
  const PencilPainter(this.ink);

  /// What it is painted with.
  final Paint ink;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width, t = .2 * s;
    canvas
      ..save()
      ..translate(0, s)
      ..rotate(-math.pi / 4)
      ..drawPath(
        Path()
          ..moveTo(.02 * s, 0)
          ..lineTo(.24 * s, -t / 2)
          ..lineTo(1.08 * s, -t / 2)
          ..lineTo(1.08 * s, t / 2)
          ..lineTo(.24 * s, t / 2)
          ..close()
          ..addRRect(
            RRect.fromLTRBR(
              1.14 * s,
              -t / 2,
              1.36 * s,
              t / 2,
              Radius.circular(t / 3),
            ),
          ),
        ink,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(PencilPainter old) =>
      old.ink.color != ink.color || old.ink.blendMode != ink.blendMode;
}

// The marks over the page: they fade in with the first match and out with the last.
class _Marked extends StatelessWidget {
  const _Marked({required this.found, required this.moved, required this.page});

  final _Found found;
  final _Moved moved;
  final GlobalKey page;

  @override
  Widget build(BuildContext context) {
    final still = Moves.of(context) == Moves.none;
    return ListenableBuilder(
      listenable: found,
      builder: (context, _) => Eased(
        to: found.all.isEmpty ? 0 : 1,
        seconds: still ? 0 : .2,
        curve: Curves.linear,
        builder: (context, dim, _) => dim == 0 && found.all.isEmpty
            ? const SizedBox.shrink()
            : TonesChange(
                brightness: null,
                builder: (context, dark, strong) => _Settles(
                  turn: found.turns,
                  still: still,
                  builder: (context, grown) => _Marks(
                    matches: found.seen,
                    current: found.seenAt,
                    moved: moved,
                    page: page,
                    dim: dim,
                    dark: dark,
                    strong: strong,
                    grown: grown,
                  ),
                ),
              ),
      ),
    );
  }
}

// Goes from 1 to 0 with each [turn]: the current match settles from a fifth larger (Apple's, also with Reduce Motion).
class _Settles extends StatefulWidget {
  const _Settles({
    required this.turn,
    required this.still,
    required this.builder,
  });

  final int turn;
  final bool still;
  final Widget Function(BuildContext context, double grown) builder;

  @override
  State<_Settles> createState() => _SettlesState();
}

class _SettlesState extends State<_Settles>
    with SingleTickerProviderStateMixin {
  late final _time = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 130),
    animationBehavior: AnimationBehavior.preserve,
  );

  @override
  void initState() {
    super.initState();
    _run();
  }

  @override
  void didUpdateWidget(_Settles old) {
    super.didUpdateWidget(old);
    if (widget.turn != old.turn) _run();
  }

  void _run() => widget.still ? _time.value = 1 : _time.forward(from: 0);

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _time,
    builder: (context, _) =>
        widget.builder(context, 1 - Curves.easeOut.transform(_time.value)),
  );
}

class _Marks extends LeafRenderObjectWidget {
  const _Marks({
    required this.matches,
    required this.current,
    required this.moved,
    required this.page,
    required this.dim,
    required this.dark,
    required this.strong,
    required this.grown,
  });

  final List<FindMatch> matches;
  final int? current;
  final _Moved moved;
  final GlobalKey page;
  final double dim, dark, strong, grown;

  @override
  _RenderMarks createRenderObject(BuildContext context) => _RenderMarks(this);

  @override
  void updateRenderObject(BuildContext context, _RenderMarks renderObject) =>
      renderObject.marks = this;
}

// A line of a match: where it stands in its text, how that lies on the page, and how much of the page is seen there.
typedef _Line = ({Rect box, Rect at, Matrix4 way, Rect seen});

class _RenderMarks extends RenderBox {
  _RenderMarks(this._marks);

  _Marks _marks;
  set marks(_Marks marks) {
    if (marks.moved != _marks.moved && attached) {
      _leave();
      _marks = marks;
      _follow();
    }
    _marks = marks;
    markNeedsPaint();
  }

  void _follow() => _marks.moved
    ..addListener(markNeedsPaint)
    ..stays = _stays;
  void _leave() => _marks.moved
    ..removeListener(markNeedsPaint)
    ..stays = null;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _follow();
  }

  @override
  void detach() {
    _leave();
    super.detach();
  }

  @override
  bool get isRepaintBoundary => true;

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  RenderObject? get _page => _marks.page.currentContext?.findRenderObject();

  // Every line that can be seen now, with the number of its match.
  List<(int, _Line)> _lines() {
    final page = _page, lines = <(int, _Line)>[];
    if (page == null || !page.attached) return lines;
    final seen = <RenderObject, Rect>{}, ways = <RenderObject, Matrix4>{};
    // What the parts round [object] leave to be seen of the page there.
    Rect left(RenderObject object) => object == page
        ? Offset.zero & size
        : seen[object] ??= () {
            final parent = object.parent!,
                all = left(parent),
                clip = parent.describeApproximatePaintClip(object);
            return clip == null
                ? all
                : all.intersect(
                    MatrixUtils.transformRect(
                      parent.getTransformTo(page),
                      clip,
                    ),
                  );
          }();
    for (final (i, match) in _marks.matches.indexed) {
      final text = match.text.box;
      if (!text.attached || !text.hasSize) continue;
      final way = ways[text] ??= text.getTransformTo(page), all = left(text);
      if (all.isEmpty) continue;
      for (final box in match.boxes) {
        final at = MatrixUtils.transformRect(way, box);
        if (at.overlaps(all)) {
          lines.add((i, (box: box, at: at, way: way, seen: all)));
        }
      }
    }
    return lines;
  }

  List<Rect> _painted = const [];
  bool _stays() =>
      !attached ||
      !hasSize ||
      listEquals(_painted, [for (final (_, line) in _lines()) line.at]);

  // Measured on Apple's: with the system's words of 17 on a line of 20.3 a match is 24 high and 1.4 wider at each end, the current one 30 high
  // and 4.7 wider.
  static RRect _round(Rect at, double wide, double high) {
    final share = at.height / 20.3;
    return RRect.fromRectAndRadius(
      Rect.fromLTRB(
        at.left - wide * share,
        at.top - high * share,
        at.right + wide * share,
        at.bottom + high * share,
      ),
      Radius.circular(6 * share),
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final lines = _lines(), marks = _marks, dim = marks.dim;
    _painted = [for (final (_, line) in lines) line.at];
    final canvas = context.canvas
      ..save()
      ..translate(offset.dx, offset.dy);
    // The matches as one outline. Those that touch become one piece, so that none cancels another.
    final pieces = <(Rect, Path)>[];
    for (final (_, line) in lines) {
      final round = _round(line.at, 1.4, 1.85);
      var bounds = round.outerRect.intersect(line.seen);
      if (bounds.isEmpty) continue;
      var path = Path()
        ..addRRect(RRect.fromRectAndRadius(bounds, round.blRadius));
      for (var i = pieces.length - 1; i >= 0; i--) {
        final (near, its) = pieces[i];
        if (!near.overlaps(bounds)) continue;
        path = Path.combine(PathOperation.union, path, its);
        bounds = bounds.expandToInclude(near);
        pieces.removeAt(i);
      }
      pieces.add((bounds, path));
    }
    final holes = Path();
    for (final (_, path) in pieces) {
      holes.addPath(path, Offset.zero);
    }
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(Offset.zero & size)
        ..addPath(holes, Offset.zero),
      Paint()
        ..color = Color.fromRGBO(
          0,
          0,
          0,
          dim * _dimmed.at(marks.dark, marks.strong).a,
        ),
    );
    final light = _lit.at(marks.dark, marks.strong);
    canvas.drawPath(
      holes,
      Paint()..color = light.withValues(alpha: light.a * dim),
    );
    final now = [
      for (final (i, line) in lines)
        if (i == marks.current) line,
    ];
    if (now.isNotEmpty) _paintCurrent(canvas, now);
    canvas.restore();
  }

  void _paintCurrent(Canvas canvas, List<_Line> lines) {
    final marks = _marks,
        all = lines
            .map((line) => line.at)
            .reduce((a, b) => a.expandToInclude(b)),
        yellow = _current.at(marks.dark, marks.strong);
    canvas.save();
    if (marks.dim < 1) {
      canvas.saveLayer(
        all.inflate(40),
        Paint()..color = Color.fromRGBO(0, 0, 0, marks.dim),
      );
    }
    canvas
      ..clipRect(lines.first.seen.inflate(6))
      ..translate(all.center.dx, all.center.dy)
      ..scale(1 + .2 * marks.grown)
      ..translate(-all.center.dx, -all.center.dy);
    for (final line in lines) {
      canvas.drawRRect(
        _round(line.at, 4.7, 4.85).shift(const Offset(0, 4)),
        Paint()
          ..color = const Color(0x40000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );
    }
    for (final line in lines) {
      canvas.drawRRect(_round(line.at, 4.7, 4.85), Paint()..color = yellow);
    }
    final match = marks.matches[marks.current!];
    for (final line in lines) {
      canvas
        ..save()
        ..transform(line.way.storage);
      match.paint(canvas, line.box, _onCurrent.at(marks.dark, marks.strong));
      canvas.restore();
    }
    if (marks.dim < 1) canvas.restore();
    canvas.restore();
  }
}

// Measured on Apple's, without and with more contrast (ours, see doc/provenance.md): how dark the page is, how much a match is lit, the
// current one and its words.
const _dimmed = Tones(
      Color(0x33000000),
      Color(0x33000000),
      Color(0x66000000),
      Color(0x80000000),
    ),
    _lit = Tones(
      Color(0x00FFFFFF),
      Color(0x33FFFFFF),
      Color(0x00FFFFFF),
      Color(0x4DFFFFFF),
    ),
    _current = Tones(
      Color(0xFFFFDD00),
      Color(0xFFFFDD00),
      Color(0xFFFFDD00),
      Color(0xFFFFE633),
    ),
    _onCurrent = Tones(
      Color(0xBF000000),
      Color(0xBF000000),
      Color(0xFF000000),
      Color(0xFF000000),
    );
