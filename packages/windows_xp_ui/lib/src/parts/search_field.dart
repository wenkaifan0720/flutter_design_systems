import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'looks.dart';
import 'panel_looks.dart';
import 'text_field.dart';

/// A text field to search with. Its button, and Escape, clear it.
///
/// ```dart
/// WinXpSearchField(
///   hintText: 'Find a task',
///   onChanged: (words) => setState(() => search = words),
/// )
/// ```
///
/// {@category Forms}
class WinXpSearchField extends StatefulWidget {
  /// A search field.
  const WinXpSearchField({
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

  /// The label above it, as in a [WinXpTextField].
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

  /// Its style, over [WinXpThemeData.textFieldStyle], as for a
  /// [WinXpTextField].
  final WinXpStyle? style;

  @override
  State<WinXpSearchField> createState() => _WinXpSearchFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(
        DiagnosticsProperty<WinXpStyle>('style', style, defaultValue: null),
      );
  }
}

class _WinXpSearchFieldState extends State<WinXpSearchField> {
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
        builder: (context, _) => WinXpTextField(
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
          style: widget.style,
        ),
      ),
    );
  }
}

// A magnifying glass.
class _Glass extends StatelessWidget {
  const _Glass();

  @override
  Widget build(BuildContext context) {
    final theme = WinXpTheme.of(context);
    final glass = winXpGlassSign(theme.colors);
    return winXpIcon(
      context,
      WinXpPaint(
        size: const (16, 16),
        painter: (canvas) => canvas.surface(glass, directional: false),
      ),
      times: winXpTimesOf(context, theme.textTheme.body),
    );
  }
}

// The cross at the end. Under the pointer it is a button, as on a tool bar.
class _Clear extends StatelessWidget {
  const _Clear({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final grid = WinXpGrid.of(context);
    final words = theme.textTheme.body;
    final times = winXpTimesOf(context, words);
    final touched = WinXpTheme.isTouched(context);
    return ExcludeFocus(
      child: RawButton(
        onPressed: onPressed,
        semanticLabel: label,
        mouseCursor: SystemMouseCursors.basic,
        builder: (context, states, _) {
          final pressed = states.contains(WidgetState.pressed);
          final hovered = states.contains(WidgetState.hovered);
          final cross = winXpCrossSign(
            pressed || hovered ? c.fieldText : c.secondaryText,
          );
          return WinXpPaint(
            size: (
              touched ? 36 : 17 * times,
              touched ? grid.ceil(36) : winXpLineOf(context, words) + 4,
            ),
            painter: (canvas) {
              final w = canvas.width, h = canvas.height;
              if (pressed || hovered) {
                canvas.surface(winXpToolLook(c, pressed: pressed));
              }
              canvas.surface(
                cross,
                area: (
                  x: (w - 9 * times) ~/ 2,
                  y: (h - 9 * times) ~/ 2,
                  w: 9,
                  h: 9,
                ),
                times: times,
                directional: false,
              );
            },
          );
        },
      ),
    );
  }
}
