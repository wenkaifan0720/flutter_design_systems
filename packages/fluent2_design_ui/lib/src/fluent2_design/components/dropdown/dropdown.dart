import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/sizes.dart';
import '../../styled.dart';
import '../../icons.dart';
import '../../localizations.dart';
import '../../parts/cap_label.dart';
import '../../parts/keys_shown.dart';
import '../../parts/list_keys.dart';
import '../../parts/measure.dart';
import '../../parts/mobile.dart';
import '../../parts/search_states.dart';
import '../../theme.dart';
import '../input/field_core.dart';
import '../pressable/pressable.dart';
import '../sheet.dart';

import '../icon/icon.dart';
import '../../parts/words.dart';

/// An option of a [Fluent2Select] or a [Fluent2Combobox].
///
/// ```dart
/// Fluent2Option('design', 'Design review', icon: Fluent2Icon(Fluent2Icons.people))
/// ```
@immutable
class Fluent2Option<T> {
  /// An option for [value] with [label].
  const Fluent2Option(
    this.value,
    this.label, {
    this.labelWidget,
    this.icon,
    this.secondary,
    this.enabled = true,
  });

  /// The value it stands for.
  final T value;

  /// The label.
  final String label;

  /// Shown instead of [label], which still names it for a screen reader.
  final Widget? labelWidget;

  /// An icon before [label].
  final Widget? icon;

  /// A second, grey text at the end.
  final String? secondary;

  /// Whether it can be selected.
  final bool enabled;

  /// The chosen value of the phone's sheet.
  @override
  bool operator ==(Object other) =>
      other is Fluent2Option<T> && other.value == value && other.label == label;

  @override
  int get hashCode => Object.hash(value, label);
}

class _Picked<T> {
  const _Picked(this.value);

  final T value;
}

/// The size of an option's icon.
const double _optionGlyph = 20;

/// The icon that shows the field opens, its size and the space before it.
(IconData, double, double) _chevron(
  Fluent2InputSize size,
  Fluent2ThemeData t,
) => switch (size) {
  // The kits' icon at the end of a text field, 8 after the words.
  _ when fluent2OnMobile(t) => (Fluent2Icons.chevronDown, 24, Fluent2Spacing.s),
  Fluent2InputSize.small => (
    Fluent2Icons.chevronDown16,
    16,
    Fluent2Spacing.xxs,
  ),
  Fluent2InputSize.medium => (Fluent2Icons.chevronDown, 20, Fluent2Spacing.xxs),
  Fluent2InputSize.large => (
    Fluent2Icons.chevronDown,
    24,
    Fluent2Spacing.sNudge,
  ),
};

/// A field that opens a list to choose one option from: a popover, or a sheet
/// from the bottom on a phone. To type and filter the options, use
/// [Fluent2Combobox].
///
/// In a [Fluent2Form] or a [Fluent2FormSection] it is as wide as the column.
/// Elsewhere, from a window width of 600, it is as wide as its longest option,
/// between 250 and 320.
///
/// ```dart
/// Fluent2Select<String>(semanticLabel: 'Channel', prompt: 'Choose a channel', value: channel, options: const [Fluent2Option('general', 'General'), Fluent2Option('design', 'Design')], onChanged: (v) => setState(() => channel = v))
/// ```
class Fluent2Select<T> extends StatefulWidget {
  /// A select with [options], of which [value] is chosen.
  const Fluent2Select({
    required this.options,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.prompt,
    this.appearance = Fluent2InputAppearance.outline,
    this.size = Fluent2InputSize.medium,
    this.invalid = false,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// Its style, over [Fluent2ThemeData.textFieldTheme].
  ///
  /// Doesn't use `foreground`. Also uses `depth` and `shadows`.
  final Fluent2Style? style;

  /// The options, in order.
  final List<Fluent2Option<T>> options;

  /// The value of the chosen option; null shows the [prompt].
  final T? value;

  /// Called with the value of the chosen option; null disables it.
  final ValueChanged<T>? onChanged;

  /// The name for a screen reader and the title of the sheet on a phone; when
  /// null, the label of the form field around it.
  final String? semanticLabel;

  /// Shown while nothing is chosen; "Select an option" in the app's language
  /// when null.
  final String? prompt;

  /// {@macro fluent2.appearance}
  final Fluent2InputAppearance appearance;

  /// The size.
  final Fluent2InputSize size;

  /// {@macro fluent2.invalid}
  final bool invalid;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  @override
  State<Fluent2Select<T>> createState() => _Fluent2SelectState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<Fluent2Option<T>>('options', options))
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<T>?>.has('onChanged', onChanged))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('prompt', prompt, defaultValue: null))
      ..add(
        EnumProperty<Fluent2InputAppearance>(
          'appearance',
          appearance,
          defaultValue: Fluent2InputAppearance.outline,
        ),
      )
      ..add(
        EnumProperty<Fluent2InputSize>(
          'size',
          size,
          defaultValue: Fluent2InputSize.medium,
        ),
      )
      ..add(FlagProperty('invalid', value: invalid, ifTrue: 'invalid'))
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

class _Fluent2SelectState<T> extends State<Fluent2Select<T>> {
  final _portal = OverlayPortalController();
  FocusNode? _ownFocus;
  FocusNode get _focus =>
      widget.focusNode ?? (_ownFocus ??= FocusNode(debugLabel: 'dropdown'));
  List<FocusNode> _nodes = const [];

  void _fit() {
    final n = widget.options.length;
    if (_nodes.length == n) return;
    for (final node in _nodes.skip(n)) {
      node.dispose();
    }
    _nodes = [
      for (var i = 0; i < n; i++)
        i < _nodes.length ? _nodes[i] : FocusNode(debugLabel: 'option $i'),
    ];
  }

  @override
  void dispose() {
    _ownFocus?.dispose();
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  String? get _name =>
      widget.semanticLabel ?? Fluent2FieldScope.maybeOf(context)?.label;

  String get _prompt =>
      widget.prompt ?? Fluent2Localizations.of(context).selectAnOption;

  void _open() {
    if (!Fluent2Layout.popsOver(context)) {
      _sheet();
      return;
    }
    if (_portal.isShowing) {
      _close(refocus: true);
      return;
    }
    setState(_portal.show);
    _focusFirst();
  }

  // Once the list shows, focus on its chosen option, else its first in use.
  void _focusFirst() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _nodes.isEmpty) return;
      _nodes[fluent2FirstFocus(
            _enabled,
            widget.options.indexWhere((o) => o.value == widget.value),
          )]
          .requestFocus();
    });
  }

  List<bool> get _enabled => [for (final o in widget.options) o.enabled];

  // The list's keys round [list]: the arrows, Home and End, typed letters.
  Widget _keys(Widget list) => RawMenuSemantics(
    child: Fluent2ListKeys(
      nodes: _nodes,
      labels: [for (final o in widget.options) o.label],
      enabled: _enabled,
      child: list,
    ),
  );

  // Tab closes the list and goes on from the field, Shift+Tab goes back to it.
  KeyEventResult _tab(FocusNode node, KeyEvent event) {
    final keys = HardwareKeyboard.instance;
    if (event is KeyUpEvent ||
        event.logicalKey != LogicalKeyboardKey.tab ||
        !_portal.isShowing ||
        keys.isControlPressed ||
        keys.isAltPressed ||
        keys.isMetaPressed) {
      return KeyEventResult.ignored;
    }
    final back = keys.isShiftPressed;
    _close(refocus: true);
    if (!back) {
      // Once the options no longer take the focus.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focus.nextFocus();
      });
    }
    return KeyEventResult.handled;
  }

  void _close({required bool refocus}) {
    if (_portal.isShowing) setState(_portal.hide);
    if (refocus) _focus.requestFocus();
  }

  void _pick(T value) {
    _close(refocus: true);
    if (value != widget.value) widget.onChanged?.call(value);
  }

  // Whether the list shows in a sheet.
  bool _inSheet = false;

  Future<void> _sheet() async {
    if (_inSheet) return;
    setState(() => _inSheet = true);
    _focusFirst();
    // From a control in a popover (a select in a filter popover), the popover
    // stays open under it.
    final picked = await RawPopover.stayOpenWhile(
      context,
      Fluent2Sheet.show<_Picked<T>>(
        context,
        title: _name ?? _prompt,
        builder: (sheetContext) => [
          _keys(
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < widget.options.length; i++)
                  Fluent2OptionRow(
                    content: widget.options[i].labelWidget,
                    label: widget.options[i].label,
                    icon: widget.options[i].icon,
                    secondary: widget.options[i].secondary,
                    selected: widget.options[i].value == widget.value,
                    focusNode: _nodes[i],
                    onPressed: widget.options[i].enabled
                        ? () =>
                              Navigator.of(sheetContext)
                                  .pop(_Picked<T>(widget.options[i].value))
                        : null,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
    if (!mounted) return;
    setState(() => _inSheet = false);
    if (picked == null) return;
    if (picked.value != widget.value) widget.onChanged?.call(picked.value);
  }

  // The list's width for its widest option on one line: the listbox's 4
  // and its hairline each side, the row's 6 and 8, the check 16 and 6, a
  // glyph 20 and 4, the words, and a second word 8 after them.
  double _listNeed(BuildContext context, Fluent2ThemeData t) {
    var widest = 0.0;
    for (final o in widget.options) {
      final words =
          (o.icon == null ? 0 : _optionGlyph + t.spacing.xs) +
          fluent2TextWidth(context, [o.label], t.body1) +
          (o.secondary == null
              ? 0
              : t.spacing.s +
                    fluent2TextWidth(context, [o.secondary!], t.caption1));
      if (words > widest) widest = words;
    }
    return 2 * (t.spacing.xs + t.strokes.thin) +
        t.spacing.sNudge +
        16 +
        t.spacing.sNudge +
        widest +
        (widget.options.any((o) => o.secondary != null)
            ? t.spacing.m
            : t.spacing.s);
  }

  @override
  Widget build(BuildContext context) {
    _fit();
    final t = context.fluent2Theme;
    final c = t.colors;
    final live = widget.onChanged != null;
    final m = Fluent2FieldMetrics.of(widget.size, t, widget.appearance);
    final (glyph, ownGlyph, glyphGap) = _chevron(widget.size, t);
    final look = Fluent2StyleOf([widget.style, t.textFieldTheme], const {});
    final glyphSize = look.iconSize ?? ownGlyph;
    final chosen = widget.options.where((o) => o.value == widget.value);
    final selected = chosen.isEmpty ? null : chosen.first;
    // Dropdown's button: small 8 / 6, medium 12 / 10, large 18 / 12.
    final (start, end) = (m.combined, m.root);
    final type = Fluent2FieldMetrics.typeOf(
      t,
      widget.size,
    ).merge(look.textStyle);
    final open = _portal.isShowing;
    // Options with glyphs: the face keeps the list's glyph column, so its
    // words stand where the list's do and stay put as a choice fills it.
    final glyphs = widget.options.any((o) => o.icon != null);
    final glyphRoom = _optionGlyph + t.spacing.xs;
    // A route pushed over this one's: its list closes, the focus the route's.
    final covered = !(ModalRoute.isCurrentOf(context) ?? true);
    // In a form's column, the column's width; elsewhere its widest
    // option's (its list matches it, as Fluent's listbox matches its
    // button).
    final content =
        2 +
        start +
        (glyphs ? glyphRoom : 0) +
        fluent2TextWidth(context, [
          _prompt,
          for (final o in widget.options) o.label,
        ], type) +
        glyphGap +
        glyphSize +
        end;
    return fluent2FieldWidth(
      context,
      content: content,
      child: Fluent2FieldPopover(
        controller: _portal,
        // The field's width, wider only for its widest option.
        minWidth: open ? _listNeed(context, t) : 0,
        // Back to the field from its list, unless a route now covers it.
        onDismiss: () =>
            _close(refocus: !covered && _nodes.any((n) => n.hasFocus)),
        popover: (context) => Fluent2PopoverSurface(
          child: Focus(
            canRequestFocus: false,
            skipTraversal: true,
            includeSemantics: false,
            onKeyEvent: _tab,
            child: _keys(
              FocusTraversalGroup(
                policy: ReadingOrderTraversalPolicy(
                  requestFocusCallback: FocusTraversalGroup.maybeOf(context)
                      ?.requestFocusCallback,
                ),
                child: Fluent2ListboxColumn(
                  children: [
                    for (var i = 0; i < widget.options.length; i++)
                      Fluent2OptionRow(
                        content: widget.options[i].labelWidget,
                        label: widget.options[i].label,
                        icon: widget.options[i].icon,
                        secondary: widget.options[i].secondary,
                        selected: widget.options[i].value == widget.value,
                        focusNode: _nodes[i],
                        onPressed: widget.options[i].enabled
                            ? () => _pick(widget.options[i].value)
                            : null,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        child: RawTapTargetPadding(
          minSize: fluent2TapArea(Fluent2Layout.minTapTargetOf(context), look),
          child: RawSelectKeys(
            isOpen: open || _inSheet,
            onOpen: live ? _open : null,
            child: Fluent2FieldButton(
              autofocus: widget.autofocus,
              onOpen: live ? _open : null,
              // The prompt names an empty select; with a value chosen the
              // value is read, never the prompt beside it.
              semanticLabel: _name ?? (selected == null ? _prompt : ''),
              value: selected?.label,
              hint: Fluent2Localizations.of(context).opensList,
              expanded: open,
              focusNode: _focus,
              isError:
                  widget.invalid ||
                  (Fluent2FieldScope.maybeOf(context)?.invalid ?? false),
              builder: (context, focused, pressed) => Fluent2FieldFrame(
                appearance: widget.appearance,
                style: widget.style,
                focused: focused || open,
                enabled: live,
                invalid:
                    widget.invalid ||
                    (Fluent2FieldScope.maybeOf(context)?.invalid ?? false),
                pressed: pressed,
                cursor: SystemMouseCursors.click,
                minHeight: m.height,
                padding: EdgeInsetsDirectional.only(start: start, end: end),
                child: Row(
                  children: [
                    if (glyphs) ...[
                      SizedBox(
                        width: _optionGlyph,
                        child: selected?.icon == null
                            ? null
                            : fluent2IconSlot(
                                selected!.icon!,
                                size: _optionGlyph,
                                color: live
                                    ? c.neutralForeground1
                                    : c.neutralForegroundDisabled,
                              ),
                      ),
                      SizedBox(width: t.spacing.xs),
                    ],
                    Expanded(
                      child: fluent2CapCentred(
                        Text(
                          selected?.label ?? _prompt,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: type.c(
                            !live
                                ? c.neutralForegroundDisabled
                                : selected == null
                                ? fluent2PlaceholderColor(t, widget.appearance)
                                : c.neutralForeground1,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: glyphGap),
                    Icon(
                      glyph,
                      size: glyphSize,
                      color: live
                          ? c.neutralStrokeAccessible
                          : c.neutralForegroundDisabled,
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
}

/// A text field that filters its list of options while the user types. Only an
/// option can be chosen: other text is replaced by the chosen label when the
/// field loses the focus. With [onCreate] the user can also enter a value that
/// isn't in the list, such as a font size.
///
/// Set [search] to find the options elsewhere, such as on a server.
///
/// ```dart
/// Fluent2Combobox<String>(semanticLabel: 'Assignee', hintText: 'Type a name', value: owner, options: [for (final p in people) Fluent2Option(p.id, p.name)], onChanged: (v) => setState(() => owner = v))
/// ```
class Fluent2Combobox<T> extends StatefulWidget {
  /// A combo box with [options], of which [value] is chosen.
  const Fluent2Combobox({
    required this.options,
    required this.value,
    required this.onChanged,
    this.onCreate,
    this.semanticLabel,
    this.hintText,
    this.hint,
    this.appearance = Fluent2InputAppearance.outline,
    this.size = Fluent2InputSize.medium,
    this.invalid = false,
    this.empty,
    this.focusNode,
    this.autofocus = false,
    this.style,
    this.search,
    this.debounceDuration,
    super.key,
  });

  /// Its style, over [Fluent2ThemeData.textFieldTheme].
  ///
  /// Doesn't use `foreground` and `tapTargetSize`. Also uses `depth` and
  /// `shadows`.
  final Fluent2Style? style;

  /// The options, in order.
  final List<Fluent2Option<T>> options;

  /// The value of the chosen option; null leaves the field empty.
  final T? value;

  /// Called with the value of the chosen option; null disables it.
  final ValueChanged<T>? onChanged;

  /// Makes a value of a text that is no option, or returns null to refuse it:
  /// `onCreate: double.tryParse`. Null allows only the [options].
  ///
  /// It is called when the user presses Enter or leaves the field, and
  /// [onChanged] gets the value. Enter takes what was typed, unless an arrow key
  /// has gone to an option. A field that opens with such a value needs an option
  /// for it, which has its label.
  final T? Function(String text)? onCreate;

  /// The name for a screen reader; when null, the surrounding form field's
  /// label.
  final String? semanticLabel;

  /// Shown while it is empty.
  final String? hintText;

  /// Shown instead of [hintText], which still names the field for a screen
  /// reader.
  final Widget? hint;

  /// {@macro fluent2.appearance}
  final Fluent2InputAppearance appearance;

  /// The size.
  final Fluent2InputSize size;

  /// {@macro fluent2.invalid}
  final bool invalid;

  /// Shown when no option matches. When null, it is "No results" in the app's
  /// language, and with [onCreate] nothing.
  final String? empty;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  /// Finds the options for the typed text, instead of filtering [options]. The
  /// list shows "Loading" while it runs, and "Try again" when it fails.
  final FutureOr<Iterable<Fluent2Option<T>>> Function(String query)? search;

  /// How long to wait after the last key before [search] runs; null runs it on
  /// every change.
  final Duration? debounceDuration;

  @override
  State<Fluent2Combobox<T>> createState() => _Fluent2ComboboxState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<Fluent2Option<T>>('options', options))
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<T>?>.has('onChanged', onChanged))
      ..add(
        ObjectFlagProperty<T? Function(String text)?>.has('onCreate', onCreate),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(fluent2WidgetProperty('hint', hint, defaultValue: null))
      ..add(
        EnumProperty<Fluent2InputAppearance>(
          'appearance',
          appearance,
          defaultValue: Fluent2InputAppearance.outline,
        ),
      )
      ..add(
        EnumProperty<Fluent2InputSize>(
          'size',
          size,
          defaultValue: Fluent2InputSize.medium,
        ),
      )
      ..add(FlagProperty('invalid', value: invalid, ifTrue: 'invalid'))
      ..add(StringProperty('empty', empty, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        ObjectFlagProperty<
          FutureOr<Iterable<Fluent2Option<T>>> Function(String query)?
        >.has('search', search),
      )
      ..add(
        DiagnosticsProperty<Duration>(
          'debounceDuration',
          debounceDuration,
          defaultValue: null,
        ),
      );
  }
}

class _Fluent2ComboboxState<T> extends State<Fluent2Combobox<T>> {
  FocusNode? _ownFocus;
  FocusNode get _focus =>
      widget.focusNode ?? (_ownFocus ??= FocusNode(debugLabel: 'combobox'));
  final _text = TextEditingController();

  // The option last chosen, which a search may have found outside
  // [Fluent2Combobox.options].
  Fluent2Option<T>? _taken;

  Fluent2Option<T>? get _chosen {
    for (final o in widget.options) {
      if (o.value == widget.value) return o;
    }
    final taken = _taken;
    return taken != null && taken.value == widget.value ? taken : null;
  }

  @override
  void initState() {
    super.initState();
    _focus.addListener(_refresh);
    Fluent2KeysShown.addListener(_refresh);
  }

  @override
  void didUpdateWidget(Fluent2Combobox<T> old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      (old.focusNode ?? _ownFocus)?.removeListener(_refresh);
      _focus.addListener(_refresh);
    }
  }

  @override
  void dispose() {
    _focus.removeListener(_refresh);
    Fluent2KeysShown.removeListener(_refresh);
    _ownFocus?.dispose();
    _text.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  // The option of the value the app makes of [text].
  Fluent2Option<T>? _create(String text) {
    final value = widget.onCreate?.call(text);
    if (value == null) return null;
    return widget.options.where((o) => o.value == value).firstOrNull ??
        Fluent2Option(value, text);
  }

  void _take(Fluent2Option<T> o) {
    _taken = o;
    if (o.value != widget.value) widget.onChanged?.call(o.value);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final scope = Fluent2FieldScope.maybeOf(context);
    final live = widget.onChanged != null;
    final m = Fluent2FieldMetrics.of(widget.size, t, widget.appearance);
    final (glyph, ownGlyph, glyphGap) = _chevron(widget.size, t);
    final look = Fluent2StyleOf([widget.style, t.textFieldTheme], const {});
    final glyphSize = look.iconSize ?? ownGlyph;
    final type = Fluent2FieldMetrics.typeOf(
      t,
      widget.size,
    ).merge(look.textStyle);
    final (start, end) = (m.combined, m.root);
    // In a form's column, the column's width; elsewhere its widest
    // option's. Its list matches it.
    final content =
        2 +
        start +
        fluent2TextWidth(context, [
          ?widget.hintText,
          ?fluent2PlainText(widget.hint),
          for (final o in widget.options) o.label,
        ], type) +
        glyphGap +
        glyphSize +
        end;
    return fluent2FieldWidth(
      context,
      content: content,
      child: RawCombobox<Fluent2Option<T>>(
        options: widget.options,
        value: _chosen,
        onSelected: _take,
        onCreate: widget.onCreate == null ? null : _create,
        isOptionEnabled: (o) => o.enabled,
        // Fluent paints the pointer's row (a neutral fill) and the keys' (the
        // focus ring) apart, and neither looks like the chosen option, so each
        // keeps its own.
        highlightFollowsPointer: false,
        displayStringForOption: (o) => o.label,
        requireSelection: true,
        search: widget.search,
        debounceDuration: widget.debounceDuration,
        loadingBuilder: widget.search == null ? null : fluent2SearchLoading,
        errorBuilder: widget.search == null ? null : fluent2SearchFailed,
        controller: _text,
        focusNode: _focus,
        semanticLabel: widget.semanticLabel ?? scope?.label,
        // A text of the user's own isn't wrong, so nothing is said of it.
        emptyBuilder: widget.onCreate != null && widget.empty == null
            ? null
            : (context) => fluent2NoMatches(context, widget.empty),
        surfaceBuilder: fluent2OptionsSurface,
        optionBuilder: (context, o, states) => fluent2OptionRow(
          context,
          states,
          label: o.label,
          labelWidget: o.labelWidget,
          icon: o.icon,
          secondary: o.secondary,
          selected: states.contains(WidgetState.selected),
        ),
        fieldBuilder: (context, field) => Fluent2FieldFrame(
          appearance: widget.appearance,
          style: widget.style,
          focused: _focus.hasFocus,
          enabled: live,
          // ui_core's combobox keeps the field's node its own; the frame
          // makes it the frame's size, as a text field's is.
          textNode: true,
          invalid: widget.invalid || (scope?.invalid ?? false),
          minHeight: m.height,
          padding: EdgeInsetsDirectional.only(start: start, end: end),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  label: widget.semanticLabel ?? scope?.label,
                  expanded: field.isOpen,
                  child: Fluent2FieldEditor(
                    isError: widget.invalid || (scope?.invalid ?? false),
                    autofocus: widget.autofocus,
                    controller: field.controller,
                    focusNode: field.focusNode,
                    enabled: live,
                    // The keyboard's done (Enter) takes the active option;
                    // the field keeps the focus, as a select's does, and its
                    // text input (no onSubmitted: see onEditingComplete).
                    onEditingComplete: field.submit,
                    style: type.c(
                      live ? c.neutralForeground1 : c.neutralForegroundDisabled,
                    ),
                    hint: widget.hintText,
                    hintWidget: widget.hint,
                    hintStyle: type.c(
                      live
                          ? fluent2PlaceholderColor(t, widget.appearance)
                          : c.neutralForegroundDisabled,
                    ),
                  ),
                ),
              ),
              SizedBox(width: glyphGap),
              // The pointer's way to the list: the field holds the keyboard
              // and speaks for it, so the chevron is no tab stop or node.
              ExcludeFocus(
                child: ExcludeSemantics(
                  child: Fluent2Pressable(
                    semantics: false,
                    onPressed: live
                        ? () => field.isOpen
                              ? field.focusNode.unfocus()
                              : field.focusNode.requestFocus()
                        : null,
                    child: Icon(
                      glyph,
                      size: glyphSize,
                      color: live
                          ? c.neutralStrokeAccessible
                          : c.neutralForegroundDisabled,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
