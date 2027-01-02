import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field_button.dart';
import 'text_field.dart';

/// A text field to search with. Its button, and Escape, clear it.
///
/// ```dart
/// Win95SearchField(
///   hintText: 'Find a task',
///   onChanged: (words) => setState(() => search = words),
/// )
/// ```
///
/// {@category Forms}
class Win95SearchField extends StatefulWidget {
  /// A search field.
  const Win95SearchField({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.semanticLabel,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.autofocus = false,
    this.style,
  });

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it, as in a [Win95TextField].
  final String? labelText;

  /// Grey text in it while it is empty.
  final String? hintText;

  /// The name for a screen reader, when there is no [labelText]; null is
  /// "Search" in the app's language.
  final String? semanticLabel;

  /// Called as the text changes, also when it is cleared.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user presses Enter.
  final ValueChanged<String>? onSubmitted;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [Win95ThemeData.textFieldStyle], as for a
  /// [Win95TextField].
  final Win95Style? style;

  @override
  State<Win95SearchField> createState() => _Win95SearchFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}

class _Win95SearchFieldState extends State<Win95SearchField> {
  TextEditingController? _own;

  TextEditingController get _text =>
      widget.controller ?? (_own ??= TextEditingController());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  void _clear() {
    _text.clear();
    widget.onChanged?.call('');
  }

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    return RawEscapeClears(
      child: ListenableBuilder(
        listenable: _text,
        builder: (context, _) => Win95TextField(
          controller: _text,
          focusNode: widget.focusNode,
          labelText: widget.labelText,
          hintText: widget.hintText,
          semanticLabel:
              widget.semanticLabel ??
              (widget.labelText == null ? words.searchFieldLabel : null),
          leading: const _Glass(),
          trailing: _text.text.isEmpty || !widget.enabled
              ? null
              : Win95AtFieldEdge(
                  child: _Clear(
                    label: words.clearButtonTooltip,
                    onPressed: _clear,
                  ),
                ),
          textInputAction: TextInputAction.search,
          enabled: widget.enabled,
          autofocus: widget.autofocus,
          onChanged: widget.onChanged,
          onSubmitted: widget.onSubmitted,
          style: widget.style,
        ),
      ),
    );
  }
}

// A magnifying glass.
class _Glass extends StatelessWidget {
  const _Glass();

  static final Map<String, Win95Bitmap> _drawing = Win95Bitmap.layers(const [
    '...kkkkk........',
    '.kkgggggkk......',
    '.kgggwwgggk.....',
    'kgggwggggggk....',
    'kggwgggggggk....',
    'kggggggggggk....',
    '.kgggggggggk....',
    '.kkggggggkkk....',
    '...kkkkkkk.kk...',
    '...........kkk..',
    '............kkk.',
    '.............kk.',
  ]);

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    return win95Icon(
      context,
      Win95Paint(
        size: (16, 16),
        painter: (canvas) {
          for (final MapEntry(key: part, value: drawing) in _drawing.entries) {
            canvas.bitmap(drawing, 0, 2, switch (part) {
              'k' => c.fieldText,
              'w' => c.isDark ? c.fieldText : c.field,
              _ => c.isDark ? const Color(0xFF2A5A70) : const Color(0xFFA0E0FF),
            });
          }
        },
      ),
      times: win95TimesOf(context, theme.textTheme.body),
    );
  }
}

// The raised button at the end, with a cross.
class _Clear extends StatelessWidget {
  const _Clear({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final words = theme.textTheme.body;
    final times = win95TimesOf(context, words);
    final touched = Win95Theme.isTouched(context);
    return ExcludeFocus(
      child: RawButton(
        onPressed: onPressed,
        semanticLabel: label,
        mouseCursor: SystemMouseCursors.basic,
        builder: (context, states, _) {
          final pressed = states.contains(WidgetState.pressed);
          return Win95Paint(
            size: (
              win95ArrowWidth(context, words),
              touched ? grid.ceil(36) : win95LineOf(context, words) + 4,
            ),
            painter: (canvas) {
              final w = canvas.width, h = canvas.height;
              canvas.rect(0, 0, w, h, c.face);
              pressed
                  ? canvas.outline(0, 0, w, h, c.shadow)
                  : canvas.edge(Win95Edge.window, c);
              final by = pressed ? 1 : 0;
              canvas.bitmap(
                _cross,
                (w - _cross.width * times) ~/ 2 + by,
                (h - _cross.height * times) ~/ 2 + by,
                c.text,
                times: times,
              );
            },
          );
        },
      ),
    );
  }

  static final Win95Bitmap _cross = Win95Bitmap(const [
    '##....##',
    '.##..##.',
    '..####..',
    '...##...',
    '..####..',
    '.##..##.',
    '##....##',
  ]);
}
