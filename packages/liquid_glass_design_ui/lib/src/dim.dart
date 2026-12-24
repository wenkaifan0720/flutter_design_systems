import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'run.dart' show Moves;
import 'tone.dart' show GlassWords;

// The tint greys under what is presented, as iOS greys it in a window while an alert, a confirmation dialog, a sheet or a popover is over
// it; a menu and the calendar of a compact date picker leave it as it is. What is
// presented keeps its colour, and so does a colour set on a part. The page's words and glyphs grey the frame the presentation sets off and
// come back the frame it starts to go; an iPad's sidebar greys only once the presentation has come to rest (0.4 s into an alert, 0.5 into a
// form sheet, about 1 s into a popover).
//
// The grey, on the page: the menu picker's value 196 to 199 on white, light (no shade over the page), and
// 88, 88, 91 on the dark grouped row. On glass, flat, with no shade over it: an iPad sidebar's glyphs 161, 163,
// 168 and 100, 102, 106 in the dark; an iPhone's chosen tab 177, 179, 183 and 84, 83, 84.
// Opaque, as what draws a glyph in the tint may set its own opacity.
const _page = (Color(0xFFC6C6C7), Color(0xFF58585B)),
    _glass = (Color(0xFFA1A3A8), Color(0xFF64666A)),
    _bar = (Color(0xFFB1B3B7), Color(0xFF545354));

/// The presentations over an app that grey the tint under them; [GlassHost] holds one for its app.
class TintDim extends ChangeNotifier {
  final _raised = <TintRaise>[];
  bool _alive = true;

  /// Greys the tint at [level] and under it until the [TintRaise] is dropped.
  TintRaise raise(int level) {
    final raise = TintRaise._(this, level);
    _raised.add(raise);
    _changed();
    return raise;
  }

  /// The level of what lies on the topmost presentation that greys; 0 when none does.
  int get top => _raised.fold(0, (top, r) => math.max(top, r.level + 1));

  /// Whether the tint at [level] is grey; with [late], only once what greys it has come to rest.
  bool greys(int level, {bool late = false}) =>
      _raised.any((r) => r.level >= level && (!late || r._rested));

  // While widgets are built (a presentation closed by its widget), what depends on it hears of it once the frame is done.
  void _changed() {
    if (SchedulerBinding.instance.schedulerPhase !=
        SchedulerPhase.persistentCallbacks) {
      return notifyListeners();
    }
    SchedulerBinding.instance.addPostFrameCallback(
      (_) => _alive ? notifyListeners() : null,
    );
  }

  @override
  void dispose() {
    _alive = false;
    super.dispose();
  }
}

/// One presentation's hold on a [TintDim].
class TintRaise {
  TintRaise._(this._dim, this.level);

  final TintDim _dim;

  /// The level of what it was opened from: the tint there and under it greys.
  final int level;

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

/// How many presentations deep what is under it lies: the page is 0, what is presented from it 1, and so on.
class PresentedLevel extends InheritedWidget {
  /// Puts [child] at [level].
  const PresentedLevel({super.key, required this.level, required super.child});

  /// How deep.
  final int level;

  /// The level at [context].
  static int of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<PresentedLevel>()?.level ?? 0;

  @override
  bool updateShouldNotify(PresentedLevel old) => old.level != level;
}

/// Marks a sidebar on glass: its tint greys only once what is presented has come to rest.
class LateTint extends InheritedWidget {
  /// Marks [child].
  const LateTint({super.key, required super.child});

  @override
  bool updateShouldNotify(LateTint old) => false;
}

/// The grey of the tint at [context] while something presented lies over it, or null. [onGlass] when it lies on glass; when null, as
/// [context] lies on glass or in a sidebar. [bar] for the chosen tab of a tab bar.
Color? greyedTint(BuildContext context, {bool? onGlass, bool bar = false}) {
  final dim = context
      .dependOnInheritedWidgetOfExactType<TintDimScope>()
      ?.notifier;
  if (dim == null) return null;
  final late = context.getInheritedWidgetOfExactType<LateTint>() != null;
  if (!dim.greys(PresentedLevel.of(context), late: late)) return null;
  final words = GlassWords.of(context),
      dark =
          (words?.brightness ?? MediaQuery.platformBrightnessOf(context)) ==
          Brightness.dark;
  final tones = bar
      ? _bar
      : (onGlass ?? (words != null || late) ? _glass : _page);
  return dark ? tones.$2 : tones.$1;
}

/// Greys the tint under a route's content while [animation] runs forward or rests, and puts [child] a level above it.
class TintWhile extends StatefulWidget {
  /// Greys [dim] from [level] while [animation] is forward or done.
  const TintWhile({
    super.key,
    required this.dim,
    required this.level,
    required this.animation,
    required this.child,
  });

  /// Where it greys; nothing greys when null.
  final TintDim? dim;

  /// The level of what the route was opened from.
  final int level;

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
        _raise ??= widget.dim?.raise(widget.level);
      case AnimationStatus.completed:
        (_raise ??= widget.dim?.raise(widget.level))?.rest();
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
  Widget build(BuildContext context) =>
      PresentedLevel(level: widget.level + 1, child: widget.child);
}

/// Builds with [tint], or with the grey it fades to while an alert, a confirmation dialog, a sheet or a popover is over it, as an iPhone's
/// chosen tab does: grey in .22 s and back in .25 s, easing out both ways. [bar] as for [greyedTint].
class TintFade extends StatefulWidget {
  /// Fades [tint] for [builder].
  const TintFade({
    super.key,
    required this.tint,
    this.bar = false,
    required this.builder,
  });

  /// The colour at rest.
  final Color tint;

  /// Whether it is on a tab bar.
  final bool bar;

  /// Builds with the colour of the moment.
  final Widget Function(BuildContext context, Color tint) builder;

  @override
  State<TintFade> createState() => _TintFadeState();
}

class _TintFadeState extends State<TintFade>
    with SingleTickerProviderStateMixin {
  // An iPhone's chosen tab under a confirmation dialog, no shade over it (60 frames a second): grey .13, .25, .39, .52, .63, .74, .81, .87,
  // .91, .94, .97, .99 of the way frame by frame from the one the dialog sets off, an ease out of .22 s; back .09, .20, .31, .42, .52, .61,
  // .70, .77, .84, .90, .94, .96, .99, one of .25 s. Under an alert, and in the dark, the same.
  late final _t = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
    reverseDuration: const Duration(milliseconds: 250),
  );
  late final _eased = CurvedAnimation(
    parent: _t,
    curve: Curves.easeOutQuad,
    reverseCurve: Curves.easeOutQuad.flipped,
  );
  Color? _grey;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final grey = greyedTint(context, bar: widget.bar);
    if (grey != null) _grey = grey;
    if (Moves.of(context) == Moves.none) {
      _t.value = grey == null ? 0 : 1;
    } else if (grey != null) {
      _t.forward();
    } else {
      _t.reverse();
    }
  }

  @override
  void dispose() {
    _eased.dispose();
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _eased,
    builder: (context, _) => widget.builder(
      context,
      _grey == null
          ? widget.tint
          : Color.lerp(widget.tint, _grey, _eased.value)!,
    ),
  );
}
