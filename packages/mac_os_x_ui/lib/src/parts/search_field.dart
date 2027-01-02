import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../paint/canvas.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'icon.dart';
import 'text_field.dart';

/// A round text field to search with. Its button, and Escape, clear it.
///
/// ```dart
/// MacOsXSearchField(
///   hintText: 'Find a task',
///   onChanged: (words) => setState(() => search = words),
/// )
/// ```
///
/// {@category Forms}
class MacOsXSearchField extends StatefulWidget {
  /// A search field.
  const MacOsXSearchField({
    super.key,
    this.controller,
    this.focusNode,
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

  /// Grey text in it while it is empty.
  final String? hintText;

  /// The name for a screen reader; null is "Search" in the app's language.
  final String? semanticLabel;

  /// Called as the text changes, also when it is cleared.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user presses Return.
  final ValueChanged<String>? onSubmitted;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [MacOsXThemeData.textFieldStyle], as for a
  /// [MacOsXTextField].
  final MacOsXStyle? style;

  @override
  State<MacOsXSearchField> createState() => _MacOsXSearchFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(
        DiagnosticsProperty<MacOsXStyle>('style', style, defaultValue: null),
      );
  }
}

class _MacOsXSearchFieldState extends State<MacOsXSearchField> {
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
    final side =
        13 * macOsXScaleOf(context, MacOsXTheme.of(context).textTheme.body);
    return RawEscapeClears(
      child: MacOsXRoundField(
        child: ListenableBuilder(
          listenable: _text,
          builder: (context, _) => MacOsXTextField(
            controller: _text,
            focusNode: widget.focusNode,
            hintText: widget.hintText,
            semanticLabel: widget.semanticLabel ?? words.searchFieldLabel,
            leading: Opacity(
              opacity: widget.enabled ? 1 : .5,
              child: MacOsXIcon(MacOsXIcons.search, size: side),
            ),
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
      ),
    );
  }
}

// A grey disc with a cross.
class _Clear extends StatelessWidget {
  const _Clear({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = MacOsXTheme.of(context);
    final c = theme.colors;
    final scale = macOsXScaleOf(context, theme.textTheme.body);
    return ExcludeFocus(
      child: RawButton(
        onPressed: onPressed,
        semanticLabel: label,
        mouseCursor: SystemMouseCursors.basic,
        builder: (context, states, _) => MacOsXPaint(
          // It is pressed in all of the field's end.
          minSize: Size(20 * scale, 21 * scale),
          painter: (canvas) {
            final middle = canvas.size.center(Offset.zero);
            final arm = 2.3 * scale;
            canvas
              ..fill(
                Path()
                  ..addOval(Rect.fromCircle(center: middle, radius: 6 * scale)),
                states.contains(WidgetState.pressed)
                    ? c.text
                    : canvas.either(
                        const Color(0xFF8A8A8A),
                        const Color(0xFF8E9097),
                      ),
              )
              ..fill(
                Path.combine(
                  PathOperation.union,
                  macOsXStroke([
                    middle + Offset(-arm, -arm),
                    middle + Offset(arm, arm),
                  ], 1.5 * scale),
                  macOsXStroke([
                    middle + Offset(arm, -arm),
                    middle + Offset(-arm, arm),
                  ], 1.5 * scale),
                ),
                c.field,
              );
          },
        ),
      ),
    );
  }
}
