/// Fields: the text area, search, password, one-time code, combobox and tag
/// input, a field with a unit, and [GlossFormField], which gives any control a
/// label, help and error.
library;

import 'parts/part_style.dart';
import 'parts/searching.dart';
import 'parts/content.dart';

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'button.dart';
import 'parts/corners.dart';
import 'fonts.dart';
import 'parts/chevron.dart';
import 'parts/entry_parts.dart';
import 'parts/field_frame.dart';
import 'parts/glaze_state.dart';
import 'parts/menu_parts.dart';
import 'parts/option_row.dart';
import 'surface.dart';
import 'text_field.dart';
import 'parts/glyph.dart';

import 'theme.dart';

String _words(Object option) => option.toString();

/// A small round button at the end of a field.
const GlossStyle _wellBead = GlossStyle(
  fixedSize: WidgetStatePropertyAll(Size(32, 32)),
  iconSize: WidgetStatePropertyAll(18),
);

/// Rebuilds [child] when [focusNode] gains or loses the focus.
class _OnFocus extends StatelessWidget {
  const _OnFocus({required this.focusNode, required this.builder});

  final FocusNode focusNode;
  final Widget Function(BuildContext context, bool focused) builder;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: focusNode,
    builder: (context, _) => builder(context, focusNode.hasFocus),
  );
}

/// Creates a controller and a focus node where none are given.
mixin _OwnsEntry<W extends StatefulWidget> on State<W> {
  TextEditingController? get givenController;
  FocusNode? get givenFocusNode;

  TextEditingController? _ownController;
  FocusNode? _ownFocus;

  TextEditingController get controller =>
      givenController ?? (_ownController ??= TextEditingController());
  FocusNode get focusNode => givenFocusNode ?? (_ownFocus ??= FocusNode());

  @override
  void dispose() {
    _ownController?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }
}

/// A field for several lines of text, which grows from [minLines] as they are
/// typed.
///
/// ```dart
/// GlossTextArea(labelText: 'Notes', hintText: 'What to remember next time')
/// ```
class GlossTextArea extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// A text area.
  const GlossTextArea({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.labelText,
    this.hint,
    this.hintText,
    this.suggestion,
    this.helper,
    this.helperText,
    this.error,
    this.errorText,
    this.onChanged,
    this.enabled = true,
    this.readOnly = false,
    this.minLines = 3,
    this.maxLines,
    this.style,
  });

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// Custom label content.
  final Widget? label;

  /// Shown while it is empty.
  final String? hintText;

  /// How the text could go on: the whole text, from its first letter. What it
  /// adds stands faintly after the caret while that is at the end. Tab takes
  /// all of it, Alt (Ctrl on Windows) with the arrow key one word, and Escape
  /// hides it; a phone shows a button.
  final String? suggestion;

  /// Custom hint content.
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// Custom helper content.
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// Custom error content.
  final Widget? error;

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the text can be selected but not changed.
  final bool readOnly;

  /// The fewest lines it shows.
  final int minLines;

  /// The most lines it grows to before it scrolls; null for no limit.
  final int? maxLines;

  /// Its style, over [GlossThemeData.textFieldStyle].
  ///
  /// Doesn't use `alignment`, `mouseCursor` and `tapTargetSize`.
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) => GlossTextField(
    controller: controller,
    focusNode: focusNode,
    label: label,
    hint: hint,
    helper: helper,
    error: error,
    labelText: labelText,
    hintText: hintText,
    suggestion: suggestion,
    helperText: helperText,
    errorText: errorText,
    onChanged: onChanged,
    enabled: enabled,
    readOnly: readOnly,
    minLines: minLines,
    maxLines: maxLines,
    keyboardType: TextInputType.multiline,
    textInputAction: TextInputAction.newline,
    style: GlossStyle.layered([style, GlossTheme.of(context).textAreaStyle]),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('suggestion', suggestion, defaultValue: null))
      ..add(IntProperty('minLines', minLines))
      ..add(IntProperty('maxLines', maxLines, defaultValue: null));
  }
}

/// A search field, with a button that clears it once it has text.
///
/// ```dart
/// GlossSearchField(hintText: 'Search recipes', onChanged: (query) {})
/// ```
class GlossSearchField extends StatefulWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// A search field.
  const GlossSearchField({
    super.key,
    this.controller,
    this.focusNode,
    this.hint,
    this.hintText,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.autofocus = false,
    this.semanticLabel,
    this.style,
  });

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Shown while the field is empty; the platform's word for search when null.
  final String? hintText;

  /// Custom hint content.
  final Widget? hint;

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// Enter: search now.
  final ValueChanged<String>? onSubmitted;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The name for a screen reader; [hintText] when null.
  final String? semanticLabel;

  /// Its style, over [GlossThemeData.searchFieldStyle].
  ///
  /// Doesn't use `foreground`, `iconColor`, `alignment`, `mouseCursor` and
  /// `tapTargetSize`.
  final GlossStyle? style;

  @override
  State<GlossSearchField> createState() => _GlossSearchFieldState();
}

class _GlossSearchFieldState extends State<GlossSearchField>
    with _OwnsEntry<GlossSearchField> {
  @override
  TextEditingController? get givenController => widget.controller;
  @override
  FocusNode? get givenFocusNode => widget.focusNode;

  void _clear() {
    controller.clear();
    widget.onChanged?.call('');
    focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final hint = widget.hintText ?? words.searchFieldLabel;
    return RawEscapeClears(
      child: _OnFocus(
        focusNode: focusNode,
        builder: (context, focused) {
          final states = {
            if (!widget.enabled) WidgetState.disabled,
            if (focused) WidgetState.focused,
            // A form field round it in error.
            if (RawInputDecorator.isErrorOf(context)) WidgetState.error,
          };
          final layered = RawStyleOf([
            widget.style,
            theme.searchFieldStyle,
          ], states);
          return GlossEntryWell(
            styles: layered,
            focusNode: focusNode,
            enabled: widget.enabled,
            decoration:
                glossEntryDecoration(
                  theme,
                  states,
                  fill: layered.backgroundColor,
                  edge: layered.sideColor,
                  radius: glossGrownHeight(context, theme.controlHeight) / 2,
                ).copyWith(
                  shape: glossMould(layered, theme),
                  side: layered.side,
                  depth: layered.depth,
                  shadows: layered.shadows,
                  corners: glossCornersOf(
                    theme,
                    layered,
                    RawCorner.full,
                    Directionality.of(context),
                  ),
                ),
            leading: const GlossRoleIcon(LucideIcons.search),
            trailing: ListenableBuilder(
              listenable: controller,
              builder: (context, _) =>
                  controller.text.isEmpty || !widget.enabled
                  ? const SizedBox(width: GlossSpacing.small)
                  : GlossIconButton.plain(
                      onPressed: _clear,
                      tooltip: words.clearButtonTooltip,
                      style: _wellBead,
                      icon: const GlossRoleIcon(
                        LucideIcons.x,
                        role: RawGlyph.clear,
                      ),
                    ),
            ),
            // A stop of its own: words beside the field don't run into its name.
            child: Semantics(
              container: true,
              child: GlossEntryText(
                controller: controller,
                focusNode: focusNode,
                hint: hint,
                hintWidget: widget.hint,
                enabled: widget.enabled,
                autofocus: widget.autofocus,
                textInputAction: TextInputAction.search,
                semanticLabel: widget.semanticLabel ?? hint,
                onChanged: widget.onChanged,
                onSubmitted: widget.onSubmitted,
                textStyle: layered.textStyle,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A password field, with a button that shows and hides the text.
///
/// ```dart
/// GlossPasswordField(labelText: 'Password', onChanged: (value) {})
/// ```
class GlossPasswordField extends StatefulWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// A password field.
  const GlossPasswordField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.labelText,
    this.hint,
    this.hintText,
    this.helper,
    this.helperText,
    this.error,
    this.errorText,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.autofillHints = const [AutofillHints.password],
    this.style,
  });

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// Custom label content.
  final Widget? label;

  /// Shown while it is empty.
  final String? hintText;

  /// Custom hint content.
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// Custom helper content.
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// Custom error content.
  final Widget? error;

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// Enter.
  final ValueChanged<String>? onSubmitted;

  /// Whether it can be used.
  final bool enabled;

  /// What autofill can offer: a saved password by default. Use
  /// [AutofillHints.newPassword] where one is made.
  final Iterable<String> autofillHints;

  /// Its style, over [GlossThemeData.textFieldStyle].
  ///
  /// Doesn't use `foreground`, `iconColor`, `alignment`, `mouseCursor` and
  /// `tapTargetSize`.
  final GlossStyle? style;

  @override
  State<GlossPasswordField> createState() => _GlossPasswordFieldState();
}

class _GlossPasswordFieldState extends State<GlossPasswordField>
    with _OwnsEntry<GlossPasswordField> {
  @override
  TextEditingController? get givenController => widget.controller;
  @override
  FocusNode? get givenFocusNode => widget.focusNode;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    return GlossFieldFrame(
      label: widget.label,
      helper: widget.helper,
      error: widget.error,
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      enabled: widget.enabled,
      child: RawPasswordReveal(
        focusNode: focusNode,
        builder: (context, password) => _OnFocus(
          focusNode: focusNode,
          builder: (context, focused) {
            final states = {
              if (!widget.enabled) WidgetState.disabled,
              if (focused) WidgetState.focused,
              if (widget.error != null ||
                  widget.errorText != null ||
                  RawInputDecorator.isErrorOf(context))
                WidgetState.error,
            };
            final layered = RawStyleOf([
              widget.style,
              theme.passwordFieldStyle,
              theme.textFieldStyle,
            ], states);
            return GlossEntryWell(
              styles: layered,
              focusNode: focusNode,
              enabled: widget.enabled,
              decoration:
                  glossEntryDecoration(
                    theme,
                    states,
                    fill: layered.backgroundColor,
                    edge: layered.sideColor,
                  ).copyWith(
                    shape: glossMould(layered, theme),
                    side: layered.side,
                    depth: layered.depth,
                    shadows: layered.shadows,
                    corners: glossCornersOf(
                      theme,
                      layered,
                      RawCorner.small,
                      Directionality.of(context),
                    ),
                  ),
              trailing: GlossIconButton.plain(
                onPressed: widget.enabled ? password.toggle : null,
                tooltip: password.toggleLabel,
                isSelected: !password.obscured,
                style: _wellBead,
                icon: Icon(
                  password.obscured ? LucideIcons.eye : LucideIcons.eyeOff,
                ),
              ),
              child: GlossEntryText(
                controller: controller,
                focusNode: focusNode,
                hint: widget.hintText,
                hintWidget: widget.hint,
                obscureText: password.obscured,
                enabled: widget.enabled,
                autofillHints: widget.autofillHints,
                keyboardType: TextInputType.visiblePassword,
                semanticLabel: widget.labelText,
                onChanged: widget.onChanged,
                onSubmitted: widget.onSubmitted,
                textStyle: layered.textStyle,
              ),
            );
          },
        ),
      ),
    );
  }
}

/// A text field with something at its start or end: a unit, a prefix such as
/// https://, an icon or a button.
///
/// ```dart
/// GlossInputGroup(labelText: 'Weight', suffixText: 'kg', keyboardType: TextInputType.number)
/// ```
class GlossInputGroup extends StatefulWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// A field with add-ons.
  const GlossInputGroup({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.labelText,
    this.hint,
    this.hintText,
    this.helper,
    this.helperText,
    this.error,
    this.errorText,
    this.prefixText,
    this.suffixText,
    this.leading,
    this.trailing,
    this.keyboardType,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.style,
  });

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// Custom label content.
  final Widget? label;

  /// Shown while it is empty.
  final String? hintText;

  /// Custom hint content.
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// Custom helper content.
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// Custom error content.
  final Widget? error;

  /// Text at the start, such as https://.
  final String? prefixText;

  /// Text at the end, such as kg.
  final String? suffixText;

  /// An icon at the start.
  final Widget? leading;

  /// A button at the end.
  final Widget? trailing;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// Rules for what can be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Called with the text when it changes.
  final ValueChanged<String>? onChanged;

  /// Enter.
  final ValueChanged<String>? onSubmitted;

  /// Whether it can be used.
  final bool enabled;

  /// Its style, over [GlossThemeData.textFieldStyle].
  final GlossStyle? style;

  @override
  State<GlossInputGroup> createState() => _GlossInputGroupState();
}

class _GlossInputGroupState extends State<GlossInputGroup>
    with _OwnsEntry<GlossInputGroup> {
  @override
  TextEditingController? get givenController => widget.controller;
  @override
  FocusNode? get givenFocusNode => widget.focusNode;

  Widget _addOn(GlossThemeData theme, String words, {required bool start}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!start) const _Seam(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: GlossSpacing.medium),
          child: RawCapCenter(
            capHeightFactor: glossCapHeightFactor,
            child: Text(
              words,
              style: glossAffixStyle(theme, enabled: widget.enabled),
            ),
          ),
        ),
        if (start) const _Seam(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    return GlossFieldFrame(
      label: widget.label,
      helper: widget.helper,
      error: widget.error,
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      enabled: widget.enabled,
      child: RawInputGroup(
        focusNode: focusNode,
        enabled: widget.enabled,
        isError:
            widget.error != null ||
            widget.errorText != null ||
            RawInputDecorator.isErrorOf(context),
        builder: (context, states, child) {
          final layered = RawStyleOf([
            widget.style,
            theme.inputGroupStyle,
            theme.textFieldStyle,
          ], states);
          return ConstrainedBox(
            constraints: glossConstraints(
              layered,
              minimum: Size(0, glossGrownHeight(context, theme.controlHeight)),
            ),
            child: GlossGlazePointerSurface(
              enabled: widget.enabled,
              decoration:
                  glossEntryDecoration(
                    theme,
                    states,
                    fill: layered.backgroundColor,
                    edge: layered.sideColor,
                  ).copyWith(
                    shape: glossMould(layered, theme),
                    side: layered.side,
                    depth: layered.depth,
                    shadows: layered.shadows,
                    corners: glossCornersOf(
                      theme,
                      layered,
                      RawCorner.small,
                      Directionality.of(context),
                    ),
                  ),
              child: glossPartBody(
                context,
                layered,
                (_) => child,
                decorate: false,
                size: false,
              ),
            ),
          );
        },
        child: Row(
          children: [
            if (widget.prefixText != null)
              _addOn(theme, widget.prefixText!, start: true),
            if (widget.leading != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: GlossSpacing.medium,
                ),
                child: IconTheme.merge(
                  data: IconThemeData(
                    size: 20,
                    color: theme.colors.textSecondary,
                  ),
                  child: widget.leading!,
                ),
              ),
            Expanded(
              child: Padding(
                // At the edge of the field, as in a text field.
                padding: EdgeInsetsDirectional.only(
                  start: widget.leading != null
                      ? GlossSpacing.small
                      : widget.prefixText == null
                      ? GlossSpacing.regular
                      : GlossSpacing.medium,
                  end: widget.suffixText == null && widget.trailing == null
                      ? GlossSpacing.regular
                      : GlossSpacing.medium,
                ),
                child: GlossEntryText(
                  controller: controller,
                  focusNode: focusNode,
                  hint: widget.hintText,
                  hintWidget: widget.hint,
                  enabled: widget.enabled,
                  keyboardType: widget.keyboardType,
                  inputFormatters: widget.inputFormatters,
                  semanticLabel: widget.labelText,
                  onChanged: widget.onChanged,
                  onSubmitted: widget.onSubmitted,
                ),
              ),
            ),
            if (widget.trailing != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  end: GlossSpacing.tight,
                ),
                child: widget.trailing,
              ),
            if (widget.suffixText != null)
              _addOn(theme, widget.suffixText!, start: false),
          ],
        ),
      ),
    );
  }
}

/// The line between a field's text and its prefix or suffix.
class _Seam extends StatelessWidget {
  const _Seam();

  @override
  Widget build(BuildContext context) {
    final c = GlossTheme.of(context).colors;
    return SizedBox(
      width: 2,
      height: 24,
      child: Row(
        children: [
          Expanded(child: ColoredBox(color: c.wellShade)),
          Expanded(child: ColoredBox(color: c.lip.withValues(alpha: 0.7))),
        ],
      ),
    );
  }
}

/// A field for a one-time code, with a box for each character. Pasting fills
/// them all.
///
/// ```dart
/// GlossOtpField(length: 6, onCompleted: (code) {})
/// ```
class GlossOtpField extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// A code of [length] characters.
  const GlossOtpField({
    super.key,
    this.length = 6,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.onCompleted,
    this.enabled = true,
    this.isError = false,
    this.obscureText = false,
    this.autofocus = false,
    this.semanticLabel,
    this.style,
  });

  /// How many characters.
  final int length;

  /// The code; null creates a controller.
  final RawOtpController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Called when the code changes.
  final ValueChanged<String>? onChanged;

  /// Called with the code once it is complete.
  final ValueChanged<String>? onCompleted;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the code was wrong.
  final bool isError;

  /// Whether the characters are hidden.
  final bool obscureText;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The name for a screen reader; `RawWidgetsLocalizations.oneTimeCodeLabel`
  /// when null.
  final String? semanticLabel;

  /// Its style, over [GlossThemeData.otpFieldStyle].
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).otpFieldStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    // A code reads left to right in any app, but each box is the app's
    // porcelain: its light and an app's corners follow the app's reading
    // direction, as every other field's do.
    final direction = Directionality.of(context);
    // The boxes start under the label, as every field's words do (the
    // code centres them in whatever width it is given).
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      child: RawOtpField(
        length: length,
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        onCompleted: onCompleted,
        enabled: enabled,
        isError: isError || RawInputDecorator.isErrorOf(context),
        obscureText: obscureText,
        autofocus: autofocus,
        textDirection: TextDirection.ltr,
        semanticLabel: semanticLabel,
        layoutBuilder: (context, slots) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, slot) in slots.indexed) ...[
              if (i > 0)
                SizedBox(
                  width: length == 6 && i == 3
                      ? GlossSpacing.large
                      : GlossSpacing.small,
                ),
              slot,
            ],
          ],
        ),
        slotBuilder: (context, slot) {
          final states = {
            if (!slot.enabled) WidgetState.disabled,
            if (slot.focused && slot.active) WidgetState.focused,
            if (slot.isError) WidgetState.error,
          };
          final layered = RawStyleOf([style, theme.otpFieldStyle], states);
          final box = SizedBox(
            width: 44,
            height: theme.controlHeight + 4,
            child: GlossGlazePointerSurface(
              enabled: slot.enabled,
              decoration:
                  glossEntryDecoration(
                    theme,
                    states,
                    fill: layered.backgroundColor,
                    edge: layered.sideColor,
                  ).copyWith(
                    shape: glossMould(layered, theme),
                    side: layered.side,
                    depth: layered.depth,
                    shadows: layered.shadows,
                    corners: glossCornersOf(
                      theme,
                      layered,
                      RawCorner.small,
                      direction,
                    ),
                  ),
              child: Center(
                child: Text(
                  slot.obscured && slot.character.isNotEmpty
                      ? '•'
                      : slot.character,
                  style: theme.textTheme.title
                      .copyWith(
                        color: slot.enabled ? c.text : c.textDisabled,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      )
                      .merge(layered.textStyle),
                ),
              ),
            ),
          );
          return Directionality(textDirection: direction, child: box);
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('length', length))
      ..add(FlagProperty('isError', value: isError, ifTrue: 'error'));
  }
}

// The panel of a combobox's and a tag input's list, as far from the field as a
// select's, over it and under it.
Widget _panel(BuildContext context, Widget list) => Padding(
  padding: const EdgeInsets.symmetric(vertical: GlossSpacing.tight),
  child: glossArrival(
    RawCombobox.animationOf(context),
    RawCombobox.sideOf(context) ?? RawPopoverSide.below,
    GlossSurface(
      decoration: glossPanelDecoration(
        GlossTheme.of(context).colors,
        radius: glossCorner(GlossTheme.of(context), RawCorner.medium),
      ),
      child: Padding(
        padding: const EdgeInsets.all(glossPanelInset),
        child: list,
      ),
    ),
  ),
);

// As the list of a GlossSelect.
RawMotion _listMotion(BuildContext context) {
  final spring = GlossTheme.of(context).motion.panelSpring;
  return RawMotion.spring(
    dampingRatio: spring.dampingRatio,
    stiffness: spring.stiffness,
  );
}

Widget _nothing(BuildContext context) {
  final theme = GlossTheme.of(context);
  return Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: GlossSpacing.medium,
      vertical: GlossSpacing.medium,
    ),
    child: Text(
      RawWidgetsLocalizations.of(context).noResultsLabel,
      style: theme.textTheme.secondary,
    ),
  );
}

// A search that failed: what happened, and Try again as an option row, lit
// while the keys are on it (the focus stays in the field).
Widget _failed(BuildContext context, RawSearchError error) {
  final theme = GlossTheme.of(context);
  final words = RawWidgetsLocalizations.of(context);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(
          GlossSpacing.medium,
          GlossSpacing.medium,
          GlossSpacing.medium,
          GlossSpacing.small,
        ),
        child: Text(
          words.searchFailedMessage,
          style: theme.textTheme.secondary,
        ),
      ),
      Semantics(
        button: true,
        label: words.retryButtonLabel,
        onTap: error.retry,
        excludeSemantics: true,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: error.retry,
            child: GlossOptionRow(
              label: Text(words.retryButtonLabel),
              states: {if (error.focused) WidgetState.focused},
            ),
          ),
        ),
      ),
    ],
  );
}

/// A text field with a list of matching options, which opens while typing.
/// Enter takes the highlighted option.
///
/// ```dart
/// GlossCombobox<String>(labelText: 'Cuisine', options: const ['Indian', 'Italian', 'Japanese'], onSelected: (cuisine) {})
/// ```
class GlossCombobox<T extends Object> extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// A combobox over [options].
  const GlossCombobox({
    super.key,
    this.options = const [],
    this.search,
    this.value,
    this.onSelected,
    this.displayStringForOption,
    this.isOptionEnabled,
    this.requireSelection = false,
    this.debounceDuration,
    this.controller,
    this.focusNode,
    this.label,
    this.labelText,
    this.hint,
    this.hintText,
    this.helper,
    this.helperText,
    this.error,
    this.errorText,
    this.enabled = true,
    this.semanticLabel,
    this.style,
  });

  /// The options, filtered by the text.
  final Iterable<T> options;

  /// Finds the options for a text, as from a server, in place of filtering
  /// [options].
  final RawOptionSearch<T>? search;

  /// The option taken.
  final T? value;

  /// Called with the option the user chose.
  final ValueChanged<T>? onSelected;

  /// An option's text; its `toString` when null.
  final String Function(T option)? displayStringForOption;

  /// Whether an option can be chosen; all can when null.
  final bool Function(T option)? isOptionEnabled;

  /// Whether the field must hold an option when it loses the focus.
  final bool requireSelection;

  /// How long typing has to pause before [search] runs; null runs it at once.
  /// While it runs the list says so, and when it fails it offers "Try again".
  final Duration? debounceDuration;

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// Custom label content.
  final Widget? label;

  /// Shown while it is empty.
  final String? hintText;

  /// Custom hint content.
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// Custom helper content.
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// Custom error content.
  final Widget? error;

  /// Whether it can be used.
  final bool enabled;

  /// The name for a screen reader; null uses [labelText].
  final String? semanticLabel;

  /// Its style, over [GlossThemeData.comboboxStyle].
  ///
  /// Doesn't use `foreground`, `iconColor`, `alignment`, `mouseCursor` and
  /// `tapTargetSize`.
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final words = displayStringForOption ?? _words;
    return GlossFieldFrame(
      label: label,
      helper: helper,
      error: error,
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      child: RawCombobox<T>(
        options: options,
        search: search,
        value: value,
        onSelected: onSelected,
        displayStringForOption: words,
        isOptionEnabled: isOptionEnabled,
        requireSelection: requireSelection,
        controller: controller,
        focusNode: focusNode,
        highlightFollowsPointer: true,
        focusedByKeysOnly: true,
        semanticLabel: semanticLabel ?? labelText,
        fieldBuilder: (context, field) => _OnFocus(
          focusNode: field.focusNode,
          builder: (context, focused) {
            final states = {
              if (!enabled) WidgetState.disabled,
              if (focused) WidgetState.focused,
              if (error != null ||
                  errorText != null ||
                  RawInputDecorator.isErrorOf(context))
                WidgetState.error,
            };
            final layered = RawStyleOf([style, theme.comboboxStyle], states);
            return GlossEntryWell(
              styles: layered,
              focusNode: field.focusNode,
              enabled: enabled,
              decoration:
                  glossEntryDecoration(
                    theme,
                    states,
                    fill: layered.backgroundColor,
                    edge: layered.sideColor,
                  ).copyWith(
                    shape: glossMould(layered, theme),
                    side: layered.side,
                    depth: layered.depth,
                    shadows: layered.shadows,
                    corners: glossCornersOf(
                      theme,
                      layered,
                      RawCorner.small,
                      Directionality.of(context),
                    ),
                  ),
              // The select's dial bead, seated as the select seats it:
              // the two read as one kind of field.
              trailing: Padding(
                padding: const EdgeInsetsDirectional.only(
                  end: 7 - GlossSpacing.tight,
                ),
                // Turned while the list is open, as the select's.
                child: GlossDialBead(
                  size: theme.controlHeight - 14,
                  enabled: enabled,
                  open: field.isOpen,
                ),
              ),
              // Enter takes the lit option and keeps the focus here (on
              // the web a restarted input would lose the typing).
              child: GlossEntryText(
                controller: field.controller,
                focusNode: field.focusNode,
                hint: hintText,
                hintWidget: hint,
                enabled: enabled,
                // The field is named as its label reads (ui_core's
                // semanticLabel names the list of options).
                semanticLabel: semanticLabel ?? labelText,
                // The text input says whether its list is open, as the
                // select's button does.
                expanded: field.isOpen,
                onEditingComplete: field.submit,
                textStyle: layered.textStyle,
              ),
            );
          },
        ),
        optionBuilder: (context, option, states) =>
            GlossOptionRow(label: Text(words(option)), states: states),
        motion: _listMotion(context),
        surfaceBuilder: _panel,
        emptyBuilder: _nothing,
        debounceDuration: debounceDuration,
        loadingBuilder: glossSearching,
        errorBuilder: _failed,
      ),
    );
  }
}

/// A field that holds several values as tags. Enter or a comma turns the text
/// into a tag.
///
/// ```dart
/// GlossTagInput<String>(labelText: 'Pantry', values: const ['Rice'], onChanged: (values) {}, onCreate: (text) => text)
/// ```
class GlossTagInput<T extends Object> extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// A field with the tags [values].
  const GlossTagInput({
    super.key,
    required this.values,
    required this.onChanged,
    this.options = const [],
    this.search,
    this.onCreate,
    this.displayStringForOption,
    this.isOptionEnabled,
    this.maxTags,
    this.debounceDuration,
    this.controller,
    this.focusNode,
    this.label,
    this.labelText,
    this.hint,
    this.hintText,
    this.helper,
    this.helperText,
    this.error,
    this.errorText,
    this.enabled = true,
    this.semanticLabel,
    this.style,
  });

  /// The tags.
  final List<T> values;

  /// Called with the new tags.
  final ValueChanged<List<T>> onChanged;

  /// Suggestions, filtered by the text.
  final Iterable<T> options;

  /// Finds the suggestions for a text, in place of filtering [options].
  final RawOptionSearch<T>? search;

  /// Turns text into a tag; null allows only suggestions.
  final T? Function(String text)? onCreate;

  /// A tag's text; its `toString` when null.
  final String Function(T value)? displayStringForOption;

  /// Whether a suggestion can be chosen; all can when null.
  final bool Function(T option)? isOptionEnabled;

  /// The most tags it holds.
  final int? maxTags;

  /// How long typing has to pause before [search] runs; null runs it at once.
  /// While it runs the list says so, and when it fails it offers "Try again".
  final Duration? debounceDuration;

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// Custom label content.
  final Widget? label;

  /// Shown while it is empty.
  final String? hintText;

  /// Custom hint content.
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// Custom helper content.
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// Custom error content.
  final Widget? error;

  /// Whether it can be used.
  final bool enabled;

  /// The name for a screen reader; null uses [labelText].
  final String? semanticLabel;

  /// Its style, over [GlossThemeData.tagInputStyle].
  ///
  /// Doesn't use `foreground`, `iconColor`, `alignment`, `iconSize`,
  /// `mouseCursor` and `tapTargetSize`.
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final words = displayStringForOption ?? _words;
    final input = RawTagInput<T>(
      values: values,
      onChanged: enabled ? onChanged : (_) {},
      options: options,
      search: search,
      onCreate: onCreate,
      displayStringForOption: words,
      isOptionEnabled: isOptionEnabled,
      maxTags: maxTags,
      controller: controller,
      focusNode: focusNode,
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
      semanticLabel: semanticLabel ?? labelText,
      // The typing line: its whole slot takes a tap (as a field's well
      // does), and its words stand where every field's and its list's do.
      // Beside tags it is a short line after the last (it scrolls as it
      // fills), so the tags and the line share a row; alone it spans the
      // well and shows its hint.
      fieldBuilder: (context, field) => ConstrainedBox(
        constraints: values.isEmpty
            ? const BoxConstraints(minWidth: 96)
            : const BoxConstraints(minWidth: 96, maxWidth: 168),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: enabled ? field.focusNode.requestFocus : null,
          child: Padding(
            // Alone in the well its words stand where every field's do: the
            // well keeps a tag's inset, the line makes up the rest.
            padding: EdgeInsetsDirectional.only(
              start: values.isEmpty
                  ? 2 * GlossSpacing.small - _tagInset(context, theme)
                  : GlossSpacing.small,
            ),
            child: SizedBox(
              height: _tagSlot(context),
              // Enter makes a tag and keeps the focus for the next one.
              child: GlossEntryText(
                textStyle: RawStyleOf(
                  [style, theme.tagInputStyle],
                  {if (!enabled) WidgetState.disabled},
                ).textStyle,
                controller: field.controller,
                focusNode: field.focusNode,
                hint: values.isEmpty ? hintText : null,
                hintWidget: values.isEmpty ? hint : null,
                enabled: enabled,
                semanticLabel: semanticLabel ?? labelText,
                expanded: field.isOpen,
                minHeight: _tagSlot(context),
                onEditingComplete: field.submit,
              ),
            ),
          ),
        ),
      ),
      optionBuilder: (context, option, states) =>
          GlossOptionRow(label: Text(words(option)), states: states),
      tagBuilder: (context, value, tag) =>
          _Tag(label: words(value), tag: tag, enabled: enabled),
      motion: _listMotion(context),
      surfaceBuilder: _panel,
      debounceDuration: debounceDuration,
      loadingBuilder: glossSearching,
      errorBuilder: _failed,
      layoutBuilder: (context, tags, field) => _TagWell(
        enabled: enabled,
        error:
            error != null ||
            errorText != null ||
            RawInputDecorator.isErrorOf(context),
        style: style,
        tags: tags,
        field: field,
      ),
    );
    return GlossFieldFrame(
      label: label,
      helper: helper,
      error: error,
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      child: DefaultTextStyle.merge(
        style: TextStyle(color: c.text),
        child: input,
      ),
    );
  }
}

class _TagWell extends StatefulWidget {
  const _TagWell({
    required this.enabled,
    required this.error,
    required this.style,
    required this.tags,
    required this.field,
  });

  final bool enabled;
  final bool error;
  final GlossStyle? style;
  final List<Widget> tags;
  final Widget field;

  @override
  State<_TagWell> createState() => _TagWellState();
}

class _TagWellState extends State<_TagWell> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final states = {
      if (!widget.enabled) WidgetState.disabled,
      if (_focused) WidgetState.focused,
      if (widget.error) WidgetState.error,
    };
    final layered = RawStyleOf([widget.style, theme.tagInputStyle], states);
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (focused) => setState(() => _focused = focused),
      child: MouseRegion(
        cursor: widget.enabled
            ? SystemMouseCursors.text
            : SystemMouseCursors.basic,
        child: ConstrainedBox(
          constraints: glossConstraints(
            layered,
            minimum: Size(0, glossGrownHeight(context, theme.controlHeight)),
          ),
          child: GlossGlazePointerSurface(
            enabled: widget.enabled,
            decoration:
                glossEntryDecoration(
                  theme,
                  states,
                  fill: layered.backgroundColor,
                  edge: layered.sideColor,
                ).copyWith(
                  shape: glossMould(layered, theme),
                  side: layered.side,
                  depth: layered.depth,
                  shadows: layered.shadows,
                  corners: glossCornersOf(
                    theme,
                    layered,
                    RawCorner.small,
                    Directionality.of(context),
                  ),
                ),
            // Each tag and the line stand in a slot a finger's height; the
            // well round them is a control's height for one row.
            child: Padding(
              padding:
                  layered.padding(Directionality.of(context)) ??
                  EdgeInsets.symmetric(
                    horizontal: _tagInset(context, theme),
                    vertical: math.max(
                      0,
                      (theme.controlHeight - _tagSlot(context)) / 2,
                    ),
                  ),
              child: RawChipGroup(
                spacing: GlossSpacing.tight,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [...widget.tags, widget.field],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The room for a tag and for the line of text, tall enough for a finger.
double _tagSlot(BuildContext context) => RawTapTargets.of(context).touch.height;

/// A tag's height: a control's less the gap around it.
double _tagHeight(GlossThemeData theme) => theme.controlHeight - 12;

/// The gap between a tag and the field's border.
double _tagInset(BuildContext context, GlossThemeData theme) =>
    (math.max(theme.controlHeight, _tagSlot(context)) - _tagHeight(theme)) / 2;

/// A tag with a button that removes it.
class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.tag, required this.enabled});

  final String label;
  final RawTagDetails tag;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final style = theme.textTheme.secondary.copyWith(
      color: enabled ? c.text : c.textDisabled,
    );
    // The capsule grows with its words, and its slot with it.
    final height = RawControlBox.grownHeight(context, _tagHeight(theme), style);
    final slot = _tagSlot(context) + height - _tagHeight(theme);
    // The capsule stands in a slot a finger's height (the touch floor); the
    // bead that removes it is the slot's whole square at the capsule's end, over the end of
    // its words' cell.
    return SizedBox(
      height: slot,
      child: Stack(
        alignment: AlignmentDirectional.centerStart,
        children: [
          SizedBox(
            height: height,
            child: GlossGlazePointerSurface(
              enabled: enabled,
              decoration: GlossSurfaceDecoration.pearl(c).copyWith(
                corners: glossRoundEnds(theme),
                foreground: enabled ? c.text : c.textDisabled,
                lens: enabled ? null : 0.25,
                focus: glossFocusOf(c, focused: tag.focused),
              ),
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  start: GlossSpacing.medium,
                  end: _tagSlot(context) - GlossSpacing.small,
                ),
                // The words centred in the capsule's height, level with
                // the bead that removes it.
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: 1,
                  child: RawCapCenter(
                    capHeightFactor: glossCapHeightFactor,
                    child: Text(label, style: style),
                  ),
                ),
              ),
            ),
          ),
          PositionedDirectional(
            end: 0,
            top: 0,
            bottom: 0,
            width: _tagSlot(context),
            child: RawButton(
              onPressed: enabled ? tag.onDeleted : null,
              semanticLabel: '${words.tagInputDeleteLabel} $label',
              builder: (context, states, _) => Center(
                child: GlossGlazeHighlight(
                  focused: states.contains(WidgetState.focused),
                  hovered: states.contains(WidgetState.hovered),
                  pressed: states.contains(WidgetState.pressed),
                  child: SizedBox.square(
                    dimension: 22,
                    child: Center(
                      child: GlossRoleIcon(
                        LucideIcons.x,
                        size: 14,
                        color: enabled ? c.textSecondary : c.textDisabled,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A form. Submitting checks its [GlossTextFormField]s and other [FormField]s
/// together. If one fails, all errors show and the first field with one takes
/// the focus; otherwise each field's `onSaved` runs, then
/// [RawForm.onSubmitted].
///
/// ```dart
/// GlossForm(onSubmitted: save, child: GlossTextFormField(labelText: 'Title', validator: (v) => (v ?? '').trim().isEmpty ? 'Enter the title' : null))
/// ```
typedef GlossForm = RawForm;

/// A label, help and error text around any control. The label is also the
/// control's name for a screen reader, or the group's when there are several
/// controls.
///
/// ```dart
/// GlossFormField(labelText: 'Units', helperText: 'For every recipe', child: GlossSwitch(value: true, onChanged: (_) {}))
/// ```
class GlossFormField extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// Its style, over [GlossThemeData.formFieldStyle].
  final GlossStyle? style;

  /// A field around [child].
  const GlossFormField({
    this.style,
    super.key,
    required this.child,
    this.label,
    this.labelText,
    this.helper,
    this.helperText,
    this.error,
    this.errorText,
    this.isRequired = false,
    this.enabled = true,
    this.focusNode,
    this.mergeSemantics,
  });

  /// The control.
  final Widget child;

  /// The label above it.
  final String? labelText;

  /// Custom label content.
  final Widget? label;

  /// The help text under it.
  final String? helperText;

  /// Custom helper content.
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// Custom error content.
  final Widget? error;

  /// Whether it must be filled in, which the label shows.
  final bool isRequired;

  /// Whether it can be used.
  final bool enabled;

  /// The control's focus node, which a press on the label focuses.
  final FocusNode? focusNode;

  /// Whether [child] is one control that takes the label as its name (true) or
  /// a group that the label names (false). Null works it out from [child].
  final bool? mergeSemantics;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).formFieldStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final errorWords = glossErrorWords(error, errorText);
    return RawInputDecorator(
      labelText: label == null ? labelText : glossLabelText(label),
      helperText: helper == null ? helperText : glossLabelText(helper),
      errorText: errorWords,
      isError: error != null,
      required: isRequired,
      enabled: enabled,
      focusNode: focusNode,
      mergeSemantics: mergeSemantics,
      builder: (context, parts) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (label != null || parts.label != null)
            Padding(
              padding: const EdgeInsets.only(bottom: GlossSpacing.small),
              child: DefaultTextStyle.merge(
                style: glossFieldLabelStyle(theme, enabled: enabled),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(child: label ?? parts.label!),
                    if (isRequired)
                      Text(
                        ' *',
                        style: glossFieldLabelStyle(
                          theme,
                          enabled: enabled,
                        ).copyWith(color: c.jadeText),
                      ),
                  ],
                ),
              ),
            ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: parts.control,
          ),
          if (error != null || parts.error != null)
            Padding(
              padding: const EdgeInsets.only(top: GlossSpacing.tight + 2),
              child: DefaultTextStyle.merge(
                style: theme.textTheme.secondary.copyWith(color: c.danger),
                // The field says its words; an error without any is read
                // itself.
                child: error == null
                    ? parts.error!
                    : ExcludeSemantics(
                        excluding: errorWords != null,
                        child: error,
                      ),
              ),
            )
          else if (helper != null || parts.helper != null)
            Padding(
              padding: const EdgeInsets.only(top: GlossSpacing.tight + 2),
              child: DefaultTextStyle.merge(
                style: theme.textTheme.secondary,
                child: helper ?? parts.helper!,
              ),
            ),
        ],
      ),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('isRequired', value: isRequired, ifTrue: 'required'));
  }
}
