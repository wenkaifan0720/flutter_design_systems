import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/row.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'menu_surface.dart';
import 'option_views.dart';
import 'text_field.dart';
import 'window_scope.dart';

/// A field for several values, each of which becomes a tag in it.
///
/// ```dart
/// MacOs9TagInput<String>(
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
class MacOs9TagInput<T extends Object> extends StatefulWidget {
  /// Lets the user choose several [values].
  const MacOs9TagInput({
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

  /// Its style, over [MacOs9ThemeData.textFieldStyle].
  final MacOs9Style? style;

  /// The style of the tags, over [MacOs9ThemeData.tagStyle].
  final MacOs9Style? tagStyle;

  /// The style of the list, over [MacOs9ThemeData.menuStyle].
  final MacOs9Style? menuStyle;

  @override
  State<MacOs9TagInput<T>> createState() => _MacOs9TagInputState<T>();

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

class _MacOs9TagInputState<T extends Object> extends State<MacOs9TagInput<T>> {
  FocusNode? _own;

  FocusNode get _focus =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'MacOs9TagInput'));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final grid = MacOs9Grid.of(context);
    final touched = MacOs9Theme.isTouched(context);
    final enabled = widget.enabled;
    final layers = [widget.style, theme.textFieldStyle];
    final words = MacOs9StyleOf(layers, const {}).text(theme.textTheme.body);
    final line = macOs9LineOf(context, words);
    // The tags and the text are equally high.
    final high = math.max(line, touched ? 30 : 16);
    final least = touched ? macOs9TouchHeight : 24;
    final room = math.max(4, (least - high) ~/ 2);
    final above = (high - line) ~/ 2;
    return MacOs9Field(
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
          loadingBuilder: macOs9OptionsLoading,
          errorBuilder: (context, error) =>
              macOs9OptionsFailed(context, error, style: widget.menuStyle),
          displayStringForOption: widget.displayStringForOption,
          highlightFollowsPointer: true,
          focusedByKeysOnly: true,
          onCreate: widget.onCreate,
          maxTags: widget.maxTags,
          separators: widget.separators,
          controller: widget.controller,
          focusNode: _focus,
          semanticLabel: widget.labelText,
          motion: RawMotion.none,
          closeMotion: RawMotion.none,
          fieldBuilder: (context, field) => MacOs9FieldInFrame(
            child: MacOs9TextField(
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
          optionBuilder: (context, option, states) => MacOs9MenuRow(
            label: widget.displayStringForOption(option),
            states: states.difference(const {WidgetState.selected}),
            style: widget.menuStyle,
          ),
          surfaceBuilder: (context, list) => MacOs9MenuSurface(
            hugs: false,
            style: widget.menuStyle,
            rows: [list],
          ),
          layoutBuilder: (context, tags, field) => GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: enabled ? _focus.requestFocus : null,
            child: ListenableBuilder(
              listenable: _focus,
              builder: (context, child) {
                final states = macOs9Shown(context, {
                  if (_focus.hasFocus) WidgetState.focused,
                  if (widget.errorText != null) WidgetState.error,
                  if (!enabled) WidgetState.disabled,
                });
                final look = MacOs9StyleOf(layers, states);
                return MacOs9Paint(
                  minSize: (24, least),
                  painter: (canvas) => macOs9FieldFace(
                    canvas,
                    0,
                    0,
                    canvas.width,
                    canvas.height,
                    theme.colors,
                    states: states,
                    color: look.backgroundColor ?? theme.colors.field,
                  ),
                  child: child,
                );
              },
              child: macOs9Padding(
                context,
                RawWrap(
                  spacing: grid.size(touched ? 6 : 4),
                  runSpacing: grid.size(touched ? 6 : 3),
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ...tags,
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth: tags.isEmpty ? double.infinity : 72,
                      ),
                      child: macOs9Padding(
                        context,
                        IntrinsicWidth(child: field),
                        top: above,
                        bottom: high - line - above,
                      ),
                    ),
                  ],
                ),
                start: tags.isEmpty ? (touched ? 10 : 5) : room,
                top: room,
                end: touched ? 10 : 5,
                bottom: room,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final MacOs9Picture _cross = MacOs9Picture(const [
  'I...I',
  '.I.I.',
  '..I..',
  '.I.I.',
  'I...I',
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
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors, s = c.shades;
    final grid = MacOs9Grid.of(context);
    final touched = MacOs9Theme.isTouched(context);
    final look = MacOs9StyleOf(
      [style, theme.tagStyle],
      {if (focused) WidgetState.focused, if (!enabled) WidgetState.disabled},
    );
    final text = look.text(theme.textTheme.list);
    final ink = !enabled
        ? c.disabledText
        : look.foregroundColor ?? (focused ? c.onPressed : c.text);
    final times = macOs9TimesOf(context, text);
    final cross = (touched ? 18 : 11) * times;
    return MacOs9Paint(
      minSize: (0, height),
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        final line = enabled ? macOs9BoxLine(c) : s[8];
        canvas
          ..rect(1, 0, w - 2, h, line)
          ..rect(0, 1, w, h - 2, line)
          ..rect(
            1,
            1,
            w - 2,
            h - 2,
            look.backgroundColor ?? (focused ? c.highlight : c.face),
          );
        if (enabled && !focused) {
          canvas
            ..rect(1, 1, w - 3, 1, s[15])
            ..rect(1, 1, 1, h - 3, s[15])
            ..rect(2, h - 2, w - 3, 1, s[9])
            ..rect(w - 2, 2, 1, h - 3, s[9]);
        }
        final side = (touched ? 2 : 1) * times;
        canvas.picture(
          _cross,
          w - cross - 2 + (cross - 5 * side) ~/ 2,
          (h - 5 * side) ~/ 2,
          c,
          color: ink,
          times: side,
        );
      },
      child: MacOs9Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: macOs9Padding(
              context,
              macOs9Label(Text(words), style: text, color: ink),
              start: touched ? 8 : 5,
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
