import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../face/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'select.dart';
import 'well.dart';

/// A field for several values, which are shown as tags in it. Typing finds the
/// [options]. Backspace in the empty field removes the last tag.
///
/// ```dart
/// OneTagInput<String>(
///   labelText: 'Labels',
///   values: labels,
///   options: const ['Design', 'Research', 'Writing'],
///   onCreate: (words) => words,
///   onChanged: (next) => setState(() => labels = next),
/// )
/// ```
///
/// {@category Inputs}
class OneTagInput<T extends Object> extends StatefulWidget {
  /// A field with [values].
  const OneTagInput({
    super.key,
    required this.values,
    required this.onChanged,
    this.options = const [],
    this.displayStringForOption = _words,
    this.onCreate,
    this.maxTags,
    this.separators = const [','],
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.enabled = true,
    this.style,
    this.tagStyle,
    this.menuStyle,
  });

  /// The values.
  final List<T> values;

  /// Called with the new values when a tag is added or removed.
  final ValueChanged<List<T>> onChanged;

  /// The options that typing finds.
  final Iterable<T> options;

  /// The text of a value. What is typed is compared with it.
  final String Function(T value) displayStringForOption;

  /// Makes a value from what was typed, or returns null if it can't be one.
  /// Without it only [options] can be chosen.
  final T? Function(String text)? onCreate;

  /// The greatest number of tags; null for no limit.
  final int? maxTags;

  /// The characters that end a tag, besides Enter.
  final List<String> separators;

  /// The text controller; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// Whether it has to be filled in.
  final bool required;

  /// Whether it can be used.
  final bool enabled;

  /// Its style, over [OneThemeData.textFieldStyle]: the background, the
  /// outline, the text, the corners, the space inside and the smallest size.
  final OneStyle? style;

  /// The style of the tags, over [OneThemeData.chipStyle]: the background and
  /// the text.
  final OneStyle? tagStyle;

  /// The style of the list, over [OneThemeData.menuStyle].
  final OneStyle? menuStyle;

  static String _words(Object value) => value.toString();

  @override
  State<OneTagInput<T>> createState() => _OneTagInputState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('values', values))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'off'))
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

class _OneTagInputState<T extends Object> extends State<OneTagInput<T>> {
  FocusNode? _own;

  FocusNode get _focus =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'OneTagInput'));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = OneTheme.of(context);
    final layers = [widget.style, theme.textFieldStyle];
    final enabled = widget.enabled;
    final isTouch = RawTapTargets.of(context).inputOn() == RawInput.touch;
    // A finger needs more height than a line of words has.
    final room = isTouch
        ? math.max(0.0, (44 - oneLineHeight(context, theme.textTheme.body)) / 2)
        : 0.0;
    return oneField(
      isTyped: true,
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      required: widget.required,
      enabled: enabled,
      focusNode: _focus,
      child: IgnorePointer(
        ignoring: !enabled,
        child: RawTagInput<T>(
          values: widget.values,
          onChanged: widget.onChanged,
          options: widget.options,
          displayStringForOption: widget.displayStringForOption,
          onCreate: widget.onCreate,
          maxTags: widget.maxTags,
          separators: widget.separators,
          controller: widget.controller,
          focusNode: _focus,
          semanticLabel: widget.labelText,
          fieldBuilder: (context, field) => OneEntry(
            controller: field.controller,
            focusNode: field.focusNode,
            layers: layers,
            hintText: widget.values.isEmpty ? widget.hintText : null,
            enabled: enabled,
            padding: EdgeInsets.symmetric(vertical: room),
            onEditingComplete: field.submit,
          ),
          tagBuilder: (context, value, tag) => tag.withRemoveTarget(
            _tag(
              context,
              widget.displayStringForOption(value),
              focused: tag.focused,
              onDeleted: tag.onDeleted,
            ),
          ),
          highlightFollowsPointer: true,
          focusedByKeysOnly: true,
          optionBuilder: (context, option, states) => OneMenuRow(
            label: Text(widget.displayStringForOption(option)),
            states: states,
            style: widget.menuStyle,
          ),
          motion: oneOpeningMotion,
          surfaceBuilder: (context, list) => OneClearOfWords(
            side: RawCombobox.sideOf(context),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: OneMenuPanel(
                animation: RawCombobox.animationOf(context),
                style: widget.menuStyle,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: list,
                ),
              ),
            ),
          ),
          layoutBuilder: (context, tags, field) => OneWell(
            layers: layers,
            enabled: enabled,
            isError: widget.errorText != null,
            onTap: _focus.requestFocus,
            padding: EdgeInsets.symmetric(vertical: isTouch ? 0 : 4),
            child: Wrap(
              spacing: 6,
              runSpacing: isTouch ? 0 : 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final tag in tags)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: isTouch ? 4 : 0),
                    child: tag,
                  ),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    // The hint has the whole line while there is no tag.
                    minWidth: tags.isEmpty ? double.infinity : 96,
                    minHeight: isTouch ? 44 : 28,
                  ),
                  child: IntrinsicWidth(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: 1,
                      heightFactor: 1,
                      child: field,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tag(
    BuildContext context,
    String words, {
    required bool focused,
    required VoidCallback onDeleted,
  }) {
    final part = OnePart(
      context,
      [
        for (final layer in [widget.tagStyle, OneTheme.of(context).chipStyle])
          oneItemStyle(layer),
      ],
      {
        if (focused) WidgetState.focused,
        if (!widget.enabled) WidgetState.disabled,
      },
    );
    final c = part.colors;
    return part.surface(
      OneFace(
        fill: c.isDark ? c.chosen : c.card,
        radius: 11,
        smooth: OneFace.running,
      ),
      washes: false,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 12, end: 3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  words,
                  style: part.text(
                    part.theme.textTheme.secondary,
                    part.ink(c.ink),
                  ),
                ),
              ),
            ),
            // A screen reader takes a tag away with the tag's own action.
            MouseRegion(
              cursor: widget.enabled
                  ? SystemMouseCursors.click
                  : MouseCursor.defer,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTap: widget.enabled ? onDeleted : null,
                child: SizedBox.square(
                  dimension: 28,
                  child: Center(
                    child: OneIcon(
                      OneIcons.close,
                      size: 14,
                      applyTextScaling: false,
                      color: part.iconInk(c.inkMuted),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
