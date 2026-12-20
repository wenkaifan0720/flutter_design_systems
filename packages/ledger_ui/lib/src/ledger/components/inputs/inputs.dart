import '../../editing.dart';

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/semantics.dart' show SemanticsValidationResult;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../chrome_metrics.dart';
import '../../parts/cap_center.dart';
import '../../parts/corners.dart';
import '../../parts/end_glyph.dart';
import '../../parts/face.dart';
import '../../parts/field_frame.dart';
import '../../parts/on_cheque.dart';
import '../../parts/styled.dart';
import '../../parts/text_input.dart';
import '../../localizations.dart';
import '../../style.dart';
import '../../theme.dart';
import '../check/check.dart';
import '../marks/marks.dart';
import '../money/money.dart';
import '../pressable/pressable.dart';
import '../slider/slider.dart' show LedgerSlider;
import '../text-field/text_field.dart';
import '../../parts/content.dart';

/// A segmented set of text: the range of a chart (1M 3M 1Y
/// All), Today or Later. The chosen one is set in the text colour, the rest in
/// the mono's secondary text colour, all in one ring of the light paper; [onChanged]
/// null shows the set without letting it change. The chips are radios of
/// one group: one Tab stop, on the chosen one; the arrows move and choose,
/// round the ends. The ring is as wide as its chips, at the start of a
/// wider slot.
/// Keyboard focus rules the double rule under the focused chip, as wide
/// as the chip and touching it. The options are any values: [labelOf]
/// text each (its `toString()` when null), so a range can be an enum.
///
/// ```dart
/// LedgerSegmentedControl(options: const ['1M', '3M', '1Y', 'All'], value: '1Y', onChanged: (r) {})
/// ```
///
/// ```dart
/// LedgerSegmentedControl<({String short, int months})>(options: ranges, value: ranges.last, labelOf: (r) => r.short, onChanged: (r) {})
/// ```
class LedgerSegmentedControl<T> extends StatelessWidget {
  /// A strip of [options], [value] the chosen one.
  const LedgerSegmentedControl({
    required this.options,
    required this.value,
    this.onChanged,
    this.labelOf,
    this.style,
    super.key,
  });

  /// The segments' values, in order.
  final List<T> options;

  /// The chosen segment's value.
  final T value;

  /// Called with the segment chosen; null shows the set without letting it
  /// change.
  final ValueChanged<T>? onChanged;

  /// The text of each segment; null: the value's `toString()`.
  final String Function(T option)? labelOf;

  /// Each segment's look, over `components.segmentedControl`. The chosen
  /// segment is `selected`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth`, `shadows` and `tapTargetSize`.
  final LedgerStyle? style;

  String _say(T option) => labelOf?.call(option) ?? '$option';

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(ObjectFlagProperty<Object?>.has('labelOf', labelOf));
    properties
      ..add(IterableProperty<T>('options', options))
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged))
      ..add(
        DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
      );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final words = t.meta.medium.sized(11).line(16).tracked(.02);
    // A chip grows with its words at a large text size rather than cut them:
    // its 5 above and under its line stay.
    final height =
        _height - _line + MediaQuery.textScalerOf(context).scale(_line);
    // The strip stands at the tap floor: its chips as tall as the floor less
    // the ring's room round them, each at least the floor's width. Each
    // chip's target runs the strip's whole height through the ring's room
    // above and under it, so its chosen ink fills the slot it is given.
    final rest = LedgerStyleOf([
      style,
      t.components.segmentedControl,
    ], const {});
    final floor = rest.tapTargetSize ?? RawTapTargets.of(context).sizeOn();
    final chip = math.max(height, floor.height - 2 * _pad);
    // The strip takes an app's corners; each chip's stand concentric
    // inside them.
    final outer = ledgerRadius(t, rest, RawCorner.full);
    final direction = Directionality.of(context);
    // A chip: a radio of the strip's group, in a pressable's dress. The
    // chosen chip stays live (a screen reader must not call it dimmed);
    // choosing it again changes nothing.
    Widget chipOf(T o) => LedgerRadioPress<T>(
      value: o,
      enabled: onChanged != null,
      semanticLabel: _say(o),
      // The focus rule runs the chip's whole width and stands on its foot:
      // its face is 2 inside the target above, and the rule's own drop under
      // a face is taken back.
      borderRadius: BorderRadius.zero,
      ringInsets: const EdgeInsets.only(
        top: _pad,
        bottom: _pad + 2 * LedgerChromeMetrics.focusGap,
      ),
      // The ink fill leaves the old choice and inks in under the new one in
      // Ledger's one motion.
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: _pad),
        child: Builder(
          builder: (context) {
            final so = LedgerStyleOf(
              [style, t.components.segmentedControl],
              {
                ...LedgerPressStates.of(context),
                if (o == value) WidgetState.selected,
                if (onChanged == null) WidgetState.disabled,
              },
            );
            // Concentric inside the strip's ring, unless the control's own
            // style gives the chips a shape.
            final inner = ledgerNested(
              outer,
              _pad,
              direction,
              own: style?.shape?.resolve(so.states),
            );
            return LedgerSurface(
              style: so.dress(
                LedgerSurfaceStyle(
                  foregroundColor: o == value ? t.surface : t.textSecondary,
                  decoration: BoxDecoration(
                    color: o == value ? t.textPrimary : null,
                    borderRadius: inner,
                  ),
                ),
                nested: true,
              ),
              builder: (context, s, _) => Container(
                constraints: so.sized(
                  BoxConstraints(
                    minWidth: floor.width,
                    minHeight: chip,
                    maxHeight: chip,
                  ),
                ),
                padding:
                    so.padding(Directionality.of(context)) ??
                    const EdgeInsets.symmetric(horizontal: _chipPad),
                decoration: s.decoration,
                // Its own width under a loose one: a Container's alignment
                // would stretch it. A word longer than the strip's share
                // is set smaller, never cut.
                child: Center(
                  widthFactor: 1,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: ledgerCapCenter(
                      words,
                      Text(
                        _say(o),
                        softWrap: false,
                        style: so.textStyleIn(words, s.foregroundColor),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
    // The ring is drawn behind the strip, not padded round it: 3 inside its
    // outer edge (its 1 rule, then 2 of paper) at the ends, and the chips'
    // own 3 above and under them. A slot wider than the chips (a column
    // that stretches its children) keeps the ring to the chips, at the
    // slot's start, rather than drawing an empty run of ring after them.
    final strip = DecoratedBox(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: outer,
        border: Border.all(color: t.border),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: _pad),
        // Flutter's radio group, with ui_core's keyboard fix inside it (the
        // arrows follow the reading direction); each chip a radio.
        child: RadioGroup<T>(
          groupValue: value,
          onChanged: (next) {
            if (next is T && next != value) onChanged?.call(next);
          },
          child: RawRadioGroupTraversal<T>(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: _gap,
              children: [for (final o in options) Flexible(child: chipOf(o))],
            ),
          ),
        ),
      ),
    );
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: strip,
    );
  }

  // `.chips`: 2 inside its ring, 2 between; `.chip` 26 tall, 0 12.
  static const double _pad = 2;
  static const double _gap = 2;
  static const double _height = 26;
  static const double _line = 16;
  static const double _chipPad = 12;
}

/// Filter pills: each its own ring of the light paper, the
/// chosen one in the text colour, wrapping 6 apart; [value] null chooses none, and a
/// press on the chosen pill clears it. Read as a radio group named
/// [semanticLabel], each pill checked or not. [onChanged] null shows them without letting
/// them change. [optionKeys] keys each pill by its value. The options are
/// any values: [labelOf] text each (its `toString()` when null).
///
/// ```dart
/// LedgerFilters(semanticLabel: 'Direction', options: const ['All', 'Money in', 'Money out'], value: 'All', onChanged: (f) {})
/// ```
///
/// ```dart
/// LedgerFilters<({String words, bool? incoming})>(semanticLabel: 'Direction', options: directions, value: directions.first, labelOf: (d) => d.words, onChanged: (d) {})
/// ```
class LedgerFilters<T> extends StatelessWidget {
  /// Pills for each of [options], the [value] chosen, named [semanticLabel].
  const LedgerFilters({
    required this.options,
    required this.value,
    required this.semanticLabel,
    this.onChanged,
    this.optionKeys,
    this.labelOf,
    this.style,
    super.key,
  });

  /// The pills' values, in order.
  final List<T> options;

  /// The chosen pill's value; null chooses none.
  final T? value;

  /// What the set filters, for a screen reader.
  final String semanticLabel;

  /// Called with the pill chosen; null shows them without letting them change.
  final ValueChanged<T?>? onChanged;

  /// A key for each option's pill, by its value (a test's or a walk's
  /// target); an option it leaves out stands unkeyed.
  final Map<T, Key>? optionKeys;

  /// The text of each pill; null: the value's `toString()`.
  final String Function(T option)? labelOf;

  /// Each pill's look, over `components.toggleGroup` (the same pill). The
  /// chosen pill is `selected`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth`, `shadows` and `tapTargetSize`.
  final LedgerStyle? style;

  /// The text of [option].
  String textStyleOf(T option) => labelOf?.call(option) ?? '$option';

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(ObjectFlagProperty<Object?>.has('labelOf', labelOf));
    properties
      ..add(IterableProperty<T>('options', options))
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(ObjectFlagProperty<ValueChanged<T?>>.has('onChanged', onChanged))
      ..add(
        DiagnosticsProperty<Map<T, Key>>(
          'optionKeys',
          optionKeys,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
      );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final words = t.meta.medium.sized(11).line(16).tracked(.02);
    final rest = LedgerStyleOf([style, t.components.toggleGroup], const {});
    // One choice or none, as RawSegmentedButton's: Flutter's radio group (its
    // node a radio group, named here) with ui_core's keyboard fix inside it,
    // each filter a radio that a press on the chosen one clears, so it says
    // checked or not, one of a group.
    return RadioGroup<T>(
      groupValue: value,
      onChanged: (next) => onChanged?.call(next),
      child: Semantics(
        label: semanticLabel,
        child: RawRadioGroupTraversal<T>(
          // The faces stand the gap apart, their targets reaching into the
          // room between (ui_core's RawChipGroup): in a Wrap each target's
          // slack stood between too.
          child: RawChipGroup(
            spacing: _gap,
            runSpacing: _gap,
            children: [
              for (final o in options)
                // Each filter laid out at the tap floor round its 32 face.
                RawTapTargetPadding(
                  key: optionKeys?[o],
                  minSize: rest.tapTargetSize,
                  child: LedgerRadioPress<T>(
                    value: o,
                    enabled: onChanged != null,
                    toggleable: true,
                    semanticLabel: textStyleOf(o),
                    borderRadius: ledgerRadius(t, rest, RawCorner.full),
                    child: Builder(
                      builder: (context) {
                        final so = LedgerStyleOf(
                          [style, t.components.toggleGroup],
                          {
                            ...LedgerPressStates.of(context),
                            if (o == value) WidgetState.selected,
                            if (onChanged == null) WidgetState.disabled,
                          },
                        );
                        return LedgerSurface(
                          style: so.dress(
                            LedgerSurfaceStyle(
                              foregroundColor: o == value
                                  ? t.surface
                                  : t.textSecondary,
                              decoration: BoxDecoration(
                                color: o == value ? t.textPrimary : t.surface,
                                borderRadius: ledgerRadius(
                                  t,
                                  so,
                                  RawCorner.full,
                                ),
                                border: Border.all(
                                  color: o == value ? t.textPrimary : t.border,
                                ),
                              ),
                            ),
                          ),
                          builder: (context, s, _) => Container(
                            // 32 at the standard density, 4 off a step.
                            constraints: so.sized(
                              BoxConstraints.tightFor(
                                height: t.density.height(_height, least: 24),
                              ),
                            ),
                            padding:
                                so.padding(Directionality.of(context)) ??
                                const EdgeInsets.symmetric(horizontal: _pad),
                            decoration: s.decoration,
                            // Its own width under a loose one: a Container's alignment
                            // would stretch it.
                            child: Center(
                              widthFactor: 1,
                              child: ledgerCapCenter(
                                words,
                                Text(
                                  textStyleOf(o),
                                  softWrap: false,
                                  style: so.textStyleIn(
                                    words,
                                    s.foregroundColor,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // `.filter`: 32 tall, 0 13, 500 11/30; `.filters` 6 apart. Its words on a
  // line of their own inside the ring (RawCapCenter sets their capitals
  // on its middle), so the ring stays out of their box.
  static const double _height = 32;
  static const double _pad = 12;
  static const double _gap = 6;
}

/// The switch: 44 by 26, its knob of the light paper on the
/// darker paper, at the end on the text colour when on; a null [onChanged] dims it
/// to .45. It lays out at the minimum tap target round its surface. Says its [semanticLabel] and whether it
/// is on.
///
/// ```dart
/// LedgerSwitch(value: true, semanticLabel: 'Bills', onChanged: (on) {})
/// ```
class LedgerSwitch extends StatelessWidget {
  /// A switch at [value], flipped by [onChanged].
  const LedgerSwitch({
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  }) : _drawn = false;

  /// The switch drawn in a row that is the one control (a toggle row): no
  /// target or focus of its own.
  const LedgerSwitch._drawn({required this.value, this.semanticLabel})
    : onChanged = null,
      focusNode = null,
      autofocus = false,
      style = null,
      _drawn = true;

  final bool _drawn;

  /// On or off.
  final bool value;

  /// Called with the flipped value; null disables it.
  final ValueChanged<bool>? onChanged;

  /// The spoken name: the switch draws no text of its own.
  final String? semanticLabel;

  /// The switch's focus; the switch makes its own when none is given, and never
  /// disposes one it was given.
  final FocusNode? focusNode;

  /// Whether the switch takes the focus when it first stands.
  final bool autofocus;

  /// This switch's look, over `components.switchTheme`. Its `fill` is the
  /// track, `foreground` the knob and `edge` the track's ring, each for its
  /// off and its `selected` (on) states.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `tapTargetSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('value', value: value, ifTrue: 'value'))
      ..add(ObjectFlagProperty<ValueChanged<bool>>.has('onChanged', onChanged))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
      );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final layers = [style, t.components.switchTheme];
    final base = {if (onChanged == null && !_drawn) WidgetState.disabled};
    final off = LedgerStyleOf(layers, base);
    final on = LedgerStyleOf(layers, {...base, WidgetState.selected});
    final rest = LedgerStyleOf(layers, const {});
    final inks = _SwitchInks(
      offTrack: off.backgroundColor ?? t.surfaceAlt,
      onTrack: on.backgroundColor ?? t.textPrimary,
      offRing: off.sideColor ?? t.textTertiary,
      onRing: on.sideColor ?? t.textPrimary,
      offKnob: off.foregroundColor ?? t.textTertiary,
      onKnob: on.foregroundColor ?? t.surface,
    );
    // The knob slides and the inks cross over the quick 120, a flick of the
    // pen (DERIVED: the source's toggle jumps), so a press and its release
    // settle within the family's 150.
    final face = TweenAnimationBuilder<double>(
      tween: Tween<double>(end: value ? 1 : 0),
      duration: LedgerMotion.of(context).fastDuration,
      curve: LedgerMotion.of(context).fastCurve,
      builder: (context, at, _) => ConstrainedBox(
        constraints: rest.sized(
          BoxConstraints.tight(const Size(_width, _height)),
        ),
        // On is the reading end: mirrored in a right-to-left page.
        child: Transform.flip(
          flipX: Directionality.of(context) == TextDirection.rtl,
          child: CustomPaint(painter: _SwitchPainter(at, inks)),
        ),
      ),
    );
    final change = onChanged;
    if (_drawn) return face;
    return RawTapTargetPadding(
      minSize: rest.tapTargetSize,
      child: LedgerPressable(
        onTap: change == null ? null : () => change(!value),
        semanticLabel: semanticLabel,
        toggled: value,
        borderRadius: BorderRadius.circular(
          (rest.fixedSize?.height ?? _height) / 2,
        ),
        focusNode: focusNode,
        autofocus: autofocus,
        child: change == null ? Opacity(opacity: _off, child: face) : face,
      ),
    );
  }

  static const double _width = 44;
  static const double _height = 26;
  static const double _off = .45;
}

/// A switch's colours, off and on: its track, its ring and its knob.
@immutable
class _SwitchInks {
  const _SwitchInks({
    required this.offTrack,
    required this.onTrack,
    required this.offRing,
    required this.onRing,
    required this.offKnob,
    required this.onKnob,
  });

  final Color offTrack, onTrack, offRing, onRing, offKnob, onKnob;

  @override
  bool operator ==(Object other) =>
      other is _SwitchInks &&
      other.offTrack == offTrack &&
      other.onTrack == onTrack &&
      other.offRing == offRing &&
      other.onRing == onRing &&
      other.offKnob == offKnob &&
      other.onKnob == onKnob;

  @override
  int get hashCode =>
      Object.hash(offTrack, onTrack, offRing, onRing, offKnob, onKnob);
}

class _SwitchPainter extends CustomPainter {
  _SwitchPainter(this.at, this.t);

  /// 0 off, 1 on, between on the way.
  final double at;
  final _SwitchInks t;

  @override
  void paint(Canvas canvas, Size size) {
    final box = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.height / 2),
    );
    // Off, Ledger rings the darker paper in the rule (the ink at .14,
    // about 1.3:1 on the paper) and sets a paper knob on it: a switch read
    // as nothing there. Here its ring and a smaller knob are in the third
    // ink (over 4.5:1), so an off switch is seen as one (WCAG 1.4.11).
    canvas
      ..drawRRect(box, Paint()..color = Color.lerp(t.offTrack, t.onTrack, at)!)
      // A 1 px ring whose outer edge is the box's: a hairline (a stroke of
      // no width) is one device pixel half a pixel in, so at 2x and 3x an
      // off switch drew a device pixel smaller than an on one beside it.
      ..drawRRect(
        box.deflate(.5),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = Color.lerp(t.offRing, t.onRing, at)!,
      );
    // The knob: radial-gradient(circle at 12px 12px, #F9F6F0 8.5px, 0 at
    // 9.2px), placed from inside the 1 px ring (30px when on); off, 6 of
    // the third ink. A switch sized otherwise keeps its proportions.
    final h = size.height;
    final k = h / 26;
    final c = Offset(h / 2 + (size.width - h) * at, h / 2);
    final knob = Color.lerp(t.offKnob, t.onKnob, at)!;
    final r = (6 + 2.5 * at) * k;
    final edge = r + .7 * k;
    canvas.drawCircle(
      c,
      edge,
      Paint()
        ..shader = RadialGradient(
          colors: [knob, knob, knob.withValues(alpha: 0)],
          stops: [0, r / edge, 1],
        ).createShader(Rect.fromCircle(center: c, radius: edge)),
    );
  }

  @override
  bool shouldRepaint(_SwitchPainter old) => old.at != at || old.t != t;
}

/// A switch's row: its glyph, its [title] and [subtitle],
/// the [LedgerSwitch] at the end; the whole row flips it. A null
/// [onChanged] dims it (the tertiary text colour). Says its title and whether it is on.
/// [LedgerToggleRow.check] is its twin for a thing ticked off: the same row
/// with a [LedgerCheck] at the end, so the two stand in one list as one
/// form.
///
/// ```dart
/// LedgerToggleRow(icon: Icon(LucideIcons.receipt), title: Text('Bills'), subtitle: Text('A reminder before each bill is due'), value: true, onChanged: (on) {})
/// ```
class LedgerToggleRow extends StatelessWidget {
  /// A row that flips [value] with [onChanged].
  const LedgerToggleRow({
    required this.title,
    required this.value,
    this.subtitle,
    this.icon,
    this.semanticLabel,
    this.onChanged,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  }) : _check = false;

  /// A row that ticks [value] off with [onChanged]: the same row, its title
  /// on the same start, with a [LedgerCheck] at the end in the switch's
  /// place (a task's Done over its switch rows); the whole row ticks it. Says
  /// its title and whether it is checked.
  ///
  /// ```dart
  /// LedgerToggleRow.check(title: Text('Done'), value: done, onChanged: (v) => setState(() => done = v))
  /// ```
  const LedgerToggleRow.check({
    required this.title,
    required this.value,
    this.subtitle,
    this.icon,
    this.semanticLabel,
    this.onChanged,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  }) : _check = true;

  // A check at the end in the switch's place.
  final bool _check;

  /// The setting's name.
  final Widget title;

  /// On or off.
  final bool value;

  /// A line under the title that says what the setting does.
  final Widget? subtitle;

  /// The row's glyph.
  final Widget? icon;

  /// The switch's spoken name when the label repeats on the page.
  final String? semanticLabel;

  /// Called with the flipped value; null disables the row.
  final ValueChanged<bool>? onChanged;

  /// {@macro ledger.focusNode}
  final FocusNode? focusNode;

  /// {@macro ledger.autofocus}
  final bool autofocus;

  /// Its look, over `components.row`.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('title', title))
      ..add(FlagProperty('value', value: value, ifTrue: 'value'))
      ..add(ledgerSlotProperty('subtitle', subtitle, defaultValue: null))
      ..add(ledgerSlotProperty('icon', icon, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<bool>>.has('onChanged', onChanged))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(FlagProperty('check', value: _check, ifTrue: 'check'));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final off = onChanged == null;
    final so = LedgerStyleOf(
      [style, t.components.row],
      {if (off) WidgetState.disabled, if (value) WidgetState.selected},
    );
    final ink = so.foregroundColor ?? (off ? t.textTertiary : t.textPrimary);
    return LedgerPressable(
      borderRadius: ledgerGivesCorners(so)
          ? ledgerRadius(t, so, RawCorner.none)
          : BorderRadius.zero,
      focusNode: focusNode,
      autofocus: autofocus,
      onTap: off ? null : () => onChanged!(!value),
      semanticLabel: semanticLabel ?? ledgerTextOf(title),
      toggled: _check ? null : value,
      checked: _check ? value : null,
      child: Container(
        constraints: so.sized(const BoxConstraints()),
        padding:
            so.padding(Directionality.of(context)) ??
            const EdgeInsets.symmetric(vertical: LedgerSpacing.s14),
        decoration:
            so.backgroundColor == null &&
                so.side == null &&
                so.shadows == null &&
                !ledgerGivesCorners(so)
            ? null
            : BoxDecoration(
                color: so.backgroundColor,
                borderRadius: ledgerGivesCorners(so)
                    ? ledgerRadius(t, so, RawCorner.none)
                    : null,
                border: so.side == null ? null : Border(bottom: so.side!),
                boxShadow: so.lift(null),
              ),
        child: Row(
          spacing: LedgerSpacing.s14,
          children: [
            if (icon case final g?)
              LedgerGlyph(
                g,
                style: so.iconSize == null
                    ? null
                    : LedgerStyle(
                        iconSize: WidgetStatePropertyAll(so.iconSize),
                      ),
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // The title stands inline in `.row-main`, on the line of
                  // the body's 15/1.45, its own 20 centred in it.
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: (_titleLine - _ownLine) / 2,
                    ),
                    child: ledgerText(
                      title,
                      style: so.textStyleIn(t.rowTitle, ink),
                    ),
                  ),
                  if (subtitle case final words?) ...[
                    const SizedBox(height: LedgerSpacing.s4),
                    ledgerText(words, style: t.bodySmall),
                  ],
                ],
              ),
            ),
            // The row is the one target and focus stop; its switch (or
            // check) is drawn, not a second control.
            ExcludeFocus(
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: Opacity(
                    opacity: off ? LedgerSwitch._off : 1,
                    child: _check
                        // A mark (no callback): drawn, undimmed, taps let
                        // through to the row.
                        ? LedgerCheck(value: value)
                        : LedgerSwitch._drawn(
                            value: value,
                            semanticLabel: semanticLabel ?? ledgerTextOf(title),
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // `.row-main` takes the body's line (15/1.45), 21.75 in the
  // browser; held at a whole 21 here, so a row is 28 + 21 + 3 + 18 (70, 71
  // with its rule) and every row and rule under it stays on a whole pixel
  // (at 21.75 each row's rule straddled two device rows and blurred), and
  // its words 42 tall centre the 40 glyph and the 26 switch on whole pixels
  // (22 would set both on a half).
  static const double _titleLine = 21;

  // `.title`: 500 15/20; the line's extra stands as padding, the title
  // centred (one font, one size).
  static const double _ownLine = 20;
}

/// A setting's row: its glyph, its [title] on the dot leader
/// (6 clear, 8 at the least) to its [value], its [subtitle] under it, a
/// faint chevron at the end. With [onTap] it opens its setting. With none
/// it opens nothing and stands in the primary text colour, read as its text rather
/// than as a control. [enabled] false holds it in the tertiary text colour, a control
/// that cannot be used now (a frozen card's limit). Says its title and
/// value.
///
/// ```dart
/// LedgerSettingRow(icon: Icon(LucideIcons.gauge), title: Text('Monthly limit'), value: Text('\$2,000'), onTap: () {})
/// ```
///
/// ```dart
/// LedgerSettingRow(icon: Icon(LucideIcons.circleDollarSign), title: Text('Currency'), value: Text('USD'), subtitle: Text('US dollar'))
/// ```
class LedgerSettingRow extends StatelessWidget {
  /// A setting named [title] showing its [value].
  const LedgerSettingRow({
    required this.title,
    this.value,
    this.subtitle,
    this.icon,
    this.semanticLabel,
    this.onTap,
    this.enabled = true,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// The setting's name.
  final Widget title;

  /// What the setting is set to, at the leader's end.
  final Widget? value;

  /// A line under the title.
  final Widget? subtitle;

  /// The row's glyph.
  final Widget? icon;

  /// What a screen reader says; null says the title and value.
  final String? semanticLabel;

  /// Opens the setting; null makes the row text, not a control.
  final VoidCallback? onTap;

  /// {@macro ledger.focusNode}
  final FocusNode? focusNode;

  /// {@macro ledger.autofocus}
  final bool autofocus;

  /// Whether it can be used now; false holds it in the tertiary text colour, a button
  /// that says it is not enabled.
  final bool enabled;

  /// Its look, over `components.row`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('title', title))
      ..add(ledgerSlotProperty('value', value, defaultValue: null))
      ..add(ledgerSlotProperty('subtitle', subtitle, defaultValue: null))
      ..add(ledgerSlotProperty('icon', icon, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onTap', onTap))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(FlagProperty('enabled', value: enabled, ifTrue: 'enabled'));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final off = !enabled;
    final so = LedgerStyleOf(
      [style, t.components.row],
      {if (off) WidgetState.disabled},
    );
    final ink = so.foregroundColor ?? (off ? t.textTertiary : t.textPrimary);
    // A name longer than its room wraps (at a large text size, it turns
    // over its leader first), never cut.
    final name = ledgerText(title, style: so.textStyleIn(t.rowTitle, ink));
    final larger = MediaQuery.textScalerOf(context).scale(1) > 1;
    final Widget? shown = switch (value) {
      null => null,
      // At a large text size a value wider than the whole line (an email)
      // is set smaller on its line rather than cut.
      final v when larger => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerEnd,
        child: ledgerText(
          v,
          maxLines: 1,
          softWrap: false,
          style: so.textStyleIn(t.rowTitle, ink),
        ),
      ),
      final v => ledgerText(
        v,
        maxLines: 1,
        softWrap: false,
        style: so.textStyleIn(t.rowTitle, ink),
      ),
    };
    final line = Container(
      constraints: so.sized(const BoxConstraints()),
      padding:
          so.padding(Directionality.of(context)) ??
          const EdgeInsets.symmetric(vertical: LedgerSpacing.s14),
      decoration:
          so.backgroundColor == null &&
              so.side == null &&
              so.shadows == null &&
              !ledgerGivesCorners(so)
          ? null
          : BoxDecoration(
              color: so.backgroundColor,
              borderRadius: ledgerGivesCorners(so)
                  ? ledgerRadius(t, so, RawCorner.none)
                  : null,
              border: so.side == null ? null : Border(bottom: so.side!),
              boxShadow: so.lift(null),
            ),
      child: Row(
        spacing: LedgerSpacing.s14,
        children: [
          if (icon case final g?)
            LedgerGlyph(
              g,
              style: so.iconSize == null
                  ? null
                  : LedgerStyle(iconSize: WidgetStatePropertyAll(so.iconSize)),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (shown != null)
                  LedgerLeaderLine(
                    start: name,
                    end: shown,
                    inset: _leaderInset,
                    minLength: _leaderMin,
                  )
                else
                  name,
                if (subtitle case final words?) ...[
                  const SizedBox(height: LedgerSpacing.s4),
                  ledgerText(words, style: t.bodySmall),
                ],
              ],
            ),
          ),
          if (onTap != null)
            LedgerEndGlyph(
              LucideIcons.chevronRight,
              role: RawGlyph.chevronEnd,
              size: so.iconSize ?? _chevron,
              color: so.sideColor ?? t.textFaint,
            ),
        ],
      ),
    );
    if (onTap == null && enabled) {
      // Opens nothing: its words, not a control.
      return Semantics(
        container: true,
        label: semanticLabel ?? ledgerTextOf(title),
        value: ledgerTextOf(value),
        excludeSemantics: true,
        child: line,
      );
    }
    return LedgerPressable(
      focusNode: focusNode,
      autofocus: autofocus,
      onTap: enabled ? onTap : null,
      semanticLabel: semanticLabel ?? ledgerTextOf(title),
      value: ledgerTextOf(value),
      child: line,
    );
  }

  static const double _leaderInset = 6;
  static const double _leaderMin = 8;
  static const double _chevron = 16;
}

/// The search field, a round field of the light paper 46
/// tall: as a link ([onTap]: Activity's, leading to the search) its glyph
/// and [hintText]; live (no onTap) ringed in the text colour, the text typed
/// in the medium, a round clear at its end when [onCleared] is set and it
/// holds text ([clearKey] keys it). Says its [semanticLabel].
///
/// ```dart
/// LedgerSearchField(hintText: 'Search merchants and categories', onTap: () => open('/activity/search'))
/// ```
class LedgerSearchField extends StatelessWidget {
  /// A link to the search with [onTap], else a live field.
  const LedgerSearchField({
    this.hintText,
    this.semanticLabel,
    this.onTap,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.onCleared,
    this.clearLabel,
    this.focusNode,
    this.autofocus = false,
    this.clearKey,
    this.style,
    super.key,
  });

  /// The text shown while it is empty; null is the shared text's Search
  /// ([RawWidgetsLocalizations.searchFieldLabel]).
  final String? hintText;

  /// What a screen reader says; null says the [hintText].
  final String? semanticLabel;

  /// Makes the field a link to the search.
  final VoidCallback? onTap;

  /// The text typed; the field makes its own when none is given, and never
  /// disposes one it was given.
  final TextEditingController? controller;

  /// Called with the text as they are typed.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the keyboard submits them.
  final ValueChanged<String>? onSubmitted;

  /// Called when the round clear empties it.
  final VoidCallback? onCleared;

  /// What a screen reader says the round clear is; null is the shared
  /// text's Clear ([RawWidgetsLocalizations.clearButtonTooltip]).
  final String? clearLabel;

  /// {@macro ledger.focusNode}
  final FocusNode? focusNode;

  /// {@macro ledger.autofocus}
  final bool autofocus;

  /// A key for the round clear (a test's or a walk's target).
  final Key? clearKey;

  /// Its look, over `components.textField`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth`, `shadows` and `tapTargetSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onTap', onTap))
      ..add(
        DiagnosticsProperty<TextEditingController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onSubmitted',
          onSubmitted,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onCleared', onCleared))
      ..add(StringProperty('clearLabel', clearLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(DiagnosticsProperty<Key>('clearKey', clearKey, defaultValue: null));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final words = RawWidgetsLocalizations.of(context);
    final hint = hintText ?? words.searchFieldLabel;
    final live = onTap == null;
    final so = LedgerStyleOf(
      [style, t.components.textField],
      {if (live) WidgetState.focused},
    );
    final corners = ledgerRadius(t, so, RawCorner.full);
    final glyph = LedgerRoleGlyph(
      RawGlyph.search,
      LucideIcons.search,
      size: so.iconSize ?? LedgerChromeMetrics.searchGlyph,
      color: so.foregroundColor ?? t.textSecondary,
    );
    final height = ledgerGrownHeight(context, LedgerChromeMetrics.searchHeight);
    Widget box(Widget child) => Container(
      constraints: so.sized(BoxConstraints.tightFor(height: height)),
      padding:
          so.padding(Directionality.of(context)) ??
          EdgeInsetsDirectional.only(
            start: LedgerChromeMetrics.searchPad,
            end: live && controller != null && onCleared != null
                ? (LedgerChromeMetrics.searchHeight - _clear) / 2 - 1
                : LedgerChromeMetrics.searchPad,
          ),
      decoration: BoxDecoration(
        color: so.backgroundColor ?? t.surface,
        borderRadius: corners,
        border: Border.fromBorderSide(
          so.sideOver(live ? t.textPrimary : t.border) ??
              BorderSide(color: so.edgeOver(live ? t.textPrimary : t.border)),
        ),
        boxShadow: so.lift(null),
      ),
      child: Row(
        spacing: LedgerChromeMetrics.searchGap,
        children: [
          glyph,
          Expanded(child: child),
        ],
      ),
    );
    if (!live) {
      return LedgerPressable(
        onTap: onTap,
        role: LedgerPressRole.link,
        semanticLabel: semanticLabel ?? hint,
        borderRadius: corners,
        child: box(
          ledgerCapCenter(
            t.search,
            Text(
              hint,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: so.textStyleOver(t.search),
            ),
          ),
        ),
      );
    }
    final field = MergeSemantics(
      child: Semantics(
        label: semanticLabel ?? hint,
        child: RawTextField(
          controller: controller,
          focusNode: focusNode,
          autofocus: autofocus,
          // What Material's field laid under the look's words, the words winning.
          style: _materialBody.merge(
            so.textStyleIn(
              t.search.medium,
              so.foregroundColor ?? t.textPrimary,
            ),
          ),
          cursorColor: t.textPrimary,
          keyboardAppearance: t.brightness,
          contextMenuBuilder: LedgerTextContextMenu.editable,
          selectionControls: LedgerTextSelectionControls.of(
            RawPlatformScope.of(context),
          ),
          magnifierConfiguration: LedgerTextMagnifier.configuration,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          textInputAction: TextInputAction.search,
          // The hint leaves once there is text, its size with it.
          builder: (context, field) => RawTextFieldHint(
            field: field,
            fadeDuration: Duration.zero,
            hint: field.isEmpty
                ? Text(
                    hint,
                    style: so.textStyleOver(t.search),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  )
                : const SizedBox.shrink(),
          ),
        ),
      ),
    );
    return box(
      Row(
        spacing: LedgerChromeMetrics.searchGap,
        children: [
          Expanded(
            child: RawTapTargetPadding(
              minSize: so.tapTargetSize ?? Size(0, height - 2),
              child: Center(child: field),
            ),
          ),
          if (onCleared != null && controller != null)
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller!,
              builder: (context, v, _) => v.text.isEmpty
                  ? const SizedBox.shrink()
                  // The 24 disc laid out at the tap floor round it, on
                  // the field's end.
                  : RawTapTargetPadding(
                      alignment: AlignmentDirectional.centerEnd,
                      child: LedgerPressable(
                        key: clearKey,
                        onTap: onCleared,
                        semanticLabel: clearLabel ?? words.clearButtonTooltip,
                        borderRadius: BorderRadius.circular(_clear / 2),
                        child: Container(
                          width: _clear,
                          height: _clear,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: t.surfaceAlt,
                            shape: BoxShape.circle,
                          ),
                          child: LedgerRoleGlyph(
                            RawGlyph.clear,
                            LucideIcons.x,
                            size: _clearGlyph,
                            color: t.textSecondary,
                          ),
                        ),
                      ),
                    ),
            ),
        ],
      ),
    );
  }

  static const double _clear = 24;
  static const double _clearGlyph = 14;
}

/// A form's field: its [labelText] in the small capitals, then on
/// the dark rule the text typed (the medium at 16; the [hintText] in
/// the tertiary text colour) after an optional serif [prefix] ($), its [note] under
/// it. 16 above it. Says its label. A [child] stands in the typed line's
/// place, a control rather than text (a cheque's When and its chips: 4
/// above it, 6 under it, at its start, no rule). A [value] stands there
/// read only: the text as typed, which no one here types (a transfer's
/// note shown on its cheque). On a cheque the rule is the faint text colour
///, the text colour off one. A control that names itself in the label's text (a
/// slider's `label`, a switch's `semanticLabel`) is heard saying them once.
///
/// ```dart
/// LedgerField(labelText: 'Note', controller: note, hintText: 'What it is for')
/// ```
///
/// ```dart
/// LedgerField(labelText: 'When', child: LedgerSegmentedControl(options: const ['Today', 'Later'], value: when, onChanged: pick))
/// ```
///
/// ```dart
/// LedgerField(labelText: 'Note', value: 'November top-up')
/// ```
class LedgerField extends StatelessWidget {
  /// A field named [labelText]: typed with a [controller], a [child] control, or a
  /// read-only [value].
  const LedgerField({
    required this.labelText,
    this.controller,
    this.hintText,
    this.prefix,
    this.note,
    this.onChanged,
    this.keyboardType,
    this.focusNode,
    this.child,
    this.value,
    this.autofocus = false,
    this.style,
    this.errorText,
    super.key,
  }) : assert(
         value == null || (controller == null && child == null),
         'a value is shown read only, with no controller or child',
       );

  /// The field's name, in the small capitals over it.
  final String labelText;

  /// The text typed; the field makes its own when none is given, and never
  /// disposes one it was given.
  final TextEditingController? controller;

  /// The text shown while it is empty.
  final String? hintText;

  /// Text in the serif before the typed ones (`$`).
  final String? prefix;

  /// A line under the field.
  final Widget? note;

  /// Called with the text as they are typed.
  final ValueChanged<String>? onChanged;

  /// {@macro ledger.autofocus}
  final bool autofocus;

  /// The keyboard the field asks for.
  final TextInputType? keyboardType;

  /// {@macro ledger.focusNode}
  final FocusNode? focusNode;

  /// A control in the typed line's place; it speaks for itself.
  final Widget? child;

  /// Text shown read only on the typed line, read as the field's value.
  final String? value;

  /// Its look, over `components.textField`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth` and `shadows`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextEditingController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('prefix', prefix, defaultValue: null))
      ..add(ledgerSlotProperty('note', note, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<TextInputType>(
          'keyboardType',
          keyboardType,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('value', value, defaultValue: null));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  // The name a control gives its own node, seen through the wrappers a form
  // puts round a control.
  static String? _ownName(Widget? w) => switch (w) {
    LedgerSlider(:final label) => ledgerTextOf(label),
    LedgerSwitch(:final semanticLabel) => semanticLabel,
    Align(:final child) ||
    Padding(:final child) ||
    SizedBox(:final child) ||
    ConstrainedBox(:final child) => _ownName(child),
    _ => null,
  };

  // A control that already says the label's words: the field draws the label
  // but does not say it, so it is read once, not "Depth, Depth".
  bool get _labelSaid {
    final own = _ownName(child)?.trim().toLowerCase();
    return own != null &&
        own.isNotEmpty &&
        own == labelText.trim().toLowerCase();
  }

  /// What is wrong, under the field in the danger ink in the [note]'s place,
  /// as a text field writes its error: the rule turns to the danger red, a
  /// [child] control shows its own error state, and a screen reader hears
  /// the field as invalid, the error as its hint.
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final errorText = this.errorText;
    if (errorText == null || value != null) {
      // A read-only value keeps its own node, saying the error as its hint.
      return Semantics(
        textField: child == null,
        readOnly: value != null,
        value: value,
        container: child != null,
        label: _labelSaid ? null : labelText,
        hint: errorText,
        validationResult: errorText == null
            ? SemanticsValidationResult.none
            : SemanticsValidationResult.invalid,
        child: _column(
          context,
          _line(context, wrong: errorText != null),
          errorText == null ? null : Text(errorText),
        ),
      );
    }
    // In error the field stands on ui_core's: it names the control, gives it
    // the error as its hint, and marks it (and any control in [child])
    // invalid.
    return RawInputDecorator(
      labelText: labelText,
      errorText: errorText,
      focusNode: focusNode,
      builder: (context, parts) => _column(context, parts.control, parts.error),
      child: _line(context, wrong: true),
    );
  }

  // The label in the small capitals, the [line], and the error or the note.
  Widget _column(BuildContext context, Widget line, Widget? error) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.textField], const {});
    return Padding(
      padding:
          so.padding(Directionality.of(context)) ??
          const EdgeInsets.only(top: LedgerSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: LedgerSpacing.s4,
        children: [
          ExcludeSemantics(
            child: Text(
              upperCaseFor(labelText, Localizations.maybeLocaleOf(context)),
              style: t.label.colored(t.textSecondary),
            ),
          ),
          line,
          if (error != null)
            DefaultTextStyle(
              style: t.bodySmall.sized(12).line(16).colored(t.over),
              child: error,
            )
          else if (note case final n?)
            ledgerText(n, style: t.bodySmall.sized(12).line(16)),
        ],
      ),
    );
  }

  // The [child] control, or the typed or read-only line on its rule.
  Widget _line(BuildContext context, {required bool wrong}) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf(
      [style, t.components.textField],
      {
        if (value != null && child == null) WidgetState.disabled,
        if (wrong) WidgetState.error,
      },
    );
    final words = t.rowTitle.sized(16).line(24);
    final shown = value;
    if (child case final control?) {
      return Padding(
        padding: const EdgeInsets.only(
          top: LedgerSpacing.s4,
          bottom: LedgerSpacing.s6,
        ),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: control,
        ),
      );
    }
    return Container(
      constraints: so.sized(const BoxConstraints()),
      padding: const EdgeInsets.only(
        top: LedgerSpacing.s4,
        bottom: LedgerSpacing.s8,
      ),
      decoration: BoxDecoration(
        color: so.backgroundColor,
        borderRadius: ledgerGivesCorners(so)
            ? ledgerRadius(t, so, RawCorner.none)
            : null,
        boxShadow: so.lift(null),
        border: Border(
          // In error the rule is the danger red, as a text field's.
          bottom: wrong
              ? so.sideOver(t.danger) ??
                    BorderSide(color: so.edgeOver(t.danger))
              : so.side ??
                    BorderSide(
                      color:
                          so.sideColor ??
                          (LedgerOnCheque.of(context)
                              ? t.textFaint
                              : t.headRule),
                    ),
        ),
      ),
      // A sum reads left to right in either direction, its sign
      // before the figures.
      child: Directionality(
        textDirection: prefix == null
            ? Directionality.of(context)
            : TextDirection.ltr,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          spacing: LedgerSpacing.s6,
          children: [
            if (prefix case final p?)
              Text(
                p,
                style: t.figureSmall
                    .sized(22)
                    .line(22)
                    .tracked(0)
                    .colored(t.textSecondary),
              ),
            Expanded(
              child: shown != null
                  ? ExcludeSemantics(
                      child: Text(
                        shown,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                        style: so.textStyleIn(
                          words,
                          so.foregroundColor ?? t.textPrimary,
                        ),
                      ),
                    )
                  : LedgerTextInput(
                      autofocus: autofocus,
                      controller: controller,
                      hintText: hintText,
                      style: so.textStyleIn(
                        words,
                        so.foregroundColor ?? t.textPrimary,
                      ),
                      hintStyle: so
                          .textStyleOver(words)
                          .copyWith(fontWeight: FontWeight.w400)
                          .colored(t.textTertiary),
                      onChanged: onChanged,
                      keyboardType: keyboardType,
                      focusNode: focusNode,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// How large a [LedgerStepper] stands.
enum LedgerStepperSize {
  /// The budget's sum: the figure in the serif, 72 (88 on the
  /// desktop), between two 48 rings. A display figure, stepped but not
  /// typed: a budget, a balance to set.
  figure,

  /// A form's number: written on a field's rule at the text field's
  /// height, its label in the small capitals over it, its help or error
  /// under it, the − and + rings at the line's end. The number takes
  /// typing.
  field,
}

/// A number stepped down and up by [step] between [min] and [max]; its
/// ring at a bound is off, and [onChanged] null holds it.
///
/// [size] [LedgerStepperSize.field] is a form's number (an estimate in
/// minutes, a count of copies): written on the text field's rule, at its
/// height, so it stands level with a field beside it; [labelText] in the small
/// capitals over the line, [helperText] or [errorText] under it. The number takes
/// typing in the reader's digits, read as Enter is pressed or the focus
/// leaves and kept within [min] and [max]; while a typed number is outside
/// them the field says so in its error ('From 5 to 480'; in another language
/// the range in its digits, '٥–٤٨٠'; [errorText] given says that instead).
/// Up and Down step it, Page Up and Page Down by ten steps; the rings step
/// once on a press and repeat while held. A screen reader hears one
/// adjustable number named [labelText]. [format] says the number to a screen
/// reader ('45 minutes'); the line shows the plain number.
///
/// [LedgerStepperSize.figure], the default, is the budget's stepper
///: the sum in the serif, 72 (88 on the desktop), between two
/// 48 rings that lower and raise it by [step], read as an adjustable value:
/// the plain number unless [format] says otherwise (a budget passes whole
/// dollars, `format: (v) => LedgerFormat.money(context, v, showCents: false)`); each ring says
/// its [lowerLabel] or [raiseLabel] whole ('Lower the budget'), or, left
/// unset, Lower or Raise and the [labelText]. The sum stands on its input's
/// own line, 1.05 of its size (75.6 at 72, 92.4 at 88, as the budget and
/// add money sheets measure). [showRings]
/// false shows the sum alone, chosen from elsewhere (the add sheet's
/// amount under its chips: 4 above, 8 under),
/// still an adjustable value with [onChanged]; centred on a phone, at its
/// slot's start from 600, as the rings are.
///
/// ```dart
/// LedgerStepper(value: 250, labelText: 'Monthly budget', format: (v) => LedgerFormat.money(context, v, showCents: false), onChanged: (v) {})
/// ```
///
/// ```dart
/// LedgerStepper(value: 250, labelText: 'Monthly budget', format: (v) => LedgerFormat.money(context, v, showCents: false), lowerLabel: 'Lower the budget', raiseLabel: 'Raise the budget', onChanged: (v) {})
/// ```
///
/// ```dart
/// LedgerStepper(value: 110, labelText: 'Amount to add', step: 1, showRings: false, format: (v) => LedgerFormat.money(context, v, showCents: false))
/// ```
///
/// ```dart
/// LedgerStepper(size: LedgerStepperSize.field, labelText: 'Estimate (minutes)', value: 45, min: 5, max: 480, step: 5, format: (minutes) => '$minutes minutes', onChanged: (v) {})
/// ```
class LedgerStepper extends StatelessWidget {
  /// A [value] named [labelText], lowered and raised by [step].
  const LedgerStepper({
    required this.value,
    required this.labelText,
    this.step = 5,
    this.min = 0,
    this.max,
    this.size = LedgerStepperSize.figure,
    this.format,
    this.lowerLabel,
    this.raiseLabel,
    this.helperText,
    this.errorText,
    this.onChanged,
    this.showRings = true,
    this.style,
    super.key,
  }) : assert(step > 0),
       assert(max == null || max >= min);

  /// The sum.
  final num value;

  /// What the sum is, for a screen reader.
  final String labelText;

  /// How much a ring lowers or raises the sum.
  final num step;

  /// The lowest the sum goes.
  final num min;

  /// The highest the sum goes; null sets no bound.
  final num? max;

  /// How large it stands: the budget's [LedgerStepperSize.figure], or a
  /// form's [LedgerStepperSize.field].
  final LedgerStepperSize size;

  /// Formats the value a screen reader hears, and the figure's text. Null
  /// is the plain number in the reader's digits, on both sizes; money is
  /// the caller's (`(value) => LedgerFormat.money(context, value, showCents: false)`
  /// for a budget's whole dollars). A field shows the plain number either
  /// way.
  final String Function(num value)? format;

  /// The lower ring's text; null reads 'Lower' and the [labelText].
  final String? lowerLabel;

  /// The raise ring's text; null reads 'Raise' and the [labelText].
  final String? raiseLabel;

  /// Called with the new sum; null holds it.
  final ValueChanged<num>? onChanged;

  /// A field's help under its rule.
  final String? helperText;

  /// What is wrong with the number: a field's under its rule in the danger
  /// red (a typed number outside [min] and [max] says so itself); a figure's
  /// under the sum, its rings in the danger red. Null while it is fine. Either
  /// is heard as invalid, the error as its hint.
  final String? errorText;

  /// Whether a figure's lower and raise rings stand at its ends.
  final bool showRings;

  /// Its look, over `components.stepper`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<num>('value', value))
      ..add(StringProperty('labelText', labelText))
      ..add(DiagnosticsProperty<num>('step', step))
      ..add(DiagnosticsProperty<num>('min', min))
      ..add(DiagnosticsProperty<num>('max', max, defaultValue: null))
      ..add(EnumProperty<LedgerStepperSize>('size', size))
      ..add(ObjectFlagProperty<Object?>.has('format', format))
      ..add(StringProperty('lowerLabel', lowerLabel, defaultValue: null))
      ..add(StringProperty('raiseLabel', raiseLabel, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<num>>.has('onChanged', onChanged))
      ..add(FlagProperty('showRings', value: showRings, ifTrue: 'showRings'));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (this.size == LedgerStepperSize.field) {
      return _StepperField(stepper: this);
    }
    final t = context.ledgerTheme;
    // Its own error, or the error of a field round it.
    final errorText = this.errorText;
    final wrong = errorText != null || RawInputDecorator.isErrorOf(context);
    final so = LedgerStyleOf(
      [style, t.components.stepper],
      {
        if (onChanged == null) WidgetState.disabled,
        if (wrong) WidgetState.error,
      },
    );
    final wide = LedgerLayout.isWide(context);
    // The plain number unless the caller formats it: money is opt-in.
    String display(num amount) =>
        format?.call(amount) ??
        RawWidgetsLocalizations.of(context).formatDecimal(amount);
    final words = display(value);
    final canLower = onChanged != null && value - step >= min;
    final canRaise = onChanged != null && (max == null || value + step <= max!);
    final size = wide ? _sizeWide : _size;
    // The input's box is its line (75.6 in Chrome), held to the whole
    // pixel (76, 92 on the desktop) so the 48 rings centred on it, and the
    // rows under it, stand on whole pixels; it grows with the reader's text
    // size, and a sum wider than its slot is set smaller, never cut.
    final centred = showRings || !LedgerLayout.keepsMeasure(context);
    final sum = SizedBox(
      height: (MediaQuery.textScalerOf(context).scale(size) * _line)
          .roundToDouble(),
      child: ExcludeSemantics(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          // Between its rings, or alone at its slot's start from 600 (a
          // phone centres it).
          alignment: centred
              ? Alignment.center
              : AlignmentDirectional.centerStart,
          child: Text(
            words,
            maxLines: 1,
            softWrap: false,
            style: so.textStyleIn(
              t.figure.sized(size).line(size * _line).tracked(-.01),
              so.foregroundColor ?? t.textPrimary,
            ),
          ),
        ),
      ),
    );
    Widget ring(RawGlyph role, IconData icon, String name, VoidCallback? tap) {
      final own = LedgerStyleOf(
        [style, t.components.stepper],
        {if (tap == null) WidgetState.disabled, if (wrong) WidgetState.error},
      );
      final box = own.sized(BoxConstraints.tight(const Size.square(_ring)));
      // In error the rings take the danger red, as a date's pills do.
      final line = wrong ? t.danger : t.textPrimary;
      final face = own.dress(
        LedgerSurfaceStyle(
          foregroundColor: own.foregroundColor ?? line,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: own.sideColor ?? line),
          ),
        ),
      );
      return LedgerPressable(
        onTap: tap,
        semanticLabel: name,
        borderRadius:
            face.decoration.borderRadius ??
            BorderRadius.circular(box.minHeight / 2),
        child: Container(
          constraints: box,
          alignment: Alignment.center,
          decoration: face.decoration,
          child: LedgerRoleGlyph(
            role,
            icon,
            size: own.iconSize ?? _glyph,
            color: face.foregroundColor,
          ),
        ),
      );
    }

    // The error under the sum in the danger ink, as a field writes it; the
    // figure's node says it as its hint.
    Widget withError(Widget figure) => errorText == null
        ? figure
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: centred
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start,
            children: [
              figure,
              ExcludeSemantics(
                child: Text(
                  errorText,
                  textAlign: centred ? TextAlign.center : TextAlign.start,
                  style: t.bodySmall.sized(12).line(16).colored(t.over),
                ),
              ),
            ],
          );
    return Semantics(
      container: true,
      label: labelText,
      value: words,
      hint: errorText,
      validationResult: wrong
          ? SemanticsValidationResult.invalid
          : SemanticsValidationResult.none,
      increasedValue: canRaise ? display(value + step) : null,
      decreasedValue: canLower ? display(value - step) : null,
      onIncrease: canRaise ? () => onChanged!(value + step) : null,
      onDecrease: canLower ? () => onChanged!(value - step) : null,
      child: withError(
        showRings
            ? Padding(
                padding:
                    so.padding(Directionality.of(context)) ??
                    const EdgeInsets.only(
                      top: LedgerSpacing.s6,
                      bottom: LedgerSpacing.s10,
                    ),
                // From 600 at its measure, at the start of its slot: its
                // rings round the sum, not at the ends of a wide column.
                child: LedgerLayout.atMeasure(
                  context,
                  Row(
                    spacing: LedgerSpacing.s16,
                    children: [
                      ring(
                        RawGlyph.remove,
                        LucideIcons.minus,
                        lowerLabel ??
                            LedgerLocalizations.of(context).lower(labelText),
                        canLower ? () => onChanged!(value - step) : null,
                      ),
                      Expanded(child: sum),
                      ring(
                        RawGlyph.add,
                        LucideIcons.plus,
                        raiseLabel ??
                            LedgerLocalizations.of(context).raise(labelText),
                        canRaise ? () => onChanged!(value + step) : null,
                      ),
                    ],
                  ),
                ),
              )
            // `.add-amount`: 4 above, 8 under.
            : Padding(
                padding:
                    so.padding(Directionality.of(context)) ??
                    const EdgeInsets.only(
                      top: LedgerSpacing.s4,
                      bottom: LedgerSpacing.s8,
                    ),
                child: sum,
              ),
      ),
    );
  }

  static const double _ring = 48;
  static const double _glyph = 20;
  static const double _size = 72;
  static const double _sizeWide = 88;

  // `.stepper-input`: 400 72/1.05 (88 on the desktop); Chrome keeps that
  // line on this input (the live sheets' boxes: 75.59 and 92.4 tall).
  static const double _line = 1.05;
}

/// A [LedgerStepper] at [LedgerStepperSize.field]: ui_core's number field
/// written on a Ledger field's rule.
class _StepperField extends StatefulWidget {
  const _StepperField({required this.stepper});

  final LedgerStepper stepper;

  @override
  State<_StepperField> createState() => _StepperFieldState();
}

class _StepperFieldState extends State<_StepperField> {
  final FocusNode _focus = FocusNode(debugLabel: 'LedgerStepper');
  final TextEditingController _controller = TextEditingController();

  // What the typed number breaks, while it has focus: its bounds, or that
  // it does not read as a number.
  String? _wrong;

  LedgerStepper get _s => widget.stepper;

  // A whole step from a whole least value keeps whole numbers.
  bool get _whole => _s.step is int && _s.min is int;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_check);
    _focus.addListener(_check);
  }

  @override
  void dispose() {
    _controller.removeListener(_check);
    _focus.removeListener(_check);
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _check() {
    if (!mounted) return;
    // The number field writes the value into its text as the value comes
    // in, which may be mid-build: say what is wrong once the frame is laid.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => _check());
      return;
    }
    final wrong = _wrongOf(_controller.text.trim());
    if (wrong != _wrong) setState(() => _wrong = wrong);
  }

  String? _wrongOf(String text) {
    if (!_focus.hasFocus || text.isEmpty) return null;
    final l = RawWidgetsLocalizations.of(context);
    final read = l.parseDecimal(text);
    final max = _s.max;
    if (read != null && read >= _s.min && (max == null || read <= max)) {
      return null;
    }
    final from = l.formatDecimal(_s.min);
    // In English in words; in another language the range alone, in its
    // digits ("٥–٤٨٠", "≥ ٥"), as ui_core has no words for it.
    if ((Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') != 'en') {
      return max == null
          ? '\u2265 $from'
          : '$from\u2013${l.formatDecimal(max)}';
    }
    if (read == null) return 'Enter a number';
    return max == null
        ? 'At least $from'
        : 'From $from to ${l.formatDecimal(max)}';
  }

  @override
  Widget build(BuildContext context) {
    final s = _s;
    final t = context.ledgerTheme;
    final l = RawWidgetsLocalizations.of(context);
    final enabled = s.onChanged != null;
    final whole = _whole;
    num taken(double v) => whole ? v.round() : v;
    String say(num n) => s.format?.call(n) ?? l.formatDecimal(n);
    final error = s.errorText ?? _wrong;
    final so = LedgerStyleOf(
      [s.style, t.components.stepper, t.components.textField],
      {
        if (!enabled) WidgetState.disabled,
        if (error != null || RawInputDecorator.isErrorOf(context))
          WidgetState.error,
      },
    );
    final ink =
        so.foregroundColor ?? (enabled ? t.textPrimary : t.textTertiary);
    // The figures typed as a text field's words, each as wide as the next.
    final words = LedgerTextField.textStyleOf(t)
        .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    final height = ledgerGrownHeight(context, LedgerTextField.heightOf(t));
    Widget ring(RawNumberFieldButtonDetails button) {
      final off = button.states.contains(WidgetState.disabled);
      final pressed = button.states.contains(WidgetState.pressed);
      final hovered = button.states.contains(WidgetState.hovered);
      final line = off ? t.textFaint : t.textPrimary;
      // However small the floor, the rings stand 8 apart: on a pointer's
      // floor they met. Each stands at its target's end, so the last ends
      // on the line's end, as a field's acts do (centred, it fell short).
      return SizedBox(
        width: math.max(
          RawTapTargets.of(context).sizeOn().width,
          _ring + LedgerSpacing.s8,
        ),
        height: height,
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Container(
            width: _ring,
            height: _ring,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: pressed
                  ? t.textPrimary
                  : hovered
                  ? t.surfaceAlt
                  : t.textPrimary.withValues(alpha: 0),
              border: Border.all(color: line),
            ),
            child: LedgerRoleGlyph(
              button.isIncrement ? RawGlyph.add : RawGlyph.remove,
              button.isIncrement ? LucideIcons.plus : LucideIcons.minus,
              size: so.iconSize ?? _glyph,
              color: pressed ? t.background : line,
            ),
          ),
        ),
      );
    }

    final number = RawNumberField(
      value: s.value.toDouble(),
      onChanged: enabled
          // The number field tells only of a change, and of none while
          // empty: an emptied field puts its number back.
          ? (to) {
              if (to != null) s.onChanged!(taken(to));
            }
          : null,
      min: s.min.toDouble(),
      max: s.max?.toDouble(),
      step: s.step.toDouble(),
      pageStep: s.step.toDouble() * 10,
      fractionDigits: whole ? 0 : null,
      controller: _controller,
      focusNode: _focus,
      semanticLabel: s.labelText,
      semanticFormatterCallback: (v) => say(taken(v)),
      fieldBuilder: (context, field) {
        final input = RawTextField(
          controller: field.controller,
          focusNode: field.focusNode,
          keyboardType: field.keyboardType,
          inputFormatters: field.inputFormatters,
          onEditingComplete: field.onEditingComplete,
          readOnly: !enabled,
          enableInteractiveSelection: enabled,
          maxLines: 1,
          // What Material's field laid under the look's words, the words winning.
          style: _materialBody.merge(so.textStyleIn(words, ink)),
          cursorColor: t.textPrimary,
          cursorWidth: 1.5,
          keyboardAppearance: t.brightness,
          contextMenuBuilder: LedgerTextContextMenu.editable,
          selectionControls: LedgerTextSelectionControls.of(
            RawPlatformScope.of(context),
          ),
          magnifierConfiguration: LedgerTextMagnifier.configuration,
        );
        // ui_core's node steps the number, so it says the number too: a
        // Material text field says whether it is enabled, which keeps it
        // from merging there, so the value is given on the node round it.
        return ListenableBuilder(
          listenable: field.controller,
          builder: (context, child) {
            final read = l.parseDecimal(field.controller.text.trim());
            return Semantics(
              value: read == null ? field.controller.text : say(taken(read)),
              child: child,
            );
          },
          // The input's node stands over the whole line, a finger's
          // height, not over its one line of figures.
          child: MergeSemantics(
            child: ledgerCapCenter(
              words,
              RawTextEntryBox(minHeight: height, maxLines: 1, child: input),
            ),
          ),
        );
      },
      buttonBuilder: (context, button) => ring(button),
      // The number at the line's start, as a field's words; its rings at
      // the end, as a field's acts.
      layoutBuilder: (context, field, decrement, increment) => Row(
        children: [
          Expanded(child: field),
          decrement,
          increment,
        ],
      ),
    );
    final framed = RawInputDecorator(
      // The number field names itself; the frame shows the label.
      mergeSemantics: false,
      helperText: s.helperText,
      errorText: error,
      enabled: enabled,
      focusNode: _focus,
      builder: (context, parts) => LedgerFieldFrame(
        parts: parts,
        displayLabel: s.labelText,
        focusNode: _focus,
        labelCursor: SystemMouseCursors.text,
        line: parts.control,
      ),
      // A press on a ring is the field's, not a tap outside its words.
      child: TextFieldTapRegion(child: number),
    );
    // A number is a short entry: at its measure from 600, as a sum is.
    return LedgerLayout.measured(context, framed);
  }

  // The rings: a 32 circle in a target the tap floor wide, the glyph at 16.
  static const double _ring = 32;
  static const double _glyph = 16;
}

// What Material's text field laid under a style it was given (its theme's
// body text): every value the given style sets wins over it.
const TextStyle _materialBody = TextStyle(
  inherit: false,
  fontSize: 16,
  fontWeight: FontWeight.w400,
  letterSpacing: .5,
  height: 1.5,
  textBaseline: TextBaseline.alphabetic,
  leadingDistribution: TextLeadingDistribution.even,
  decoration: TextDecoration.none,
);
