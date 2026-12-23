import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'change.dart' show lookOf;
import 'faint.dart';
import 'glass.dart';
import 'grip.dart';
import 'hover.dart';
import 'laws.dart' show GlassKind;
import 'lens.dart';
import 'on_glass.dart';
import 'pull.dart';
import 'ring.dart';
import 'run.dart';
import 'scaled.dart';
import 'sizes.dart';
import 'style.dart';
import 'tones.dart';

// The thumb of a switch and of a slider: white at rest, and the same clear lens under a finger. It turns from one into the other by way of frosted glass.
const Size _thumb = Size(37, 24);
const double _bar = 28; // how high the two are laid out
const double _rate = 11.4; // how fast a thrown knob comes to rest

// It swings up and sinks more calmly, and what lies under it is blurred and white until it is up.
LensFeel _feel({
  required Size growth,
  required LensSpring? follow,
  required LensSpring go,
  LensSpring? call,
  double wait = 0,
  double sway = 1,
  required LensRim rim,
}) => LensFeel(
  growth: growth,
  squash: .644,
  sway: sway,
  follow: follow,
  go: go,
  call: call,
  wait: wait,
  rise: (rate: 28.2, damping: .554),
  fall: (rate: 14.8, damping: .77),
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
  });
  final LensMotion motion;
  final num Function() place;
  final LensRoom Function(Size size) make;
  final Brightness? brightness;
  final CustomPainter Function(double dark, double strong) painter;
  // Whether the keyboard is on the knob.
  final bool ringed;

  @override
  Widget build(BuildContext context) {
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
                : (Path()..addRSuperellipse(motion.outline)),
            follows: motion,
            child: LensPane(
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
  const _Pulled({required this.pull, required this.child});
  final void Function(LensPull pull)? pull;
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
      child: child,
    );
  }
}

/// Turns one thing on or off. Its thumb rises into a clear lens under a finger and can be pulled over.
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

  /// The colour of the track where it is on; a green when null.
  final Color? color;

  /// Light or dark; the platform's when null.
  final Brightness? brightness;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// How large it looks. A finger finds it a little above and below, too. With a Mac's sizes ([GlassSizes]) it is 54 by 24.
  static const Size size = Size(63, _bar);

  // The margin of its places, and from one to the other.
  static const _pitch = 22.0, _margin = 63 / 2 - _pitch;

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
    with TickerProviderStateMixin, Hovers {
  late final _motion = LensMotion(this);
  late final _color = AnimationController(
    vsync: this,
    value: widget.value ? 1 : 0,
    duration: _ms(_comes + _sweep),
    reverseDuration: _ms(_goes + _sweep),
    animationBehavior: AnimationBehavior.preserve,
  );
  late bool _coming =
      widget.value; // how the colour changes until it has settled
  late bool _on = widget.value;
  double? _base, _from; // the thumb is held: where it was, and the finger
  double? _far; // a pull has begun: from where the finger has to go over to turn the switch
  bool _turned = false;

  // A pull begins this many points from the touch, and turns the switch this many further.
  static const _slack = 10.0, _over = 16.0;

  // How many milliseconds the colour takes to come and to go at one point of the track, and how much later it is at the far end.
  static const _comes = 400, _goes = 265, _sweep = 45;
  static const _comesBy = Cubic(.21, .05, .4, .79),
      _goesBy = Cubic(.1, .05, .58, 1);
  static Duration _ms(int all) => Duration(milliseconds: all);

  // How much of the colour there is a share of the track away from where the thumb is when off. It comes from there and goes from the other end.
  double _colored(double share) {
    if (!_color.isAnimating) return _color.value;
    return _coming
        ? _comesBy.transform(
            ((_color.value * (_comes + _sweep) - _sweep * share) / _comes)
                .clamp(0, 1),
          )
        : 1 -
              _goesBy.transform(
                (((1 - _color.value) * (_goes + _sweep) -
                            _sweep * (1 - share)) /
                        _goes)
                    .clamp(0, 1),
              );
  }

  @override
  void initState() {
    super.initState();
    hover.addListener(_hovered);
  }

  // On a desktop a pointer tints the knob at once.
  void _hovered() => _motion.tint = hover.value;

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
    _motion.lift();
  }

  void _move(Offset at) {
    final room = _motion.room!, base = _base;
    if (base == null) return;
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
    // Where it wasn't pulled over, any touch turns it.
    if (!_turned) _tick();
    _turn(_turned ? _on : !_on);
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
        moves = Moves.of(context);
    // On a column of glass the track is darker when off (OnGlass).
    final off = OnGlass.of(context) ? OnGlass.offTrack : _off;
    return RawButton(
      role: RawButtonRole.toggleSwitch,
      checked: widget.value,
      onPressed: change == null ? null : () => change(!widget.value),
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      semanticLabel: widget.semanticLabel,
      onStatesChanged: follow,
      // Its motion repaints only itself: the page around it, which glass elsewhere sees, stays as it is.
      builder: (context, states, _) => Scaled(
        by: Sizes.of(context).track.toggle,
        child: RepaintBoundary(
          child: _Pulled(
            pull: change == null
                ? null
                : (r) => r
                    ..leaves = false
                    ..onDown = _down
                    ..onMove = _move
                    ..onUp = _up
                    ..onCancel = _cancel,
            child: RawTapTargetPadding(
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
                        rest: _thumb,
                        margin: GlassSwitch._margin,
                        pitch: GlassSwitch._pitch,
                        count: 2,
                        feel: _choose(
                          moves,
                          _switchFeel,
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
                        color: widget.color ?? _green.at(dark, strong),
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
      paint.shader = LinearGradient(
        begin: rtl ? Alignment.centerRight : Alignment.centerLeft,
        end: rtl ? Alignment.centerLeft : Alignment.centerRight,
        colors: [for (var i = 0; i <= steps; i++) _at(i / steps)],
      ).createShader(box);
    } else {
      paint.color = _at(0);
    }
    canvas.drawRSuperellipse(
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

/// Sets a value along a line. Its knob rises into a clear lens under a finger, runs on when it is thrown, and pulls the line after it past either end.
///
/// A finger takes it by the knob; a click with a mouse anywhere on the line fetches it. It is as wide as it may be. Say what it sets with
/// [semanticLabel]. Needs a [GlassScope] above it.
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
    this.step,
    this.color,
    this.brightness,
    this.semanticLabel,
    this.semanticFormatterCallback,
    this.focusNode,
    this.autofocus = false,
  }) : assert(min < max),
       assert(value >= min && value <= max),
       assert(step == null || step > 0);

  /// Where the knob is, from [min] to [max].
  final double value;

  /// Called while the knob is pulled, and once more with where it will rest; also for keys and screen readers. It is faint and doesn't answer when
  /// null. Unless [value] follows, the knob goes back.
  final ValueChanged<double>? onChanged;

  /// Called with the value when the knob is touched, and when it is let go.
  final ValueChanged<double>? onChangeStart, onChangeEnd;

  /// The values at the two ends.
  final double min, max;

  /// How far an arrow key or a screen reader goes at once; a twentieth of the way when null.
  final double? step;

  /// The colour of the line up to the knob; the page's accent when null.
  final Color? color;

  /// Light or dark; the platform's when null.
  final Brightness? brightness;

  /// What a screen reader calls it.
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
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}

class _GlassSliderState extends State<GlassSlider>
    with TickerProviderStateMixin, Hovers {
  late final _motion = LensMotion(this);
  late double _share = _of(widget.value);
  double? _base, _from; // the knob is held: its share there, and the finger
  bool _fetched = false; // a mouse has fetched it
  final _line = ValueNotifier(
    false,
  ); // whether the finger has pulled the line along
  final _states = WidgetStatesController();

  // The knob moves once the finger has gone this far, in points. Thrown, it runs on for this many seconds of its speed, if it is this fast.
  static const _slack = 10.0, _run = .083, _fast = 200.0;

  double _of(double value) => (value - widget.min) / (widget.max - widget.min);
  double get _value => widget.min + _share * (widget.max - widget.min);

  @override
  void initState() {
    super.initState();
    _states.addListener(() => follow(_states.value));
    hover.addListener(_hovered);
  }

  // On a desktop a pointer tints the knob at once.
  void _hovered() => _motion.tint = hover.value;

  @override
  void didUpdateWidget(GlassSlider old) {
    super.didUpdateWidget(old);
    if (widget.onChanged == null && _base != null) {
      _base = null;
      _motion.drop();
    }
    if (_base == null) _follow();
  }

  // To where the app has it.
  void _follow() {
    final share = _of(widget.value), room = _motion.room;
    if ((share - _share).abs() < 1e-9) return;
    _share = share;
    if (room != null) _motion.go(room.middle(share));
  }

  @override
  void dispose() {
    _motion.dispose();
    _line.dispose();
    _states.dispose();
    super.dispose();
  }

  // On the knob, or a little past its edge.
  bool _hits(double x) =>
      (x - _motion.rect.center.dx).abs() <= _thumb.width / 2 + 6;

  // The share of the way where the middle of the knob is at [x]; less than 0 and more than 1 past the ends.
  double _shareAt(double x) {
    final room = _motion.room!, first = room.middle(0);
    return (x - first) / (room.middle(1) - first);
  }

  void _down(Offset at) {
    setState(() => _base = _share);
    _from = at.dx;
    _line.value = false;
    _motion.lift();
    widget.onChangeStart?.call(_value);
    _fetched = !_hits(at.dx);
    if (_fetched) {
      _motion.fetch(_motion.room!.middle(_shareAt(at.dx).clamp(0, 1)));
      _put(_shareAt(at.dx));
    }
  }

  void _move(Offset at) {
    final room = _motion.room!, base = _base;
    if (base == null) return;
    final way = at.dx - _from!, past = way.abs() - _slack;
    if (!_fetched && past <= 0 && _share == base) return;
    // The line's whole length is the whole way of the finger.
    final share = _fetched
        ? _shareAt(at.dx)
        : base +
              way.sign *
                  math.max(past, 0) /
                  room.size.width *
                  (room.rtl ? -1 : 1);
    if (share != share.clamp(0.0, 1.0)) _line.value = true;
    _motion.follow(
      _give(
        room.middle(share),
        room.middle(room.rtl ? 1 : 0),
        room.middle(room.rtl ? 0 : 1),
        .47,
        17.5,
        room.feel.give,
      ),
    );
    _put(share);
  }

  // The finger has it at [share] now, and feels where the line ends.
  void _put(double share) {
    final end = share.clamp(0.0, 1.0);
    if (end == _share) return;
    _share = end;
    if (end == 0 || end == 1) RawHaptics.of(context).selectionChanged?.call();
    widget.onChanged?.call(_value);
  }

  void _up(double speed) {
    if (_base == null) return;
    final room = _motion.room!,
        size = room.size.width,
        fast = _share == _base ? 0.0 : speed * (room.rtl ? -1 : 1);
    if (_share == 0 && fast <= 0 || _share == 1 && fast >= 0) {
      _line.value
          ? _motion.call(room.middle(_share))
          : _motion.go(room.middle(_share));
    } else if (fast.abs() > _fast) {
      // It sets off so fast that it only slows down up to there; where the line ends before that, it goes a little past the end.
      final way = fast * _run, to = (_share + way / size).clamp(0.0, 1.0);
      if (to != _share) {
        _share = to;
        widget.onChanged?.call(_value);
      }
      _motion.go(
        room.middle(_share),
        speed: _rate * way * room.pitch / size * (room.rtl ? -1 : 1),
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
      if (mounted && _base == null) _follow();
    });
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onChanged != null,
        rtl = Directionality.of(context) == TextDirection.rtl,
        moves = Moves.of(context),
        fetches = !presentsAsPhone(context);
    final slider = _Pulled(
      pull: !enabled
          ? null
          : (r) => r
              ..leaves = false
              ..reach = ((event) =>
                  _base == null &&
                  (event.kind == PointerDeviceKind.mouse && fetches ||
                      _hits(event.localPosition.dx)))
              ..onDown = _down
              ..onMove = _move
              ..onUp = _up
              ..onCancel = _cancel,
      child: RawValueHandle(
        value: widget.value,
        min: widget.min,
        max: widget.max,
        step: widget.step ?? (widget.max - widget.min) / 20,
        onChanged: widget.onChanged,
        onChangeStart: widget.onChangeStart,
        onChangeEnd: widget.onChangeEnd,
        dragging: _base != null,
        semanticLabel: widget.semanticLabel,
        semanticFormatterCallback: widget.semanticFormatterCallback,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        mouseCursor: MouseCursor.defer,
        minimumSize: Size.zero,
        statesController: _states,
        // Its motion repaints only itself: the page around it, which glass elsewhere sees, stays as it is.
        builder: (context, states) => RepaintBoundary(
          child: RawTapTargetPadding(
            child: Faint(
              off: !enabled,
              child: SizedBox(
                width: double.infinity,
                height: _bar,
                child: _Track(
                  motion: _motion,
                  place: () => _share,
                  make: (size) {
                    final pitch = math.max(size.width - _thumb.width, 1.0);
                    return LensRoom(
                      size: size,
                      rest: _thumb,
                      margin: (_thumb.width - pitch) / 2,
                      pitch: pitch,
                      count: 2,
                      feel: _choose(
                        moves,
                        _sliderFeel,
                        _sliderCalm,
                        pageStyle(context),
                      ),
                      rtl: rtl,
                    );
                  },
                  brightness: widget.brightness,
                  // The filled track greys with the tint under what is presented, as UIKit's does.
                  painter: (dark, strong) => _SliderTrack(
                    motion: _motion,
                    pulled: _line,
                    dark: dark,
                    color: widget.color ?? accentTone(context, dark, strong),
                  ),
                  ringed: states.contains(WidgetState.focused),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return Scaled(
      by: Sizes.of(context).track.slider,
      child: Grip(
        knob: enabled ? (at) => _hits(at.dx) : null,
        held: _base != null,
        fetches: fetches,
        child: slider,
      ),
    );
  }
}

class _SliderTrack extends CustomPainter {
  _SliderTrack({
    required this.motion,
    required this.pulled,
    required this.dark,
    required this.color,
  }) : super(repaint: motion);
  final LensMotion motion;
  final ValueNotifier<bool> pulled;
  final double dark;
  final Color color;

  // Apple's: the track stands 6 high, by day and night.
  static const _high = 6.0;

  @override
  void paint(Canvas canvas, Size size) {
    final room = motion.room;
    if (room == null) return;
    final half = room.rest.width / 2,
        x = motion.middle,
        over = pulled.value ? x - x.clamp(half, size.width - half) : 0.0;
    // Pulled past an end the line comes along there, at the other end by a third of that, and gets thinner.
    final left = over < 0 ? over : .37 * over,
        right = size.width + (over > 0 ? over : .37 * over),
        high = _high / (1 + .09 * over.abs());
    final line = RRect.fromLTRBR(
      left,
      size.height / 2 - high / 2,
      right,
      size.height / 2 + high / 2,
      Radius.circular(high / 2),
    );
    canvas.drawRRect(
      line,
      Paint()
        ..color = Color.from(
          alpha: .095 - .004 * dark,
          red: dark,
          green: dark,
          blue: dark,
        ),
    );
    // The colour ends at the middle of the knob, and over the last points before an end it runs ahead to the end of the line.
    const near = 8.0;
    final first = math.max(1 - (x - half) / near, 0),
        last = math.max(1 - (size.width - half - x) / near, 0);
    final end = (x - half * math.min(first, 1) + half * math.min(last, 1))
        .clamp(left, right);
    final filled = room.rtl
        ? Rect.fromLTRB(end, line.top, right, line.bottom)
        : Rect.fromLTRB(left, line.top, end, line.bottom);
    if (filled.width > .01) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(filled, line.tlRadius),
        Paint()..color = color,
      );
    }
    // The knob's shadow at rest; the lens brings its own.
    final shade = .15 * (1 - motion.glass);
    if (shade > .002) {
      canvas.drawRSuperellipse(
        motion.outline.shift(const Offset(0, 1)),
        Paint()
          ..color = Color.from(alpha: shade, red: 0, green: 0, blue: 0)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
    }
  }

  @override
  bool shouldRepaint(_SliderTrack old) =>
      old.motion != motion || old.dark != dark || old.color != color;
}

/// Sets a span along a line: two knobs of [GlassSlider], each rising into its clear lens under a finger, and the line coloured between them.
///
/// A finger takes a knob; a click with a mouse on the line fetches the nearer one. The knobs don't pass each other, nor come closer than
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

  /// How far an arrow key or a screen reader goes at once; a twentieth of the way when null.
  final double? step;

  /// The colour of the line between the knobs; the page's accent when null.
  final Color? color;

  /// Light or dark; the platform's when null.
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
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}

class _GlassRangeSliderState extends State<GlassRangeSlider>
    with TickerProviderStateMixin, Hovers {
  late final _knobs = [LensMotion(this), LensMotion(this)];
  late final _shares = [_of(widget.values.start), _of(widget.values.end)];
  int? _held; // the knob a finger holds
  int _top = 1; // the knob moved last, drawn over the other
  int? _near; // the knob nearer to the pointer
  final _ring = ValueNotifier<int?>(null); // the knob the keyboard is on
  double? _base,
      _from; // the held knob's share when it was taken, and the finger
  bool _fetched = false;
  final _line = ValueNotifier(false);
  final _states = WidgetStatesController();

  // As the slider's: a knob moves once the finger has gone 10 points; thrown faster than 200 a second, it runs on by .083 s of its speed.
  static const _slack = 10.0, _run = .083, _fast = 200.0;

  double _of(double value) => (value - widget.min) / (widget.max - widget.min);
  double _valueOf(double share) =>
      widget.min + share * (widget.max - widget.min);
  RawRangeValues get _values =>
      RawRangeValues(_valueOf(_shares[0]), _valueOf(_shares[1]));
  // Knobs stand at least this far apart where they touch, in points.
  static const _apart = 4.0;

  // The least distance of the two, as a share of the way: [GlassRangeSlider.minGap], or the knobs' own width and a little more.
  double get _gap {
    final room = _knobs[0].room,
        touch = room == null ? 0.0 : (_thumb.width + _apart) / room.pitch;
    return math.min(
      math.max(widget.minGap / (widget.max - widget.min), touch),
      1.0,
    );
  }

  // Where knob [i] is drawn: where its value is, or, where the app has put the two closer than the knobs can stand, apart round their middle.
  double _shown(int i) {
    final a = _shares[0], b = _shares[1], gap = _gap;
    if (b - a >= gap - 1e-9) return _shares[i];
    final mid = ((a + b) / 2).clamp(gap / 2, 1 - gap / 2);
    return i == 0 ? mid - gap / 2 : mid + gap / 2;
  }

  // Where knob [i] may go, as a share of the way.
  (double, double) _bounds(int i) => i == 0
      ? (0.0, math.max(_shares[1] - _gap, 0.0))
      : (math.min(_shares[0] + _gap, 1.0), 1.0);

  @override
  void initState() {
    super.initState();
    _states.addListener(() => follow(_states.value));
    hover.addListener(_hovered);
  }

  // On a desktop a pointer tints the nearer knob at once.
  void _hovered() {
    for (var i = 0; i < 2; i++) {
      _knobs[i].tint = i == _near ? hover.value : 0.0;
    }
  }

  @override
  void didUpdateWidget(GlassRangeSlider old) {
    super.didUpdateWidget(old);
    if (widget.onChanged == null && _held != null) {
      _knobs[_held!].drop();
      _held = null;
      _base = null;
    }
    if (_held == null) _follow();
  }

  // To where the app has them.
  void _follow() {
    final now = [_of(widget.values.start), _of(widget.values.end)],
        was = [_shown(0), _shown(1)];
    if ((now[0] - _shares[0]).abs() < 1e-9 &&
        (now[1] - _shares[1]).abs() < 1e-9) {
      return;
    }
    _shares
      ..[0] = now[0]
      ..[1] = now[1];
    for (var i = 0; i < 2; i++) {
      final room = _knobs[i].room;
      if (room != null && (_shown(i) - was[i]).abs() > 1e-9) {
        _knobs[i].go(room.middle(_shown(i)));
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
    _states.dispose();
    super.dispose();
  }

  bool _hits(int i, double x) =>
      (x - _knobs[i].rect.center.dx).abs() <= _thumb.width / 2 + 6;

  double _shareAt(double x) {
    final room = _knobs[0].room!, first = room.middle(0);
    return (x - first) / (room.middle(1) - first);
  }

  // The knob a pointer at [x] takes: the one it is on, the nearer of both where it is on both, else the nearer.
  int _pick(double x) {
    final a = (x - _knobs[0].rect.center.dx).abs(),
        b = (x - _knobs[1].rect.center.dx).abs();
    if (a == b) return _shareAt(x) < _shares[0] ? 0 : 1;
    return a < b ? 0 : 1;
  }

  void _down(Offset at) {
    final i = _pick(at.dx);
    setState(() {
      _held = i;
      _top = i;
      _base = _shares[i];
    });
    _from = at.dx;
    _line.value = false;
    _knobs[i].lift();
    widget.onChangeStart?.call(_values);
    _fetched = !_hits(i, at.dx);
    if (_fetched) {
      final (lo, hi) = _bounds(i);
      final share = _shareAt(at.dx).clamp(lo, hi);
      _knobs[i].fetch(_knobs[i].room!.middle(share));
      _put(i, share);
    }
  }

  void _move(Offset at) {
    final i = _held, base = _base;
    if (i == null || base == null) return;
    final knob = _knobs[i],
        room = knob.room!,
        way = at.dx - _from!,
        past = way.abs() - _slack;
    if (!_fetched && past <= 0 && _shares[i] == base) return;
    final share = _fetched
        ? _shareAt(at.dx)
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
          : room.middle(share.clamp(lo, hi)),
    );
    _put(i, share.clamp(lo, hi));
  }

  void _put(int i, double share) {
    if (share == _shares[i]) return;
    _shares[i] = share;
    if (share == 0 || share == 1) {
      RawHaptics.of(context).selectionChanged?.call();
    }
    setState(() {});
    widget.onChanged?.call(_values);
  }

  void _up(double speed) {
    final i = _held;
    if (i == null) return;
    final knob = _knobs[i],
        room = knob.room!,
        size = room.size.width,
        fast = _shares[i] == _base ? 0.0 : speed * (room.rtl ? -1 : 1);
    final (lo, hi) = _bounds(i);
    final share = _shares[i];
    if (share == lo && fast <= 0 || share == hi && fast >= 0) {
      _line.value
          ? knob.call(room.middle(_shown(i)))
          : knob.go(room.middle(_shown(i)));
    } else if (fast.abs() > _fast) {
      // Thrown, it runs on as a slider's knob does, but no further than the other knob.
      final way = fast * _run, to = (share + way / size).clamp(lo, hi);
      _put(i, to);
      knob.go(
        room.middle(to),
        speed: _rate * (to - share) * room.pitch * (room.rtl ? -1 : 1),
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
      if (mounted && _held == null) _follow();
    });
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  // A knob for the keyboard and for a screen reader, where the knob is.
  Widget _handle(BuildContext context, int i, double width) {
    final enabled = widget.onChanged != null,
        rtl = Directionality.of(context) == TextDirection.rtl;
    final (lo, hi) = _bounds(i);
    final pitch = math.max(width - _thumb.width, 1.0),
        share = _shown(i),
        left = (rtl ? 1 - share : share) * pitch;
    final words = RawWidgetsLocalizations.of(context);
    return Positioned(
      key: ValueKey(i),
      left: left,
      top: (_bar - _thumb.height) / 2,
      width: _thumb.width,
      height: _thumb.height,
      child: RawValueHandle(
        value: _valueOf(_shares[i]),
        min: widget.min,
        max: widget.max,
        clampValue: (v) => v.clamp(_valueOf(lo), _valueOf(hi)),
        step: widget.step ?? (widget.max - widget.min) / 20,
        onChanged: !enabled
            ? null
            : (v) {
                _top = i;
                final to = _of(v).clamp(lo, hi), room = _knobs[i].room;
                _put(i, to);
                if (room != null) _knobs[i].go(room.middle(to));
              },
        dragging: _held == i,
        semanticLabel: i == 0
            ? widget.startLabel ?? words.rangeSliderStartLabel
            : widget.endLabel ?? words.rangeSliderEndLabel,
        semanticFormatterCallback: widget.semanticFormatterCallback,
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
  Widget build(BuildContext context) => RepaintBoundary(
    child: Scaled(
      by: Sizes.of(context).track.slider,
      child: Builder(builder: _build),
    ),
  );

  Widget _build(BuildContext context) {
    final enabled = widget.onChanged != null,
        rtl = Directionality.of(context) == TextDirection.rtl,
        moves = Moves.of(context),
        fetches = !presentsAsPhone(context),
        label = widget.spanLabel;
    LensRoom make(Size size) {
      final pitch = math.max(size.width - _thumb.width, 1.0);
      return LensRoom(
        size: size,
        rest: _thumb,
        margin: (_thumb.width - pitch) / 2,
        pitch: pitch,
        count: 2,
        feel: _choose(moves, _sliderFeel, _sliderCalm, pageStyle(context)),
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

    return MouseRegion(
      onEnter: (_) => follow({if (enabled) WidgetState.hovered}),
      onHover: (event) {
        final near = _knobs[0].room == null
            ? null
            : _pick(event.localPosition.dx);
        if (near != _near) {
          _near = near;
          _hovered();
        }
      },
      onExit: (_) => follow(const {}),
      child: Grip(
        knob: enabled ? (at) => _hits(0, at.dx) || _hits(1, at.dx) : null,
        held: _held != null,
        fetches: fetches,
        child: _Pulled(
          pull: !enabled
              ? null
              : (r) => r
                  ..leaves = false
                  ..reach = ((event) =>
                      _held == null &&
                      (event.kind == PointerDeviceKind.mouse && fetches ||
                          _hits(0, event.localPosition.dx) ||
                          _hits(1, event.localPosition.dx)))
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
              child: Faint(
                off: !enabled,
                child: SizedBox(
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
                                color:
                                    widget.color ??
                                    accentTone(context, dark, strong),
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
                                      : (Path()..addRSuperellipse(
                                          _knobs[on].outline,
                                        )),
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
  }) : super(repaint: Listenable.merge(knobs));
  final List<LensMotion> knobs;
  final ValueNotifier<bool> pulled;
  final int? Function() held;
  final double dark;
  final Color color;

  // The slider's track: Apple makes no range slider.
  static const _high = 6.0;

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
    // Pulled past an end the line comes along there, as a slider's does.
    final left = over < 0 ? over : .37 * over,
        right = size.width + (over > 0 ? over : .37 * over),
        high = _high / (1 + .09 * over.abs());
    final line = RRect.fromLTRBR(
      left,
      size.height / 2 - high / 2,
      right,
      size.height / 2 + high / 2,
      Radius.circular(high / 2),
    );
    canvas.drawRRect(
      line,
      Paint()
        ..color = Color.from(
          alpha: .095 - .004 * dark,
          red: dark,
          green: dark,
          blue: dark,
        ),
    );
    final a = knobs[0].middle,
        b = knobs[1].middle,
        filled = Rect.fromLTRB(
          math.min(a, b).clamp(left, right),
          line.top,
          math.max(a, b).clamp(left, right),
          line.bottom,
        );
    if (filled.width > .01) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(filled, line.tlRadius),
        Paint()..color = color,
      );
    }
    for (final knob in knobs) {
      final shade = .15 * (1 - knob.glass);
      if (shade > .002) {
        canvas.drawRSuperellipse(
          knob.outline.shift(const Offset(0, 1)),
          Paint()
            ..color = Color.from(alpha: shade, red: 0, green: 0, blue: 0)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_RangeTrack old) =>
      old.knobs != knobs || old.dark != dark || old.color != color;
}
