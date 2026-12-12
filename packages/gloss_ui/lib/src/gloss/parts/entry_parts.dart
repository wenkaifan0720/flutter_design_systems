/// What Gloss's typed-in fields share: the well a line of words is typed
/// in, and the input itself, with no decoration of its own.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../fonts.dart';
import '../surface.dart';
import '../text_selection.dart';
import '../theme.dart';
import 'content.dart';
import 'corners.dart';
import 'error_well.dart';
import 'field_text.dart';
import 'glaze_state.dart';

/// The well a field is typed in, for its [states] (focused, disabled,
/// error), glazed by [fill] and rimmed by [edge] when a style gives them.
/// In error it takes the ruby gel under its glaze ([glossErrorWell]).
GlossSurfaceDecoration glossEntryDecoration(
  GlossThemeData theme,
  Set<WidgetState> states, {
  Color? fill,
  Color? edge,
  double? radius,
}) {
  final c = theme.colors;
  final error = states.contains(WidgetState.error);
  final enabled = !states.contains(WidgetState.disabled);
  final focused = states.contains(WidgetState.focused);
  var face = GlossSurfaceDecoration.well(
    c,
    radius: radius ?? glossCorner(theme, RawCorner.small),
  );
  if (fill != null) face = face.glazed(fill);
  // Focused, the well lights jade from inside, as a switch's slot does:
  // its rim and a glow up from its foot, so the field with the keys is
  // found at a glance; the one mark, no streak of reflected light along
  // its floor too. In error no rim of its own: the ruby gel under its
  // glaze, and focused, the red light glowing up from its foot.
  final lit = focused && !error;
  return glossErrorWell(
    face.copyWith(
      foreground: enabled ? c.text : c.textDisabled,
      edge: edge ?? (lit ? c.focus : null),
      glow: lit ? glossFocusGlow(c) : null,
      lift: enabled ? -1 : -0.45,
      focus: c.focus.withValues(alpha: 0),
    ),
    c,
    error: error,
    focused: focused,
  );
}

/// A line of words typed into a Gloss well: Gloss's body style, the jade
/// caret, the hint in second text colour, centred on the line's capitals.
class GlossEntryText extends StatelessWidget {
  /// An input over [controller] and [focusNode].
  const GlossEntryText({
    super.key,
    required this.controller,
    required this.focusNode,
    this.hint,
    this.hintWidget,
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
    this.minHeight,
    this.expanded,
  });

  /// The text.
  final TextEditingController controller;

  /// The focus.
  final FocusNode focusNode;

  /// What the empty field says.
  final String? hint;

  /// Widget shown when the entry is empty.
  final Widget? hintWidget;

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

  /// Over Gloss's body style.
  final TextStyle? textStyle;

  /// How tall the editable stands, its line centred in it; null: a
  /// control's height. The editable is what a tap reaches, so it spans the
  /// well it is typed in, not only its line.
  final double? minHeight;

  /// Whether the list it suggests from is open (a combobox's, a tag
  /// input's); null for an entry with no list.
  final bool? expanded;

  @override
  Widget build(BuildContext context) {
    assert(
      onSubmitted == null || onEditingComplete == null,
      'A field takes Enter in onSubmitted (it gives up the focus) or in '
      'onEditingComplete (it keeps it), never both.',
    );
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final words = theme.textTheme.body
        .merge(textStyle)
        .copyWith(color: enabled ? c.text : c.textDisabled);
    return RawCapCenter(
      capHeightFactor: glossCapHeightFactor,
      child: RawTextEntryBox(
        minHeight: minHeight ?? glossGrownHeight(context, theme.controlHeight),
        controller: controller,
        hint: hintWidget != null
            ? glossContent(
                hintWidget!,
                style: words.copyWith(color: c.textSecondary),
              )
            : hint == null
            ? null
            : Text(
                hint!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: words.copyWith(color: c.textSecondary),
              ),
        child: Semantics(
          label: semanticLabel,
          hint: hint,
          expanded: expanded,
          child: RawTextField(
            controller: controller,
            focusNode: focusNode,
            style: glossFieldBaseStyle(theme).merge(words),
            cursorColor: c.jadeText,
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
            selectionColor: c.jadeTop.withValues(alpha: 0.32),
            keyboardAppearance: c.brightness,
            contextMenuBuilder: GlossTextSelectionMenu.editable,
            selectionControls: GlossTextSelectionControls.forPlatform(
              defaultTargetPlatform,
            ),
            magnifierConfiguration: GlossTextMagnifier.configuration,
          ),
        ),
      ),
    );
  }
}

/// A one-line well: [leading], the text, [trailing], at a control's
/// height, the text cursor over it and a tap anywhere on it putting the
/// caret in.
class GlossEntryWell extends StatelessWidget {
  /// A well around [child].
  const GlossEntryWell({
    super.key,
    required this.decoration,
    this.styles = const RawStyleOf([], {}),
    required this.child,
    this.focusNode,
    this.enabled = true,
    this.leading,
    this.trailing,
    this.height,
  });

  /// How the well is painted.
  final GlossSurfaceDecoration decoration;

  /// Resolved field styles.
  final RawStyleOf styles;

  /// The text ([GlossEntryText]).
  final Widget child;

  /// The focus a tap on the well asks for.
  final FocusNode? focusNode;

  /// Whether it takes input.
  final bool enabled;

  /// Before the text: a glyph.
  final Widget? leading;

  /// After the text: a bead, a unit.
  final Widget? trailing;

  /// Its height; null: a control's.
  final double? height;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.text : SystemMouseCursors.basic,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: enabled ? focusNode?.requestFocus : null,
        child: SizedBox(
          height: glossBodySize(
            styles,
            Size(0, height ?? glossGrownHeight(context, theme.controlHeight)),
          ).height,
          width: styles.fixedSize?.width.isFinite == true
              ? styles.fixedSize!.width
              : null,
          child: GlossGlazePointerSurface(
            enabled: enabled,
            decoration: decoration,
            child: Row(
              children: [
                if (leading != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: GlossSpacing.medium,
                    ),
                    child: IconTheme.merge(
                      data: IconThemeData(
                        size: styles.iconSize ?? 20,
                        color: enabled ? c.textSecondary : c.textDisabled,
                      ),
                      child: leading!,
                    ),
                  ),
                Expanded(
                  child: Padding(
                    padding:
                        styles.padding(Directionality.of(context)) ??
                        EdgeInsetsDirectional.only(
                          start: leading == null
                              ? GlossSpacing.regular
                              : GlossSpacing.small,
                          end: trailing == null
                              ? GlossSpacing.regular
                              : GlossSpacing.tight,
                        ),
                    child: child,
                  ),
                ),
                if (trailing != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      end: GlossSpacing.tight,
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
