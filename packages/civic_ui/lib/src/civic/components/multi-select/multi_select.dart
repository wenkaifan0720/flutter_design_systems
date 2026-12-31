import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/choice_face.dart';
import '../../parts/field_frame.dart';
import '../../parts/glyph_slot.dart';
import '../../parts/list_open.dart';
import '../../parts/list_option.dart';
import '../../parts/paint.dart';
import '../../parts/style_slots.dart';
import '../../theme.dart';
import '../text-field/text_field.dart';

/// A field to select several options of a long list. The selected ones are
/// above it and are removed with a press.
///
/// For a few options, use a [CivicCheckboxGroup].
///
/// ```dart
/// CivicMultiSelect<String>(
///   labelText: 'Which languages do you speak?',
///   options: languages,
///   values: spoken,
///   onChanged: (next) => setState(() => spoken = next),
/// )
/// ```
class CivicMultiSelect<T extends Object> extends StatelessWidget {
  /// A field to select several of the [options].
  const CivicMultiSelect({
    super.key,
    required this.values,
    required this.onChanged,
    this.options = const [],
    this.search,
    this.displayStringForOption,
    this.labelText,
    this.helperText,
    this.errorText,
    this.hintText,
    this.maxTags,
    this.deleteLabel,
    this.controller,
    this.focusNode,
    this.enabled = true,
    this.style,
  });

  /// The selected options, in order.
  final List<T> values;

  /// Called with the selected options when one is added or removed.
  final ValueChanged<List<T>> onChanged;

  /// The options, in order. The typed text filters them.
  final Iterable<T> options;

  /// Finds the options for the typed text, such as on a server, instead of
  /// [options].
  final RawOptionSearch<T>? search;

  /// The text of an option; its `toString` when null.
  final String Function(T option)? displayStringForOption;

  /// The label.
  final String? labelText;

  /// The help text under the label.
  final String? helperText;

  /// The error text; null when there is no error.
  final String? errorText;

  /// Shown while it is empty.
  final String? hintText;

  /// How many options can be selected; no limit when null.
  final int? maxTags;

  /// What a screen reader says for removing an option; "Remove" in the app's
  /// language when null.
  final String? deleteLabel;

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// {@macro civic.focusNode}
  final FocusNode? focusNode;

  /// Whether it can be used.
  final bool enabled;

  /// The style of the text field, over [CivicThemeData.textFieldStyle]. The
  /// selected options use [CivicThemeData.chipStyle].
  final CivicStyle? style;

  String _say(T option) =>
      displayStringForOption?.call(option) ?? option.toString();

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final input = RawTagInput<T>(
      values: values,
      onChanged: enabled ? onChanged : (_) {},
      options: options,
      search: search,
      displayStringForOption: _say,
      maxTags: maxTags,
      controller: controller,
      focusNode: focusNode,
      semanticLabel: labelText,
      deleteLabel: deleteLabel,
      optionsMaxHeight: CivicMetrics.controlHeight * 5.5,
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
      layoutBuilder: (context, tags, field) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: CivicSpacing.s8,
        children: [
          // The chosen stand 8 apart face to face, run under run too, their
          // targets reaching into the room between (ui_core's
          // RawChipGroup): in a Wrap each target's slack stood between.
          if (tags.isNotEmpty)
            RawChipGroup(
              spacing: CivicSpacing.s8,
              runSpacing: CivicSpacing.s8,
              children: tags,
            ),
          field,
        ],
      ),
      fieldBuilder: (context, field) => CivicListOpen(
        open: field.isOpen,
        child: CivicTextField(
          controller: field.controller,
          focusNode: field.focusNode,
          hintText: hintText,
          isError: errorText != null || RawInputDecorator.isErrorOf(context),
          enabled: enabled,
          textInputAction: TextInputAction.done,
          onEditingComplete: field.submit,
          style: style,
        ),
      ),
      motion: civicOptionsMotion,
      surfaceBuilder: (context, list) => Padding(
        // On both sides: the list may open upwards.
        padding: const EdgeInsets.symmetric(vertical: CivicSpacing.s8),
        child: civicOptionsFade(
          context,
          CivicOptionSurface(field: [style, t.textFieldStyle], child: list),
        ),
      ),
      optionBuilder: (context, option, states) => CivicListOption(
        label: _say(option),
        chosen: states.contains(WidgetState.selected),
        hovered: states.contains(WidgetState.hovered),
        pressed: states.contains(WidgetState.pressed),
        focused: states.contains(WidgetState.focused),
      ),
      tagBuilder: (context, value, tag) => _Chosen(
        label: _say(value),
        tag: tag,
        enabled: enabled,
        styles: [t.chipStyle],
      ),
    );
    if (labelText == null && helperText == null && errorText == null) {
      return input;
    }
    return RawInputDecorator(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      builder: (context, parts) => CivicFieldFrame(parts: parts),
      child: input,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('values', values))
      ..add(IterableProperty<T>('options', options))
      ..add(ObjectFlagProperty<RawOptionSearch<T>>.has('search', search))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(IntProperty('maxTags', maxTags, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

/// A selected option.
class _Chosen extends StatefulWidget {
  const _Chosen({
    required this.label,
    required this.tag,
    required this.enabled,
    required this.styles,
  });

  final String label;
  final RawTagDetails tag;
  final bool enabled;
  final List<CivicStyle?> styles;

  @override
  State<_Chosen> createState() => _ChosenState();
}

class _ChosenState extends State<_Chosen> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final text = context.civicText;
    final enabled = widget.enabled;
    final states = <WidgetState>{
      WidgetState.selected,
      if (!enabled) WidgetState.disabled,
      if (enabled && _hovered) WidgetState.hovered,
      if (enabled && _pressed) WidgetState.pressed,
      if (widget.tag.focused) WidgetState.focused,
    };
    return RawTapTargetPadding(
      minSize: civicTapTarget(context, RawStyleOf(widget.styles, const {})),
      // The tag's own node says its words and removes it.
      mergeSemantics: false,
      child: MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
          onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
          onTap: enabled
              ? () {
                  setState(() => _pressed = false);
                  widget.tag.onDeleted();
                }
              : null,
          child: Semantics(
            label: widget.label,
            hint: RawWidgetsLocalizations.of(context).tagInputDeleteLabel,
            excludeSemantics: true,
            child: CivicChoiceSurface(
              states: states,
              styles: widget.styles,
              edge: false,
              tick: false,
              minHeight: 40,
              padding: const EdgeInsets.symmetric(
                horizontal: CivicSpacing.s12,
                vertical: CivicSpacing.s4,
              ),
              textStyle: text.bodySmall.copyWith(
                fontWeight: FontWeight.w700,
                height: 1.3,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: CivicSpacing.s8,
                children: [
                  Flexible(child: Text(widget.label)),
                  CivicGlyph(
                    RawGlyph.close,
                    size: RawStyleOf(widget.styles, const {}).iconSize ?? 18,
                    applyTextScaling: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
