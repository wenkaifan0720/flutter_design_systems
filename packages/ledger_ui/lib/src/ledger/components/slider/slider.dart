import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../theme.dart';
import '../../parts/content.dart';
import '../../parts/face.dart';
import '../../parts/pointer_wash.dart';
import '../../style.dart';
import '../../parts/styled.dart';

/// A value along a ruled track: the dark rule up to the knob, the dot leader
/// beyond it, the knob a ring of the text colour holding the raised paper, flat on
/// the rule (no shadow: only a slip of paper rises). Over it the [label] in
/// the small capitals and the value in the mono, its [unit] after it. Tap the track or drag the knob; the arrow keys step it (one
/// division, or a tenth of the range), Home and End jump to the ends, and a
/// screen reader steps it by its increase and decrease. [divisions] snaps the
/// value and ticks the track like a ruler. [format] prints a value's figure
/// (`20`, `70%`), for the line and for a screen reader alike; without it a
/// range of 0 to 1 prints as a percent and any other as the value, rounded
/// to a whole number (a tenth on a span under 10). A null [onChanged] dims it.
/// The touch strip stands on the minimum tap target.
///
/// ```dart
/// LedgerSlider(label: Text('Monthly budget'), value: budget, min: 100, max: 2000, divisions: 19, format: (v) => '\$${v.round()}', onChanged: (v) => setState(() => budget = v))
/// ```
class LedgerSlider extends StatefulWidget {
  /// A slider at [value] between [min] and [max].
  const LedgerSlider({
    required this.label,
    required this.value,
    this.onChanged,
    this.onChangeEnd,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.format,
    this.unit,
    this.showLabel = true,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
    this.mouseCursor,
  }) : assert(max > min, 'a slider has a range'),
       assert(divisions == null || divisions > 0, 'divisions are at least one');

  /// What it sets: printed over the track unless [showLabel] is false, and
  /// always spoken.
  final Widget label;

  /// Whether [label] is printed (a slider beside its own text says it
  /// only to a screen reader).
  final bool showLabel;

  /// The value chosen.
  final double value;

  /// Called as the value moves; null dims the slider.
  final ValueChanged<double>? onChanged;

  /// Called with the value when a drag or a key press settles.
  final ValueChanged<double>? onChangeEnd;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// How many steps the range is cut into; null is continuous.
  final int? divisions;

  /// How a value's figure prints, in the line and to a screen reader.
  final String Function(double value)? format;

  /// The word after the figure ("pages"), spoken with every value.
  final String? unit;

  /// {@macro ledger.focusNode}
  final FocusNode? focusNode;

  /// {@macro ledger.autofocus}
  final bool autofocus;

  /// Its look, over `components.slider`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle` and `tapTargetSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(ObjectFlagProperty<Object?>.has('format', format));
    properties
      ..add(ledgerSlotProperty('label', label))
      ..add(FlagProperty('showLabel', value: showLabel, ifTrue: 'showLabel'))
      ..add(DoubleProperty('value', value))
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has(
          'onChangeEnd',
          onChangeEnd,
        ),
      )
      ..add(DoubleProperty('min', min))
      ..add(DoubleProperty('max', max))
      ..add(IntProperty('divisions', divisions, defaultValue: null))
      ..add(StringProperty('unit', unit, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
    properties.add(
      DiagnosticsProperty<MouseCursor>(
        'mouseCursor',
        mouseCursor,
        defaultValue: null,
      ),
    );
  }

  /// The cursor over the track and the knob; a [WidgetStateMouseCursor]
  /// resolves per state (disabled, dragged), as material_ui's `Slider`
  /// resolves its own. Null: a click over the track, a grab over the
  /// knob, grabbing over both while it is dragged and the basic arrow
  /// while it is off, as ui_core's `RawRangeSlider`.
  final MouseCursor? mouseCursor;

  @override
  State<LedgerSlider> createState() => _LedgerSliderState();
}

class _LedgerSliderState extends State<LedgerSlider> {
  FocusNode? _ownFocus;
  FocusNode get _focus =>
      widget.focusNode ?? (_ownFocus ??= FocusNode(debugLabel: 'LedgerSlider'));

  /// The value while a finger holds the knob.
  double? _held;
  bool _keyboard = false;

  // Whether the pointer is over the knob.
  bool _over = false;

  // Whether the focus shows, as ui_core's parts decide it: after a key, not
  // after a pointer's press. Made as the slider mounts, not at its first
  // focus: on the web ui_core then has the browser show the slider's cursor
  // over it from the start.
  late final RawFocusShown _focusShown;

  bool get _live => widget.onChanged != null;
  double get _value =>
      (_held ?? widget.value).clamp(widget.min, widget.max).toDouble();
  double get _range => widget.max - widget.min;

  @override
  void initState() {
    super.initState();
    _focusShown = RawFocusShown((shown) => setState(() => _keyboard = shown));
    _focus.addListener(_onFocus);
  }

  @override
  void didUpdateWidget(LedgerSlider old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      (old.focusNode ?? _ownFocus)?.removeListener(_onFocus);
      _focus.addListener(_onFocus);
    }
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocus);
    _ownFocus?.dispose();
    _focusShown.dispose();
    super.dispose();
  }

  void _onFocus() => _focusShown.onFocusChange(_focus.hasFocus);

  double _snap(double v) {
    final n = widget.divisions;
    final clamped = v.clamp(widget.min, widget.max).toDouble();
    if (n == null) return clamped;
    final step = _range / n;
    return widget.min + (((clamped - widget.min) / step).round() * step);
  }

  void _move(double v) {
    final next = _snap(v);
    if (next == _value && _held != null) return;
    setState(() => _held = next);
    widget.onChanged?.call(next);
  }

  void _settle() {
    final v = _value;
    setState(() => _held = null);
    widget.onChangeEnd?.call(v);
  }

  /// A key press or a screen reader's step: it moves and settles at once.
  void _nudge(double steps, {bool tenths = false}) {
    if (!_live) return;
    final each = tenths || widget.divisions == null
        ? _range / 10
        : _range / widget.divisions!;
    final v = _snap(_value + steps * each);
    widget.onChanged?.call(v);
    widget.onChangeEnd?.call(v);
  }

  void _jump(double v) {
    if (!_live) return;
    widget.onChanged?.call(v);
    widget.onChangeEnd?.call(v);
  }

  double _valueAt(double dx, double width, bool rtl) {
    final span = width - 2 * _Track.knob;
    var f = ((dx - _Track.knob) / span).clamp(0.0, 1.0);
    if (rtl) f = 1 - f;
    return widget.min + f * _range;
  }

  /// A value's figure, as a screen reader hears it and the line prints it.
  String _figure(double v) {
    final format = widget.format;
    if (format != null) return format(v);
    if (widget.min == 0 && widget.max == 1) return '${(v * 100).round()}%';
    return v == v.roundToDouble() || _range >= 10
        ? '${v.round()}'
        : v.toStringAsFixed(1);
  }

  String _spoken(double v) =>
      widget.unit == null ? _figure(v) : '${_figure(v)} ${widget.unit}';

  // One cursor from the slider's state, as ui_core's RawRangeSlider: the
  // given one at the state; else the arrow while off, grabbing while dragged
  // (over the knob and the track alike: a quick hand is past the knob
  // before a frame brings it), a grab over the knob, a click elsewhere.
  MouseCursor _cursor({required bool thumb}) {
    final enabled = widget.onChanged != null;
    final given = widget.mouseCursor;
    if (given != null) {
      return WidgetStateProperty.resolveAs<MouseCursor>(given, {
        if (!enabled) WidgetState.disabled,
        if (enabled && _held != null) WidgetState.dragged,
      });
    }
    if (!enabled) return SystemMouseCursors.basic;
    if (_held != null) return SystemMouseCursors.grabbing;
    return thumb ? SystemMouseCursors.grab : SystemMouseCursors.click;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final value = _value;
    final fraction = (value - widget.min) / _range;
    final so = LedgerStyleOf(
      [widget.style, t.components.slider],
      {if (!_live) WidgetState.disabled, if (_keyboard) WidgetState.focused},
    );
    final strip = LayoutBuilder(
      builder: (context, box) => MouseRegion(
        cursor: _cursor(thumb: false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: _live
              ? (d) {
                  _focus.requestFocus();
                  _move(_valueAt(d.localPosition.dx, box.maxWidth, rtl));
                }
              : null,
          onTapUp: _live ? (_) => _settle() : null,
          onTapCancel: _live ? _settle : null,
          onHorizontalDragStart: _live
              ? (d) => _move(_valueAt(d.localPosition.dx, box.maxWidth, rtl))
              : null,
          onHorizontalDragUpdate: _live
              ? (d) => _move(_valueAt(d.localPosition.dx, box.maxWidth, rtl))
              : null,
          onHorizontalDragEnd: _live ? (_) => _settle() : null,
          child: ConstrainedBox(
            constraints: so.sized(
              BoxConstraints.tightFor(
                height: (so.tapTargetSize ?? RawTapTargets.of(context).sizeOn())
                    .height,
                width: double.infinity,
              ),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Under a pointer the knob's paper goes toward the ink, in
                // Ledger's one motion.
                LedgerEase(
                  value: _over && _live && _held == null
                      ? LedgerPointerWash.depth
                      : 0,
                  builder: (context, wash, _) => CustomPaint(
                    painter: _Track(
                      fraction: fraction,
                      rtl: rtl,
                      divisions: widget.divisions,
                      rule: so.foregroundColor ?? t.textPrimary,
                      dots: so.sideColor ?? t.textTertiary,
                      tick: so.side?.color ?? t.borderStrong,
                      paper: Color.lerp(
                        so.backgroundColor ?? t.surface,
                        t.textPrimary,
                        wash,
                      )!,
                      focus: _keyboard ? t.textPrimary : null,
                    ),
                  ),
                ),
                // The knob grabs: a region over it, where _Track puts it.
                LayoutBuilder(
                  builder: (context, track) => Stack(
                    children: [
                      Positioned(
                        left:
                            (rtl ? 1 - fraction : fraction) *
                            (track.maxWidth - 2 * _Track.knob),
                        width: 2 * _Track.knob,
                        top: 0,
                        bottom: 0,
                        child: MouseRegion(
                          cursor: _cursor(thumb: true),
                          onEnter: (_) => setState(() => _over = true),
                          onExit: (_) => setState(() => _over = false),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    final keys = <LogicalKeyboardKey, VoidCallback>{
      LogicalKeyboardKey.arrowRight: () => _nudge(rtl ? -1 : 1),
      LogicalKeyboardKey.arrowUp: () => _nudge(1),
      LogicalKeyboardKey.arrowLeft: () => _nudge(rtl ? 1 : -1),
      LogicalKeyboardKey.arrowDown: () => _nudge(-1),
      LogicalKeyboardKey.pageUp: () => _nudge(1, tenths: true),
      LogicalKeyboardKey.pageDown: () => _nudge(-1, tenths: true),
      LogicalKeyboardKey.home: () => _jump(widget.min),
      LogicalKeyboardKey.end: () => _jump(widget.max),
    };
    return Opacity(
      opacity: _live ? 1 : _off,
      child: Semantics(
        slider: true,
        enabled: _live,
        label: ledgerTextOf(widget.label),
        value: _spoken(value),
        increasedValue: _spoken(_snap(value + _stepOf())),
        decreasedValue: _spoken(_snap(value - _stepOf())),
        onIncrease: _live ? () => _nudge(1) : null,
        onDecrease: _live ? () => _nudge(-1) : null,
        // The focus says itself on the slider's own node: a focus that comes
        // through the node (the browser's on the web, a reader's anywhere)
        // reaches the slider, and the double rule shows.
        child: Focus(
          focusNode: _focus,
          autofocus: widget.autofocus,
          canRequestFocus: _live,
          skipTraversal: !_live,
          onKeyEvent: (node, event) {
            if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
              return KeyEventResult.ignored;
            }
            final act = keys[event.logicalKey];
            if (!_live || act == null) return KeyEventResult.ignored;
            act();
            return KeyEventResult.handled;
          },
          child: ExcludeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.showLabel)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(
                        child: ledgerText(
                          widget.label,
                          upper: true,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: so.textStyleOver(
                            t.label.colored(t.textSecondary),
                          ),
                        ),
                      ),
                      Text.rich(
                        TextSpan(
                          text: _figure(value),
                          style: so.textStyleIn(
                            t.amount,
                            so.foregroundColor ?? t.textPrimary,
                          ),
                          children: [
                            if (widget.unit != null)
                              TextSpan(
                                text: ' ${widget.unit}',
                                style: so.textStyleOver(
                                  t.bodySmall.colored(t.textSecondary),
                                ),
                              ),
                          ],
                        ),
                        maxLines: 1,
                      ),
                    ],
                  ),
                strip,
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// What one step of the screen reader's increase moves.
  double _stepOf() =>
      widget.divisions == null ? _range / 10 : _range / widget.divisions!;

  static const double _off = .45;
}

/// The track, its dot leader, the ticks of a stepped one and the knob, in
/// one pass: the dark rule 2 thick, the
/// leader's dots 5 apart as the leader tiles them, the knob 22 across.
class _Track extends CustomPainter {
  _Track({
    required this.fraction,
    required this.rtl,
    required this.divisions,
    required this.rule,
    required this.dots,
    required this.tick,
    required this.paper,
    required this.focus,
  });

  /// How far along the range the knob stands.
  final double fraction;
  final bool rtl;
  final int? divisions;
  final Color rule;
  final Color dots;
  final Color tick;
  final Color paper;

  /// The double rule under the knob while the keyboard holds focus.
  final Color? focus;

  /// The knob's radius.
  static const double knob = 11;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final span = size.width - 2 * knob;
    double at(double f) => knob + (rtl ? 1 - f : f) * span;
    final x = at(fraction);
    final rulePaint = Paint()
      ..color = rule
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    // The ink rule from the track's start up to the knob, the leader beyond.
    final from = rtl ? size.width : 0.0;
    canvas.drawLine(Offset(from, y), Offset(x, y), rulePaint);
    final dot = Paint()..color = dots;
    const pitch = LedgerChromeMetrics.leaderPitch;
    final reach = rtl ? 0.0 : size.width;
    final step = rtl ? -pitch : pitch;
    for (
      var d = x + (rtl ? -1 : 1) * (knob + 5);
      rtl ? d >= reach : d <= reach;
      d += step
    ) {
      canvas.drawCircle(Offset(d, y), .9, dot);
    }
    final n = divisions;
    if (n != null && n <= 20) {
      final ticks = Paint()
        ..color = tick
        ..strokeWidth = 1;
      for (var i = 0; i <= n; i++) {
        final tx = at(i / n);
        canvas.drawLine(Offset(tx, y + 15), Offset(tx, y + 19), ticks);
      }
    }
    // The knob: the paper in a ring of the ink, flat on the rule (only a slip
    // of paper rises in Ledger, never a control).
    canvas
      ..drawCircle(Offset(x, y), knob, Paint()..color = paper)
      ..drawCircle(
        Offset(x, y),
        knob - .75,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = rule,
      );
    if (focus != null) {
      // The accountant's double rule under the knob, as under any focused
      // Ledger control.
      const line = LedgerChromeMetrics.focusRing;
      const gap = LedgerChromeMetrics.focusGap;
      final ink = Paint()..color = focus!;
      final top = y + knob + 2 * gap;
      for (final at in [top, top + line + gap]) {
        canvas.drawRect(Rect.fromLTWH(x - knob, at, 2 * knob, line), ink);
      }
    }
  }

  @override
  bool shouldRepaint(_Track old) =>
      old.fraction != fraction ||
      old.rtl != rtl ||
      old.divisions != divisions ||
      old.rule != rule ||
      old.dots != dots ||
      old.tick != tick ||
      old.paper != paper ||
      old.focus != focus;
}
