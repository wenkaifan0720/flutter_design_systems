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
import '../../parts/windows.dart';
import '../../styled.dart';
import '../../theme.dart';
import '../pressable/pressable.dart';
import '../../parts/words.dart';

/// Where a control's label stands, Fluent's `labelPosition`: a checkbox
/// takes [before] or [after], a switch [before], [after] or [above], a
/// radio [after] or [below].
enum Fluent2LabelPosition {
  /// The label before the control.
  before,

  /// The label after the control.
  after,

  /// The label above the control.
  above,

  /// The label below the control.
  below,
}

/// A checkbox's indicator, Fluent's `shape`: [square] at 2, [circular] a
/// disc.
enum Fluent2CheckboxShape {
  /// A square box.
  square,

  /// A circular box.
  circular,
}

/// A checkbox's size, Fluent's `size`: [medium] a 16 box with its 12
/// check, [large] a 20 box with its 16 check.
enum Fluent2CheckboxSize {
  /// The medium size.
  medium,

  /// The large size.
  large,
}

/// Fluent's checkbox indicator in [press]: the box (16 or 20, 1 stroke,
/// corner 2 or a disc) with its check or mixed mark. Plumbing.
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

class _Indicator extends StatelessWidget {
  const _Indicator({
    required this.value,
    this.invalid = false,
    required this.press,
    required this.shape,
    required this.size,
    this.look,
  });

  final bool? value;

  /// Whether the box's stroke takes the invalid red.
  final bool invalid;
  final Fluent2Press press;
  final Fluent2CheckboxShape shape;
  final Fluent2CheckboxSize size;

  /// The style and checkbox theme in the box's states.
  final Fluent2StyleOf? look;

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
    final large = size == Fluent2CheckboxSize.large;
    final box = _boxOf(look, large ? 20.0 : 16.0);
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
        circular ? RawCorner.full : RawCorner.extraSmall,
      );
      final boxFill = look?.backgroundColor ?? fill;
      final mine = look?.foregroundColor ?? ink;
      final rim = switch (look) {
        final look? => fluent2StateBorder(look, stroke, t.strokes.thin),
        null => BorderSide(color: stroke, width: t.strokes.thin),
      };
      // Fluent's small corner, at most half the box (a disc).
      final corner = t.radiusSmall.clamp(0, side / 2).toDouble();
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

  /// WinUI's CheckBox (`CheckBox_themeresources.xaml`): a 20 box
  /// (`CheckBoxSize`, at either size) at `ControlCornerRadius`, its 12 check
  /// (`CheckBoxGlyphSize`). Unchecked, `ControlAltFillColor*` inside the
  /// strong stroke (`CheckBoxCheckBackground*Unchecked*`); checked or mixed,
  /// the accent fill and stroke, the mark (the check, or mixed the dash) in
  /// `TextOnAccentFillColor*`.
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

/// Fluent 2's Checkbox: the box (16, its corner 2;
/// [Fluent2CheckboxShape.circular] a disc; [Fluent2CheckboxSize.large] 20) 8 in
/// from its edges, its [label] 4 beside it in body1, the whole row one
/// checkbox. Unchecked it is the accessible stroke with the label in the third
/// text colour; checked the brand fill (`compoundBrandBackground`) with the white check
/// and the label in the first text colour; a null [value] is mixed, the brand stroke
/// round the brand square. A press, or Space, asks [onChanged] for the other
/// state (mixed goes to checked); null [onChanged] draws it disabled.
///
/// [style] restyles the box over `Fluent2ThemeData.checkboxTheme`, in its
/// states (selected while checked, hovered, pressed, disabled): `fill`,
/// `foreground` (the mark), `edge`, `side`, `shape`, `minimumSize` (the
/// box's side), `iconSize` (the mark's) and `textStyle` (the label's). The
/// box takes Fluent's small corner, at most a quarter of its side.
///
/// ```dart
/// Fluent2Checkbox(value: notify, label: Text('Email me when files change'), onChanged: (v) => setState(() => notify = v))
/// ```
class Fluent2Checkbox extends StatelessWidget {
  /// A check box holding [value].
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

  /// Checked, unchecked, or null for mixed.
  final bool? value;

  /// Called with the new state when the user changes it; null puts it out of
  /// use.
  final ValueChanged<bool>? onChanged;

  /// The text beside the box.
  final Widget? label;

  /// What a screen reader says; null says [label].
  final String? semanticLabel;

  /// Fluent's `shape`: square or circular.
  final Fluent2CheckboxShape shape;

  /// Fluent's `size`: medium or large.
  final Fluent2CheckboxSize size;

  /// [Fluent2LabelPosition.before] or [Fluent2LabelPosition.after]
  /// (Fluent's checkbox has no other; above and below are refused).
  final Fluent2LabelPosition labelPosition;

  /// Whether its value is wrong: the box's stroke turns red (`paletteRedBorder2`), as an
  /// invalid input's does, and it says it is
  /// invalid. A `Fluent2FormField` whose validation is an error does the same.
  final bool invalid;

  /// This box's own look, slot by slot, over the checkbox theme.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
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
                child: _Indicator(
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
              final lift = (large || win != null ? 20 : 16) - 20;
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

/// A task's done mark drawn as Fluent's circular checkbox at its large
/// size: a 20 ring in the accessible stroke while open, the brand disc
/// with the white check once [value]. A press or Space asks [onChanged] for
/// the other state; with no [onChanged] it is disabled, inert in the
/// disabled text colours; [readOnly] makes it a mark that only reports (drawn at
/// full strength, not a control).
/// [semanticLabel] names the task to a screen reader. Its target is the minimum tap target
/// (Fluent's 24 under a finger and a pointer, unless an app raises it).
///
/// ```dart
/// Fluent2CompletionCheck(value: task.done, semanticLabel: 'Review the launch deck', onChanged: (v) => setState(() => task.done = v))
/// ```
class Fluent2CompletionCheck extends StatelessWidget {
  /// A task's done mark holding [value].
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

  /// The task it marks, as a screen reader names it.
  final String semanticLabel;

  /// Asked for the other state; null disables it.
  final ValueChanged<bool>? onChanged;

  /// A mark that only reports: drawn at full strength, no press, as
  /// [EditableText.readOnly] shows its text.
  final bool readOnly;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  /// How it looks, round the whole part: a plate, border, outline, padding and
  /// least size, and the text colour of the text and icons it leaves unstyled
  /// ([Fluent2Styled]). The parts inside read
  /// [Fluent2ComponentThemes.checkbox].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) =>
      Fluent2Styled(layers: [style], child: _buildPart(context));

  Widget _buildPart(BuildContext context) {
    final change = readOnly ? null : onChanged;
    final tap = change == null ? null : () => change(!value);
    Widget face(Fluent2Press press) => Padding(
      padding: const EdgeInsets.all(Fluent2Spacing.xxs),
      child: _Indicator(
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
