/// Read-only selects and editable comboboxes backed by a menu of options.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../parts/choice_width.dart';
import '../component_themes.dart';
import '../parts/field_node.dart';
import '../internal/tokens/behavior.g.dart';
import '../states.dart';
import '../strings.dart';
import '../theme.dart';
import '../chrome_metrics.dart';
import 'menus.dart';
import 'text_fields.dart';
import '../parts/part_style.dart';
import '../parts/style_layers.dart';

import 'package:ui_core/ui_core.dart';

import '../glyphs.dart';

/// One choice of an [ExpressiveSelect] or an [ExpressiveCombobox]: the
/// [value] the app keeps and the [label] the field and the menu show, as
/// Material's `DropdownMenuEntry`.
@immutable
class ExpressiveSelectOption<T> {
  /// An option standing for [value], labelled [label].
  const ExpressiveSelectOption(
    this.value,
    this.label, {
    this.labelWidget,
    this.icon,
    this.supportingText,
    this.enabled = true,
  });

  /// What choosing the option reports.
  final T value;

  /// The option's words: the field's text once chosen, what typing matches,
  /// and the menu's row unless [labelWidget] is given.
  final String label;

  /// The menu's row in place of [label]'s words (Material's
  /// `DropdownMenuEntry.labelWidget`); a [Text] is drawn in the menu's
  /// lettering, any other widget as given.
  final Widget? labelWidget;

  /// A leading glyph in the menu.
  final Widget? icon;

  /// A second line under the label in the menu.
  final Widget? supportingText;

  /// Whether the option can be chosen.
  final bool enabled;
}

/// `ExposedDropdownMenuDefaults.TrailingIcon`: `arrow_drop_down`, pointing
/// up while [expanded]. Size and colour come from the field's icon theme.
class ExpressiveSelectTrailingIcon extends StatelessWidget {
  /// A trailing icon, pointing up while [expanded].
  const ExpressiveSelectTrailingIcon({
    required this.expanded,
    this.style,
    super.key,
  });

  /// Visual overrides: the arrow's colour (foregroundColor) and size (iconSize).
  ///
  /// Reads only `foregroundColor` and `iconSize`.
  final ExpressiveComponentThemeData? style;

  /// Whether the menu is open.
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final own = ExpressivePartStyle(
      const ExpressiveComponentThemeData(),
      style,
    );
    return Transform.rotate(
      angle: expanded ? math.pi : 0,
      child: ExpressiveGlyph(
        RawGlyph.dropdown,
        color: own.foreground,
        size: own.iconSize,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool>('expanded', expanded))
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

// ---------------------------------------------------------------------------
// Select.

/// An exposed dropdown menu (Compose's `ExposedDropdownMenuBox` around a
/// read-only field): shows the chosen option's label, opens a menu of
/// [options] below itself on a tap, Enter or Space, and reports the choice
/// through [onChanged]. Disabled when [onChanged] is null or [enabled] is
/// false.
///
/// In a column it takes the column's width at every window width, as a
/// text field does (Material's `DropdownMenu` in a form); give it a width
/// of its own with a `SizedBox`.
class ExpressiveSelect<T> extends StatefulWidget {
  /// A select of [options] with [value] chosen, reporting a choice through [onChanged].
  const ExpressiveSelect({
    required this.options,
    required this.value,
    required this.onChanged,
    this.kind = ExpressiveTextFieldKind.filled,
    this.style,
    this.rounded = false,
    this.tonal = false,
    this.labelText,
    this.hintText,
    this.leading,
    this.helperText,
    this.errorText,
    this.enabled = true,
    this.focusNode,
    this.controller,
    this.menuMaxHeight,
    this.semanticLabel,
    this.validator,
    this.onSaved,
    this.autovalidateMode,
    super.key,
  });

  /// The choices, in menu order.
  final List<ExpressiveSelectOption<T>> options;

  /// The chosen option's value; null shows [hintText] (or the bare
  /// label).
  final T? value;

  /// Told the value of the option chosen; the select is disabled when
  /// null.
  final ValueChanged<T>? onChanged;

  /// The field's container: filled or outlined.
  final ExpressiveTextFieldKind kind;

  /// Stateful visual overrides before the component theme.
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `outline`,
  /// `overlayColor`, `side`, `shape`, `corners`, `padding`, `minimumSize`,
  /// `textStyle`, `iconSize`, `borderRadius`, `maximumSize`, `fixedSize`,
  /// `alignment`, `elevation`, `shadows`, `tapTargetSize`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final ExpressiveComponentThemeData? style;

  /// Expressive's rounded field shape.
  final bool rounded;

  /// Expressive's tonal field colours.
  final bool tonal;

  /// The field's label.
  final String? labelText;

  /// Shown in the field while nothing is chosen.
  final String? hintText;

  /// A leading icon in the field.
  final Widget? leading;

  /// A line under the field.
  final String? helperText;

  /// An error line under the field, in the error colours.
  final String? errorText;

  /// Checks the chosen value when an enclosing [Form] validates (or as
  /// [autovalidateMode] says): the message it returns shows as the error,
  /// after [errorText]. Given this, [onSaved] or [autovalidateMode], the
  /// field is one of the [Form]'s fields.
  final FormFieldValidator<T>? validator;

  /// Told the chosen value when an enclosing [Form] saves.
  final FormFieldSetter<T>? onSaved;

  /// When [validator] runs on its own; on the [Form]'s word only when
  /// null.
  final AutovalidateMode? autovalidateMode;

  /// Whether the select can be used (a null [onChanged] disables it too).
  final bool enabled;

  /// The field's focus.
  final FocusNode? focusNode;

  /// Opens and closes the menu from the app.
  final ExpressiveMenuController? controller;

  /// The tallest the menu grows before it scrolls; the window bounds it
  /// otherwise.
  final double? menuMaxHeight;

  /// What the select is called to assistive technology ([labelText] when
  /// null).
  final String? semanticLabel;

  /// The window width from which a select stops taking its column's width:
  /// Material's medium window class, where the shell's rail stands in.
  static const double wideFrom = ExpressiveChromeMetrics.railMinWindowWidth;

  @override
  State<ExpressiveSelect<T>> createState() => _ExpressiveSelectState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<ExpressiveSelectOption<T>>('options', options))
      ..add(DiagnosticsProperty<T?>('value', value, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<T>?>.has('onChanged', onChanged))
      ..add(
        EnumProperty<ExpressiveTextFieldKind>(
          'kind',
          kind,
          defaultValue: ExpressiveTextFieldKind.filled,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('rounded', value: rounded, ifTrue: 'rounded'))
      ..add(FlagProperty('tonal', value: tonal, ifTrue: 'tonal'))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        ObjectFlagProperty<FormFieldValidator<T>?>.has('validator', validator),
      )
      ..add(ObjectFlagProperty<FormFieldSetter<T>?>.has('onSaved', onSaved))
      ..add(
        EnumProperty<AutovalidateMode>(
          'autovalidateMode',
          autovalidateMode,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<bool>('enabled', enabled, defaultValue: true))
      ..add(
        DiagnosticsProperty<FocusNode?>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveMenuController?>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('menuMaxHeight', menuMaxHeight, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

class _ExpressiveSelectState<T> extends State<ExpressiveSelect<T>>
    with ExpressiveValueStart<ExpressiveSelect<T>> {
  final TextEditingController _text = TextEditingController();
  ExpressiveMenuController? _ownMenu;

  /// The click key pressed down on the field, toggling on its release.
  LogicalKeyboardKey? _pressed;

  ExpressiveMenuController get _menu =>
      widget.controller ?? (_ownMenu ??= ExpressiveMenuController());

  bool get _enabled => widget.enabled && widget.onChanged != null;

  /// The chosen option's icon, for a select with none of its own whose
  /// options carry icons: its list's icons then sit under it.
  Widget? get _chosenIcon => switch (_chosen?.icon) {
    final Widget icon => icon,
    null => null,
  };

  ExpressiveSelectOption<T>? get _chosen {
    for (final option in widget.options) {
      if (option.value == widget.value) return option;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _text.text = _chosen?.label ?? '';
    _menu.addListener(_menuChanged);
  }

  @override
  void didUpdateWidget(ExpressiveSelect<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _ownMenu)?.removeListener(_menuChanged);
      _menu.addListener(_menuChanged);
    }
    final label = _chosen?.label ?? '';
    if (_text.text != label) _text.text = label;
    if (!_enabled && _menu.isOpen) _menu.close();
  }

  @override
  void dispose() {
    (widget.controller ?? _ownMenu)?.removeListener(_menuChanged);
    _ownMenu?.dispose();
    _text.dispose();
    super.dispose();
  }

  void _menuChanged() {
    if (mounted) setState(() {});
  }

  void _toggle() {
    if (_enabled) _menu.toggle();
  }

  /// `expandable`'s keys: Enter or Space (on key up) toggles the menu, and
  /// Down or Up opens it, as a listbox's field does. Opened from the
  /// keyboard, the menu takes it on its chosen option, else its first.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (!_enabled) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if ((key == LogicalKeyboardKey.arrowDown ||
            key == LogicalKeyboardKey.arrowUp) &&
        !_menu.isOpen) {
      if (event is KeyDownEvent) {
        _menu.open();
        _menu.focusChosenItem();
      }
      return KeyEventResult.handled;
    }
    if (!_isClickKey(key, space: true)) return KeyEventResult.ignored;
    // Only a key pressed here: the up of an Enter that chose an item in
    // the menu arrives here once the menu has closed.
    if (event is KeyDownEvent) _pressed = event.logicalKey;
    if (event is KeyUpEvent && _pressed == event.logicalKey) {
      _pressed = null;
      final opening = !_menu.isOpen;
      _toggle();
      if (opening) _menu.focusChosenItem();
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final open = _menu.isOpen;
    measureValueStart();
    // A field: it takes its column's width, as a text field does.
    return _select(context, open);
  }

  Widget _select(BuildContext context, bool open) {
    return ExpressiveMenu(
      controller: _menu,
      matchAnchorWidth: true,
      wordsStart: valueStart,
      maxHeight: widget.menuMaxHeight,
      label: widget.semanticLabel ?? widget.labelText,
      entries: <ExpressiveMenuEntry>[
        for (final option in widget.options)
          // The row's fill marks the choice; no check, so every option's
          // words start where the field's value does.
          ExpressiveMenuRadioItem(
            option.labelWidget ?? Text(option.label),
            selected: option.value == widget.value,
            check: false,
            icon: option.icon,
            supportingText: option.supportingText,
            onSelected: option.enabled
                ? _enabled && option.enabled
                      ? () => widget.onChanged!(option.value)
                      : null
                : null,
          ),
      ],
      builder: (context, menu) => ExpressiveFieldNodeHost(
        expanded: open,
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onKeyEvent: _onKey,
          child: expressiveWidestOption(
            context,
            [for (final option in widget.options) option.label],
            ExpressiveTextField(
              key: valueField,
              controller: _text,
              focusNode: widget.focusNode,
              kind: widget.kind,
              style: context.expressiveTheme.selectTheme.layeredUnder(
                widget.style,
              ),
              rounded: widget.rounded,
              tonal: widget.tonal,
              labelText: widget.labelText,
              hintText: widget.hintText,
              leading: widget.leading ?? _chosenIcon,
              trailing: ExpressiveSelectTrailingIcon(expanded: open),
              helperText: widget.helperText,
              errorText: widget.errorText,
              validator: widget.validator == null
                  ? null
                  : (_) => widget.validator!(widget.value),
              onSaved: widget.onSaved == null
                  ? null
                  : (_) => widget.onSaved!(widget.value),
              autovalidateMode: widget.autovalidateMode,
              enabled: _enabled,
              readOnly: true,
              onTap: _toggle,
              semanticLabel: widget.semanticLabel,
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Combobox.

/// Whether [option] matches what the user typed.
typedef ExpressiveComboboxFilter<T> = bool Function(
  ExpressiveSelectOption<T> option,
  String query,
);

/// An editable exposed dropdown menu (Compose's `ExposedDropdownMenuBox`
/// around an editable field, the `EditableExposedDropdownMenu` sample):
/// typing opens a menu of the [options] that match the text ([filter]; by
/// default, the label contains it, ignoring case) while focus and typing
/// stay in the field. Choosing one puts its label in the field, the caret
/// at its end, and reports it through [onSelected]. The trailing arrow
/// opens and closes the menu on its own.
///
/// While the field holds an option's label (one chosen, or set by the app),
/// the menu offers every option, that one marked by the row's fill as a
/// select's choice is: the field holds a choice, not words to filter by, so
/// opening it again shows what else there is and which is chosen. Typing
/// filters again.
class ExpressiveCombobox<T> extends StatefulWidget {
  /// A combobox of [options] that match the typed text.
  const ExpressiveCombobox({
    required this.options,
    this.onSelected,
    this.onChanged,
    this.onSubmitted,
    this.filter,
    this.controller,
    this.focusNode,
    this.menuController,
    this.kind = ExpressiveTextFieldKind.filled,
    this.style,
    this.rounded = false,
    this.tonal = false,
    this.labelText,
    this.hintText,
    this.leading,
    this.helperText,
    this.errorText,
    this.enabled = true,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.menuMaxHeight,
    this.semanticLabel,
    this.validator,
    this.onSaved,
    this.autovalidateMode,
    this.emptyBuilder,
    super.key,
  });

  /// Every choice, in menu order; the menu shows those [filter] keeps.
  final List<ExpressiveSelectOption<T>> options;

  /// Told the option chosen from the menu.
  final ValueChanged<ExpressiveSelectOption<T>>? onSelected;

  /// Told the text as the user types.
  final ValueChanged<String>? onChanged;

  /// Told the text when the user submits it (Enter); the field keeps the
  /// focus.
  final ValueChanged<String>? onSubmitted;

  /// Which options the menu shows for the text typed; a case-insensitive
  /// "label contains the text" when null.
  final ExpressiveComboboxFilter<T>? filter;

  /// The field's text.
  final TextEditingController? controller;

  /// The field's focus.
  final FocusNode? focusNode;

  /// Opens and closes the menu from the app.
  final ExpressiveMenuController? menuController;

  /// The field's container: filled or outlined.
  final ExpressiveTextFieldKind kind;

  /// Stateful visual overrides before the component theme.
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `outline`,
  /// `overlayColor`, `side`, `shape`, `corners`, `padding`, `minimumSize`,
  /// `textStyle`, `iconSize`, `borderRadius`, `maximumSize`, `fixedSize`,
  /// `alignment`, `elevation`, `shadows`, `tapTargetSize`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final ExpressiveComponentThemeData? style;

  /// Expressive's rounded field shape.
  final bool rounded;

  /// Expressive's tonal field colours.
  final bool tonal;

  /// The field's label.
  final String? labelText;

  /// Shown in the field while it is empty.
  final String? hintText;

  /// A leading icon in the field.
  final Widget? leading;

  /// A line under the field.
  final String? helperText;

  /// An error line under the field, in the error colours.
  final String? errorText;

  /// Checks the typed text when an enclosing [Form] validates (or as
  /// [autovalidateMode] says): the message it returns shows as the error,
  /// after [errorText]. Given this, [onSaved] or [autovalidateMode], the
  /// field is one of the [Form]'s fields.
  final FormFieldValidator<String>? validator;

  /// Told the typed text when an enclosing [Form] saves.
  final FormFieldSetter<String>? onSaved;

  /// When [validator] runs on its own; on the [Form]'s word only when
  /// null.
  final AutovalidateMode? autovalidateMode;

  /// Whether the combobox can be used.
  final bool enabled;

  /// Whether the field takes focus when it first appears.
  final bool autofocus;

  /// The keyboard the field asks for.
  final TextInputType? keyboardType;

  /// The keyboard's action button.
  final TextInputAction? textInputAction;

  /// How the keyboard capitalizes.
  final TextCapitalization textCapitalization;

  /// The tallest the menu grows before it scrolls; the window bounds it
  /// otherwise.
  final double? menuMaxHeight;

  /// What the combobox is called to assistive technology ([labelText] when
  /// null).
  final String? semanticLabel;

  /// What the menu says while the field holds words no option fits, in the
  /// menu's supporting text style and colour. Null, the default, closes the menu on a
  /// miss, as Compose's `ExposedDropdownMenu` does
  /// (`if (filteredOptions.isNotEmpty())`), and brings it back with the
  /// first match. [noResults] says the look's
  /// [ExpressiveLocalizations.noResults].
  ///
  /// ```dart
  /// ExpressiveCombobox<String>(options: const [], emptyBuilder: ExpressiveCombobox.noResults)
  /// ```
  final WidgetBuilder? emptyBuilder;

  /// An [emptyBuilder] that says the look's
  /// [ExpressiveLocalizations.noResults] ("No results").
  static Widget noResults(BuildContext context) =>
      Text(ExpressiveLocalizations.of(context).noResults);

  /// The default [filter]: the label contains [query], ignoring case.
  static bool labelContains<T>(
    ExpressiveSelectOption<T> option,
    String query,
  ) => option.label.toLowerCase().contains(query.trim().toLowerCase());

  @override
  State<ExpressiveCombobox<T>> createState() => _ExpressiveComboboxState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<ExpressiveSelectOption<T>>('options', options))
      ..add(
        ObjectFlagProperty<ValueChanged<ExpressiveSelectOption<T>>?>.has(
          'onSelected',
          onSelected,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>?>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>?>.has(
          'onSubmitted',
          onSubmitted,
        ),
      )
      ..add(
        ObjectFlagProperty<ExpressiveComboboxFilter<T>?>.has('filter', filter),
      )
      ..add(
        DiagnosticsProperty<TextEditingController?>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode?>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveMenuController?>(
          'menuController',
          menuController,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<ExpressiveTextFieldKind>(
          'kind',
          kind,
          defaultValue: ExpressiveTextFieldKind.filled,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('rounded', value: rounded, ifTrue: 'rounded'))
      ..add(FlagProperty('tonal', value: tonal, ifTrue: 'tonal'))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        ObjectFlagProperty<FormFieldValidator<String>?>.has(
          'validator',
          validator,
        ),
      )
      ..add(
        ObjectFlagProperty<FormFieldSetter<String>?>.has('onSaved', onSaved),
      )
      ..add(
        EnumProperty<AutovalidateMode>(
          'autovalidateMode',
          autovalidateMode,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<bool>('enabled', enabled, defaultValue: true))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<TextInputType?>(
          'keyboardType',
          keyboardType,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextInputAction?>(
          'textInputAction',
          textInputAction,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextCapitalization>(
          'textCapitalization',
          textCapitalization,
          defaultValue: TextCapitalization.none,
        ),
      )
      ..add(DoubleProperty('menuMaxHeight', menuMaxHeight, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<WidgetBuilder?>.has('emptyBuilder', emptyBuilder),
      );
  }
}

class _ExpressiveComboboxState<T> extends State<ExpressiveCombobox<T>>
    with ExpressiveValueStart<ExpressiveCombobox<T>> {
  TextEditingController? _ownText;
  FocusNode? _ownFocus;
  ExpressiveMenuController? _ownMenu;

  /// Whether the user wants the menu: it shows while something matches.
  bool _expanded = false;

  /// The click key pressed down on the field, toggling on its release.
  LogicalKeyboardKey? _pressed;

  TextEditingController get _text =>
      widget.controller ?? (_ownText ??= TextEditingController());
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());
  ExpressiveMenuController get _menu =>
      widget.menuController ?? (_ownMenu ??= ExpressiveMenuController());

  /// The option whose label the field holds: the one chosen.
  ExpressiveSelectOption<T>? get _chosen {
    final text = _text.text;
    for (final option in widget.options) {
      if (option.label == text) return option;
    }
    return null;
  }

  /// What the menu offers: every option while the field holds a choice,
  /// those [ExpressiveCombobox.filter] keeps for the words typed otherwise.
  List<ExpressiveSelectOption<T>> get _matches {
    if (_chosen != null) return widget.options;
    final filter = widget.filter ?? ExpressiveCombobox.labelContains<T>;
    final query = _text.text;
    return <ExpressiveSelectOption<T>>[
      for (final option in widget.options)
        if (filter(option, query)) option,
    ];
  }

  @override
  void initState() {
    super.initState();
    _menu.addListener(_menuChanged);
  }

  @override
  void didUpdateWidget(ExpressiveCombobox<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.menuController != widget.menuController) {
      (oldWidget.menuController ?? _ownMenu)?.removeListener(_menuChanged);
      _menu.addListener(_menuChanged);
    }
    if (!widget.enabled) _expanded = false;
    _sync();
  }

  @override
  void dispose() {
    (widget.menuController ?? _ownMenu)?.removeListener(_menuChanged);
    _ownMenu?.dispose();
    _ownText?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  /// Whether the field holds words no option fits and the app asked the
  /// menu to say so ([ExpressiveCombobox.emptyBuilder]).
  bool _saysNoMatch(List<ExpressiveSelectOption<T>> matches) =>
      widget.emptyBuilder != null &&
      matches.isEmpty &&
      _text.text.trim().isNotEmpty;

  /// Whether the menu has anything to show: a match, or the words that
  /// nothing matches when the app gave them.
  bool get _hasMenu {
    final matches = _matches;
    return matches.isNotEmpty || _saysNoMatch(matches);
  }

  /// The menu opened or closed itself (a choice, a tap outside, the app's
  /// controller): the user's wish follows it.
  void _menuChanged() {
    if (!mounted) return;
    final open = _menu.isOpen;
    if (open) {
      _expanded = true;
    } else if (_hasMenu) {
      _expanded = false;
    }
    setState(() {});
  }

  /// Shows the menu while the user wants it and it has something to show
  /// (Compose: `if (filteredOptions.isNotEmpty()) ExposedDropdownMenu(…)`;
  /// with an [ExpressiveCombobox.emptyBuilder], typed words no option fits
  /// keep it, to say so), after the frame that rebuilt its entries.
  void _sync() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final show = _expanded && widget.enabled && _hasMenu;
      if (show && !_menu.isOpen) _menu.open();
      if (!show && _menu.isOpen) _menu.close();
    });
  }

  void _setExpanded(bool value) {
    setState(() => _expanded = value);
    _sync();
  }

  void _toggle() {
    if (widget.enabled) _setExpanded(!_menu.isOpen);
  }

  void _typed(String text) {
    _setExpanded(true);
    widget.onChanged?.call(text);
  }

  void _choose(ExpressiveSelectOption<T> option) {
    _text.value = TextEditingValue(
      text: option.label,
      selection: TextSelection.collapsed(offset: option.label.length),
    );
    _expanded = false;
    widget.onSelected?.call(option);
    if (mounted) setState(() {});
  }

  /// `expandable`'s keys for `PrimaryEditable`: Enter toggles the menu;
  /// Down or Up opens it; while it is open, Down, Up or Tab hand the
  /// keyboard to its items, on the chosen option (else the first), and
  /// Escape closes it. While it only says nothing matches, Down and Up stay
  /// in the field and Tab closes it and moves on.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (!widget.enabled) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (_isClickKey(key, space: false)) {
      if (event is KeyDownEvent) _pressed = key;
      if (event is KeyUpEvent && _pressed == key) {
        _pressed = null;
        _toggle();
      }
      return KeyEventResult.handled;
    }
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final arrow =
        key == LogicalKeyboardKey.arrowDown ||
        key == LogicalKeyboardKey.arrowUp;
    if (!_menu.isOpen) {
      if (!arrow || !_hasMenu || _matches.isEmpty) {
        return KeyEventResult.ignored;
      }
      _setExpanded(true);
      _menu.focusChosenItem();
      return KeyEventResult.handled;
    }
    if (arrow || key == LogicalKeyboardKey.tab) {
      if (_matches.isEmpty) {
        if (key != LogicalKeyboardKey.tab) return KeyEventResult.handled;
        _setExpanded(false);
        return KeyEventResult.ignored;
      }
      _menu.focusChosenItem();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.escape) {
      _setExpanded(false);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final open = _menu.isOpen;
    final matches = _matches;
    final chosen = _chosen;
    measureValueStart();
    // A field: it takes its column's width, as a text field does.
    return ExpressiveMenu(
      controller: _menu,
      modal: false,
      matchAnchorWidth: true,
      wordsStart: valueStart,
      maxHeight: widget.menuMaxHeight,
      label: widget.semanticLabel ?? widget.labelText,
      entries: <ExpressiveMenuEntry>[
        for (final option in matches)
          // As a select's: the row's fill marks the choice, no check, so
          // every option's words start where the field's do.
          ExpressiveMenuRadioItem(
            option.labelWidget ?? Text(option.label),
            selected: identical(option, chosen),
            check: false,
            icon: option.icon,
            supportingText: option.supportingText,
            onSelected: option.enabled ? () => _choose(option) : null,
          ),
        if (_saysNoMatch(matches)) ExpressiveMenuNote(widget.emptyBuilder!),
      ],
      builder: (context, menu) => ExpressiveFieldNodeHost(
        expanded: open,
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onKeyEvent: _onKey,
          child: ExpressiveTextField(
            key: valueField,
            controller: _text,
            focusNode: _focus,
            kind: widget.kind,
            style: context.expressiveTheme.selectTheme.layeredUnder(
              widget.style,
            ),
            rounded: widget.rounded,
            tonal: widget.tonal,
            labelText: widget.labelText,
            hintText: widget.hintText,
            leading: widget.leading,
            trailing: _ComboboxToggle(
              expanded: open,
              enabled: widget.enabled,
              onToggle: _toggle,
            ),
            helperText: widget.helperText,
            errorText: widget.errorText,
            validator: widget.validator,
            onSaved: widget.onSaved,
            autovalidateMode: widget.autovalidateMode,
            enabled: widget.enabled,
            autofocus: widget.autofocus,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            textCapitalization: widget.textCapitalization,
            onChanged: _typed,
            // Enter keeps the focus in the field (its menu stays at hand):
            // onEditingComplete, never onSubmitted, whose restart of the
            // text input a browser types into no more.
            onEditingComplete: () => widget.onSubmitted?.call(_text.text),
            onTap: _toggle,
            semanticLabel: widget.semanticLabel,
          ),
        ),
      ),
    );
  }
}

/// A combobox's trailing arrow (`menuAnchor(SecondaryEditable)`): a
/// button, not focusable, that toggles the menu without focusing the
/// field; announced with its expanded state.
class _ComboboxToggle extends StatelessWidget {
  const _ComboboxToggle({
    required this.expanded,
    required this.enabled,
    required this.onToggle,
  });

  final bool expanded;
  final bool enabled;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) => Semantics(
    // A node of its own beside the entry, which stays the field's.
    container: true,
    button: true,
    enabled: enabled,
    expanded: expanded,
    // One name, open or closed: [expanded] says which.
    label: ExpressiveLocalizations.of(context).showSuggestions,
    onTap: enabled ? onToggle : null,
    // The pointer says it presses, as a button's does: the adaptive
    // clickable cursor (the hand on the web, the platform's arrow in a
    // desktop app), over the text cursor of the field it sits in.
    child: MouseRegion(
      cursor: enabled
          ? WidgetStateMouseCursor.adaptiveClickable
          : MouseCursor.defer,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: enabled ? onToggle : null,
        // The whole of the field's 48dp icon box is the toggle's, so its
        // node is the touch target's size, not the glyph's.
        child: ExpressiveMinimumInteractiveSize.enforcedAt(context)
            ? SizedBox.square(
                dimension:
                    ExpressiveHostBehavior.minimumInteractiveComponentSize,
                child: Center(
                  child: ExpressiveSelectTrailingIcon(expanded: expanded),
                ),
              )
            : ExpressiveSelectTrailingIcon(expanded: expanded),
      ),
    ),
  );
}

/// Compose's `isClick` keys: Enter, the numpad's Enter, the D-pad centre
/// and, when [space], the space bar.
bool _isClickKey(LogicalKeyboardKey key, {required bool space}) =>
    key == LogicalKeyboardKey.enter ||
    key == LogicalKeyboardKey.numpadEnter ||
    key == LogicalKeyboardKey.select ||
    (space && key == LogicalKeyboardKey.space);
