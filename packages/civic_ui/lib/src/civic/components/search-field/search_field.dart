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

/// A box to search with: a [CivicTextField] under its label with the search
/// button joined at its end, square, in the action colour, a magnifier on
/// it. The button and the keyboard's search key both search: [onSubmitted]
/// is called with the text.
///
/// The label says what is searched ("Search permits"); null says "Search"
/// in the reader's language.
///
/// Its box reads [CivicStyle] as [CivicTextField] does: [style], then
/// [CivicThemeData.textFieldStyle]. Its button reads fill and foreground
/// by state (pressed, disabled): [buttonStyle], then
/// [CivicThemeData.searchButtonStyle]; its size and the focus plate are
/// the look's.
///
/// ```dart
/// CivicSearchField(
///   labelText: 'Search applications',
///   helperText: 'A reference, a registration or a street',
///   onSubmitted: (words) => setState(() => query = words),
/// )
/// ```
class CivicSearchField extends StatefulWidget {
  /// A search box.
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

  /// The text; the field's own when null, and never disposed when given.
  final TextEditingController? controller;

  /// {@macro civic.focusNode}
  final FocusNode? focusNode;

  /// What is searched, above the box; null says "Search".
  final String? labelText;

  /// What a search can find.
  final String? helperText;

  /// Shown in the box while it is empty.
  final String? hintText;

  /// What a screen reader says for the button; null says "Search".
  final String? buttonLabel;

  /// Whether it takes input.
  final bool enabled;

  /// {@macro civic.autofocus}
  final bool autofocus;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the button or the keyboard's search key
  /// searches; null leaves the button off.
  final ValueChanged<String>? onSubmitted;

  /// Overrides for the box's look.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `shadows`.
  final CivicStyle? style;

  /// Overrides for the button's look.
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
    return CivicTextField(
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
    );
  }
}

/// The search button: the action colour's square with a magnifier; a
/// pointer over it deepens it halfway to the action's edge colour, a press
/// sinks it the whole way, a keyboard focus floods it yellow with a text-coloured
/// glyph over the text colour bar.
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

  /// The magnifier's size.
  static const double _glyph = 24;
}
