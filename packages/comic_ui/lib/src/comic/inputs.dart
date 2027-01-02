// Comic's other inputs: a password field, an input group, a multi-select, a range slider, a calendar and a date
// range, and a wheel picker. Each is built from Comic's own parts: the text field's frame, the slider's track and
// thumb, the date picker's day cells, the menu's panel.
import 'package:flutter/foundation.dart';
import 'package:ui_core/ui_core.dart';

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'component_themes.dart';
import 'controls.dart';
import 'parts/cap_label.dart';
import 'parts/day_color.dart';
import 'parts/field_icon.dart';
import 'parts/in_field.dart';
import 'parts/lamp_line.dart';
import 'parts/list_open.dart';
import 'parts/month_name.dart';
import 'parts/lettering.dart' show comicCalendarScaleMost, comicDisplayFor;
import 'parts/named_ranges.dart';
import 'parts/option_row.dart';
import 'parts/pop.dart';
import 'parts/track.dart';
import 'editing.dart';
import 'localizations.dart';
import 'pickers.dart'
    show ComicDatePicker, ComicMonthsAbreast, comicRangeDialogOf;
import 'press.dart';
import 'raised.dart';
import 'slider.dart' show ComicSlider;
import 'styled.dart';
import 'theme.dart';
import 'parts/field_error.dart';
import 'parts/style_guard.dart';
import 'knobs.dart' show ComicSpace;
import 'parts/corners.dart';
import 'parts/glyph.dart';

export 'package:ui_core/ui_core.dart' show RawCalendarUnit, RawNamedDateRange;

// ---------------------------------------------------------------------------------------------------------------------
// The text field's parts, shared by the rows that hold an editor inside a frame of their own.

Color _inputInk(ComicColors c) => c.dark ? c.text : c.onPaper;

TextStyle _inputText(ComicThemeData t) =>
    t.type.text(16, 1.3, weight: FontWeight.w600, color: _inputInk(t.colors));

/// The border and background of a text field. With [bleed] its content reaches
/// the border.
Widget _fieldFrame(
  BuildContext context,
  Set<WidgetState> states,
  Widget child, {
  EdgeInsetsGeometry? padding,
  double? after,
  bool bleed = false,
  RawStyle? style,
}) {
  final t = ComicTheme.of(context), c = t.colors;
  // The part's own style over the text field's slot, as a text field's.
  final look = comicStyleOf(
    [style, t.components.textFieldStyle],
    {...states, if (comicFieldInError(context)) WidgetState.error},
  );
  final error =
          states.contains(WidgetState.error) || comicFieldInError(context),
      focused = states.contains(WidgetState.focused);
  final shape = comicPartShape(t, look, RawCorner.small);
  final rim = comicBorderSide(t, look, error ? c.tones.danger : c.darkModeLine);
  final off = states.contains(WidgetState.disabled);
  return ComicScreened(
    on: off,
    child: _Pointed(
      builder: (context, pointed) => ComicHighlight(
        // Under a pointer the frame takes the page's even tint, as a text field's.
        states: {
          if (focused)
            WidgetState.focused
          else if (pointed && !off)
            WidgetState.hovered,
        },
        shape: shape,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: look.backgroundColor ?? (c.dark ? c.card : c.control),
            shape: shape.copyWith(side: rim),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: ComicTrack.fieldHeight(context),
            ),
            child: Padding(
              // Its words on the field's keyline, the rim counted in. Above and below them the editor reaches over the rim:
              // its target is all that is drawn, as a text field's.
              padding: () {
                final inset =
                    (padding ??
                            EdgeInsets.symmetric(
                              horizontal:
                                  comicFieldTextStartAt(t) - rim.strokeInset,
                            ))
                        .add(
                          shape
                              .copyWith(side: rim)
                              .dimensions
                              .resolve(Directionality.of(context))
                              .copyWith(top: 0, bottom: 0),
                        )
                        .resolve(Directionality.of(context));
                if (bleed) return inset.copyWith(left: 0, right: 0);
                // [after] is the whole space at the end, with the border's.
                if (after == null) return inset;
                return Directionality.of(context) == TextDirection.rtl
                    ? inset.copyWith(left: after)
                    : inset.copyWith(right: after);
              }(),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: 1,
                child: IconTheme.merge(
                  data: IconThemeData(color: _inputInk(c), size: 18),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The height of a field with one line.
double _frameHeight(BuildContext context, RawStyleOf look) => math.max(
  comicTargetOf(context),
  comicSideOf(look, ComicTrack.fieldHeight(context), vertical: true),
);

/// Tells [builder] whether a pointer is on it.
class _Pointed extends StatefulWidget {
  const _Pointed({required this.builder});

  final Widget Function(BuildContext context, bool pointed) builder;

  @override
  State<_Pointed> createState() => _PointedState();
}

class _PointedState extends State<_Pointed> {
  bool _on = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
    // Hit where its child is, so a press goes no further than the field.
    hitTestBehavior: HitTestBehavior.deferToChild,
    onEnter: (_) => setState(() => _on = true),
    onExit: (_) => setState(() => _on = false),
    child: widget.builder(context, _on),
  );
}

/// A label above a field, and its help or error text below.
Widget _fieldColumn(
  ComicThemeData t, {
  required Widget child,
  String? label,
  String? helper,
  String? error,
  // Whether the control says the error as its hint.
  bool hinted = true,
  Widget Function(Widget line)? failureLine,
}) {
  final c = t.colors;
  Widget? wrong;
  if (error != null) {
    final words = Text(
      error,
      style: t.type.small.copyWith(color: c.tones.danger),
    );
    final line = hinted
        ? ExcludeSemantics(child: words)
        : Semantics(container: true, child: words);
    wrong = failureLine?.call(line) ?? line;
  }
  // The error reaches the editor inside, which says it is invalid itself (the
  // textbox, not a wrapper round it), and the frame, which takes the danger
  // tone.
  return RawErrorAnnouncer(
    errorText: failureLine == null ? error : null,
    child: Builder(
      builder: (context) => comicFieldTrouble(
        error: error != null || comicFieldInError(context),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (label != null) ...[
              ExcludeSemantics(child: Text(label, style: t.type.title)),
              const SizedBox(height: ComicSpace.close),
            ],
            child,
            if (error != null || helper != null) ...[
              const SizedBox(height: ComicSpace.close),
              error == null
                  ? ExcludeSemantics(
                      child: Text(
                        helper!,
                        style: t.type.small.copyWith(color: c.textSecondary),
                      ),
                    )
                  : wrong!,
            ],
          ],
        ),
      ),
    ),
  );
}

/// A line of text to edit without a border, for a row that has its own.
class ComicBareEditor extends StatelessWidget {
  /// A line to edit. Give it a [focusNode].
  const ComicBareEditor({
    super.key,
    required this.focusNode,
    this.controller,
    this.hint,
    this.semanticLabel,
    this.semanticHint,
    this.enabled = true,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.keyboardType,
    this.inputFormatters,
    this.autofocus = false,
    this.textStyle,
    this.height,
  });

  /// The focus node.
  final FocusNode focusNode;

  /// The controller for the text; null creates one.
  final TextEditingController? controller;

  /// A hint while it is empty.
  final String? hint;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// What a screen reader reads after the name.
  final String? semanticHint;

  /// Whether it can be used.
  final bool enabled;

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user presses Enter, or the button for done
  /// on an on-screen keyboard.
  final ValueChanged<String>? onSubmitted;

  /// Called with Enter, before [onSubmitted]. Set it, also to an empty
  /// function, to keep the focus in the field.
  final VoidCallback? onEditingComplete;

  /// The kind of keyboard.
  final TextInputType? keyboardType;

  /// Rules for what can be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// {@macro comic.autofocus}
  final bool autofocus;

  /// A text style over the usual one.
  final TextStyle? textStyle;

  /// The height; when null, that of the smallest area to press.
  final double? height;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final style = _inputText(t).merge(textStyle);
    final words =
        MediaQuery.textScalerOf(context).scale(style.fontSize ?? 16) *
        (style.height ?? 1.3);
    final reach = math.max(
      0.0,
      ((height ?? comicTargetOf(context)) - words) / 2,
    );
    return Semantics(
      // A node of its own, as high as the editor, with a name or without.
      container: true,
      label: semanticLabel ?? hint,
      hint: semanticHint ?? (semanticLabel == null ? null : hint),
      // A tag input's editor reads whether its list shows.
      expanded: ComicListOpen.maybeOf(context),
      // Its capitals on its line's middle, as the text field's.
      child: ComicCapLabel(
        display: false,
        child: RawTextField(
          autofocus: autofocus,
          controller: controller,
          focusNode: focusNode,
          enabled: enabled,
          // In a field in error the textbox itself says it is invalid.
          isError: comicFieldInError(context),
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          onEditingComplete: onEditingComplete,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          style: style,
          cursorColor: _inputInk(c),
          selectionColor: c.shade.withValues(alpha: .35),
          keyboardAppearance: c.brightness,
          contextMenuBuilder: ComicTextContextMenu.editable,
          selectionControls: ComicTextSelectionControls.forPlatform(
            defaultTargetPlatform,
          ),
          magnifierConfiguration: ComicTextMagnifier.configuration,
          // The editor fills the target: the room above and below its words takes taps too.
          builder: (context, field) => Padding(
            padding: EdgeInsets.symmetric(vertical: reach),
            child: hint == null
                ? field.editableText
                : RawTextFieldHint(
                    field: field,
                    hint: ExcludeSemantics(
                      child: Text(
                        hint!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: style.copyWith(
                          color: c.dark ? c.textSecondary : c.hint,
                        ),
                      ),
                    ),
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
      ..add(DiagnosticsProperty<FocusNode>('focusNode', focusNode))
      ..add(
        DiagnosticsProperty<TextEditingController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('hint', hint, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('semanticHint', semanticHint, defaultValue: null))
      ..add(DoubleProperty('height', height, defaultValue: null))
      ..add(
        FlagProperty(
          'enabled',
          value: enabled,
          ifFalse: 'enabled: false',
          defaultValue: true,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onSubmitted',
          onSubmitted,
        ),
      )
      ..add(
        ObjectFlagProperty<VoidCallback>.has(
          'onEditingComplete',
          onEditingComplete,
        ),
      )
      ..add(
        DiagnosticsProperty<TextInputType>(
          'keyboardType',
          keyboardType,
          defaultValue: null,
        ),
      )
      ..add(
        IterableProperty<TextInputFormatter>(
          'inputFormatters',
          inputFormatters,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          'textStyle',
          textStyle,
          defaultValue: null,
        ),
      );
  }
}

/// Uses the focus node of the caller, or one of its own.
mixin _OwnedFocus<W extends StatefulWidget> on State<W> {
  final FocusNode _owned = FocusNode();
  FocusNode? get callerFocus;
  FocusNode get focus => callerFocus ?? _owned;

  @override
  void dispose() {
    _owned.dispose();
    super.dispose();
  }
}

// ---------------------------------------------------------------------------------------------------------------------

/// A password field with a button that shows the password.
///
/// ```dart
/// ComicPasswordField(labelText: 'Password', controller: password, onSubmitted: (_) => signIn())
/// ```
class ComicPasswordField extends StatefulWidget {
  /// A password field.
  const ComicPasswordField({
    super.key,
    this.style,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.enabled = true,
    this.onChanged,
    this.onSubmitted,
    this.hideOnBlur = false,
    this.autofillHints = const [AutofillHints.password],
    this.textInputAction,
    this.showLabel,
    this.hideLabel,
    this.autofocus = false,
  });

  /// Its style, over [ComicComponentThemes.textFieldStyle].
  ///
  /// Also uses `iconSize`.
  final ComicStyle? style;

  /// The controller for the text; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label.
  final String? labelText;

  /// A hint while it is empty.
  final String? hintText;

  /// A text below the field.
  final String? helperText;

  /// The error text under it, in place of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// Whether it can be used.
  final bool enabled;

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user presses Enter, or the button for done
  /// on an on-screen keyboard.
  final ValueChanged<String>? onSubmitted;

  /// Whether the password is hidden again when the field loses the focus.
  final bool hideOnBlur;

  /// What a password manager can fill in. Use [AutofillHints.newPassword] when
  /// the user makes an account.
  final Iterable<String>? autofillHints;

  /// What the Enter key of an on-screen keyboard does.
  final TextInputAction? textInputAction;

  /// The name of the button that shows the password, for a screen reader; "Show
  /// password" in the app's language when null.
  final String? showLabel;

  /// The name of the button that hides it, for a screen reader; "Hide password"
  /// in the app's language when null.
  final String? hideLabel;

  /// {@macro comic.autofocus}
  final bool autofocus;

  @override
  State<ComicPasswordField> createState() => _ComicPasswordFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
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
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        FlagProperty(
          'enabled',
          value: enabled,
          ifFalse: 'enabled: false',
          defaultValue: true,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onSubmitted',
          onSubmitted,
        ),
      )
      ..add(
        FlagProperty(
          'hideOnBlur',
          value: hideOnBlur,
          ifTrue: 'hideOnBlur',
          defaultValue: false,
        ),
      )
      ..add(
        IterableProperty<String>(
          'autofillHints',
          autofillHints,
          defaultValue: const [AutofillHints.password],
        ),
      )
      ..add(
        EnumProperty<TextInputAction>(
          'textInputAction',
          textInputAction,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('showLabel', showLabel, defaultValue: null))
      ..add(StringProperty('hideLabel', hideLabel, defaultValue: null))
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      );
  }
}

class _ComicPasswordFieldState extends State<ComicPasswordField>
    with _OwnedFocus<ComicPasswordField> {
  @override
  FocusNode? get callerFocus => widget.focusNode;

  @override
  Widget build(BuildContext context) {
    return RawPasswordReveal(
      focusNode: focus,
      hideOnBlur: widget.hideOnBlur,
      showLabel:
          widget.showLabel ??
          RawWidgetsLocalizations.of(context).showPasswordLabel,
      hideLabel:
          widget.hideLabel ??
          RawWidgetsLocalizations.of(context).hidePasswordLabel,
      builder: (context, password) => ComicTextField(
        style: widget.style,
        autofocus: widget.autofocus,
        controller: widget.controller,
        focusNode: focus,
        labelText: widget.labelText,
        hintText: widget.hintText,
        helperText: widget.helperText,
        errorText: widget.errorText,
        enabled: widget.enabled,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        autofillHints: widget.autofillHints,
        textInputAction: widget.textInputAction,
        keyboardType: TextInputType.visiblePassword,
        obscureText: password.obscured,
        // The reveal is a toggle button, read on its own node: a button, selected while the password shows, as
        // IconButton(isSelected:) is.
        trailing: MergeSemantics(
          child: Semantics(
            button: true,
            selected: !password.obscured,
            child: ComicIconButton(
              ComicGlyph(
                password.obscured ? RawGlyph.reveal : RawGlyph.conceal,
              ),
              style: comicInFieldIcon,
              targetAlignment: AlignmentDirectional.centerEnd,
              semanticLabel: password.toggleLabel,
              onPressed: widget.enabled ? password.toggle : null,
            ),
          ),
        ),
      ),
    );
  }
}

/// A text field with something before or after the text in the same border,
/// such as a unit or a button.
///
/// ```dart
/// ComicInputGroup(labelText: 'Weight', leading: const [Icon(ComicGlyphs.search)], trailing: const [Text('kg')], keyboardType: TextInputType.number)
/// ```
class ComicInputGroup extends StatefulWidget {
  /// A field with [leading] and [trailing].
  const ComicInputGroup({
    super.key,
    this.style,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.enabled = true,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.inputFormatters,
    this.leading = const [],
    this.trailing = const [],
    this.autofocus = false,
  });

  /// Its style, over [ComicComponentThemes.textFieldStyle].
  ///
  /// `textStyle` and `foregroundColor` are for what is before and after the
  /// text. The sizes are those of the border, without the label. Also uses
  /// `iconSize`.
  final ComicStyle? style;

  /// The controller for the text; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label.
  final String? labelText;

  /// A hint while it is empty.
  final String? hintText;

  /// A text below the field.
  final String? helperText;

  /// The error text under it, in place of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// Whether it can be used.
  final bool enabled;

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user presses Enter, or the button for done
  /// on an on-screen keyboard.
  final ValueChanged<String>? onSubmitted;

  /// The kind of keyboard.
  final TextInputType? keyboardType;

  /// Rules for what can be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// What is before the text, such as an icon or a unit.
  final List<Widget> leading;

  /// What is after the text, such as a unit or a button.
  final List<Widget> trailing;

  /// {@macro comic.autofocus}
  final bool autofocus;

  @override
  State<ComicInputGroup> createState() => _ComicInputGroupState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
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
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        FlagProperty(
          'enabled',
          value: enabled,
          ifFalse: 'enabled: false',
          defaultValue: true,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onSubmitted',
          onSubmitted,
        ),
      )
      ..add(
        DiagnosticsProperty<TextInputType>(
          'keyboardType',
          keyboardType,
          defaultValue: null,
        ),
      )
      ..add(
        IterableProperty<TextInputFormatter>(
          'inputFormatters',
          inputFormatters,
          defaultValue: null,
        ),
      )
      ..add(
        IterableProperty<Widget>('leading', leading, defaultValue: const []),
      )
      ..add(
        IterableProperty<Widget>('trailing', trailing, defaultValue: const []),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      );
  }
}

class _ComicInputGroupState extends State<ComicInputGroup>
    with _OwnedFocus<ComicInputGroup> {
  @override
  FocusNode? get callerFocus => widget.focusNode;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final look = comicStyleOf([
      widget.style,
      t.components.textFieldStyle,
    ], const {});
    // As high as the frame inside its rim at most, a button with its target too.
    final rim = comicBorderSide(t, look, c.darkModeLine);
    final inside = ComicTrack.fieldHeight(context) - 2 * rim.width;
    // The text starts and ends where a text field's does. The frame adds the
    // border.
    final edge = comicFieldTextStartAt(t) - rim.strokeInset;
    // The same space after a button with a surface as above it.
    final last = widget.trailing.lastOrNull;
    final after = comicFaceEnd(
      context,
      last,
      ComicTrack.fieldHeight(context),
      inside - 8,
    );
    Widget addOn(Widget part) => comicIconSized(
      look,
      DefaultTextStyle.merge(
        style: comicTextStyle(
          t.type.body.copyWith(
            color: c.dark ? c.textSecondary : c.onPaper,
            fontWeight: FontWeight.w800,
          ),
          look,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: inside),
          child: ComicInField(
            most: inside - 8,
            atEnd: identical(part, last) && after != null,
            child: part,
          ),
        ),
      ),
    );
    return _fieldColumn(
      t,
      label: widget.labelText,
      helper: widget.helperText,
      error: widget.errorText,
      child: comicSized(
        look,
        RawInputGroup(
          focusNode: focus,
          enabled: widget.enabled,
          isError: widget.errorText != null,
          builder: (context, states, child) => _fieldFrame(
            context,
            states,
            child,
            style: widget.style,
            padding:
                look.padding(Directionality.of(context)) ??
                EdgeInsetsDirectional.only(
                  start: edge,
                  end: last == null ? edge : 6,
                ),
            after: after,
          ),
          child: Row(
            children: [
              for (final part in widget.leading) ...[
                addOn(part),
                const SizedBox(width: ComicSpace.close),
              ],
              Expanded(
                child: ComicBareEditor(
                  autofocus: widget.autofocus,
                  focusNode: focus,
                  controller: widget.controller,
                  semanticLabel: widget.labelText,
                  hint: widget.hintText,
                  semanticHint: widget.errorText ?? widget.helperText,
                  enabled: widget.enabled,
                  onChanged: widget.onChanged,
                  onSubmitted: widget.onSubmitted,
                  keyboardType: widget.keyboardType,
                  inputFormatters: widget.inputFormatters,
                  height: _frameHeight(context, look),
                ),
              ),
              for (final part in widget.trailing) ...[
                const SizedBox(width: ComicSpace.close),
                addOn(part),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A field for several values, which it shows as tags. A list below it suggests
/// [options] while the user types.
///
/// To let the user add values of their own, set [onCreate]. Backspace in an
/// empty field goes to the tags and then removes one.
///
/// ```dart
/// ComicMultiSelect<String>(labelText: 'Genres', values: genres, options: const ['Noir', 'Western', 'Horror'], onChanged: (next) => setState(() => genres = next))
/// ```
class ComicMultiSelect<T extends Object> extends StatefulWidget {
  /// A field with the tags [values].
  const ComicMultiSelect({
    super.key,
    this.style,
    required this.values,
    required this.onChanged,
    this.options = const [],
    this.search,
    this.debounceDuration,
    this.displayStringForOption,
    this.onCreate,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.enabled = true,
    this.maxTags,
    this.isOptionEnabled,
    this.focusNode,
    this.autofocus = false,
  });

  /// Its style, over [ComicComponentThemes.textFieldStyle].
  ///
  /// `textStyle` is for the typed text and the tags, and `iconSize` for their
  /// crosses. A height is the least height, because the field grows with its
  /// tags. Doesn't use `foregroundColor`.
  final ComicStyle? style;

  /// The chosen values, in order.
  final List<T> values;

  /// Called with the new list when a value was added or removed.
  final ValueChanged<List<T>> onChanged;

  /// The options that the list suggests. Those already chosen are left out.
  final Iterable<T> options;

  /// Finds the options for the typed text, instead of [options].
  ///
  /// The list says when it is still searching. If the search throws an error,
  /// the list has a button to try again.
  final FutureOr<Iterable<T>> Function(String query)? search;

  /// How long the user must stop typing before [search] runs; null searches
  /// after every change.
  final Duration? debounceDuration;

  /// The text of a value; its `toString` when null.
  final String Function(T value)? displayStringForOption;

  /// Makes a value from the typed text, or returns null to refuse it. When this
  /// is null, only the options can be chosen.
  final T? Function(String text)? onCreate;

  /// The label.
  final String? labelText;

  /// A hint in the empty text line, until there are [maxTags] values.
  final String? hintText;

  /// A text below the field.
  final String? helperText;

  /// The error text under it, in place of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// Whether it can be used.
  final bool enabled;

  /// The most values; null for no limit.
  final int? maxTags;

  /// Whether an option can be chosen; all can when null.
  final bool Function(T option)? isOptionEnabled;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// {@macro comic.autofocus}
  final bool autofocus;

  @override
  State<ComicMultiSelect<T>> createState() => _ComicMultiSelectState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(IterableProperty<T>('values', values))
      ..add(
        ObjectFlagProperty<ValueChanged<List<T>>>.has('onChanged', onChanged),
      )
      ..add(IterableProperty<T>('options', options, defaultValue: const []))
      ..add(
        ObjectFlagProperty<FutureOr<Iterable<T>> Function(String query)>.has(
          'search',
          search,
        ),
      )
      ..add(
        DiagnosticsProperty<Duration>(
          'debounceDuration',
          debounceDuration,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<String Function(T value)>.has(
          'displayStringForOption',
          displayStringForOption,
        ),
      )
      ..add(
        ObjectFlagProperty<T? Function(String text)>.has('onCreate', onCreate),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        FlagProperty(
          'enabled',
          value: enabled,
          ifFalse: 'enabled: false',
          defaultValue: true,
        ),
      )
      ..add(IntProperty('maxTags', maxTags, defaultValue: null))
      ..add(
        ObjectFlagProperty<bool Function(T option)>.has(
          'isOptionEnabled',
          isOptionEnabled,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      );
  }
}

class _ComicMultiSelectState<T extends Object>
    extends State<ComicMultiSelect<T>>
    with _OwnedFocus<ComicMultiSelect<T>> {
  @override
  FocusNode? get callerFocus => widget.focusNode;

  String _words(T value) =>
      widget.displayStringForOption?.call(value) ?? value.toString();

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final words = ComicLocalizations.of(context);
    final input = ListenableBuilder(
      listenable: focus,
      builder: (context, _) {
        final states = <WidgetState>{
          if (focus.hasFocus) WidgetState.focused,
          if (widget.errorText != null) WidgetState.error,
          if (!widget.enabled) WidgetState.disabled,
        };
        final style = comicStyleOf([
          widget.style,
          t.components.textFieldStyle,
        ], states);
        final rim = comicBorderSide(
          t,
          style,
          t.colors.darkModeLine,
        ).strokeInset;
        final tagInset = rim + ComicSpace.close;
        final tagShape = comicInsetShape(
          comicPartShape(t, style, RawCorner.small),
          tagInset,
        );
        return RawTagInput<T>(
          values: widget.values,
          onChanged: widget.onChanged,
          options: widget.options,
          search: widget.search,
          debounceDuration: widget.debounceDuration,
          loadingBuilder: widget.search == null
              ? null
              : (context) => comicSearchNote(
                  context,
                  RawWidgetsLocalizations.of(context).loadingLabel,
                ),
          errorBuilder: widget.search == null
              ? null
              : (context, failure) => comicSearchFailed(context, failure),
          displayStringForOption: _words,
          onCreate: widget.onCreate,
          maxTags: widget.maxTags,
          isOptionEnabled: widget.isOptionEnabled,
          // Keyboard and pointer share one active option.
          highlightFollowsPointer: true,
          focusedByKeysOnly: true,
          focusNode: focus,
          semanticLabel: widget.labelText,
          deleteLabel: words.delete,
          // The list starts on the field's face, which the focus lifts toward the start.
          motion: comicListMotion,
          surfaceBuilder: (_, list) => comicListOnLiftedField(
            context,
            ComicListPop(child: ComicRaisedFrame(child: list)),
          ),
          // Its options' words start on the field's words.
          optionBuilder: (context, option, states) =>
              comicFieldOption(context, Text(_words(option)), states),
          tagBuilder: (context, value, tag) => tag.withRemoveTarget(
            _ComicTag(
              shape: tagShape,
              label: _words(value),
              focused: tag.focused,
              onRemove: widget.enabled ? tag.onDeleted : null,
              textStyle: style.textStyle,
              iconSize: style.iconSize,
            ),
          ),
          // The editor spans the face, its words on the field's keyline, so the suggestions open from the face's leading
          // edge at its width (the list stands under the editor).
          fieldBuilder: (context, field) => Padding(
            padding:
                style.padding(Directionality.of(context)) ??
                EdgeInsets.symmetric(horizontal: comicFieldTextStartAt(t)),
            child: ComicListOpen(
              open: field.isOpen,
              child: ComicBareEditor(
                focusNode: field.focusNode,
                autofocus: widget.autofocus,
                controller: field.controller,
                semanticLabel: widget.labelText,
                // The typing row says what it takes, under the tags too, so it doesn't read as an empty band.
                hint:
                    widget.maxTags == null ||
                        widget.values.length < widget.maxTags!
                    ? widget.hintText
                    : null,
                semanticHint: widget.errorText ?? widget.helperText,
                enabled: widget.enabled,
                // Enter adds a tag and the editor keeps the focus for the next, as a tag input's does. The add runs here, with
                // no onSubmitted: a field told of a submit that keeps its focus has its text input restarted, and in a
                // browser the restarted input takes no typing.
                onEditingComplete: field.submit,
                textStyle: style.textStyle,
                // Under tags the row is its target, and the rim at its foot.
                height: widget.values.isEmpty
                    ? _frameHeight(context, style)
                    : math.min(
                        comicTargetOf(context) + rim,
                        _frameHeight(context, style),
                      ),
              ),
            ),
          ),
          layoutBuilder: (context, tags, field) => comicWidthSized(
            style,
            // Its chosen run onto more lines under the asked height: an app's height is the frame's least, never a cap.
            // A press beside them is the field's, as the whole face answers a pointer.
            RawInputGroup(
              focusNode: focus,
              builder: (context, _, frame) => frame,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: comicSideOf(style, 0, vertical: true),
                ),
                child: _fieldFrame(
                  context,
                  states,
                  style: widget.style,
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (tags.isNotEmpty)
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            tagInset,
                            tagInset,
                            tagInset,
                            0,
                          ),
                          // The chosen stand close apart face to face, run under run too, their targets reaching into
                          // the room between (ui_core's RawChipGroup): in a Wrap each target's slack stood between.
                          child: RawChipGroup(
                            spacing: ComicSpace.close,
                            runSpacing: ComicSpace.close,
                            children: tags,
                          ),
                        ),
                      field,
                    ],
                  ),
                  bleed: true,
                ),
              ),
            ),
          ),
        );
      },
    );
    // The field takes its column's width, as a text field does.
    return comicDropdownWidth(
      context,
      _fieldColumn(
        t,
        label: widget.labelText,
        helper: widget.helperText,
        error: widget.errorText,
        child: widget.enabled
            ? input
            : IgnorePointer(child: ExcludeFocus(child: input)),
      ),
    );
  }
}

/// A chosen value with a cross to remove it.
class _ComicTag extends StatelessWidget {
  const _ComicTag({
    required this.shape,
    required this.label,
    required this.focused,
    this.textStyle,
    this.iconSize,
    this.onRemove,
  });

  final OutlinedBorder shape;

  final String label;
  final bool focused;
  final TextStyle? textStyle;
  final double? iconSize;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final glyph = iconSize ?? 14;
    return ComicHighlight(
      states: {if (focused) WidgetState.focused},
      shape: shape,
      tint: false,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: c.caption,
          shape: shape.copyWith(
            side: BorderSide(color: c.darkModeLine, width: 2),
          ),
        ),
        child: Padding(
          // The words stand as far in from the start as the cross's ink from the end: the cross is a 14 glyph in a
          // 32 key, fine in from the rim.
          padding: EdgeInsetsDirectional.only(
            start: ComicSpace.fine + (32 - glyph) / 2,
            end: ComicSpace.fine,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // On one line, ended with an ellipsis where it outgrows its field, as Material's chips' labels: at 300%
              // text in a desk column a long tag overflowed its row. Large text makes the tag taller than its cross,
              // clear of its rim.
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: ComicSpace.tight,
                  ),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.type
                        .text(
                          14,
                          1.2,
                          weight: FontWeight.w800,
                          color: c.onCaption,
                        )
                        .merge(textStyle),
                  ),
                ),
              ),
              ExcludeSemantics(
                child: ExcludeFocus(
                  child: RawButton(
                    onPressed: onRemove,
                    enableFeedback: false,
                    mouseCursor: onRemove == null
                        ? SystemMouseCursors.basic
                        : SystemMouseCursors.click,
                    builder: (context, states, _) => SizedBox(
                      width: 32,
                      height: 32,
                      child: ComicGlyph(
                        RawGlyph.clear,
                        size: glyph,
                        color: c.onCaption,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------------------------------------------------

/// A slider with two handles for the ends of a range.
///
/// ```dart
/// ComicRangeSlider(label: 'Price', values: const RawRangeValues(20, 80), max: 100, onChanged: (next) => setState(() => price = next))
/// ```
class ComicRangeSlider extends StatelessWidget {
  /// A slider with [values]. It is disabled without [onChanged].
  const ComicRangeSlider({
    super.key,
    this.style,
    required this.label,
    required this.values,
    this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.valueLabel,
    this.startLabel,
    this.endLabel,
    this.quiet = false,
    this.rowWidth = 240,
  }) : assert(
         divisions == null || divisions > 0,
         'a range slider has at least one division',
       );

  /// Its style, over [ComicComponentThemes.sliderStyle].
  ///
  /// `backgroundColor` is the colour between the handles. The sizes set only
  /// its length. Doesn't use `foregroundColor` and `padding`.
  final ComicStyle? style;

  /// The label.
  final String label;

  /// The two ends of the range.
  final RawRangeValues values;

  /// Called with the new range; null disables it.
  final ValueChanged<RawRangeValues>? onChanged;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// The number of steps between [min] and [max]; null allows every value.
  final int? divisions;

  /// The text of a value; a whole number when null.
  final String Function(double value)? valueLabel;

  /// The name of the lower handle for a screen reader.
  final String? startLabel;

  /// The name of the higher handle for a screen reader.
  final String? endLabel;

  /// Whether the label and the values are hidden. A screen reader still reads
  /// them.
  final bool quiet;

  /// The width in a row that doesn't limit it.
  final double rowWidth;

  String _words(BuildContext context, double value) =>
      valueLabel?.call(value) ??
      RawWidgetsLocalizations.of(context).formatDecimal(value.round());

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final live = onChanged != null;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final look = comicStyleOf(
      [style, t.components.sliderStyle],
      {if (!live) WidgetState.disabled},
    );
    final slider = RawRangeSlider(
      values: values,
      onChanged: onChanged,
      min: min,
      max: max,
      divisions: divisions,
      semanticFormatterCallback: (value) => _words(context, value),
      startLabel: startLabel ?? ComicLocalizations.of(context).rangeFrom(label),
      endLabel: endLabel ?? ComicLocalizations.of(context).rangeTo(label),
      trackBuilder: (context, track) => SizedBox(
        height: 8,
        width: double.infinity,
        child: CustomPaint(
          painter: _RailInk(
            from: track.start,
            to: track.end,
            rtl: rtl,
            rail: c.track,
            fill:
                look.backgroundColor ??
                (live ? c.primaryText : c.textSecondary),
            rim: comicBorderSide(t, look, c.darkModeLine, 2),
            shape: comicPartShape(t, look, RawCorner.extraSmall),
          ),
        ),
      ),
      thumbBuilder: (context, index, states) =>
          _Knob(states: states, enabled: live),
      // The track stands the slider's inset in from each end, as ComicSlider's: the held knob's width, its height the
      // row's target. A press or a drag anywhere on the track moves the nearer knob, so the narrower box takes nothing
      // from the target.
      thumbSize: Size(2 * ComicSlider.inset, comicTargetOf(context)),
    );
    return comicWidthSized(
      look,
      LimitedBox(
        maxWidth: rowWidth,
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          label: quiet ? label : null,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!quiet)
                Semantics(
                  container: true,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: ComicSpace.near,
                    runSpacing: ComicSpace.tight,
                    children: [
                      Text(label, style: t.type.title.merge(look.textStyle)),
                      ExcludeSemantics(
                        child: Text(
                          '${_words(context, values.start)} – ${_words(context, values.end)}',
                          // A numeric interval reads from its lower to its upper endpoint.
                          textDirection: TextDirection.ltr,
                          style: t.type.body.merge(look.textStyle),
                        ),
                      ),
                    ],
                  ),
                ),
              slider,
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(StringProperty('label', label))
      ..add(DiagnosticsProperty<RawRangeValues>('values', values))
      ..add(
        ObjectFlagProperty<ValueChanged<RawRangeValues>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(DoubleProperty('min', min, defaultValue: 0))
      ..add(DoubleProperty('max', max, defaultValue: 1))
      ..add(IntProperty('divisions', divisions, defaultValue: null))
      ..add(
        ObjectFlagProperty<String Function(double value)>.has(
          'valueLabel',
          valueLabel,
        ),
      )
      ..add(StringProperty('startLabel', startLabel, defaultValue: null))
      ..add(StringProperty('endLabel', endLabel, defaultValue: null))
      ..add(
        FlagProperty(
          'quiet',
          value: quiet,
          ifTrue: 'quiet',
          defaultValue: false,
        ),
      )
      ..add(DoubleProperty('rowWidth', rowWidth, defaultValue: 240));
  }
}

/// The handle of a slider.
class _Knob extends StatelessWidget {
  /// A handle in [states].
  const _Knob({required this.states, this.enabled = true});

  /// The states.
  final Set<WidgetState> states;

  /// Whether it can be moved.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final held = states.contains(WidgetState.pressed);
    final size = held ? 24.0 : 22.0;
    final shape = t.shapes.full.copyWith(
      side: BorderSide(color: c.darkModeLine, width: 2.5),
    );
    return Center(
      child: ComicHighlight(
        states: states,
        shape: t.shapes.full,
        tint: false,
        child: SizedBox(
          width: size,
          height: size,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: enabled ? c.caption : c.inactive,
              shape: shape,
            ),
          ),
        ),
      ),
    );
  }
}

class _RailInk extends CustomPainter {
  _RailInk({
    required this.from,
    required this.to,
    required this.rtl,
    required this.rail,
    required this.fill,
    required this.rim,
    required this.shape,
  });

  final double from, to;
  final bool rtl;
  final Color rail, fill;
  final BorderSide rim;
  final OutlinedBorder shape;

  @override
  void paint(Canvas canvas, Size size) {
    // The track's box stands the knob's inset in from each end; the rail's ink reaches the slider's edges, as
    // ComicSlider's does, its rim inside them.
    final reach = ComicSlider.inset - rim.width / 2;
    final rect = Rect.fromLTRB(-reach, 0, size.width + reach, size.height);
    final path = shape.getOuterPath(
      rect,
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
    );
    final paint = Paint();
    canvas.drawPath(path, paint..color = rail);
    canvas.save();
    canvas.clipPath(path);
    final a = (rtl ? 1 - to : from) * size.width,
        b = (rtl ? 1 - from : to) * size.width;
    canvas.drawRect(Rect.fromLTRB(a, 0, b, size.height), paint..color = fill);
    canvas.restore();
    canvas.drawPath(
      path,
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = rim.width
        ..color = rim.color,
    );
  }

  @override
  bool shouldRepaint(_RailInk old) =>
      old.from != from ||
      old.to != to ||
      old.rtl != rtl ||
      old.rail != rail ||
      old.fill != fill ||
      old.rim != rim ||
      old.shape != shape;
}

// ---------------------------------------------------------------------------------------------------------------------

/// A calendar to choose a day, a range of days or several days, or with a
/// [RawCalendarUnit] whole weeks, months, quarters or years.
///
/// The [controller] sets which of these it is, and has what was chosen.
///
/// ```dart
/// ComicCalendar(controller: calendar, onChanged: (day) => setState(() {}))
/// ```
class ComicCalendar extends StatelessWidget {
  /// A calendar with a [controller]. It is disabled without [onChanged].
  const ComicCalendar({
    super.key,
    this.style,
    required this.controller,
    this.onChanged,
    this.months = 1,
    this.firstWeekday,
    this.showWeekNumbers,
    this.autofocus = false,
  });

  /// Its style, over [ComicComponentThemes.datePickerStyle].
  ///
  /// `textStyle` and `foregroundColor` are for the month and the weekdays.
  /// Doesn't use `backgroundColor`, `sideColor` and `padding`.
  final ComicStyle? style;

  /// The controller, with the month, the chosen days and the limits.
  final RawCalendarController controller;

  /// Called with a day when it was pressed; null disables the calendar.
  final ValueChanged<DateTime>? onChanged;

  /// How many months it shows side by side. In a narrow place they are one
  /// below the other. Where the [controller] chooses months, quarters or years
  /// they are pages of them.
  final int months;

  /// The first day of the week, [DateTime.monday] to [DateTime.sunday]; that of
  /// the app's language when null.
  final int? firstWeekday;

  /// Whether the number of each week is beside it. Null shows the numbers
  /// where weeks are chosen.
  final bool? showWeekNumbers;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  // An arrow that another month has keeps its space alone: no press, no focus and no word for a screen reader.
  Widget _monthArrow(Widget arrow, {required bool shown}) => shown
      ? arrow
      : ExcludeFocus(
          child: Visibility(
            visible: false,
            maintainState: true,
            maintainAnimation: true,
            maintainSize: true,
            child: arrow,
          ),
        );

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final look = comicStyleOf([style, t.components.datePickerStyle], const {});
    final words = ComicLocalizations.of(context);
    final firstDay =
        firstWeekday ?? RawWidgetsLocalizations.of(context).firstDayOfWeek;
    final calendar = RawCalendarDatePicker(
      controller: controller,
      onChanged: onChanged,
      months: months,
      firstWeekday: firstDay,
      showWeekNumbers:
          showWeekNumbers ?? controller.unit == RawCalendarUnit.week,
      autofocus: autofocus,
      showOutsideDays: false,
      weekdayLabel: (weekday) => words.weekdaysShort[(weekday - 1) % 7],
      // Of several months the first has the arrow back and the last the one on; the others keep their space, so every
      // month's name stands on its middle.
      headerBuilder: (context, header) => Row(
        children: [
          _monthArrow(
            shown: header.index == 0,
            ComicIconButton(
              const ComicGlyph(RawGlyph.chevronStart),
              semanticLabel: header.previousLabel,
              // The arrows stand on the header's keylines, their targets growing inward.
              targetAlignment: AlignmentDirectional.centerStart,
              onPressed: header.previous,
            ),
          ),
          Expanded(
            child: Center(
              heightFactor: 1,
              child: ComicMonthName(
                header.label,
                look: look,
                onPressed: header.zoomOut,
              ),
            ),
          ),
          _monthArrow(
            shown: header.index == months - 1,
            ComicIconButton(
              const ComicGlyph(RawGlyph.chevronEnd),
              semanticLabel: header.nextLabel,
              targetAlignment: AlignmentDirectional.centerEnd,
              onPressed: header.next,
            ),
          ),
        ],
      ),
      // An initial shrinks to its cell less a hair each side, so two never touch however large the reader's text.
      weekdayBuilder: (context, weekday, label) => Padding(
        padding: const EdgeInsets.symmetric(
          vertical: ComicSpace.close,
          horizontal: ComicSpace.fine,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,
            softWrap: false,
            textAlign: TextAlign.center,
            // At most twice their size, as Material's calendar: larger, seven initials fill a phone's row and touch.
            textScaler: MediaQuery.textScalerOf(context)
                .clamp(maxScaleFactor: comicCalendarScaleMost),
            style: comicTextStyle(t.type.small, look),
          ),
        ),
      ),
      monthsBuilder: (context, months) => ComicMonthsAbreast.of(context)
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: ComicSpace.room,
              children: [for (final month in months) Expanded(child: month)],
            )
          : Wrap(
              spacing: ComicSpace.room,
              runSpacing: ComicSpace.gap,
              children: [
                for (final month in months)
                  ConstrainedBox(
                    // On a phone a month is as wide as the page.
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.sizeOf(context).width < 480
                          ? double.infinity
                          : ComicDatePicker.maxWidth,
                    ),
                    child: month,
                  ),
              ],
            ),
      weekNumberBuilder: (context, number, label) => Center(
        heightFactor: 1,
        child: Text(
          label,
          maxLines: 1,
          textScaler: MediaQuery.textScalerOf(context)
              .clamp(maxScaleFactor: comicCalendarScaleMost),
          style: comicTextStyle(
            t.type.small,
            look,
          ).tabular.copyWith(color: t.colors.textSecondary),
        ),
      ),
      weekBuilder: (context, week, states, days) => Padding(
        padding: const EdgeInsets.symmetric(vertical: ComicSpace.fine),
        child: _CalendarDay(
          day: week,
          states: states,
          firstWeekday: firstDay,
          look: look,
          days: days,
        ),
      ),
      // A day's number grows at most twice, as Material's calendar on a phone: larger, it filled its cell to the rules.
      dayBuilder: (context, day, states) => MediaQuery.withClampedTextScaling(
        maxScaleFactor: comicCalendarScaleMost,
        child: switch (day.unit) {
          RawCalendarUnit.day => _CalendarDay(
            day: day,
            states: states,
            firstWeekday: firstDay,
            look: look,
          ),
          RawCalendarUnit.week => SizedBox(
            height: ComicDatePicker.dayWidth - 2 * ComicSpace.fine,
            child: Center(child: _DayNumber(day)),
          ),
          // The panels of a page, with a gutter between them.
          _ => Padding(
            padding: const EdgeInsets.all(ComicSpace.fine),
            child: _CalendarDay(
              day: day,
              states: states,
              firstWeekday: firstDay,
              look: look,
            ),
          ),
        },
      ),
    );
    return comicSized(
      look,
      onChanged != null
          ? calendar
          : ComicScreened(
              on: true,
              child: IgnorePointer(child: ExcludeFocus(child: calendar)),
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(
        DiagnosticsProperty<RawCalendarController>('controller', controller),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime>>.has('onChanged', onChanged),
      )
      ..add(IntProperty('months', months, defaultValue: 1))
      ..add(IntProperty('firstWeekday', firstWeekday, defaultValue: null))
      ..add(
        FlagProperty(
          'showWeekNumbers',
          value: showWeekNumbers,
          ifTrue: 'with week numbers',
          ifFalse: 'without week numbers',
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      );
  }
}

/// A day of a [ComicCalendar].
class _CalendarDay extends StatelessWidget {
  /// A day.
  const _CalendarDay({
    required this.day,
    required this.states,
    required this.firstWeekday,
    required this.look,
    this.days,
  });

  /// The style of the calendar.
  final RawStyleOf look;

  /// The date, and whether it is chosen, in the range, disabled or today.
  final RawCalendarDayDetails day;

  /// The states, such as hovered and focused.
  final Set<WidgetState> states;

  /// The first day of the week, which decides the column of the day.
  final int firstWeekday;

  /// The days of a week.
  final Widget? days;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final end = _isLit(day);
    final isDay = day.unit == RawCalendarUnit.day;
    final between = !end && (day.inRange || day.inPreview);
    // A lit day's contour is the ink on its lamp: the dark line's cream all but vanished on the yellow. In dark mode
    // the dark line is laid over its outer edge, where the ink was lost on the page (comicLampDarkModeLine).
    final rim = end
        ? look.side ?? BorderSide(color: c.onCaption, width: 2.5)
        : BorderSide.none;
    final shape = comicShapeOr(look, t.shapes.small, t, RawCorner.small);
    // A resting day draws its share of the month's rules (_DayRule): two days side by side, or one over another, meet
    // on one rule. Each drew its whole outline, two rules deep where days met.
    final last = DateTime(day.date.year, day.date.month + 1, 0).day;
    final column = (day.date.weekday - firstWeekday) % 7;
    //
    // A week, a month, a quarter or a year is a panel with an outline of its own.
    final rules = end || (isDay && !day.inMonth)
        ? null
        : _DayRule(
            shape: shape,
            // In error the month's rules take the danger tone, as a field's
            // rim does.
            color: comicFieldInError(context) ? c.tones.danger : c.divider,
            after: isDay && column < 6 && day.date.day < last,
            below: isDay && day.date.day + 7 <= last,
            direction: Directionality.of(context),
          );
    // Every day keeps the room its old outline took, so the numbers stand where they stood.
    final reserve = end
        ? 2.5
        : day.inMonth || !isDay
        ? 1.0
        : 0.0;
    return ComicScreened(
      on: !day.enabled,
      child: ComicHighlight(
        states: states,
        shape: shape,
        tintColor: end ? c.onCaption : null,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: end
                ? c.caption
                : between
                ? c.currentUserBackground
                : null,
            shape: shape.copyWith(side: rim),
          ),
          child: CustomPaint(
            foregroundPainter: rules,
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: ShapeDecoration(
                shape: shape.copyWith(
                  side: end ? comicLampDarkModeLine(c) : BorderSide.none,
                ),
              ),
              child: Container(
                constraints: BoxConstraints(
                  minHeight: isDay
                      ? ComicDatePicker.dayWidth
                      : math.max(
                          ComicDatePicker.dayWidth - 2 * ComicSpace.fine,
                          ComicPeriodHeight.of(context),
                        ),
                ),
                alignment: Alignment.center,
                padding: days == null
                    ? EdgeInsets.all(2.5 - reserve + 4)
                    : EdgeInsets.zero,
                // The number alone sets the cell, its capitals on the middle, so today (and its dot, laid over the
                // cell under the number) stands as tall as every day beside it (ui_core's DesignRowCheck).
                child: days ?? _DayNumber(day),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Whether [day] is on the lamp: it is chosen, or the first or the last of a
// range. All days of a chosen week are.
bool _isLit(RawCalendarDayDetails day) => day.unit == RawCalendarUnit.day
    ? day.selected || day.isRangeStart || day.isRangeEnd
    : day.isChosen;

/// The number of a day, or the name of a month, a quarter or a year. Today has a
/// dot under it.
class _DayNumber extends StatelessWidget {
  const _DayNumber(this.day);

  /// The date, and whether it is chosen, in the range, disabled or today.
  final RawCalendarDayDetails day;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final end = _isLit(day);
    // A day the calendar doesn't offer is a tint of the words' ink, as far from the days that can be chosen as
    // Material's disabled day: the screen alone left it too close to them.
    final ink = end
        ? c.onCaption
        : !day.enabled
        ? comicUnofferedDayColor(c)
        : day.inMonth
        ? c.text
        : c.textSecondary;
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        // A number never breaks: large text that outgrows the cell shrinks it whole.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: ComicCapLabel(
            display: false,
            child: Text(
              day.label,
              maxLines: 1,
              softWrap: false,
              style: t.type.body.copyWith(
                color: ink,
                fontWeight: end ? FontWeight.w800 : null,
              ),
            ),
          ),
        ),
        if (day.isToday)
          Positioned(
            bottom: -3,
            child: DecoratedBox(
              decoration: ShapeDecoration(color: ink, shape: t.shapes.full),
              child: const SizedBox(width: 4, height: 4),
            ),
          ),
      ],
    );
  }
}

/// Draws the thin lines between the days of a month.
class _DayRule extends CustomPainter {
  _DayRule({
    required this.shape,
    required this.color,
    required this.after,
    required this.below,
    required this.direction,
  });

  final OutlinedBorder shape;
  final Color color;

  /// Whether there is another day after it, and below it.
  final bool after, below;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final rtl = direction == TextDirection.rtl;
    // Where a day follows, the outline runs on under that day's rule and is
    // cut at this day's edge: its top and start reach the next day's whole,
    // so the rules cross unbroken, and no rule is laid over another.
    final outline = Rect.fromLTRB(
      rtl && after ? -1 : 0,
      0,
      !rtl && after ? size.width + 1 : size.width,
      below ? size.height + 1 : size.height,
    );
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..drawPath(
        shape.getOuterPath(outline.deflate(.5), textDirection: direction),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = color,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_DayRule oldDelegate) =>
      oldDelegate.shape != shape ||
      oldDelegate.color != color ||
      oldDelegate.after != after ||
      oldDelegate.below != below ||
      oldDelegate.direction != direction;
}

/// A calendar for a range of days, or with [unit] of whole weeks, months,
/// quarters or years, with the range as a text above it.
///
/// ```dart
/// ComicDateRangePicker(firstDate: DateTime(2026), lastDate: DateTime(2030), value: stay, onChanged: (next) => setState(() => stay = next))
/// ```
class ComicDateRangePicker extends StatefulWidget {
  /// A calendar for a range from [firstDate] to [lastDate].
  const ComicDateRangePicker({
    super.key,
    this.style,
    required this.firstDate,
    required this.lastDate,
    this.value,
    this.onChanged,
    this.errorText,
    this.months = 1,
    this.namedRanges = const [],
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
  });

  /// Its style, over [ComicComponentThemes.datePickerStyle], as in
  /// [ComicCalendar.style].
  final ComicStyle? style;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The chosen range; null for none.
  final RawDateRange? value;

  /// Called with the range when both ends are chosen; null disables it.
  final ValueChanged<RawDateRange>? onChanged;

  /// The error text under it; null when there is no error. An empty text only
  /// colours the calendar.
  ///
  /// In a [ComicFormField], give the error to that instead.
  final String? errorText;

  /// How many months it shows side by side. With months, quarters or years as
  /// [unit] they are pages of them.
  final int months;

  /// Ranges to choose by name, such as "Last 7 days".
  final List<RawNamedDateRange> namedRanges;

  /// What is chosen: days, or whole weeks, months, quarters or years.
  final RawCalendarUnit unit;

  /// The day marked as today; the device's date when null.
  final DateTime? currentDate;

  /// The first day of the week, [DateTime.monday] to [DateTime.sunday]; that of
  /// the app's language when null.
  final int? firstWeekday;

  /// Whether the number of each week is beside it. Null shows the numbers
  /// where weeks are chosen.
  final bool? showWeekNumbers;

  @override
  State<ComicDateRangePicker> createState() => _ComicDateRangePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('errorText', errorText, defaultValue: null));
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(DiagnosticsProperty<DateTime>('firstDate', firstDate))
      ..add(DiagnosticsProperty<DateTime>('lastDate', lastDate))
      ..add(
        DiagnosticsProperty<RawDateRange>('value', value, defaultValue: null),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<RawDateRange>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(IntProperty('months', months, defaultValue: 1))
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      )
      ..add(
        DiagnosticsProperty<DateTime>(
          'currentDate',
          currentDate,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<RawCalendarUnit>(
          'unit',
          unit,
          defaultValue: RawCalendarUnit.day,
        ),
      )
      ..add(IntProperty('firstWeekday', firstWeekday, defaultValue: null))
      ..add(
        DiagnosticsProperty<bool>(
          'showWeekNumbers',
          showWeekNumbers,
          defaultValue: null,
        ),
      );
  }
}

class _ComicDateRangePickerState extends State<ComicDateRangePicker> {
  late RawCalendarController _calendar = _make();

  RawCalendarController _make() => RawCalendarController(
    firstDate: widget.firstDate,
    lastDate: widget.lastDate,
    mode: RawCalendarMode.range,
    unit: widget.unit,
    selectedRange: widget.value,
    initialMonth: widget.value?.start,
    currentDate: widget.currentDate,
  );

  @override
  void didUpdateWidget(ComicDateRangePicker old) {
    super.didUpdateWidget(old);
    if (widget.unit != old.unit ||
        widget.firstDate != old.firstDate ||
        widget.lastDate != old.lastDate ||
        (widget.value != old.value &&
            widget.value != _calendar.selectedRange)) {
      _calendar.dispose();
      _calendar = _make();
    }
  }

  @override
  void dispose() {
    _calendar.dispose();
    super.dispose();
  }

  void _changed(RawDateRange? next) {
    setState(() {});
    if (next != null && next.isComplete) widget.onChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final dates = RawWidgetsLocalizations.of(context);
    final span = _calendar.selectedRange;
    final end = span?.end;
    // Material's range picker's rule: the start drops its year when the end shares it, the end when both are this
    // year's ("Nov 9 – Nov 13"), so the span stays on one line of the heading.
    final year = (widget.currentDate ?? DateTime.now()).year;
    final words = span == null
        ? '${dates.dateRangeStartLabel} – ${dates.dateRangeEndLabel}'
        : widget.unit != RawCalendarUnit.day
        ? RawPeriodWords.of(context).rangeLabel(
                span,
                unit: widget.unit,
                firstWeekday: widget.firstWeekday,
                numbersWeeks: widget.showWeekNumbers ?? true,
              ) +
              (end == null ? ' – …' : '')
        : '${(end == null || end.year == span.start.year ? dates.formatShortMonthDay : dates.formatMediumDate)(span.start)} – '
              '${end == null ? '…' : (end.year == span.start.year && end.year == year ? dates.formatShortMonthDay : dates.formatMediumDate)(end)}';
    final heading = Text(
      words,
      style: comicDisplayFor(
        words,
        t.type.section,
        locale: Localizations.maybeLocaleOf(context),
      ),
    );
    final calendar = ComicCalendar(
      style: widget.style,
      controller: _calendar,
      months: widget.months,
      firstWeekday: widget.firstWeekday,
      showWeekNumbers: widget.showWeekNumbers,
      onChanged: widget.onChanged == null
          ? null
          : (_) => _changed(_calendar.selectedRange),
    );
    return comicErrorField(
      errorText: widget.errorText,
      enabled: widget.onChanged != null,
      mergeSemantics: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            liveRegion: true,
            // The two words stay on one line: the first day chosen, which takes one, would else move the month up.
            child: span == null
                ? FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: heading,
                  )
                : heading,
          ),
          const SizedBox(height: ComicSpace.close),
          if (widget.namedRanges.isEmpty)
            calendar
          else
            ComicNamedRanges(
              controller: _calendar,
              ranges: widget.namedRanges,
              months: widget.months,
              // The months give way to the list, a little.
              width:
                  widget.months * 7 * 40 +
                  (widget.months - 1) * ComicSpace.room,
              widest: ComicMonthsAbreast.of(context)
                  ? double.infinity
                  : widget.months * ComicDatePicker.maxWidth +
                        (widget.months - 1) * ComicSpace.room,
              onChanged: _changed,
              calendar: calendar,
            ),
        ],
      ),
    );
  }
}

/// Opens a dialog with a [ComicDateRangePicker], and completes with the range,
/// or with null when the user cancels.
///
/// [namedRanges] are ranges to choose by name, such as "Last 7 days".
///
/// ```dart
/// final stay = await showComicDateRangePicker(context, firstDate: DateTime(2026), lastDate: DateTime(2030));
/// ```
Future<RawDateRange?> showComicDateRangePicker(
  BuildContext context, {
  required DateTime firstDate,
  required DateTime lastDate,
  RawDateRange? value,
  DateTime? currentDate,
  List<RawNamedDateRange> namedRanges = const [],
  RawCalendarUnit unit = RawCalendarUnit.day,
  int? firstWeekday,
  bool? showWeekNumbers,
  String? title,
  String? confirmText,
  String? cancelText,
}) {
  var picked = value;
  return showComicDialog<RawDateRange>(
    context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) {
        final (style, months) = comicRangeDialogOf(
          context,
          beside: namedRanges.isEmpty ? 0 : ComicNamedRanges.room,
        );
        return ComicDialog(
          style: style,
          title: Text(title ?? ComicLocalizations.of(context).chooseDates),
          content: [
            ComicMonthsAbreast(
              child: ComicDateRangePicker(
                firstDate: firstDate,
                lastDate: lastDate,
                value: picked,
                currentDate: currentDate,
                months: months,
                namedRanges: namedRanges,
                unit: unit,
                firstWeekday: firstWeekday,
                showWeekNumbers: showWeekNumbers,
                onChanged: (span) => setState(() => picked = span),
              ),
            ),
          ],
          actions: [
            ComicButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                cancelText ??
                    RawWidgetsLocalizations.of(context).cancelButtonLabel,
              ),
            ),
            ComicButton.filled(
              size: ComicButtonSize.small,
              onPressed: picked == null
                  ? null
                  : () => Navigator.pop(context, picked),
              child: Text(confirmText ?? ComicLocalizations.of(context).choose),
            ),
          ],
        );
      },
    ),
  );
}

// ---------------------------------------------------------------------------------------------------------------------

// ---------------------------------------------------------------------------------------------------------------------

/// A wheel to choose one of a few [values], such as a size or a number.
///
/// ```dart
/// ComicWheelPicker<int>(semanticLabel: 'Copies', values: const [1, 2, 3, 4, 5], value: copies, labelOf: (n) => '$n', onChanged: (n) => setState(() => copies = n))
/// ```
class ComicWheelPicker<T> extends StatefulWidget {
  /// A wheel with [values]. It is disabled without [onChanged].
  const ComicWheelPicker({
    super.key,
    this.style,
    required this.semanticLabel,
    required this.values,
    required this.value,
    required this.labelOf,
    this.onChanged,
    this.itemExtent = 44,
    this.visible = 5,
    this.focusNode,
    this.autofocus = false,
  }) : assert(visible > 0 && visible % 2 == 1);

  /// Its style, over [ComicComponentThemes.timePickerStyle].
  ///
  /// `textStyle` is for all values, and `foregroundColor` for those that aren't
  /// chosen.
  final ComicStyle? style;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The values, in order.
  final List<T> values;

  /// The chosen value, which must be one of [values].
  final T value;

  /// The text of a value.
  final String Function(T value) labelOf;

  /// Called with the new value; null disables it.
  final ValueChanged<T>? onChanged;

  /// The height of a row.
  final double itemExtent;

  /// How many rows it shows. It must be an odd number.
  final int visible;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// {@macro comic.autofocus}
  final bool autofocus;

  @override
  State<ComicWheelPicker<T>> createState() => _ComicWheelPickerState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IterableProperty<T>('values', values))
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(
        ObjectFlagProperty<String Function(T value)>.has('labelOf', labelOf),
      )
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged))
      ..add(DoubleProperty('itemExtent', itemExtent, defaultValue: 44))
      ..add(IntProperty('visible', visible, defaultValue: 5))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      );
  }
}

/// The height of the text in a row, at the normal text size.
const double _wheelLine = 18 * 1.2;

class _ComicWheelPickerState<T> extends State<ComicWheelPicker<T>>
    with _OwnedFocus<ComicWheelPicker<T>> {
  @override
  FocusNode? get callerFocus => widget.focusNode;

  int get _index => math.max(0, widget.values.indexOf(widget.value));

  // ui_core's picker owns its column's focus: the caller's node stands round it and hands focus in.
  void _handIn(bool focused) {
    if (!focused || !focus.hasPrimaryFocus) return;
    for (final node in focus.descendants) {
      if (node.canRequestFocus && !node.skipTraversal) {
        node.requestFocus();
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final look = comicStyleOf(
      [widget.style, t.components.timePickerStyle],
      {if (widget.onChanged == null) WidgetState.disabled},
    );
    final live = widget.onChanged != null;
    final frame = comicShapeOr(look, t.shapes.medium, t, RawCorner.medium);
    // Under an app's outline the band keeps the frame's corners, less its inset.
    final band = comicGivesOutline(look)
        ? comicInsetShape(frame, ComicSpace.close)
        : t.shapes.small;
    final picker = RawPicker(
      columns: (_) => [
        RawPickerColumn(
          itemCount: widget.values.length,
          itemLabel: (i) => widget.labelOf(widget.values[i]),
          semanticLabel: widget.semanticLabel,
        ),
      ],
      selection: [_index],
      onChanged: live
          ? (selection) {
              if (selection.first != _index) {
                widget.onChanged!(widget.values[selection.first]);
              }
            }
          : null,
      itemExtent: widget.itemExtent,
      visibleItemCount: widget.visible,
      // Comic's drum: a wider wheel than iOS's, unsqueezed, the rows off the band faded back.
      diameterRatio: 1.8,
      squeeze: 1,
      overAndUnderCenterOpacity: .6,
      autofocus: widget.autofocus,
      itemBuilder: (context, row) => Center(
        child: Text(
          row.label,
          maxLines: 1,
          // A row's words grow with the reader's text until their line fills the row (twice their size at the
          // default 44): larger, the rows would overlap and the band would cut the chosen one, so they stop there.
          textScaler: MediaQuery.textScalerOf(
            context,
          ).clamp(maxScaleFactor: math.max(1, widget.itemExtent / _wheelLine)),
          style: t.type
              .text(
                18,
                1.2,
                weight: FontWeight.w800,
                color: row.selected
                    ? c.onCaption
                    : (look.foregroundColor ?? c.text),
              )
              .merge(look.textStyle),
        ),
      ),
      columnBuilder: (context, column, wheel) => ComicHighlight(
        states: {
          for (final state in const [WidgetState.focused, WidgetState.hovered])
            if (column.states.contains(state)) state,
        },
        shape: frame,
        tint: false,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: ShapeDecoration(
            shape: frame.copyWith(
              side: comicBorderSide(
                t,
                look,
                c.darkModeLine,
              ).copyWith(width: look.side?.width ?? 2.5),
            ),
          ),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: look.backgroundColor ?? (c.dark ? c.card : c.control),
              shape: frame,
            ),
            child: ClipPath(
              clipper: ShapeBorderClipper(shape: frame),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Padding(
                    padding:
                        look.padding(Directionality.of(context)) ??
                        const EdgeInsets.symmetric(
                          horizontal: ComicSpace.close,
                        ),
                    child: SizedBox(
                      height: widget.itemExtent,
                      width: double.infinity,
                      child: DecoratedBox(
                        decoration: ShapeDecoration(
                          color: c.caption,
                          shape: band.copyWith(
                            side: BorderSide(color: c.onCaption, width: 2.5),
                          ),
                        ),
                        // In dark mode the dark line round the lamp's ink, which the page swallowed.
                        child: DecoratedBox(
                          position: DecorationPosition.foreground,
                          decoration: ShapeDecoration(
                            shape: band.copyWith(
                              side: comicLampDarkModeLine(c),
                            ),
                          ),
                          child: const SizedBox.expand(),
                        ),
                      ),
                    ),
                  ),
                  wheel,
                ],
              ),
            ),
          ),
        ),
      ),
    );
    // A picker's width at the start of a wider column, as the date picker's: its chosen band never spans a desktop
    // column.
    return comicSized(
      look,
      Align(
        alignment: AlignmentDirectional.topStart,
        widthFactor: 1,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: ComicDatePicker.maxWidth),
          child: Focus(
            focusNode: focus,
            skipTraversal: true,
            includeSemantics: false,
            onFocusChange: _handIn,
            child: LimitedBox(
              maxWidth: 200,
              child: ComicScreened(on: !live, child: picker),
            ),
          ),
        ),
      ),
    );
  }
}

/// A field for a code that was sent to the user, with a box for each digit.
///
/// The device can fill in a code from a text message.
///
/// ```dart
/// ComicInputOtp(labelText: 'Verification code', length: 6, onCompleted: verify)
/// ```
class ComicInputOtp extends StatefulWidget {
  /// A field for [length] digits.
  const ComicInputOtp({
    super.key,
    this.style,
    required this.labelText,
    this.length = 6,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.errorText,
    this.enabled = true,
    this.focusNode,
    this.autofocus = false,
    this.textInputAction = TextInputAction.done,
    this.onCompleted,
    this.onEditingComplete,
    this.decorate,
    this.failureLine,
    this.inputFormatters = const [],
    this.autofillHints = const [AutofillHints.oneTimeCode],
  }) : assert(length > 0);

  /// The label. It is also the name for a screen reader.
  final String labelText;

  /// The number of digits.
  final int length;

  /// The controller for the code; null creates one.
  final TextEditingController? controller;

  /// Called when the code changes.
  final ValueChanged<String>? onChanged;

  /// Called with the code when the user presses Enter, or the button for done
  /// on an on-screen keyboard.
  final ValueChanged<String>? onSubmitted;

  /// The error text under it; null when there is no error.
  final String? errorText;

  /// Whether it can be used.
  final bool enabled;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// What the Enter key of an on-screen keyboard does.
  final TextInputAction textInputAction;

  /// Called with the code when all boxes are filled.
  final ValueChanged<String>? onCompleted;

  /// Called with Enter, before [onSubmitted]. When it is set, the field keeps
  /// the focus.
  final VoidCallback? onEditingComplete;

  /// Wraps the boxes in a widget of your own, such as a `Semantics`.
  final Widget Function(Widget input)? decorate;

  /// Wraps the error text in a widget of your own.
  final Widget Function(Widget line)? failureLine;

  /// Rules for what can be typed, before the field's own.
  final List<TextInputFormatter> inputFormatters;

  /// What the device can fill in.
  final Iterable<String> autofillHints;

  /// {@macro comic.style}
  ///
  /// The width is that of all boxes together, and the height that of each box.
  /// Doesn't use `foregroundColor` and `padding`.
  final ComicStyle? style;

  @override
  State<ComicInputOtp> createState() => _ComicInputOtpState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText))
      ..add(IntProperty('length', length, defaultValue: 6))
      ..add(
        DiagnosticsProperty<TextEditingController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onSubmitted',
          onSubmitted,
        ),
      )
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        FlagProperty(
          'enabled',
          value: enabled,
          ifFalse: 'enabled: false',
          defaultValue: true,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      )
      ..add(
        EnumProperty<TextInputAction>(
          'textInputAction',
          textInputAction,
          defaultValue: TextInputAction.done,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onCompleted',
          onCompleted,
        ),
      )
      ..add(
        ObjectFlagProperty<VoidCallback>.has(
          'onEditingComplete',
          onEditingComplete,
        ),
      )
      ..add(
        ObjectFlagProperty<Widget Function(Widget input)>.has(
          'decorate',
          decorate,
        ),
      )
      ..add(
        ObjectFlagProperty<Widget Function(Widget line)>.has(
          'failureLine',
          failureLine,
        ),
      )
      ..add(
        IterableProperty<TextInputFormatter>(
          'inputFormatters',
          inputFormatters,
          defaultValue: const [],
        ),
      )
      ..add(
        IterableProperty<String>(
          'autofillHints',
          autofillHints,
          defaultValue: const [AutofillHints.oneTimeCode],
        ),
      )
      ..add(
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}

class _ComicInputOtpState extends State<ComicInputOtp> {
  late RawOtpController _code = _make();

  RawOtpController _make() =>
      RawOtpController(length: widget.length, text: widget.controller);

  @override
  void didUpdateWidget(ComicInputOtp old) {
    super.didUpdateWidget(old);
    if (old.length != widget.length ||
        !identical(old.controller, widget.controller)) {
      final stale = _code;
      _code = _make();
      // The field lets go of the old controller while it updates, after this.
      WidgetsBinding.instance.addPostFrameCallback((_) => stale.dispose());
    }
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Widget _box(
    BuildContext context,
    RawOtpSlot slot,
    TextDirection page,
    bool pointed,
  ) {
    final t = ComicTheme.of(context), c = t.colors;
    final live = slot.active && slot.focused;
    final look = comicStyleOf(
      [widget.style, t.components.textFieldStyle],
      {
        if (live) WidgetState.focused,
        if (slot.isError || comicFieldInError(context)) WidgetState.error,
        if (!slot.enabled) WidgetState.disabled,
      },
    );
    final rim = comicBorderSide(
      t,
      look,
      slot.isError || comicFieldInError(context)
          ? c.tones.danger
          : c.darkModeLine,
    );
    // The boxes read left to right in any app; their corners mirror with the page's.
    final shape = comicPlacedShape(
      comicPartShape(t, look, RawCorner.small),
      page,
    );
    // The box taking the next character wears the look's ring, as a text field does.
    return ComicScreened(
      on: !slot.enabled,
      child: ComicHighlight(
        states: {
          if (live)
            WidgetState.focused
          else if (pointed && slot.enabled)
            WidgetState.hovered,
        },
        shape: shape,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: look.backgroundColor ?? (c.dark ? c.card : c.control),
            shape: shape.copyWith(side: rim),
          ),
          child: SizedBox(
            // An app's size slots set each box's height.
            height: comicSideOf(
              look,
              math.max(comicTargetOf(context), t.density.height(52)),
              vertical: true,
            ),
            child: Center(
              child: slot.filled
                  ? Text(
                      slot.character,
                      style: _inputText(t).merge(look.textStyle),
                    )
                  : live
                  ? SizedBox(
                      width: 2,
                      height: 22,
                      child: ColoredBox(color: _inputInk(c)),
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    Widget code(bool pointed) => RawOtpField(
      controller: _code,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      enabled: widget.enabled,
      isError: widget.errorText != null,
      semanticLabel: widget.labelText,
      textInputAction: widget.textInputAction,
      onEditingComplete: widget.onEditingComplete,
      onSubmitted: widget.onSubmitted,
      inputFormatters: widget.inputFormatters,
      autofillHints: widget.autofillHints,
      onChanged: widget.onChanged,
      onCompleted: widget.onCompleted,
      contextMenuBuilder: (_, anchors, items) => ComicTextContextMenu(
        anchors: anchors,
        buttonItems: ComicTextContextMenu.labelled(context, items),
      ),
      layoutBuilder: (context, slots) => Row(
        children: [
          for (final (i, slot) in slots.indexed) ...[
            if (i > 0) const SizedBox(width: ComicSpace.close),
            Expanded(child: slot),
          ],
        ],
      ),
      slotBuilder: (boxContext, slot) =>
          _box(boxContext, slot, Directionality.of(context), pointed),
    );
    // The boxes are one field: they answer a pointer together.
    final field = _Pointed(builder: (context, pointed) => code(pointed));
    return _fieldColumn(
      t,
      label: widget.labelText,
      error: widget.errorText,
      hinted: false,
      failureLine: widget.failureLine,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: widget.length * 60.0),
          // The boxes' row in the box its size slots ask; the label and the error stand outside it.
          child: comicSized(
            comicStyleOf([widget.style, t.components.textFieldStyle], const {}),
            widget.decorate?.call(field) ?? field,
          ),
        ),
      ),
    );
  }
}
