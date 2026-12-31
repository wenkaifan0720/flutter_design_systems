import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/corners.dart';
import '../../parts/glyph_slot.dart';
import '../../parts/paint.dart';
import '../../parts/spring.dart';
import '../../parts/style_slots.dart';
import '../../theme.dart';
import '../text-field/text_field.dart';

/// A text field to search, with a button.
///
/// The button and the search key of the keyboard both call [onSubmitted].
///
/// ```dart
/// CivicSearchField(
///   labelText: 'Search applications',
///   helperText: 'A reference, a registration or a street',
///   onSubmitted: (words) => setState(() => query = words),
/// )
/// ```
class CivicSearchField extends StatefulWidget {
  /// A field to search.
  const CivicSearchField({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.helperText,
    this.hintText,
    this.buttonLabel,
    this.enabled = true,
    this.autofocus = false,
    this.onChanged,
    this.onSubmitted,
    this.style,
    this.buttonStyle,
  });

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// {@macro civic.focusNode}
  final FocusNode? focusNode;

  /// The label; "Search" in the app's language when null.
  final String? labelText;

  /// The help text under the label.
  final String? helperText;

  /// Shown while it is empty.
  final String? hintText;

  /// The name of the button for a screen reader; "Search" in the app's language
  /// when null.
  final String? buttonLabel;

  /// Whether it can be used.
  final bool enabled;

  /// {@macro civic.autofocus}
  final bool autofocus;

  /// Called with the text while it changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text to search for; null disables the button.
  final ValueChanged<String>? onSubmitted;

  /// The style of the field, over [CivicThemeData.textFieldStyle].
  final CivicStyle? style;

  /// The style of the button, over [CivicThemeData.searchButtonStyle].
  ///
  /// Uses only `fill`, `foreground`, `shape`, `borderRadius`, `corners` and
  /// `iconSize`.
  final CivicStyle? buttonStyle;

  @override
  State<CivicSearchField> createState() => _CivicSearchFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<TextEditingController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('buttonLabel', buttonLabel, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onSubmitted',
          onSubmitted,
        ),
      )
      ..add(DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null))
      ..add(
        DiagnosticsProperty<CivicStyle>(
          'buttonStyle',
          buttonStyle,
          defaultValue: null,
        ),
      );
  }
}

class _CivicSearchFieldState extends State<CivicSearchField> {
  TextEditingController? _own;
  TextEditingController get _controller =>
      widget.controller ?? (_own ??= TextEditingController());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  void _search() => widget.onSubmitted?.call(_controller.text);

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context).searchFieldLabel;
    final submit = widget.onSubmitted;
    return RawEscapeClears(
      child: CivicTextField(
        controller: _controller,
        focusNode: widget.focusNode,
        labelText: widget.labelText ?? words,
        helperText: widget.helperText,
        hintText: widget.hintText,
        enabled: widget.enabled,
        autofocus: widget.autofocus,
        keyboardType: TextInputType.text,
        textInputAction: TextInputAction.search,
        onChanged: widget.onChanged,
        onSubmitted: submit,
        style: widget.style,
        suffixIcon: _SearchButton(
          label: widget.buttonLabel ?? words,
          onPressed: widget.enabled && submit != null ? _search : null,
          style: widget.buttonStyle,
          fieldStyle: widget.style,
        ),
      ),
    );
  }
}

/// The button of the field.
class _SearchButton extends StatelessWidget {
  const _SearchButton({
    required this.label,
    required this.onPressed,
    required this.style,
    required this.fieldStyle,
  });

  final String label;
  final VoidCallback? onPressed;
  final CivicStyle? style;

  // The field's own style: the button stands at its end, in its corners.
  final CivicStyle? fieldStyle;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    return RawButton(
      onPressed: onPressed,
      semanticLabel: label,
      mouseCursor: onPressed == null
          ? SystemMouseCursors.basic
          : SystemMouseCursors.click,
      builder: (context, states, _) {
        final disabled = states.contains(WidgetState.disabled);
        final so = RawStyleOf([style, t.searchButtonStyle], states);
        // Over the field's end edge: the field's end corners, square at its
        // start, unless its own style shapes it.
        final field = RawStyleOf([fieldStyle, t.textFieldStyle], const {});
        final own = civicFieldOutline(
          t,
          field,
          most: civicGrownControlHeightOf(context, field) / 2,
        );
        final shape =
            civicNestedOutline(t, style, states) ??
            (own == null ? null : civicSeamed(own, start: false));
        return CivicSpringValue(
          value: states.contains(WidgetState.pressed)
              ? 1
              : states.contains(WidgetState.hovered)
              ? 0.5
              : 0,
          role: CivicMotionRole.press,
          effects: true,
          builder: (context, press, _) => CivicSpringValue(
            value: states.contains(WidgetState.focused) ? 1 : 0,
            role: CivicMotionRole.focus,
            effects: true,
            builder: (context, focus, _) => CustomPaint(
              painter: CivicSurfacePainter(
                fill:
                    so.backgroundColor ??
                    (disabled
                        ? t.disabledFill
                        : Color.lerp(t.action, t.actionEdge, press)!),
                edgeColor: t.onFocus,
                edgeHeight: 0,
                press: 0,
                focus: focus,
                focusColor: t.focus,
                barColor: t.focusBar,
                shape: shape,
                textDirection: Directionality.of(context),
              ),
              child: Center(
                child: CivicGlyph(
                  RawGlyph.search,
                  size: so.iconSize ?? _glyph,
                  color: Color.lerp(
                    so.foregroundColor ??
                        (disabled ? t.textDisabled : t.onAction),
                    t.onFocus,
                    disabled ? 0 : focus,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// The size of the icon.
  static const double _glyph = 24;
}
