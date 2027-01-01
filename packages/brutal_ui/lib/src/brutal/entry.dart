/// [BrutalSearchField], [BrutalPasswordField], [BrutalInputGroup],
/// [BrutalCodeField], [BrutalCombobox], [BrutalTagInput], [BrutalFormField] and
/// [BrutalFieldButton].
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:ui_core/ui_core.dart';

import 'lists.dart';
import 'localizations.dart';
import 'menu.dart';
import 'shared/group_clip.dart';
import 'shared/keyed_row.dart';
import 'shared/pointer_rule.dart';
import 'shared/drop_mark.dart';
import 'shared/field_frame.dart';
import 'shared/glyph_slot.dart';
import 'shared/state_rule.dart';
import 'surface.dart';
import 'text_field.dart';
import 'theme.dart';
import 'shared/search_lines.dart';
import 'shared/slot.dart';
import 'shared/field_text.dart';
import 'text_selection.dart';

// The controller BrutalCodeField takes, from ui_core, so an app reaches it
// through Brutal.
export 'package:ui_core/ui_core.dart' show RawOtpController;

/// A small button inside a text field, with an icon only.
///
/// ```dart
/// BrutalFieldButton(icon: const Icon(LucideIcons.x), semanticLabel: 'Clear', onPressed: controller.clear)
/// ```
class BrutalFieldButton extends StatelessWidget {
  /// A button with an [icon].
  const BrutalFieldButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.style,
  });

  /// The icon.
  final Widget icon;

  /// The name for a screen reader.
  final String semanticLabel;

  /// Called on a tap; null disables the button.
  final VoidCallback? onPressed;

  /// Its style, over [BrutalThemeData.textFieldStyle].
  ///
  /// Uses only `foregroundColor`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `iconSize`, `mouseCursor` and `tapTargetSize`. A pressed button keeps its
  /// colours.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    // Its own style sizes it; the theme's field style sizes the field.
    final own = RawStyleOf([style], const {});
    return brutalTapTarget(
      context,
      own,
      child: RawButton(
        mouseCursor: brutalCursor([style, theme.textFieldStyle]),
        onPressed: onPressed,
        semanticLabel: semanticLabel,
        builder: (context, states, _) {
          final pressed = states.contains(WidgetState.pressed);
          final layered = RawStyleOf([style, theme.textFieldStyle], states);
          final glyph = states.contains(WidgetState.disabled)
              ? c.disabled
              : pressed
              ? c.paper
              : layered.foregroundColor ?? c.foreground;
          return SizedBox.square(
            dimension: own.squareOf(32),
            child: BrutalCellMark(
              states,
              focus: pressed ? c.paper : c.foreground,
              ink: glyph,
              child: ColoredBox(
                color: pressed
                    ? c.foreground
                    : c.foreground.withValues(alpha: 0),
                child: Center(
                  child: BrutalGlyphSlot(
                    icon,
                    size: layered.iconSize ?? 20,
                    color: glyph,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('icon', icon))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

/// A text field for a search, with a search icon and a button that clears it.
///
/// ```dart
/// BrutalSearchField(hintText: 'Events, venues, who is on', onChanged: (q) => setState(() => query = q))
/// ```
class BrutalSearchField extends StatefulWidget {
  /// A field for a search.
  const BrutalSearchField({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
    this.enabled = true,
    this.semanticLabel,
    this.clearLabel,
    this.onEditingComplete,
    this.decorate,
    this.style,
  });

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// The label above the field.
  final String? labelText;

  /// The text in the empty field; null uses "Search" in the user's language.
  final String? hintText;

  /// Called on every change of the text, also when it is cleared.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user presses Enter.
  final ValueChanged<String>? onSubmitted;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Whether the field is enabled.
  final bool enabled;

  /// The name for a screen reader; null uses [labelText], else the text of the
  /// empty field.
  final String? semanticLabel;

  /// The name of the button that clears the field; null uses "Clear" in the
  /// user's language.
  final String? clearLabel;

  /// Called when the user presses Enter, instead of the usual action, which
  /// leaves the field.
  final VoidCallback? onEditingComplete;

  /// Puts your own semantics around the input, instead of the name of the field
  /// ([BrutalTextField.decorate]).
  final Widget Function(Widget input)? decorate;

  /// Its style, over [BrutalThemeData.textFieldStyle].
  ///
  /// Also uses `iconSize`, `mouseCursor` and `tapTargetSize`.
  final BrutalStyle? style;

  @override
  State<BrutalSearchField> createState() => _BrutalSearchFieldState();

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
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onSubmitted',
          onSubmitted,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(FlagProperty('enabled', value: enabled, ifTrue: 'enabled'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('clearLabel', clearLabel, defaultValue: null))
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
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

class _BrutalSearchFieldState extends State<BrutalSearchField> {
  TextEditingController? _own;

  TextEditingController get _controller =>
      widget.controller ?? (_own ??= TextEditingController());

  @override
  void initState() {
    super.initState();
    _controller.addListener(_changed);
  }

  @override
  void didUpdateWidget(BrutalSearchField old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      (old.controller ?? _own)?.removeListener(_changed);
      if (widget.controller != null) {
        _own?.dispose();
        _own = null;
      }
      _controller.addListener(_changed);
    }
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _controller.removeListener(_changed);
    _own?.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onChanged?.call('');
  }

  @override
  Widget build(BuildContext context) => RawEscapeClears(
    child: BrutalTextField(
      controller: _controller,
      focusNode: widget.focusNode,
      labelText: widget.labelText,
      hintText:
          widget.hintText ??
          RawWidgetsLocalizations.of(context).searchFieldLabel,
      semanticLabel:
          widget.semanticLabel ??
          widget.labelText ??
          widget.hintText ??
          RawWidgetsLocalizations.of(context).searchFieldLabel,
      prefixIcon: brutalGlyph(context, RawGlyph.search),
      textInputAction: TextInputAction.search,
      autofocus: widget.autofocus,
      enabled: widget.enabled,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      onEditingComplete: widget.onEditingComplete,
      decorate: widget.decorate,
      style: widget.style,
      suffix: _controller.text.isEmpty
          ? null
          : BrutalFieldButton(
              icon: brutalGlyph(context, RawGlyph.close),
              semanticLabel:
                  widget.clearLabel ??
                  RawWidgetsLocalizations.of(context).clearButtonTooltip,
              onPressed: widget.enabled ? _clear : null,
              style: widget.style,
            ),
    ),
  );
}

/// A text field for a password, with a button that shows it.
///
/// ```dart
/// const BrutalPasswordField(labelText: 'Password', helperText: 'At least 12 characters')
/// ```
class BrutalPasswordField extends StatelessWidget {
  /// A field for a password.
  const BrutalPasswordField({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction,
    this.autofillHints = const [AutofillHints.password],
    this.inputFormatters,
    this.enabled = true,
    this.autofocus = false,
    this.revealLabels,
    this.onEditingComplete,
    this.decorate,
    this.failureLine,
    this.style,
  });

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// The label above the field.
  final String? labelText;

  /// The text in the empty field.
  final String? hintText;

  /// The help text below the field.
  final String? helperText;

  /// The error text below the field.
  final String? errorText;

  /// Called on every change of the text.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user presses Enter.
  final ValueChanged<String>? onSubmitted;

  /// What Enter does on a phone's keyboard, such as "Next".
  final TextInputAction? textInputAction;

  /// What the device can fill in: a saved password, or a new one.
  final Iterable<String>? autofillHints;

  /// Change each text as it is typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Whether the field is enabled.
  final bool enabled;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// The names of the button while the password is hidden and while it is
  /// shown; null uses those in the user's language.
  final (String show, String hide)? revealLabels;

  /// Puts your own semantics around the input, instead of the name and the hint
  /// of the field, as for a form package that names its fields itself.
  final Widget Function(Widget input)? decorate;

  /// Builds something around the error text, instead of announcing it, as for a
  /// form package that does so itself.
  final Widget Function(Widget line)? failureLine;

  /// Called when the user presses Enter, instead of the usual action, which
  /// leaves the field; for example to go to the next field.
  final VoidCallback? onEditingComplete;

  /// Its style, over [BrutalThemeData.textFieldStyle].
  ///
  /// Also uses `iconSize`, `mouseCursor` and `tapTargetSize`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) => RawPasswordReveal(
    focusNode: focusNode,
    showLabel: revealLabels?.$1,
    hideLabel: revealLabels?.$2,
    builder: (context, password) => BrutalTextField(
      controller: controller,
      focusNode: focusNode,
      labelText: labelText,
      hintText: hintText,
      helperText: helperText,
      errorText: errorText,
      obscureText: password.obscured,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      inputFormatters: inputFormatters,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      onEditingComplete: onEditingComplete,
      decorate: decorate,
      failureLine: failureLine,
      enabled: enabled,
      autofocus: autofocus,
      style: style,
      suffix: BrutalFieldButton(
        icon: brutalGlyph(
          context,
          password.obscured ? RawGlyph.reveal : RawGlyph.conceal,
        ),
        semanticLabel: password.toggleLabel,
        onPressed: enabled ? password.toggle : null,
        style: style,
      ),
    ),
  );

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
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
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
        DiagnosticsProperty<TextInputAction>(
          'textInputAction',
          textInputAction,
          defaultValue: null,
        ),
      )
      ..add(
        IterableProperty<String>(
          'autofillHints',
          autofillHints,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<List<TextInputFormatter>>.has(
          'inputFormatters',
          inputFormatters,
        ),
      )
      ..add(FlagProperty('enabled', value: enabled, ifTrue: 'enabled'))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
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
        ObjectFlagProperty<VoidCallback>.has(
          'onEditingComplete',
          onEditingComplete,
        ),
      )
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

/// The input of a field with one line, without its box.
class _Entry extends StatelessWidget {
  const _Entry({
    required this.controller,
    required this.focusNode,
    required this.enabled,
    this.hint,
    this.semanticLabel,
    this.keyboardType,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.layers = const [],
    this.expanded,
    this.inset = 0,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool enabled;
  final List<BrutalStyle?> layers;

  /// The space above and below the input, inside the border.
  final double inset;
  final String? hint;
  final String? semanticLabel;

  /// Whether the list of suggestions is open; null for an input without one.
  final bool? expanded;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// When set, Enter doesn't leave the input.
  final VoidCallback? onEditingComplete;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf(layers, {if (!enabled) WidgetState.disabled});
    final words = layered
        .text(theme.textTheme.body)
        .copyWith(
          color: enabled ? layered.foregroundColor ?? c.foreground : c.disabled,
        );
    return RawCapCenter(
      capHeightFactor: theme.capHeightFactor,
      // Round the whole box: a screen reader finds the input as high as the field.
      child: Semantics(
        container: true,
        label: semanticLabel,
        hint: hint,
        expanded: expanded,
        child: RawTextEntryBox(
          minHeight:
              brutalGrownHeight(
                context,
                layered.minimumSize?.height ?? theme.controlHeight,
              ) -
              2 * (theme.borderWidth + inset),
          controller: controller,
          hint: hint == null
              ? null
              : Text(
                  hint!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: words.copyWith(color: c.textMuted),
                ),
          child: RawTextField(
            controller: controller,
            focusNode: focusNode,
            style: brutalFieldBaseStyle(theme).merge(words),
            cursorColor: c.foreground,
            cursorWidth: 2,
            enabled: enabled,
            keyboardType: keyboardType,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            onEditingComplete: onEditingComplete,
            selectionColor: c.signal.withValues(alpha: 0.4),
            keyboardAppearance: c.brightness,
            contextMenuBuilder: BrutalTextSelectionMenu.editable,
            selectionControls: BrutalTextSelectionControls.forPlatform(
              defaultTargetPlatform,
            ),
            magnifierConfiguration: BrutalTextMagnifier.configuration,
          ),
        ),
      ),
    );
  }
}

/// A text field with fixed texts at its sides in the same box, such as
/// `https://` or `kg`. A tap anywhere in the box goes to the input.
///
/// ```dart
/// const BrutalInputGroup(labelText: 'Your page', before: 'https://', after: '.admit.events', hintText: 'your-night')
/// ```
class BrutalInputGroup extends StatefulWidget {
  /// A field with a text [before] and [after] the input.
  const BrutalInputGroup({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.before,
    this.after,
    this.keyboardType,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.style,
  });

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// The label above the field.
  final String? labelText;

  /// Its style, over [BrutalThemeData.textFieldStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `padding` and `textStyle` for
  /// the input, and `sideColor` and `minimumSize` for the box. The texts at the
  /// sides keep their colours.
  final BrutalStyle? style;

  /// The text in the empty field.
  final String? hintText;

  /// The help text below the field.
  final String? helperText;

  /// The error text below the field.
  final String? errorText;

  /// The text before the input.
  final String? before;

  /// The text after the input.
  final String? after;

  /// The keyboard that is shown.
  final TextInputType? keyboardType;

  /// Called on every change of the text.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user presses Enter.
  final ValueChanged<String>? onSubmitted;

  /// Whether the field is enabled.
  final bool enabled;

  @override
  State<BrutalInputGroup> createState() => _BrutalInputGroupState();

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
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      )
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(StringProperty('before', before, defaultValue: null))
      ..add(StringProperty('after', after, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextInputType>(
          'keyboardType',
          keyboardType,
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
      ..add(FlagProperty('enabled', value: enabled, ifTrue: 'enabled'));
  }
}

class _BrutalInputGroupState extends State<BrutalInputGroup> {
  TextEditingController? _ownController;
  FocusNode? _ownFocus;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void dispose() {
    _ownController?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  // An add-on cell, at most [most] wide: past that its words wrap, so the
  // entry keeps room to type in.
  Widget _cell(BrutalThemeData theme, String words, double most) =>
      ExcludeSemantics(
        child: ColoredBox(
          color: theme.colors.paper,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: most),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: BrutalSpacing.medium,
              ),
              child: Center(
                widthFactor: 1,
                child: RawCapCenter(
                  capHeightFactor: theme.capHeightFactor,
                  child: Text(
                    words,
                    style: theme.textTheme.body.copyWith(
                      color: widget.enabled
                          ? theme.colors.textMuted
                          : theme.colors.disabled,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    // Its own error, or that of a field round it.
    final wrong =
        widget.errorText != null || RawInputDecorator.isErrorOf(context);
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layers = [widget.style, theme.textFieldStyle];
    final rest = RawStyleOf(layers, {
      if (!widget.enabled) WidgetState.disabled,
      if (wrong) WidgetState.error,
    });
    final rule =
        rest.ruleColor(c) ??
        (!widget.enabled
            ? c.disabled
            : wrong
            ? c.danger
            : c.foreground);
    Widget split() => SizedBox(
      width: theme.borderWidth,
      child: ColoredBox(color: rule),
    );
    final semantic = [
      widget.labelText,
      widget.before,
      widget.after,
    ].whereType<String>().join(', ');
    return BrutalFieldFrame(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      enabled: widget.enabled,
      child: RawInputGroup(
        focusNode: _focus,
        enabled: widget.enabled,
        isError: wrong,
        // Its sizes hold the box.
        builder: (context, states, child) => rest.constrain(
          BrutalRuledSurface(
            states: states,
            motion: BrutalTheme.of(context).motion.color,
            decoration: rest.form(
              BrutalSurfaceDecoration(
                fill: RawStyleOf(layers, states).backgroundColor ?? c.surface,
                border: rule,
                foreground: c.foreground,
                focus: states.contains(WidgetState.focused)
                    ? (wrong
                          ? c.danger
                          : theme.focusColorOn(
                              RawStyleOf(layers, states).backgroundColor ??
                                  c.surface,
                            ))
                    : rule.withValues(alpha: 0),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: child,
          ),
        ),
        // An add-on keeps its words on one line while the entry keeps at
        // least a quarter of the box to type in; past that (large text on a
        // phone) each cell takes at most a quarter and its words wrap there.
        child: LayoutBuilder(
          builder: (context, box) {
            final scaler = MediaQuery.textScalerOf(context);
            final direction = Directionality.of(context);
            double oneLine(String? words) {
              if (words == null) return 0;
              final painter = TextPainter(
                text: TextSpan(text: words, style: theme.textTheme.body),
                textDirection: direction,
                textScaler: scaler,
                maxLines: 1,
              )..layout();
              final width = painter.width;
              painter.dispose();
              return width + 2 * BrutalSpacing.medium + theme.borderWidth;
            }

            final cells = oneLine(widget.before) + oneLine(widget.after);
            final most = box.maxWidth - cells >= box.maxWidth / 4
                ? double.infinity
                : box.maxWidth / 4;
            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.before != null) ...[
                    _cell(theme, widget.before!, most),
                    split(),
                  ],
                  Expanded(
                    child: Padding(
                      padding:
                          rest.padding(direction) ??
                          const EdgeInsets.symmetric(
                            horizontal: BrutalSpacing.medium,
                          ),
                      child: _Entry(
                        controller: _controller,
                        focusNode: _focus,
                        enabled: widget.enabled,
                        layers: layers,
                        hint: widget.hintText,
                        semanticLabel: semantic.isEmpty ? null : semantic,
                        keyboardType: widget.keyboardType,
                        onChanged: widget.onChanged,
                        onSubmitted: widget.onSubmitted,
                      ),
                    ),
                  ),
                  if (widget.after != null) ...[
                    split(),
                    _cell(theme, widget.after!, most),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// A field for a code that was sent to the user, with a cell for each
/// character.
///
/// Pasting, filling in a code from a text message and Backspace work as in any
/// field. [obscureText] shows squares instead of the characters.
///
/// ```dart
/// BrutalCodeField(labelText: 'Code from your bank', onCompleted: (code) => verify(code))
/// ```
class BrutalCodeField extends StatefulWidget {
  /// A field for a code of [length] characters.
  const BrutalCodeField({
    super.key,
    this.length = 6,
    this.controller,
    this.focusNode,
    this.labelText,
    this.helperText,
    this.errorText,
    this.onChanged,
    this.onCompleted,
    this.autofocus = false,
    this.enabled = true,
    this.obscureText = false,
    this.textInputAction,
    this.onSubmitted,
    this.onEditingComplete,
    this.decorate,
    this.failureLine,
    this.style,
  });

  /// The number of characters.
  final int length;

  /// The code; null creates a controller. Dispose your own yourself.
  final RawOtpController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// The label above the cells, and the name for a screen reader.
  final String? labelText;

  /// The help text below the cells.
  final String? helperText;

  /// The error text below the cells.
  final String? errorText;

  /// Called on every change of the code.
  final ValueChanged<String>? onChanged;

  /// Called when all cells are filled.
  final ValueChanged<String>? onCompleted;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Whether the field is enabled.
  final bool enabled;

  /// Whether squares are shown instead of the characters.
  final bool obscureText;

  /// What Enter does on a phone's keyboard; null uses "Done".
  final TextInputAction? textInputAction;

  /// Called with the code when the user presses Enter.
  final ValueChanged<String>? onSubmitted;

  /// Called when the user presses Enter, instead of the usual action, which
  /// leaves the field.
  final VoidCallback? onEditingComplete;

  /// Puts your own semantics around the input, instead of the name of the field
  /// ([BrutalTextField.decorate]).
  final Widget Function(Widget input)? decorate;

  /// Builds something around the error text, instead of announcing it.
  final Widget Function(Widget line)? failureLine;

  /// The style of the cells, over [BrutalThemeData.textFieldStyle].
  ///
  /// Uses `backgroundColor`, `sideColor`, `foregroundColor` and `textStyle`.
  /// Doesn't use `padding`.
  final BrutalStyle? style;

  @override
  State<BrutalCodeField> createState() => _BrutalCodeFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('length', length))
      ..add(
        DiagnosticsProperty<RawOtpController>(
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
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onCompleted',
          onCompleted,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(FlagProperty('enabled', value: enabled, ifTrue: 'enabled'))
      ..add(
        FlagProperty('obscureText', value: obscureText, ifTrue: 'obscureText'),
      )
      ..add(
        DiagnosticsProperty<TextInputAction>(
          'textInputAction',
          textInputAction,
          defaultValue: null,
        ),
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
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

class _BrutalCodeFieldState extends State<BrutalCodeField> {
  FocusNode? _ownFocus;

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focus.addListener(_changed);
  }

  @override
  void didUpdateWidget(BrutalCodeField old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      (old.focusNode ?? _ownFocus)?.removeListener(_changed);
      if (widget.focusNode != null) {
        _ownFocus?.dispose();
        _ownFocus = null;
      }
      _focus.addListener(_changed);
    }
  }

  // A pointer rests on the boxes.
  bool _pointed = false;

  void _changed() => setState(() {});

  @override
  void dispose() {
    _focus.removeListener(_changed);
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Its own error, or that of a field round it.
    final wrong =
        widget.errorText != null || RawInputDecorator.isErrorOf(context);
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf(
      [widget.style, theme.textFieldStyle],
      {
        if (!widget.enabled) WidgetState.disabled,
        if (wrong) WidgetState.error,
        if (_focus.hasFocus) WidgetState.focused,
      },
    );
    final rule =
        layered.ruleColor(c) ??
        (!widget.enabled
            ? c.disabled
            : wrong
            ? c.danger
            : c.foreground);
    // Its sizes hold its height; its width follows its slots.
    final height = layered
        .sizeOf(Size(0, theme.controlHeight + BrutalSpacing.small))
        .height;
    final decorate = widget.decorate;
    final code = RawOtpField(
      length: widget.length,
      controller: widget.controller,
      focusNode: _focus,
      autofocus: widget.autofocus,
      enabled: widget.enabled,
      isError: wrong,
      obscureText: widget.obscureText,
      semanticLabel: decorate == null ? widget.labelText : null,
      textInputAction: widget.textInputAction,
      onSubmitted: widget.onSubmitted,
      onEditingComplete: widget.onEditingComplete,
      onChanged: widget.onChanged,
      onCompleted: widget.onCompleted,
      // The boxes are one field in its own rule: under a pointer the rule goes
      // heavy, as a text field's.
      layoutBuilder: (context, slots) => BrutalRuledSurface(
        states: {if (_pointed && widget.enabled) WidgetState.hovered},
        motion: BrutalTheme.of(context).motion.color,
        decoration: layered.form(
          BrutalSurfaceDecoration(
            fill: layered.backgroundColor ?? c.surface,
            border: rule,
            foreground: c.foreground,
            focus: _focus.hasFocus
                ? (wrong
                      ? c.danger
                      : theme.focusColorOn(
                          layered.backgroundColor ?? c.surface,
                        ))
                : rule.withValues(alpha: 0),
          ),
        ),
        child: SizedBox(
          height: height - 2 * theme.borderWidth,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, slot) in slots.indexed) ...[
                if (i > 0)
                  SizedBox(
                    width: theme.borderWidth,
                    child: ColoredBox(color: rule),
                  ),
                slot,
              ],
            ],
          ),
        ),
      ),
      slotBuilder: (context, slot) {
        final ink = slot.enabled
            ? layered.foregroundColor ?? c.foreground
            : c.disabled;
        return SizedBox(
          width: 44,
          child: Stack(
            children: [
              Center(
                child: slot.character.isEmpty
                    ? null
                    : slot.obscured
                    ? SizedBox.square(
                        dimension: 12,
                        child: ColoredBox(color: ink),
                      )
                    : Text(
                        slot.character,
                        style: layered
                            .text(theme.textTheme.title)
                            .copyWith(color: ink),
                      ),
              ),
              if (slot.active && slot.focused)
                PositionedDirectional(
                  start: BrutalSpacing.small,
                  end: BrutalSpacing.small,
                  bottom: BrutalSpacing.small,
                  height: BrutalSpacing.tight,
                  child: ColoredBox(
                    color: slot.isError ? c.danger : c.foreground,
                  ),
                ),
            ],
          ),
        );
      },
    );
    final otp = MouseRegion(
      // The boxes keep their own cursor.
      opaque: false,
      onEnter: (_) => setState(() => _pointed = true),
      onExit: (_) => setState(() => _pointed = false),
      child: code,
    );
    return BrutalFieldFrame(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      enabled: widget.enabled,
      failureLine: widget.failureLine,
      crossAxisAlignment: CrossAxisAlignment.start,
      semantics: decorate == null,
      child: decorate?.call(otp) ?? otp,
    );
  }
}

/// The list of suggestions of a field, in the style of a menu
/// ([BrutalThemeData.menuStyle]). Its border lies on that of the [field], above
/// or below it.
Widget _suggestions(BuildContext context, Widget list, {GlobalKey? field}) {
  final theme = BrutalTheme.of(context);
  final c = theme.colors;
  final panel = RawStyleOf([theme.menuStyle], const {});
  final rule = panel.side?.color ?? panel.sideColor ?? theme.ruleColor;
  // As the select's list: the rule is drawn over the panel, so the panel is
  // the field's width from the field's edge as drawn too; its rows stand
  // inside the rule.
  final surface = BrutalSurface(
    decoration: panel.form(
      BrutalSurfaceDecoration(
        fill: panel.backgroundColor ?? c.surface,
        border: rule,
        foreground: c.foreground,
        shadow: theme.shadowColor,
        borderWidth: 0,
      ),
    ),
    child: brutalShapedClip(
      theme,
      shape: panel.outlineIn(theme),
      DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: brutalFrame(
          theme,
          rule,
          theme.borderWidth,
          shape: panel.outlineIn(theme),
        ),
        child: Padding(
          padding: EdgeInsets.all(theme.borderWidth),
          child: BrutalRowsIn(
            shape: panel.outlineIn(theme) ?? theme.shape,
            rule: theme.borderWidth,
            within: true,
            child: list,
          ),
        ),
      ),
    ),
  );
  // It fades, as a select's list.
  final shown = FadeTransition(
    opacity: RawCombobox.animationOf(context),
    child: surface,
  );
  if (field == null) return shown;
  return _OnFieldRule(field: field, rule: theme.borderWidth, child: shown);
}

RawMotion _listMotion(BuildContext context) {
  final spring = BrutalTheme.of(context).motion.overlaySpring;
  return RawMotion.spring(
    dampingRatio: spring.dampingRatio,
    stiffness: spring.stiffness,
  );
}

/// Moves its child by the width of a border, so that the list and the [field]
/// share one.
class _OnFieldRule extends SingleChildRenderObjectWidget {
  const _OnFieldRule({
    required this.field,
    required this.rule,
    required super.child,
  });

  final GlobalKey field;
  final double rule;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderOnFieldRule(field, rule);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderOnFieldRule renderObject,
  ) {
    renderObject
      ..field = field
      ..rule = rule;
  }
}

class _RenderOnFieldRule extends RenderProxyBox {
  _RenderOnFieldRule(this._field, this._rule);

  GlobalKey _field;
  set field(GlobalKey value) {
    if (identical(value, _field)) return;
    _field = value;
    markNeedsPaint();
  }

  double _rule;
  set rule(double value) {
    if (value == _rule) return;
    _rule = value;
    markNeedsPaint();
  }

  // Read as it paints, once the field and the list both stand where they
  // will; hit tests follow what was painted.
  Offset _shift = Offset.zero;

  Offset _onRule() {
    final box = _field.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize || !hasSize) {
      return Offset.zero;
    }
    final field = MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    );
    final top = localToGlobal(Offset.zero).dy;
    if (top >= field.bottom - 1) return Offset(0, -_rule);
    if (top + size.height <= field.top + 1) return Offset(0, _rule);
    return Offset.zero;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    _shift = _onRule();
    if (child != null) context.paintChild(child!, offset + _shift);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      child != null &&
      result.addWithPaintOffset(
        offset: _shift,
        position: position,
        hitTest: (result, position) =>
            child!.hitTest(result, position: position),
      );

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    transform.translateByDouble(_shift.dx, _shift.dy, 0, 1);
  }
}

/// Keeps a key for a field, by which its suggestions find it.
class _FieldKey extends StatefulWidget {
  const _FieldKey({required this.builder});

  final Widget Function(BuildContext context, GlobalKey field) builder;

  @override
  State<_FieldKey> createState() => _FieldKeyState();
}

class _FieldKeyState extends State<_FieldKey> {
  final _field = GlobalKey();

  @override
  Widget build(BuildContext context) => widget.builder(context, _field);
}

/// What the list shows when nothing matches.
Widget _nothing(BuildContext context, String words) {
  final theme = BrutalTheme.of(context);
  // The field's width, as the list it stands in for (the suggestions' room is
  // the field's).
  return SizedBox(
    width: double.infinity,
    child: Padding(
      padding: const EdgeInsets.all(BrutalSpacing.medium),
      child: Text(words, style: theme.textTheme.secondary),
    ),
  );
}

/// A text field that suggests [options] while the user types. The arrow keys go
/// through the list, and Enter takes one.
///
/// With [requireSelection] the field goes back to the selected option when the
/// user leaves it with another text.
///
/// [search] finds the options instead, as on a server. It runs when typing has
/// stopped for [debounceDuration]. The list says "Loading" meanwhile, and after
/// an error it has a row "Try again".
///
/// ```dart
/// BrutalCombobox<String>(labelText: 'Venue', options: venues, displayStringForOption: (v) => v, value: venue, onSelected: (v) => setState(() => venue = v))
/// ```
class BrutalCombobox<T extends Object> extends StatelessWidget {
  /// A field that suggests [options].
  const BrutalCombobox({
    super.key,
    this.options = const [],
    this.search,
    this.debounceDuration,
    required this.displayStringForOption,
    this.value,
    this.onSelected,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.label,
    this.hint,
    this.helper,
    this.error,
    this.emptyText,
    this.requireSelection = true,
    this.enabled = true,
    this.isOptionEnabled,
    this.style,
  });

  /// The options, when there is no [search].
  final Iterable<T> options;

  /// Finds the options for a text, instead of [options].
  final RawOptionSearch<T>? search;

  /// How long the user has to stop typing before [search] runs; null runs it
  /// for every letter.
  final Duration? debounceDuration;

  /// The text of an option.
  final String Function(T option) displayStringForOption;

  /// Whether an option can be selected; null allows all. One that can't is
  /// grey, and the arrow keys skip it.
  final bool Function(T option)? isOptionEnabled;

  /// The selected option.
  final T? value;

  /// Called with the option that the user selects.
  final ValueChanged<T>? onSelected;

  /// The label above the field.
  final String? labelText;

  /// The text in the empty field.
  final String? hintText;

  /// The help text below the field.
  final String? helperText;

  /// The error text below the field.
  final String? errorText;

  /// A label of your own, instead of [labelText].
  final Widget? label;

  /// A widget in the empty field, instead of [hintText].
  final Widget? hint;

  /// A help text of your own, instead of [helperText].
  final Widget? helper;

  /// An error of your own, instead of [errorText].
  final Widget? error;

  /// The text when nothing matches; null uses "No results" in the user's
  /// language.
  final String? emptyText;

  /// Whether the field can only hold an option.
  final bool requireSelection;

  /// Whether the field is enabled.
  final bool enabled;

  /// The style of the field, over [BrutalThemeData.textFieldStyle]. The list
  /// uses [BrutalThemeData.menuStyle].
  ///
  /// Also uses `iconSize`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) =>
      _FieldKey(builder: (context, key) => _build(context, key));

  Widget _build(BuildContext context, GlobalKey key) => BrutalFieldFrame(
    labelText: labelText,
    helperText: helperText,
    errorText: errorText,
    label: label,
    helper: helper,
    error: error,
    enabled: enabled,
    child: RawCombobox<T>(
      options: options,
      search: search,
      debounceDuration: debounceDuration,
      displayStringForOption: displayStringForOption,
      value: value,
      onSelected: onSelected,
      requireSelection: requireSelection,
      isOptionEnabled: isOptionEnabled,
      // The pointer's row is the keys' row: Brutal draws both the same
      // way, so two would read as two current options.
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
      semanticLabel: labelText,
      fieldBuilder: (context, field) => BrutalTextField(
        key: key,
        controller: field.controller,
        focusNode: field.focusNode,
        hintText: hintText,
        hint: hint,
        errorText: errorText == null && error == null ? null : '',
        semanticLabel: labelText ?? brutalTextOf(label),
        enabled: enabled,
        style: style,
        // The text input itself says whether its list is open, as the
        // select's button does.
        decorate: (input) => Semantics(
          label: labelText,
          hint: hintText,
          expanded: field.isOpen,
          child: input,
        ),
        // Enter in onEditingComplete alone: the field keeps the keyboard, and
        // with no onSubmitted Flutter does not restart its text input (a
        // browser's restarted input takes no typing).
        onEditingComplete: field.submit,
        // The select's mark, at the select's place, so the two read as
        // one kind of field: in the middle of a square cell at the field's
        // end, where a select's and a date field's marks stand.
        suffix: SizedBox(
          width: math.max(
            0,
            (RawStyleOf([
                      style,
                      BrutalTheme.of(context).textFieldStyle,
                    ], const {}).minimumSize?.height ??
                    BrutalTheme.of(context).controlHeight) -
                2 *
                    (BrutalTheme.of(context).borderWidth +
                        BrutalSpacing.medium),
          ),
          child: OverflowBox(
            // Of its own width, in a cell narrower or wider than it.
            minWidth: 0,
            maxWidth: double.infinity,
            fit: OverflowBoxFit.deferToChild,
            // Turned over while the list is open, as the select's.
            child: BrutalDropMark(
              open: field.isOpen,
              color: enabled
                  ? BrutalTheme.of(context).colors.foreground
                  : BrutalTheme.of(context).colors.disabled,
            ),
          ),
        ),
      ),
      optionBuilder: (context, option, states) => BrutalMenuRow(
        label: Text(displayStringForOption(option)),
        states: states,
        chosen: states.contains(WidgetState.selected),
      ),
      motion: _listMotion(context),
      surfaceBuilder: (context, list) =>
          _suggestions(context, list, field: key),
      emptyBuilder: (context) => _nothing(
        context,
        emptyText ?? RawWidgetsLocalizations.of(context).noResultsLabel,
      ),
      loadingBuilder: brutalSearching,
      errorBuilder: brutalSearchFailed,
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(ObjectFlagProperty<RawOptionSearch<T>>.has('search', search))
      ..add(StringProperty('labelText', labelText, defaultValue: null));
  }
}

/// A field for several values, shown as tags, that suggests [options] while the
/// user types.
///
/// [onCreate] can make a new value from the text on Enter or a comma. Each tag
/// has a button that removes it, and Backspace in the empty field removes the
/// last one.
///
/// [search] finds the options instead, as in a [BrutalCombobox].
///
/// ```dart
/// BrutalTagInput<String>(labelText: 'Kinds of night', values: kinds, options: allKinds, displayStringForOption: (k) => k, onChanged: (next) => setState(() => kinds = next))
/// ```
class BrutalTagInput<T extends Object> extends StatefulWidget {
  /// A field with a tag for each of [values].
  const BrutalTagInput({
    super.key,
    required this.values,
    required this.onChanged,
    this.options = const [],
    this.search,
    this.debounceDuration,
    required this.displayStringForOption,
    this.onCreate,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.maxTags,
    this.enabled = true,
    this.isOptionEnabled,
    this.style,
  });

  /// Whether an option can be selected; null allows all. One that can't is
  /// grey, and the arrow keys skip it.
  final bool Function(T option)? isOptionEnabled;

  /// The values.
  final List<T> values;

  /// Called with the new values.
  final ValueChanged<List<T>> onChanged;

  /// The options, when there is no [search].
  final Iterable<T> options;

  /// Finds the options for a text, instead of [options].
  final RawOptionSearch<T>? search;

  /// How long the user has to stop typing before [search] runs; null runs it
  /// for every letter.
  final Duration? debounceDuration;

  /// The text of a value.
  final String Function(T value) displayStringForOption;

  /// Makes a value from a text that is no option; null allows only options.
  final T? Function(String text)? onCreate;

  /// The label above the field.
  final String? labelText;

  /// The text in the empty field.
  final String? hintText;

  /// The help text below the field.
  final String? helperText;

  /// The error text below the field.
  final String? errorText;

  /// The greatest number of tags; null for any.
  final int? maxTags;

  /// Whether the field is enabled.
  final bool enabled;

  /// The style of the field, over [BrutalThemeData.textFieldStyle]. The list
  /// uses [BrutalThemeData.menuStyle].
  ///
  /// Uses `backgroundColor`, `sideColor`, `padding`, and `foregroundColor` and
  /// `textStyle` for the input. The tags keep their colours.
  final BrutalStyle? style;

  @override
  State<BrutalTagInput<T>> createState() => _BrutalTagInputState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('values', values))
      ..add(
        ObjectFlagProperty<ValueChanged<List<T>>>.has('onChanged', onChanged),
      )
      ..add(IterableProperty<T>('options', options))
      ..add(ObjectFlagProperty<RawOptionSearch<T>>.has('search', search))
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
      ..add(IntProperty('maxTags', maxTags, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifTrue: 'enabled'))
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

class _BrutalTagInputState<T extends Object> extends State<BrutalTagInput<T>> {
  final _focus = FocusNode();
  final _box = GlobalKey();

  // Whether a pointer rests on the box.
  bool _pointed = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_changed);
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _focus
      ..removeListener(_changed)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Its own error, or that of a field round it.
    final wrong =
        widget.errorText != null || RawInputDecorator.isErrorOf(context);
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layers = [widget.style, theme.textFieldStyle];
    final layered = RawStyleOf(layers, {
      if (!widget.enabled) WidgetState.disabled,
      if (wrong) WidgetState.error,
      if (_focus.hasFocus) WidgetState.focused,
    });
    final rule =
        layered.ruleColor(c) ??
        (!widget.enabled
            ? c.disabled
            : wrong
            ? c.danger
            : c.foreground);
    return BrutalFieldFrame(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      enabled: widget.enabled,
      // Its sizes hold the box.
      child: layered.constrain(
        RawTagInput<T>(
          values: widget.values,
          onChanged: widget.onChanged,
          options: widget.options,
          search: widget.search,
          debounceDuration: widget.debounceDuration,
          displayStringForOption: widget.displayStringForOption,
          onCreate: widget.onCreate,
          maxTags: widget.maxTags,
          isOptionEnabled: widget.isOptionEnabled,
          // As the combobox's: the pointer's row is the keys' row.
          highlightFollowsPointer: true,
          focusedByKeysOnly: true,
          focusNode: _focus,
          semanticLabel: widget.labelText,
          layoutBuilder: (context, tags, field) => MouseRegion(
            cursor: SystemMouseCursors.text,
            onEnter: (_) => setState(() => _pointed = true),
            onExit: (_) => setState(() => _pointed = false),
            // A press anywhere in the box focuses the entry: the pointer's
            // convenience, no button to a screen reader, which focuses the
            // entry itself.
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: widget.enabled ? _focus.requestFocus : null,
              child: BrutalRuledSurface(
                key: _box,
                states: {
                  if (!widget.enabled) WidgetState.disabled,
                  if (_pointed) WidgetState.hovered,
                },
                motion: BrutalTheme.of(context).motion.color,
                decoration: layered.form(
                  BrutalSurfaceDecoration(
                    fill: layered.backgroundColor ?? c.surface,
                    border: rule,
                    foreground: c.foreground,
                    focus: _focus.hasFocus
                        ? (wrong
                              ? c.danger
                              : theme.focusColorOn(
                                  layered.backgroundColor ?? c.surface,
                                ))
                        : rule.withValues(alpha: 0),
                  ),
                ),
                child: Padding(
                  // A line of tags is as high as the field's one line of
                  // words, so the box is no higher with them, and the first
                  // tag stands as far from its start as from its top.
                  padding:
                      layered.padding(Directionality.of(context)) ??
                      EdgeInsetsDirectional.only(
                        start: tags.isEmpty
                            ? BrutalSpacing.small
                            : _Tag.inset(context),
                        top: tags.isEmpty ? 0 : _Tag.room(context),
                        end: BrutalSpacing.small,
                        bottom: tags.isEmpty ? 0 : _Tag.room(context),
                      ),
                  // A chip group: each tag's target takes the room between the
                  // faces, so the tags' runs stand the look's spacing apart.
                  child: RawChipGroup(
                    spacing: BrutalSpacing.small,
                    // Where the entry takes a line of its own under the tags,
                    // the room between gives its node the look's tap floor
                    // where the line and the rule under it come to less.
                    runSpacing: math.max(
                      _Tag.between(context),
                      RawTapTargets.of(context).sizeOn().height -
                          (theme.controlHeight - theme.borderWidth),
                    ),
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ...tags,
                      ConstrainedBox(
                        // The hint of an empty field has the whole line.
                        constraints: tags.isEmpty
                            ? const BoxConstraints(minWidth: double.infinity)
                            : const BoxConstraints(
                                minWidth: 120,
                                maxWidth: 240,
                              ),
                        // The inset beside the entry is the well's ground,
                        // outside the entry's node: the node is what a tap
                        // on the words reaches.
                        child: IntrinsicWidth(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: BrutalSpacing.tight,
                            ),
                            child: field,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // The entry's ground, inside its node: a press anywhere the node
          // stands (the words cap-centred in it) is the entry's.
          fieldBuilder: (context, field) => GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: widget.enabled ? field.focusNode.requestFocus : null,
            child: _Entry(
              controller: field.controller,
              focusNode: field.focusNode,
              enabled: widget.enabled,
              layers: layers,
              inset: widget.values.isEmpty ? 0 : _Tag.room(context),
              hint: widget.values.isEmpty ? widget.hintText : null,
              semanticLabel: widget.labelText,
              expanded: field.isOpen,
              // Enter takes a tag and leaves the keyboard here for the next,
              // in onEditingComplete alone: with onSubmitted too, Flutter
              // restarts the text input, and a browser's restarted input
              // takes no typing.
              onEditingComplete: field.submit,
            ),
          ),
          tagBuilder: (context, value, tag) => _Tag(
            label: widget.displayStringForOption(value),
            focused: tag.focused,
            enabled: widget.enabled,
            onDeleted: tag.onDeleted,
          ),
          optionBuilder: (context, option, states) => BrutalMenuRow(
            label: Text(widget.displayStringForOption(option)),
            states: states,
            chosen: states.contains(WidgetState.selected),
          ),
          motion: _listMotion(context),
          surfaceBuilder: (context, list) =>
              _suggestions(context, list, field: _box),
          loadingBuilder: brutalSearching,
          errorBuilder: brutalSearchFailed,
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({
    required this.label,
    required this.focused,
    required this.enabled,
    required this.onDeleted,
  });

  final String label;
  final bool focused;
  final bool enabled;
  final VoidCallback onDeleted;

  // The face's height, and the cross's cell: a finger's, and a pointer's in
  // its lower field.
  static double _faceOf(BuildContext context) =>
      BrutalTheme.of(context).controlHeight > 40 ? 28 : 24;

  // How far the face stands in from the field's rule.
  static double inset(BuildContext context) {
    final theme = BrutalTheme.of(context);
    return (theme.controlHeight - _faceOf(context)) / 2 - 2 * theme.borderWidth;
  }

  // From one line of faces [outer] high to the next: the look's tight spacing
  // round each, so a line never sits on the line before, or the tap floor
  // where that is taller.
  static double _pitchOf(BuildContext context, double outer) => math.max(
    RawTapTargets.of(context).sizeOn().height,
    outer + 2 * BrutalSpacing.tight,
  );

  // The slot of a face [outer] high: that, no higher than the field is inside
  // its rules.
  static double _slotOf(BuildContext context, double outer) => math.max(
    outer,
    math.min(_pitchOf(context, outer), outer + 2 * inset(context)),
  );

  // Between the faces of two lines of tags.
  static double between(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final outer = _faceOf(context) + 2 * theme.borderWidth;
    return _pitchOf(context, outer) - outer;
  }

  // What is left of the field's height over and under a line of slots.
  static double room(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final outer = _faceOf(context) + 2 * theme.borderWidth;
    return math.max(
      0,
      outer / 2 + inset(context) - _slotOf(context, outer) / 2,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final words = !enabled
        ? c.disabled
        : focused
        ? c.paper
        : c.foreground;
    final rule = enabled ? theme.ruleColor : c.disabled;
    // The cross's target is the floor's square at the chip's end, over its
    // cell and the label's end, reaching above and below the face.
    final floor = RawTapTargets.of(context).sizeOn();
    final style = theme.textTheme.label.copyWith(
      fontSize: 14,
      height: 20 / 14,
      color: words,
    );
    // The face grows with its words.
    final side = _faceOf(context);
    final face = RawControlBox.grownHeight(context, side, style);
    final outer = face + 2 * theme.borderWidth;
    final slot = _slotOf(context, outer);
    final reach = math.max(floor.height, outer);
    final over = (reach - outer) / 2;
    return _TagTarget(
      minSize: Size(0, slot),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedBrutalSurface(
            motion: BrutalTheme.of(context).motion.color,
            decoration: BrutalSurfaceDecoration(
              fill: focused ? c.foreground : c.paper,
              border: rule,
              foreground: words,
            ),
            child: SizedBox(
              height: face,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: BrutalSpacing.small,
                      end: BrutalSpacing.medium,
                    ),
                    child: RawCapCenter(
                      capHeightFactor: theme.capHeightFactor,
                      child: Text(label, maxLines: 1, style: style),
                    ),
                  ),
                  BrutalRule(vertical: true, color: rule),
                  SizedBox(
                    width: side,
                    child: Center(
                      child: brutalGlyph(
                        context,
                        RawGlyph.close,
                        size: 16,
                        color: words,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          PositionedDirectional(
            top: -over,
            bottom: -over,
            end: 0,
            width: reach,
            child: RawButton(
              onPressed: enabled ? onDeleted : null,
              semanticLabel:
                  '${RawWidgetsLocalizations.of(context).tagInputDeleteLabel} $label',
              // Held, the cross's cell turns over (ink for paper), as every
              // Brutal press: drawn here, over the cell, so a finger sees it.
              builder: (context, states, _) =>
                  enabled && states.contains(WidgetState.pressed)
                  ? Padding(
                      padding: EdgeInsetsDirectional.only(
                        top: over + theme.borderWidth,
                        bottom: over + theme.borderWidth,
                        end: theme.borderWidth,
                      ),
                      child: _TagEnd.cut(
                        theme,
                        direction: Directionality.of(context),
                        // Of the rule's ink it ends under the rule, so no
                        // light shows between; on a focused tag beside it.
                        under: focused ? 0 : theme.borderWidth / 2,
                        child: Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: SizedBox.square(
                            dimension: side,
                            child: ColoredBox(
                              color: focused ? c.paper : c.foreground,
                              child: Center(
                                child: brutalGlyph(
                                  context,
                                  RawGlyph.close,
                                  size: 16,
                                  color: focused ? c.foreground : c.paper,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    )
                  : const SizedBox.expand(),
            ),
          ),
        ],
      ),
    );
  }
}

// The end of a tag's outline inside its rule: what is drawn over a tag's end
// takes its corners there. The start corners lie outside.
class _TagEnd extends CustomClipper<Path> {
  const _TagEnd(this.outline, this.under, this.direction);

  // [child] cut to a tag's end under [theme]'s shape, reaching [under] the
  // rule; as it stands when the tag is square.
  static Widget cut(
    BrutalThemeData theme, {
    required TextDirection direction,
    required double under,
    required Widget child,
  }) {
    final outline = brutalNestedOutline(
      theme.shape,
      EdgeInsets.all(theme.borderWidth - under),
    );
    if (outline == null) return child;
    return ClipPath(clipper: _TagEnd(outline, under, direction), child: child);
  }

  final OutlinedBorder outline;
  final double under;
  final TextDirection direction;

  @override
  Path getClip(Size size) {
    final end = switch (direction) {
      TextDirection.ltr => Rect.fromLTRB(
        -size.width,
        0,
        size.width,
        size.height,
      ),
      TextDirection.rtl => Rect.fromLTRB(0, 0, 2 * size.width, size.height),
    };
    return outline.getOuterPath(end.inflate(under), textDirection: direction);
  }

  @override
  bool shouldReclip(_TagEnd old) =>
      old.outline != outline ||
      old.under != under ||
      old.direction != direction;
}

/// The tap target of a tag. A tap above or below the tag goes to the nearest
/// point of it, so that a tap over its button removes it.
class _TagTarget extends SingleChildRenderObjectWidget {
  const _TagTarget({required this.minSize, required Widget super.child});

  final Size minSize;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderTagTarget(
    minSize,
    textDirection: Directionality.maybeOf(context),
    devicePixelRatio: MediaQuery.maybeDevicePixelRatioOf(context) ?? 1,
  );

  @override
  void updateRenderObject(BuildContext context, _RenderTagTarget renderObject) {
    renderObject
      ..minSize = minSize
      ..textDirection = Directionality.maybeOf(context)
      ..devicePixelRatio = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1;
  }
}

class _RenderTagTarget extends RenderTapTargetPadding {
  _RenderTagTarget(
    super.minSize, {
    super.textDirection,
    super.devicePixelRatio,
  });

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final face = child;
    if (face == null || !size.contains(position)) return false;
    final at = (face.parentData! as BoxParentData).offset;
    final local = position - at;
    final onFace = Offset(
      local.dx.clamp(0.0, math.max(0.0, face.size.width - 0.01)),
      local.dy.clamp(0.0, math.max(0.0, face.size.height - 0.01)),
    );
    final hit = onFace == local
        ? result.addWithPaintOffset(
            offset: at,
            position: position,
            hitTest: (result, position) =>
                face.hitTest(result, position: position),
          )
        : result.addWithRawTransform(
            transform: MatrixUtils.forceToPoint(onFace),
            position: onFace,
            hitTest: (result, _) => face.hitTest(result, position: onFace),
          );
    if (hit) result.add(BoxHitTestEntry(this, position));
    return hit;
  }

  // Nothing of the target merges the face's two nodes (a padded control's
  // one node, as RawTapTargetPadding makes it, would read the tag's words as a
  // button that removes it).
  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {}
}

/// A label, a help text and an error for a component that has none of its own,
/// such as a slider or several radio buttons.
///
/// A screen reader reads the label as the name of the component, and the help
/// text or the error with it. For one with several controls, the label names
/// them as a group.
///
/// ```dart
/// BrutalFormField(labelText: 'Seats', helperText: 'Standing has no seat number', child: BrutalSegmentedButton<String>(segments: const [BrutalSegment(value: 'stalls', label: Text('Stalls')), BrutalSegment(value: 'standing', label: Text('Standing'))], value: area, onChanged: (value) => setState(() => area = value)))
/// ```
class BrutalFormField extends StatelessWidget {
  /// [child] with its texts.
  const BrutalFormField({
    super.key,
    required this.child,
    this.labelText,
    this.helperText,
    this.errorText,
    this.label,
    this.helper,
    this.error,
    this.required = false,
    this.enabled = true,
    this.mergeSemantics,
    this.style,
  });

  /// The component.
  final Widget child;

  /// The label above it.
  final String? labelText;

  /// The help text below it.
  final String? helperText;

  /// The error text below it; null for none.
  final String? errorText;

  /// A label of your own, instead of [labelText].
  final Widget? label;

  /// A help text of your own, instead of [helperText].
  final Widget? helper;

  /// An error of your own, instead of [errorText].
  final Widget? error;

  /// Whether an answer is needed, which the label says.
  final bool required;

  /// Whether the component is enabled. The label of a disabled one is grey.
  final bool enabled;

  /// Whether a screen reader gets the texts and the component as one: true
  /// always, false never. Null does so when the component is a single control.
  final bool? mergeSemantics;

  /// The style of the label, over [BrutalThemeData.formFieldStyle] and then
  /// [BrutalThemeData.fieldLabelStyle].
  ///
  /// Uses only `foregroundColor`, `padding` and `textStyle`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    // Its own style over the theme's form-field style dresses the label, over
    // the label's own theme slot ([BrutalFieldLabel]); with neither, the
    // label is as a field label always is.
    final formFieldStyle = BrutalTheme.of(context).formFieldStyle;
    final labelStyle = style == null && formFieldStyle == null
        ? null
        : BrutalStyle.layered([style, formFieldStyle]);
    final errorWords = errorText ?? brutalTextOf(error);
    return RawInputDecorator(
      labelText: labelText ?? brutalTextOf(label),
      helperText: helperText ?? brutalTextOf(helper),
      errorText: errorWords,
      isError: error != null,
      required: required,
      enabled: enabled,
      mergeSemantics: mergeSemantics,
      builder: (context, parts) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (labelText != null || label != null)
            ExcludeSemantics(
              child: BrutalFieldLabel(
                switch (label) {
                  final label? when required => Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(child: label),
                      Text(' ${BrutalLocalizations.of(context).requiredLabel}'),
                    ],
                  ),
                  final label? => label,
                  null => Text(
                    required
                        ? '$labelText ${BrutalLocalizations.of(context).requiredLabel}'
                        : labelText!,
                  ),
                },
                enabled: enabled,
                style: labelStyle,
              ),
            ),
          parts.control,
          // The field says its words; an error without any is read itself.
          ExcludeSemantics(
            excluding: error == null || errorWords != null,
            child: BrutalFieldMessage(
              helperText: helperText,
              errorText: errorText,
              helper: helper,
              error: error,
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
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(FlagProperty('enabled', value: enabled, ifTrue: 'enabled'))
      ..add(
        DiagnosticsProperty<bool>(
          'mergeSemantics',
          mergeSemantics,
          defaultValue: null,
        ),
      );
  }
}
