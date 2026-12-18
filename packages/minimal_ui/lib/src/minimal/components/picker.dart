/// The picker row, its options and the single-choice list it opens as a
/// menu or a sheet.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../helpers/cap_label.dart';
import '../helpers/field.dart';
import '../helpers/menu_keys.dart';
import '../helpers/styled.dart';
import '../helpers/trailing_glyph.dart';
import '../localizations.dart';
import '../helpers/slots.dart';
import '../theme.dart';
import 'form_field.dart';
import 'menu.dart';
import 'pressable.dart';
import 'selection.dart';
import 'sheet.dart';

/// One choice a picker offers: a stable [value], the [label] it prints, an
/// optional explanation and glyph. A disabled option shows but cannot be
/// chosen.
///
/// ```dart
/// MinimalSelectOption('evening', 'Evening', icon: Icon(LucideIcons.moon))
/// ```
@immutable
class MinimalSelectOption<T> {
  /// An option saying [label].
  const MinimalSelectOption(
    this.value,
    this.label, {
    this.labelWidget,
    this.subtitle,
    this.enabled = true,
    this.icon,
  });

  /// What choosing this option reports.
  final T value;

  /// What it says: the text drawn, heard and found by a letter key.
  final String label;

  /// A widget drawn in [label]'s place (as Flutter's
  /// `DropdownMenuEntry.labelWidget`), in the menu, the sheet and the row;
  /// [label] stays what a screen reader hears.
  final Widget? labelWidget;

  /// A line under the label, in the sheet's list (a menu prints labels
  /// only).
  final Widget? subtitle;

  /// Whether it can be chosen.
  final bool enabled;

  /// A glyph before the label.
  final Widget? icon;
}

/// Where a [MinimalSelect] opens its choices: the anchored [MinimalMenu] for
/// a short set, a sheet holding a [MinimalSelectionGroup] for a longer one or
/// one whose options need their subtitles.
enum MinimalSelectPresentation {
  /// The anchored menu, for a short set.
  menu,

  /// A sheet of rows, for a longer set or one with subtitles.
  sheet,
}

/// A form row that shows the current choice and opens the rest: the label
/// in the quiet text colour at the start, the chosen value (its glyph, its label)
/// in the text colour at the end over an up-down chevron — or a forward chevron
/// when it opens a sheet. A 44 px hairline row, like every Minimal form
/// row: rows that follow one another stand hairline to hairline, with no gap
/// between them, as a settings list's do; with no [onChanged] or no options it is disabled: it dims, and its
/// value takes the quiet text colour, so it never reads stronger than an enabled
/// row's.
/// It rules itself: stand it in a `MinimalFormSection`, never in a
/// `MinimalListSection`.
///
/// ```dart
/// MinimalSelect(labelText: 'Repeats', value: repeat, options: repeats, onChanged: setRepeat)
/// ```
class MinimalSelect<T> extends StatefulWidget {
  /// A form row choosing one of [options].
  const MinimalSelect({
    super.key,
    required this.labelText,
    this.label,
    required this.value,
    required this.options,
    this.onChanged,
    this.presentation = MinimalSelectPresentation.menu,
    this.hintText,
    this.hint,
    this.icon,
    this.focusNode,
    this.autofocus = false,
    this.style,
    this.errorText,
    this.invalid = false,
  });

  /// What it chooses: the row's words, the sheet's title and the menu's
  /// name for a screen reader.
  final String labelText;

  /// The row's label as a widget, drawn in [labelText]'s place in the
  /// label's type and colour; [labelText] stays what a screen reader hears.
  final Widget? label;

  /// The chosen option's [MinimalSelectOption.value]; null prints
  /// [hintText].
  final T? value;

  /// The choices, in order.
  final List<MinimalSelectOption<T>> options;

  /// Called with the chosen option's value; null disables the row.
  final ValueChanged<T>? onChanged;

  /// Where the choices open: a menu or a sheet.
  final MinimalSelectPresentation presentation;

  /// What the row prints while nothing is chosen.
  final String? hintText;

  /// The hint as a widget, drawn in [hintText]'s place while nothing is
  /// chosen; [hintText] (else "Choose") stays what a screen reader hears.
  final Widget? hint;

  /// A glyph before the label, the property-row register.
  final Widget? icon;

  /// {@macro minimal.focusNode}
  final FocusNode? focusNode;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  /// The row's style, over `components.select`, for its state
  /// (`disabled`): `fill` is its surface (none unless given), `shape`,
  /// `borderRadius` and `corners` outline the surface and its pressed overlay,
  /// `side` (or `edge`) is the rule at its foot, `depth` and `shadows`
  /// lift it, `padding` is its space above and below, `minimumSize`,
  /// `maximumSize` and `fixedSize` hold its height, `foreground` colours the
  /// chosen value (the label keeps the quiet text colour), `textStyle` merges over
  /// both, `iconColor` and `iconSize` set the glyphs, and `tapTargetSize`
  /// raises its press target.
  final MinimalStyle? style;

  /// What is wrong, under the row in the destructive colour, as a
  /// [MinimalFormField] prints it; the row's rule and focus ring turn
  /// destructive and it is heard as invalid. Inside a [MinimalFormField],
  /// leave it null and give the field the error.
  final String? errorText;

  /// Whether the choice is wrong with no message of its own (shadcn/ui's
  /// `aria-invalid` on the trigger): the rule and the focus ring in the
  /// destructive colour, heard as invalid.
  final bool invalid;

  @override
  State<MinimalSelect<T>> createState() => _MinimalSelectState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText))
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(IterableProperty<MinimalSelectOption<T>>('options', options))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged))
      ..add(
        EnumProperty<MinimalSelectPresentation>(
          'presentation',
          presentation,
          defaultValue: MinimalSelectPresentation.menu,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('hint', hint, defaultValue: null))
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
      )
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('invalid', value: invalid, ifTrue: 'invalid'));
  }
}

class _MinimalSelectState<T> extends State<MinimalSelect<T>> {
  // The menu opens from the whole field: as wide as it, on its leading
  // edge, as a list that opens from a field does.
  final GlobalKey _fieldKey = GlobalKey();

  bool get _enabled => widget.onChanged != null && widget.options.isNotEmpty;

  Future<void> _open() async {
    final onChanged = widget.onChanged;
    if (onChanged == null || widget.options.isEmpty) return;
    if (widget.presentation == MinimalSelectPresentation.menu) {
      final box =
          (_fieldKey.currentContext ?? context).findRenderObject()!
              as RenderBox;
      await showMinimalMenu(
        context,
        anchor: box.localToGlobal(Offset.zero) & box.size,
        semanticLabel: widget.labelText,
        items: [
          for (final option in widget.options)
            MinimalMenuItem(
              option.label,
              labelWidget: option.labelWidget,
              icon: option.icon,
              selected: option.value == widget.value,
              onPressed: option.enabled ? () => onChanged(option.value) : null,
            ),
        ],
      );
      return;
    }
    // From a control in a popover (a select in a filter popover), the popover
    // stays open under it.
    final result = await RawPopover.stayOpenWhile(
      context,
      showMinimalBottomSheet<T>(
        context,
        title: Text(widget.labelText),
        builder: (sheetContext) => MinimalSelectionGroup<T>(
          value: widget.value,
          onChanged: (v) => Navigator.of(sheetContext).pop(v),
          children: [
            for (final option in widget.options)
              MinimalChoiceRow<T>(
                value: option.value,
                title: switch (option.labelWidget) {
                  final words? => minimalText(
                    words,
                    semanticsLabel: option.label,
                  ),
                  null => Text(option.label),
                },
                subtitle: option.subtitle,
                enabled: option.enabled,
                // The chosen option takes the focus as the sheet opens, so the
                // keys go on from it.
                autofocus: option.value == widget.value,
                leading: option.icon == null
                    ? null
                    : minimalGlyph(option.icon!),
              ),
          ],
        ),
      ),
    );

    if (result != null && mounted) widget.onChanged?.call(result);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final icon = widget.icon;
    final chosen = widget.options
        .where((option) => option.value == widget.value)
        .firstOrNull;
    final chosenIcon = chosen?.icon;
    // A form row spans its column at every width, as a text field and every
    // other form row do, so a form's rows end on one edge.
    final row = _row(t, icon, chosen, chosenIcon);
    final errorText = widget.errorText;
    if (errorText == null) return row;
    // The message under the row, as a form field prints it, heard with it.
    return MinimalFormField(
      errorText: errorText,
      enabled: _enabled,
      child: row,
    );
  }

  Widget _row(
    MinimalThemeData t,
    Widget? icon,
    MinimalSelectOption<T>? chosen,
    Widget? chosenIcon,
  ) {
    final wrong =
        widget.invalid ||
        widget.errorText != null ||
        MinimalFieldErrorScope.of(context);
    final so = RawStyleOf([
      widget.style,
      t.components.select,
    ], minimalStates(enabled: _enabled, error: wrong));
    // Disabled, the value prints in the label's quiet ink: in the full ink
    // it would read stronger, once dimmed, than an enabled row's prompt.
    final valueInk =
        so.foregroundColor ?? (_enabled ? t.foreground : t.mutedForeground);
    final OutlinedBorder? face =
        so.shape != null || so.borderRadius != null || so.corners != null
        ? so.outline(t, RawCorner.none)
        : null;
    // Painted over the row's foot: the label and value are centred on the
    // whole row, the rule's pixel with it. Outside the press, so a disabled
    // row dims its words and keeps its rule as strong as its neighbours'.
    // A menu button: Down opens the menu too.
    return minimalOpensOnDown(
      open: _enabled && widget.presentation == MinimalSelectPresentation.menu
          ? _open
          : null,
      child: Container(
        foregroundDecoration: BoxDecoration(
          border: Border(
            bottom: so.rule(
              wrong ? t.rule.copyWith(color: t.destructive) : t.rule,
            ),
          ),
        ),
        child: MinimalPressable(
          focusNode: widget.focusNode,
          autofocus: widget.autofocus,
          onPressed: _enabled ? _open : null,
          enabled: _enabled,
          radius: face == null ? 0 : null,
          shape: face,
          style: so.press,
          outset: MinimalFieldMetrics.rowReach,
          invalid: wrong,
          child: Container(
            key: _fieldKey,
            constraints: so.boxConstraints(
              BoxConstraints(minHeight: t.rowHeight),
            ),
            padding:
                so.paddingIn(context) ??
                const EdgeInsets.symmetric(vertical: MinimalSpacing.s8),
            decoration:
                so.backgroundColor == null &&
                    so.shadows == null &&
                    so.depth == null
                ? null
                : minimalFrame(
                    face ?? const RoundedRectangleBorder(),
                    fill: so.backgroundColor,
                    shadows: so.lift(t, null),
                  ),
            // The row's own height in a loose box (a dialog, a centred
            // column), its words on its middle.
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              heightFactor: 1,
              child: OverflowBar(
                alignment: MainAxisAlignment.spaceBetween,
                spacing: MinimalSpacing.s12,
                overflowSpacing: MinimalSpacing.s4,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        minimalGlyph(
                          icon,
                          size: so.iconSize ?? MinimalIconSize.i18,
                          color: so.iconColor,
                        ),
                        const SizedBox.square(
                          dimension: MinimalFieldMetrics.rowIconGap,
                        ),
                      ],
                      Flexible(
                        child: _words(
                          widget.label,
                          widget.labelText,
                          so.text(t.body, t.mutedForeground),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (chosenIcon != null) ...[
                        minimalGlyph(
                          chosenIcon,
                          size: so.iconSize ?? MinimalIconSize.i16,
                          color: so.iconColor ?? valueInk,
                        ),
                        const SizedBox.square(
                          dimension: MinimalChromeMetrics.iconGap,
                        ),
                      ],
                      Flexible(
                        child: _words(
                          chosen == null ? widget.hint : chosen.labelWidget,
                          chosen?.label ??
                              widget.hintText ??
                              MinimalLocalizations.of(context).choose,
                          so.text(
                            t.body,
                            chosen == null ? t.mutedForeground : valueInk,
                          ),
                        ),
                      ),
                      const SizedBox.square(
                        dimension: MinimalChromeMetrics.iconGap,
                      ),
                      // Its ink, not its box, ends on the row's end keyline,
                      // as a row's chevron does.
                      MinimalTrailingChevron(
                        color: t.textTertiary,
                        upDown:
                            widget.presentation ==
                            MinimalSelectPresentation.menu,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // A row's words: [slot] in [words]' place when the app gave one (its
  // words heard), else [words]; a Text stands on the row's capitals.
  static Widget _words(Widget? slot, String words, TextStyle style) =>
      switch (slot) {
        final Text text => minimalCapLabel(
          minimalText(text, style: style, semanticsLabel: words),
        ),
        final other? => minimalText(other, style: style, semanticsLabel: words),
        null => minimalCapLabel(Text(words, style: style)),
      };
}
