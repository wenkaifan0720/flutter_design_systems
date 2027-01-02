import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'list_surface.dart';
import 'option_views.dart';
import 'text_field.dart';
import 'unroll.dart';

/// A field for several values, each of which becomes a tag in it.
///
/// ```dart
/// Win95TagInput<String>(
///   labelText: 'Labels:',
///   options: const ['Work', 'Home', 'Travel'],
///   values: labels,
///   onChanged: (next) => setState(() => labels = next),
/// )
/// ```
///
/// Backspace in the empty field goes to the last tag, and again removes it.
///
/// {@category Choices}
class Win95TagInput<T extends Object> extends StatefulWidget {
  /// Lets the user choose several [values].
  const Win95TagInput({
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
    this.enabled = true,
    this.style,
    this.tagStyle,
    this.menuStyle,
  });

  static String _words(Object value) => value.toString();

  /// The values that are chosen.
  final List<T> values;

  /// Called with the values after each change.
  final ValueChanged<List<T>> onChanged;

  /// What can be chosen. The list shows those that match the text.
  final Iterable<T> options;

  /// Finds the options for a text, perhaps on a server, instead of [options].
  final FutureOr<Iterable<T>> Function(String query)? search;

  /// How long the typing must rest before [search] is called.
  final Duration? debounceDuration;

  /// The text for a value.
  final String Function(T value) displayStringForOption;

  /// Makes a value of a text that isn't among the options. Null allows none.
  final T? Function(String text)? onCreate;

  /// The most values that can be chosen; null for any number.
  final int? maxTags;

  /// What ends a value while the user types or pastes, besides Return.
  final List<String> separators;

  /// The text that is being typed; null lets the field keep it.
  final TextEditingController? controller;

  /// The focus node of the field.
  final FocusNode? focusNode;

  /// The label above the field.
  final String? labelText;

  /// What the field shows when nothing is chosen.
  final String? hintText;

  /// What helps to choose, in small letters under the field.
  final String? helperText;

  /// What is wrong with the values, in red under the field.
  final String? errorText;

  /// Whether the field can be used.
  final bool enabled;

  /// Its style, over [Win95ThemeData.textFieldStyle].
  final Win95Style? style;

  /// The style of the tags, over [Win95ThemeData.tagStyle].
  final Win95Style? tagStyle;

  /// The style of the list, over [Win95ThemeData.menuStyle].
  final Win95Style? menuStyle;

  @override
  State<Win95TagInput<T>> createState() => _Win95TagInputState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('values', values))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

class _Win95TagInputState<T extends Object> extends State<Win95TagInput<T>> {
  FocusNode? _own;

  FocusNode get _focus =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'Win95TagInput'));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final grid = Win95Grid.of(context);
    final touched = Win95Theme.isTouched(context);
    final enabled = widget.enabled;
    final layers = [widget.style, theme.textFieldStyle];
    final words = Win95StyleOf(layers, const {}).text(theme.textTheme.body);
    final line = win95LineOf(context, words);
    // The tags and the text are equally high.
    final high = math.max(line + 2, touched ? 30 : 15);
    final least = touched ? 40 : 21;
    final room = math.max(3, (least - high) ~/ 2);
    final above = (high - line) ~/ 2;
    return Win95Field(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      enabled: enabled,
      focusNode: _focus,
      child: IgnorePointer(
        ignoring: !enabled,
        child: RawTagInput<T>(
          values: widget.values,
          onChanged: enabled ? widget.onChanged : null,
          options: widget.options,
          search: widget.search,
          debounceDuration: widget.debounceDuration,
          loadingBuilder: win95OptionsLoading,
          errorBuilder: (context, error) =>
              win95OptionsFailed(context, error, style: widget.menuStyle),
          displayStringForOption: widget.displayStringForOption,
          highlightFollowsPointer: true,
          focusedByKeysOnly: true,
          onCreate: widget.onCreate,
          maxTags: widget.maxTags,
          separators: widget.separators,
          controller: widget.controller,
          focusNode: _focus,
          semanticLabel: widget.labelText,
          motion: win95MotionOf(context),
          closeMotion: RawMotion.none,
          fieldBuilder: (context, field) => Win95FieldInFrame(
            child: Win95TextField(
              controller: field.controller,
              focusNode: field.focusNode,
              hintText: widget.values.isEmpty ? widget.hintText : null,
              enabled: enabled,
              onEditingComplete: field.submit,
              style: widget.style,
            ),
          ),
          tagBuilder: (context, value, tag) => tag.withRemoveTarget(
            _Tag(
              words: widget.displayStringForOption(value),
              height: high,
              focused: tag.focused,
              enabled: enabled,
              onDeleted: tag.onDeleted,
              style: widget.tagStyle,
            ),
          ),
          optionBuilder: (context, option, states) => Win95ListRow(
            label: widget.displayStringForOption(option),
            states: states.difference(const {WidgetState.selected}),
            style: widget.menuStyle,
          ),
          surfaceBuilder: (context, list) {
            final side = RawCombobox.sideOf(context);
            return Win95Unroll(
              animation: RawCombobox.animationOf(context),
              from: () => win95EdgeAt(side),
              child: Win95ListSurface(style: widget.menuStyle, child: list),
            );
          },
          layoutBuilder: (context, tags, field) => GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: enabled ? _focus.requestFocus : null,
            child: ListenableBuilder(
              listenable: _focus,
              builder: (context, child) {
                final states = {
                  if (_focus.hasFocus) WidgetState.focused,
                  if (widget.errorText != null) WidgetState.error,
                  if (!enabled) WidgetState.disabled,
                };
                final look = Win95StyleOf(layers, states);
                return Win95Paint(
                  minSize: (24, least),
                  painter: (canvas) => win95ListFrame(
                    canvas,
                    theme.colors,
                    ground:
                        look.backgroundColor ??
                        (enabled ? theme.colors.field : theme.colors.face),
                  ),
                  child: child,
                );
              },
              child: win95Padding(
                context,
                RawWrap(
                  spacing: grid.size(touched ? 6 : 4),
                  runSpacing: touched ? 0 : grid.size(3),
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    // With a finger the text is as high as a field, and a line
                    // of tags as high as the text.
                    for (final tag in tags)
                      touched
                          ? win95Padding(context, tag, top: room, bottom: room)
                          : tag,
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth: tags.isEmpty ? double.infinity : 72,
                      ),
                      child: win95Padding(
                        context,
                        IntrinsicWidth(child: field),
                        top: touched ? 0 : above,
                        bottom: touched ? 0 : high - line - above,
                      ),
                    ),
                  ],
                ),
                start: tags.isEmpty ? (touched ? 12 : 3) : room,
                top: touched ? 0 : room,
                end: touched ? 10 : 3,
                bottom: touched ? 0 : room,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final Win95Bitmap _cross = Win95Bitmap(const [
  '#...#',
  '.#.#.',
  '..#..',
  '.#.#.',
  '#...#',
]);

class _Tag extends StatelessWidget {
  const _Tag({
    required this.words,
    required this.height,
    required this.focused,
    required this.enabled,
    required this.onDeleted,
    required this.style,
  });

  final String words;
  final int height;
  final bool focused, enabled;
  final VoidCallback onDeleted;
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final touched = Win95Theme.isTouched(context);
    final look = Win95StyleOf(
      [style, theme.tagStyle],
      {if (focused) WidgetState.focused, if (!enabled) WidgetState.disabled},
    );
    final text = look.text(theme.textTheme.body);
    final ink = !enabled
        ? c.disabledText
        : look.foregroundColor ?? (focused ? c.onSelection : c.text);
    final times = win95TimesOf(context, text);
    final cross = (touched ? 18 : 11) * times;
    return Win95Paint(
      minSize: (0, height),
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        canvas.rect(
          0,
          0,
          w,
          h,
          look.backgroundColor ?? (focused ? c.selection : c.face),
        );
        focused
            ? canvas.dots(0, 0, w, h, c.focusOnSelection)
            : canvas.edge(Win95Edge.tool, c);
        final side = (touched ? 2 : 1) * times;
        canvas.bitmap(
          _cross,
          w - (cross + 2 + 5 * side) ~/ 2,
          (h - 5 * side) ~/ 2,
          ink,
          times: side,
        );
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: win95Padding(
              context,
              win95Label(context, Text(words), style: text, color: ink),
              start: touched ? 8 : 4,
              end: 2,
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: enabled ? onDeleted : null,
            child: SizedBox(
              width: grid.size(cross + 2),
              height: grid.size(height),
            ),
          ),
        ],
      ),
    );
  }
}
