/// Rows for a form or settings: a section, a row with a control and a row with
/// a text field.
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

/// A group of form rows with a [title] above and a [footer] below, for
/// [MinimalFormRow], [MinimalInputRow] and the picker rows.
///
/// ```dart
/// MinimalFormSection(title: 'Schedule', footer: Text('Reminders follow your device time zone.'), children: rows)
/// ```
class MinimalFormSection extends StatelessWidget {
  /// A section with the rows [children].
  const MinimalFormSection({
    super.key,
    this.title,
    this.footer,
    required this.children,
    this.style,
  });

  /// The heading, shown in capitals.
  final String? title;

  /// A note below the rows.
  final Widget? footer;

  /// The rows.
  final List<Widget> children;

  /// Its style, over [MinimalComponentThemes.formSection]. `foregroundColor`
  /// and `textStyle` are for the title, `side` is the line above the rows. A
  /// `backgroundColor` or a `shape` puts the rows in a frame.
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `sideColor`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `textStyle`, `depth` and `shadows`.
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
            child: RawContentsHeading(
              label: title,
              includeSemantics: false,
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

/// A form row with a label and a control at the end, such as a switch or a
/// stepper. With [onPressed] the whole row is a button; it shows an arrow when
/// it has no [trailing].
///
/// For a value that can be chosen, use a [MinimalSelect] or a
/// [MinimalDatePicker]. Put it in a [MinimalFormSection], not in a
/// `MinimalListSection`, which would draw a second line.
///
/// ```dart
/// MinimalFormRow(label: Text('Remind me'), icon: Icon(LucideIcons.bell), trailing: MinimalSwitch(value: on, onChanged: setOn))
/// ```
class MinimalFormRow extends StatelessWidget {
  /// A row labelled [label].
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

  /// The label.
  final Widget label;

  /// Something at the end: a value, a switch or a button.
  final Widget? trailing;

  /// Called when pressed; null for a row that opens nothing.
  final VoidCallback? onPressed;

  /// An icon before the label.
  final Widget? icon;

  /// {@macro minimal.focusNode}
  final FocusNode? focusNode;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  /// Its style, over [MinimalComponentThemes.formRow]. `side` is the line below
  /// the row.
  ///
  /// Also uses `iconColor`.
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

/// A form row with a label and a text field beside it, or below it when the row
/// is narrower than 280. Pressing anywhere on the row edits the text.
///
/// Put it in a [MinimalFormSection], not in a `MinimalListSection`, which would
/// draw a second line.
///
/// ```dart
/// MinimalInputRow(labelText: 'Name', controller: name, hintText: 'Stretch before bed')
/// ```
class MinimalInputRow extends StatefulWidget {
  /// A row labelled [labelText].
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

  /// The label.
  final String labelText;

  /// Its style, over [MinimalComponentThemes.inputRow]. `side` is the line
  /// below the row; it turns blue with the focus and red with an error unless
  /// you set it.
  ///
  /// Doesn't use `overlayColor` and `tapTargetSize`. Also uses `iconColor`.
  final MinimalStyle? style;

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// Shown while it is empty.
  final String? hintText;

  /// The error text under it.
  final String? errorText;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the keyboard's action button is pressed.
  final ValueChanged<String>? onSubmitted;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// {@template minimal.textInputAction}
  /// The keyboard's action button.
  /// {@endtemplate}
  final TextInputAction? textInputAction;

  /// Whether it can be used.
  final bool enabled;

  /// {@template minimal.readOnly}
  /// Whether the text can be selected but not changed.
  /// {@endtemplate}
  final bool readOnly;

  /// Whether the text is hidden, as a password is.
  final bool obscureText;

  /// How many lines it shows.
  final int maxLines;

  /// Whether the text is in Geist Mono, for a number, an id or a time.
  final bool mono;

  /// An icon before the label.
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

/// The widths of the label, and the width of the row below which the label
/// stands above the field.
abstract final class _RowMetrics {
  static const double labelMin = 88;
  static const double labelMax = 120;
  static const double labelShare = 0.3;
  static const double stackBelow = 280;
}

class _MinimalInputRowState extends State<MinimalInputRow> {
  bool _focused = false;

  /// The focus node when [MinimalInputRow.focusNode] is null.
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
      hint: error,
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
        // The field says it as its hint.
        : ExcludeSemantics(
            child: Text(error, style: t.caption.c(t.destructiveText)),
          );
    // The whole row is the field's target, well past the tap floor: a tap
    // on the label or in the row's padding focuses the field. The field's
    // own tap (placing the caret) wins the arena where it lands. The pointer
    // shows the text cursor over all of it, as over the field.
    return RawErrorAnnouncer(
      errorText: error,
      child: GestureDetector(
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
      ),
    );
  }
}
