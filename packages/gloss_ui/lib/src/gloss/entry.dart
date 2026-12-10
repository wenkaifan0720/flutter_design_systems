/// Gloss's other typed-in fields, each a well pressed into the porcelain:
/// the text area, the search field, the password field, a field with its
/// add-ons, the one-time code, the combobox, the tag input, and the field
/// that gives any control its label, help and error.
library;

import 'parts/part_style.dart';
import 'parts/content.dart';

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'button.dart';
import 'parts/corners.dart';
import 'feedback.dart' show GlossSpinner;
import 'fonts.dart';
import 'parts/chevron.dart';
import 'parts/entry_parts.dart';
import 'parts/field_frame.dart';
import 'parts/glaze_state.dart';
import 'parts/menu_parts.dart';
import 'surface.dart';
import 'text_field.dart';
import 'parts/glyph.dart';

import 'theme.dart';

String _words(Object option) => option.toString();

/// A small bead set at a well's end (clear, show, open): 32 px, its glyph
/// 18.
const GlossStyle _wellBead = GlossStyle(
  fixedSize: WidgetStatePropertyAll(Size(32, 32)),
  iconSize: WidgetStatePropertyAll(18),
);

/// Keeps [child] rebuilt as [focusNode] gains and loses the focus.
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

/// Owns a controller and a focus node when the caller gives none.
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

/// A field for a few lines of words (a note, a recipe's method): the text
/// field's well, growing from [minLines] as the text runs on.
///
/// ```dart
/// GlossTextArea(labelText: 'Notes', hintText: 'What to remember next time')
/// ```
class GlossTextArea extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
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

  /// The text, when the caller reads or sets them; null: the field keeps
  /// its own.
  final TextEditingController? controller;

  /// The focus, when the caller moves it; null: the field keeps its own.
  final FocusNode? focusNode;

  /// The text above the well.
  final String? labelText;

  /// Custom label content.
  final Widget? label;

  /// What the empty area says.
  final String? hintText;

  /// Custom hint content.
  final Widget? hint;

  /// Help under the well.
  final String? helperText;

  /// Custom helper content.
  final Widget? helper;

  /// What is wrong, under the well, in the danger text colour.
  final String? errorText;

  /// Custom error content.
  final Widget? error;

  /// Each change of the text.
  final ValueChanged<String>? onChanged;

  /// Whether it takes input.
  final bool enabled;

  /// Whether its text can be read and copied but not changed.
  final bool readOnly;

  /// The fewest lines it shows.
  final int minLines;

  /// The most lines it grows to before it scrolls; null: no limit.
  final int? maxLines;

  /// This area's own style, over [GlossThemeData.textFieldStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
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
      ..add(IntProperty('minLines', minLines))
      ..add(IntProperty('maxLines', maxLines, defaultValue: null));
  }
}

/// A search field: a round-ended well with a magnifier at its start and,
/// once there are words, a bead that clears them.
///
/// ```dart
/// GlossSearchField(hintText: 'Search recipes', onChanged: (query) {})
/// ```
class GlossSearchField extends StatefulWidget {
  /// Builds the style for this part from Flutter values.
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

  /// The text, when the caller reads or sets them; null: the field keeps
  /// its own.
  final TextEditingController? controller;

  /// The focus, when the caller moves it; null: the field keeps its own.
  final FocusNode? focusNode;

  /// What the empty field says; null: the platform's word for search.
  final String? hintText;

  /// Custom hint content.
  final Widget? hint;

  /// Each change of the query.
  final ValueChanged<String>? onChanged;

  /// Enter: search now.
  final ValueChanged<String>? onSubmitted;

  /// Whether it takes input.
  final bool enabled;

  /// Whether it takes the focus when it first shows.
  final bool autofocus;

  /// What a screen reader calls it; null: [hintText].
  final String? semanticLabel;

  /// This field's own style, over [GlossThemeData.searchFieldStyle].
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`,
  /// `iconSize`, `depth` and `shadows`.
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
    return _OnFocus(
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
                radius: theme.controlHeight / 2,
              ).copyWith(
                shape: glossMould(layered, theme),
                side: glossStateSide(layered, theme.colors.danger),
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
            builder: (context, _) => controller.text.isEmpty || !widget.enabled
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
        );
      },
    );
  }
}

/// A password field: the text field's well with a bead at its end that
/// shows and hides the text, keeping the caret where it was.
///
/// ```dart
/// GlossPasswordField(labelText: 'Password', onChanged: (value) {})
/// ```
class GlossPasswordField extends StatefulWidget {
  /// Builds the style for this part from Flutter values.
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

  /// The text, when the caller reads or sets them; null: the field keeps
  /// its own.
  final TextEditingController? controller;

  /// The focus, when the caller moves it; null: the field keeps its own.
  final FocusNode? focusNode;

  /// The text above the well.
  final String? labelText;

  /// Custom label content.
  final Widget? label;

  /// What the empty field says.
  final String? hintText;

  /// Custom hint content.
  final Widget? hint;

  /// Help under the well.
  final String? helperText;

  /// Custom helper content.
  final Widget? helper;

  /// What is wrong, under the well.
  final String? errorText;

  /// Custom error content.
  final Widget? error;

  /// Each change of the password.
  final ValueChanged<String>? onChanged;

  /// Enter.
  final ValueChanged<String>? onSubmitted;

  /// Whether it takes input.
  final bool enabled;

  /// What autofill may offer: a password by default; give
  /// [AutofillHints.newPassword] where one is made.
  final Iterable<String> autofillHints;

  /// This field's own style, over [GlossThemeData.textFieldStyle].
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`,
  /// `iconSize`, `depth` and `shadows`.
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
                    side: glossStateSide(layered, theme.colors.danger),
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

/// A field with its add-ons, one control: a unit or a prefix engraved into
/// the well's ends (kg, https://), or a glyph, a bead.
///
/// ```dart
/// GlossInputGroup(labelText: 'Weight', suffixText: 'kg', keyboardType: TextInputType.number)
/// ```
class GlossInputGroup extends StatefulWidget {
  /// Builds the style for this part from Flutter values.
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

  /// The text, when the caller reads or sets them; null: the field keeps
  /// its own.
  final TextEditingController? controller;

  /// The focus, when the caller moves it; null: the field keeps its own.
  final FocusNode? focusNode;

  /// The text above the well.
  final String? labelText;

  /// Custom label content.
  final Widget? label;

  /// What the empty field says.
  final String? hintText;

  /// Custom hint content.
  final Widget? hint;

  /// Help under the well.
  final String? helperText;

  /// Custom helper content.
  final Widget? helper;

  /// What is wrong, under the well.
  final String? errorText;

  /// Custom error content.
  final Widget? error;

  /// Words engraved at the well's start, behind a seam (https://).
  final String? prefixText;

  /// Words engraved at the well's end, behind a seam (kg, per serving).
  final String? suffixText;

  /// A glyph at the start, inside the well.
  final Widget? leading;

  /// A bead at the end, inside the well.
  final Widget? trailing;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// What the text may be.
  final List<TextInputFormatter>? inputFormatters;

  /// Each change.
  final ValueChanged<String>? onChanged;

  /// Enter.
  final ValueChanged<String>? onSubmitted;

  /// Whether it takes input.
  final bool enabled;

  /// This group's own style, over [GlossThemeData.textFieldStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows` and `tapTargetSize`.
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
              minimum: Size(0, theme.controlHeight),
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
                    side: glossStateSide(layered, theme.colors.danger),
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
                padding: const EdgeInsets.symmetric(
                  horizontal: GlossSpacing.medium,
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

/// An engraved seam across a well: a dark line with a light one beside it.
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

/// A one-time code: a socket for each character, pressed into the
/// porcelain, the next one ringed. Paste fills them all.
///
/// ```dart
/// GlossOtpField(length: 6, onCompleted: (code) {})
/// ```
class GlossOtpField extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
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

  /// The code, for a caller that reads or sets it.
  final RawOtpController? controller;

  /// The focus, when the caller moves it; null: the field keeps its own.
  final FocusNode? focusNode;

  /// Each change of the code.
  final ValueChanged<String>? onChanged;

  /// The whole code, once every socket is filled.
  final ValueChanged<String>? onCompleted;

  /// Whether it takes input.
  final bool enabled;

  /// Whether the code was wrong.
  final bool isError;

  /// Whether the characters are hidden.
  final bool obscureText;

  /// Whether it takes the focus when it first shows.
  final bool autofocus;

  /// What a screen reader calls it; null says ui_core's word
  /// (`RawWidgetsLocalizations.oneTimeCodeLabel`, One-time code).
  final String? semanticLabel;

  /// This field's own style, over [GlossThemeData.otpFieldStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows` and `tapTargetSize`.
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
                    side: glossStateSide(layered, theme.colors.danger),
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

/// A row of a Gloss list of options: its text on the row's plate, the
/// chosen one in jade text colour with a tick.
class _OptionRow extends StatelessWidget {
  const _OptionRow({required this.label, required this.states});

  final String label;
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final chosen = states.contains(WidgetState.selected);
    final disabled = states.contains(WidgetState.disabled);
    final ink = disabled
        ? c.textDisabled
        : chosen
        ? c.jadeText
        : c.text;
    final focused = !disabled && states.contains(WidgetState.focused);
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: theme.controlHeight - 4),
      child: AnimatedGlossSurface(
        // Lit under the keys or the pointer, as a menu's row is: the plate
        // alone, no streak of light across the row.
        decoration: glossRowPlate(
          c,
          highlighted:
              focused || (!disabled && states.contains(WidgetState.hovered)),
          pressed: states.contains(WidgetState.pressed),
          radius:
              glossCorner(GlossTheme.of(context), RawCorner.medium) -
              glossPanelInset,
        ).copyWith(foreground: ink),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: GlossSpacing.medium,
            vertical: GlossSpacing.tight,
          ),
          child: Row(
            children: [
              Expanded(
                child: RawCapCenter(
                  capHeightFactor: glossCapHeightFactor,
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.body.copyWith(color: ink),
                  ),
                ),
              ),
              if (chosen)
                GlossRoleIcon(
                  LucideIcons.check,
                  size: MediaQuery.textScalerOf(context).scale(18),
                  color: ink,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _panel(BuildContext context, Widget list) => GlossSurface(
  decoration: glossPanelDecoration(
    GlossTheme.of(context).colors,
    radius: glossCorner(GlossTheme.of(context), RawCorner.medium),
  ),
  child: Padding(padding: const EdgeInsets.all(glossPanelInset), child: list),
);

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

// A search on its way: a small spinner and its word.
Widget _searching(BuildContext context) {
  final theme = GlossTheme.of(context);
  return Padding(
    padding: const EdgeInsets.all(GlossSpacing.medium),
    child: Row(
      children: [
        const ExcludeSemantics(child: GlossSpinner(size: 16)),
        const SizedBox(width: GlossSpacing.small),
        Flexible(
          child: Text(
            RawWidgetsLocalizations.of(context).loadingLabel,
            style: theme.textTheme.secondary,
          ),
        ),
      ],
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
            child: _OptionRow(
              label: words.retryButtonLabel,
              states: {if (error.focused) WidgetState.focused},
            ),
          ),
        ),
      ),
    ],
  );
}

/// A field that suggests as you type: the text field's well with the
/// options in a porcelain list under it, as wide as the field. The
/// pointer's row and the keys' row are one row.
///
/// Enter takes the highlighted option and keeps the focus in the field.
///
/// ```dart
/// GlossCombobox<String>(labelText: 'Cuisine', options: const ['Indian', 'Italian', 'Japanese'], onSelected: (cuisine) {})
/// ```
class GlossCombobox<T extends Object> extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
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

  /// The options, filtered by the text typed.
  final Iterable<T> options;

  /// Finds the options for a query itself (a server's search), instead of
  /// filtering [options].
  final RawOptionSearch<T>? search;

  /// The option taken.
  final T? value;

  /// An option taken.
  final ValueChanged<T>? onSelected;

  /// An option's words; null: its `toString`.
  final String Function(T option)? displayStringForOption;

  /// Whether an option can be taken; null: all can.
  final bool Function(T option)? isOptionEnabled;

  /// Whether the field must hold an option's words when it loses the focus.
  final bool requireSelection;

  /// How long the typing rests before [search] runs; null runs it at once.
  /// While a search is on its way the list says so; when it fails, the list
  /// says that and offers Try again.
  final Duration? debounceDuration;

  /// The text, when the caller reads or sets them; null: the field keeps
  /// its own.
  final TextEditingController? controller;

  /// The focus, when the caller moves it; null: the field keeps its own.
  final FocusNode? focusNode;

  /// The text above the well.
  final String? labelText;

  /// Custom label content.
  final Widget? label;

  /// What the empty field says.
  final String? hintText;

  /// Custom hint content.
  final Widget? hint;

  /// Help under the well.
  final String? helperText;

  /// Custom helper content.
  final Widget? helper;

  /// What is wrong, under the well.
  final String? errorText;

  /// Custom error content.
  final Widget? error;

  /// Whether it takes input.
  final bool enabled;

  /// What a screen reader calls it; null: [labelText].
  final String? semanticLabel;

  /// This field's own style, over [GlossThemeData.comboboxStyle].
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`,
  /// `iconSize`, `depth` and `shadows`.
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
                    side: glossStateSide(layered, theme.colors.danger),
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
            _OptionRow(label: words(option), states: states),
        surfaceBuilder: _panel,
        emptyBuilder: _nothing,
        debounceDuration: debounceDuration,
        loadingBuilder: _searching,
        errorBuilder: _failed,
      ),
    );
  }
}

/// Values held as pearl tags in a well, with a field after them that
/// suggests and makes more. Enter, or a comma, makes the typed words a tag
/// and keeps the focus for the next.
///
/// ```dart
/// GlossTagInput<String>(labelText: 'Pantry', values: const ['Rice'], onChanged: (values) {}, onCreate: (text) => text)
/// ```
class GlossTagInput<T extends Object> extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
  static final styleFrom = glossStyleFrom;

  /// A tag input over [values].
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

  /// The new tags; a disabled input ignores it.
  final ValueChanged<List<T>> onChanged;

  /// Suggestions, filtered by the text typed.
  final Iterable<T> options;

  /// Finds the suggestions for a query itself.
  final RawOptionSearch<T>? search;

  /// Makes a tag of typed words; null: only suggestions become tags.
  final T? Function(String text)? onCreate;

  /// A value's words; null: its `toString`.
  final String Function(T value)? displayStringForOption;

  /// Whether a suggestion can be taken; null: all can.
  final bool Function(T option)? isOptionEnabled;

  /// The most tags it holds.
  final int? maxTags;

  /// How long the typing rests before [search] runs; null runs it at once.
  /// While a search is on its way the list says so; when it fails, the list
  /// says that and offers Try again.
  final Duration? debounceDuration;

  /// The text, when the caller reads or sets them; null: the field keeps
  /// its own.
  final TextEditingController? controller;

  /// The focus, when the caller moves it; null: the field keeps its own.
  final FocusNode? focusNode;

  /// The text above the well.
  final String? labelText;

  /// Custom label content.
  final Widget? label;

  /// What the empty field says.
  final String? hintText;

  /// Custom hint content.
  final Widget? hint;

  /// Help under the well.
  final String? helperText;

  /// Custom helper content.
  final Widget? helper;

  /// What is wrong, under the well.
  final String? errorText;

  /// Custom error content.
  final Widget? error;

  /// Whether it takes input.
  final bool enabled;

  /// What a screen reader calls it; null: [labelText].
  final String? semanticLabel;

  /// This input's own style, over [GlossThemeData.tagInputStyle].
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`, `depth`
  /// and `shadows`.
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
          _OptionRow(label: words(option), states: states),
      tagBuilder: (context, value, tag) =>
          _Tag(label: words(value), tag: tag, enabled: enabled),
      surfaceBuilder: _panel,
      debounceDuration: debounceDuration,
      loadingBuilder: _searching,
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
            minimum: Size(0, theme.controlHeight),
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
                  side: glossStateSide(layered, theme.colors.danger),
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

/// The slot a tag or the tag input's line stands in: a finger's height (the
/// minimum touch target, on every input, so the rows keep one rhythm), so the bead that
/// removes a tag and the line itself each take a whole tap.
double _tagSlot(BuildContext context) => RawTapTargets.of(context).touch.height;

/// A tag's capsule: a control's height less the space round it in the well.
double _tagHeight(GlossThemeData theme) => theme.controlHeight - 12;

/// How far a tag stands in from the well's border: the same at its start as
/// above and below it, so the capsule sits evenly in the field's corner.
double _tagInset(BuildContext context, GlossThemeData theme) =>
    (math.max(theme.controlHeight, _tagSlot(context)) - _tagHeight(theme)) / 2;

/// A tag: a small pearl capsule with its text and a bead that removes it.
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
    // The capsule stands in a slot a finger's height (the touch floor); the
    // bead that removes it is the slot's whole square at the capsule's end, over the end of
    // its words' cell.
    return SizedBox(
      height: _tagSlot(context),
      child: Stack(
        alignment: AlignmentDirectional.centerStart,
        children: [
          SizedBox(
            height: _tagHeight(theme),
            child: GlossGlazePointerSurface(
              enabled: enabled,
              decoration: GlossSurfaceDecoration.pearl(c).copyWith(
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
                    child: Text(
                      label,
                      style: theme.textTheme.secondary.copyWith(
                        color: enabled ? c.text : c.textDisabled,
                      ),
                    ),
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

/// A form, ui_core's [RawForm]: the fields inside it ([GlossTextFormField]s,
/// or any Flutter [FormField]) are checked together; a submit that fails
/// shows every error, moves the focus to the first field that is wrong and
/// tells a screen reader how many need attention, and one that passes runs
/// each field's `onSaved`, then [RawForm.onSubmitted].
///
/// ```dart
/// GlossForm(onSubmitted: save, child: GlossTextFormField(labelText: 'Title', validator: (v) => (v ?? '').trim().isEmpty ? 'Enter the title' : null))
/// ```
typedef GlossForm = RawForm;

/// Any control with its label, help and error, as one field: the label
/// above it names it to a screen reader, the error under it is announced
/// as it appears. A group of controls (a row or column of them, a
/// segmented choice, a stepper, chips) keeps each control's own node and
/// tap, and the label names the group ([mergeSemantics]).
///
/// ```dart
/// GlossFormField(labelText: 'Units', helperText: 'For every recipe', child: GlossSwitch(value: true, onChanged: (_) {}))
/// ```
class GlossFormField extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
  static final styleFrom = glossStyleFrom;

  /// Instance style over [GlossThemeData.formFieldStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows` and `tapTargetSize`.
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

  /// The text above it.
  final String? labelText;

  /// Custom label content.
  final Widget? label;

  /// Help under it.
  final String? helperText;

  /// Custom helper content.
  final Widget? helper;

  /// What is wrong, under it.
  final String? errorText;

  /// Custom error content.
  final Widget? error;

  /// Whether it must be filled: a jade mark after the label.
  final bool isRequired;

  /// Whether it takes input.
  final bool enabled;

  /// The control's focus, which a tap on the label asks for.
  final FocusNode? focusNode;

  /// Whether the control is one node that takes the label as its name
  /// (true) or a group the label names (false). Left null, ui_core's
  /// RawInputDecorator reads what the child brings to the semantics tree: one
  /// control is one node; several (a stepper's keys, a segmented choice,
  /// radios, chips) keep each its own node and tap, the label naming them;
  /// and a group that already names itself is not named again.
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
    return RawInputDecorator(
      labelText: label == null ? labelText : glossLabelText(label),
      helperText: helper == null ? helperText : glossLabelText(helper),
      errorText: error == null ? errorText : glossLabelText(error),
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
                child: error ?? parts.error!,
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
