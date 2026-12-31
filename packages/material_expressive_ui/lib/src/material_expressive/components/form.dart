/// A field with text or buttons inside it, and a label with help and error text
/// for any control.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show TextInputAction, TextInputType;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../internal/tokens/behavior.g.dart';
import '../parts/state_container.dart';
import '../spacing.dart';
import '../component_themes.dart';
import '../theme.dart';
import 'lists.dart' show ExpressiveDivider;
import 'select.dart' show ExpressiveSelect;

/// A text field with something before or after the text, such as "https://", a
/// unit or a button to copy.
///
/// Use [ExpressiveInputGroup.text] for a text, or a small icon button.
///
/// ```dart
/// ExpressiveInputGroup(hintText: 'example.com', leading: [ExpressiveInputGroup.text('https://')])
/// ```
class ExpressiveInputGroup extends StatefulWidget {
  /// A field with [leading] and [trailing].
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

  /// The style of the frame. The theme has none for it.
  ///
  /// Doesn't use `outline`, `overlayColor`, `textStyle`, `iconSize`,
  /// `iconColor`, `alignment`, `mouseCursor`, `tapTargetSize`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final ExpressiveComponentThemeData? style;

  /// A text before or after the input, such as "kg".
  static Widget text(String text) => _AddonText(text);

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Shown while it is empty.
  final String? hintText;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// What is before the text.
  final List<Widget> leading;

  /// What is after the text.
  final List<Widget> trailing;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the value is wrong.
  final bool isError;

  /// The on-screen keyboard to show.
  final TextInputType? keyboardType;

  /// The button for done on an on-screen keyboard.
  final TextInputAction? textInputAction;

  /// Called with the new text.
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
                // As high as the frame round it.
                minHeight: math.max(
                  ExpressiveHostBehavior.minimumInteractiveComponentSize,
                  expressiveFieldHeight(context),
                ),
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

/// A label, help and error text around any control.
///
/// The label is also the control's name for a screen reader. To check several
/// fields together, put them in a `RawForm`.
///
/// ```dart
/// ExpressiveFormField(labelText: 'Notify me', helperText: 'At most once a day', child: ExpressiveSwitch(value: on, onChanged: setOn))
/// ```
class ExpressiveFormField extends StatelessWidget {
  /// A label and texts around [child].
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

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// Whether it has to be filled in. It shows an asterisk after the label; your
  /// app checks the value.
  final bool required;

  /// Whether it can be used.
  final bool enabled;

  /// The control's focus node, so that the label takes its colour for the
  /// focus.
  final FocusNode? focusNode;

  /// Whether [child] is a group of controls, such as radio buttons, and not one
  /// control.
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
