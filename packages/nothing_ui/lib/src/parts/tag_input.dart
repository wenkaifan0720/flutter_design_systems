import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/shape.dart' show NothingDensity;
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'field_rows.dart';
import 'opening.dart';
import 'option_views.dart';
import 'select.dart';
import 'well.dart';

/// A field for several values, which are shown as tags in it. Typing finds the
/// [options]. Backspace in the empty field removes the last tag.
///
/// ```dart
/// NothingTagInput<String>(
///   labelText: 'Labels',
///   values: labels,
///   options: const ['Design', 'Research', 'Writing'],
///   onCreate: (words) => words,
///   onChanged: (next) => setState(() => labels = next),
/// )
/// ```
///
/// {@category Inputs}
class NothingTagInput<T extends Object> extends StatefulWidget {
  /// A field with [values].
  const NothingTagInput({
    super.key,
    required this.values,
    required this.onChanged,
    this.options = const [],
    this.search,
    this.debounceDuration,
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

  /// Finds the options for what is typed, such as on a server, in place of
  /// [options]. The list says when it is loading and when it has failed.
  final FutureOr<Iterable<T>> Function(String query)? search;

  /// How long to wait after the last letter before [search] is called; null
  /// calls it at every letter.
  final Duration? debounceDuration;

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

  /// Its style, over [NothingThemeData.textFieldStyle]: the background, the
  /// outline, the text, the corners, the space inside and the smallest size.
  final NothingStyle? style;

  /// The style of the tags, over [NothingThemeData.chipStyle]: the background
  /// and the text.
  final NothingStyle? tagStyle;

  /// The style of the list, over [NothingThemeData.menuStyle].
  final NothingStyle? menuStyle;

  static String _words(Object value) => value.toString();

  @override
  State<NothingTagInput<T>> createState() => _NothingTagInputState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('values', values))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'off'))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

class _NothingTagInputState<T extends Object>
    extends State<NothingTagInput<T>> {
  FocusNode? _own;

  FocusNode get _focus =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'NothingTagInput'));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = NothingTheme.of(context);
    final layers = [widget.style, theme.textFieldStyle];
    final enabled = widget.enabled;
    final touch = RawTapTargets.of(context).inputOn() == RawInput.touch;
    // Under a finger the line that is typed takes a press as high as the field,
    // and the tags keep their distance from the edge by themselves.
    final room = touch ? 1.0 : 6.0;
    // As in a text field.
    final side = theme.textTheme.density == NothingDensity.compact
        ? 14.0
        : 16.0;
    return nothingField(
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
          search: widget.search,
          debounceDuration: widget.debounceDuration,
          loadingBuilder: nothingOptionsLoading,
          errorBuilder: (context, error) =>
              nothingOptionsFailed(context, error, style: widget.menuStyle),
          displayStringForOption: widget.displayStringForOption,
          onCreate: widget.onCreate,
          maxTags: widget.maxTags,
          separators: widget.separators,
          controller: widget.controller,
          focusNode: _focus,
          semanticLabel: widget.labelText,
          fieldBuilder: (context, field) => NothingEntry(
            controller: field.controller,
            focusNode: field.focusNode,
            layers: layers,
            hintText: widget.values.isEmpty ? widget.hintText : null,
            enabled: enabled,
            minSize: Size(96, touch ? 44 : 28),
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
          optionBuilder: (context, option, states) => NothingMenuRow(
            label: Text(widget.displayStringForOption(option)),
            states: states,
            style: widget.menuStyle,
          ),
          motion: nothingOpeningMotion,
          surfaceBuilder: (context, list) => NothingClearOfWords(
            side: RawCombobox.sideOf(context),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: NothingMenuPanel(
                animation: RawCombobox.animationOf(context),
                alignment: RawCombobox.sideOf(context) == RawPopoverSide.above
                    ? Alignment.bottomCenter
                    : Alignment.topCenter,
                style: widget.menuStyle,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: NothingFieldRows(child: list),
                ),
              ),
            ),
          ),
          layoutBuilder: (context, tags, field) => NothingWell(
            layers: layers,
            enabled: enabled,
            isError: widget.errorText != null,
            onTap: _focus.requestFocus,
            padding: EdgeInsetsDirectional.fromSTEB(
              tags.isEmpty ? side : 10,
              room,
              side,
              room,
            ),
            child: Wrap(
              spacing: 6,
              runSpacing: touch ? 0 : 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final tag in tags)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: touch ? 5 : 0),
                    child: tag,
                  ),
                // As wide as its words after the tags; alone it has the field to
                // itself, and its hint all the room there is.
                ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: tags.isEmpty ? double.infinity : 0,
                  ),
                  child: IntrinsicWidth(child: field),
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
    final part = NothingPart(
      context,
      [
        for (final layer in [
          widget.tagStyle,
          NothingTheme.of(context).chipStyle,
        ])
          nothingItemStyle(layer),
      ],
      {
        if (focused) WidgetState.focused,
        if (!widget.enabled) WidgetState.disabled,
      },
    );
    final c = part.colors;
    return NothingSurface(
      face: part.face(
        NothingFace(
          fill: c.disc,
          radius: part.corners.control,
          focus: focused ? 1 : 0,
        ),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 12, end: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  words,
                  style: part.text(part.type.secondary, part.ink(c.ink)),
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
                  // Room for the cross, which grows with the words.
                  dimension: math.max(
                    28,
                    MediaQuery.textScalerOf(context).scale(16) + 8,
                  ),
                  child: Center(
                    child: NothingIcon(
                      NothingIcons.close,
                      size: 16,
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
