import '../../styled.dart';

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../icons.dart';
import '../../parts/measure.dart';
import '../../parts/mobile.dart';
import '../../theme.dart';
import '../../parts/windows.dart';
import '../icon/icon.dart';
import '../input/field_core.dart';
import '../pressable/pressable.dart';
import '../../parts/subtle.dart';

/// A field for a number, with buttons to raise and lower it.
///
/// A typed number counts when the user presses Enter or leaves the field; other
/// text is replaced by the last number.
///
/// ```dart
/// Fluent2SpinButton(semanticLabel: 'Seats', value: seats, min: 1, max: 50, onChanged: (v) => setState(() => seats = v.toInt()))
/// ```
///
/// With [onClear] the field can be empty, for a number that isn't needed:
///
/// ```dart
/// Fluent2SpinButton(hintText: 'No limit', value: limit, onChanged: (v) => setState(() => limit = v), onClear: () => setState(() => limit = null))
/// ```
class Fluent2SpinButton extends StatefulWidget {
  /// A number field with [value]. It doesn't allow [Fluent2InputSize.large].
  const Fluent2SpinButton({
    required this._value,
    required this.onChanged,
    this.onClear,
    this.semanticLabel,
    this.hintText,
    this.min,
    this.max,
    this.step = 1,
    this.format,
    this.size = Fluent2InputSize.medium,
    this.appearance = Fluent2InputAppearance.outline,
    this.invalid = false,
    this.width = 120,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  }) : assert(
         size != Fluent2InputSize.large,
         "Fluent's SpinButton is small or medium",
       );

  /// Its style, over [Fluent2ThemeData.textFieldTheme].
  ///
  /// Doesn't use `foreground` and `tapTargetSize`. Also uses `depth` and
  /// `shadows`.
  final Fluent2Style? style;

  /// The number. Give null for an empty field; this is 0 then.
  num get value => _value ?? 0;
  final num? _value;

  /// Called with the new number; null disables the field.
  final ValueChanged<num>? onChanged;

  /// Called when the user empties the field; give a null [value] then. On
  /// Windows the field also gets a button for it. When null, an emptied field
  /// shows its last number again.
  final VoidCallback? onClear;

  /// The name for a screen reader; when null, the label of the form field
  /// around it.
  final String? semanticLabel;

  /// Shown while it is empty.
  final String? hintText;

  /// The lowest number; no limit when null.
  final num? min;

  /// The highest number; no limit when null.
  final num? max;

  /// How much one press of a button changes the number.
  final num step;

  /// Writes the number as text, such as "3 days", while the field doesn't have
  /// the focus.
  final String Function(num value)? format;

  /// The size.
  final Fluent2InputSize size;

  /// {@macro fluent2.appearance}
  final Fluent2InputAppearance appearance;

  /// {@macro fluent2.invalid}
  final bool invalid;

  /// The width at normal text size; it grows with the text. `double.infinity`
  /// fills the parent, up to 320 from a window width of 600.
  final double width;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  @override
  State<Fluent2SpinButton> createState() => _Fluent2SpinButtonState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<num>('value', _value))
      ..add(ObjectFlagProperty<ValueChanged<num>?>.has('onChanged', onChanged))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onClear', onClear))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<num>('min', min, defaultValue: null))
      ..add(DiagnosticsProperty<num>('max', max, defaultValue: null))
      ..add(DiagnosticsProperty<num>('step', step, defaultValue: 1))
      ..add(
        ObjectFlagProperty<String Function(num value)?>.has('format', format),
      )
      ..add(
        EnumProperty<Fluent2InputSize>(
          'size',
          size,
          defaultValue: Fluent2InputSize.medium,
        ),
      )
      ..add(
        EnumProperty<Fluent2InputAppearance>(
          'appearance',
          appearance,
          defaultValue: Fluent2InputAppearance.outline,
        ),
      )
      ..add(FlagProperty('invalid', value: invalid, ifTrue: 'invalid'))
      ..add(DoubleProperty('width', width, defaultValue: 120))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

class _Fluent2SpinButtonState extends State<Fluent2SpinButton> {
  // A whole value stepped by whole steps answers a whole number.
  num _out(double v) =>
      widget._value is! double && widget.step is int && v == v.roundToDouble()
      ? v.round()
      : v;

  // Whether the clear button shows, as WinUI's `DeleteButton`: while something
  // is typed in.
  bool _clears(Fluent2ThemeData t, Set<WidgetState> states, String words) =>
      widget.onClear != null &&
      fluent2OnWindows(t) &&
      states.contains(WidgetState.focused) &&
      words.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final scope = Fluent2FieldScope.maybeOf(context);
    final change = widget.onChanged;
    final live = change != null;
    final small = widget.size == Fluent2InputSize.small;
    final value = widget._value;
    final format = widget.format;
    final look = Fluent2StyleOf([widget.style, t.textFieldTheme], const {});
    final style =
        Fluent2FieldMetrics.typeOf(
              t,
              small ? Fluent2InputSize.small : Fluent2InputSize.medium,
            )
            .merge(look.textStyle)
            .c(live ? c.neutralForeground1 : c.neutralForegroundDisabled);
    final m = Fluent2FieldMetrics.of(widget.size, t, widget.appearance);
    final phone = fluent2OnMobile(t);
    final h = phone
        ? m.height
        : small
        ? 24.0
        : 32.0;
    // Fluent's SpinButton draws its border in an overlay over the root's
    // padding (10, small 8), so the words start that far from the edge,
    // the stroke inside it.
    final strokes = Fluent2FieldFrame.strokesOf(widget.appearance, t);
    // Under a finger the two steppers stand side by side, each a target as
    // tall as the field (or the floor, raised past it) square, and the field
    // grows by the room they add, so the figures keep theirs.
    final touch = Fluent2Layout.padded(context);
    final target = Fluent2Layout.controlExtent(context, h);
    // The line grows with its words at every text size, as a text field's
    // does (its editor a line of [style] tall), and the steppers take its
    // height: never under the control's own.
    final wordsTall =
        MediaQuery.textScalerOf(context).scale(style.fontSize ?? 14) *
        (style.height ?? 1);
    // Under a finger the words keep a hairline over and under where they
    // fill the target, as a text field's do (fluent2TouchTextLine).
    final line = math.max(
      touch ? target : math.max(h - strokes.vertical, 0.0),
      touch ? fluent2TouchTextLine(context, style) : wordsTall,
    );
    // Asked to take its parent's width, from 600 it stops at 320, its
    // buttons beside it under a finger included.
    final width = widget.width.isInfinite && fluent2Roomy(context)
        ? fluent2ControlMax - (touch ? 2 * target - 24 : 0)
        : widget.width.isInfinite
        ? widget.width
        : MediaQuery.textScalerOf(context).scale(widget.width);
    // The field's states, for the frame round it, and its words.
    var states = const <WidgetState>{};
    var words = '';
    VoidCallback? clear;
    return RawNumberField(
      value: value?.toDouble(),
      onChanged: !live
          ? null
          : (v) {
              if (v == null) {
                widget.onClear?.call();
                // Without [onClear] the field shows its number again.
                return setState(() {});
              }
              final next = _out(v);
              if (next != value) change(next);
            },
      min: widget.min?.toDouble(),
      max: widget.max?.toDouble(),
      step: widget.step.toDouble(),
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      semanticLabel: widget.semanticLabel ?? scope?.label,
      semanticFormatterCallback: format == null ? null : (v) => format(_out(v)),
      fieldBuilder: (context, field) {
        states = field.states;
        words = field.controller.text;
        clear = () {
          field.controller.clear();
          field.onEditingComplete();
        };
        final editor = Fluent2FieldEditor(
          isError: widget.invalid || (scope?.invalid ?? false),
          controller: field.controller,
          focusNode: field.focusNode,
          enabled: live,
          keyboardType: field.keyboardType,
          inputFormatters: field.inputFormatters,
          hint: widget.hintText,
          hintStyle: TextStyle(
            color: live
                ? fluent2PlaceholderColor(t, widget.appearance)
                : c.neutralForegroundDisabled,
          ),
          // Enter takes the typed value and, as Fluent's text fields do,
          // gives up the focus (a phone's keyboard closes); ui_core's keeps
          // it.
          onEditingComplete: () {
            field.onEditingComplete();
            field.focusNode.unfocus();
          },
          style: style,
        );
        // At rest the field says the value [format]'s way over the number,
        // which a screen reader still reads. The editor keeps its place either
        // way: built anew as the field takes the focus, it took a new node,
        // and on the web the browser's focus left the field.
        final rest =
            format != null &&
            value != null &&
            !states.contains(WidgetState.focused);
        return Stack(
          alignment: AlignmentDirectional.centerStart,
          children: [
            Opacity(
              opacity: rest ? 0 : 1,
              alwaysIncludeSemantics: true,
              child: editor,
            ),
            if (rest)
              IgnorePointer(
                child: ExcludeSemantics(
                  child: Text(
                    format(value),
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.clip,
                    style: style,
                  ),
                ),
              ),
          ],
        );
      },
      buttonBuilder: (context, button) => _Stepper(
        up: button.isIncrement,
        touch: touch,
        appearance: widget.appearance,
        states: button.states,
        glyph: look.iconSize ?? 16,
      ),
      // The editor joins ui_core's node, which takes its value from it: the
      // number is heard once, with its name and its steps. Not with [format]:
      // that node says its words at rest, and the editor the number under it.
      layoutBuilder: (context, field, down, up) {
        final frame = SizedBox(
          width: touch ? width + 2 * target - 24 : width,
          child: Fluent2FieldFrame(
            appearance: widget.appearance,
            style: widget.style,
            focused: states.contains(WidgetState.focused),
            enabled: live,
            invalid:
                widget.invalid ||
                (scope?.invalid ?? false) ||
                states.contains(WidgetState.error),
            // With [format] the words, flags and editing in one node the frame's
            // size, under ui_core's.
            textNode: format != null,
            editable: true,
            minHeight: h,
            padding: EdgeInsetsDirectional.only(
              start: phone
                  ? m.combined
                  : (small ? t.spacing.s : t.spacing.mNudge) - strokes.left,
            ),
            child: SizedBox(
              height: line,
              child: Row(
                spacing: t.spacing.xs,
                children: [
                  Expanded(child: field),
                  if (_clears(t, states, words))
                    // As in Windows it is for the pointer alone: a keyboard and
                    // a screen reader delete the text.
                    ExcludeFocus(
                      child: ExcludeSemantics(
                        child: fluent2InField(
                          context,
                          fluent2FieldButton(
                            t,
                            const Fluent2Icon(Fluent2Icons.dismiss),
                            semanticLabel: RawWidgetsLocalizations.of(context)
                                .clearButtonTooltip,
                            size: widget.size,
                            onPressed: () => clear!(),
                          ),
                          h,
                        ),
                      ),
                    ),
                  if (touch) ...[
                    SizedBox(width: target, child: down),
                    SizedBox(width: target, child: up),
                  ] else
                    SizedBox(
                      width: 24,
                      child: Column(
                        children: [
                          Expanded(child: up),
                          Expanded(child: down),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
        if (format == null) return frame;
        return Semantics(
          value:
              value == null ||
                  words.isEmpty ||
                  states.contains(WidgetState.focused)
              ? words
              : format(value),
          child: frame,
        );
      },
    );
  }
}

/// A button that raises or lowers the number.
class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.up,
    required this.touch,
    required this.appearance,
    required this.states,
    required this.glyph,
  });

  final bool up;
  final bool touch;
  final Fluent2InputAppearance appearance;
  final Set<WidgetState> states;

  /// The icon's size.
  final double glyph;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final r = Radius.circular(
      appearance == Fluent2InputAppearance.underline ? 0 : t.radiusMedium - 1,
    );
    final (hover, pressed) = switch (appearance) {
      Fluent2InputAppearance.filledDarker => (
        c.neutralBackground3Hover,
        c.neutralBackground3Pressed,
      ),
      Fluent2InputAppearance.filledLighter => (
        c.neutralBackground1Hover,
        c.neutralBackground1Pressed,
      ),
      _ => (
        c.subtleBackgroundHover,
        fluent2SubtleStep(t, c.subtleBackgroundPressed),
      ),
    };
    return MouseRegion(
      cursor: states.enabled
          ? SystemMouseCursors.click
          : SystemMouseCursors.forbidden,
      child: Container(
        decoration: BoxDecoration(
          color: states.press.pick(
            c.transparentBackground,
            hover,
            pressed,
            c.transparentBackground,
          ),
          borderRadius: touch
              ? BorderRadiusDirectional.horizontal(end: up ? r : Radius.zero)
              : BorderRadiusDirectional.only(
                  topEnd: up ? r : Radius.zero,
                  bottomEnd: up ? Radius.zero : r,
                ),
        ),
        alignment: touch
            ? Alignment.center
            : up
            ? const Alignment(0, 0.25)
            : const Alignment(0, -0.25),
        child: OverflowBox(
          maxHeight: glyph,
          child: Icon(
            up ? Fluent2Icons.chevronUp16 : Fluent2Icons.chevronDown16,
            size: glyph,
            color: states.press.pick(
              c.neutralForeground3,
              c.neutralForeground3Hover,
              c.neutralForeground3Pressed,
              c.neutralForegroundDisabled,
            ),
          ),
        ),
      ),
    );
  }
}
