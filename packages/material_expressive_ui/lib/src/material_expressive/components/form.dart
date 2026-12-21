/// Fields ui_core's form behaviours hold, painted in the outlined text
/// field's hand: [ExpressiveInputGroup] (a field and its add-ons as one
/// control, on `RawInputGroup`) and [ExpressiveFormField] (any control
/// with its label, help and error, on `RawInputDecorator`).
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show TextInputAction, TextInputType;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../parts/state_container.dart';
import '../spacing.dart';
import '../component_themes.dart';
import '../theme.dart';
import 'lists.dart' show ExpressiveDivider;
import 'select.dart' show ExpressiveSelect;

/// A field and its add-ons as one control (shadcn's `InputGroup`): a
/// scheme's `https://` before the input, a unit or a copy button after it,
/// all inside the outlined text field's container, a hairline between each
/// add-on and the input. The container's outline is the text field's: 1dp
/// `outline`, `onSurface` under a pointer, 2dp `primary` while anything
/// inside has focus, `error` with [isError]. A press anywhere on the frame
/// focuses the input (ui_core's `RawInputGroup`).
///
/// [leading] and [trailing] hold the add-ons: text with
/// [ExpressiveInputGroup.text], or a small icon button.
///
/// ```dart
/// ExpressiveInputGroup(hintText: 'example.com', leading: [ExpressiveInputGroup.text('https://')])
/// ```
class ExpressiveInputGroup extends StatefulWidget {
  /// An input with [leading] and [trailing] add-ons.
  const ExpressiveInputGroup({
    this.controller,
    this.focusNode,
    this.hintText,
    this.semanticLabel,
    this.leading = const <Widget>[],
    this.trailing = const <Widget>[],
    this.enabled = true,
    this.isError = false,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.style,
    super.key,
  });

  /// Stateful visual overrides for the frame, as a text field's: background (backgroundColor), foreground (foregroundColor), side (side, outline) and outline (shape), per state.
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `outline`,
  /// `overlayColor`, `side`, `shape`, `corners`, `padding`, `minimumSize`,
  /// `textStyle`, `iconSize`, `iconColor`, `borderRadius`, `maximumSize`,
  /// `fixedSize`, `alignment`, `elevation`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final ExpressiveComponentThemeData? style;

  /// Text as an add-on, in `bodyLarge` `onSurfaceVariant`: a scheme, a
  /// unit, a currency.
  static Widget text(String text) => _AddonText(text);

  /// The text; one is made when null.
  final TextEditingController? controller;

  /// The input's focus; one is made when null.
  final FocusNode? focusNode;

  /// Shown while the input is empty.
  final String? hintText;

  /// What a screen reader calls the input.
  final String? semanticLabel;

  /// Add-ons before the input.
  final List<Widget> leading;

  /// Add-ons after the input.
  final List<Widget> trailing;

  /// Whether it takes input.
  final bool enabled;

  /// Whether the value is wrong: the error outline.
  final bool isError;

  /// The keyboard.
  final TextInputType? keyboardType;

  /// The keyboard's action.
  final TextInputAction? textInputAction;

  /// Each edit.
  final ValueChanged<String>? onChanged;

  /// Enter.
  final ValueChanged<String>? onSubmitted;

  @override
  State<ExpressiveInputGroup> createState() => _ExpressiveInputGroupState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextEditingController?>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode?>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('enabled', enabled, defaultValue: true))
      ..add(FlagProperty('isError', value: isError, ifTrue: 'isError'))
      ..add(
        DiagnosticsProperty<TextInputType?>(
          'keyboardType',
          keyboardType,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextInputAction?>(
          'textInputAction',
          textInputAction,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>?>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>?>.has(
          'onSubmitted',
          onSubmitted,
        ),
      );
  }
}

class _ExpressiveInputGroupState extends State<ExpressiveInputGroup> {
  TextEditingController? _ownController;
  FocusNode? _ownNode;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  FocusNode get _node =>
      widget.focusNode ??
      (_ownNode ??= FocusNode(debugLabel: 'ExpressiveInputGroup'));

  @override
  void dispose() {
    _ownController?.dispose();
    _ownNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final divider = const SizedBox(
      height: ExpressiveSpacing.s24,
      child: ExpressiveDivider(vertical: true),
    );
    // Named, the entry says its text add-ons' words after its name: merged
    // into a field's node, add-ons saying their own would come first.
    final name = widget.semanticLabel;
    final words = [
      for (final addon in [...widget.leading, ...widget.trailing])
        if (addon is _AddonText) addon.text,
    ];
    Widget said(Widget addon) => name != null && addon is _AddonText
        ? ExcludeSemantics(child: addon)
        : addon;
    return RawInputGroup(
      focusNode: _node,
      enabled: widget.enabled,
      isError: widget.isError || RawInputDecorator.isErrorOf(context),
      builder: (context, states, child) => ExpressiveFieldFrame(
        states: states,
        style: widget.style,
        child: child,
      ),
      child: Row(
        children: <Widget>[
          for (final addon in widget.leading) ...<Widget>[said(addon), divider],
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: ExpressiveSpacing.s12,
              ),
              child: ExpressiveBareField(
                controller: _controller,
                focusNode: _node,
                hintText: widget.hintText,
                semanticLabel: name == null
                    ? null
                    : [name, ...words].join('\n'),
                enabled: widget.enabled,
                keyboardType: widget.keyboardType,
                textInputAction: widget.textInputAction,
                onChanged: widget.onChanged,
                onSubmitted: widget.onSubmitted,
              ),
            ),
          ),
          for (final addon in widget.trailing) ...<Widget>[
            divider,
            said(addon),
          ],
        ],
      ),
    );
  }
}

class _AddonText extends StatelessWidget {
  const _AddonText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: ExpressiveSpacing.s12),
      child: Text(
        text,
        style: t.type.bodyLarge.copyWith(color: t.colors.onSurfaceVariant),
      ),
    );
  }
}

/// A control with its label above it and its help or error under it
/// (shadcn's `FormField`; ui_core's `RawInputDecorator`): the label in
/// `labelLarge` `onSurface` (`primary` while the control has focus, `error`
/// with [errorText]), a required field's asterisk after it, the help in
/// `bodySmall` `onSurfaceVariant` and the error in its place in `error`, as
/// a text field's supporting text. A screen reader hears the label as the
/// control's name and the error and help as its hint, once, a select whose
/// `semanticLabel` is the label's text too. Wrap the fields in ui_core's
/// `RawForm` to validate them together.
///
/// ```dart
/// ExpressiveFormField(labelText: 'Notify me', helperText: 'At most once a day', child: ExpressiveSwitch(value: on, onChanged: setOn))
/// ```
class ExpressiveFormField extends StatelessWidget {
  /// [child] labelled [labelText].
  const ExpressiveFormField({
    required this.child,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.enabled = true,
    this.focusNode,
    this.group = false,
    super.key,
  });

  /// The control.
  final Widget child;

  /// What the control is.
  final String? labelText;

  /// A line of help under it.
  final String? helperText;

  /// What is wrong; null while the value is fine.
  final String? errorText;

  /// Whether it must be filled: an asterisk after the label.
  final bool required;

  /// Whether the control takes input.
  final bool enabled;

  /// The control's focus, for the label's focused colour.
  final FocusNode? focusNode;

  /// Whether [child] is a group of controls (radios): the label names the
  /// group rather than one control.
  final bool group;

  // The name a select gives its own node, seen through the wrappers a form
  // puts round a control.
  static String? _ownName(Widget w) => switch (w) {
    ExpressiveSelect(:final semanticLabel) => semanticLabel,
    Align(:final child?) ||
    Padding(:final child?) ||
    SizedBox(:final child?) ||
    ConstrainedBox(:final child?) => _ownName(child),
    _ => null,
  };

  // A select whose button already says the label's words: the field draws
  // the label but does not say it, so it is read once, not "Format, Format".
  bool get _labelSaid {
    final own = _ownName(child)?.trim().toLowerCase();
    return own != null &&
        own.isNotEmpty &&
        own == labelText?.trim().toLowerCase();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final c = t.colors;
    return RawInputDecorator(
      labelText: _labelSaid ? null : labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      focusNode: focusNode,
      // RawInputDecorator's default for one control or several (a stepper's
      // buttons and entry keep their own nodes, and a child that names
      // itself is not named twice); a group is named as one.
      mergeSemantics: group ? false : null,
      builder: (context, parts) {
        final labelColor = !parts.enabled
            ? c.onSurface.withValues(alpha: 0.38)
            : parts.hasError
            ? c.error
            : parts.focused
            ? c.primary
            : c.onSurface;
        final words = this.labelText;
        // Unsaid by the decorator (the control says it), the label is drawn
        // here, silent.
        final labelText =
            parts.label ??
            (words == null ? null : ExcludeSemantics(child: Text(words)));
        final below = parts.error ?? parts.helper;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (labelText != null)
              Padding(
                padding: const EdgeInsets.only(bottom: ExpressiveSpacing.s8),
                child: Row(
                  children: <Widget>[
                    Flexible(
                      child: DefaultTextStyle(
                        style: t.type.labelLarge.copyWith(color: labelColor),
                        child: labelText,
                      ),
                    ),
                    if (parts.required)
                      ExcludeSemantics(
                        child: Text(
                          ' *',
                          style: t.type.labelLarge.copyWith(
                            color: parts.enabled
                                ? c.error
                                : c.onSurface.withValues(alpha: 0.38),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            parts.control,
            if (below != null)
              Padding(
                padding: const EdgeInsets.only(top: ExpressiveSpacing.s4),
                child: DefaultTextStyle(
                  style: t.type.bodySmall.copyWith(
                    color: parts.hasError ? c.error : c.onSurfaceVariant,
                  ),
                  child: below,
                ),
              ),
          ],
        );
      },
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(DiagnosticsProperty<bool>('enabled', enabled, defaultValue: true))
      ..add(
        DiagnosticsProperty<FocusNode?>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('group', value: group, ifTrue: 'group'));
  }
}
