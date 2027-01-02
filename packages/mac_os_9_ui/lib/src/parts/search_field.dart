import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field_button.dart';
import 'text_field.dart';

/// A text field to search with. Its button, and Escape, clear it.
///
/// ```dart
/// MacOs9SearchField(
///   hintText: 'Find a task',
///   onChanged: (words) => setState(() => search = words),
/// )
/// ```
///
/// {@category Forms}
class MacOs9SearchField extends StatefulWidget {
  /// A search field.
  const MacOs9SearchField({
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

  /// The label above it, as in a [MacOs9TextField].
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

  /// Its style, over [MacOs9ThemeData.textFieldStyle], as for a
  /// [MacOs9TextField].
  final MacOs9Style? style;

  @override
  State<MacOs9SearchField> createState() => _MacOs9SearchFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}

class _MacOs9SearchFieldState extends State<MacOs9SearchField> {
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
        builder: (context, _) => MacOs9TextField(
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
              : ExcludeFocus(
                  child: MacOs9FieldButton(
                    picture: _cross,
                    semanticLabel: words.clearButtonTooltip,
                    onPressed: _clear,
                  ),
                ),
          textInputAction: TextInputAction.search,
          enabled: widget.enabled,
          autofocus: widget.autofocus,
          onChanged: widget.onChanged,
          onSubmitted: widget.onSubmitted,
          // In the letters of the list below it.
          style: MacOs9Style(
            textStyle: WidgetStatePropertyAll(
              MacOs9Theme.of(context).textTheme.list,
            ),
          ).merge(widget.style),
        ),
      ),
    );
  }
}

// A magnifying glass.
class _Glass extends StatelessWidget {
  const _Glass();

  static final MacOs9Picture _drawing = MacOs9Picture(const [
    '...IIII......',
    '.IILLLLII....',
    '.ILffLLLI....',
    'ILffLLLLLI...',
    'ILfLLLLLLI...',
    'ILLLLLLLLI...',
    'ILLLLLLLLI...',
    '.ILLLLLLI....',
    '.IILLLLIII...',
    '...IIII.III..',
    '.........III.',
    '..........III',
    '...........II',
  ]);

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    return macOs9Icon(
      context,
      MacOs9Paint(
        size: (16, 16),
        painter: (canvas) => canvas.picture(_drawing, 1, 2, theme.colors),
      ),
      times: macOs9TimesOf(context, theme.textTheme.list),
    );
  }
}

final MacOs9Picture _cross = MacOs9Picture(const [
  'II...II',
  '.II.II.',
  '..III..',
  '.II.II.',
  'II...II',
]);
