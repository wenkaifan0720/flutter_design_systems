import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart' show GlassButtonSize;
import 'check_mark.dart';
import 'concentric.dart' show ShapeCut;
import 'float.dart' show MenuChevron, menuRed;
import 'glass.dart';
import 'hover.dart';
import 'line.dart';
import 'motion.dart';
import 'ring.dart';
import 'run.dart' show Moves;
import 'shade.dart';
import 'sizes.dart';
import 'swap.dart';
import 'tone.dart' show GlassWords;
import 'tones.dart';
import 'whole.dart';
import 'work_mark.dart';
import 'ramp.dart';

export 'package:ui_core/ui_core.dart'
    show RawConfirmCallback, RawConfirmErrorCallback;

// The track is as high as a control Apple slides in a page's width would be: the proportions of the slide that stops an iPhone's alarm, 104 high
// there. The knob stands 4 inside it, as there, and the words begin 11 behind the knob.
const double _high = 56, _macHigh = 36, _inside = 4, _behind = 11, _far = 20;
// As wide as the page on a phone; elsewhere no wider than on the widest one.
const double _wide = 360;
// The knob goes back as a slider's comes to rest: a spring of 11.4 a second, without a bounce.
const _back = RawMotion.spring(dampingRatio: 1, stiffness: 130);
// The light runs through the words in this time, and stands still for the next.
const _runs = Duration(milliseconds: 1900),
    _rests = Duration(milliseconds: 1300);

// The page's flat grey under fields and segments.
const _trough = Tones(
  Color(0x1F767680),
  Color(0x3D767680),
  Color(0x33767680),
  Color(0x52767680),
);
// The page's second ink.
const _second = Tones(
  Color(0x993C3C43),
  Color(0x99EBEBF5),
  Color(0xCC3C3C43),
  Color(0xB3EBEBF5),
);

/// A knob of glass that is slid to the end of its track, for a step that should never happen by accident: a payment, an order, ending something
/// for everyone.
///
/// ```dart
/// GlassSlideToConfirm(label: 'Slide to pay \$48.00', doneLabel: 'Paid', onConfirm: pay)
/// ```
///
/// It is the slide that stops an iPhone's alarm, at the size of a control in a page: Apple offers none to apps. The knob goes with the finger or the
/// mouse, bends the words under it, and goes back where it is let go too early. At the end [onConfirm] runs; while its Future does, the knob shows the
/// work, then a check, or it goes back when it fails. Done stays done; to begin again, give it a new key.
///
/// Who can't slide presses the knob, then the place that shows at the end of the track; a screen reader does the same. With the keyboard the arrows
/// and End move the knob, and Enter confirms at the end. It runs the way the text does.
///
/// On a Mac an alert asks such things ([GlassAlert]), as macOS does; the slide is for a phone and an iPad first.
class GlassSlideToConfirm extends StatefulWidget {
  /// A track that says [label] and calls [onConfirm] at its end.
  const GlassSlideToConfirm({
    super.key,
    required this.label,
    required this.onConfirm,
    this.workingLabel,
    this.doneLabel,
    this.icon,
    this.isDestructiveAction = false,
    this.onError,
    this.focusNode,
    this.autofocus = false,
    this.brightness,
  });

  /// The words on the track: what sliding does.
  final String label;

  /// Runs at the end, once until it has failed; it is off when null.
  final RawConfirmCallback? onConfirm;

  /// The words while [onConfirm]'s Future runs; "Working" when null.
  final String? workingLabel;

  /// The words once it is done; "Done" when null.
  final String? doneLabel;

  /// The sign on the knob; a chevron when null.
  final Widget? icon;

  /// Whether it deletes or ends something: its knob is dyed red.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; Flutter's error report does when null.
  final RawConfirmErrorCallback? onError;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  State<GlassSlideToConfirm> createState() => _GlassSlideToConfirmState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    _describe(
      properties,
      label,
      onConfirm,
      workingLabel,
      doneLabel,
      isDestructiveAction,
      brightness,
    );
  }
}

class _GlassSlideToConfirmState extends State<GlassSlideToConfirm>
    with TickerProviderStateMixin, Hovers {
  final _track = GlobalKey();
  final _face = GlobalKey();
  double _height = 0, _progress = 0;

  // Where the knob is on the track now.
  Rect get _knob {
    final wide = _track.currentContext!.size!, room = wide.width - _height;
    final from = _progress * room + _inside,
        rtl = Directionality.of(context) == TextDirection.rtl,
        side = _height - 2 * _inside;
    return Rect.fromLTWH(
      rtl ? wide.width - from - side : from,
      (wide.height - side) / 2,
      side,
      side,
    );
  }

  void _over(Offset? at) => hover.value =
      at != null &&
          widget.onConfirm != null &&
          presentsAsDesktop(context) &&
          _knob.contains(at)
      ? 1
      : 0;

  @override
  Widget build(BuildContext context) {
    final desk = macSizesAt(context),
        phone = !desk && MediaQuery.sizeOf(context).shortestSide < 600,
        side = (desk ? _macHigh : _high) - 2 * _inside,
        large = MediaQuery.textScalerOf(context).scale(side / 2);
    _height = side / 2 + (large < side / 2 ? side / 2 : large) + 2 * _inside;
    return Align(
      // At the start of its line where that is wider, and no wider than it needs where it may be.
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: phone ? double.infinity : _wide),
        child: MouseRegion(
          opaque: false,
          onHover: (event) => _over(event.localPosition),
          onExit: (_) => _over(null),
          child: _PressedGlass(
            key: _track,
            face: _face,
            place: () => _knob,
            child: RawSlideToConfirm(
              label: widget.label,
              workingLabel: widget.workingLabel,
              doneLabel: widget.doneLabel,
              onConfirm: widget.onConfirm,
              onError: widget.onError,
              focusNode: widget.focusNode,
              autofocus: widget.autofocus,
              thumbExtent: _height,
              motion: _back,
              builder: (context, details) => TonesChange(
                brightness: widget.brightness,
                builder: (context, dark, strong) =>
                    _draw(context, details, dark, strong),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _draw(
    BuildContext context,
    RawConfirmDetails details,
    double dark,
    double strong,
  ) {
    final at = _progress = details.progress,
        state = details.state,
        off = widget.onConfirm == null,
        waits = state == RawWorkState.waiting,
        shape = GlassShape.rounded(_height / 2);
    // The words stand behind the knob; under way they give way to it, and at the end what is said there stands before it.
    Widget words(double shown, {required bool before}) => Opacity(
      opacity: shown.clamp(0, 1) * (off ? .5 : 1),
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: before ? _far : _height - _inside + _behind,
          end: before ? _height - _inside + _behind : _far,
          top: _inside,
          bottom: _inside,
        ),
        child: Align(
          alignment: before
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          widthFactor: 1,
          heightFactor: 1,
          child: WholeWords(
            child: _Lit(
              details.label,
              runs: waits && at == 0 && !off && !details.isArmed,
              color: state == RawWorkState.failed
                  ? menuRed.at(dark, strong)
                  : _second.at(dark, strong),
              light: pageInk(context).at(dark, strong),
            ),
          ),
        ),
      ),
    );
    return Ring(
      shown: details.states.contains(WidgetState.focused),
      shape: shape,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: _trough.at(dark, strong),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_height / 2),
          ),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: _height),
          child: DefaultTextStyle.merge(
            style: TextStyle(
              fontSize: Sizes.of(context).body,
              fontWeight: FontWeight.w400,
              decoration: TextDecoration.none,
            ),
            child: Stack(
              alignment: AlignmentDirectional.centerStart,
              children: [
                RepaintBoundary(
                  child: words(
                    details.isArmed ? .4 : 1 - 2.5 * at,
                    before: false,
                  ),
                ),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  heightFactor: 1,
                  child: words(
                    waits && details.label == widget.label ? 0 : 2.5 * at - 1.5,
                    before: true,
                  ),
                ),
                PositionedDirectional(
                  end: _inside,
                  width: _height - 2 * _inside,
                  height: _height - 2 * _inside,
                  child: _Place(
                    shown: details.isArmed,
                    color: accentTone(context, dark, strong),
                  ),
                ),
                Positioned.fill(
                  child: Align(
                    alignment: AlignmentDirectional(at * 2 - 1, 0),
                    child: Padding(
                      padding: const EdgeInsets.all(_inside),
                      child: _glass(context, state, off: off),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _glass(BuildContext context, RawWorkState state, {required bool off}) {
    final brightness =
            widget.brightness ?? MediaQuery.platformBrightnessOf(context),
        dark = brightness == Brightness.dark,
        strong = GlassScope.highContrastOf(context) ? 1.0 : 0.0,
        asks = state == RawWorkState.waiting || state == RawWorkState.failed,
        red = widget.isDestructiveAction && asks && !off,
        dye = _red.at(dark ? 1 : 0, strong),
        ink = red
            ? const Color(0xFFFFFFFF)
            : fullInk.at(dark ? 1 : 0, strong).withValues(alpha: off ? .3 : 1),
        side = _height - 2 * _inside;
    return SizedBox.square(
      dimension: side,
      child: Glass(
        brightness: widget.brightness,
        tint: red ? strongTint(dye, ink) : null,
        touch: off || !asks ? null : const GlassTouch(),
        child: PointerShade(
          key: _face,
          over: hover,
          path: (size) => Path()..addOval(Offset.zero & size),
          color: shadeOver(dark ? 1 : 0, dyed: red, bar: false),
          child: Center(
            child: GlassSwap.symbol(
              value: asks,
              builder: (context, asks) => asks
                  ? IconTheme.merge(
                      data: IconThemeData(size: side / 2, color: ink),
                      child:
                          widget.icon ??
                          MenuChevron(
                            way: AxisDirection.right,
                            color: ink,
                            height: side * .33,
                            weight: side * .055,
                          ),
                    )
                  // It grows with the text by itself.
                  : GlassWorkMark(
                      state: state,
                      brightness: widget.brightness,
                      size: macSizesAt(context) ? 16 : 26,
                      semanticLabel: '',
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

// The system's red, under white signs and words.
const _red = Tones(
  Color(0xFFFF383C),
  Color(0xFFFF4245),
  Color(0xFFE9152D),
  Color(0xFFE9152D),
);

// The place at the end that a press confirms at: a ring of the accent with a check in it.
class _Place extends StatelessWidget {
  const _Place({required this.shown, required this.color});

  final bool shown;
  final Color color;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: Tween<double>(end: shown ? 1 : 0),
    duration: Moves.of(context) == Moves.none
        ? Duration.zero
        : const Duration(milliseconds: 200),
    curve: Curves.easeInOut,
    builder: (context, there, child) => there == 0
        ? const SizedBox.shrink()
        : Opacity(
            opacity: there,
            child: Transform.scale(
              scale: Moves.of(context) == Moves.all ? .8 + .2 * there : 1,
              child: child,
            ),
          ),
    child: DecoratedBox(
      decoration: ShapeDecoration(
        color: color.withValues(alpha: .15 * color.a),
        shape: CircleBorder(side: BorderSide(color: color, width: 1.5)),
      ),
      child: LayoutBuilder(
        builder: (context, box) => CustomPaint(
          painter: CheckMarkPainter.bold(color, box.maxHeight * .42),
          size: Size.infinite,
        ),
      ),
    ),
  );
}

// Words a light runs through, from the start of the line to its end, as those on an iPhone's alarm: the page's ink over the second. It rests between
// two runs, and stands still with less motion.
class _Lit extends StatefulWidget {
  const _Lit(
    this.text, {
    required this.runs,
    required this.color,
    required this.light,
  });

  final String text;
  final bool runs;
  final Color color, light;

  @override
  State<_Lit> createState() => _LitState();
}

class _LitState extends State<_Lit> with SingleTickerProviderStateMixin {
  late final _at = AnimationController(vsync: this, duration: _runs)
    ..addStatusListener((status) {
      if (status == AnimationStatus.completed) _again();
    });
  Timer? _rest;

  bool get _goes => widget.runs && Moves.of(context) == Moves.all;

  void _again() {
    _at.value = 0;
    _rest?.cancel();
    _rest = Timer(_rests, _run);
  }

  void _run() {
    if (_goes) unawaited(_at.forward(from: 0));
  }

  void _set() {
    if (!_goes) {
      _rest?.cancel();
      _at.value = 0;
    } else if (!_at.isAnimating && !(_rest?.isActive ?? false)) {
      _again();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _set();
  }

  @override
  void didUpdateWidget(_Lit old) {
    super.didUpdateWidget(old);
    _set();
  }

  @override
  void dispose() {
    _rest?.cancel();
    _at.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final words = SystemLine.own(
          child: Text(widget.text, style: TextStyle(color: widget.color)),
        ),
        rtl = Directionality.of(context) == TextDirection.rtl;
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _at,
        child: words,
        builder: (context, child) => _at.value == 0
            ? child!
            : ShaderMask(
                blendMode: BlendMode.srcIn,
                shaderCallback: (box) {
                  // As wide as two fifths of the words, from before them to past them.
                  final wide = box.width * .4,
                      from = -wide + (box.width + wide) * _at.value,
                      band = Rect.fromLTWH(
                        rtl ? box.width - from - wide : from,
                        0,
                        wide,
                        box.height,
                      );
                  return GlassLinearGradient(
                    colors: [widget.color, widget.light, widget.color],
                  ).createShader(band.shift(box.topLeft));
                },
                child: child,
              ),
      ),
    );
  }
}

/// A button of glass that fills with colour while it is held, for a step that should never happen by accident: deleting, leaving, ending something.
///
/// ```dart
/// GlassHoldToConfirm(label: 'Hold to delete', isDestructiveAction: true, onConfirm: delete)
/// ```
///
/// Full after [duration], it calls [onConfirm]; while its Future runs the button shows the work, then a check, or that it failed. Let go before, it
/// runs back and says to keep holding. Done stays done; to begin again, give it a new key. A design of our own: Apple has no such button.
///
/// Enter or Space held fills it too. A screen reader gets a button and then a second one that says Confirm.
class GlassHoldToConfirm extends StatefulWidget {
  /// A button that says [label] and calls [onConfirm] once it is full.
  const GlassHoldToConfirm({
    super.key,
    required this.label,
    required this.onConfirm,
    this.duration = const Duration(milliseconds: 1100),
    this.workingLabel,
    this.doneLabel,
    this.icon,
    this.size = GlassButtonSize.large,
    this.isDestructiveAction = false,
    this.onError,
    this.focusNode,
    this.autofocus = false,
    this.brightness,
  });

  /// The words on it: what holding does.
  final String label;

  /// Runs once it is full; it is off when null.
  final RawConfirmCallback? onConfirm;

  /// How long it is held.
  final Duration duration;

  /// The words while [onConfirm]'s Future runs; "Working" when null.
  final String? workingLabel;

  /// The words once it is done; "Done" when null.
  final String? doneLabel;

  /// The sign before the words, if any.
  final Widget? icon;

  /// How large it is.
  final GlassButtonSize size;

  /// Whether it deletes or ends something: its words are red, and red fills it.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; Flutter's error report does when null.
  final RawConfirmErrorCallback? onError;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Light or dark glass; the platform's when null.
  final Brightness? brightness;

  @override
  State<GlassHoldToConfirm> createState() => _GlassHoldToConfirmState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    _describe(
      properties,
      label,
      onConfirm,
      workingLabel,
      doneLabel,
      isDestructiveAction,
      brightness,
    );
    properties.add(
      DiagnosticsProperty(
        'duration',
        duration,
        defaultValue: const Duration(milliseconds: 1100),
      ),
    );
  }
}

class _GlassHoldToConfirmState extends State<GlassHoldToConfirm>
    with TickerProviderStateMixin, Hovers {
  final _pane = GlobalKey();
  final _face = GlobalKey();

  @override
  Widget build(BuildContext context) => _PressedGlass(
    key: _pane,
    face: _face,
    place: () => Offset.zero & _pane.currentContext!.size!,
    child: RawHoldToConfirm(
      label: widget.label,
      workingLabel: widget.workingLabel,
      doneLabel: widget.doneLabel,
      duration: widget.duration,
      onConfirm: widget.onConfirm,
      onError: widget.onError,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      builder: (context, details) => TonesChange(
        brightness: widget.brightness,
        builder: (context, dark, strong) =>
            _draw(context, details, dark, strong),
      ),
    ),
  );

  Widget _draw(
    BuildContext context,
    RawConfirmDetails details,
    double dark,
    double strong,
  ) {
    follow(details.states);
    final size = widget.size.at(context),
        words = RawWidgetsLocalizations.of(context),
        state = details.state,
        off = widget.onConfirm == null,
        waits = state == RawWorkState.waiting,
        ink = off
            ? fullInk.at(dark, strong).withValues(alpha: .3)
            : widget.isDestructiveAction || state == RawWorkState.failed
            ? menuRed.at(dark, strong)
            : fullInk.at(dark, strong),
        fill = widget.isDestructiveAction
            ? strongTint(_red.at(dark, strong), const Color(0xFFFFFFFF))
            : accentUnderWhite(context, dark, strong);
    // Room for the longest of all it says, so that nothing beside it moves.
    final all = [
      widget.label,
      words.keepHoldingLabel,
      widget.workingLabel ?? words.workStateLabel(RawWorkState.working),
      widget.doneLabel ?? words.workStateLabel(RawWorkState.done),
      words.workStateLabel(RawWorkState.failed),
    ];
    final sign = MediaQuery.textScalerOf(context).scale(size.text * 1.25);
    Widget line(Color color, {String? only}) => Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: size.text / 2,
      children: [
        if (only != null)
          SizedBox.square(
            dimension: widget.icon == null && only == widget.label ? 0 : sign,
          )
        else if (widget.icon != null || !waits)
          IconTheme.merge(
            data: IconThemeData(size: sign, color: color),
            child: GlassSwap.symbol(
              value: waits,
              builder: (context, waits) => waits
                  ? widget.icon ?? SizedBox.square(dimension: sign)
                  : GlassWorkMark(
                      state: state,
                      brightness: widget.brightness,
                      size: size.text * 1.25,
                      semanticLabel: '',
                    ),
            ),
          ),
        Flexible(
          child: only != null
              ? SystemLine.own(child: Text(only, textAlign: TextAlign.center))
              : GlassSwap(
                  value: details.label,
                  alignment: Alignment.center,
                  builder: (context, words) => SystemLine.own(
                    child: Text(
                      words,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: color),
                    ),
                  ),
                ),
        ),
      ],
    );
    final full = details.progress,
        face = Padding(
          padding: size.padding,
          child: WholeWords(
            child: Stack(
              alignment: Alignment.center,
              children: [
                for (final only in all)
                  Visibility.maintain(
                    visible: false,
                    child: line(ink, only: only),
                  ),
                line(ink),
              ],
            ),
          ),
        );
    return Ring(
      shown: details.states.contains(WidgetState.focused),
      child: Glass(
        brightness: widget.brightness,
        touch: off || !waits ? null : const GlassTouch(),
        child: PointerShade(
          key: _face,
          over: hover,
          path: (size) => const GlassShape.capsule().path(Offset.zero & size),
          color: shadeOver(dark, dyed: false, bar: false),
          child: DefaultTextStyle.merge(
            style: TextStyle(
              fontSize: size.text,
              height: macSizesAt(context) ? macLineHeight : null,
              leadingDistribution: TextLeadingDistribution.even,
              fontWeight: FontWeight.w400,
              decoration: TextDecoration.none,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                face,
                // The colour with the words on it once more, in white.
                Positioned.fill(
                  child: AnimatedOpacity(
                    opacity: waits ? 1 : 0,
                    duration: Moves.of(context) == Moves.none
                        ? Duration.zero
                        : const Duration(milliseconds: 250),
                    child: full == 0
                        ? null
                        : ClipRect(
                            clipper: _Full(full, Directionality.of(context)),
                            child: ShapeCut(
                              shape: const GlassShape.capsule(),
                              child: ColoredBox(
                                color: fill,
                                child: Padding(
                                  padding: size.padding,
                                  child: WholeWords(
                                    child: Center(
                                      child: line(const Color(0xFFFFFFFF)),
                                    ),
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
      ),
    );
  }
}

// The part that is [full], from the start of the line.
class _Full extends CustomClipper<Rect> {
  const _Full(this.full, this.way);

  final double full;
  final TextDirection way;

  @override
  Rect getClip(Size size) {
    final wide = size.width * full;
    return Rect.fromLTWH(
      way == TextDirection.rtl ? size.width - wide : 0,
      0,
      wide,
      size.height,
    );
  }

  @override
  bool shouldReclip(_Full old) => old.full != full || old.way != way;
}

// Hands a press on [child] to the glass that holds [face], which lies under what takes the press and moves along with it. [place] says where that glass
// is on [child] now.
class _PressedGlass extends StatelessWidget {
  const _PressedGlass({
    super.key,
    required this.face,
    required this.place,
    required this.child,
  });

  final GlobalKey face;
  final Rect Function() place;
  final Widget child;

  GlassMotion? get _motion => face.currentContext
      ?.getInheritedWidgetOfExactType<GlassMotionScope>()
      ?.motion;

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (event) {
      final place = this.place(), motion = _motion;
      if (motion == null || !place.contains(event.localPosition)) return;
      motion.press(
        event.pointer,
        event.localPosition - place.topLeft,
        kind: event.kind,
        dark:
            GlassWords.of(face.currentContext!)?.brightness == Brightness.dark,
      );
    },
    onPointerMove: (event) =>
        _motion?.move(event.pointer, event.localPosition - place().topLeft),
    onPointerUp: (event) => _motion?.release(event.pointer),
    onPointerCancel: (event) => _motion?.release(event.pointer),
    child: child,
  );
}

void _describe(
  DiagnosticPropertiesBuilder properties,
  String label,
  RawConfirmCallback? onConfirm,
  String? workingLabel,
  String? doneLabel,
  bool isDestructiveAction,
  Brightness? brightness,
) => properties
  ..add(StringProperty('label', label))
  ..add(FlagProperty('enabled', value: onConfirm != null, ifFalse: 'off'))
  ..add(StringProperty('workingLabel', workingLabel, defaultValue: null))
  ..add(StringProperty('doneLabel', doneLabel, defaultValue: null))
  ..add(
    FlagProperty(
      'isDestructiveAction',
      value: isDestructiveAction,
      ifTrue: 'destructive',
    ),
  )
  ..add(EnumProperty('brightness', brightness, defaultValue: null));
