import 'package:flutter/widgets.dart';

import 'laws.dart' show GlassFade;
import 'run.dart' show Moves;
import 'tone.dart' show GlassWords;

// The tint of the page's controls greys while an alert, a confirmation dialog, a sheet or a popover is over it, as iOS greys it; a menu and
// the calendar of a compact date picker leave it as it is. Only the page's: what lies on a sheet or a popover keeps its colour, also under
// an alert or a second sheet. And only a control's: words, links, pictures, ticks and charts in the accent keep it, and so does a button of
// another colour. It starts to grey the frame the presentation sets off and to come back the frame that starts to go; an iPad's sidebar
// greys only once the presentation has come to rest (0.4 s into an alert, 0.5 into a form sheet, about 1 s into a popover).
//
// The grey without the shade over the page, light and dark: a slider's and a progress bar's track, a filled button, a switch in the accent
// and the circle of a chosen row 149 to 160 and 113 to 129; a filled glass button 190 and 98; the menu picker's value 196 to 199 on white,
// 69, 69, 73 on black and 88, 88, 91 on the dark grouped row. On glass, flat, with no shade over it: an iPad sidebar's glyphs 161, 163,
// 168 and 100, 102, 106 in the dark; an iPhone's chosen tab 177, 179, 183 and 84, 83, 84. The chosen tab of an iPad's bar at the top keeps
// its colour under all of them.
const _onGlass = (Color(0xFFA1A3A8), Color(0xFF64666A));

/// What a control has in the tint, which each greys to a grey of its own.
enum Tinted {
  /// A filled shape: a track, a circle, a button.
  fill(Color(0xFF989898), Color(0xFF777777)),

  /// Glass dyed in it, which the glass makes 190 and 98.
  glass(Color(0xFF949494), Color(0xFF808080)),

  /// Its words or its glyph: the ink of the least words, which lets the ground through.
  words(Color(0x4D3C3C43), Color(0x4DEBEBF5)),

  /// The chosen tab of a tab bar.
  tab(Color(0xFFB1B3B7), Color(0xFF545354));

  const Tinted(this._light, this._dark);

  final Color _light, _dark;
}

/// The presentations over an app that grey the tint under them; [GlassHost] holds one for its app.
///
/// An iPhone's chosen tab under a confirmation dialog, no shade over it (60 frames a second): grey .13, .25, .39, .52, .63, .74, .81, .87,
/// .91, .94, .97, .99 of the way frame by frame from the one the dialog sets off, an ease out of .22 s; back .09, .20, .31, .42, .52, .61,
/// .70, .77, .84, .90, .94, .96, .99, one of .25 s. Under an alert, and in the dark, the same. All that greys goes with it.
class TintDim extends ChangeNotifier {
  /// Greys nothing yet.
  TintDim(TickerProvider vsync) {
    _page = _Greying(vsync, notifyListeners);
    _late = _Greying(vsync, notifyListeners);
  }

  // The page's, and that of what greys late.
  late final _Greying _page, _late;
  final _raised = <TintRaise>[];
  bool _alive = true;

  /// Greys the page's tint until the [TintRaise] is dropped.
  TintRaise raise() {
    final raise = TintRaise._(this);
    _raised.add(raise);
    _changed();
    return raise;
  }

  /// How far the page's tint is on its way to grey, 0 to 1; with [late], from when what greys it has come to rest. [still], it is there at
  /// once.
  double share({bool late = false, bool still = false}) {
    final way = late ? _late : _page;
    return still ? (way._grey ? 1 : 0) : way._eased.value;
  }

  void _changed() {
    if (!_alive) return;
    _page.go(grey: _raised.isNotEmpty);
    _late.go(grey: _raised.any((r) => r._rested));
  }

  @override
  void dispose() {
    _page.dispose();
    _late.dispose();
    _alive = false;
    super.dispose();
  }
}

class _Greying {
  _Greying(TickerProvider vsync, VoidCallback changed)
    : _t = AnimationController(
        vsync: vsync,
        duration: const Duration(milliseconds: 220),
        reverseDuration: const Duration(milliseconds: 250),
      )..addListener(changed) {
    _eased = CurvedAnimation(
      parent: _t,
      curve: Curves.easeOutQuad,
      reverseCurve: Curves.easeOutQuad.flipped,
    );
  }

  final AnimationController _t;
  late final CurvedAnimation _eased;
  bool _grey = false;

  void go({required bool grey}) {
    if (grey == _grey) return;
    _grey = grey;
    grey ? _t.forward() : _t.reverse();
  }

  void dispose() {
    _eased.dispose();
    _t.dispose();
  }
}

/// One presentation's hold on a [TintDim].
class TintRaise {
  TintRaise._(this._dim);

  final TintDim _dim;

  bool _rested = false, _dropped = false;

  /// What it shows has come to rest: a sidebar greys too.
  void rest() {
    if (_rested || _dropped) return;
    _rested = true;
    _dim._changed();
  }

  /// It has started to go: the tint comes back.
  void drop() {
    if (_dropped) return;
    _dropped = true;
    _dim._raised.remove(this);
    _dim._changed();
  }
}

/// Puts a [TintDim] where what is built under it finds it.
class TintDimScope extends InheritedNotifier<TintDim> {
  /// Holds [notifier] for [child].
  const TintDimScope({
    super.key,
    required TintDim super.notifier,
    required super.child,
  });

  /// The [TintDim] at [context], without depending on it.
  static TintDim? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<TintDimScope>()?.notifier;
}

/// Marks what lies on a presentation: its tint stays, also under another one.
class Presented extends InheritedWidget {
  /// Marks [child].
  const Presented({super.key, required super.child});

  /// Whether [context] lies on one.
  static bool of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<Presented>() != null;

  @override
  bool updateShouldNotify(Presented old) => false;
}

/// Marks a sidebar on glass: its tint greys only once what is presented has come to rest.
class LateTint extends InheritedWidget {
  /// Marks [child].
  const LateTint({super.key, required super.child});

  @override
  bool updateShouldNotify(LateTint old) => false;
}

/// How far a control's tint at [context] is on its way to grey, 0 to 1, while something presented lies over the page it is on.
double greyShare(BuildContext context) {
  if (Presented.of(context)) return 0;
  return context
          .dependOnInheritedWidgetOfExactType<TintDimScope>()
          ?.notifier
          ?.share(
            late: _late(context),
            still: Moves.of(context) == Moves.none,
          ) ??
      0;
}

bool _late(BuildContext context) =>
    context.getInheritedWidgetOfExactType<LateTint>() != null;

/// The [tint] of a control at [context], grey as far as [greyShare] says. [what] is in the tint; its words and shapes on glass or in a
/// sidebar have one grey.
Color greyed(BuildContext context, Color tint, [Tinted what = Tinted.fill]) {
  final share = greyShare(context);
  return share == 0 ? tint : _cross(tint, _grey(context, what), share);
}

/// The same for glass dyed in a control's tint, which goes from the one dye to the other; null while it is all in its tint.
GlassFade? greyedGlass(BuildContext context) {
  final share = greyShare(context);
  return share == 0 ? null : (to: _grey(context, Tinted.glass), share: share);
}

Color _grey(BuildContext context, Tinted what) {
  final words = GlassWords.of(context),
      dark =
          (words?.brightness ?? MediaQuery.platformBrightnessOf(context)) ==
          Brightness.dark,
      onGlass =
          (words != null || _late(context)) &&
          (what == Tinted.fill || what == Tinted.words);
  final (light, night) = onGlass ? _onGlass : (what._light, what._dark);
  return dark ? night : light;
}

// From one colour over to another, the see-through ones by what is seen of them: all that greys is equally far in every frame, whether
// its grey is one to see through or not.
Color _cross(Color from, Color to, double t) {
  final a = from.a * (1 - t), b = to.a * t, whole = a + b;
  if (t == 1 || whole == 0) return to;
  double part(double x, double y) => (x * a + y * b) / whole;
  return Color.from(
    alpha: whole,
    red: part(from.r, to.r),
    green: part(from.g, to.g),
    blue: part(from.b, to.b),
  );
}

/// Greys the page's tint under a route while [animation] runs forward or rests; [child] is what the route presents.
class TintWhile extends StatefulWidget {
  /// Greys [dim] while [animation] is forward or done.
  const TintWhile({
    super.key,
    required this.dim,
    required this.animation,
    required this.child,
  });

  /// Where it greys; nothing greys when null.
  final TintDim? dim;

  /// The route's animation.
  final Animation<double> animation;

  /// The route's content.
  final Widget child;

  @override
  State<TintWhile> createState() => _TintWhileState();
}

class _TintWhileState extends State<TintWhile> {
  TintRaise? _raise;

  @override
  void initState() {
    super.initState();
    widget.animation.addStatusListener(_status);
    _status(widget.animation.status);
  }

  void _status(AnimationStatus status) {
    switch (status) {
      case AnimationStatus.forward:
        _raise ??= widget.dim?.raise();
      case AnimationStatus.completed:
        (_raise ??= widget.dim?.raise())?.rest();
      case AnimationStatus.reverse || AnimationStatus.dismissed:
        _raise?.drop();
        _raise = null;
    }
  }

  @override
  void dispose() {
    widget.animation.removeStatusListener(_status);
    _raise?.drop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Presented(child: widget.child);
}
