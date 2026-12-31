import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../glyphs.dart';
import '../helpers/cap_label.dart';
import '../helpers/controls.dart';
import '../helpers/field.dart';
import '../helpers/styled.dart';
import '../helpers/tap_band.dart';
import '../helpers/text_entry.dart';
import '../localizations.dart';
import '../shapes.dart';
import '../theme.dart';
import 'form_field.dart';
import 'pressable.dart';

/// A whole number with a button on each side to change it, such as a number of
/// guests. Holding a button repeats it.
///
/// ```dart
/// MinimalNumberField(value: pages, min: 5, max: 50, step: 5, unit: 'pages', labelText: 'Pages', onChanged: setPages)
/// ```
class MinimalNumberField extends StatefulWidget {
  /// A number from [min] to [max], at [value].
  const MinimalNumberField({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    this.step = 1,
    this.onChanged,
    this.labelText,
    this.format,
    this.unit,
    this.style,
    this.errorText,
    this.invalid = false,
  }) : assert(min <= max),
       assert(value >= min && value <= max),
       assert(step > 0);

  /// The number.
  final int value;

  /// The lowest number.
  final int min;

  /// The highest number.
  final int max;

  /// How much a press changes it.
  final int step;

  /// Called with the new number; null disables it.
  final ValueChanged<int>? onChanged;

  /// What it counts, which a screen reader reads with the buttons. It isn't
  /// shown.
  final String? labelText;

  /// The text of a number, such as `3×`; null shows only the number. Put a word
  /// in [unit].
  final String Function(int)? format;

  /// The unit after the number, such as `pages`.
  final String? unit;

  /// Its style, over [MinimalComponentThemes.numberField]. Its width can't be
  /// set.
  ///
  /// Also uses `iconColor`.
  final MinimalStyle? style;

  /// The error text under it. In a [MinimalFormField], give it to the field
  /// instead.
  final String? errorText;

  /// Whether the number is wrong: the border is red, without an error text.
  final bool invalid;

  @override
  State<MinimalNumberField> createState() => _MinimalNumberFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('value', value))
      ..add(IntProperty('min', min))
      ..add(IntProperty('max', max))
      ..add(IntProperty('step', step, defaultValue: 1))
      ..add(ObjectFlagProperty<ValueChanged<int>>.has('onChanged', onChanged))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(ObjectFlagProperty<String Function(int)>.has('format', format))
      ..add(StringProperty('unit', unit, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      )
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('invalid', value: invalid, ifTrue: 'invalid'));
  }
}

class _MinimalNumberFieldState extends State<MinimalNumberField> {
  Timer? _timer;

  /// The number reached while a button is held.
  int? _repeated;

  void _stop() {
    _timer?.cancel();
    _timer = null;
    _repeated = null;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(MinimalNumberField old) {
    super.didUpdateWidget(old);
    if (widget.onChanged == null ||
        widget.min != old.min ||
        widget.max != old.max) {
      _stop();
    }
  }

  void _change(int direction) {
    final onChanged = widget.onChanged;
    if (onChanged == null) return _stop();
    final from = _repeated ?? widget.value;
    final next = (from + direction * widget.step).clamp(widget.min, widget.max);
    if (next == from) return _stop();
    _repeated = next;
    RawHaptics.of(context).selectionChanged?.call();
    onChanged(next);
  }

  void _tap(int direction) {
    _stop();
    _change(direction);
    _repeated = null;
  }

  void _hold(int direction) {
    _stop();
    _repeated = widget.value;
    _change(direction);
    _timer = Timer(MinimalChromeMetrics.holdDelay, () {
      _timer = Timer.periodic(
        MinimalChromeMetrics.holdRepeat,
        (_) => _change(direction),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final format =
        widget.format ?? RawWidgetsLocalizations.of(context).formatDecimal;
    final unit = widget.unit;
    final wrong =
        widget.invalid ||
        widget.errorText != null ||
        MinimalFieldErrorScope.of(context);
    final so = RawStyleOf(
      [widget.style, t.components.numberField],
      {
        if (widget.onChanged == null) WidgetState.disabled,
        if (wrong) WidgetState.error,
      },
    );
    final layered = so.textStyle;
    final style = layered == null ? t.monoValue : t.monoValue.merge(layered);
    final ink = so.foregroundColor ?? t.foreground;
    final outline = so.outlineOr(t, RawCorner.small, t.shapes.small);
    final rimColour =
        so.side?.color ?? so.sideColor ?? (wrong ? t.destructive : t.border);
    // The unit word is Geist at the value's size, quieter than the figure.
    final unitStyle = t.body.copyWith(
      fontSize: style.fontSize,
      height: style.height,
      color: t.mutedForeground,
    );
    String spoken(int v) => unit == null ? format(v) : '${format(v)} $unit';
    TextSpan printed(String figure) => TextSpan(
      children: [
        TextSpan(text: figure, style: style.c(ink)),
        if (unit != null) TextSpan(text: ' $unit', style: unitStyle),
      ],
    );
    // The box is sized by the widest printed value in range, so it holds
    // still while the digits change.
    final widest = [
      format(widget.min),
      format(widget.max),
    ].reduce((a, b) => a.length >= b.length ? a : b);
    // Under it, one steady slot for every stepper (scaled with the type),
    // so a column of them lines up whatever each one counts.
    final steady =
        MediaQuery.textScalerOf(context).scale(style.fontSize ?? 13) *
        MinimalControlMetrics.stepperValueEm;
    // The standard control at the theme's density, like the fields beside
    // it. Larger type grows the box, and the buttons' height with it, rather
    // than clipping the figure.
    final rest = t.density.height(MinimalChromeMetrics.control);
    final side = so
        .boxSize(
          Size(
            0,
            math.max(
              minimalGrownHeight(context, rest),
              minimalLineHeight(context, style) + 2 * MinimalSpacing.s4,
            ),
          ),
        )
        .height;
    final inner = rest - 2 * t.hairline;
    final tall = side - 2 * t.hairline;

    final live = widget.onChanged != null;

    Widget button(int direction) {
      final enabled =
          live &&
          (direction < 0
              ? widget.value > widget.min
              : widget.value < widget.max);
      final words = MinimalLocalizations.of(context);
      final name = widget.labelText ?? words.quantity;
      final action = direction < 0
          ? words.decrease(name)
          : words.increase(name);
      final glyph = SizedBox(
        width: inner,
        height: tall,
        child: MinimalGlyph(
          direction < 0 ? RawGlyph.remove : RawGlyph.add,
          size: so.iconSize ?? MinimalIconSize.i16,
          color: so.iconColor ?? t.foreground,
        ),
      );
      // A stepper with no onChanged dims as a whole below, so its buttons
      // are announced disabled without dimming a second time.
      if (!live) {
        // The key keeps its target's room, so a stepper switched off keeps
        // its size.
        return RawTapTargetPadding(
          child: Semantics(
            container: true,
            button: true,
            enabled: false,
            label: action,
            value: spoken(widget.value),
            child: glyph,
          ),
        );
      }
      return MinimalPressable(
        onPressed: enabled ? () => _tap(direction) : null,
        enabled: enabled,
        shape: MinimalShapes.inset(outline, t.hairline),
        style: so.press,
        semanticLabel: action,
        // Each key carries the value, so each is heard as invalid.
        invalid: wrong,
        child: Semantics(
          value: spoken(widget.value),
          child: GestureDetector(
            // The whole key holds, not only its glyph.
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onLongPressStart: enabled ? (_) => _hold(direction) : null,
            onLongPressEnd: (_) => _stop(),
            onLongPressCancel: _stop,
            child: glyph,
          ),
        ),
      );
    }

    final rule = Container(width: t.hairline, color: rimColour);
    final control = Container(
      height: side,
      decoration: minimalFrame(
        outline,
        fill: so.backgroundColor ?? t.card,
        side: so.side ?? minimalLineSide(rimColour, t.hairline),
        shadows: so.lift(t, null),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          button(-1),
          rule,
          // The buttons carry the value for a screen reader.
          ExcludeSemantics(
            child: Padding(
              padding: so.paddingIn(context) ?? MinimalInsets.horizontal8,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: steady),
                // The figure by its capitals, level with the labels of the
                // controls beside it (the widest value under it shares its
                // line, so both move as one).
                child: minimalCapLabel(
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Opacity(
                        opacity: 0,
                        child: Text.rich(printed(widest), maxLines: 1),
                      ),
                      Text.rich(printed(format(widget.value)), maxLines: 1),
                    ],
                  ),
                ),
              ),
            ),
          ),
          rule,
          button(1),
        ],
      ),
    );
    // At a finger the field stands in a band as tall as the floor, its
    // steppers a finger wide.
    final banded = minimalTapStrip(context, RawStepButtons(child: control));
    final shown = live
        ? banded
        : Opacity(opacity: t.disabledOpacity, child: banded);
    final errorText = widget.errorText;
    if (errorText == null) return shown;
    // The message under the field, as a form field prints it; the field
    // keeps its own width on the start edge.
    return MinimalFormField(
      errorText: errorText,
      group: true,
      enabled: live,
      child: Align(alignment: AlignmentDirectional.centerStart, child: shown),
    );
  }
}
