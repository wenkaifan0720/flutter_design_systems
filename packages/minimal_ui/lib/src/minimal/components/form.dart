/// Grouped form rows — a section, a label-and-control row, an inline input
/// row.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../helpers/cap_label.dart';
import '../helpers/field.dart';
import '../helpers/styled.dart';
import '../helpers/tap_band.dart';
import '../helpers/trailing_glyph.dart';
import '../helpers/slots.dart';
import '../theme.dart';
import 'date_picker.dart';
import 'input.dart';
import 'picker.dart';
import 'pressable.dart';

/// Grouped form rows the Minimal way: no card — an uppercase group label
/// over a hairline, the rows (each drawing its own rule under it), and a
/// quiet footer line. It takes no inset of its own; the page's gutter is
/// the measure. Compose [MinimalInputRow], [MinimalFormRow], picker and date
/// rows inside it. Every row spans the column, so the group's rows end on one
/// edge with the text fields beside them.
///
/// ```dart
/// MinimalFormSection(title: 'Schedule', footer: Text('Reminders follow your device time zone.'), children: rows)
/// ```
class MinimalFormSection extends StatelessWidget {
  /// A band of form rows.
  const MinimalFormSection({
    super.key,
    this.title,
    this.footer,
    required this.children,
    this.style,
  });

  /// The group label, printed upper-cased in [MinimalThemeData.label].
  final String? title;

  /// An explanatory line under the rows.
  final Widget? footer;

  /// Its rows.
  final List<Widget> children;

  /// The section's style, over `components.formSection`: `foreground` and
  /// `textStyle` the title's colour and text style, `side` (or `edge`) the rule over
  /// the rows, and `padding` the space round the rows (none unless given).
  /// `fill`, `shape`, `borderRadius` or `corners` frame the rows as one
  /// group instead (none unless given): a surface clipped to the outline, so
  /// the rows' overlays keep inside its corners, with `side` (or `edge`) its
  /// border and `shadows` and `depth` its lift.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final title = this.title;
    final footer = this.footer;
    final so = RawStyleOf([style, t.components.formSection], const {});
    return _section(context, t, title, footer, so);
  }

  Widget _section(
    BuildContext context,
    MinimalThemeData t,
    String? title,
    Widget? footer,
    RawStyleOf so,
  ) {
    final rows = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.only(
              bottom: MinimalChromeMetrics.iconGap,
            ),
            child: Semantics(
              header: true,
              child: Text(
                upperCaseFor(title, Localizations.maybeLocaleOf(context)),
                semanticsLabel: title,
                style: so.textStyle == null && so.foregroundColor == null
                    ? t.label
                    : so.text(t.label, so.foregroundColor ?? t.label.color!),
              ),
            ),
          ),
        so.group(context, t, rows, own: t.rule, ruleTakesRoom: true),
        if (footer != null)
          Padding(
            padding: const EdgeInsets.only(top: MinimalSpacing.s8),
            child: minimalText(footer, style: t.caption),
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('title', title, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('footer', footer, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// A 44 px hairline form row for a control or an action: an optional
/// glyph, the label in the text colour, and the [trailing] control (a toggle, a
/// stepper, a button) at the end. With [onPressed] the whole row is the
/// control; with no [trailing] it then carries a forward chevron.
///
/// It names an act or a switch, so its label is the text colour. A label that
/// names a VALUE (`Repeats · Every evening`, `Reminder · 21:30`) is a
/// property: print it as a [MinimalSelect] or a [MinimalDatePicker] row,
/// whose key is the quiet text colour and whose value is the text colour.
///
/// It draws its own bottom rule, so it stands in a [MinimalFormSection],
/// never in a `MinimalListSection` (which would rule it twice).
///
/// ```dart
/// MinimalFormRow(label: Text('Remind me'), icon: Icon(LucideIcons.bell), trailing: MinimalSwitch(value: on, onChanged: setOn))
/// ```
class MinimalFormRow extends StatelessWidget {
  /// A form row saying [label].
  const MinimalFormRow({
    super.key,
    required this.label,
    this.trailing,
    this.onPressed,
    this.icon,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// What the row sets.
  final Widget label;

  /// What it shows at its end: a value, a switch, a chevron.
  final Widget? trailing;

  /// Opens the row; null leaves it still.
  final VoidCallback? onPressed;

  /// A glyph before the label, in the quiet text colour.
  final Widget? icon;

  /// {@macro minimal.focusNode}
  final FocusNode? focusNode;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  /// The row's style, over `components.formRow` (`disabled` without an
  /// action and a control): `fill` its surface (none unless given), `side` (or
  /// `edge`) the rule under it, `shape`, `borderRadius` and `corners` the
  /// surface's and the pressed overlay's outline, `shadows` and `depth` a lift,
  /// `padding` its space (unless given, 4 above and below its words, which a
  /// control's target at its end may reach into), `minimumSize`,
  /// `maximumSize` and `fixedSize` its height (the row height at least
  /// unless given), `foreground` and `textStyle` the label's colour and text style,
  /// `iconColor` and `iconSize` the glyph, and `tapTargetSize` the press
  /// target.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf(
      [style, t.components.formRow],
      {if (onPressed == null && this.trailing == null) WidgetState.disabled},
    );
    final OutlinedBorder? face = so.shaped
        ? so.outline(t, RawCorner.none)
        : null;
    final lift = so.lift(t, null);
    final icon = this.icon;
    final trailing =
        this.trailing ??
        (onPressed == null
            ? null
            : MinimalTrailingChevron(color: t.textTertiary));
    final head = Row(
      children: [
        if (icon != null) ...[
          minimalGlyph(
            icon,
            size: so.iconSize ?? MinimalIconSize.i18,
            color: so.iconColor,
          ),
          const SizedBox.square(dimension: MinimalFieldMetrics.rowIconGap),
        ],
        Expanded(
          child: minimalCapLabel(
            minimalText(
              label,
              style: so.textStyle == null && so.foregroundColor == null
                  ? t.body
                  : so.text(t.body, so.foregroundColor ?? t.body.color!),
            ),
          ),
        ),
      ],
    );
    // From 160% text a control of the caller's stands under the label, at
    // its start, as a list row's trailing part does, rather than squeeze
    // the label or its own words; the chevron of a row that opens stays.
    final stacked =
        this.trailing != null &&
        MediaQuery.textScalerOf(context).scale(10) / 10 >=
            MinimalChromeMetrics.rowStackScale;
    // The room above and below keeps the words off the rule; a control's
    // target at the end may reach into it, so a row holding a switch or a
    // checkbox stands at the row height as a row of words and a value does.
    final own = so.paddingIn(context);
    const air = EdgeInsets.symmetric(vertical: MinimalSpacing.s4);
    final row = Container(
      constraints: so.boxConstraints(BoxConstraints(minHeight: t.rowHeight)),
      padding: own ?? (stacked && trailing != null ? air : EdgeInsets.zero),
      decoration: so.backgroundColor == null && lift == null && face == null
          ? null
          : minimalFrame(
              face ?? const RoundedRectangleBorder(),
              fill: so.backgroundColor,
              shadows: lift,
            ),
      // Painted over the row's foot: what the row holds is centred on the
      // whole row, the rule's pixel with it.
      foregroundDecoration: BoxDecoration(
        border: Border(bottom: so.rule(t.rule)),
      ),
      child: stacked && trailing != null
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                head,
                const SizedBox.square(dimension: MinimalSpacing.s4),
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: icon == null
                        ? 0
                        : MinimalIconSize.i18 + MinimalFieldMetrics.rowIconGap,
                  ),
                  // Its face on the label's keyline, its target reaching
                  // past it.
                  child: MinimalTapAlignment(
                    alignment: AlignmentDirectional.centerStart,
                    child: trailing,
                  ),
                ),
              ],
            )
          : Row(
              children: [
                Expanded(
                  child: own == null
                      ? Padding(padding: air, child: head)
                      : head,
                ),
                if (trailing != null) ...[
                  const SizedBox.square(dimension: MinimalSpacing.s12),
                  // Its face on the end keyline, its target reaching in.
                  MinimalTapAlignment(
                    alignment: AlignmentDirectional.centerEnd,
                    child: trailing,
                  ),
                ],
              ],
            ),
    );
    return MinimalPressable(
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: onPressed,
      radius: face == null ? 0 : null,
      shape: face,
      style: so.press,
      outset: MinimalFieldMetrics.rowReach,
      child: row,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// A labeled text field inline in a form: the label in the quiet text colour in a
/// column at the start, the boxless field in the text colour beside it, and the
/// row's own hairline under both — the accent while the field has focus,
/// the danger with an [errorText], whose message prints under the row. Narrow
/// rows (under 280 px) stack the label over the field. `mono: true` sets the value in
/// Geist Mono, for a number, an id or a time.
///
/// The whole row is the field's tap target: a tap on the label or in the
/// row's padding focuses the field. It draws its own rule, so it stands in
/// a [MinimalFormSection], never in a `MinimalListSection`.
///
/// ```dart
/// MinimalInputRow(labelText: 'Name', controller: name, hintText: 'Stretch before bed')
/// ```
class MinimalInputRow extends StatefulWidget {
  /// A form row that edits text.
  const MinimalInputRow({
    super.key,
    required this.labelText,
    this.controller,
    this.hintText,
    this.errorText,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.enabled = true,
    this.readOnly = false,
    this.obscureText = false,
    this.maxLines = 1,
    this.mono = false,
    this.icon,
    this.autofocus = false,
    this.style,
  });

  /// What it edits.
  final String labelText;

  /// The row's style, over `components.inputRow`, for its state
  /// (`focused`, `error`, `disabled`): `side` (or `edge`) the rule under it
  /// (the accent's ring while focused, the danger with an error, the
  /// hairline otherwise, unless given), `fill` its surface (none unless given),
  /// `shape`, `borderRadius` and `corners` the surface's outline, `shadows`
  /// and `depth` a lift, `padding` its space (12 above and below unless
  /// given), `minimumSize`, `maximumSize` and `fixedSize` its height (the
  /// row height at least unless given), `foreground` and `textStyle` the
  /// value's colour and text style, and `iconColor` and `iconSize` the glyph.
  final MinimalStyle? style;

  /// The text; null keeps its own.
  final TextEditingController? controller;

  /// What an empty field says.
  final String? hintText;

  /// What is wrong with it; null when nothing is.
  final String? errorText;

  /// Its focus; null keeps its own.
  final FocusNode? focusNode;

  /// Reports each edit.
  final ValueChanged<String>? onChanged;

  /// Reports the text when the keyboard's action is pressed.
  final ValueChanged<String>? onSubmitted;

  /// The keyboard it asks for.
  final TextInputType? keyboardType;

  /// {@template minimal.textInputAction}
  /// The keyboard's action key.
  /// {@endtemplate}
  final TextInputAction? textInputAction;

  /// Whether it takes input.
  final bool enabled;

  /// {@template minimal.readOnly}
  /// Whether its text is shown but not edited.
  /// {@endtemplate}
  final bool readOnly;

  /// Whether it hides what is typed.
  final bool obscureText;

  /// The most lines it grows to.
  final int maxLines;

  /// Set the value in Geist Mono with tabular figures.
  final bool mono;

  /// A glyph before the label, the property-row register.
  final Widget? icon;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  @override
  State<MinimalInputRow> createState() => _MinimalInputRowState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText))
      ..add(
        DiagnosticsProperty<TextEditingController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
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
      ..add(
        DiagnosticsProperty<TextInputType>(
          'keyboardType',
          keyboardType,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<TextInputAction>(
          'textInputAction',
          textInputAction,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'enabled: false'))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'readOnly'))
      ..add(
        FlagProperty('obscureText', value: obscureText, ifTrue: 'obscureText'),
      )
      ..add(IntProperty('maxLines', maxLines, defaultValue: 1))
      ..add(FlagProperty('mono', value: mono, ifTrue: 'mono'))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// The input row's measure: the label column's width bounds beside the
/// field (a share of the row between them), and the width under which the
/// label stacks over the field.
abstract final class _RowMetrics {
  static const double labelMin = 88;
  static const double labelMax = 120;
  static const double labelShare = 0.3;
  static const double stackBelow = 280;
}

class _MinimalInputRowState extends State<MinimalInputRow> {
  bool _focused = false;

  /// The field's focus node: the caller's, or one the row owns, so a tap
  /// anywhere on the row — its label, its padding — focuses the field.
  FocusNode? _ownedFocus;
  FocusNode get _focus =>
      widget.focusNode ??
      (_ownedFocus ??= FocusNode(debugLabel: 'MinimalInputRow'));

  @override
  void dispose() {
    _ownedFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final error = widget.errorText;
    final icon = widget.icon;
    final so = RawStyleOf(
      [widget.style, t.components.inputRow],
      {
        if (_focused) WidgetState.focused,
        if (error != null) WidgetState.error,
        if (!widget.enabled) WidgetState.disabled,
      },
    );
    final ruleColor =
        so.sideColor ??
        (error != null
            ? t.destructive
            : _focused
            ? t.ring
            : t.border);
    final own = widget.mono ? t.monoValue : t.body;
    final valueType = so.textStyle == null && so.foregroundColor == null
        ? own
        : so.text(own, so.foregroundColor ?? own.color ?? t.foreground);
    final fill = so.backgroundColor;
    final lift = so.lift(t, null);
    final field = Semantics(
      label: widget.labelText,
      child: MinimalTextField(
        bare: true,
        textStyle: valueType,
        controller: widget.controller,
        hintText: widget.hintText,
        focusNode: _focus,
        autofocus: widget.autofocus,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        enabled: widget.enabled,
        readOnly: widget.readOnly,
        obscureText: widget.obscureText,
        maxLines: widget.maxLines,
        onFocusChange: (focused) => setState(() => _focused = focused),
      ),
    );
    final label = ExcludeSemantics(
      child: Row(
        children: [
          if (icon != null) ...[
            minimalGlyph(
              icon,
              size: so.iconSize ?? MinimalIconSize.i18,
              color: so.iconColor,
            ),
            const SizedBox.square(dimension: MinimalFieldMetrics.rowIconGap),
          ],
          Flexible(
            child: Text(widget.labelText, style: t.body.c(t.mutedForeground)),
          ),
        ],
      ),
    );
    final message = error == null
        ? null
        : Semantics(
            liveRegion: true,
            child: Text(error, style: t.caption.c(t.destructiveText)),
          );
    // The whole row is the field's target, well past the tap floor: a tap
    // on the label or in the row's padding focuses the field. The field's
    // own tap (placing the caret) wins the arena where it lands. The pointer
    // shows the text cursor over all of it, as over the field.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.enabled ? _focus.requestFocus : null,
      child: MouseRegion(
        cursor: widget.enabled ? SystemMouseCursors.text : MouseCursor.defer,
        // Disabled, the words dim; the rule keeps its neighbours' strength.
        child: Container(
          constraints: so.boxConstraints(
            BoxConstraints(minHeight: t.rowHeight),
          ),
          padding:
              so.paddingIn(context) ??
              const EdgeInsets.symmetric(vertical: MinimalSpacing.s12),
          decoration: fill == null && lift == null && !so.shaped
              ? null
              : minimalFrame(
                  so.outline(t, RawCorner.none),
                  fill: fill,
                  shadows: lift,
                ),
          // Painted over the row's foot, as every ruled row's: the label
          // and the field are centred on the whole row.
          foregroundDecoration: BoxDecoration(
            border: Border(
              bottom: so.side ?? minimalLineSide(ruleColor, t.hairline),
            ),
          ),
          // Disabled, the row says so round its label and its field alike.
          child: Semantics(
            enabled: widget.enabled ? null : false,
            child: Opacity(
              opacity: widget.enabled ? 1 : t.disabledOpacity,
              child: LayoutBuilder(
                builder: (context, c) {
                  if (c.maxWidth < _RowMetrics.stackBelow) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        label,
                        const SizedBox.square(dimension: MinimalSpacing.s4),
                        field,
                        if (message != null) ...[
                          const SizedBox.square(dimension: MinimalSpacing.s4),
                          message,
                        ],
                      ],
                    );
                  }
                  final labelWidth = (c.maxWidth * _RowMetrics.labelShare)
                      .clamp(_RowMetrics.labelMin, _RowMetrics.labelMax);
                  // The message starts under the field it describes, not under
                  // the label.
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: widget.maxLines > 1
                            ? CrossAxisAlignment.start
                            : CrossAxisAlignment.center,
                        children: [
                          SizedBox(width: labelWidth, child: label),
                          const SizedBox.square(dimension: MinimalSpacing.s8),
                          Expanded(child: field),
                        ],
                      ),
                      if (message != null)
                        Padding(
                          padding: EdgeInsetsDirectional.only(
                            top: MinimalSpacing.s4,
                            start: labelWidth + MinimalSpacing.s8,
                          ),
                          child: message,
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
