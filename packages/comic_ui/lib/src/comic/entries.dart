/// Text areas, search fields, selects, checkboxes, radio buttons and segmented
/// buttons.
library;

import 'package:flutter/semantics.dart'
    show SemanticsRole, SemanticsValidationResult;
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show kTouchSlop;
import 'package:ui_core/ui_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'parts/field_icon.dart';
import 'parts/reach.dart';
import 'parts/track.dart';

import 'controls.dart';
import 'rows.dart' show ComicFormField;
import 'component_themes.dart';
import 'tell.dart';
import 'styled.dart';
import 'localizations.dart';
import 'press.dart';
import 'raised.dart';
import 'theme.dart';
import 'overhang.dart';
import 'parts/field_error.dart';
import 'parts/value_error.dart';
import 'parts/cap_label.dart';
import 'parts/style_guard.dart';
import 'knobs.dart' show ComicSpace;
import 'parts/field_label.dart';
import 'parts/corners.dart';
import 'parts/content.dart';
import 'parts/glyph_box.dart';
import 'parts/glyph.dart';
import 'parts/menu_open.dart';

/// A field for several lines of text, which grows from [minLines] as they are
/// typed.
///
/// ```dart
/// ComicTextArea(labelText: 'Notes', onChanged: save)
/// ```
class ComicTextArea extends StatelessWidget {
  /// A text area.
  const ComicTextArea({
    super.key,
    this.style,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.controller,
    this.initialValue,
    this.onChanged,
    this.enabled = true,
    this.maxLines = 4,
    this.minLines,
    this.focusNode,
    this.autofocus = false,
  }) : assert(maxLines > 0, 'a field shows at least one line'),
       assert(
         minLines == null || (minLines > 0 && minLines <= maxLines),
         'minLines is at least one and no more than maxLines',
       );

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// The text at the start, when there is no [controller].
  final String? initialValue;

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// Whether it can be used.
  final bool enabled;

  /// The most lines it shows before it scrolls.
  final int maxLines;

  /// The fewest lines it shows; [maxLines] when null.
  final int? minLines;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// {@macro comic.style}
  ///
  /// Also uses `iconSize`.
  final ComicStyle? style;
  @override
  Widget build(BuildContext context) => ComicTextField(
    style: style,
    labelText: labelText,
    hintText: hintText,
    helperText: helperText,
    errorText: errorText,
    controller: controller,
    initialValue: initialValue,
    onChanged: onChanged,
    enabled: enabled,
    maxLines: maxLines,
    minLines: minLines,
    focusNode: focusNode,
    autofocus: autofocus,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(StringProperty('initialValue', initialValue, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextEditingController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(
        FlagProperty(
          'enabled',
          value: enabled,
          ifFalse: 'enabled: false',
          defaultValue: true,
        ),
      )
      ..add(IntProperty('maxLines', maxLines, defaultValue: 4))
      ..add(IntProperty('minLines', minLines, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      )
      ..add(
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}

/// A search field, with a button that clears it once it has text.
///
/// ```dart
/// ComicSearchField(hintText: 'Search issues', onChanged: search)
/// ```
class ComicSearchField extends StatefulWidget {
  /// A search field.
  const ComicSearchField({
    super.key,
    this.style,
    required this.hintText,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.clearLabel,
    this.name,
    this.enabled = true,
    this.focusNode,
    this.autofocus = false,
    this.onEditingComplete,
    this.decorate,
  });

  /// Shown while it is empty.
  final String hintText;

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user presses Enter, or the button for search
  /// on an on-screen keyboard.
  final ValueChanged<String>? onSubmitted;

  /// The clear button's name for a screen reader; one in the app's language
  /// when null.
  final String? clearLabel;

  /// The name for a screen reader, when [hintText] doesn't say enough.
  final String? name;

  /// Whether it can be used.
  final bool enabled;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Called when the user presses Enter, before [onSubmitted]. With it, the
  /// field keeps the focus.
  final VoidCallback? onEditingComplete;

  /// Puts a widget of yours around the text input.
  final Widget Function(Widget input)? decorate;

  /// {@macro comic.style}
  ///
  /// Also uses `iconSize`.
  final ComicStyle? style;
  @override
  State<ComicSearchField> createState() => _ComicSearchFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('hintText', hintText))
      ..add(
        DiagnosticsProperty<TextEditingController>(
          'controller',
          controller,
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
      ..add(StringProperty('clearLabel', clearLabel, defaultValue: null))
      ..add(StringProperty('name', name, defaultValue: null))
      ..add(
        FlagProperty(
          'enabled',
          value: enabled,
          ifFalse: 'enabled: false',
          defaultValue: true,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      )
      ..add(
        ObjectFlagProperty<VoidCallback>.has(
          'onEditingComplete',
          onEditingComplete,
        ),
      )
      ..add(
        ObjectFlagProperty<Widget Function(Widget input)>.has(
          'decorate',
          decorate,
        ),
      )
      ..add(
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}

class _ComicSearchFieldState extends State<ComicSearchField> {
  final _focus = FocusNode();
  TextEditingController? _owned;
  TextEditingController get _controller =>
      widget.controller ?? (_owned ??= TextEditingController());
  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _controller.addListener(_changed);
  }

  @override
  void didUpdateWidget(covariant ComicSearchField old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      (old.controller ?? _owned)?.removeListener(_changed);
      _controller.addListener(_changed);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_changed);
    _owned?.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RawEscapeClears(
    child: ComicTextField(
      style: widget.style,
      controller: _controller,
      focusNode: widget.focusNode ?? _focus,
      labelText: widget.name,
      showLabel: false,
      nameOnly: true,
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      onEditingComplete: widget.onEditingComplete,
      decorate: widget.decorate,
      hintText: widget.hintText,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      textInputAction: TextInputAction.search,
      leading: const ComicGlyph(RawGlyph.search),
      trailing: _controller.text.isEmpty
          ? null
          : ComicIconButton(
              const ComicGlyph(RawGlyph.clear),
              style: comicInFieldIcon,
              semanticLabel:
                  widget.clearLabel ??
                  RawWidgetsLocalizations.of(context).clearButtonTooltip,
              onPressed: !widget.enabled
                  ? null
                  : () {
                      _controller.clear();
                      widget.onChanged?.call('');
                      (widget.focusNode ?? _focus).requestFocus();
                    },
            ),
    ),
  );
}

/// An option of a [ComicSelect].
@immutable
class ComicSelectOption<T> {
  /// An option with [value] and [label].
  const ComicSelectOption(
    this.value,
    this.label, {
    this.labelWidget,
    this.enabled = true,
  });

  /// The label as a widget, shown in place of [label]. A screen reader still
  /// reads [label].
  final Widget? labelWidget;

  /// Its value.
  final T value;

  /// The label.
  final String label;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A field that opens a list of options, of which one can be chosen.
///
/// ```dart
/// ComicSelect<String>(labelText: 'Format', options: const [ComicSelectOption('print', 'Print')], value: 'print', onChanged: change)
/// ```
class ComicSelect<T> extends StatelessWidget {
  /// A field with [options].
  const ComicSelect({
    super.key,
    this.style,
    required this.options,
    this.value,
    this.onChanged,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.focusNode,
    this.autofocus = false,
  });

  /// The options, in order.
  final List<ComicSelectOption<T>> options;

  /// The selected value; null for none.
  final T? value;

  /// Called with the new value; null disables it.
  final ValueChanged<T>? onChanged;

  /// The label above it.
  final String? labelText;

  /// Shown while nothing is selected; "Choose" in the app's language when null.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// {@macro comic.style}
  ///
  /// Also uses `iconColor`, `overlayColor`, `iconSize` and `tapTargetSize`.
  final ComicStyle? style;

  /// {@macro comic.focusNode}
  final FocusNode? focusNode;

  /// {@macro comic.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final matches = options.where((option) => option.value == value);
    final text = matches.isEmpty
        ? hintText ?? ComicLocalizations.of(context).choose
        : matches.first.label;
    final t = ComicTheme.of(context);
    // The field takes its column's width, as a text field does; its list matches the field.
    return comicDropdownWidth(
      context,
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ComicMenuAnchor<T>(
            matchAnchorWidth: true,
            items: [
              for (final option in options)
                ComicMenuItem(
                  option.value,
                  option.label,
                  labelWidget: option.labelWidget,
                  selected: option.value == value,
                  enabled: option.enabled,
                ),
            ],
            onSelected: onChanged,
            // The field draws the label and speaks it as its name.
            // In error, the field's rim in the danger tone, as a text field's.
            builder: (context, open) => comicFieldTrouble(
              error: errorText != null || comicFieldInError(context),
              child: RawSelectKeys(
                isOpen: ComicMenuOpen.of(context) ?? false,
                onOpen: onChanged == null ? null : open,
                child: ComicSelectField(
                  focusNode: focusNode,
                  autofocus: autofocus,
                  style: style,
                  labelText: labelText,
                  value: text,
                  onPressed: onChanged == null ? null : open,
                ),
              ),
            ),
          ),
          if (errorText != null || helperText != null) ...[
            const SizedBox(height: ComicSpace.close),
            Semantics(
              liveRegion: errorText != null,
              child: Text(
                errorText ?? helperText!,
                // The error in the danger tone, as a text field prints it.
                style: errorText == null
                    ? t.type.small
                    : t.type.small.copyWith(color: t.colors.tones.danger),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<ComicSelectOption<T>>('options', options))
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      );
  }
}

/// A checkbox with a label, which can be pressed too, and an optional [note]
/// below the label.
///
/// ```dart
/// ComicCheckRow(label: Text('Keep a copy'), value: true, onChanged: change)
/// ```
class ComicCheckRow extends StatelessWidget {
  /// A checkbox with [label].
  const ComicCheckRow({
    super.key,
    this.style,
    required this.label,
    required this.value,
    this.onChanged,
    this.focusNode,
    this.isError = false,
    this.note,
    this.autofocus = false,
  });

  /// The label.
  final Widget label;

  /// A quieter text below the label.
  final Widget? note;

  /// Whether it is checked.
  final bool value;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it has an error.
  final bool isError;

  /// Called with the new value; null disables it.
  final ValueChanged<bool>? onChanged;

  /// {@macro comic.style}
  ///
  /// Doesn't use `textStyle`. Also uses `overlayColor` and `tapTargetSize`.
  final ComicStyle? style;

  /// {@macro comic.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final look = comicStyleOf([
      style,
      ComicTheme.of(context).components.checkboxStyle,
    ], const {});
    return ComicPressable(
      autofocus: autofocus,
      semanticLabel: comicTextOf(label),
      checked: value,
      hint: comicTextOf(note),
      focusNode: focusNode,
      error: isError,
      button: false,
      onPressed: onChanged == null ? null : () => onChanged!(!value),
      overlay: look.overlayColor,
      builder: (context, states) => Padding(
        padding:
            look.padding(Directionality.of(context)) ??
            const EdgeInsets.symmetric(vertical: ComicSpace.close),
        child: Row(
          children: [
            ExcludeFocus(
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: ComicRowMark(
                    child: ComicCheckbox(
                      semanticLabel: (comicTextOf(label) ?? ''),
                      isError: isError,
                      style: comicMarkStyle(look.at(states)),
                      value: value,
                      onChanged: onChanged == null ? null : (_) {},
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: ComicSpace.near),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  comicText(label, ComicTheme.of(context).type.title),
                  if (note != null)
                    comicText(note!, ComicTheme.of(context).type.small),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(DiagnosticsProperty<Widget>('note', note, defaultValue: null))
      ..add(
        FlagProperty(
          'value',
          value: value,
          ifTrue: 'value',
          ifFalse: 'value: false',
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'isError',
          value: isError,
          ifTrue: 'isError',
          defaultValue: false,
        ),
      )
      ..add(ObjectFlagProperty<ValueChanged<bool>>.has('onChanged', onChanged))
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      );
  }
}

/// A question with several checkboxes.
///
/// With [selectAllLabel], a checkbox above them checks all of them.
///
/// ```dart
/// ComicCheckboxGroup<String>(label: const Text('Pull list'), options: const ['Monthly', 'Annuals'], labelOf: (v) => v, value: pulls, onChanged: (next) => setState(() => pulls = next))
/// ```
class ComicCheckboxGroup<T> extends StatelessWidget {
  /// A group with a checkbox for each of [options].
  const ComicCheckboxGroup({
    super.key,
    required this.label,
    required this.options,
    required this.labelOf,
    this.value,
    this.initialValue = const {},
    this.onChanged,
    this.isEnabled,
    this.helperText,
    this.errorText,
    this.required = false,
    this.selectAllLabel,
    this.direction = Axis.vertical,
    this.style,
  });

  /// {@macro comic.label}
  final Widget label;

  /// The options, in order.
  final List<T> options;

  /// The label of an option.
  final String Function(T value) labelOf;

  /// The checked options.
  final Set<T>? value;

  /// The options checked at first, when [value] is null.
  final Set<T> initialValue;

  /// Called with the checked options; null disables all of them.
  final ValueChanged<Set<T>>? onChanged;

  /// Whether an option can be changed; all can when null. The checkbox for all
  /// leaves the others as they are.
  final bool Function(T value)? isEnabled;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// Whether at least one must be checked. The label then has a mark.
  final bool required;

  /// The label of a checkbox above the options that checks all of them; null
  /// shows none.
  final String? selectAllLabel;

  /// Whether the options are below each other or side by side.
  final Axis direction;

  /// {@macro comic.style}
  ///
  /// Doesn't use `textStyle`. Also uses `overlayColor` and `tapTargetSize`.
  final ComicStyle? style;

  @override
  Widget build(BuildContext context) {
    return ComicFormField(
      label,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: onChanged != null,
      group: true,
      // The field names the group: its own node, with the error (else the
      // help) as its hint; each box keeps its node inside it.
      child: RawCheckboxGroup<T>(
        options: options,
        value: value,
        initialValue: initialValue,
        onChanged: onChanged,
        isEnabled: isEnabled,
        builder: (context, group) {
          final rows = [
            for (final item in group.items)
              _GroupCheckRow(
                key: ObjectKey(item.value),
                label: labelOf(item.value),
                value: item.checked,
                onChanged: item.onChanged,
                style: style,
              ),
          ];
          final list = direction == Axis.vertical
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: rows,
                )
              : Wrap(spacing: ComicSpace.gap, children: rows);
          final all = selectAllLabel;
          if (all == null) return list;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _GroupCheckRow(
                label: all,
                value: group.allChecked,
                onChanged: group.onAllChanged,
                style: style,
              ),
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: ComicSpace.gap,
                ),
                child: list,
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(IterableProperty<T>('options', options))
      ..add(
        ObjectFlagProperty<String Function(T value)>.has('labelOf', labelOf),
      )
      ..add(IterableProperty<T>('value', value, defaultValue: null))
      ..add(
        IterableProperty<T>(
          'initialValue',
          initialValue,
          defaultValue: const {},
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>?>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<bool Function(T value)?>.has('isEnabled', isEnabled),
      )
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        FlagProperty(
          'required',
          value: required,
          ifTrue: 'required',
          defaultValue: false,
        ),
      )
      ..add(
        StringProperty('selectAllLabel', selectAllLabel, defaultValue: null),
      )
      ..add(
        EnumProperty<Axis>('direction', direction, defaultValue: Axis.vertical),
      )
      ..add(
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}

// One row of a ComicCheckboxGroup: a ComicCheckRow that can be mixed, the
// box beside its words, the whole row one checkbox.
class _GroupCheckRow extends StatelessWidget {
  const _GroupCheckRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.style,
  });

  final String label;
  final bool? value;
  final ValueChanged<bool>? onChanged;
  final ComicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final look = comicStyleOf([style, t.components.checkboxStyle], const {});
    final wrong = comicFieldInError(context);
    final change = onChanged;
    // The row's lit plate hugs the box and the words with equal room on
    // every side and bleeds past the keyline by it, the box on the line.
    final pad =
        look.padding(Directionality.of(context)) ??
        const EdgeInsets.all(ComicSpace.close);
    final ltr = Directionality.of(context) == TextDirection.ltr;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      child: ComicOverhang(
        start: ltr ? pad.left : pad.right,
        end: ltr ? pad.right : pad.left,
        child: ComicPressable(
          semanticLabel: label,
          checked: value ?? false,
          mixed: value == null,
          error: wrong,
          button: false,
          // Mixed goes to checked.
          onPressed: change == null ? null : () => change(value != true),
          overlay: look.overlayColor,
          builder: (context, states) => Padding(
            padding: pad,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ExcludeFocus(
                  child: IgnorePointer(
                    child: ExcludeSemantics(
                      child: ComicRowMark(
                        child: ComicCheckbox(
                          semanticLabel: label,
                          isError: wrong,
                          style: comicMarkStyle(look.at(states)),
                          value: value,
                          tristate: true,
                          onChanged: change == null ? null : (_) {},
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: ComicSpace.near),
                Flexible(child: Text(label, style: t.type.title)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// An option of a [ComicRadioGroup].
///
/// ```dart
/// ComicRadio('print', 'Print', note: 'Posted each month')
/// ```
@immutable
class ComicRadio<T> {
  /// An option with [value] and [label].
  const ComicRadio(
    this.value,
    this.label, {
    this.noteWidget,
    this.labelWidget,
    this.note,
    this.leading,
    this.enabled = true,
  });

  /// The note as a widget, shown in place of [note].
  final Widget? noteWidget;

  /// The label as a widget, shown in place of [label]. A screen reader still
  /// reads [label].
  final Widget? labelWidget;

  /// The value it stands for.
  final T value;

  /// The label.
  final String label;

  /// A quieter text below the label, which a screen reader reads as a hint.
  final String? note;

  /// Something before the label, such as a few colours. A screen reader doesn't
  /// read it.
  final Widget? leading;

  /// Whether it can be selected.
  final bool enabled;
}

/// Radio buttons with labels, of which one can be chosen.
///
/// Tab goes to the chosen one, and the arrow keys choose another.
///
/// ```dart
/// ComicRadioGroup<String>(labelText: 'Format', options: const [ComicRadio('print', 'Print'), ComicRadio('digital', 'Digital')], groupValue: 'print', onChanged: change)
/// ```
class ComicRadioGroup<T> extends StatefulWidget {
  /// A group with a radio button for each of [options].
  const ComicRadioGroup({
    super.key,
    this.style,
    required this.labelText,
    required this.options,
    this.groupValue,
    this.onChanged,
    this.errorText,
  });

  /// The label.
  final String labelText;

  /// The options, in order.
  final List<ComicRadio<T>> options;

  /// The selected option; null for none.
  final T? groupValue;

  /// Called with the new value; null disables all of them.
  final ValueChanged<T>? onChanged;

  /// The error text below the options; null when there is no error.
  final String? errorText;

  /// {@macro comic.style}
  ///
  /// Its sizes are those of a radio button, not of the group. Also uses
  /// `overlayColor` and `tapTargetSize`.
  final ComicStyle? style;
  @override
  State<ComicRadioGroup<T>> createState() => _ComicRadioGroupState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('errorText', errorText, defaultValue: null));
    properties
      ..add(StringProperty('labelText', labelText))
      ..add(IterableProperty<ComicRadio<T>>('options', options))
      ..add(
        DiagnosticsProperty<T>('groupValue', groupValue, defaultValue: null),
      )
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged))
      ..add(
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}

class _ComicRadioGroupState<T> extends State<ComicRadioGroup<T>> {
  // A node for each option, made here: the arrows and a press move the keys' focus onto the option chosen.
  final Map<T, FocusNode> _nodes = {};
  // The option under the pointer: Flutter's RawRadio shows hover only while the highlight mode is traditional, and a
  // Comic option shows it whatever the mode, as its pressable did.
  T? _over;
  // Whether the focused option shows its focus: Flutter's RawRadio shows it whenever the highlight mode is
  // traditional, after a mouse click too; ui_core's word hides it after a pointer's press, as a pressable's.
  // Made with the group, not at its first focus: it hears which input came last from then on, the key that brings the
  // focus too. Made at the first focus, it missed that key, and after a pointer's press the first option the keys
  // reached did not pop.
  late final RawFocusShown _focus;

  @override
  void initState() {
    super.initState();
    _focus = RawFocusShown((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    for (final node in _nodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  FocusNode _node(T value) {
    if (_nodes[value] case final node?) return node;
    return _nodes[value] = FocusNode()..addListener(_focusMoved);
  }

  void _focusMoved() =>
      _focus.onFocusChange(_nodes.values.any((node) => node.hasFocus));

  void _choose(T? value) {
    final onChanged = widget.onChanged;
    if (onChanged == null || value == null || value == widget.groupValue) {
      return;
    }
    HapticFeedback.selectionClick();
    _nodes[value]?.requestFocus();
    onChanged(value);
  }

  void _hover(T value, bool over) {
    if (over) {
      if (_over != value) setState(() => _over = value);
    } else if (_over == value) {
      setState(() => _over = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final options = {for (final option in widget.options) option.value};
    assert(
      options.length == widget.options.length,
      'Radio values must be distinct.',
    );
    for (final value in _nodes.keys.toSet().difference(options)) {
      _nodes.remove(value)!.dispose();
    }
    final takes = widget.onChanged != null;
    final overlay = comicStyleOf([
      widget.style,
      t.components.radioStyle,
    ], const {}).overlayColor;
    // Its size slots size each ring, not the group. Its error under it, each
    // option keeping its own node.
    return comicErrorField(
      errorText: widget.errorText,
      enabled: widget.onChanged != null,
      mergeSemantics: false,
      child: RadioGroup<T>(
        groupValue: widget.groupValue,
        // RadioGroup takes no null: a group that takes no choice gives a no-op and turns each option off.
        onChanged: _choose,
        child: RawRadioGroupTraversal<T>(
          child: Semantics(
            label: widget.labelText,
            // Under the group, where each option finds it.
            child: Builder(
              builder: (context) {
                final registry = RadioGroup.maybeOf<T>(context);
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ExcludeSemantics(
                      child: Text(widget.labelText, style: t.type.title),
                    ),
                    for (final o in widget.options)
                      // The row's side room stands outward, its wash and its pop on the column's edge.
                      ComicOutward(
                        key: ObjectKey(o.value),
                        margin: const EdgeInsets.symmetric(
                          horizontal: ComicSpace.tight,
                        ),
                        child: _option(
                          t,
                          registry,
                          o,
                          takes && o.enabled,
                          overlay,
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _option(
    ComicThemeData t,
    RadioGroupRegistry<T>? registry,
    ComicRadio<T> o,
    bool enabled,
    WidgetStateProperty<Color?>? overlay,
  ) => MergeSemantics(
    child: RawRadio<T>(
      value: o.value,
      mouseCursor: WidgetStateMouseCursor.clickable,
      toggleable: false,
      focusNode: _node(o.value),
      autofocus: false,
      groupRegistry: registry,
      enabled: enabled,
      builder: (context, radio) => Semantics(
        label: o.label,
        hint: o.note ?? comicTextOf(o.noteWidget),
        // An option of a group in error says it is invalid.
        validationResult: comicFieldInError(context)
            ? SemanticsValidationResult.invalid
            : SemanticsValidationResult.none,
        child: ExcludeSemantics(
          child: MouseRegion(
            onEnter: (_) => _hover(o.value, true),
            onExit: (_) => _hover(o.value, false),
            // A tap puts the focus on the option, the chosen one too, so the arrows go on from it.
            child: _TapFocus(
              node: _nodes[o.value]!,
              enabled: enabled,
              // The whole row takes the press, its gaps too, as the pressable's did.
              child: MetaData(
                behavior: HitTestBehavior.opaque,
                child: ComicPressMarks(
                  states: {
                    // The keys' pop shows after a key only, as a pressable's does.
                    for (final s in radio.states)
                      if (s != WidgetState.focused || _focus.value) s,
                    if (_over == o.value && enabled) WidgetState.hovered,
                    if (radio.downPosition != null) WidgetState.pressed,
                    if (comicFieldInError(context)) WidgetState.error,
                  },
                  holds: enabled,
                  live: enabled,
                  overlay: overlay,
                  builder: (context, states) {
                    final look = comicStyleOf([
                      widget.style,
                      t.components.radioStyle,
                    ], states);
                    return Padding(
                      padding:
                          look.padding(Directionality.of(context)) ??
                          const EdgeInsets.symmetric(
                            vertical: 10,
                            horizontal: 4,
                          ),
                      child: Row(
                        children: [
                          // An empty ring on the ground; chosen, the same ring holds a dot in the ring's own ink, so
                          // the chosen one is the one with something in it, in light and dark mode.
                          AnimatedComicShape(
                            shape: comicShapeOr(
                              look,
                              const CircleBorder(),
                              t,
                              RawCorner.full,
                            ),
                            builder: (context, shape) {
                              final rim = comicBorderSide(
                                t,
                                look,
                                comicFieldInError(context)
                                    ? t.colors.tones.danger
                                    : t.colors.darkModeLine,
                              );
                              final outline =
                                  shape ?? const RoundedRectangleBorder();
                              return Container(
                                width: comicSideOf(look, 24, vertical: false),
                                height: comicSideOf(look, 24, vertical: true),
                                decoration: ShapeDecoration(
                                  color:
                                      look.backgroundColor ??
                                      const Color(0x00000000),
                                  shape: outline.copyWith(side: rim),
                                ),
                                child: o.value == widget.groupValue
                                    ? Padding(
                                        // The dot is the ring moved in: concentric, 3 px of ground between them.
                                        padding: EdgeInsets.all(rim.width + 3),
                                        child: ComicStateDecoration(
                                          decoration: ShapeDecoration(
                                            color:
                                                look.foregroundColor ??
                                                rim.color,
                                            shape: comicInsetShape(
                                              outline,
                                              rim.width + 3,
                                            ),
                                          ),
                                        ),
                                      )
                                    : null,
                              );
                            },
                          ),
                          const SizedBox(width: ComicSpace.close),
                          if (o.leading case final leading?) ...[
                            leading,
                            const SizedBox(width: ComicSpace.close),
                          ],
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                comicText(
                                  o.labelWidget ?? Text(o.label),
                                  t.type.body
                                      .merge(look.textStyle)
                                      .copyWith(color: look.foregroundColor),
                                ),
                                if (o.noteWidget ??
                                        (o.note == null ? null : Text(o.note!))
                                    case final note?)
                                  comicText(note, t.type.small),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Gives [node] the focus when [child] is tapped.
class _TapFocus extends StatefulWidget {
  const _TapFocus({
    required this.node,
    required this.enabled,
    required this.child,
  });

  final FocusNode node;
  final bool enabled;
  final Widget child;

  @override
  State<_TapFocus> createState() => _TapFocusState();
}

class _TapFocusState extends State<_TapFocus> {
  int? _pointer;
  Offset _down = Offset.zero;

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (event) {
      _pointer = event.pointer;
      _down = event.position;
    },
    onPointerUp: (event) {
      if (event.pointer != _pointer) return;
      _pointer = null;
      if (widget.enabled && (event.position - _down).distance <= kTouchSlop) {
        widget.node.requestFocus();
      }
    },
    onPointerCancel: (event) => _pointer = null,
    child: widget.child,
  );
}

/// An option of a [ComicSegmentedButton].
@immutable
class ComicButtonSegment<T> {
  /// An option with [value] and [label].
  const ComicButtonSegment(
    this.value,
    this.label, {
    this.labelWidget,
    this.icon,
    this.name,
  });

  /// The label as a widget, shown in place of [label]. A screen reader still
  /// reads [label].
  final Widget? labelWidget;

  /// Its value.
  final T value;

  /// The label.
  final String label;

  /// An icon before the label.
  final Widget? icon;

  /// The name for a screen reader; [label] when null.
  final String? name;
}

/// One choice of a few, side by side: a thumb slides to the chosen one.
///
/// It is one Tab stop; the arrow keys choose. It is as wide as its labels, or
/// as its row with [expandedInsets]. Labels that don't fit side by side go
/// below each other.
///
/// ```dart
/// ComicSegmentedButton<String>(semanticLabel: 'View', segments: const [ComicButtonSegment('all', 'All'), ComicButtonSegment('saved', 'Saved')], value: 'all', onChanged: change)
/// ```
class ComicSegmentedButton<T> extends StatefulWidget {
  /// Buttons for [segments], of which the one for [value] is chosen.
  const ComicSegmentedButton({
    super.key,
    this.style,
    this.semanticLabel,
    required this.segments,
    this.value,
    this.onChanged,
    this.rowSegmentWidth = 104,
    this.expandedInsets,
  });

  /// The name for a screen reader. Leave it null in a [ComicFormField], whose
  /// label names it.
  final String? semanticLabel;

  /// The buttons, in order.
  final List<ComicButtonSegment<T>> segments;

  /// The chosen value.
  final T? value;

  /// Called with the value the user chose; null disables it.
  final ValueChanged<T>? onChanged;

  /// The width of a button in a row, where there is no width to fill.
  final double rowSegmentWidth;

  /// The space at the sides when it fills its row, often [EdgeInsets.zero];
  /// when null, it is as wide as its labels.
  final EdgeInsetsGeometry? expandedInsets;

  /// {@macro comic.style}
  ///
  /// Also uses `iconColor`, `overlayColor` and `iconSize`.
  final ComicStyle? style;
  @override
  State<ComicSegmentedButton<T>> createState() => _ComicSegmentedState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(IterableProperty<ComicButtonSegment<T>>('segments', segments))
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged))
      ..add(
        DoubleProperty('rowSegmentWidth', rowSegmentWidth, defaultValue: 104),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'expandedInsets',
          expandedInsets,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}

class _ComicSegmentedState<T> extends State<ComicSegmentedButton<T>> {
  final List<FocusNode> _nodes = [];
  void _sync() {
    while (_nodes.length < widget.segments.length) {
      _nodes.add(FocusNode());
    }
    while (_nodes.length > widget.segments.length) {
      _nodes.removeLast().dispose();
    }
  }

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(ComicSegmentedButton<T> old) {
    super.didUpdateWidget(old);
    _sync();
  }

  @override
  void dispose() {
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  KeyEventResult _keys(int index, KeyEvent event) {
    if ((event is! KeyDownEvent && event is! KeyRepeatEvent) ||
        widget.onChanged == null ||
        _nodes.isEmpty) {
      return KeyEventResult.ignored;
    }
    final rtl = Directionality.of(context) == TextDirection.rtl,
        key = event.logicalKey;
    final next = key == LogicalKeyboardKey.home
        ? 0
        : key == LogicalKeyboardKey.end
        ? _nodes.length - 1
        : key == LogicalKeyboardKey.arrowDown
        ? (index + 1) % _nodes.length
        : key == LogicalKeyboardKey.arrowUp
        ? (index + _nodes.length - 1) % _nodes.length
        : key == LogicalKeyboardKey.arrowRight
        ? (index + (rtl ? -1 : 1)) % _nodes.length
        : key == LogicalKeyboardKey.arrowLeft
        ? (index + (rtl ? 1 : -1)) % _nodes.length
        : null;
    if (next == null) return KeyEventResult.ignored;
    _nodes[next].requestFocus();
    if (widget.segments[next].value != widget.value) {
      widget.onChanged!(widget.segments[next].value);
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final selected = widget.segments.indexWhere(
      (segment) => segment.value == widget.value,
    );
    for (var i = 0; i < _nodes.length; i++) {
      _nodes[i].skipTraversal = i != (selected < 0 ? 0 : selected);
    }
    final t = ComicTheme.of(context), c = t.colors;
    final layers = [widget.style, t.components.segmentedButtonStyle];
    final track = comicStyleOf(layers, {
      if (widget.onChanged == null) WidgetState.disabled,
    });
    final rim = comicBorderSide(t, track, c.darkModeLine);
    // One trough at a field's height and rim, the segments side by side in it with no dividers, one width each; the
    // chosen one is a thumb, the trough's own outline moved in by its rim and 4 px, and it slides.
    final shape = comicPartShape(t, track, RawCorner.extraSmall);
    // A column of segments keeps the corner of one row. Growing a stadium
    // to the height of the whole column would cut into the first and last labels.
    final outer = shape is StadiumBorder
        ? RoundedRectangleBorder(
            side: shape.side,
            borderRadius: BorderRadius.circular(
              ComicTrack.fieldHeight(context) / 2,
            ),
          )
        : shape;
    final inner = ComicTrack.cellShape(outer, rim);
    final lit = comicStyleOf(layers, const {WidgetState.selected});
    final expanded = widget.expandedInsets;
    Widget trough = Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: ComicTrack(
        shape: outer,
        side: rim,
        fill: track.backgroundColor ?? (c.dark ? c.card : c.control),
        thumb: lit.backgroundColor ?? c.caption,
        selectedIndex: selected < 0 ? null : selected,
        cellWidth: widget.rowSegmentWidth,
        stackWhenNarrow: true,
        expand: expanded != null,
        cells: [
          for (var i = 0; i < widget.segments.length; i++)
            _segment(context, t, layers, inner, i),
        ],
      ),
    );
    if (expanded != null) trough = Padding(padding: expanded, child: trough);
    return comicSized(
      track,
      Semantics(
        label: ComicFieldLabel.unsaid(
          context,
          widget.semanticLabel,
          group: true,
        ),
        container: true,
        explicitChildNodes: true,
        role: SemanticsRole.radioGroup,
        child: RawArrowKeyControl(child: trough),
      ),
    );
  }

  Widget _segment(
    BuildContext context,
    ComicThemeData t,
    List<ComicStyle?> layers,
    OutlinedBorder inner,
    int i,
  ) {
    final c = t.colors;
    final segment = widget.segments[i];
    final chosen = segment.value == widget.value;
    return ComicPressable(
      semanticLabel: segment.name ?? segment.label,
      // One choice of several: a radio in its group, checked or not, as
      // ui_core's RawSegmentedButton reads with one choice.
      button: false,
      checked: chosen,
      inGroup: true,
      focusNode: _nodes[i],
      keys: (_, event) => _keys(i, event),
      tint: false,
      ring: false,
      sink: false,
      onPressed: widget.onChanged == null
          ? null
          : () {
              _nodes[i].requestFocus();
              if (segment.value != widget.value) {
                widget.onChanged!(segment.value);
              }
            },
      builder: (context, states) {
        final look = comicStyleOf(layers, states);
        final ink =
            look.foregroundColor ??
            (ComicTrack.hasThumb(context, i)
                ? c.onCaption
                : c.dark
                ? c.text
                : c.onPaper);
        return ComicTrackCell(
          // A mouse lays nothing under a name; a press does.
          states: states.difference({WidgetState.hovered}),
          shape: inner,
          wrap: true,
          leastPadding: ComicSpace.close,
          overlay: look.overlayColor?.resolve(states),
          padding:
              look.padding(Directionality.of(context)) ??
              const EdgeInsets.symmetric(horizontal: ComicSpace.gap),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (segment.icon != null) ...[
                ComicGlyphBox(
                  segment.icon!,
                  size: look.iconSize ?? 18,
                  color: look.iconColor ?? ink,
                  applyTextScaling: true,
                ),
                const SizedBox(width: ComicSpace.close),
              ],
              Flexible(
                child: ComicCapLabel(
                  child: comicText(
                    segment.labelWidget ?? Text(segment.label),
                    t.type.title.merge(look.textStyle).copyWith(color: ink),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// A file in a [ComicFileUpload].
@immutable
class ComicDroppedFile {
  /// A file called [name].
  const ComicDroppedFile(this.name, {this.size, this.progress, this.error})
    : assert(
        progress == null || (progress >= 0 && progress <= 1),
        'progress runs from 0 to 1',
      );

  /// The name.
  final String name;

  /// The size as a text, such as "2.4 MB".
  final String? size;

  /// How much of it is uploaded, from 0 to 1; null shows no bar.
  final double? progress;

  /// The error text; null when there is no error.
  final String? error;
}

/// A place to drop files or to press and choose them, with a list of [files]
/// below.
///
/// It opens no file picker and takes no files from outside the app by itself.
/// Open the picker in [onChoose]; for a drop, use a package and set [dragging].
///
/// ```dart
/// ComicFileUpload(labelText: 'Cover art', files: files, onChoose: pick, onRemove: remove)
/// ```
class ComicFileUpload extends StatefulWidget {
  /// A place for files, with [labelText] above it.
  const ComicFileUpload({
    super.key,
    this.style,
    required this.labelText,
    this.hintText,
    this.files = const [],
    this.onChoose,
    this.onDrop,
    this.onRemove,
    this.errorText,
    this.dragging = false,
  });

  /// Its style, over [ComicComponentThemes.fileUploadStyle].
  final ComicStyle? style;

  /// The label above it.
  final String labelText;

  /// A quieter text in it, such as "PNG or JPG, up to 10 MB".
  final String? hintText;

  /// The chosen files.
  final List<ComicDroppedFile> files;

  /// Called when the button is pressed, to open your file picker; null disables
  /// it.
  final VoidCallback? onChoose;

  /// Called with the data of a [Draggable] that is dropped on it; null takes
  /// none.
  final ValueChanged<Object>? onDrop;

  /// Called with the index of a file when its remove button is pressed; null
  /// leaves the buttons out.
  final ValueChanged<int>? onRemove;

  /// The error text; null when there is no error.
  final String? errorText;

  /// Whether files from outside the app are over it. Set it from the package
  /// that handles the drop. It does nothing while [onChoose] is null.
  final bool dragging;

  @override
  State<ComicFileUpload> createState() => _ComicFileDropState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(StringProperty('labelText', labelText))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(
        IterableProperty<ComicDroppedFile>(
          'files',
          files,
          defaultValue: const [],
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onChoose', onChoose))
      ..add(ObjectFlagProperty<ValueChanged<Object>>.has('onDrop', onDrop))
      ..add(ObjectFlagProperty<ValueChanged<int>>.has('onRemove', onRemove))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('dragging', value: dragging, ifTrue: 'dragging'));
  }
}

class _ComicFileDropState extends State<ComicFileUpload> {
  bool _over = false;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final wrong = widget.errorText != null || comicFieldInError(context);
    final look = comicStyleOf(
      [widget.style, t.components.fileUploadStyle],
      {
        if (wrong) WidgetState.error,
        if (widget.onDrop == null) WidgetState.disabled,
      },
    );
    final c = t.colors;
    final words = ComicLocalizations.of(context);
    final rim = comicBorderSide(
      t,
      look,
      wrong ? c.tones.danger : c.darkModeLine,
    );
    final corner = comicCornerInset(t.shapes.small, Directionality.of(context));
    final over = _over || (widget.dragging && widget.onChoose != null);
    final well = DragTarget<Object>(
      onWillAcceptWithDetails: (_) {
        if (widget.onDrop == null) return false;
        setState(() => _over = true);
        return true;
      },
      onLeave: (_) => setState(() => _over = false),
      onAcceptWithDetails: (details) {
        setState(() => _over = false);
        widget.onDrop?.call(details.data);
      },
      builder: (context, _, _) => DecoratedBox(
        decoration: ShapeDecoration(
          color: over
              ? look.at({WidgetState.hovered}).backgroundColor ??
                    c.currentUserBackground
              : look.backgroundColor ?? c.inset,
          shape: (comicShapeOr(
            look,
            t.shapes.medium,
            t,
            RawCorner.medium,
          )).copyWith(side: rim),
        ),
        child: Padding(
          padding:
              look.padding(Directionality.of(context)) ??
              const EdgeInsets.symmetric(
                horizontal: ComicSpace.gap,
                vertical: ComicSpace.wide,
              ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child: ComicGlyph(RawGlyph.upload, size: 28, color: c.text),
              ),
              const SizedBox(height: ComicSpace.close),
              Text(
                words.dropFiles,
                textAlign: TextAlign.center,
                style: comicTextStyle(t.type.title, look),
              ),
              if (widget.hintText != null) ...[
                const SizedBox(height: ComicSpace.tight),
                Text(
                  widget.hintText!,
                  textAlign: TextAlign.center,
                  style: t.type.small,
                ),
              ],
              const SizedBox(height: ComicSpace.near),
              // The key that holds the upload's value says it is invalid in error.
              ComicValueError(
                error: wrong,
                child: ComicButton(
                  onPressed: widget.onChoose,
                  child: Text(words.chooseFiles),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return comicSized(
      look,
      Semantics(
        label: widget.labelText,
        container: true,
        explicitChildNodes: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The field label's face, as a text field's and a select's: the
            // look's small capitals are a section's, not a field's.
            ExcludeSemantics(
              child: Text(widget.labelText, style: t.type.title),
            ),
            const SizedBox(height: ComicSpace.close),
            well,
            if (widget.errorText != null) ...[
              const SizedBox(height: ComicSpace.close),
              Semantics(
                liveRegion: true,
                child: Text(
                  widget.errorText!,
                  style: t.type.small.copyWith(color: c.tones.danger),
                ),
              ),
            ],
            for (final (i, file) in widget.files.indexed) ...[
              const SizedBox(height: ComicSpace.close),
              DecoratedBox(
                decoration: ShapeDecoration(
                  color: c.card,
                  shape: t.shapes.small.copyWith(
                    // An inked contour, as every box on the page has (a hairline read as a web page's).
                    side: BorderSide(
                      color: file.error != null
                          ? c.tones.danger
                          : c.darkModeLine,
                      width: t.borderWidth(2),
                    ),
                  ),
                ),
                child: Padding(
                  // The row's corner takes its bite out of the leading padding.
                  padding: EdgeInsetsDirectional.fromSTEB(
                    12 + corner,
                    6 + corner,
                    4,
                    6 + corner,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              file.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: t.type.body.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (file.error != null)
                              Text(
                                file.error!,
                                style: t.type.small.copyWith(
                                  color: c.tones.danger,
                                ),
                              )
                            else if (file.size != null)
                              Text(file.size!, style: t.type.small),
                            if (file.progress != null) ...[
                              const SizedBox(height: ComicSpace.tight),
                              ComicLinearProgressIndicator(
                                value: file.progress,
                                semanticLabel: file.name,
                                height: 8,
                              ),
                            ],
                          ],
                        ),
                      ),
                      // The remove stands bare in the row's frame, clear of the progress bar beside it.
                      if (widget.onRemove != null) ...[
                        const SizedBox(width: ComicSpace.close),
                        ComicIconButton(
                          const ComicGlyph(RawGlyph.clear),
                          style: comicInFieldIcon,
                          semanticLabel: words.removeFile(file.name),
                          onPressed: () => widget.onRemove!(i),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
