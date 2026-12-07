/// What Clay's typed-in fields share: the well a line of words is typed in,
/// and the input itself, with no decoration of its own.
library;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:ui_core/ui_core.dart';

import '../surface.dart';
import '../text_field.dart' show ClayFieldLabel;
import '../theme.dart';
import 'slot.dart';
import 'corners.dart';
import 'field_text.dart';
import '../text_selection.dart';

/// The well a field is typed in, for its [states] (focused, disabled,
/// error): the text field's own, coloured by [fill] and rimmed by [edge]
/// when a style gives them.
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
  return face.copyWith(
    // Off, the well fills nearly level with the ground.
    shadeOpacity: enabled ? null : face.shadeOpacity * 0.4,
    focusColor: error ? c.danger : (edge ?? c.focus),
    focus: focused || error ? 1 : 0,
  );
}

/// The same as [clayEntryDecoration].
@Deprecated('Use clayEntryDecoration. This was deprecated in clay_ui 4.1.0.')
ClaySurfaceDecoration clayEntryFace(
  ClayThemeData theme,
  Set<WidgetState> states, {
  Color? fill,
  Color? edge,
  double? radius,
}) =>
    clayEntryDecoration(theme, states, fill: fill, edge: edge, radius: radius);

/// Keeps [builder] rebuilt as [focusNode] gains and loses the focus.
class ClayOnFocus extends StatelessWidget {
  /// Rebuilds [builder] with [focusNode]'s focus.
  const ClayOnFocus({
    super.key,
    required this.focusNode,
    required this.builder,
  });

  /// The focus it follows.
  final FocusNode focusNode;

  /// Builds with whether [focusNode] has the focus.
  final Widget Function(BuildContext context, bool focused) builder;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: focusNode,
    builder: (context, _) => builder(context, focusNode.hasFocus),
  );
}

/// A line of words typed into a Clay well: Clay's body style, the coral
/// caret, the hint in second text colour, centred on the line's capitals.
class ClayEntryText extends StatelessWidget {
  /// An input over [controller] and [focusNode].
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

  /// The focus.
  final FocusNode focusNode;

  /// What the empty field says.
  final String? hintText;

  /// The hint in the empty field, as a widget. Used over [hintText].
  final Widget? hint;

  /// Each change of the text.
  final ValueChanged<String>? onChanged;

  /// Enter, for a field that gives up the focus after it.
  final ValueChanged<String>? onSubmitted;

  /// Enter, for a field that keeps the focus after it (a combobox, a tag
  /// input, the palette's search): never given with [onSubmitted].
  final VoidCallback? onEditingComplete;

  /// Whether the text is hidden (a password).
  final bool obscureText;

  /// Whether it takes input.
  final bool enabled;

  /// Whether its text can be read and copied but not changed.
  final bool readOnly;

  /// Whether it takes the focus when it first shows.
  final bool autofocus;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// The keyboard's action key.
  final TextInputAction? textInputAction;

  /// What the text may be.
  final List<TextInputFormatter>? inputFormatters;

  /// What autofill may offer.
  final Iterable<String>? autofillHints;

  /// What a screen reader calls the field.
  final String? semanticLabel;

  /// Over Clay's body style.
  final TextStyle? textStyle;

  /// Where the text stands on the line.
  final TextAlign textAlign;

  /// How tall the editable stands, its line centred in it; null: a
  /// control's height. The editable is what a tap reaches, so it spans the
  /// well it is typed in, not only its line.
  final double? minHeight;

  /// Whether its name and its text make one node of their own. False where
  /// a [ClayFieldDecorator] makes the field's node and keys stand beside the
  /// input (a password's reveal key): the input is then the field's node,
  /// named and hinted by the decorator.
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
    return RawCapCenter(
      capHeightFactor: ClayTheme.of(context).capHeightFactor,
      child: RawTextEntryBox(
        minHeight: minHeight ?? theme.controlHeight,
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
        // One node, the field's own size, as the text field's: its name
        // and its text together, never spread onto what holds it (a list's
        // header below).
        child: _merged(
          Semantics(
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

/// A one-line well: [leading], the text, [trailing], at a control's
/// height, the text cursor over it and a tap anywhere on it putting the
/// caret in.
class ClayEntryWell extends StatelessWidget {
  /// A well around [child].
  const ClayEntryWell({
    super.key,
    ClaySurfaceDecoration? decoration,
    @Deprecated('Use decoration. This was deprecated in clay_ui 4.1.0.')
    ClaySurfaceDecoration? face,
    required this.child,
    this.focusNode,
    this.enabled = true,
    this.leading,
    this.trailing,
    this.height,
    this.style,
  }) : assert((decoration ?? face) != null, 'ClayEntryWell needs decoration.'),
       decoration =
           decoration ??
           face ??
           const ClaySurfaceDecoration(
             color: Color(0x00000000),
             shade: Color(0x00000000),
             light: Color(0x00000000),
           );

  /// How the well is painted ([clayEntryDecoration]).
  final ClaySurfaceDecoration decoration;

  /// The same as [decoration].
  @Deprecated('Use decoration. This was deprecated in clay_ui 4.1.0.')
  ClaySurfaceDecoration get face => decoration;

  /// The text ([ClayEntryText]).
  final Widget child;

  /// The focus a tap on the well asks for.
  final FocusNode? focusNode;

  /// Whether it takes input.
  final bool enabled;

  /// Before the text: a glyph.
  final Widget? leading;

  /// After the text: a key, a unit.
  final Widget? trailing;

  /// Its height; null: a control's.
  final double? height;

  /// The part's style: the well's sizes, the padding round its text and its
  /// leading icon's size.
  final RawStyleOf? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = style;
    final box = BoxConstraints.tightFor(height: height ?? theme.controlHeight);
    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.text : SystemMouseCursors.basic,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: enabled ? focusNode?.requestFocus : null,
        child: ConstrainedBox(
          constraints: layered?.boxOf(box) ?? box,
          child: AnimatedClaySurface(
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

/// A groove across a well: the line where an add-on meets the text.
class ClayWellSeam extends StatelessWidget {
  /// A seam [height] tall.
  const ClayWellSeam({super.key, this.height = 24});

  /// How tall it runs.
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

/// The label above one of Clay's fields and its help or error under it, read
/// with the field: a [RawInputDecorator] gives the field's node the label as
/// its name and the error and help as its hint, so a screen reader on the
/// field hears them, and never lands on them alone. Clay's text fields,
/// selects, comboboxes, tag inputs and pickers stand in it.
///
/// ```dart
/// ClayFieldDecorator(labelText: 'Habit name', helperText: 'Shown on Today', child: ClayEntryWell(decoration: decoration, child: field))
/// ```
class ClayFieldDecorator extends StatelessWidget {
  /// [child] with its text.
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

  /// The field.
  final Widget child;

  /// The label above the field.
  final String? labelText;

  /// The label above the field, as a widget: a [Text] takes Clay lettering. Used over [labelText].
  final Widget? label;

  /// Help under the field.
  final String? helperText;

  /// Help under the field, as a widget. Used over [helperText].
  final Widget? helper;

  /// What is wrong, under the field in the danger text colour; it replaces
  /// [helperText].
  final String? errorText;

  /// What is wrong, as a widget, in the danger text colour; it replaces the help. Used over [errorText].
  final Widget? error;

  /// Whether the field takes input.
  final bool enabled;

  /// The field's focus. The caller's, who disposes it.
  final FocusNode? focusNode;

  /// What stands at the end of the line under the field (a count).
  final Widget? end;

  /// The text's own style under the field, over
  /// [ClayThemeData.fieldMessageStyle]: `foreground` the help (an error keeps
  /// the danger text colour), `textStyle` their surface.
  ///
  /// Reads only `foreground`, `padding` and `textStyle`.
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
