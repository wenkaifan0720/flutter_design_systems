// More pickers: a range slider, a colour picker, an inline calendar and a date range picker. They stand on
// ui_core's behaviour (two handles that never cross, the colour's channels, the month's keys and ranges); this file
// draws them in Retro Desktop's hand.
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/semantics.dart' show SemanticsValidationResult;

import 'fields_more.dart' show RetroDesktopFormField;

import 'package:ui_core/ui_core.dart';

import 'controls.dart';

import 'glyphs.dart';
import 'parts/caps.dart';
import 'parts/face.dart';
import 'parts/common.dart';
import 'parts/layout.dart' show RetroDesktopReach;
import 'parts/month_name.dart';
import 'parts/named_ranges.dart';
import 'format.dart' show RetroDesktopFormat;
import 'press.dart';
import 'theme.dart';
import 'tokens.dart';
import 'parts/words.dart';
import 'component_themes.dart' show RetroDesktopStyle;

export 'package:ui_core/ui_core.dart' show RawCalendarUnit, RawNamedDateRange;

/// The thumb of a slider, with its focus.
// A slider's grip at its own size (16 by 24), the focus ring round it.
Widget _gripWithRing(RetroDesktopThemeData t, Set<WidgetState> states) =>
    SizedBox(
      width: 16,
      height: 24,
      child: RetroDesktopHighlight(
        shape: t.shapes.small,
        focused: states.contains(WidgetState.focused),
        child: Builder(
          builder: (context) => CustomPaint(
            painter: _Grip(
              t,
              states,
              rtl: Directionality.of(context) == TextDirection.rtl,
            ),
          ),
        ),
      ),
    );

class _Grip extends CustomPainter {
  const _Grip(this.t, this.states, {required this.rtl});
  final RetroDesktopThemeData t;
  final Set<WidgetState> states;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final c = t.colors;
    final held = states.contains(WidgetState.pressed);
    final box = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: 16,
      height: 24,
    );
    if (t.chisel) {
      canvas.drawRect(
        box,
        Paint()..color = held ? retroDesktopChiselHeldBox(c) : c.platinum,
      );
      retroDesktopPaintChiselRect(
        canvas,
        box,
        retroDesktopChiselEdge(c, pressed: held),
        litFromRight: rtl,
      );
      return;
    }
    final shape = t.shapes.small.copyWith(
      side: BorderSide(color: c.control, width: t.strokes.regular),
    );
    canvas.drawPath(
      shape.getOuterPath(box),
      Paint()
        ..color = held
            ? (c.brightness == Brightness.dark ? c.platinum : c.platinumDark)
            : c.platinumLight,
    );
    shape.paint(canvas, box);
    for (var dx = -3.0; dx <= 3; dx += 3) {
      canvas.drawLine(
        Offset(box.center.dx + dx, box.top + 6),
        Offset(box.center.dx + dx, box.bottom - 6),
        Paint()..color = c.bevelDark,
      );
    }
  }

  @override
  bool shouldRepaint(_Grip old) =>
      old.t != t || old.rtl != rtl || !setEquals(old.states, states);
}

/// Paints the track of a slider.
class _Groove extends CustomPainter {
  const _Groove(this.t, this.start, this.end, {required this.rtl});
  final RetroDesktopThemeData t;
  final double start, end;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final c = t.colors;
    final groove = Rect.fromLTWH(0, (size.height - 6) / 2, size.width, 6);
    canvas.drawRect(groove, Paint()..color = c.paper);
    double x(double f) => groove.left + groove.width * (rtl ? 1 - f : f);
    final a = x(start), b = x(end);
    canvas.drawRect(
      Rect.fromLTRB(
        math.min(a, b),
        groove.top + 1,
        math.max(a, b),
        groove.bottom - 1,
      ),
      Paint()..color = c.highlight,
    );
    if (t.chisel) {
      retroDesktopPaintChiselRect(
        canvas,
        groove,
        retroDesktopChiselEdge(c, sunken: true),
        litFromRight: rtl,
      );
    } else {
      canvas.drawRect(
        groove.deflate(.5),
        Paint()
          ..color = c.control
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    }
  }

  @override
  bool shouldRepaint(_Groove old) =>
      old.t != t || old.start != start || old.end != end || old.rtl != rtl;
}

/// A slider with two thumbs for a range, such as a price from and to.
///
/// ```dart
/// RetroDesktopRangeSlider(label: Text('Price'), values: const RawRangeValues(20, 80), max: 100, onChanged: (_) {})
/// ```
class RetroDesktopRangeSlider extends StatelessWidget {
  /// A slider that shows [values].
  const RetroDesktopRangeSlider({
    super.key,
    this.style,
    required this.values,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.label,
    this.valueLabel,
    this.startLabel,
    this.endLabel,
  }) : assert(divisions == null || divisions > 0);

  /// The two values.
  final RawRangeValues values;

  /// Called with the new values; null disables it.
  final ValueChanged<RawRangeValues>? onChanged;

  /// The least value.
  final double min;

  /// The greatest value.
  final double max;

  /// Into how many steps it is divided; null for none.
  final int? divisions;

  /// The label above it.
  final Widget? label;

  /// Writes a value for a screen reader; null writes the number.
  final String Function(double value)? valueLabel;

  /// The name of the first thumb for a screen reader; null takes one in the app's language.
  final String? startLabel;

  /// The name of the second thumb for a screen reader; null takes one in the app's language.
  final String? endLabel;

  /// {@macro retro_desktop.style}
  ///
  /// Doesn't use `sideColor`, `overlayColor`, `alignment`, `mouseCursor`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) => retroDesktopPartStyled(
    context,
    component: RetroDesktopTheme.of(context).sliderTheme,
    style: style,
    child: _bare(context),
  );

  Widget _bare(BuildContext context) {
    final t = retroDesktopThemeHere(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final reach = RetroDesktopReach.least(context);
    final slider = Opacity(
      opacity: onChanged == null ? .5 : 1,
      child: RawRangeSlider(
        values: values,
        onChanged: onChanged,
        min: min,
        max: max,
        divisions: divisions,
        thumbSize: Size(reach, reach),
        semanticFormatterCallback: valueLabel,
        startLabel:
            startLabel ??
            RawWidgetsLocalizations.of(context).rangeSliderStartLabel,
        endLabel:
            endLabel ?? RawWidgetsLocalizations.of(context).rangeSliderEndLabel,
        trackBuilder: (context, track) => SizedBox(
          height: 32,
          child: CustomPaint(
            painter: _Groove(t, track.start, track.end, rtl: rtl),
          ),
        ),
        // The handle centres its thumb loosely: the grip takes its own size,
        // so the ring has an outline to follow (just outside it: a grip is too
        // small to hold Chisel's dots).
        thumbBuilder: (context, index, states) => _gripWithRing(t, states),
      ),
    );
    // Each grip reaches a control's reach across, so the range's track starts half a reach
    // in from its sides; the slider's starts half its 20 px grip in. The range
    // stands the difference wider than its room each way, so the two tracks
    // start and end on one x down a column.
    final outset = reach / 2 - 10;
    final ranged = LayoutBuilder(
      builder: (context, room) => !room.hasBoundedWidth || outset <= 0
          ? slider
          : SizedBox(
              width: room.maxWidth,
              height: reach,
              child: OverflowBox(
                minWidth: room.maxWidth + 2 * outset,
                maxWidth: room.maxWidth + 2 * outset,
                child: slider,
              ),
            ),
    );
    if (label == null) return ranged;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: RetroDesktopSlotText(label!, style: t.textTheme.body),
        ),
        const SizedBox(height: RetroDesktopSpacing.s4),
        ranged,
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RetroDesktopStyle>(
        'style',
        style,
        defaultValue: null,
      ),
    );
    properties
      ..add(DiagnosticsProperty<RawRangeValues>('values', values))
      ..add(
        ObjectFlagProperty<ValueChanged<RawRangeValues>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(DoubleProperty('min', min, defaultValue: 0))
      ..add(DoubleProperty('max', max, defaultValue: 1))
      ..add(IntProperty('divisions', divisions, defaultValue: null))
      ..add(
        StringProperty(
          'label',
          retroDesktopPlainText(label),
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<String Function(double value)>.has(
          'valueLabel',
          valueLabel,
        ),
      )
      ..add(StringProperty('startLabel', startLabel, defaultValue: null))
      ..add(StringProperty('endLabel', endLabel, defaultValue: null));
  }
}

/// A colour picker: an area for the colour, a slider for the hue, and a field for the hex code.
///
/// Give it a [value], or a [controller] to set and read the colour from outside.
///
/// ```dart
/// RetroDesktopColorPicker(value: RetroDesktopTheme.of(context).colors.highlight, onChanged: (color) {})
/// ```
class RetroDesktopColorPicker extends StatelessWidget {
  /// A picker that shows [value] or the colour of [controller].
  const RetroDesktopColorPicker({
    super.key,
    this.style,
    this.controller,
    this.value,
    this.onChanged,
    this.showAlpha = false,
    this.areaHeight = 160,
  }) : assert(
         controller == null || value == null,
         'A controller holds the colour: give the colour to the controller.',
       );

  /// Holds the colour. Dispose it yourself; null lets the picker keep its own, which starts at [value].
  final RawColorController? controller;

  /// The colour, without a [controller]; null starts with black.
  final Color? value;

  /// Called when the colour changes, but not when you give another [value].
  final ValueChanged<Color>? onChanged;

  /// Whether there is a slider for the opacity.
  final bool showAlpha;

  /// The height of the area for the colour.
  final double areaHeight;

  /// {@macro retro_desktop.style}
  ///
  /// Doesn't use `sideColor`, `overlayColor`, `alignment`, `mouseCursor`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) => retroDesktopPartStyled(
    context,
    component: RetroDesktopTheme.of(context).colorPickerTheme,
    style: style,
    child: _bare(context),
  );

  Widget _bare(BuildContext context) => _ColorPickerHost(this);

  // The picker over [controller], the handed-in one or its own.
  Widget _draw(BuildContext context, RawColorController controller) {
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    Widget well(Widget child) => DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: ShapeDecoration(
        shape: t.shapes.small.copyWith(
          side: BorderSide(color: c.control, width: t.strokes.regular),
        ),
      ),
      child: child,
    );
    // A strip reaches as a control does (a finger's floor on a phone, the
    // desk's reach under a pointer), its 14 drawn in the middle, as the range
    // slider's grips do.
    final reach = RetroDesktopReach.least(context);
    final picker = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: areaHeight,
          child: RawColorArea(
            controller: controller,
            builder: (context, area) => well(
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFFFFFFFF),
                      HSVColor.fromAHSV(1, area.color.hue, 1, 1).toColor(),
                    ],
                  ),
                ),
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x00000000), Color(0xFF000000)],
                    ),
                  ),
                  child: SizedBox.expand(),
                ),
              ),
            ),
            thumbBuilder: (context, area) => RetroDesktopHighlight(
              shape: const RoundedRectangleBorder(),
              focused: area.states.contains(WidgetState.focused),
              // The mark stays whole inside the field: at an edge it steps in
              // by its half (at full brightness, centred on the field's top,
              // half of it hung over the frame).
              child: Transform.translate(
                offset: Offset(
                  (1 - 2 * area.color.saturation) * 7,
                  (2 * area.color.value - 1) * 7,
                ),
                child: Center(
                  child: SizedBox.square(
                    dimension: 12,
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        color: area.color.toColor(),
                        shape: t.shapes.small.copyWith(
                          side: const BorderSide(
                            color: Color(0xFFFFFFFF),
                            width: 2,
                          ),
                        ),
                        shadows: const [
                          BoxShadow(color: Color(0xFF000000), spreadRadius: 1),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        for (final strip in [
          RawColorChannel.hue,
          if (showAlpha) RawColorChannel.alpha,
        ])
          RawColorSlider(
            controller: controller,
            channel: strip,
            thumbSize: Size.square(reach),
            trackBuilder: (context, channel, color) => SizedBox(
              height: 14,
              child: well(
                DecoratedBox(
                  decoration: BoxDecoration(
                    // From the start edge, as the thumb runs: right to left, the rainbow mirrors with it.
                    gradient: LinearGradient(
                      begin: AlignmentDirectional.centerStart,
                      end: AlignmentDirectional.centerEnd,
                      colors: channel == RawColorChannel.alpha
                          ? [
                              color.toColor().withAlpha(0),
                              color.toColor().withAlpha(255),
                            ]
                          : [
                              for (var h = 0; h <= 360; h += 60)
                                HSVColor.fromAHSV(
                                  1,
                                  h.toDouble(),
                                  1,
                                  1,
                                ).toColor(),
                            ],
                    ),
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
            thumbBuilder: (context, states) => _gripWithRing(t, states),
          ),
        const SizedBox(height: RetroDesktopSpacing.s8),
        ListenableBuilder(
          listenable: controller,
          builder: (context, _) => Row(
            children: [
              SizedBox.square(
                dimension: 24,
                child: well(ColoredBox(color: controller.color)),
              ),
              const SizedBox(width: RetroDesktopSpacing.s8),
              Text(
                controller.hex,
                style: t.textTheme
                    .mono(13, 16)
                    .copyWith(
                      color: retroDesktopThemeHere(context).colors.text,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
    // From 600 up the shade field keeps a month's width at its column's
    // start, as the calendar beside it does.
    if (MediaQuery.widthOf(context) < 600) return picker;
    return Align(
      alignment: AlignmentDirectional.topStart,
      widthFactor: 1,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: picker,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RetroDesktopStyle>(
        'style',
        style,
        defaultValue: null,
      ),
    );
    properties
      ..add(
        DiagnosticsProperty<RawColorController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(ColorProperty('value', value, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<Color>>.has('onChanged', onChanged))
      ..add(FlagProperty('showAlpha', value: showAlpha, ifTrue: 'showAlpha'))
      ..add(DoubleProperty('areaHeight', areaHeight, defaultValue: 160));
  }
}

// A colour picker's controller: the handed-in one, or one of its own made from
// the picker's value and disposed with it. Reports each change to onChanged.
class _ColorPickerHost extends StatefulWidget {
  const _ColorPickerHost(this.picker);

  final RetroDesktopColorPicker picker;

  @override
  State<_ColorPickerHost> createState() => _ColorPickerHostState();
}

class _ColorPickerHostState extends State<_ColorPickerHost> {
  RawColorController? _own;
  // Set while the picker moves to a new value, which is not reported.
  bool _following = false;

  RawColorController get _controller => widget.picker.controller ?? _own!;

  @override
  void initState() {
    super.initState();
    if (widget.picker.controller == null) {
      _own = RawColorController(widget.picker.value ?? const Color(0xFF000000));
    }
    _controller.addListener(_changed);
  }

  @override
  void didUpdateWidget(_ColorPickerHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    final handed = widget.picker.controller;
    if (handed != oldWidget.picker.controller) {
      final old = oldWidget.picker.controller ?? _own!;
      old.removeListener(_changed);
      if (handed == null) {
        // Its own starts where the handed-in one was, unless a value is given.
        _own = RawColorController(widget.picker.value ?? old.color);
      } else {
        _own?.dispose();
        _own = null;
      }
      _controller.addListener(_changed);
    }
    final own = _own;
    final value = widget.picker.value;
    if (own != null &&
        value != null &&
        value != oldWidget.picker.value &&
        value != own.color) {
      _following = true;
      own.color = value;
      _following = false;
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_changed);
    _own?.dispose();
    super.dispose();
  }

  void _changed() {
    if (!_following) widget.picker.onChanged?.call(_controller.color);
  }

  @override
  Widget build(BuildContext context) =>
      widget.picker._draw(context, _controller);
}

bool _isLit(RawCalendarDayDetails day) =>
    day.selected || day.isRangeStart || day.isRangeEnd || day.isPreviewEnd;

Color _inkOf(RetroDesktopThemeData t, RawCalendarDayDetails day) => _isLit(day)
    ? t.colors.onHighlight
    : (!day.enabled || !day.inMonth)
    ? t.colors.textTertiary
    : t.colors.text;

/// The number of a day, or the name of a month, a quarter or a year.
Widget _figure(BuildContext context, RawCalendarDayDetails day) {
  final t = RetroDesktopTheme.of(context);
  final Widget label = Center(
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: RetroDesktopCaps(
        Text(
          day.label,
          style: t.textTheme.body.copyWith(color: _inkOf(t, day)),
          maxLines: 1,
          softWrap: false,
        ),
      ),
    ),
  );
  return DecoratedBox(
    decoration: day.isToday && !_isLit(day)
        ? ShapeDecoration(
            shape: t.shapes.small.copyWith(
              side: BorderSide(color: t.colors.text, width: t.strokes.regular),
            ),
          )
        : const BoxDecoration(),
    child: day.unit.index > RawCalendarUnit.week.index
        ? Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: RetroDesktopSpacing.s4,
            ),
            child: label,
          )
        // The month's numbers shrink together to their cells, the widest with a
        // gap either side, rather than running into each other (twice the text
        // size on a phone read "21222324", and 4 px apart "1920" still read as
        // one number), as Flutter's own calendar caps its day numbers.
        : LayoutBuilder(
            builder: (context, box) {
              if (!box.hasBoundedWidth) return label;
              var number = label;
              final widest = _widestDay(context, t.textTheme.body);
              final room = box.maxWidth - 2 * _dayGap;
              final size = t.textTheme.body.fontSize ?? 14;
              final scale = MediaQuery.textScalerOf(context).scale(size) / size;
              if (widest > 0 && widest * scale > room) {
                number = MediaQuery.withClampedTextScaling(
                  maxScaleFactor: math.max(.5, room / widest),
                  child: number,
                );
              }
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: RetroDesktopSpacing.s2,
                ),
                child: number,
              );
            },
          ),
  );
}

/// A day of a calendar, or a week with its [days], or a month, a quarter or a year.
Widget _day(
  BuildContext context,
  RawCalendarDayDetails day,
  Set<WidgetState> states, [
  Widget? days,
]) {
  final t = RetroDesktopTheme.of(context);
  final c = t.colors;
  final lit = _isLit(day);
  final tint = !lit && (day.inRange || day.inPreview);
  var cell = days ?? _figure(context, day);
  if (states.contains(WidgetState.pressed) && !lit) {
    cell = retroDesktopHeldWell(t, held: true, child: cell);
  }
  if (lit || tint) {
    // Its edges on whole pixels, so that a week's band is one piece.
    cell = ColoredBox(
      color: lit ? c.highlight : c.highlightContainer,
      isAntiAlias: false,
      child: cell,
    );
  }
  return RetroDesktopHighlight(
    shape: const RoundedRectangleBorder(),
    focused: states.contains(WidgetState.focused),
    inside: true,
    insideColor: lit ? c.onHighlight : null,
    child: SizedBox(
      height: math.max(
        math.max(32, RetroDesktopReach.least(context)),
        day.unit.index > RawCalendarUnit.week.index
            ? RetroDesktopPeriodHeight.of(context)
            : 0,
      ),
      child: cell,
    ),
  );
}

/// What a press chooses in a calendar. The days of a week are only its numbers, as the week is the button.
Widget _dayOrPeriod(
  BuildContext context,
  RawCalendarDayDetails day,
  Set<WidgetState> states,
) => switch (day.unit) {
  RawCalendarUnit.day => _day(context, day, states),
  RawCalendarUnit.week => SizedBox(
    height: math.max(32, RetroDesktopReach.least(context)),
    child: _figure(context, day),
  ),
  // Where the page of the months is as high as that of the days, each keeps its own height.
  _ => Center(heightFactor: 1, child: _day(context, day, states)),
};

/// The number of a week beside it.
Widget _weekNumber(BuildContext context, int number, String label) {
  final t = RetroDesktopTheme.of(context);
  return Center(
    heightFactor: 1,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        label,
        maxLines: 1,
        style: t.textTheme.small.copyWith(color: t.colors.textSecondary),
      ),
    ),
  );
}

Widget _monthHead(
  BuildContext context,
  RawCalendarHeaderDetails h, {
  bool back = true,
  bool on = true,
}) {
  final words = RawWidgetsLocalizations.of(context);
  final isOfDays = h.unit.index <= RawCalendarUnit.week.index;
  // Months side by side step from their outer ends: the first month's head
  // has the step back, the last's the step on. An inner step keeps its room,
  // unseen, so every month's name stands on its grid's middle.
  Widget step(bool shown, Widget button) => shown
      ? button
      : ExcludeSemantics(
          child: Visibility.maintain(visible: false, child: button),
        );
  return Padding(
    padding: const EdgeInsets.only(bottom: RetroDesktopSpacing.s4),
    // The month between its two steps, one group in the middle.
    child: Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          step(
            back,
            RetroDesktopIconButton(
              // The arrows point the way the months run: the other way right to left.
              const RetroDesktopGlyph(RawGlyph.chevronStart),
              semanticLabel: isOfDays
                  ? words.previousMonthTooltip
                  : h.previousLabel,
              onPressed: h.previous,
            ),
          ),
          Flexible(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: RetroDesktopSpacing.s6,
              ),
              child: RetroDesktopMonthName(h.label, onPressed: h.zoomOut),
            ),
          ),
          step(
            on,
            RetroDesktopIconButton(
              const RetroDesktopGlyph(RawGlyph.chevronEnd),
              semanticLabel: isOfDays ? words.nextMonthTooltip : h.nextLabel,
              onPressed: h.next,
            ),
          ),
        ],
      ),
    ),
  );
}

// The room either side of a day's number, so two numbers side by side never
// read as one.
const double _dayGap = 4;

// The widest of a month's day numbers in [style] at the plain text size, by
// locale and style: measured once, not in each of the month's 42 cells, and
// again in a font that arrives.
final Map<(String, TextStyle), double> _dayWidths = () {
  final widths = <(String, TextStyle), double>{};
  PaintingBinding.instance.systemFonts.addListener(widths.clear);
  return widths;
}();

double _widestDay(BuildContext context, TextStyle style) {
  final words = RawWidgetsLocalizations.of(context);
  final key = (Localizations.localeOf(context).toString(), style);
  return _dayWidths[key] ??= () {
    var most = 0.0;
    for (var d = 1; d <= 31; d++) {
      final tp = TextPainter(
        text: TextSpan(text: words.formatDecimal(d), style: style),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();
      most = math.max(most, tp.width);
      tp.dispose();
    }
    return most;
  }();
}

Widget _weekday(BuildContext context, int weekday, String label) {
  final t = retroDesktopThemeHere(context);
  final style = t.textTheme.small.copyWith(color: t.colors.textSecondary);
  // The week's days show their narrow names ("S", Chinese's 一), all seven,
  // once any of the short ones is wider than its column, as the date
  // picker's do (twice the text size on a phone broke "Su" into "S" over
  // "u"; chosen name by name, the head read "Su M Tu W").
  final names = RawWidgetsLocalizations.of(context);
  return LayoutBuilder(
    builder: (context, box) {
      var fits = true;
      if (box.hasBoundedWidth) {
        for (final name in {
          label,
          for (var d = 1; d <= 7; d++) names.formatShortWeekday(d),
        }) {
          final tp = TextPainter(
            text: TextSpan(text: name, style: style),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
            maxLines: 1,
          )..layout();
          if (tp.width > box.maxWidth - 4) fits = false;
          tp.dispose();
          if (!fits) break;
        }
      }
      return Center(
        child: Text(
          fits ? label : names.formatNarrowWeekday(weekday),
          style: style,
          maxLines: 1,
          softWrap: false,
        ),
      );
    },
  );
}

/// A calendar for one day, several days or a range, with one month or more.
///
/// For one day, give it [firstDate], [lastDate], a [value] and [onChanged]; for more than that, a [controller]. With a
/// [RawCalendarUnit] it is for whole weeks, months, quarters or years. With a keyboard, the arrow keys move between the
/// days.
///
/// ```dart
/// RetroDesktopCalendar(firstDate: DateTime(2026), lastDate: DateTime(2030), value: DateTime(2026, 11, 6), onChanged: (day) {})
/// ```
class RetroDesktopCalendar extends StatelessWidget {
  /// A calendar for one day, or for what [controller] chooses.
  const RetroDesktopCalendar({
    super.key,
    this.style,
    this.controller,
    this.firstDate,
    this.lastDate,
    this.value,
    this.months = 1,
    this.onChanged,
    this.unit = RawCalendarUnit.day,
    this.firstWeekday,
    this.showWeekNumbers,
    this.minDayWidth = 36,
    this.autofocus = false,
  }) : assert(minDayWidth > 0),
       assert(
         controller != null || (firstDate != null && lastDate != null),
         'Without a controller, a calendar takes a firstDate and a lastDate.',
       ),
       assert(
         controller == null ||
             (firstDate == null && lastDate == null && value == null),
         'A controller holds the limits and the choice: give them to it.',
       );

  /// Holds what is chosen, the month and the limits, for a range or several days. Dispose it yourself; null chooses one
  /// day between [firstDate] and [lastDate].
  final RawCalendarController? controller;

  /// The first day that can be chosen; null with a [controller].
  final DateTime? firstDate;

  /// The last day that can be chosen; null with a [controller].
  final DateTime? lastDate;

  /// The chosen day; null with a [controller].
  final DateTime? value;

  /// How many months are beside each other.
  final int months;

  /// Called with the day that is pressed. With a [controller], read the whole range from that.
  final ValueChanged<DateTime>? onChanged;

  /// What is chosen, without a [controller]: a day, or a whole week, month, quarter or year.
  final RawCalendarUnit unit;

  /// The first day of the week, such as `DateTime.monday`; null follows the language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it. Null shows the numbers where weeks are chosen.
  final bool? showWeekNumbers;

  /// Whether the chosen day, or else today, takes the focus when the calendar first appears.
  final bool autofocus;

  /// The least width of a day.
  final double minDayWidth;

  /// The space between two months.
  static const double _monthGap = 16;

  /// {@macro retro_desktop.style}
  ///
  /// Also uses `tapTargetSize`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) => _CalendarHost(this);

  // The calendar over [controller], the handed-in one or its own.
  Widget _draw(BuildContext context, RawCalendarController controller) {
    final t = RetroDesktopTheme.of(context);
    // Seven days reach a finger's width on a phone only with a narrow margin.
    const pad = 4.0;
    // Under a finger a day is at least the touch floor wide, and no wider than its seventh where seven of them fit
    // (a day overhanging its seventh would be outlined past where a tap reaches it, over the next day's edge).
    final day = math.max(
      minDayWidth,
      RetroDesktopReach.padsAcross(context)
          ? RawTapTargets.of(context).sizeOn().width
          : RetroDesktopReach.least(context),
    );
    final numbers = showWeekNumbers ?? controller.unit == RawCalendarUnit.week;
    final box = retroDesktopSunkenBox(
      style: style,
      component: RetroDesktopTheme.of(context).calendarTheme,
      context,
      states: const {},
      padding: const EdgeInsets.all(pad),
      child: RawCalendarDatePicker(
        controller: controller,
        months: months,
        onChanged: onChanged,
        autofocus: autofocus,
        firstWeekday: firstWeekday,
        showWeekNumbers: numbers,
        weekNumberBuilder: _weekNumber,
        minDayWidth: day,
        dayBuilder: _dayOrPeriod,
        weekBuilder: (context, week, states, days) =>
            _day(context, week, states, days),
        headerBuilder: (context, h) => _monthHead(
          context,
          h,
          back: h.index == 0,
          on: h.index == months - 1,
        ),
        weekdayBuilder: _weekday,
        monthsBuilder: (context, grids) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, grid) in grids.indexed) ...[
              if (i > 0) const SizedBox(width: _monthGap),
              Expanded(child: grid),
            ],
          ],
        ),
      ),
    );
    // From 600 up a month keeps its own width (seven days), at its column's
    // start, rather than its column's.
    if (MediaQuery.widthOf(context) < 600) return box;
    final rim = retroDesktopEdgeWidth(t);
    return Align(
      alignment: AlignmentDirectional.topStart,
      widthFactor: 1,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth:
              months * (numbers ? 8 : 7) * day +
              (months - 1) * _monthGap +
              2 * (pad * t.density.horizontal + rim),
        ),
        child: box,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RetroDesktopStyle>(
        'style',
        style,
        defaultValue: null,
      ),
    );
    properties
      ..add(
        DiagnosticsProperty<RawCalendarController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<DateTime>(
          'firstDate',
          firstDate,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<DateTime>('lastDate', lastDate, defaultValue: null),
      )
      ..add(DiagnosticsProperty<DateTime>('value', value, defaultValue: null))
      ..add(IntProperty('months', months, defaultValue: 1))
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime>>.has('onChanged', onChanged),
      )
      ..add(
        EnumProperty<RawCalendarUnit>(
          'unit',
          unit,
          defaultValue: RawCalendarUnit.day,
        ),
      )
      ..add(IntProperty('firstWeekday', firstWeekday, defaultValue: null))
      ..add(
        DiagnosticsProperty<bool>(
          'showWeekNumbers',
          showWeekNumbers,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(DoubleProperty('minDayWidth', minDayWidth, defaultValue: 36));
  }
}

// A calendar's controller: the handed-in one, or one of its own for a single
// day between the calendar's first and last dates, disposed with it.
class _CalendarHost extends StatefulWidget {
  const _CalendarHost(this.calendar);

  final RetroDesktopCalendar calendar;

  @override
  State<_CalendarHost> createState() => _CalendarHostState();
}

class _CalendarHostState extends State<_CalendarHost> {
  RawCalendarController? _own;

  RawCalendarController get _controller => widget.calendar.controller ?? _own!;

  RawCalendarController _make(DateTime? chosen, {DateTime? month}) =>
      RawCalendarController(
        firstDate: widget.calendar.firstDate!,
        lastDate: widget.calendar.lastDate!,
        unit: widget.calendar.unit,
        selectedDate: chosen,
        initialMonth: month,
      );

  @override
  void initState() {
    super.initState();
    if (widget.calendar.controller == null) {
      _own = _make(widget.calendar.value);
    }
  }

  @override
  void didUpdateWidget(_CalendarHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    final now = widget.calendar, was = oldWidget.calendar;
    final own = _own;
    if (now.controller != null) {
      own?.dispose();
      _own = null;
      return;
    }
    if (own == null ||
        now.unit != was.unit ||
        now.firstDate != was.firstDate ||
        now.lastDate != was.lastDate) {
      // A new one of its own for the new limits, keeping the choice and the
      // shown month; a new value is chosen and shown instead.
      final from = was.controller ?? own!;
      final moved = !_sameDay(now.value, was.value);
      _own = _make(
        moved ? now.value : from.selectedDate,
        month: moved ? now.value ?? from.month : from.month,
      );
      own?.dispose();
      return;
    }
    final value = now.value;
    if (!_sameDay(value, was.value) && !_sameDay(value, own.selectedDate)) {
      if (value == null) {
        own.clear();
      } else {
        own.focus(value, months: now.months);
        own.select(value);
      }
    }
  }

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.calendar._draw(context, _controller);
}

/// A calendar to choose a first and a last day from, or with [unit] whole weeks, months, quarters or years. In a form,
/// use a [RetroDesktopDateRangeField].
///
/// ```dart
/// RetroDesktopDateRangePicker(labelText: 'Stay', firstDate: DateTime(2026), lastDate: DateTime(2030), onChanged: (_) {})
/// ```
class RetroDesktopDateRangePicker extends StatefulWidget {
  /// A calendar that shows [value].
  const RetroDesktopDateRangePicker({
    super.key,
    this.style,
    required this.firstDate,
    required this.lastDate,
    this.value,
    this.onChanged,
    this.labelText,
    this.label,
    this.initialMonth,
    this.currentDate,
    this.unit = RawCalendarUnit.day,
    this.firstWeekday,
    this.showWeekNumbers,
    this.namedRanges = const [],
    this.errorText,
  });

  /// The error text under it. In a [RetroDesktopFormField] give the error to that instead.
  final String? errorText;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The days that are chosen at first.
  final RawDateRange? value;

  /// Called when the chosen days change; null disables it.
  final ValueChanged<RawDateRange?>? onChanged;

  /// The label above it.
  final String? labelText;

  /// A widget in place of [labelText]. If you give both, a screen reader reads [labelText].
  final Widget? label;

  /// The month that is shown first.
  final DateTime? initialMonth;

  /// The day that is marked as today; null takes the device's date.
  final DateTime? currentDate;

  /// What is chosen: days, or whole weeks, months, quarters or years.
  final RawCalendarUnit unit;

  /// The first day of the week, such as `DateTime.monday`; null follows the language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it. Null shows the numbers where weeks are chosen.
  final bool? showWeekNumbers;

  /// Ranges with a name, such as "Last 7 days", to choose beside the calendar.
  final List<RawNamedDateRange> namedRanges;

  /// {@macro retro_desktop.style}
  ///
  /// Also uses `tapTargetSize`.
  final RetroDesktopStyle? style;
  @override
  State<RetroDesktopDateRangePicker> createState() => _RangePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('errorText', errorText, defaultValue: null));
    properties.add(
      DiagnosticsProperty<RetroDesktopStyle>(
        'style',
        style,
        defaultValue: null,
      ),
    );
    properties
      ..add(DiagnosticsProperty<DateTime>('firstDate', firstDate))
      ..add(DiagnosticsProperty<DateTime>('lastDate', lastDate))
      ..add(
        DiagnosticsProperty<RawDateRange>('value', value, defaultValue: null),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<RawDateRange?>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      )
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(
        EnumProperty<RawCalendarUnit>(
          'unit',
          unit,
          defaultValue: RawCalendarUnit.day,
        ),
      )
      ..add(IntProperty('firstWeekday', firstWeekday, defaultValue: null))
      ..add(
        DiagnosticsProperty<bool>(
          'showWeekNumbers',
          showWeekNumbers,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<DateTime>(
          'currentDate',
          currentDate,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<DateTime>(
          'initialMonth',
          initialMonth,
          defaultValue: null,
        ),
      );
  }
}

class _RangePickerState extends State<RetroDesktopDateRangePicker> {
  late RawCalendarController _calendar = _make();

  RawCalendarController _make() => RawCalendarController(
    firstDate: widget.firstDate,
    lastDate: widget.lastDate,
    unit: widget.unit,
    mode: RawCalendarMode.range,
    selectedRange: widget.value,
    initialMonth: widget.initialMonth ?? widget.value?.start,
    currentDate: widget.currentDate,
  );

  @override
  void didUpdateWidget(RetroDesktopDateRangePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.unit == oldWidget.unit) return;
    _calendar.dispose();
    _calendar = _make();
  }

  @override
  void dispose() {
    _calendar.dispose();
    super.dispose();
  }

  @override
  // The part says the failure as its hint and is heard as invalid.
  Widget build(BuildContext context) => RawErrorBelow(
    errorText: widget.errorText,
    errorBuilder: retroDesktopErrorLine,
    enabled: widget.onChanged != null,
    mergeSemantics: false,
    child: Semantics(
      validationResult: widget.errorText == null
          ? SemanticsValidationResult.none
          : SemanticsValidationResult.invalid,
      child: Builder(builder: _edged),
    ),
  );

  // The part's box takes the heavier edge while it is wrong (its own error, or a field's round it), as a field's box
  // does.
  Widget _edged(BuildContext context) => retroDesktopErrorEdge(
    RetroDesktopTheme.of(context),
    RetroDesktopTheme.of(context).shapes.small,
    on: RawInputDecorator.isErrorOf(context),
    child: _built(context),
  );

  Widget _built(BuildContext context) => retroDesktopPartStyled(
    context,
    component: RetroDesktopTheme.of(context).calendarTheme,
    style: widget.style,
    child: _bare(context),
  );

  Widget _bare(BuildContext context) {
    final t = retroDesktopThemeHere(context);
    return LayoutBuilder(
      builder: (context, box) => ListenableBuilder(
        listenable: _calendar,
        builder: (context, _) {
          final beside = widget.namedRanges.isEmpty
              ? 0
              : RetroDesktopNamedRanges.room;
          final numbers =
              widget.showWeekNumbers ?? widget.unit == RawCalendarUnit.week;
          final months =
              widget.unit.index <= RawCalendarUnit.week.index &&
                  box.maxWidth >= (numbers ? 640 : 560) + beside
              ? 2
              : 1;
          final calendar = RetroDesktopCalendar(
            controller: _calendar,
            months: months,
            firstWeekday: widget.firstWeekday,
            showWeekNumbers: widget.showWeekNumbers,
            onChanged: (_) => widget.onChanged?.call(_calendar.selectedRange),
          );
          final range = _calendar.selectedRange;
          final readout = range == null
              ? '—'
              : widget.unit != RawCalendarUnit.day
              ? RawPeriodWords.of(context).rangeLabel(
                  range,
                  unit: widget.unit,
                  firstWeekday: widget.firstWeekday,
                  numbersWeeks: widget.showWeekNumbers ?? true,
                )
              : range.end == null
              ? RetroDesktopFormat.mediumDate(context, range.start)
              : '${RetroDesktopFormat.mediumDate(context, range.start)} – '
                    '${RetroDesktopFormat.mediumDate(context, range.end!)}';
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (retroDesktopTextOr(widget.label, widget.labelText)
                  case final label?)
                ExcludeSemantics(
                  excluding: widget.labelText != null,
                  child: RetroDesktopSlotText(label, style: t.textTheme.body),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: RetroDesktopSpacing.s6,
                ),
                // The label drawn above is left out of the semantics: the
                // readout says it, so the span is heard by its name.
                child: Semantics(
                  liveRegion: true,
                  label: widget.labelText,
                  child: Text(
                    readout,
                    style: t.textTheme.chrome.copyWith(color: t.colors.text),
                  ),
                ),
              ),
              IgnorePointer(
                ignoring: widget.onChanged == null,
                child: widget.namedRanges.isEmpty
                    ? calendar
                    : RetroDesktopNamedRanges(
                        controller: _calendar,
                        ranges: widget.namedRanges,
                        months: months,
                        width:
                            months * (numbers ? 8 : 7) * 40 +
                            (months - 1) * RetroDesktopCalendar._monthGap,
                        onChanged: (range) => widget.onChanged?.call(range),
                        calendar: calendar,
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// Whether [a] and [b] fall on the same day; false when either is null.
bool _sameDay(DateTime? a, DateTime? b) =>
    a != null &&
    b != null &&
    a.year == b.year &&
    a.month == b.month &&
    a.day == b.day;
