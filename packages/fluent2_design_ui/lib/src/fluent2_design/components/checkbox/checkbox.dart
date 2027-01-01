import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/signal.dart';
import '../../icons.dart';
import '../../parts/cap_label.dart';
import '../../parts/choice_face.dart';
import '../../parts/corners.dart';
import '../../parts/sizes.dart';
import '../../parts/well.dart';
import '../../parts/mobile.dart';
import '../../parts/windows.dart';
import '../../styled.dart';
import '../../theme.dart';
import '../pressable/pressable.dart';
import '../../parts/words.dart';

/// Where the label of a check box or a switch is. A check box allows [before] and [after], a switch also [above].
enum Fluent2LabelPosition {
  /// Before the control.
  before,

  /// After the control.
  after,

  /// Above the control.
  above,

  /// Below the control.
  below,
}

/// The shape of a check box.
enum Fluent2CheckboxShape {
  /// A square.
  square,

  /// A circle.
  circular,
}

/// The size of a check box.
enum Fluent2CheckboxSize {
  /// A box of 16.
  medium,

  /// A box of 20.
  large,
}

/// The size of the box.
// The box a style gives a check box of [own] side: its least size's shorter
// side, drawn as given, else [own]; its fixed size where it gives one, at
// most its most size.
Size _boxOf(Fluent2StyleOf? look, double own) => look == null
    ? Size.square(own)
    : fluent2IndicatorSize(
        look,
        Size.square(look.minimumSize?.shortestSide ?? own),
        least: false,
      );

/// The box of a [Fluent2Checkbox] alone, for a row that is pressed as a whole.
class Fluent2CheckboxFace extends StatelessWidget {
  /// The box with [value] in the state [press].
  const Fluent2CheckboxFace({
    required this.value,
    this.invalid = false,
    required this.press,
    this.shape = Fluent2CheckboxShape.square,
    this.size = Fluent2CheckboxSize.medium,
    this.look,
    super.key,
  });

  /// Whether it is checked; null when only some are.
  final bool? value;

  /// Whether the border is red for an error.
  final bool invalid;

  /// The state it is drawn in.
  final Fluent2Press press;

  /// The shape.
  final Fluent2CheckboxShape shape;

  /// The size.
  final Fluent2CheckboxSize size;

  /// The style for the box in its state.
  final Fluent2StyleOf? look;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<bool>('value', value, ifNull: 'some are checked'),
      )
      ..add(FlagProperty('invalid', value: invalid, ifTrue: 'invalid'))
      ..add(EnumProperty<Fluent2Press>('press', press))
      ..add(
        EnumProperty<Fluent2CheckboxShape>(
          'shape',
          shape,
          defaultValue: Fluent2CheckboxShape.square,
        ),
      )
      ..add(
        EnumProperty<Fluent2CheckboxSize>(
          'size',
          size,
          defaultValue: Fluent2CheckboxSize.medium,
        ),
      )
      ..add(
        DiagnosticsProperty<Fluent2StyleOf>('look', look, defaultValue: null),
      );
  }

  // An invalid box's stroke is the invalid input's red while it can be used.
  Color _edge(Fluent2ThemeData t, Color stroke) =>
      invalid && press != Fluent2Press.disabled
      ? t.sharedColors.paletteRedBorder2
      : stroke;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    if (fluent2OnWindows(t)) return _windows(context, t);
    final c = t.colors;
    // On a phone the box is 20 and the large one 24 (CheckBoxTokens.kt and a
    // selected row of ListItemTokenSet.swift; iOS's kit has no box of its
    // own), with a line of 1.5.
    final mobile = fluent2OnMobile(t);
    final large = size == Fluent2CheckboxSize.large || mobile;
    final box = _boxOf(
      look,
      (large ? 20.0 : 16.0) +
          (mobile && size == Fluent2CheckboxSize.large ? 4 : 0),
    );
    final line = mobile ? 1.5 * t.strokes.thin : t.strokes.thin;
    final side = box.shortestSide;
    final glyph = look?.iconSize ?? (large ? 16.0 : 12.0);
    final off = press == Fluent2Press.disabled;
    final Color fill;
    final Color stroke;
    final Color ink;
    if (value == true) {
      fill = press.pick(
        c.compoundBrandBackground,
        c.compoundBrandBackgroundHover,
        c.compoundBrandBackgroundPressed,
        c.transparentBackground,
      );
      stroke = off ? fluent2Step(t, c.neutralStrokeDisabled) : fill;
      ink = off ? c.neutralForegroundDisabled : c.neutralForegroundInverted;
    } else if (value == null) {
      fill = c.transparentBackground;
      stroke = press.pick(
        c.compoundBrandStroke,
        c.compoundBrandStrokeHover,
        c.compoundBrandStrokePressed,
        fluent2Step(t, c.neutralStrokeDisabled),
      );
      ink = press.pick(
        c.compoundBrandForeground1,
        c.compoundBrandForeground1Hover,
        c.compoundBrandForeground1Pressed,
        c.neutralForegroundDisabled,
      );
    } else {
      fill = c.transparentBackground;
      stroke = press.pick(
        c.neutralStrokeAccessible,
        c.neutralStrokeAccessibleHover,
        c.neutralStrokeAccessiblePressed,
        fluent2Step(t, c.neutralStrokeDisabled),
      );
      ink = c.transparentBackground;
    }
    return fluent2EasedColors([fill, _edge(t, stroke), ink], (context, inks) {
      final [fill, stroke, ink] = inks;
      final circular = shape == Fluent2CheckboxShape.circular;
      final styled = look?.outline(
        t,
        circular
            ? RawCorner.full
            : mobile
            ? RawCorner.small
            : RawCorner.extraSmall,
      );
      final boxFill = look?.backgroundColor ?? fill;
      final mine = look?.foregroundColor ?? ink;
      final rim = switch (look) {
        final look? => fluent2StateBorder(look, stroke, line),
        null => BorderSide(color: stroke, width: line),
      };
      // Fluent's small corner, at most half the box (a disc).
      final corner = (mobile ? t.radiusMedium : t.radiusSmall)
          .clamp(0, side / 2)
          .toDouble();
      final Widget? mark = switch (value) {
        true => Icon(
          large
              ? Fluent2Icons.checkmark16Filled
              : Fluent2Icons.checkmark12Filled,
          size: glyph,
          color: mine,
        ),
        // Fluent's Square12Filled (8 square, corner 1.5) or Square16Filled
        // (12, corner 2.5); a circular box takes CircleFilled at the glyph
        // size (a disc 0.8 of it).
        null => Container(
          width: circular ? glyph * 0.8 : (large ? 12 : 8),
          height: circular ? glyph * 0.8 : (large ? 12 : 8),
          decoration: BoxDecoration(
            color: mine,
            borderRadius: circular
                ? null
                : BorderRadius.circular(large ? 2.5 : 1.5),
            shape: circular ? BoxShape.circle : BoxShape.rectangle,
          ),
        ),
        false => null,
      };
      return Container(
        width: box.width,
        height: box.height,
        alignment: Alignment.center,
        decoration: styled != null
            ? ShapeDecoration(
                color: boxFill,
                shape: styled.copyWith(side: rim),
              )
            : BoxDecoration(
                color: boxFill,
                border: Border.all(color: rim.color, width: rim.width),
                borderRadius: circular ? null : BorderRadius.circular(corner),
                shape: circular ? BoxShape.circle : BoxShape.rectangle,
              ),
        child: mark,
      );
    });
  }

  /// The box on Windows.
  Widget _windows(BuildContext context, Fluent2ThemeData t) {
    final w = Fluent2WinColors.of(t);
    final a = Fluent2WinAccent.of(t);
    final box = _boxOf(look, Fluent2WinMetrics.checkBox);
    final side = box.shortestSide;
    final glyph = look?.iconSize ?? Fluent2WinMetrics.checkGlyph;
    final off = press == Fluent2Press.disabled;
    final Color fill;
    final Color stroke;
    final Color ink;
    if (value != false) {
      fill = press.pick(
        a.fill,
        a.fillSecondary,
        a.fillTertiary,
        w.accentFillColorDisabled,
      );
      stroke = off ? w.controlStrongStrokeColorDisabled : fill;
      ink = press.pick(
        w.textOnAccentFillColorPrimary,
        w.textOnAccentFillColorPrimary,
        w.textOnAccentFillColorSecondary,
        w.textOnAccentFillColorDisabled,
      );
    } else {
      fill = press.pick(
        w.controlAltFillColorSecondary,
        w.controlAltFillColorTertiary,
        w.controlAltFillColorQuarternary,
        w.controlAltFillColorDisabled,
      );
      stroke = press == Fluent2Press.rest || press == Fluent2Press.hover
          ? w.controlStrongStrokeColorDefault
          : w.controlStrongStrokeColorDisabled;
      ink = w.subtleFillColorTransparent;
    }
    return fluent2EasedColors([fill, _edge(t, stroke), ink], (context, inks) {
      final [fill, stroke, ink] = inks;
      final circular = shape == Fluent2CheckboxShape.circular;
      final styled = look?.outline(
        t,
        circular ? RawCorner.full : RawCorner.small,
      );
      final mine = look?.foregroundColor ?? ink;
      final rim = switch (look) {
        final look? => fluent2StateBorder(look, stroke, t.strokes.thin),
        null => BorderSide(color: stroke, width: t.strokes.thin),
      };
      final Widget? mark = switch (value) {
        true => Icon(Fluent2Icons.checkmark12Filled, size: glyph, color: mine),
        null when circular => Container(
          width: glyph * 0.8,
          height: glyph * 0.8,
          decoration: BoxDecoration(color: mine, shape: BoxShape.circle),
        ),
        null => SizedBox.fromSize(
          size:
              Fluent2WinMetrics.checkDash *
              (glyph / Fluent2WinMetrics.checkGlyph),
          child: ColoredBox(color: mine),
        ),
        false => null,
      };
      return Container(
        width: box.width,
        height: box.height,
        alignment: Alignment.center,
        decoration: styled != null
            ? ShapeDecoration(
                color: look?.backgroundColor ?? fill,
                shape: styled.copyWith(side: rim),
              )
            : BoxDecoration(
                color: look?.backgroundColor ?? fill,
                border: Border.all(color: rim.color, width: rim.width),
                borderRadius: circular
                    ? null
                    : BorderRadius.circular(
                        t.radiusMedium.clamp(0, side / 2).toDouble(),
                      ),
                shape: circular ? BoxShape.circle : BoxShape.rectangle,
              ),
        child: mark,
      );
    });
  }
}

/// A box that the user checks and unchecks, with a [label] beside it. For something that takes effect at once, use
/// [Fluent2Switch]. For several boxes under one question, use [Fluent2CheckboxGroup].
///
/// In its [style], `foregroundColor` is the check mark, `iconSize` its size, `minimumSize` the size of the box and
/// `textStyle` the label.
///
/// ```dart
/// Fluent2Checkbox(value: notify, label: Text('Email me when files change'), onChanged: (v) => setState(() => notify = v))
/// ```
class Fluent2Checkbox extends StatelessWidget {
  /// A check box with [value]. It needs a [label] or a [semanticLabel].
  const Fluent2Checkbox({
    required this.value,
    required this.onChanged,
    this.label,
    this.semanticLabel,
    this.shape = Fluent2CheckboxShape.square,
    this.size = Fluent2CheckboxSize.medium,
    this.labelPosition = Fluent2LabelPosition.after,
    this.invalid = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : assert(
         label != null || semanticLabel != null,
         'a checkbox is named: give it a label or a semanticLabel',
       ),
       assert(
         labelPosition == Fluent2LabelPosition.before ||
             labelPosition == Fluent2LabelPosition.after,
         "a checkbox's label stands before or after its box, as Fluent's "
         'does; a switch takes above',
       );

  /// Whether it is checked; null when only some of what it stands for is.
  final bool? value;

  /// Called with the new value; null disables it. From null the next value is true.
  final ValueChanged<bool>? onChanged;

  /// The label beside the box.
  final Widget? label;

  /// The name for a screen reader; [label] when null.
  final String? semanticLabel;

  /// The shape.
  final Fluent2CheckboxShape shape;

  /// The size of the box.
  final Fluent2CheckboxSize size;

  /// Whether the label is [Fluent2LabelPosition.before] or [Fluent2LabelPosition.after] the box; the others aren't
  /// allowed.
  final Fluent2LabelPosition labelPosition;

  /// Whether it has a red border for an error. A form field with an error sets it too.
  final bool invalid;

  /// Its style, over [Fluent2ThemeData.checkboxTheme].
  final Fluent2Style? style;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final layers = [style, t.checkboxTheme];
    final change = onChanged;
    final tap = change == null ? null : () => change(value != true);
    final large = size == Fluent2CheckboxSize.large;
    final words = label;
    final before = labelPosition == Fluent2LabelPosition.before;
    final wrong = invalid || RawInputDecorator.isErrorOf(context);
    // The press's node stands at the control's root, its one node.
    return MergeSemantics(
      child: RawTapTargetPadding(
        minSize: fluent2TapArea(
          Fluent2Layout.minTapTargetOf(context),
          Fluent2StyleOf(layers, const {}),
        ),
        // On the start keyline by its drawn face, the target growing
        // toward the end.
        alignment: AlignmentDirectional.centerStart,
        child: Fluent2Pressable(
          focusNode: focusNode,
          autofocus: autofocus,
          onPressed: tap,
          ring: words == null,
          semanticLabel: semanticLabel ?? fluent2PlainText(words),
          checked: value ?? false,
          mixed: value == null,
          isError: wrong,
          builder: (context, states) {
            final press = states.press;
            // On Windows the words are the first ink in every state
            // (`CheckBoxForeground*`), the disabled ink out of use.
            final win = fluent2OnWindows(t) ? Fluent2WinColors.of(t) : null;
            final ink = win != null
                ? (press == Fluent2Press.disabled
                      ? win.textFillColorDisabled
                      : win.textFillColorPrimary)
                : value != false
                ? (press == Fluent2Press.disabled
                      ? c.neutralForegroundDisabled
                      : c.neutralForeground1)
                : press.pick(
                    c.neutralForeground3,
                    c.neutralForeground2,
                    c.neutralForeground1,
                    c.neutralForegroundDisabled,
                  );
            return fluent2EasedColors([ink], (context, inks) {
              final [ink] = inks;
              final look = Fluent2StyleOf(layers, states);
              final box = Padding(
                padding:
                    look.padding(Directionality.of(context)) ??
                    EdgeInsets.all(t.spacing.s),
                child: Fluent2CheckboxFace(
                  value: value,
                  invalid: wrong,
                  press: press,
                  shape: shape,
                  size: size,
                  look: look,
                ),
              );
              if (words == null) return box;
              // The label: 8 round, 4 on the box's side, its 20 line drawn
              // into the box's 8 above and under (Fluent's negative margin).
              // The box's side less the label's 20 line (a Windows box is
              // 20 at either size).
              final lift =
                  (fluent2OnMobile(t)
                      ? (large ? 24 : 20)
                      : large || win != null
                      ? 20
                      : 16) -
                  20;
              // Fluent React's label: 8 round, 4 on the box's side; the box
              // 8 in from the start when it comes first.
              final type = t.body1.merge(look.textStyle);
              final text = Flexible(
                child: Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    before ? t.spacing.s : t.spacing.xs,
                    t.spacing.s + lift / 2,
                    before ? t.spacing.xs : t.spacing.s,
                    t.spacing.s + lift / 2,
                  ),
                  child: fluent2Text(words, style: type.c(ink)),
                ),
              );
              final mark = fluent2OnFirstLine(context, type, box);
              // The focus ring round the whole control, as Fluent React's
              // outline wraps its root.
              return Fluent2ChoiceFocusRing(
                focused: states.focused,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: before ? [text, mark] : [mark, text],
                ),
              );
            });
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool>('value', value, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<bool>?>.has('onChanged', onChanged))
      ..add(fluent2WidgetProperty('label', label, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        EnumProperty<Fluent2CheckboxShape>(
          'shape',
          shape,
          defaultValue: Fluent2CheckboxShape.square,
        ),
      )
      ..add(
        EnumProperty<Fluent2CheckboxSize>(
          'size',
          size,
          defaultValue: Fluent2CheckboxSize.medium,
        ),
      )
      ..add(
        EnumProperty<Fluent2LabelPosition>(
          'labelPosition',
          labelPosition,
          defaultValue: Fluent2LabelPosition.after,
        ),
      )
      ..add(
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('invalid', value: invalid, ifTrue: 'invalid'))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

/// A round check mark for a finished task.
///
/// ```dart
/// Fluent2CompletionCheck(value: task.done, semanticLabel: 'Review the launch deck', onChanged: (v) => setState(() => task.done = v))
/// ```
class Fluent2CompletionCheck extends StatelessWidget {
  /// A check mark for [value].
  const Fluent2CompletionCheck({
    required this.value,
    required this.semanticLabel,
    this.onChanged,
    this.readOnly = false,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// Whether the task is done.
  final bool value;

  /// The name of the task for a screen reader.
  final String semanticLabel;

  /// Called with the new value; null disables it.
  final ValueChanged<bool>? onChanged;

  /// Whether it only shows [value] and can't be pressed.
  final bool readOnly;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  /// Its style, around the whole component; see [Fluent2Styled]. The components inside use
  /// [Fluent2ComponentThemes.checkbox].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) =>
      Fluent2Styled(layers: [style], child: _buildPart(context));

  Widget _buildPart(BuildContext context) {
    final change = readOnly ? null : onChanged;
    final tap = change == null ? null : () => change(!value);
    Widget face(Fluent2Press press) => Padding(
      padding: const EdgeInsets.all(Fluent2Spacing.xxs),
      child: Fluent2CheckboxFace(
        value: value,
        press: press,
        shape: Fluent2CheckboxShape.circular,
        size: Fluent2CheckboxSize.large,
      ),
    );
    // A mark that only reports is no control: one node that says it, no press.
    // It stands the room a live one's target takes under a finger, so a list
    // of tasks keeps one column of marks.
    if (readOnly) {
      final room = Fluent2Layout.padded(context)
          ? Fluent2Layout.hitTargetOf(context)
          : 0.0;
      return Semantics(
        container: true,
        excludeSemantics: true,
        checked: value,
        label: semanticLabel,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: room, minHeight: room),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: face(Fluent2Press.rest),
          ),
        ),
      );
    }
    return MergeSemantics(
      child: RawTapTargetPadding(
        minSize: fluent2TapArea(
          Fluent2Layout.minTapTargetOf(context),
          Fluent2StyleOf([style], const {}),
        ),
        // On the start keyline by its drawn face, the target growing
        // toward the end.
        alignment: AlignmentDirectional.centerStart,
        child: Fluent2Pressable(
          focusNode: focusNode,
          autofocus: autofocus,
          onPressed: tap,
          radius: Fluent2Radius.circular,
          semanticLabel: semanticLabel,
          checked: value,
          builder: (context, states) => face(states.press),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<bool>('value', value))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(ObjectFlagProperty<ValueChanged<bool>?>.has('onChanged', onChanged))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'readOnly'))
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
