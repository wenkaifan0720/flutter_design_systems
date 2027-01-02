import 'dart:math' as math;
import 'dart:ui' as ui show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'change.dart' show GlassChange, lookOf;
import 'faint.dart';
import 'dim.dart' show greyed;
import 'glass.dart';
import 'grip.dart';
import 'hover.dart';
import 'laws.dart' show GlassKind;
import 'lens.dart';
import 'on_glass.dart';
import 'press_reach.dart';
import 'pull.dart';
import 'ring.dart';
import 'run.dart';
import 'scaled.dart';
import 'sizes.dart';
import 'style.dart';
import 'tones.dart';
import 'squircle.dart';
import 'ramp.dart';
import 'window_active.dart' show calmAt, calmSlider, calmSwitch;

// The thumb of a switch and of a slider: white at rest, and the same clear lens under a finger. It turns from one into the other by way of frosted glass.
const Size _thumb = Size(37, 24);
const double _bar = 28; // how high the two are laid out
const double _rate = 11.4; // how fast a thrown knob comes to rest
// A finger that rests this long before it leaves still throws a slider's knob.
const _rests = Duration(milliseconds: 500);

// A Mac draws its own switch and slider, not an iPhone's made smaller. These are Apple's, in a Mac's points; the two are laid out in an
// iPhone's points and drawn at the share of them that [Sizes.track] gives ([Scaled]), so each is taken back by that share where it is used.
const Size _macSwitchKnob = Size(
  32,
  20,
); // 2 points in from each edge of its track of 54 by 24
const double _macSwitchWay = 18; // from the middle of one place to the other
// In a form's row, 1.5 in from each edge of a track of 36 by 16: the same shape two thirds as large, but for the knob.
const Size _macFormKnob = Size(21, 13);
const double _macFormWay = 12;
const Size _macSwitchGrowth = Size(
  9,
  9,
); // held, it stands 2.5 points past its track all round
const Size _macKnob = Size(20, 16); // a slider's
// A step's dot under a slider's line: this wide, its middle this far below the line's.
const double _macDot = 2, _macDotBelow = 7;
const double _dot = 3, _dotBelow = 8.33; // a mark on an iPhone

// It swings up and sinks more calmly, and what lies under it is blurred and white until it is up.
LensFeel _feel({
  required Size growth,
  required LensSpring? follow,
  required LensSpring go,
  LensSpring? call,
  double wait = 0,
  double sway = 1,
  LensSpring rise = (rate: 28.2, damping: .554),
  LensSpring fall = (rate: 14.8, damping: .77),
  required LensRim rim,
}) => LensFeel(
  growth: growth,
  squash: .644,
  sway: sway,
  follow: follow,
  go: go,
  call: call,
  wait: wait,
  rise: rise,
  fall: fall,
  swing: .01036,
  swings: (rate: 11.43, damping: .274),
  lag: .31,
  top: 9000,
  stay: .23,
  trace: .17,
  fade: .05,
  frost: 5.2,
  rim: rim,
);

const _shade = LensShade(
  day: .093,
  night: .21,
  depth: 3.2,
  drop: 7.2,
  inner: 4.4,
  outer: 11.4,
);

// On a switch the lens shows more of the track than it covers; on a slider it only bends it near the rim.
final LensFeel _switchFeel = _feel(
  growth: const Size(21.2, 14.45),
  follow: (rate: 18.6, damping: .998),
  go: (rate: 19.6, damping: .999),
  rim: const LensRim(
    far: 5.44,
    steep: 3.74,
    reach: 40.8,
    back: 2.36,
    backSteep: 4.44,
    backReach: 11.9,
    shrink: 1.54,
    shrinkReach: 5.52,
    zoom: Size(.62, 1.5),
    zoomDown: 1,
    step: 0,
    fringe: 1,
    side: 0,
    ends: 1,
    shade: _shade,
    shadow: .083,
    veil: .09,
    tones: 1,
  ),
);
final LensFeel _sliderFeel = _feel(
  growth: const Size(20.5, 13.3),
  follow: null,
  go: (rate: _rate, damping: .999),
  call: (rate: 13, damping: .99), // back from past an end
  wait: .05,
  sway: .5,
  rim: const LensRim(
    far: -8.92,
    steep: 5.07,
    reach: 11.1,
    back: 0,
    backReach: 1,
    shrink: 0,
    zoom: Size(.62, 1.7),
    step: 0,
    fringe: 1,
    side: 0,
    ends: 1,
    shade: _shade,
    shadow: .083,
    veil: .085,
    tones: 1,
  ),
);

// A slider without a knob: its line rises to its full height under a finger, and sinks again.
final LensFeel _bareFeel = _feel(
  growth: Size.zero,
  follow: _sliderFeel.follow,
  go: _sliderFeel.go,
  call: _sliderFeel.call,
  wait: _sliderFeel.wait,
  sway: 0,
  rise: (rate: 18, damping: .76),
  fall: (rate: 14, damping: .66),
  rim: _sliderFeel.rim,
);

// Where less is to move it stays white and keeps its size, but goes as it always does.
final LensFeel _switchCalm = LensFeel.flat(
      follow: _switchFeel.follow,
      go: _switchFeel.go,
    ),
    _sliderCalm = LensFeel.flat(
      go: _sliderFeel.go,
      call: _sliderFeel.call,
      wait: _sliderFeel.wait,
    );
LensFeel _choose(Moves moves, LensFeel all, LensFeel calm, GlassStyle style) =>
    switch (moves) {
      Moves.all => all.felt(style),
      Moves.calm => calm,
      Moves.none => const LensFeel.flat(jumps: true),
    };

// On a Mac a held knob turns to glass where it is, over .15 to .25 s, and is white again .15 s after it is let go; a switch's grows a little
// past its track, a slider's not at all.
const LensSpring _macRise = (rate: 25.0, damping: .999),
    _macFall = (rate: 33.0, damping: .999);
final LensFeel _macSwitchFeel = _feel(
  growth: _macSwitchGrowth / Sizes.desktop.track.toggle,
  follow: _switchFeel.follow,
  go: _switchFeel.go,
  rise: _macRise,
  fall: _macFall,
  rim: _switchFeel.rim,
);
final LensFeel _macSliderFeel = _feel(
  growth: Size.zero,
  follow: _sliderFeel.follow,
  go: _sliderFeel.go,
  call: _sliderFeel.call,
  wait: _sliderFeel.wait,
  sway: .5,
  rise: _macRise,
  fall: _macFall,
  rim: _sliderFeel.rim,
);

// The marks under a slider's line: one for each [step] of the way or one at each of [at], both shares of it, [below] the middle of the line,
// [size] wide.
typedef _Dots = ({
  double? step,
  List<double> at,
  double below,
  double size,
  Color color,
});

// How a switch or a slider is drawn here: as an iPhone's, which an iPad's is too, or as a Mac's, by the platform it presents as
// ([GlassDevice]) and never by what it is used with. Its measures are in the points it is laid out in.
class _Form {
  _Form.toggle(BuildContext context)
    : mac = macSizesAt(context),
      row = FormRows.of(context),
      by = Sizes.of(context).track.toggle;
  _Form.slider(BuildContext context)
    : mac = macSizesAt(context),
      row = false,
      by = Sizes.of(context).track.slider;

  // Whether it is a Mac's, and whether it lies in a form's row, where a Mac's switch is smaller.
  final bool mac, row;

  // The share of its points it is drawn at.
  final double by;

  Size get switchKnob =>
      mac ? (row ? _macFormKnob : _macSwitchKnob) / by : _thumb;
  double get switchWay =>
      mac ? (row ? _macFormWay : _macSwitchWay) / by : GlassSwitch._pitch;
  LensFeel get switchFeel => mac ? _macSwitchFeel : _switchFeel;
  Size get sliderKnob => mac ? _macKnob / by : _thumb;
  LensFeel get sliderFeel => mac ? _macSliderFeel : _sliderFeel;

  // A slider's line, as high on a Mac as on an iPhone.
  double get line => _SliderTrack._high / by;

  // An iPhone shows the marks it is given, a Mac each step too. Without a knob an iPhone shows none. A Mac's are fainter as it goes off ([on]).
  _Dots? dots(
    _Stops stops,
    double dark,
    double strong, {
    bool knob = true,
    double on = 1,
  }) {
    if (!mac) {
      return stops.ticks.isEmpty || !knob
          ? null
          : (
              step: null,
              at: stops.marks,
              below: _dotBelow,
              size: _dot,
              color: _dotTone.at(dark, strong),
            );
    }
    if (stops.step == null && stops.ticks.isEmpty) return null;
    final tone = _macDotTone.at(dark, strong);
    return (
      step: stops.stepShare,
      at: stops.step == null ? stops.marks : const [],
      below: _macDotBelow / by,
      size: _macDot / by,
      color: tone.withValues(alpha: tone.a * ui.lerpDouble(.38, 1, on)!),
    );
  }

  // The colour of the line up to the knob: on a Mac grey as it goes off, where an iPhone's whole slider gets fainter.
  Color fill(Color color, double dark, double strong, double on) =>
      on == 1 ? color : Color.lerp(_macNone.at(dark, strong), color, on)!;
}

// Where a knob may rest on its line, and how it goes there under a finger, as Apple's: from step to step it jumps; marks without a name are the
// only places, and draw it to them; marks with one leave it free, and catch it close by. Shares are of the way from [min] to [max].
class _Stops {
  _Stops(this.min, double max, double? step, List<GlassSliderTick>? ticks)
    : step = step == null ? null : math.min(step, max - min),
      ticks = [...?ticks]..sort((a, b) => a.value.compareTo(b.value)) {
    assert(
      this.ticks.every((e) => e.value >= min && e.value <= max),
      'Every mark of a slider lies from its min to its max.',
    );
    this.max = this.step == null
        ? max
        : math.min(min + _count(max - min) * this.step!, max);
  }

  final double min;
  late final double max; // the last step, where that isn't the end asked for
  final double? step;
  final List<GlassSliderTick> ticks;

  // This close to a mark with a name the knob is on it.
  static const _near = .05;

  int _count(double way) => (way / step! + 1e-9).floor();

  late final double _way = max - min;
  late final double? stepShare = step == null ? null : step! / _way;
  late final List<double> marks = [for (final e in ticks) of(e.value)];
  late final bool only =
      step == null && ticks.isNotEmpty && ticks.every((e) => e.label == null);

  // How far an arrow key goes: on to the next place where there are places, else a twentieth of the way.
  late final double by =
      step ??
      [
        for (var i = 1; i < ticks.length && only; i++)
          if (ticks[i].value > ticks[i - 1].value)
            ticks[i].value - ticks[i - 1].value,
      ].fold<double>(_way / 20, math.min);

  double of(double value) => ((value - min) / _way).clamp(0.0, 1.0);
  double valueAt(double share) => share <= 0
      ? min
      : share >= 1
      ? max
      : min + share * _way;

  // Where the knob is for a value it was given: only on a mark, where only those can be chosen.
  double place(double value) => only ? of(rest(of(value))!) : of(value);

  // The mark nearest to a share, between two.
  int? _nearest(double share, double lo, double hi) {
    int? best;
    for (final (i, at) in marks.indexed) {
      if (at < lo - 1e-9 || at > hi + 1e-9) continue;
      if (best == null || (at - share).abs() < (marks[best] - share).abs()) {
        best = i;
      }
    }
    return best;
  }

  // The value with the finger at [share], between two shares; null where the knob may rest nowhere between them.
  double? rest(double share, [double lo = 0, double hi = 1]) {
    final at = share.clamp(lo, hi);
    if (step case final step?) {
      final from = (lo * _way / step - 1e-9).ceil(), to = _count(hi * _way);
      return from > to
          ? null
          : math.min(
              min + (at * _way / step).round().clamp(from, to) * step,
              max,
            );
    }
    final i = _nearest(at, lo, hi);
    if (only) return i == null ? null : ticks[i].value;
    return i != null && (at - marks[i]).abs() < _near
        ? ticks[i].value
        : valueAt(at);
  }

  // Where the knob is with the finger at [share]: under it past an end of the line, and past the last of the marks. Measured on Apple's: between
  // two marks an S as steep at any distance, and close to a named one the fifth power of what is left to it.
  double knob(double share) {
    if (share < 0 || share > 1) return share;
    if (step != null) return of(rest(share)!);
    if (only) {
      for (var i = 1; i < marks.length; i++) {
        final a = marks[i - 1], way = marks[i] - a;
        if (way <= 0 || share < a || share > marks[i]) continue;
        return a + way / (1 + math.exp(-16 * ((share - a) / way - .5)));
      }
      return share;
    }
    final i = _nearest(share, 0, 1);
    if (i == null) return share;
    final off = share - marks[i];
    return off.abs() < _near
        ? marks[i] + off * math.pow(off / _near, 4)
        : share;
  }

  // Where a key goes that asks for [to], between two shares: to the last step on its way there, or to the mark nearest to it, but at least one on;
  // where the knob is free, there, but not past a mark in one press.
  double key(double from, double to, [double lo = 0, double hi = 1]) {
    if (to == from) return from;
    final up = to > from, hair = 1e-9 * _way;
    if (step case final step?) {
      int steps(double value) => up
          ? ((value - min) / step + 1e-9).floor()
          : ((value - min) / step - 1e-9).ceil();
      final i = up
          ? math.max(steps(to), steps(from) + 1)
          : math.min(steps(to), steps(from) - 1);
      final at = rest(of(min + i * step), lo, hi) ?? from;
      return (up ? at > from + hair : at < from - hair) ? at : from;
    }
    final on = [
      for (final (i, e) in ticks.indexed)
        if (marks[i] >= lo - 1e-9 && marks[i] <= hi + 1e-9)
          if (up ? e.value > from + hair : e.value < from - hair) e.value,
    ];
    double off(double value) => (value - to).abs();
    if (only) return on.fold(null, _nearer(off)) ?? from;
    final end = to.clamp(valueAt(lo), valueAt(hi)),
        next = on.isEmpty ? end : (up ? on.first : on.last);
    final press = (to - from).abs() <= by + hair;
    return press && (next - from).abs() < (end - from).abs() ? next : end;
  }

  static double? Function(double? best, double value) _nearer(
    double Function(double value) off,
  ) =>
      (best, value) => best == null || off(value) < off(best) ? value : best;

  GlassSliderTick? _on(double value) {
    for (final e in ticks) {
      if ((e.value - value).abs() <= 1e-9 * _way) return e;
    }
    return null;
  }

  // Whether a finger feels that the knob has come to a value: a mark, or an end of the line.
  bool felt(double value) => value == min || value == max || _on(value) != null;

  // What a screen reader says at each value: the name of the mark there, else what the app says, else how much of the way it is.
  String Function(double value)? says(
    BuildContext context,
    String Function(double value)? say,
  ) => ticks.every((e) => e.label == null)
      ? say
      : (value) =>
            _on(value)?.label ??
            say?.call(value) ??
            RawWidgetsLocalizations.of(context).formatPercent(of(value));
}

// How a knob that is let go at [knob] sets off to [to], thrown by [way] shares: so fast that it only slows down up to there. Free, it goes a little
// past the line's end; to a place it never sets off backwards.
double _throw(double knob, double to, double way, {required bool free}) => free
    ? way
    : (to - knob) * way > 0
    ? to - knob
    : 0;

// The colour of a line as far as it is filled: its [own], or the page's accent, grey in a window of a Mac's that isn't in use.
Color _filled(BuildContext context, Color? own, double dark, double strong) =>
    own == null && calmAt(context)
    ? calmSlider.at(dark, strong)
    : greyed(context, own ?? accentTone(context, dark, strong));

// Draws a slider's line on [size], what is coloured of it from [a] to [b], and the marks under it. Pulled [over] an end, the line comes along
// there, at the other end by a third of that, its marks with it, and it gets thinner: [thin] of its height.
void _paintLine(
  Canvas canvas,
  Size size,
  LensRoom room, {
  required double high,
  required double thin,
  required double over,
  required double dark,
  required Color color,
  required _Dots? dots,
  required (double, double) Function(
    double left,
    double right,
    double Function(double x) along,
  )
  fill,
}) {
  final left = over < 0 ? over : .37 * over,
      right = size.width + (over > 0 ? over : .37 * over),
      half = high * thin / 2,
      mid = size.height / 2;
  double along(double x) => left + x / size.width * (right - left);
  canvas.drawRRect(
    RRect.fromLTRBR(left, mid - half, right, mid + half, Radius.circular(half)),
    Paint()
      ..color = Color.from(
        alpha: .095 - .004 * dark,
        red: dark,
        green: dark,
        blue: dark,
      ),
  );
  if (dots != null) {
    final paint = Paint()..color = dots.color, y = mid + dots.below;
    void dot(double share) => canvas.drawCircle(
      Offset(along(room.middle(share)), y),
      dots.size / 2,
      paint,
    );
    dots.at.forEach(dot);
    // Closer than half a point they would be a smear, not dots.
    if (dots.step case final step? when room.pitch * step >= .5) {
      for (var i = 0; i * step <= 1 + 1e-9; i++) {
        dot(i * step);
      }
    }
  }
  final (a, b) = fill(left, right, along);
  if ((b - a).abs() > .01) {
    canvas.drawRRect(
      RRect.fromLTRBR(
        math.min(a, b),
        mid - half,
        math.max(a, b),
        mid + half,
        Radius.circular(half),
      ),
      Paint()..color = color,
    );
  }
}

// A knob's shadow at rest; the lens brings its own.
void _paintShade(Canvas canvas, LensMotion knob) {
  final shade = .15 * (1 - knob.glass);
  if (shade <= .002) return;
  final box = knob.outline.shift(const Offset(0, 1)),
      paint = Paint()
        ..color = Color.from(alpha: shade, red: 0, green: 0, blue: 0)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
  // In a browser as a rounded box, for whose blur Skia has a shader of its own.
  Squircle.own
      ? canvas.drawRRect(Squircle.rounded(box), paint)
      : canvas.drawRSuperellipse(box, paint);
}

// Past its end the thumb gives way: less with each point, never by more than [most], and by the [share] of that its feel lets it.
double _give(
  double x,
  double first,
  double last,
  double ease,
  double most,
  double share,
) {
  final end = x.clamp(first, last), past = x - end;
  return past == 0 ? x : end + share * past / (1 / ease + past.abs() / most);
}

/// The thumb and what it moves on.
class _Track extends StatelessWidget {
  const _Track({
    required this.motion,
    required this.place,
    required this.make,
    required this.brightness,
    required this.painter,
    this.ringed = false,
    this.outline,
  });
  final LensMotion motion;
  final num Function() place;
  final LensRoom Function(Size size) make;
  final Brightness? brightness;
  final CustomPainter Function(double dark, double strong) painter;
  // Whether the keyboard is on the knob.
  final bool ringed;
  // What the ring lies round where there is no knob.
  final Path Function(Size size, {required bool round})? outline;

  @override
  Widget build(BuildContext context) {
    final outline = this.outline;
    return LensPlaces(
      motion: motion,
      place: place,
      make: make,
      child: TonesChange(
        brightness: brightness,
        builder: (context, dark, strong) => CustomPaint(
          painter: painter(dark, strong),
          child: Ring.along(
            shown: ringed,
            outline: (size, {required round}) => motion.room == null
                ? null
                : outline?.call(size, round: round) ??
                      Squircle.path(motion.outline),
            follows: motion,
            child: outline != null
                ? const SizedBox.expand()
                : LensPane(
                    motion: motion,
                    fill: const Color(0xffffffff),
                    dark: dark,
                    dpr: MediaQuery.devicePixelRatioOf(context),
                    look: lookOf(context, GlassKind.regular, brightness),
                  ),
          ),
        ),
      ),
    );
  }
}

/// A finger on [child] moves the thumb.
class _Pulled extends StatelessWidget {
  const _Pulled({
    super.key,
    required this.pull,
    this.keeps = false,
    required this.child,
  });
  final void Function(LensPull pull)? pull;

  /// Whether a finger beside the thumb doesn't take the page back, so that one who misses a knob doesn't lose the page.
  final bool keeps;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final pull = this.pull;
    return RawGestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      gestures: {
        if (pull != null)
          LensPull: GestureRecognizerFactoryWithHandlers<LensPull>(
            () => LensPull(debugOwner: this),
            pull,
          ),
      },
      child: Listener(
        onPointerDown: keeps && pull != null
            ? (event) => keptFinger = event.pointer
            : null,
        child: child,
      ),
    );
  }
}

/// Turns one thing on or off. Its thumb rises into a clear lens under a finger and can be pulled over. On a Mac it is drawn as a Mac's: in the
/// page's accent, its knob turning to glass where it is.
///
/// Say what it turns with [semanticLabel], or put it beside words in a [MergeSemantics]. Needs a [GlassScope] above it.
///
/// ```dart
/// GlassSwitch(value: warm, onChanged: (on) => setState(() => warm = on), semanticLabel: 'Warm light')
/// ```
class GlassSwitch extends StatefulWidget {
  /// Creates a switch.
  const GlassSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.color,
    this.brightness,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  });

  /// Whether it is on.
  final bool value;

  /// Called when it is turned, by a finger, a key or a screen reader. It is faint and doesn't answer when null. Unless [value] follows, the thumb goes back.
  final ValueChanged<bool>? onChanged;

  /// The colour of the track where it is on; when null, a green, and on a Mac the page's accent, as a Mac's switch is.
  final Color? color;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// How large it looks. A finger finds it a little above and below, too. With a Mac's sizes ([GlassDevice]) it is 54 by 24.
  static const Size size = Size(63, _bar);

  // From one of its places to the other.
  static const _pitch = 22.0;

  @override
  State<GlassSwitch> createState() => _GlassSwitchState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('value', value: value, ifTrue: 'on', ifFalse: 'off'))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      )
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}

class _GlassSwitchState extends State<GlassSwitch>
    with TickerProviderStateMixin {
  late final _motion = LensMotion(this);
  late final _color = AnimationController(
    vsync: this,
    value: widget.value ? 1 : 0,
    duration: _ms(_comes + _comesOver),
    reverseDuration: _ms(_goes + _goesOver),
    animationBehavior: AnimationBehavior.preserve,
  );
  late bool _coming =
      widget.value; // how the colour changes until it has settled
  late bool _on = widget.value;
  double? _base, _from; // the thumb is held: where it was, and the finger
  double? _far; // a pull has begun: from where the finger has to go over to turn the switch
  bool _turned = false;
  // A mouse that went down on it is beside it now, seen from its place. A finger is never let go of.
  bool _beside = false;
  final _place = GlobalKey();
  LensPull? _pull;
  // Drawn as a Mac's, which a pull turns as it passes the middle.
  bool _mac = false;

  // A pull begins this many points from the touch, and turns the switch this many further.
  static const _slack = 10.0, _over = 16.0;

  // How many milliseconds the colour takes to come and to go at one point of the track, and how much later it is at the far end.
  static const _comes = 400, _comesOver = 45, _goes = 250, _goesOver = 20;
  static const _comesBy = Cubic(.21, .05, .4, .79),
      _goesBy = Cubic(.1, .05, .58, 1);
  static Duration _ms(int all) => Duration(milliseconds: all);

  // How much of the colour there is a share of the track away from where the thumb is when off. It comes from there and goes from the other end.
  double _colored(double share) {
    if (!_color.isAnimating) return _color.value;
    return _coming
        ? _comesBy.transform(
            ((_color.value * (_comes + _comesOver) - _comesOver * share) /
                    _comes)
                .clamp(0, 1),
          )
        : 1 -
              _goesBy.transform(
                (((1 - _color.value) * (_goes + _goesOver) -
                            _goesOver * (1 - share)) /
                        _goes)
                    .clamp(0, 1),
              );
  }

  @override
  void didUpdateWidget(GlassSwitch old) {
    super.didUpdateWidget(old);
    if (widget.onChanged == null) _cancel();
    if (widget.value != _on && _base == null) _turn(widget.value);
  }

  @override
  void dispose() {
    _motion.dispose();
    _color.dispose();
    super.dispose();
  }

  void _turn(bool on) {
    _on = on;
    if (!_color.isAnimating) _coming = on;
    if (Moves.of(context) == Moves.none) {
      _color.value = on ? 1 : 0;
    } else {
      on ? _color.forward() : _color.reverse();
    }
    final room = _motion.room;
    if (_base == null && room != null) _motion.go(room.middle(on ? 1 : 0));
  }

  // A finger feels that it has turned it.
  void _tick() => RawHaptics.of(context).thresholdCrossed?.call();

  // The app has had its say by the next frame.
  void _tell() {
    if (_on != widget.value) widget.onChanged?.call(_on);
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted && _base == null && _on != widget.value) _turn(widget.value);
    });
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  // Which way the other side is: 1 to the right.
  int get _other => _on == _motion.room!.rtl ? 1 : -1;

  void _down(Offset at) {
    _base = _motion.room!.middle(_on ? 1 : 0);
    _from = at.dx;
    _far = null;
    _turned = false;
    _beside = false;
    _motion.lift();
  }

  void _move(Offset at) {
    final room = _motion.room!, base = _base;
    if (base == null) return;
    final box = _place.currentContext?.findRenderObject();
    _beside =
        _pull?.kind == PointerDeviceKind.mouse &&
        box is RenderBox &&
        !box.size.contains(at);
    final x = base + at.dx - _from!,
        first = room.middle(room.rtl ? 1 : 0),
        last = room.middle(room.rtl ? 0 : 1);
    if (x != base) {
      _motion.follow(
        room.feel.flat
            ? x.clamp(first, last)
            : _give(x, first, last, .59, 12, room.feel.give),
      );
    }
    if (_mac) {
      // A Mac's turns as the knob passes the middle of its way, either way, and is let go as it is then.
      final on = (x - (first + last) / 2) * (room.rtl ? -1 : 1) > 0;
      if (on != _on) {
        _turned = true;
        _turn(on);
        _tick();
      }
      return;
    }
    final far = _far;
    if (far == null) {
      if ((at.dx - _from!).abs() >= _slack) _far = at.dx;
    } else if (_turned && (at.dx - far) * _other < 0) {
      // Turned once, it counts from where the finger was furthest that way.
      _far = at.dx;
    } else if ((at.dx - far) * _other >= _over) {
      _turned = true;
      _far = at.dx;
      _turn(!_on);
      _tick();
    }
  }

  void _up(double speed) {
    if (_base == null) return;
    _base = null;
    if (_mac) {
      // A press that hasn't pulled the knob over turns a Mac's, however the hand moved on it (AppKit's, macOS 27.3); a pull leaves it on the
      // side it is let go on, and a press let go beside it leaves it as it was.
      final click = !_turned && !_beside;
      if (click) _tick();
      _turn(click ? !_on : _on);
    } else {
      // Where it wasn't pulled over, any touch turns it.
      if (!_turned) _tick();
      _turn(_turned ? _on : !_on);
    }
    _motion.drop();
    _tell();
  }

  void _cancel() {
    if (_base == null) return;
    _base = null;
    _turn(widget.value);
    _motion.drop();
  }

  @override
  Widget build(BuildContext context) {
    final change = widget.onChanged,
        rtl = Directionality.of(context) == TextDirection.rtl,
        moves = Moves.of(context),
        form = _Form.toggle(context);
    _mac = form.mac;
    // On a column of glass the track is darker when off (OnGlass).
    final off = OnGlass.of(context)
        ? OnGlass.offTrack
        : form.mac
        ? _macOff
        : _off;
    return RawButton(
      reach: ownReach,
      role: RawButtonRole.toggleSwitch,
      checked: widget.value,
      onPressed: change == null ? null : () => change(!widget.value),
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      semanticLabel: widget.semanticLabel,
      // Its motion repaints only itself: the page around it, which glass elsewhere sees, stays as it is.
      builder: (context, states, _) => Scaled(
        by: Sizes.of(context).track.toggle,
        child: RepaintBoundary(
          child: _Pulled(
            key: _place,
            pull: change == null
                ? null
                : (r) => (_pull = r)
                    ..leaves = false
                    ..onDown = _down
                    ..onMove = _move
                    ..onUp = _up
                    ..onCancel = _cancel,
            child: RawTapTargetPadding(
              // A form's small one is as large to click as any control.
              minSize: form.row
                  ? RawTapTargets.of(context).sizeOn() / form.by
                  : null,
              child: Faint(
                off: change == null,
                child: Ring(
                  shown: states.contains(WidgetState.focused),
                  child: SizedBox.fromSize(
                    size: GlassSwitch.size,
                    child: _Track(
                      motion: _motion,
                      place: () => _on ? 1 : 0,
                      make: (size) => LensRoom(
                        size: size,
                        rest: form.switchKnob,
                        margin: GlassSwitch.size.width / 2 - form.switchWay,
                        pitch: form.switchWay,
                        count: 2,
                        feel: _choose(
                          moves,
                          form.switchFeel,
                          _switchCalm,
                          pageStyle(context),
                        ),
                        rtl: rtl,
                      ),
                      brightness: widget.brightness,
                      painter: (dark, strong) => _SwitchTrack(
                        on: _colored,
                        change: _color,
                        rtl: rtl,
                        off: off.at(dark, strong),
                        // A Mac's is in the page's accent, an iPhone's green.
                        color: widget.color != null
                            ? controlTint(context, widget.color!)
                            : calmAt(context)
                            ? calmSwitch.at(dark, strong)
                            : form.mac
                            ? controlTone(context, dark, strong)
                            : _green.at(dark, strong),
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
  }
}

// What is painted where a switch is off and on, and where a slider is done.
const _off = Tones(
  Color.fromRGBO(58, 58, 65, .296),
  Color.fromRGBO(235, 235, 245, .291),
  Color.fromRGBO(60, 60, 67, .698),
  Color.fromRGBO(235, 235, 245, .548),
);
const _green = Tones(
  Color(0xff34c759),
  Color(0xff30d158),
  Color(0xff008932),
  Color(0xff4ad968),
);
// A Mac's: its switch off, as its slider's line, and the dots of a slider's steps; with more contrast an iPhone's.
const _macOff = Tones(
  Color.fromRGBO(0, 0, 0, .098),
  Color.fromRGBO(255, 255, 255, .098),
  Color.fromRGBO(60, 60, 67, .698),
  Color.fromRGBO(235, 235, 245, .548),
);
// The names under a Mac's marks, and the line up to the knob where the slider is off.
const _macName = Tones(
  Color.fromRGBO(0, 0, 0, .85),
  Color.fromRGBO(255, 255, 255, .85),
  Color(0xFF000000),
  Color(0xFFFFFFFF),
);
const _macNone = Tones(
  Color(0x1FFFFFFF),
  Color(0x0DFFFFFF),
  Color(0x1FFFFFFF),
  Color(0x0DFFFFFF),
);
// A mark on an iPhone.
const _dotTone = Tones(
  Color.fromRGBO(60, 60, 67, .2925),
  Color.fromRGBO(235, 235, 245, .237),
  Color(0xB33C3C43),
  Color(0x8CEBEBF5),
);
const _macDotTone = Tones(
  Color.fromRGBO(0, 0, 0, .26),
  Color.fromRGBO(255, 255, 255, .25),
  Color(0xB33C3C43),
  Color(0x8CEBEBF5),
);

class _SwitchTrack extends CustomPainter {
  _SwitchTrack({
    required this.on,
    required this.change,
    required this.rtl,
    required this.off,
    required this.color,
  }) : super(repaint: change);
  final double Function(double share) on;
  final Animation<double> change;
  final bool rtl;
  final Color off, color;

  // Each lies over the page by its share.
  Color _at(double share) {
    final on = this.on(share),
        a = off.a * (1 - on),
        b = color.a * on,
        all = math.max(a + b, 1e-6);
    return Color.from(
      alpha: math.min(all, 1),
      red: (off.r * a + color.r * b) / all,
      green: (off.g * a + color.g * b) / all,
      blue: (off.b * a + color.b * b) / all,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint(), box = Offset.zero & size;
    if (change.isAnimating) {
      const steps = 6;
      paint.shader = GlassLinearGradient(
        begin: rtl ? Alignment.centerRight : Alignment.centerLeft,
        end: rtl ? Alignment.centerLeft : Alignment.centerRight,
        colors: [for (var i = 0; i <= steps; i++) _at(i / steps)],
      ).createShader(box);
    } else {
      paint.color = _at(0);
    }
    Squircle.draw(
      canvas,
      RSuperellipse.fromRectAndRadius(box, Radius.circular(size.height / 2)),
      paint,
    );
  }

  @override
  bool shouldRepaint(_SwitchTrack old) =>
      old.change != change ||
      old.rtl != rtl ||
      old.off != off ||
      old.color != color;
}

/// A mark under the line of a [GlassSlider] or a [GlassRangeSlider], at one of its values.
///
/// Marks without a [label] are the only values a finger can choose, and each draws the knob to it. Where one of them has a label, the knob rests
/// anywhere, and every mark catches it close by. A finger feels each mark the knob comes to.
@immutable
class GlassSliderTick {
  /// Creates a mark at [value].
  const GlassSliderTick(this.value, {this.label});

  /// Where it is, from the slider's min to its max.
  final double value;

  /// Its name: what a screen reader says at [value]. A Mac writes it under the mark, where there is room between the names; an iPhone
  /// doesn't show it, so say there what the slider sets in words of your own.
  final String? label;

  @override
  bool operator ==(Object other) =>
      other is GlassSliderTick && other.value == value && other.label == label;

  @override
  int get hashCode => Object.hash(value, label);

  @override
  String toString() =>
      'GlassSliderTick($value${label == null ? '' : ', label: $label'})';
}

/// Sets a value along a line. Its knob rises into a clear lens under a finger, runs on when it is thrown, and pulls the line after it past either end.
/// On a Mac it is drawn as a Mac's: a smaller knob, which turns to glass where it is, on a line as high as an iPhone's.
///
/// A finger takes it by the knob; on a desktop a click anywhere on the line fetches it. It is as wide as it may be, or as high, where it stands
/// upright ([axis]). Say what it sets with [semanticLabel]. Needs a [GlassScope] above it.
///
/// The knob rests anywhere, only on each [step], or where [ticks] allow it. The colour runs from the line's start, or from a [neutralValue].
///
/// ```dart
/// GlassSlider(value: volume, onChanged: (v) => setState(() => volume = v), semanticLabel: 'Volume')
/// ```
class GlassSlider extends StatefulWidget {
  /// Creates a slider.
  const GlassSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.onChangeStart,
    this.onChangeEnd,
    this.min = 0,
    this.max = 1,
    this.minIcon,
    this.maxIcon,
    this.step,
    this.altStep,
    this.ticks,
    this.neutralValue,
    this.showThumb = true,
    this.axis = Axis.horizontal,
    this.color,
    this.brightness,
    this.semanticLabel,
    this.semanticFormatterCallback,
    this.focusNode,
    this.autofocus = false,
  }) : assert(min < max),
       assert(value >= min && value <= max),
       assert(step == null || step > 0),
       assert(altStep == null || altStep > 0),
       assert(
         neutralValue == null || neutralValue >= min && neutralValue <= max,
       );

  /// Where the knob is, from [min] to [max].
  final double value;

  /// Called while the knob is pulled, and once more with where it will rest; also for keys and screen readers. It is faint and doesn't answer when
  /// null. Unless [value] follows, the knob goes back.
  final ValueChanged<double>? onChanged;

  /// Called with the value when the knob is touched, and when it is let go.
  final ValueChanged<double>? onChangeStart, onChangeEnd;

  /// The values at the two ends.
  final double min, max;

  /// What stands before the line and after it, such as a quiet and a loud speaker; none when null. An [Icon] is as large as the page's words and in
  /// their colour. They say which way the value goes: a tap on them does nothing, and a screen reader hears [semanticLabel] instead. The line is
  /// shorter by them. Where it stands upright [maxIcon] is over it and [minIcon] under it.
  final Widget? minIcon, maxIcon;

  /// How far an arrow key goes on a Mac while Option is held, finer or larger than [step]: 1 where the step is 10, say. The knob then rests between
  /// two steps. An arrow with Option does nothing when null, where only [ticks] without a name can be chosen, and in an app that isn't on a Mac.
  final double? altStep;

  /// How far the values the knob can rest on are apart, from [min] on; it rests anywhere when null. It jumps from one to the next under a finger,
  /// and an arrow key or a screen reader goes by one; by a twentieth of the way when null. Where the last step falls short of [max], the line ends
  /// at that step. A Mac shows a dot under the line for each, an iPhone only for [ticks].
  final double? step;

  /// Marks under the line; none when null. With a [step] they only show, else they say where the knob can rest ([GlassSliderTick]).
  final List<GlassSliderTick>? ticks;

  /// The value from which the line is coloured to the knob, on either side of it, such as 0 from -1 to 1; from the line's start when null.
  final double? neutralValue;

  /// Whether it has a knob. Without one the line is a little higher, gets higher still under a finger, and is pulled from anywhere on it, as far as the
  /// finger goes: for a volume or a place in a song. It shows its [ticks] only on a Mac then.
  final bool showThumb;

  /// Which way the line runs. Upright, as a Mac's for a volume or a balance, it has [max] at the top in every language, its marks beside it at the
  /// end of the line of text, and the arrow up raises it; give it a height, as with a [SizedBox]. It shows no names of its [ticks] then. An iPhone
  /// and an iPad have no upright one of their own: there it is the same one turned.
  final Axis axis;

  /// The colour of the line up to the knob; the page's accent when null.
  final Color? color;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// How a screen reader says a value; as a share of the way in percent when null.
  final String Function(double value)? semanticFormatterCallback;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  @override
  State<GlassSlider> createState() => _GlassSliderState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      )
      ..add(DoubleProperty('min', min, defaultValue: 0))
      ..add(DoubleProperty('max', max, defaultValue: 1))
      ..add(DoubleProperty('step', step, defaultValue: null))
      ..add(DoubleProperty('altStep', altStep, defaultValue: null))
      ..add(IterableProperty('ticks', ticks, defaultValue: null))
      ..add(DoubleProperty('neutralValue', neutralValue, defaultValue: null))
      ..add(FlagProperty('showThumb', value: showThumb, ifFalse: 'no thumb'))
      ..add(EnumProperty('axis', axis, defaultValue: Axis.horizontal))
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}

// Whether a click with a mouse beside the knob fetches it: on a desktop and where the parts have a Mac's sizes. On an iPad, as on an iPhone, only
// the knob is taken.
bool _fetches(BuildContext context) =>
    presentsAsDesktop(context) || macSizesAt(context);

class _GlassSliderState extends State<GlassSlider>
    with TickerProviderStateMixin {
  late final _motion = LensMotion(this);
  // Keep the finger on the line when a picture comes or goes beside it.
  final _track = GlobalKey();
  late _Stops _stops = _places();
  late double _value = widget.value;
  double? _base, _from; // the knob is held: its share there, and the finger
  double _way = 0; // the share the finger has it at
  bool _mouse = false; // what came down last is one
  bool _fetched = false; // a mouse has fetched it
  double _aside = 0; // how far past the middle of the knob a Mac's mouse has it
  final _line = ValueNotifier(
    false,
  ); // whether the finger has pulled the line along
  late _Form _form; // how it is drawn, as it was last built

  // The knob moves once the finger has gone this far, in points. Thrown, it runs on for this many seconds of its speed, if it is this fast.
  static const _slack = 10.0, _run = .083, _fast = 100.0;

  _Stops _places() => _Stops(widget.min, widget.max, widget.step, widget.ticks);
  double get _share => _stops.place(_value);

  @override
  void didUpdateWidget(GlassSlider old) {
    super.didUpdateWidget(old);
    final was = _share;
    _stops = _places();
    if (widget.onChanged == null && _base != null) {
      _base = null;
      _motion.drop();
    }
    if (_base == null) _follow(was);
  }

  // From one share of the way to where the app has it.
  void _follow(double was) {
    _value = widget.value;
    final share = _share, room = _motion.room;
    if ((share - was).abs() < 1e-9) return;
    if (room != null) _motion.put(room.middle(share));
  }

  @override
  void dispose() {
    _motion.dispose();
    _line.dispose();
    super.dispose();
  }

  // On the knob, or a little past its edge.
  bool _hits(Offset at) =>
      (_along(at) - _along(_motion.rect.center)).abs() <=
      _form.sliderKnob.width / 2 + 6;

  bool get _upright => widget.axis == Axis.vertical;
  double _along(Offset at) => _upright ? at.dy : at.dx;

  // The share of the way where the middle of the knob is at [x]; less than 0 and more than 1 past the ends.
  double _shareAt(double x) {
    final room = _motion.room!, first = room.middle(0);
    return (x - first) / (room.middle(1) - first);
  }

  void _down(Offset at) {
    _way = _share;
    setState(() => _base = _way);
    _from = _along(at);
    _line.value = false;
    _motion.lift();
    widget.onChangeStart?.call(_value);
    _fetched = widget.showThumb ? !_hits(at) : _mouse && _fetches(context);
    if (_fetched) {
      _way = _shareAt(_along(at)).clamp(0, 1);
      _motion.fetch(_motion.room!.middle(_stops.knob(_way)));
      _put(_stops.rest(_way)!);
    }
    _aside = _fetched ? 0 : _along(at) - _motion.room!.middle(_way);
  }

  // On a Mac the knob goes with a mouse point for point from the first, and stays where it is let go of, however fast (AppKit's, macOS 27.3).
  // A finger has it once it has gone 10 points, and throws it.
  bool get _exact => _mouse && _fetches(context);

  void _move(Offset at) {
    final room = _motion.room!, base = _base;
    if (base == null) return;
    final way = _along(at) - _from!, past = way.abs() - (_exact ? 0 : _slack);
    if (!_fetched && past <= 0 && _way == base) return;
    // The line's whole length is the whole way of the finger.
    _way = _fetched || _exact
        ? _shareAt(_along(at) - _aside)
        : base +
              way.sign *
                  math.max(past, 0) /
                  room.lengthOf(room.size) *
                  (room.rtl ? -1 : 1);
    if (_way != _way.clamp(0.0, 1.0)) _line.value = true;
    _motion.follow(
      _give(
        room.middle(_stops.knob(_way)),
        room.middle(room.rtl ? 1 : 0),
        room.middle(room.rtl ? 0 : 1),
        .47,
        17.5,
        room.feel.give,
      ),
    );
    _put(_stops.rest(_way)!);
  }

  // The finger has it on [value] now, and feels a mark there or an end of the line.
  void _put(double value) {
    if (value == _value) return;
    _value = value;
    if (_stops.felt(value)) RawHaptics.of(context).selectionChanged?.call();
    widget.onChanged?.call(value);
  }

  void _up(double speed) {
    if (_base == null) return;
    final room = _motion.room!,
        fast = _way == _base || _exact ? 0.0 : speed * (room.rtl ? -1 : 1),
        at = _way.clamp(0.0, 1.0);
    if (at == 0 && fast <= 0 || at == 1 && fast >= 0) {
      _line.value
          ? _motion.call(room.middle(_share))
          : _motion.go(room.middle(_share));
    } else if (fast.abs() > _fast) {
      final way = fast * _run / room.lengthOf(room.size),
          to = _stops.rest(at + way)!,
          free = to == _stops.valueAt(at + way);
      if (to != _value) {
        _value = to;
        widget.onChanged?.call(to);
      }
      _motion.go(
        room.middle(_share),
        speed:
            _rate *
            _throw(_stops.knob(at), _share, way, free: free) *
            room.pitch *
            (room.rtl ? -1 : 1),
      );
    } else {
      _motion.go(room.middle(_share));
    }
    _end();
  }

  void _cancel() {
    if (_base == null) return;
    _motion.go(_motion.room!.middle(_share));
    _end();
  }

  void _end() {
    setState(() => _base = null);
    _motion.drop();
    widget.onChangeEnd?.call(_value);
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted && _base == null) _follow(_share);
    });
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  // Near an end a page key and an arrow can ask for the same value. Only the arrow stops at a named mark on the way.
  double _key(double value) {
    if (_form.mac && _stops.step == null && !_stops.only) {
      final keys = HardwareKeyboard.instance;
      if (value == widget.max &&
              keys.isLogicalKeyPressed(LogicalKeyboardKey.pageUp) ||
          value == widget.min &&
              keys.isLogicalKeyPressed(LogicalKeyboardKey.pageDown)) {
        return value;
      }
    }
    return _stops.key(widget.value, value);
  }

  // An arrow with Option, on a Mac: by a step of its own, past the places the others go by.
  KeyEventResult _altKey(FocusNode node, KeyEvent event) {
    final by = widget.altStep, keys = HardwareKeyboard.instance;
    if (by == null ||
        _stops.only ||
        !keys.isAltPressed ||
        keys.isControlPressed ||
        keys.isMetaPressed ||
        keys.isShiftPressed ||
        RawPlatformScope.of(context) != TargetPlatform.macOS) {
      return KeyEventResult.ignored;
    }
    final rtl = !_upright && Directionality.of(context) == TextDirection.rtl;
    final way = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowUp => 1,
      LogicalKeyboardKey.arrowDown => -1,
      LogicalKeyboardKey.arrowRight => rtl ? -1 : 1,
      LogicalKeyboardKey.arrowLeft => rtl ? 1 : -1,
      _ => 0,
    };
    if (way == 0) return KeyEventResult.ignored;
    final was = widget.value,
        next = (was + way * by).clamp(_stops.min, _stops.max);
    if (next != was) {
      widget.onChangeStart?.call(was);
      widget.onChanged?.call(next);
      widget.onChangeEnd?.call(next);
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onChanged != null,
        bare = !widget.showThumb,
        rtl = Directionality.of(context) == TextDirection.rtl,
        moves = Moves.of(context),
        fetches = _fetches(context),
        form = _form = _Form.slider(context);
    LensRoom make(Size size) {
      // Without its knob an iPhone's line is coloured up to the value's share of all of it, a Mac's up to where the knob would be.
      final inset = bare && !form.mac ? 0.0 : form.sliderKnob.width / 2,
          length = _upright ? size.height : size.width,
          pitch = math.max(length - 2 * inset, 1.0);
      return LensRoom(
        size: size,
        rest: _upright ? form.sliderKnob.flipped : form.sliderKnob,
        margin: inset - pitch / 2,
        pitch: pitch,
        count: 2,
        feel: _choose(
          moves,
          bare && !form.mac ? _bareFeel : form.sliderFeel,
          _sliderCalm,
          pageStyle(context),
        ),
        // Upright, its smallest value is at the foot.
        rtl: _upright || rtl,
        axis: widget.axis,
      );
    }

    // [on] goes to 0 on a Mac as it goes off.
    Widget track(bool ringed, double on) => _Track(
      motion: _motion,
      place: () => _share,
      make: make,
      brightness: widget.brightness,
      // The filled track greys under what is presented, as UIKit's does, whatever its colour.
      painter: (dark, strong) => _SliderTrack(
        motion: _motion,
        pulled: _line,
        dark: dark,
        color: form.fill(
          _filled(context, widget.color, dark, strong),
          dark,
          strong,
          on,
        ),
        bare: bare,
        swells: bare && !form.mac,
        mirrored: rtl,
        high: form.line,
        neutral: switch (widget.neutralValue) {
          null => null,
          final value => _stops.of(value),
        },
        dots: form.dots(_stops, dark, strong, knob: !bare, on: on),
      ),
      ringed: ringed,
      outline: bare
          ? (size, {required round}) {
              final high = _SliderTrack.highOf(
                _motion,
                form.line,
                swells: !form.mac,
              );
              final line = Rect.fromCenter(
                center: size.center(Offset.zero),
                width: _upright ? high : size.width,
                height: _upright ? size.height : high,
                // A ring that would lie inside has no room in so low a line.
              ).inflate(round ? 0 : 4);
              return Path()..addRRect(
                RRect.fromRectAndRadius(
                  line,
                  Radius.circular(line.shortestSide / 2),
                ),
              );
            }
          : null,
    );

    final slider = _Pulled(
      keeps: true,
      pull: !enabled
          ? null
          : (r) => r
              // A finger on the knob has it, wherever it goes: pulled up quickly, the page stays (Apple's, iOS 27.2). Beside the knob it scrolls.
              ..atOnce = !bare
              ..leaves = false
              ..axis = widget.axis
              ..rest = _rests
              ..reach = ((event) {
                _mouse = event.kind == PointerDeviceKind.mouse;
                return _base == null &&
                    (bare || _mouse && fetches || _hits(event.localPosition));
              })
              ..onDown = _down
              ..onMove = _move
              ..onUp = _up
              ..onCancel = _cancel,
      child: RawValueHandle(
        value: widget.value,
        min: widget.min,
        max: widget.max,
        axis: widget.axis,
        step: _stops.by,
        // AppKit's goes to an end, beside marks too.
        pageStep: form.mac ? widget.max - widget.min : null,
        clampValue: _key,
        onChanged: widget.onChanged,
        onChangeStart: widget.onChangeStart,
        onChangeEnd: widget.onChangeEnd,
        dragging: _base != null,
        semanticLabel: widget.semanticLabel,
        semanticFormatterCallback: _stops.says(
          context,
          widget.semanticFormatterCallback,
        ),
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        onKeyEvent: _altKey,
        mouseCursor: MouseCursor.defer,
        minimumSize: Size.zero,
        // Its motion repaints only itself: the page around it, which glass elsewhere sees, stays as it is.
        builder: (context, states) => RepaintBoundary(
          child: RawTapTargetPadding(
            child: _Off(
              off: !enabled,
              mac: form.mac,
              builder: (on) {
                // Without a knob to take, a finger finds the line as high as Apple asks for.
                final across = bare && !form.mac ? 44.0 : _bar;
                return SizedBox(
                  width: _upright ? across : double.infinity,
                  height: _upright ? double.infinity : across,
                  child: track(states.contains(WidgetState.focused), on),
                );
              },
            ),
          ),
        ),
      ),
    );
    final line = Scaled(
      key: _track,
      by: Sizes.of(context).track.slider,
      child: Grip(
        // Without a knob the line is taken from anywhere, where a click doesn't fetch it.
        knob: enabled ? (at) => bare ? !fetches : _hits(at) : null,
        held: _base != null,
        fetches: fetches,
        child: slider,
      ),
    );
    _Ends ends(Widget child, double foot) => _Ends(
      axis: widget.axis,
      least: widget.minIcon,
      most: widget.maxIcon,
      off: !enabled,
      foot: foot,
      brightness: widget.brightness,
      child: child,
    );
    return _upright
        ? ends(line, 0)
        : _Named(
            form: form,
            stops: _stops,
            off: !enabled,
            brightness: widget.brightness,
            beside: ends,
            child: line,
          );
  }
}

// A slider between the pictures at its ends, in the middle of its line: [foot] of its height are under that, for the names of its marks.
class _Ends extends StatelessWidget {
  const _Ends({
    required this.axis,
    required this.least,
    required this.most,
    required this.off,
    required this.foot,
    required this.brightness,
    required this.child,
  });
  final Axis axis;
  final Widget? least, most;
  final bool off;
  final double foot;
  final Brightness? brightness;
  final Widget child;

  // Between a picture and the line (Apple's, iOS 27.2).
  static const _gap = 8.0;

  @override
  Widget build(BuildContext context) {
    final least = this.least, most = this.most;
    if (least == null && most == null) return child;
    final upright = axis == Axis.vertical;
    Widget end(Widget picture) => Padding(
      padding: EdgeInsets.only(bottom: foot),
      child: ExcludeSemantics(
        child: TonesChange(
          brightness: brightness,
          builder: (context, dark, strong) {
            final ink = pageInk(context).at(dark, strong);
            return Faint(
              off: off,
              child: IconTheme.merge(
                data: IconThemeData(
                  size: Sizes.of(context).body,
                  color: ink,
                  applyTextScaling: true,
                ),
                child: DefaultTextStyle.merge(
                  style: TextStyle(
                    fontSize: Sizes.of(context).body,
                    color: ink,
                    decoration: TextDecoration.none,
                  ),
                  child: picture,
                ),
              ),
            );
          },
        ),
      ),
    );
    final first = upright ? most : least, last = upright ? least : most;
    return Flex(
      direction: axis,
      spacing: _gap,
      children: [
        if (first != null) end(first),
        Expanded(child: child),
        if (last != null) end(last),
      ],
    );
  }
}

// What can't be used: an iPhone's slider is fainter as a whole, a Mac's keeps its knob and its line, and loses its colour as [on] goes to 0.
class _Off extends StatelessWidget {
  const _Off({required this.off, required this.mac, required this.builder});
  final bool off, mac;
  final Widget Function(double on) builder;

  @override
  Widget build(BuildContext context) => mac
      ? Eased(
          to: off ? 0 : 1,
          seconds: Moves.of(context) == Moves.none ? 0 : GlassChange.duration,
          curve: Curves.easeInOut,
          builder: (context, on, _) => builder(on),
        )
      : Faint(off: off, child: builder(1));
}

// A slider and, on a Mac, the names of its marks under them.
class _Named extends StatelessWidget {
  const _Named({
    required this.form,
    required this.stops,
    required this.off,
    required this.brightness,
    this.beside = _alone,
    required this.child,
  });
  final _Form form;
  final _Stops stops;
  final bool off;
  final Brightness? brightness;

  // Puts what stands at its ends beside it, given how high the names are.
  final Widget Function(Widget child, double foot) beside;
  final Widget child;

  static Widget _alone(Widget child, double foot) => child;

  @override
  Widget build(BuildContext context) {
    if (!form.mac || stops.ticks.every((e) => e.label == null)) {
      return beside(child, 0);
    }
    final scaler = MediaQuery.textScalerOf(context),
        high = _Names.highAt(scaler);
    final named = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        child,
        // A screen reader hears the name of the mark the knob is on as the slider's value.
        ExcludeSemantics(
          child: TonesChange(
            brightness: brightness,
            builder: (context, dark, strong) {
              final names = _Names(
                stops: stops,
                style: DefaultTextStyle.of(context).style.merge(
                  TextStyle(
                    fontSize: _Names.size,
                    height: _Names.line,
                    leadingDistribution: TextLeadingDistribution.even,
                    color: _macName
                        .at(dark, strong)
                        .withValues(alpha: off ? .255 : null),
                    decoration: TextDecoration.none,
                  ),
                ),
                scaler: scaler,
                direction: Directionality.of(context),
              );
              return SizedBox(
                height: high,
                child: CustomPaint(painter: names),
              );
            },
          ),
        ),
      ],
    );
    return beside(named, high);
  }
}

// The names as Apple's: as far along the line as their marks, the first flush with its start, one in the middle under its mark, the last flush with
// its end, and each no nearer to the one before it than [_apart]. Apple's run into the last where there isn't room for all; here they are left out.
class _Names extends CustomPainter {
  const _Names({
    required this.stops,
    required this.style,
    required this.scaler,
    required this.direction,
  });
  final _Stops stops;
  final TextStyle style;
  final TextScaler scaler;
  final TextDirection direction;

  static const _apart = 4.0;
  // They start this far inside the slider's room, which is higher than its knob for a pointer.
  static const _up = 1.0;

  TextPainter _words(String name) => TextPainter(
    text: TextSpan(text: name, style: style),
    textScaler: scaler,
    textDirection: direction,
    maxLines: 1,
  )..layout();

  static const size = 10.0, line = 1.3;

  static double highAt(TextScaler scaler) => scaler.scale(size) * line - _up;

  @override
  void paint(Canvas canvas, Size size) {
    final names = [
      for (final (i, e) in stops.ticks.indexed)
        if (e.label case final label?)
          (words: _words(label), share: stops.marks[i]),
    ];
    // How far from the line's start each begins.
    double at(int i) =>
        names[i].share * math.max(size.width - names[i].words.width, 0);
    void draw(int i, double x) => names[i].words.paint(
      canvas,
      Offset(
        direction == TextDirection.rtl
            ? size.width - x - names[i].words.width
            : x,
        0,
      ),
    );

    final last = names.length - 1, end = at(last);
    draw(0, at(0));
    var from = at(0) + names[0].words.width + _apart;
    if (last > 0 && end >= from) {
      draw(last, end);
      for (var i = 1; i < last; i++) {
        final x = math.max(at(i), from), to = x + names[i].words.width + _apart;
        if (to > end) continue;
        draw(i, x);
        from = to;
      }
    }
    for (final name in names) {
      name.words.dispose();
    }
  }

  @override
  bool shouldRepaint(_Names old) =>
      old.stops != stops ||
      old.style != style ||
      old.scaler != scaler ||
      old.direction != direction;
}

class _SliderTrack extends CustomPainter {
  _SliderTrack({
    required this.motion,
    required this.pulled,
    required this.dark,
    required this.color,
    required this.high,
    required this.bare,
    required this.swells,
    required this.mirrored,
    required this.neutral,
    required this.dots,
  }) : super(repaint: motion);
  final LensMotion motion;
  final ValueNotifier<bool> pulled;
  final double dark;
  final Color color;
  final double high; // the line's, in the points it is laid out in
  final bool bare, swells; // it has no knob; it gets higher under a finger
  final bool mirrored; // an upright one's marks are on its left
  final double? neutral;
  final _Dots? dots;

  // Apple's: the track stands 6 high, in light and dark mode, on an iPhone and on a Mac.
  static const _high = 6.0;

  // Without a knob an iPhone's is 7 high, and 15 under a finger.
  static double highOf(
    LensMotion motion,
    double high, {
    required bool swells,
  }) => swells ? 7 + 8 * motion.bend : high;

  @override
  void paint(Canvas canvas, Size size) {
    final room = motion.room;
    if (room == null) return;
    // An upright line is drawn as a lying one on a canvas whose sides have changed places: what is under the line is then beside it.
    final upright = room.axis == Axis.vertical;
    if (upright) {
      canvas.save();
      if (mirrored) {
        canvas
          ..translate(size.width, 0)
          ..scale(-1, 1);
      }
      canvas.transform(_sidesChanged);
      size = size.flipped;
    }
    final inset = math.min(room.middle(0), room.middle(1)),
        x = motion.middle,
        over = pulled.value ? x - x.clamp(inset, size.width - inset) : 0.0,
        high = highOf(motion, this.high, swells: swells);
    // The colour ends at the middle of the knob, and over the last points before an end it runs ahead to the end of the line.
    double end(double x) {
      const near = 8.0;
      final first = math.max(1 - (x - inset) / near, 0),
          last = math.max(1 - (size.width - inset - x) / near, 0);
      return x - inset * math.min(first, 1) + inset * math.min(last, 1);
    }

    _paintLine(
      canvas,
      size,
      room,
      high: high,
      thin: bare ? 1 - .09 * over.abs() / high : 1 / (1 + .09 * over.abs()),
      over: over,
      dark: dark,
      color: color,
      dots: dots,
      fill: (left, right, along) => (
        switch (neutral) {
          null => room.rtl ? right : left,
          final share => along(end(room.middle(share))),
        },
        end(x).clamp(left, right),
      ),
    );
    if (upright) canvas.restore();
    if (!bare) _paintShade(canvas, motion);
  }

  static final _sidesChanged = Float64List.fromList(const [
    0, 1, 0, 0, //
    1, 0, 0, 0, //
    0, 0, 1, 0, //
    0, 0, 0, 1, //
  ]);

  @override
  bool shouldRepaint(_SliderTrack old) =>
      old.motion != motion ||
      old.dark != dark ||
      old.color != color ||
      old.high != high ||
      old.bare != bare ||
      old.swells != swells ||
      old.mirrored != mirrored ||
      old.neutral != neutral ||
      old.dots != dots;
}

/// Sets a span along a line: two knobs of [GlassSlider], each rising into its clear lens under a finger, and the line coloured between them.
///
/// A finger takes a knob; on a desktop a click on the line fetches the nearer one. The knobs don't pass each other, nor come closer than
/// [minGap]. Each knob is a stop for the keyboard and a slider of its own for a screen reader. It is as wide as it may be. Needs a [GlassScope]
/// above it.
///
/// ```dart
/// GlassRangeSlider(
///   values: stay,
///   min: 1,
///   max: 14,
///   onChanged: (v) => setState(() => stay = v),
///   spanLabel: (v) => '${(v.end - v.start).round()} nights',
/// )
/// ```
class GlassRangeSlider extends StatefulWidget {
  /// Creates a range slider.
  const GlassRangeSlider({
    super.key,
    required this.values,
    required this.onChanged,
    this.onChangeStart,
    this.onChangeEnd,
    this.min = 0,
    this.max = 1,
    this.minGap = 0,
    this.step,
    this.ticks,
    this.color,
    this.brightness,
    this.startLabel,
    this.endLabel,
    this.semanticFormatterCallback,
    this.spanLabel,
  }) : assert(min < max),
       assert(minGap >= 0),
       assert(step == null || step > 0);

  /// Where the two knobs are, from [min] to [max].
  final RawRangeValues values;

  /// Called while a knob is pulled, and once more with where it will rest; also for keys and screen readers. It is faint and doesn't answer
  /// when null. Unless [values] follows, the knobs go back.
  final ValueChanged<RawRangeValues>? onChanged;

  /// Called with the values when a knob is touched, and when it is let go.
  final ValueChanged<RawRangeValues>? onChangeStart, onChangeEnd;

  /// The values at the two ends.
  final double min, max;

  /// How close the two values may come. The knobs never come closer than their own width and a little more, so that they always stand
  /// apart; that is the least distance, and [minGap] only keeps them further apart.
  final double minGap;

  /// How far the values a knob can rest on are apart, and how far an arrow key or a screen reader goes at once, as [GlassSlider.step].
  final double? step;

  /// Marks under the line, as [GlassSlider.ticks]; none when null.
  final List<GlassSliderTick>? ticks;

  /// The colour of the line between the knobs; the page's accent when null.
  final Color? color;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// What a screen reader calls the lower and the upper knob; the words of [RawWidgetsLocalizations] when null.
  final String? startLabel, endLabel;

  /// How a screen reader says a value; as a share of the way in percent when null.
  final String Function(double value)? semanticFormatterCallback;

  /// Words above the span while a knob is pulled, such as "3 nights"; none when null.
  final String Function(RawRangeValues values)? spanLabel;

  @override
  State<GlassRangeSlider> createState() => _GlassRangeSliderState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('values', values))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      )
      ..add(DoubleProperty('min', min, defaultValue: 0))
      ..add(DoubleProperty('max', max, defaultValue: 1))
      ..add(DoubleProperty('minGap', minGap, defaultValue: 0))
      ..add(DoubleProperty('step', step, defaultValue: null))
      ..add(IterableProperty('ticks', ticks, defaultValue: null))
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}

class _GlassRangeSliderState extends State<GlassRangeSlider>
    with TickerProviderStateMixin {
  late final _knobs = [LensMotion(this), LensMotion(this)];
  late _Stops _stops = _places();
  late final _at = [widget.values.start, widget.values.end];
  int? _held; // the knob a finger holds
  int _top = 1; // the knob moved last, drawn over the other
  final _ring = ValueNotifier<int?>(null); // the knob the keyboard is on
  double? _base,
      _from; // the held knob's share when it was taken, and the finger
  double _way = 0; // the share the finger has it at
  bool _mouse = false; // what came down last is one
  bool _fetched = false;
  double _aside = 0; // as the slider's
  final _line = ValueNotifier(false);
  late _Form _form; // how it is drawn, as it was last built

  // As the slider's: a knob moves once the finger has gone 10 points; thrown faster than 100 a second, it runs on by .083 s of its speed.
  static const _slack = 10.0, _run = .083, _fast = 100.0;

  _Stops _places() => _Stops(widget.min, widget.max, widget.step, widget.ticks);
  double _share(int i) => _stops.place(_at[i]);
  RawRangeValues get _values => RawRangeValues(_at[0], _at[1]);
  // Knobs stand at least this far apart where they touch, in points.
  static const _apart = 4.0;

  // The least distance of the two, as a share of the way: [GlassRangeSlider.minGap], or the knobs' own width and a little more.
  double get _gap {
    final room = _knobs[0].room,
        touch = room == null
            ? 0.0
            : (_form.sliderKnob.width + _apart) / room.pitch;
    return math.min(
      math.max(widget.minGap / (_stops.max - _stops.min), touch),
      1.0,
    );
  }

  // Where knob [i] is drawn: where its value is, or, where the app has put the two closer than the knobs can stand, apart round their middle.
  double _shown(int i) {
    final a = _share(0), b = _share(1), gap = _gap;
    if (b - a >= gap - 1e-9) return i == 0 ? a : b;
    final mid = ((a + b) / 2).clamp(gap / 2, 1 - gap / 2);
    return i == 0 ? mid - gap / 2 : mid + gap / 2;
  }

  // Where knob [i] may go, as a share of the way.
  (double, double) _bounds(int i) => i == 0
      ? (0.0, math.max(_share(1) - _gap, 0.0))
      : (math.min(_share(0) + _gap, 1.0), 1.0);

  @override
  void didUpdateWidget(GlassRangeSlider old) {
    super.didUpdateWidget(old);
    final was = [_shown(0), _shown(1)];
    _stops = _places();
    if (widget.onChanged == null && _held != null) {
      _knobs[_held!].drop();
      _held = null;
      _base = null;
    }
    if (_held == null) _follow(was);
  }

  // From where they are shown to where the app has them.
  void _follow(List<double> was) {
    _at
      ..[0] = widget.values.start
      ..[1] = widget.values.end;
    for (var i = 0; i < 2; i++) {
      final room = _knobs[i].room, share = _shown(i);
      if (room != null && (share - was[i]).abs() > 1e-9) {
        _knobs[i].put(room.middle(share));
      }
    }
  }

  @override
  void dispose() {
    for (final knob in _knobs) {
      knob.dispose();
    }
    _ring.dispose();
    _line.dispose();
    super.dispose();
  }

  bool _hits(int i, double x) =>
      (x - _knobs[i].rect.center.dx).abs() <= _form.sliderKnob.width / 2 + 6;

  double _shareAt(double x) {
    final room = _knobs[0].room!, first = room.middle(0);
    return (x - first) / (room.middle(1) - first);
  }

  // The knob a pointer at [x] takes: the one it is on, the nearer of both where it is on both, else the nearer.
  int _pick(double x) {
    final a = (x - _knobs[0].rect.center.dx).abs(),
        b = (x - _knobs[1].rect.center.dx).abs();
    if (a == b) return _shareAt(x) < _share(0) ? 0 : 1;
    return a < b ? 0 : 1;
  }

  void _down(Offset at) {
    final i = _pick(at.dx);
    _way = _share(i);
    setState(() {
      _held = i;
      _top = i;
      _base = _way;
    });
    _from = at.dx;
    _line.value = false;
    _knobs[i].lift();
    widget.onChangeStart?.call(_values);
    _fetched = !_hits(i, at.dx);
    if (_fetched) {
      final (lo, hi) = _bounds(i);
      _way = _shareAt(at.dx).clamp(lo, hi);
      _knobs[i].fetch(_knobs[i].room!.middle(_under(i)));
      _put(i, _stops.rest(_way, lo, hi));
    }
    _aside = _fetched ? 0 : at.dx - _knobs[i].room!.middle(_way);
  }

  // As the slider's.
  bool get _exact => _mouse && _fetches(context);

  void _move(Offset at) {
    final i = _held, base = _base;
    if (i == null || base == null) return;
    final knob = _knobs[i],
        room = knob.room!,
        way = at.dx - _from!,
        past = way.abs() - (_exact ? 0 : _slack);
    if (!_fetched && past <= 0 && _way == base) return;
    final share = _way = _fetched || _exact
        ? _shareAt(at.dx - _aside)
        : base +
              way.sign *
                  math.max(past, 0) /
                  room.size.width *
                  (room.rtl ? -1 : 1);
    final (lo, hi) = _bounds(i);
    // Past its own end of the line the knob gives way and pulls the line after it, as a slider's does; at the other knob it stops.
    final out = i == 0 ? share < 0 : share > 1;
    if (out) _line.value = true;
    knob.follow(
      out
          ? _give(
              room.middle(share),
              room.middle(room.rtl ? 1 : 0),
              room.middle(room.rtl ? 0 : 1),
              .47,
              17.5,
              room.feel.give,
            )
          : room.middle(_under(i)),
    );
    _put(i, _stops.rest(share, lo, hi));
  }

  // Where knob [i] is under the finger, between the line's end and the other knob: on a step it can rest on, where there are steps.
  double _under(int i) {
    final (lo, hi) = _bounds(i);
    final at = _way.clamp(lo, hi);
    if (_stops.step == null) return _stops.knob(at).clamp(lo, hi);
    return _stops.of(_stops.rest(at, lo, hi) ?? _at[i]);
  }

  // Knob [i] is on [value] now; null where it can't rest anywhere it may go.
  void _put(int i, double? value) {
    if (value == null || value == _at[i]) return;
    _at[i] = value;
    if (_stops.felt(value)) RawHaptics.of(context).selectionChanged?.call();
    setState(() {});
    widget.onChanged?.call(_values);
  }

  void _up(double speed) {
    final i = _held;
    if (i == null) return;
    final knob = _knobs[i],
        room = knob.room!,
        size = room.size.width,
        fast = _way == _base || _exact ? 0.0 : speed * (room.rtl ? -1 : 1);
    final (lo, hi) = _bounds(i);
    final at = _way.clamp(lo, hi);
    if (at == lo && fast <= 0 || at == hi && fast >= 0) {
      _line.value
          ? knob.call(room.middle(_shown(i)))
          : knob.go(room.middle(_shown(i)));
    } else if (fast.abs() > _fast) {
      // Thrown, it runs on as a slider's knob does, but no further than the other knob.
      final way = fast * _run / size, from = _under(i);
      _put(i, _stops.rest(at + way, lo, hi));
      knob.go(
        room.middle(_shown(i)),
        speed:
            _rate *
            _throw(from, _shown(i), way, free: false) *
            room.pitch *
            (room.rtl ? -1 : 1),
      );
    } else {
      knob.go(room.middle(_shown(i)));
    }
    _end();
  }

  void _cancel() {
    final i = _held;
    if (i == null) return;
    _knobs[i].go(_knobs[i].room!.middle(_shown(i)));
    _end();
  }

  void _end() {
    final i = _held!;
    setState(() {
      _held = null;
      _base = null;
    });
    _knobs[i].drop();
    widget.onChangeEnd?.call(_values);
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted && _held == null) _follow([_shown(0), _shown(1)]);
    });
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  // A knob for the keyboard and for a screen reader, where the knob is.
  Widget _handle(BuildContext context, int i, double width) {
    final enabled = widget.onChanged != null,
        rtl = Directionality.of(context) == TextDirection.rtl;
    final (lo, hi) = _bounds(i);
    final knob = _form.sliderKnob,
        pitch = math.max(width - knob.width, 1.0),
        share = _shown(i),
        left = (rtl ? 1 - share : share) * pitch;
    final words = RawWidgetsLocalizations.of(context);
    return Positioned(
      key: ValueKey(i),
      left: left,
      top: (_bar - knob.height) / 2,
      width: knob.width,
      height: knob.height,
      child: RawValueHandle(
        value: _at[i],
        min: widget.min,
        max: widget.max,
        clampValue: (value) => _stops.key(_at[i], value, lo, hi),
        step: _stops.by,
        pageStep: _form.mac ? widget.max - widget.min : null,
        onChanged: !enabled
            ? null
            : (v) {
                _top = i;
                final room = _knobs[i].room;
                _put(i, v);
                if (room != null) _knobs[i].go(room.middle(_shown(i)));
              },
        dragging: _held == i,
        semanticLabel: i == 0
            ? widget.startLabel ?? words.rangeSliderStartLabel
            : widget.endLabel ?? words.rangeSliderEndLabel,
        semanticFormatterCallback: _stops.says(
          context,
          widget.semanticFormatterCallback,
        ),
        mouseCursor: MouseCursor.defer,
        minimumSize: Size.zero,
        builder: (context, states) {
          final on = states.contains(WidgetState.focused);
          if (on && _ring.value != i) {
            SchedulerBinding.instance.addPostFrameCallback(
              (_) => _ring.value = i,
            );
          } else if (!on && _ring.value == i) {
            SchedulerBinding.instance.addPostFrameCallback(
              (_) => _ring.value == i ? _ring.value = null : null,
            );
          }
          return const SizedBox.expand();
        },
      ),
    );
  }

  // Its motion repaints only itself: the page around it, which glass elsewhere sees, stays as it is.
  @override
  Widget build(BuildContext context) => _Named(
    form: _Form.slider(context),
    stops: _stops,
    off: widget.onChanged == null,
    brightness: widget.brightness,
    child: RepaintBoundary(
      child: Scaled(
        by: Sizes.of(context).track.slider,
        child: Builder(builder: _build),
      ),
    ),
  );

  Widget _build(BuildContext context) {
    final enabled = widget.onChanged != null,
        rtl = Directionality.of(context) == TextDirection.rtl,
        moves = Moves.of(context),
        fetches = _fetches(context),
        label = widget.spanLabel,
        form = _form = _Form.slider(context);
    LensRoom make(Size size) {
      final knob = form.sliderKnob,
          pitch = math.max(size.width - knob.width, 1.0);
      return LensRoom(
        size: size,
        rest: knob,
        margin: (knob.width - pitch) / 2,
        pitch: pitch,
        count: 2,
        feel: _choose(moves, form.sliderFeel, _sliderCalm, pageStyle(context)),
        rtl: rtl,
      );
    }

    Widget knob(int i, double dark) => Positioned.fill(
      child: LensPlaces(
        motion: _knobs[i],
        place: () => _shown(i),
        make: make,
        child: LensPane(
          motion: _knobs[i],
          fill: const Color(0xffffffff),
          dark: dark,
          dpr: MediaQuery.devicePixelRatioOf(context),
        ),
      ),
    );

    return Grip(
      knob: enabled ? (at) => _hits(0, at.dx) || _hits(1, at.dx) : null,
      held: _held != null,
      fetches: fetches,
      child: _Pulled(
        keeps: true,
        pull: !enabled
            ? null
            : (r) => r
                ..atOnce = true
                ..leaves = false
                ..rest = _rests
                ..reach = ((event) {
                  _mouse = event.kind == PointerDeviceKind.mouse;
                  return _held == null &&
                      (_mouse && fetches ||
                          _hits(0, event.localPosition.dx) ||
                          _hits(1, event.localPosition.dx));
                })
                ..onDown = _down
                ..onMove = _move
                ..onUp = _up
                ..onCancel = _cancel,
        // As high as a finger's target, without the tap target's padding, which would merge the two knobs into one for a screen reader.
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: RawTapTargets.of(context).sizeOn().height,
          ),
          child: Center(
            child: _Off(
              off: !enabled,
              mac: form.mac,
              builder: (on) => SizedBox(
                width: double.infinity,
                height: _bar,
                child: LayoutBuilder(
                  builder: (context, box) => TonesChange(
                    brightness: widget.brightness,
                    builder: (context, dark, strong) => Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _RangeTrack(
                              knobs: _knobs,
                              pulled: _line,
                              held: () => _held,
                              dark: dark,
                              color: form.fill(
                                _filled(context, widget.color, dark, strong),
                                dark,
                                strong,
                                on,
                              ),
                              high: form.line,
                              dots: form.dots(_stops, dark, strong, on: on),
                            ),
                          ),
                        ),
                        // The one moved last lies over the other.
                        knob(1 - _top, dark),
                        knob(_top, dark),
                        Positioned.fill(
                          child: IgnorePointer(
                            // On the knob the keyboard is on.
                            child: ValueListenableBuilder(
                              valueListenable: _ring,
                              builder: (context, on, child) => Ring.along(
                                shown: on != null,
                                outline: (size, {required round}) =>
                                    on == null || _knobs[on].room == null
                                    ? null
                                    : Squircle.path(_knobs[on].outline),
                                follows: Listenable.merge(_knobs),
                                child: child,
                              ),
                              child: const SizedBox.expand(),
                            ),
                          ),
                        ),
                        if (label != null)
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: _bar + 6,
                            child: IgnorePointer(
                              child: AnimatedOpacity(
                                opacity: _held == null ? 0 : 1,
                                duration: Duration(
                                  milliseconds: moves == Moves.none ? 0 : 180,
                                ),
                                child: Center(
                                  child: Text(
                                    label(_values),
                                    maxLines: 1,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        _handle(context, 0, box.maxWidth),
                        _handle(context, 1, box.maxWidth),
                      ],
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
}

class _RangeTrack extends CustomPainter {
  _RangeTrack({
    required this.knobs,
    required this.pulled,
    required this.held,
    required this.dark,
    required this.color,
    required this.high,
    this.dots,
  }) : super(repaint: Listenable.merge(knobs));
  final List<LensMotion> knobs;
  final ValueNotifier<bool> pulled;
  final int? Function() held;
  final double dark;
  final Color color;
  // The slider's line and dots: Apple makes no range slider.
  final double high;
  final _Dots? dots;

  @override
  void paint(Canvas canvas, Size size) {
    final room = knobs[0].room;
    if (room == null || knobs[1].room == null) return;
    final half = room.rest.width / 2,
        i = held(),
        x = i == null ? 0.0 : knobs[i].middle,
        over = pulled.value && i != null
            ? x - x.clamp(half, size.width - half)
            : 0.0;
    _paintLine(
      canvas,
      size,
      room,
      high: high,
      thin: 1 / (1 + .09 * over.abs()),
      over: over,
      dark: dark,
      color: color,
      dots: dots,
      fill: (left, right, along) => (
        knobs[0].middle.clamp(left, right),
        knobs[1].middle.clamp(left, right),
      ),
    );
    for (final knob in knobs) {
      _paintShade(canvas, knob);
    }
  }

  @override
  bool shouldRepaint(_RangeTrack old) =>
      old.knobs != knobs ||
      old.dark != dark ||
      old.color != color ||
      old.high != high ||
      old.dots != dots;
}
