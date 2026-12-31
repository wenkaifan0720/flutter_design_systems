/// A select: a form row that shows the value and opens the options.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../helpers/cap_label.dart';
import '../helpers/field.dart';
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

/// An option of a [MinimalSelect].
///
/// ```dart
/// MinimalSelectOption('evening', 'Evening', icon: Icon(LucideIcons.moon))
/// ```
@immutable
class MinimalSelectOption<T> {
  /// An option of [value], labelled [label].
  const MinimalSelectOption(
    this.value,
    this.label, {
    this.labelWidget,
    this.subtitle,
    this.enabled = true,
    this.icon,
  });

  /// Its value.
  final T value;

  /// Its label, also read by a screen reader and found by typing.
  final String label;

  /// Custom content in place of [label], as `DropdownMenuEntry.labelWidget`.
  final Widget? labelWidget;

  /// A second line. Only [MinimalSelectPresentation.sheet] shows it.
  final Widget? subtitle;

  /// Whether it can be chosen.
  final bool enabled;

  /// An icon before the label.
  final Widget? icon;
}

/// Where a [MinimalSelect] shows its options.
enum MinimalSelectPresentation {
  /// In a menu, for a few options.
  menu,

  /// In a sheet, for many options or ones with a [MinimalSelectOption.subtitle].
  sheet,
}

/// A form row that shows the selected value and opens a list to choose another.
///
/// Put it in a `MinimalFormSection`, not in a `MinimalListSection`, which would draw a second line.
///
/// ```dart
/// MinimalSelect(labelText: 'Repeats', value: repeat, options: repeats, onChanged: setRepeat)
/// ```
class MinimalSelect<T> extends StatefulWidget {
  /// A row labelled [labelText] for choosing one of [options].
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

  /// The label, also the title of the sheet.
  final String labelText;

  /// Custom label content; a screen reader still reads [labelText].
  final Widget? label;

  /// The selected value; null shows [hintText].
  final T? value;

  /// The options.
  final List<MinimalSelectOption<T>> options;

  /// Called with the value that is selected; null disables it, and so does an empty [options].
  final ValueChanged<T>? onChanged;

  /// Whether the options open in a menu or in a sheet.
  final MinimalSelectPresentation presentation;

  /// Shown while nothing is selected; [MinimalLocalizations.choose] when null.
  final String? hintText;

  /// Custom hint content; a screen reader still reads [hintText].
  final Widget? hint;

  /// An icon before the label.
  final Widget? icon;

  /// {@macro minimal.focusNode}
  final FocusNode? focusNode;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  /// Its style, over [MinimalComponentThemes.select]. `foregroundColor` is the value's colour, `side` the line below
  /// the row.
  ///
  /// Also uses `iconColor`.
  final MinimalStyle? style;

  /// The error text under it. In a [MinimalFormField], give it to the field instead.
  final String? errorText;

  /// Whether the row is red without an error text, for an app that shows the error elsewhere.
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

  bool _isOpen = false;

  Future<void> _open() async {
    if (_isOpen) return;
    setState(() => _isOpen = true);
    await _choose();
    if (mounted) setState(() => _isOpen = false);
  }

  Future<void> _choose() async {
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
    // whole row, the rule's pixel with it. Inside the press, so the focus ring
    // goes over it; outside in a disabled row, which dims its words and keeps
    // its rule as strong as its neighbours'.
    final rule = BoxDecoration(
      border: Border(
        bottom: so.rule(wrong ? t.rule.copyWith(color: t.destructive) : t.rule),
      ),
    );
    return RawSelectKeys(
      isOpen: _isOpen,
      onOpen: _enabled ? _open : null,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: _enabled ? const BoxDecoration() : rule,
        child: RawOpener(
          isOpen: _isOpen,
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
              foregroundDecoration: _enabled ? rule : const BoxDecoration(),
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
