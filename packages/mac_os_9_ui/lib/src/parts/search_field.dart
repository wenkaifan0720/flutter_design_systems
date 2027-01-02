import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'bevel_button.dart';
import 'common.dart';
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
              : _Clear(label: words.clearButtonTooltip, onPressed: _clear),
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

// The small button at the end, with a cross.
class _Clear extends StatelessWidget {
  const _Clear({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  static final MacOs9Picture _cross = MacOs9Picture(const [
    'II...II',
    '.II.II.',
    '..III..',
    '.II.II.',
    'II...II',
  ]);

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final times = macOs9TimesOf(context, theme.textTheme.list);
    final touched = MacOs9Theme.isTouched(context);
    final side = touched ? math.max(22, 11 * times) : 15 * times;
    return ExcludeFocus(
      child: RawTapTargetPadding(
        child: RawButton(
          onPressed: onPressed,
          semanticLabel: label,
          mouseCursor: SystemMouseCursors.basic,
          builder: (context, states, _) {
            final pressed = states.contains(WidgetState.pressed);
            return MacOs9Paint(
              size: (side, side),
              painter: (canvas) {
                macOs9BevelFace(canvas, c, pressed: pressed);
                canvas.picture(
                  _cross,
                  (side - _cross.width * times) ~/ 2,
                  (side - _cross.height * times) ~/ 2,
                  c,
                  times: times,
                  color: pressed ? c.onPressed : null,
                );
              },
            );
          },
        ),
      ),
    );
  }
}
