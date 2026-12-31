/// What Claymorphism's fields share: the surface, the text input, the label and
/// the messages.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:ui_core/ui_core.dart';

import '../surface.dart';
import '../text_field.dart' show ClayFieldLabel;
import '../theme.dart';
import 'slot.dart';
import 'corners.dart';
import 'field_text.dart';
import 'error_rims.dart';
import 'pointed_well.dart';
import '../text_selection.dart';

/// The surface of a field in its [states]. [fill] is its colour, and [edge]
/// that of its light with the focus.
ClaySurfaceDecoration clayEntryDecoration(
  ClayThemeData theme,
  Set<WidgetState> states, {
  Color? fill,
  Color? edge,
  double? radius,
}) {
  final c = theme.colors;
  final error = states.contains(WidgetState.error);
  final enabled = !states.contains(WidgetState.disabled);
  final focused = states.contains(WidgetState.focused);
  final face = ClaySurfaceDecoration.well(
    c,
    color: fill,
    radius: radius ?? theme.shapeScheme.corners.medium,
  );
  return clayErrorFace(
    // Off, the well fills nearly level with the ground.
    face.copyWith(shadeOpacity: enabled ? null : face.shadeOpacity * 0.4),
    c,
    error: error,
    focused: focused,
    focusColor: edge ?? c.focus,
  );
}

/// Calls [builder] again when [focusNode] gets or loses the focus.
class ClayOnFocus extends StatelessWidget {
  /// A builder for [focusNode].
  const ClayOnFocus({
    super.key,
    required this.focusNode,
    required this.builder,
  });

  /// The focus node.
  final FocusNode focusNode;

  /// Builds the content, with whether [focusNode] has the focus.
  final Widget Function(BuildContext context, bool focused) builder;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: focusNode,
    builder: (context, _) => builder(context, focusNode.hasFocus),
  );
}

/// The text input of Clay's fields.
class ClayEntryText extends StatelessWidget {
  /// An input with [controller] and [focusNode].
  const ClayEntryText({
    super.key,
    required this.controller,
    required this.focusNode,
    this.hintText,
    this.hint,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.obscureText = false,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.autofillHints,
    this.semanticLabel,
    this.textStyle,
    this.textAlign = TextAlign.start,
    this.minHeight,
    this.mergeSemantics = true,
  });

  /// The text.
  final TextEditingController controller;

  /// The focus node.
  final FocusNode focusNode;

  /// Shown while it is empty.
  final String? hintText;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called on Enter, for a field that then loses the focus.
  final ValueChanged<String>? onSubmitted;

  /// Called on Enter, for a field that keeps the focus. Don't give it with
  /// [onSubmitted].
  final VoidCallback? onEditingComplete;

  /// Whether the text is hidden, such as a password.
  final bool obscureText;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the text can be selected but not changed.
  final bool readOnly;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// The action button of the on-screen keyboard.
  final TextInputAction? textInputAction;

  /// Rules for what can be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// What the platform can fill in.
  final Iterable<String>? autofillHints;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The text style; what it leaves out comes from the theme.
  final TextStyle? textStyle;

  /// How the text is aligned.
  final TextAlign textAlign;

  /// The height of the area that can be pressed; null uses the height of a
  /// control.
  final double? minHeight;

  /// Whether the name and the text are one item for a screen reader. Set it to
  /// false in a [ClayFieldDecorator] with a button beside the input, such as
  /// for a password.
  final bool mergeSemantics;

  @override
  Widget build(BuildContext context) {
    assert(
      onSubmitted == null || onEditingComplete == null,
      'A field takes Enter in onSubmitted (it gives up the focus) or in '
      'onEditingComplete (it keeps it), never both.',
    );
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final words = theme.textTheme.body
        .merge(textStyle)
        .copyWith(color: enabled ? c.text : c.textDisabled);
    // One node for its name and its text, as high as the field and not as its
    // line; never spread onto what holds it (a list's header below).
    return _merged(
      RawCapCenter(
        capHeightFactor: ClayTheme.of(context).capHeightFactor,
        child: RawTextEntryBox(
          minHeight: minHeight ?? clayGrownHeight(context, theme.controlHeight),
          controller: controller,
          hint: switch (hint ?? (hintText == null ? null : Text(hintText!))) {
            final shown? => claySlot(
              shown,
              words.copyWith(color: enabled ? c.textSecondary : c.textDisabled),
              (w, s) => Text(
                w,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: textAlign,
                style: s,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            null => null,
          },
          child: Semantics(
            label: semanticLabel,
            hint: hintText ?? clayTextOf(hint),
            child: RawTextField(
              controller: controller,
              focusNode: focusNode,
              style: clayFieldBaseStyle(theme).merge(words),
              textAlign: textAlign,
              cursorColor: c.accentText,
              cursorWidth: 2,
              cursorRadius: const Radius.circular(1),
              obscureText: obscureText,
              keyboardType: keyboardType,
              textInputAction: textInputAction,
              inputFormatters: inputFormatters,
              autofillHints: autofillHints,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              onEditingComplete: onEditingComplete,
              enabled: enabled,
              readOnly: readOnly,
              autofocus: autofocus,
              selectionColor: c.accent.withValues(alpha: 0.32),
              keyboardAppearance: c.brightness,
              contextMenuBuilder: ClayTextSelectionMenu.editable,
              selectionControls: ClayTextSelectionControls.forPlatform(
                defaultTargetPlatform,
              ),
              magnifierConfiguration: ClayTextMagnifier.configuration,
            ),
          ),
        ),
      ),
    );
  }

  Widget _merged(Widget child) =>
      mergeSemantics ? MergeSemantics(child: child) : child;
}

/// A field of one line: [leading], the text and [trailing]. A press anywhere on
/// it puts the cursor into the text.
class ClayEntryWell extends StatelessWidget {
  /// A field around [child].
  const ClayEntryWell({
    super.key,
    required this.decoration,
    required this.child,
    this.focusNode,
    this.enabled = true,
    this.leading,
    this.trailing,
    this.height,
    this.style,
  });

  /// How the surface is drawn; [clayEntryDecoration] gives that of a text
  /// field.
  final ClaySurfaceDecoration decoration;

  /// The text ([ClayEntryText]).
  final Widget child;

  /// The focus node of the text, which gets the focus when the field is
  /// pressed.
  final FocusNode? focusNode;

  /// Whether it can be used.
  final bool enabled;

  /// An icon before the text.
  final Widget? leading;

  /// A button or a unit after the text.
  final Widget? trailing;

  /// The height; null uses the height of a control.
  final double? height;

  /// The style, for the size of the field, the space round its text and the
  /// size of the icon.
  final RawStyleOf? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = style;
    final box = BoxConstraints.tightFor(
      height: height ?? clayGrownHeight(context, theme.controlHeight),
    );
    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.text : SystemMouseCursors.basic,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: enabled ? focusNode?.requestFocus : null,
        child: ConstrainedBox(
          constraints: layered?.boxOf(box) ?? box,
          child: ClayPointedWell(
            enabled: enabled,
            decoration: decoration,
            child: Row(
              children: [
                if (leading != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: ClaySpacing.regular,
                    ),
                    child: IconTheme.merge(
                      data: IconThemeData(
                        size: layered?.iconSize ?? 20,
                        color: enabled ? c.textSecondary : c.textDisabled,
                      ),
                      child: leading!,
                    ),
                  ),
                Expanded(
                  child: Padding(
                    padding:
                        layered?.padding(Directionality.of(context)) ??
                        EdgeInsetsDirectional.only(
                          start: leading == null
                              ? ClaySpacing.regular
                              : ClaySpacing.medium,
                          end: trailing == null
                              ? ClaySpacing.regular
                              : ClaySpacing.tight,
                        ),
                    child: child,
                  ),
                ),
                if (trailing != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      end: ClaySpacing.tight,
                    ),
                    child: trailing,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A line between the text of a field and a widget beside it.
class ClayWellSeam extends StatelessWidget {
  /// A line of the given [height].
  const ClayWellSeam({super.key, this.height = 24});

  /// The height.
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = ClayTheme.of(context).colors;
    return SizedBox(
      width: 2,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Color.lerp(c.well, c.track, 0.7),
          borderRadius: BorderRadius.circular(1),
        ),
      ),
    );
  }
}

/// The label above a control, and the help text or the error text below it, for
/// a control of your own. A screen reader reads them together with the control.
///
/// ```dart
/// ClayFieldDecorator(labelText: 'Habit name', helperText: 'Shown on Today', child: ClayEntryWell(decoration: decoration, child: field))
/// ```
class ClayFieldDecorator extends StatelessWidget {
  /// A label and a message for [child].
  const ClayFieldDecorator({
    super.key,
    required this.child,
    this.labelText,
    this.label,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.enabled = true,
    this.focusNode,
    this.end,
    this.style,
  });

  /// The control.
  final Widget child;

  /// The label above it.
  final String? labelText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// The help text under it.
  final String? helperText;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// A widget in place of [errorText].
  final Widget? error;

  /// Whether it can be used.
  final bool enabled;

  /// The focus node of the control. Dispose it yourself.
  final FocusNode? focusNode;

  /// A widget at the end of the line below the control, such as a counter.
  final Widget? end;

  /// The style of the text below the control; it overrides
  /// [ClayThemeData.fieldMessageStyle]. An error keeps its red. Uses only
  /// `foregroundColor`, `padding` and `textStyle`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final labelWords = labelText ?? clayTextOf(label);
    return RawInputDecorator(
      labelText: labelWords,
      helperText: helperText ?? clayTextOf(helper),
      errorText: errorText ?? clayTextOf(error),
      isError: error != null,
      enabled: enabled,
      focusNode: focusNode,
      builder: (context, parts) {
        // Words given as a Text go through the decorator (a screen reader
        // hears them); any other widget is drawn as given.
        final errorShown = clayFieldText(error, parts.error);
        final words =
            errorShown ??
            (errorText == null ? clayFieldText(helper, parts.helper) : null);
        Widget? message;
        if (words != null) {
          final error = errorShown != null;
          final layered = RawStyleOf(
            [style, theme.fieldMessageStyle],
            {if (error) WidgetState.error},
          );
          final face = theme.textTheme.secondary.merge(layered.textStyle);
          message = Padding(
            padding:
                layered.padding(Directionality.of(context)) ??
                const EdgeInsetsDirectional.only(
                  top: ClaySpacing.small,
                  start: ClayMetrics.fieldInset,
                  end: ClayMetrics.fieldInset,
                ),
            child: DefaultTextStyle(
              style: error
                  ? face.copyWith(color: c.dangerText)
                  : layered.foregroundColor == null
                  ? face
                  : face.copyWith(color: layered.foregroundColor),
              child: words,
            ),
          );
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (label ?? (labelText == null ? null : Text(labelText!))
                case final shown?)
              ExcludeSemantics(child: ClayFieldLabel(shown, enabled: enabled)),
            parts.control,
            if (end == null)
              ?message
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: message ?? const SizedBox.shrink()),
                  end!,
                ],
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
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('helper', helper, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('error', error, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}
