import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../light/face.dart';
import '../light/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'field_rows.dart';
import 'option_views.dart';
import 'select.dart';
import 'well.dart';

/// A field for several values, which are shown as tags in it. Typing finds the
/// [options]. Backspace in the empty field removes the last tag.
///
/// ```dart
/// AuroraTagInput<String>(
///   labelText: 'Labels',
///   values: labels,
///   options: const ['Design', 'Research', 'Writing'],
///   onCreate: (words) => words,
///   onChanged: (next) => setState(() => labels = next),
/// )
/// ```
///
/// {@category Inputs}
class AuroraTagInput<T extends Object> extends StatefulWidget {
  /// A field with [values].
  const AuroraTagInput({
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

  /// Its style, over [AuroraThemeData.textFieldStyle]: the light below the
  /// caret, the background, the text, the corners, the space inside and the
  /// smallest size.
  final AuroraStyle? style;

  /// The style of the tags, over [AuroraThemeData.chipStyle]: the background
  /// and the text.
  final AuroraStyle? tagStyle;

  /// The style of the list, over [AuroraThemeData.menuStyle].
  final AuroraStyle? menuStyle;

  static String _words(Object value) => value.toString();

  @override
  State<AuroraTagInput<T>> createState() => _AuroraTagInputState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('values', values))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'off'))
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

class _AuroraTagInputState<T extends Object> extends State<AuroraTagInput<T>> {
  FocusNode? _own;

  FocusNode get _focus =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'AuroraTagInput'));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = AuroraTheme.of(context);
    final layers = [widget.style, theme.textFieldStyle];
    final enabled = widget.enabled;
    final touch = RawTapTargets.of(context).inputOn() == RawInput.touch;
    // Under a finger the line that is typed takes a press as high as the field,
    // and the tags keep their distance from the edge by themselves.
    final room = touch ? 1.0 : 6.0;
    return auroraField(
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
          loadingBuilder: auroraOptionsLoading,
          errorBuilder: (context, error) =>
              auroraOptionsFailed(context, error, style: widget.menuStyle),
          displayStringForOption: widget.displayStringForOption,
          highlightFollowsPointer: true,
          focusedByKeysOnly: true,
          onCreate: widget.onCreate,
          maxTags: widget.maxTags,
          separators: widget.separators,
          controller: widget.controller,
          focusNode: _focus,
          semanticLabel: widget.labelText,
          fieldBuilder: (context, field) => AuroraEntry(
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
          optionBuilder: (context, option, states) => AuroraMenuRow(
            label: Text(widget.displayStringForOption(option)),
            states: states,
            style: widget.menuStyle,
          ),
          motion: auroraOpeningMotion,
          surfaceBuilder: (context, list) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: AuroraMenuPanel(
              animation: RawCombobox.animationOf(context),
              above: RawCombobox.sideOf(context) == RawPopoverSide.above,
              style: widget.menuStyle,
              child: Padding(
                padding: const EdgeInsets.all(5),
                child: AuroraFieldRows(child: list),
              ),
            ),
          ),
          layoutBuilder: (context, tags, field) => AuroraWell(
            layers: layers,
            enabled: enabled,
            isError: widget.errorText != null,
            onTap: _focus.requestFocus,
            padding: EdgeInsetsDirectional.fromSTEB(
              tags.isEmpty ? 14 : 7,
              room,
              14,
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
                ConstrainedBox(
                  constraints: BoxConstraints(
                    // The hint of an empty field has the whole line.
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
    final part = AuroraPart(
      context,
      [
        for (final layer in [
          widget.tagStyle,
          AuroraTheme.of(context).chipStyle,
        ])
          auroraItemStyle(layer),
      ],
      {
        if (focused) WidgetState.focused,
        if (!widget.enabled) WidgetState.disabled,
      },
    );
    final c = part.colors;
    return AuroraSurface(
      states: part.states,
      effects: part.effects,
      face: part.face(
        AuroraFace(
          fill: focused ? c.chosenOver : c.raised,
          radius: 9,
          line: focused ? 1 : 0,
        ),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 10, end: 2),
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
                    child: AuroraIcon(
                      AuroraIcons.close,
                      size: 13,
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
