import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icon_data.dart';
import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/device.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'opening.dart';
import 'option_views.dart';
import 'select.dart';
import 'well.dart';

/// A text field for several values, each shown as a tag.
///
/// Backspace in the empty field removes the last tag, and the arrow keys move
/// to the tags.
///
/// ```dart
/// WeTagInput<String>(
///   labelText: 'Labels',
///   values: labels,
///   options: const ['Design', 'Research', 'Writing'],
///   onCreate: (words) => words,
///   onChanged: (next) => setState(() => labels = next),
/// )
/// ```
///
/// {@category Inputs}
class WeTagInput<T extends Object> extends StatefulWidget {
  /// A field with [values].
  const WeTagInput({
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

  /// Called with all the values when a tag is added or removed.
  final ValueChanged<List<T>> onChanged;

  /// The options that are suggested while the user types.
  final Iterable<T> options;

  /// Finds the options for the typed text, such as on a server, instead of
  /// [options].
  final FutureOr<Iterable<T>> Function(String query)? search;

  /// How long it waits after a key before it calls [search]; null doesn't wait.
  final Duration? debounceDuration;

  /// The label of a value, which is also what the typed text is compared with.
  final String Function(T value) displayStringForOption;

  /// Makes a value from the typed text; null when the text isn't good. Without
  /// it only [options] can be chosen.
  final T? Function(String text)? onCreate;

  /// The most tags; null for any number.
  final int? maxTags;

  /// The characters that end a tag, besides Enter.
  final List<String> separators;

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  /// Whether it can be used.
  final bool enabled;

  /// Its style, over [WeThemeData.textFieldStyle].
  final WeStyle? style;

  /// The style of the tags, over `foregroundColor`, `textStyle` and
  /// `iconColor` of [WeThemeData.chipStyle].
  ///
  /// Uses only these, `backgroundColor`, the border, `borderRadius`, `shadows`
  /// and `padding`.
  final WeStyle? tagStyle;

  /// The style of the list, over [WeThemeData.menuStyle].
  final WeStyle? menuStyle;

  static String _words(Object value) => value.toString();

  @override
  State<WeTagInput<T>> createState() => _WeTagInputState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('values', values))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'off'))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

class _WeTagInputState<T extends Object> extends State<WeTagInput<T>> {
  FocusNode? _own;

  FocusNode get _focus =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'WeTagInput'));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = WeTheme.of(context);
    final layers = [widget.style, theme.textFieldStyle];
    final enabled = widget.enabled;
    final touch = RawTapTargets.of(context).inputOn() == RawInput.touch;
    // Under a finger the line that is typed takes a press as high as the field,
    // and the tags keep their distance from the edge by themselves.
    final small = theme.device == WeDevice.desktop;
    final room = (touch ? 6.0 : 14.0) - (small ? 6 : 0);
    final row = touch ? 44.0 : 28.0;
    return weField(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      required: widget.required,
      enabled: enabled,
      focusNode: _focus,
      inside: true,
      child: IgnorePointer(
        ignoring: !enabled,
        child: RawTagInput<T>(
          values: widget.values,
          onChanged: widget.onChanged,
          options: widget.options,
          search: widget.search,
          debounceDuration: widget.debounceDuration,
          loadingBuilder: weOptionsLoading,
          errorBuilder: (context, error) =>
              weOptionsFailed(context, error, style: widget.menuStyle),
          displayStringForOption: widget.displayStringForOption,
          onCreate: widget.onCreate,
          highlightFollowsPointer: true,
          focusedByKeysOnly: true,
          maxTags: widget.maxTags,
          separators: widget.separators,
          controller: widget.controller,
          focusNode: _focus,
          semanticLabel: widget.labelText,
          fieldBuilder: (context, field) => ListenableBuilder(
            listenable: _focus,
            builder: (context, _) => WeEntry(
              controller: field.controller,
              focusNode: field.focusNode,
              layers: layers,
              hintText: widget.values.isEmpty ? widget.hintText : null,
              enabled: enabled,
              // Behind tags it needs no line of its own until it is written in.
              minSize: Size(
                widget.values.isEmpty || _focus.hasFocus ? 96 : row,
                row,
              ),
              onEditingComplete: field.submit,
            ),
          ),
          tagBuilder: (context, value, tag) => tag.withRemoveTarget(
            _tag(
              context,
              widget.displayStringForOption(value),
              focused: tag.focused,
              onDeleted: tag.onDeleted,
            ),
          ),
          optionBuilder: (context, option, states) => WeMenuRow(
            label: Text(widget.displayStringForOption(option)),
            states: states,
            lined: true,
            style: widget.menuStyle,
          ),
          motion: weOpeningMotion,
          surfaceBuilder: (context, list) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: weOptions(
              list,
              animation: RawCombobox.animationOf(context),
              style: widget.menuStyle,
            ),
          ),
          layoutBuilder: (context, tags, field) => WeWell(
            layers: layers,
            enabled: enabled,
            isError: widget.errorText != null,
            onTap: _focus.requestFocus,
            firstRow: row,
            padding: EdgeInsets.symmetric(horizontal: weSide, vertical: room),
            child: Wrap(
              spacing: 6,
              runSpacing: touch ? 0 : 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final tag in tags)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: touch ? 8 : 0),
                    child: tag,
                  ),
                // Alone it has the whole line for its hint.
                SizedBox(
                  width: widget.values.isEmpty ? double.infinity : null,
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
    final part = WePart(
      context,
      [widget.tagStyle, weItemStyle(WeTheme.of(context).chipStyle)],
      {
        if (focused) WidgetState.focused,
        if (!widget.enabled) WidgetState.disabled,
      },
    );
    final c = part.colors;
    return WeSurface(
      face: part.face(
        WeFace(fill: c.fill, radius: part.corners.tag, focus: focused),
      ),
      child: Padding(
        padding: part.padding(const EdgeInsetsDirectional.only(start: 8)),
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
                    child: WeIcon(
                      WeIcons.close,
                      size: 14,
                      color: part.iconInk(c.inkFaint),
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
