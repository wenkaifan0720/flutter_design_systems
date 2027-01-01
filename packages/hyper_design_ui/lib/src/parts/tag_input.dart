import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../face/face.dart';
import '../theme/motion.dart';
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
/// HyperTagInput<String>(
///   labelText: 'Labels',
///   values: labels,
///   options: const ['Design', 'Research', 'Writing'],
///   onCreate: (words) => words,
///   onChanged: (next) => setState(() => labels = next),
/// )
/// ```
///
/// {@category Inputs}
class HyperTagInput<T extends Object> extends StatefulWidget {
  /// A field with [values].
  const HyperTagInput({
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

  /// Its style, over [HyperThemeData.textFieldStyle]: the background, the
  /// outline, the text, the corners, the space inside and the smallest size.
  final HyperStyle? style;

  /// The style of the tags, over [HyperThemeData.chipStyle]: the background and
  /// the text.
  final HyperStyle? tagStyle;

  /// The style of the list, over [HyperThemeData.menuStyle].
  final HyperStyle? menuStyle;

  static String _words(Object value) => value.toString();

  @override
  State<HyperTagInput<T>> createState() => _HyperTagInputState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('values', values))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'off'))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

class _HyperTagInputState<T extends Object> extends State<HyperTagInput<T>> {
  FocusNode? _own;

  FocusNode get _focus =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'HyperTagInput'));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = HyperTheme.of(context);
    final layers = [widget.style, theme.textFieldStyle];
    final room = HyperPart(context, layers, const {}).room(10);
    final enabled = widget.enabled;
    return hyperField(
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
          highlightFollowsPointer: true,
          focusedByKeysOnly: true,
          maxTags: widget.maxTags,
          separators: widget.separators,
          controller: widget.controller,
          focusNode: _focus,
          semanticLabel: widget.labelText,
          fieldBuilder: (context, field) => HyperEntry(
            controller: field.controller,
            focusNode: field.focusNode,
            layers: layers,
            hintText: widget.values.isEmpty ? widget.hintText : null,
            enabled: enabled,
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
          optionBuilder: (context, option, states) => HyperMenuRow(
            label: Text(widget.displayStringForOption(option)),
            states: states,
            underField: true,
            style: widget.menuStyle,
          ),
          motion: HyperMotion.menu,
          closeMotion: HyperMotion.menuOut,
          surfaceBuilder: (context, list) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: HyperMenuPanel(
              animation: RawCombobox.animationOf(context),
              style: widget.menuStyle,
              child: Padding(padding: const EdgeInsets.all(6), child: list),
            ),
          ),
          layoutBuilder: (context, tags, field) => HyperWell(
            layers: layers,
            enabled: enabled,
            isError: widget.errorText != null,
            onTap: _focus.requestFocus,
            padding: EdgeInsetsDirectional.fromSTEB(
              tags.isEmpty ? 16 : 10,
              room,
              16,
              room,
            ),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ...tags,
                ConstrainedBox(
                  constraints: BoxConstraints(
                    // The hint has the whole line while there is no tag;
                    // after one the caret needs little, and the line grows
                    // with what is typed.
                    minWidth: tags.isEmpty ? double.infinity : 24,
                    minHeight:
                        RawTapTargets.of(context).inputOn() == RawInput.touch
                        ? 32
                        : 28,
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
    final part = HyperPart(
      context,
      [
        for (final layer in [widget.tagStyle, HyperTheme.of(context).chipStyle])
          hyperItemStyle(layer),
      ],
      {
        if (focused) WidgetState.focused,
        if (!widget.enabled) WidgetState.disabled,
      },
    );
    final c = part.colors;
    return part.surface(
      HyperFace(
        fill: c.isDark ? c.chosen : c.card,
        radius: 11,
        smooth: HyperFace.soft,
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
                    child: HyperIcon(
                      HyperIcons.close,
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
