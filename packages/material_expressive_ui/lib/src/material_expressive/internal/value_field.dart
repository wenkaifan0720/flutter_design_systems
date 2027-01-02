/// What the fields for a phone number and for an amount share.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../components/select.dart';
import '../components/text_fields.dart';
import '../parts/cap_label.dart';
import '../parts/field_node.dart';
import '../parts/state_container.dart';
import '../spacing.dart';
import '../theme.dart';

/// A text field with a country or a currency before its text or after it.
class ExpressiveValueField extends StatefulWidget {
  /// A field for the text of [controller].
  const ExpressiveValueField({
    required this.controller,
    required this.focusNode,
    required this.enabled,
    required this.readOnly,
    required this.keyboardType,
    required this.inputFormatters,
    this.autofillHints,
    this.textInputAction,
    this.autofocus = false,
    this.textDirection,
    required this.kind,
    this.style,
    required this.rounded,
    required this.tonal,
    this.labelText,
    this.semanticLabel,
    this.hintText,
    this.helperText,
    this.noticeText,
    this.errorText,
    required this.sign,
    required this.signLabel,
    this.signFirst = true,
    this.buttonBuilder,
    super.key,
  });

  /// The controller of the text.
  final TextEditingController controller;

  /// The focus node of the text.
  final FocusNode focusNode;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the text can be selected but not changed.
  final bool readOnly;

  /// The keyboard to show.
  final TextInputType keyboardType;

  /// What writes the text while it is typed.
  final List<TextInputFormatter> inputFormatters;

  /// What autofill can offer.
  final Iterable<String>? autofillHints;

  /// The button for done on an on-screen keyboard.
  final TextInputAction? textInputAction;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The direction of the text and its sign; that of the app when null.
  final TextDirection? textDirection;

  /// Whether it is filled or has a border.
  final ExpressiveTextFieldKind kind;

  /// Its style, over the theme's.
  final ExpressiveComponentThemeData? style;

  /// Whether it has round ends.
  final bool rounded;

  /// Whether it has the tonal colours.
  final bool tonal;

  /// The label.
  final String? labelText;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// What may be wrong, in place of [helperText].
  final String? noticeText;

  /// What is wrong.
  final String? errorText;

  /// The country or the currency, as it is shown.
  final String sign;

  /// What a screen reader says for [sign].
  final String signLabel;

  /// Whether [sign] is before the text.
  final bool signFirst;

  /// Builds an [ExpressiveFieldOpener] in place of [sign]. It is given the width of
  /// the field, for the list that hangs from it.
  final Widget Function(BuildContext context, double Function() fieldWidth)?
  buttonBuilder;

  @override
  State<ExpressiveValueField> createState() => _ExpressiveValueFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('sign', sign))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'readOnly'));
  }
}

class _ExpressiveValueFieldState extends State<ExpressiveValueField> {
  final GlobalKey _field = GlobalKey();

  double _width() =>
      (_field.currentContext?.findRenderObject() as RenderBox?)?.size.width ??
      0;

  @override
  Widget build(BuildContext context) {
    final button = widget.buttonBuilder;
    final notice = widget.noticeText;
    // Between the sign and the text: more than Material has after a "$", as it
    // can be letters too, such as "CHF".
    final sign = button != null
        ? null
        : Semantics(
            container: true,
            label: widget.signLabel,
            excludeSemantics: true,
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                start: widget.signFirst ? 0 : ExpressiveSpacing.s4,
                end: widget.signFirst ? ExpressiveSpacing.s4 : 0,
              ),
              child: Text(widget.sign, maxLines: 1),
            ),
          );
    return ExpressiveFieldSide(
      button: button == null
          ? null
          : Builder(builder: (context) => button(context, _width)),
      isStart: widget.signFirst,
      textDirection: widget.textDirection,
      child: ExpressiveTextField(
        key: _field,
        controller: widget.controller,
        focusNode: widget.focusNode,
        enabled: widget.enabled,
        readOnly: widget.readOnly,
        autofocus: widget.autofocus,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        inputFormatters: widget.inputFormatters,
        autofillHints: widget.autofillHints,
        kind: widget.kind,
        style: widget.style,
        rounded: widget.rounded,
        tonal: widget.tonal,
        labelText: widget.labelText,
        semanticLabel: widget.semanticLabel,
        // The button stands where the large label would.
        alwaysMinimizeLabel: button != null,
        hintText: widget.hintText,
        prefix: widget.signFirst ? sign : null,
        suffix: widget.signFirst ? null : sign,
        helperText: notice == null ? widget.helperText : null,
        helper: notice == null
            ? null
            : Text(
                notice,
                style: TextStyle(
                  color: context.expressiveTheme.status.warning.color,
                ),
              ),
        errorText: widget.errorText,
      ),
    );
  }
}

/// A button in a field that opens a list: the country of a phone number, or the
/// currency of an amount.
class ExpressiveFieldOpener extends StatelessWidget {
  /// A button with [text].
  const ExpressiveFieldOpener(
    this.text, {
    required this.semanticLabel,
    required this.rounded,
    required this.isOpen,
    required this.onPressed,
    this.isFirst = true,
    super.key,
  });

  /// What is shown, before an arrow.
  final String text;

  /// What a screen reader says.
  final String semanticLabel;

  /// Whether the field has round ends.
  final bool rounded;

  /// Whether the list is open.
  final bool isOpen;

  /// Opens or closes the list; null disables the button.
  final VoidCallback? onPressed;

  /// Whether it is before the text.
  final bool isFirst;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    // That of a prefix, from the field.
    final words = DefaultTextStyle.of(context).style;
    final ink = words.color ?? t.colors.onSurfaceVariant;
    return RawButton(
      onPressed: onPressed,
      expanded: isOpen,
      semanticLabel: semanticLabel,
      excludeSemantics: true,
      mouseCursor: WidgetStateMouseCursor.adaptiveClickable,
      builder: (context, states, _) => Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          isFirst ? ExpressiveSpacing.s4 : ExpressiveSpacing.s8,
          ExpressiveSpacing.s4,
          isFirst ? ExpressiveSpacing.s8 : ExpressiveSpacing.s4,
          ExpressiveSpacing.s4,
        ),
        child: ExpressiveStateContainer(
          states: states,
          shape: rounded ? t.shapes.full : t.shapes.small,
          color: ink.withAlpha(0),
          contentColor: ink,
          focusInward: true,
          child: Padding(
            // The text begins where that of another field does.
            padding: EdgeInsetsDirectional.only(
              start: isFirst ? ExpressiveSpacing.s12 : ExpressiveSpacing.s8,
              end: ExpressiveSpacing.s4,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                expressiveCapLabel(Text(text, maxLines: 1, style: words)),
                ExpressiveSelectTrailingIcon(
                  expanded: isOpen,
                  style: ExpressiveComponentThemeData(
                    foregroundColor: WidgetStatePropertyAll(ink),
                    iconSize: const WidgetStatePropertyAll(
                      ExpressiveSpacing.s20,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('text', text))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(FlagProperty('isOpen', value: isOpen, ifTrue: 'open'))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onPressed', onPressed));
  }
}
