/// A field to choose from a list, and one that filters the list while typing.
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

/// One option of an [ExpressiveSelect] or an [ExpressiveCombobox].
@immutable
class ExpressiveSelectOption<T> {
  /// An option of [value] with [label].
  const ExpressiveSelectOption(
    this.value,
    this.label, {
    this.labelWidget,
    this.icon,
    this.supportingText,
    this.enabled = true,
  });

  /// The value it stands for.
  final T value;

  /// The label. It is also the text in the field when the option is chosen, and
  /// what typing looks for.
  final String label;

  /// What the menu shows in place of [label].
  final Widget? labelWidget;

  /// An icon before the label.
  final Widget? icon;

  /// A second line under the label in the menu.
  final Widget? supportingText;

  /// Whether it can be selected.
  final bool enabled;
}

/// The arrow of a select, which points up while the menu is open.
class ExpressiveSelectTrailingIcon extends StatelessWidget {
  /// An arrow that points up while [expanded].
  const ExpressiveSelectTrailingIcon({
    required this.expanded,
    this.style,
    super.key,
  });

  /// Its style.
  ///
  /// Uses only `foregroundColor` and `iconSize`.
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

/// A field that opens a list to choose one option from.
///
/// It is as wide as its column. For a list that people search by typing, use an
/// [ExpressiveCombobox].
class ExpressiveSelect<T> extends StatefulWidget {
  /// A select with [options], of which the one for [value] is chosen.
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

  /// The options, in order.
  final List<ExpressiveSelectOption<T>> options;

  /// The value of the chosen option; null for none.
  final T? value;

  /// Called with the value the user chose; null disables it.
  final ValueChanged<T>? onChanged;

  /// Whether it is filled or has a border.
  final ExpressiveTextFieldKind kind;

  /// Its style, over [ExpressiveThemeData.selectTheme].
  ///
  /// Doesn't use `iconColor`. Also uses `tapTargetSize`.
  final ExpressiveComponentThemeData? style;

  /// Whether it has round ends.
  final bool rounded;

  /// Whether it has the tonal colours.
  final bool tonal;

  /// The label.
  final String? labelText;

  /// Shown while nothing is selected.
  final String? hintText;

  /// An icon at the start.
  final Widget? leading;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// Checks the chosen value in a [Form], and returns the error text, or null
  /// when the value is right.
  final FormFieldValidator<T>? validator;

  /// Called with the chosen value when the [Form] is saved.
  final FormFieldSetter<T>? onSaved;

  /// When [validator] runs by itself; when null, only with the [Form].
  final AutovalidateMode? autovalidateMode;

  /// Whether it can be used.
  final bool enabled;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Opens and closes the menu.
  final ExpressiveMenuController? controller;

  /// The largest height of the menu; null for the height of the window.
  final double? menuMaxHeight;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// The window width from which a page has a navigation rail.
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

  /// The key that is held down on the field.
  LogicalKeyboardKey? _pressed;

  ExpressiveMenuController get _menu =>
      widget.controller ?? (_ownMenu ??= ExpressiveMenuController());

  bool get _enabled => widget.enabled && widget.onChanged != null;

  /// The icon of the chosen option, for a field without an icon of its own.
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

  void _openByKeys() {
    _menu.open();
    _menu.focusChosenItem();
  }

  /// Enter and Space open and close the menu.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (!_enabled) return KeyEventResult.ignored;
    if (!_isClickKey(event.logicalKey, space: true)) {
      return KeyEventResult.ignored;
    }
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
      textStart: valueStart,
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
        child: RawSelectKeys(
          isOpen: open,
          onOpen: _enabled ? _openByKeys : null,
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
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Combobox.

/// Whether [option] fits what the user typed.
typedef ExpressiveComboboxFilter<T> = bool Function(
  ExpressiveSelectOption<T> option,
  String query,
);

/// A text field that shows the options that fit while the user types.
///
/// When an option is chosen, its label is in the field, and the menu then shows
/// all options again. To choose without typing use an [ExpressiveSelect].
class ExpressiveCombobox<T> extends StatefulWidget {
  /// A field with [options].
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

  /// The options, in order.
  final List<ExpressiveSelectOption<T>> options;

  /// Called with the option the user chose.
  final ValueChanged<ExpressiveSelectOption<T>>? onSelected;

  /// Called with the text while the user types.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user presses Enter, or the button for done
  /// on an on-screen keyboard.
  final ValueChanged<String>? onSubmitted;

  /// Which options fit the text; when null, those with the text in their label.
  final ExpressiveComboboxFilter<T>? filter;

  /// The text controller; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Opens and closes the menu.
  final ExpressiveMenuController? menuController;

  /// Whether it is filled or has a border.
  final ExpressiveTextFieldKind kind;

  /// Its style, over [ExpressiveThemeData.selectTheme].
  ///
  /// Doesn't use `iconColor`. Also uses `tapTargetSize`.
  final ExpressiveComponentThemeData? style;

  /// Whether it has round ends.
  final bool rounded;

  /// Whether it has the tonal colours.
  final bool tonal;

  /// The label.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// An icon at the start.
  final Widget? leading;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// Checks the text in a [Form], and returns the error text, or null when the
  /// text is right.
  final FormFieldValidator<String>? validator;

  /// Called with the text when the [Form] is saved.
  final FormFieldSetter<String>? onSaved;

  /// When [validator] runs by itself; when null, only with the [Form].
  final AutovalidateMode? autovalidateMode;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The on-screen keyboard to show.
  final TextInputType? keyboardType;

  /// The button for done on an on-screen keyboard.
  final TextInputAction? textInputAction;

  /// Which letters the on-screen keyboard makes capital.
  final TextCapitalization textCapitalization;

  /// The largest height of the menu; null for the height of the window.
  final double? menuMaxHeight;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// What the menu shows when no option fits; when null, the menu then closes.
  ///
  /// [noResults] shows "No results" in the app's language.
  ///
  /// ```dart
  /// ExpressiveCombobox<String>(options: const [], emptyBuilder: ExpressiveCombobox.noResults)
  /// ```
  final WidgetBuilder? emptyBuilder;

  /// The text "No results", for [emptyBuilder].
  static Widget noResults(BuildContext context) =>
      Text(ExpressiveLocalizations.of(context).noResults);

  /// The usual [filter]: whether the label has [query] in it, in capitals or
  /// not.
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

  /// The focus node around the field and its list.
  final FocusNode _around = FocusNode(
    debugLabel: 'ExpressiveCombobox',
    canRequestFocus: false,
    skipTraversal: true,
  );

  /// Whether the user opened the menu.
  bool _expanded = false;

  /// The key that is held down on the field.
  LogicalKeyboardKey? _pressed;

  TextEditingController get _text =>
      widget.controller ?? (_ownText ??= TextEditingController());
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());
  ExpressiveMenuController get _menu =>
      widget.menuController ?? (_ownMenu ??= ExpressiveMenuController());

  /// The option whose label is in the field, or null.
  ExpressiveSelectOption<T>? get _chosen {
    final text = _text.text;
    for (final option in widget.options) {
      if (option.label == text) return option;
    }
    return null;
  }

  /// The options to show: all when one is chosen, or those that fit the text.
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
    _around.dispose();
    super.dispose();
  }

  /// Takes the focus from the list back to the field, before the list fades.
  ///
  /// On a desktop and in a browser a field that gets the focus selects all of
  /// its text, and the next letter would replace it. Here the caret stays.
  void _backToField() {
    if (!_around.hasFocus || _focus.hasFocus) return;
    final text = _text.value;
    _focus.requestFocus();
    FocusManager.instance.applyFocusChangesIfNeeded();
    _text.value = text;
  }

  /// Whether to say that no option fits.
  bool _saysNoMatch(List<ExpressiveSelectOption<T>> matches) =>
      widget.emptyBuilder != null &&
      matches.isEmpty &&
      _text.text.trim().isNotEmpty;

  /// Whether the menu has something to show.
  bool get _hasMenu {
    final matches = _matches;
    return matches.isNotEmpty || _saysNoMatch(matches);
  }

  /// Follows the menu when it opens or closes by itself.
  void _menuChanged() {
    if (!mounted) return;
    final open = _menu.isOpen;
    if (open) {
      _expanded = true;
    } else {
      if (_hasMenu) _expanded = false;
      _backToField();
    }
    setState(() {});
  }

  /// Shows the menu when the user wants it and there is something in it.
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

  /// The keys: Enter opens and closes the menu, the arrows go into it, and
  /// Escape closes it.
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
    final field = ExpressiveMenu(
      controller: _menu,
      modal: false,
      matchAnchorWidth: true,
      textStart: valueStart,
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
    return Focus(focusNode: _around, includeSemantics: false, child: field);
  }
}

/// The arrow of the field, which opens the menu without moving the focus.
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

/// Whether [key] works as a press.
bool _isClickKey(LogicalKeyboardKey key, {required bool space}) =>
    key == LogicalKeyboardKey.enter ||
    key == LogicalKeyboardKey.numpadEnter ||
    key == LogicalKeyboardKey.select ||
    (space && key == LogicalKeyboardKey.space);
