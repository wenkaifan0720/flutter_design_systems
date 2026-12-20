/// Brutal's other text entries, each the field's square ruled box:
/// [BrutalSearchField], [BrutalPasswordField], [BrutalInputGroup] (a field
/// with add-on cells on shared rules), [BrutalCodeField] (a one-time code as
/// a strip of cells), [BrutalCombobox] (a field that suggests),
/// [BrutalTagInput] (values as tags in the box), [BrutalFormField] (a label,
/// help and error round any control) and [BrutalFieldButton] (a glyph button
/// inside a field).
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:ui_core/ui_core.dart';

import 'feedback.dart';
import 'lists.dart';
import 'localizations.dart';
import 'menu.dart';
import 'shared/group_clip.dart';
import 'shared/pointer_rule.dart';
import 'shared/drop_mark.dart';
import 'shared/field_frame.dart';
import 'shared/glyph_slot.dart';
import 'shared/state_rule.dart';
import 'surface.dart';
import 'text_field.dart';
import 'theme.dart';
import 'shared/slot.dart';
import 'shared/field_text.dart';
import 'text_selection.dart';

// The controller BrutalCodeField takes, from ui_core, so an app reaches it
// through Brutal.
export 'package:ui_core/ui_core.dart' show RawOtpController;

/// A glyph button that stands inside a field's box: 32 px square, text colour with
/// paper glyph under a press, the inset focus rule on the keyboard's.
///
/// Reads [style]'s `foreground` (the glyph at rest) and `iconSize`, then
/// [BrutalThemeData.textFieldStyle]'s, as the box it stands in does. A
/// press stays text colour.
///
/// ```dart
/// BrutalFieldButton(icon: const Icon(LucideIcons.x), semanticLabel: 'Clear', onPressed: controller.clear)
/// ```
class BrutalFieldButton extends StatelessWidget {
  /// A button of [icon] named [semanticLabel].
  const BrutalFieldButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.style,
  });

  /// The glyph.
  final Widget icon;

  /// What a screen reader calls it.
  final String semanticLabel;

  /// What a press does; null disables it.
  final VoidCallback? onPressed;

  /// Its style, over [BrutalThemeData.textFieldStyle].
  ///
  /// Reads only `foreground`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `iconSize`, `mouseCursor` and `tapTargetSize`.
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
            child: CustomPaint(
              foregroundPainter: brutalCellMark(
                states,
                focus: pressed ? c.paper : c.foreground,
                ink: glyph,
              ),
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

/// A search box: the field with a magnifier at its start and, once it holds
/// words, a button that clears them. A screen reader hears a search field.
///
/// Reads [style] as [BrutalTextField] does, then
/// [BrutalThemeData.textFieldStyle].
///
/// ```dart
/// BrutalSearchField(hintText: 'Events, venues, who is on', onChanged: (q) => setState(() => query = q))
/// ```
class BrutalSearchField extends StatefulWidget {
  /// A search field.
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

  /// The text searched for. Yours to dispose; given none, it makes its own.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// The text over the box.
  final String? labelText;

  /// The grey words in the empty box; null says the reader's word for search
  /// ([RawWidgetsLocalizations.searchFieldLabel], "Search").
  final String? hintText;

  /// Called on every edit, and with '' when cleared.
  final ValueChanged<String>? onChanged;

  /// Called when the keyboard's search key is pressed.
  final ValueChanged<String>? onSubmitted;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Whether it takes input.
  final bool enabled;

  /// What a screen reader calls it when [labelText] is not the name; the hint
  /// otherwise.
  final String? semanticLabel;

  /// The clear button's name; null says the reader's word
  /// ([RawWidgetsLocalizations.clearButtonTooltip], "Clear").
  final String? clearLabel;

  /// Called when the search key finishes the edit, in place of the
  /// platform's.
  final VoidCallback? onEditingComplete;

  /// Wraps the editable in your own semantics in place of the field's name
  /// ([BrutalTextField.decorate]).
  final Widget Function(Widget input)? decorate;

  /// The box's style, over [BrutalThemeData.textFieldStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `mouseCursor`, `depth`, `shadows`,
  /// `tapTargetSize`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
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
  Widget build(BuildContext context) => BrutalTextField(
    controller: _controller,
    focusNode: widget.focusNode,
    labelText: widget.labelText,
    hintText:
        widget.hintText ?? RawWidgetsLocalizations.of(context).searchFieldLabel,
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
  );
}

/// A password: the field with its text hidden and an eye button at its end
/// that shows them.
///
/// Reads [style] as [BrutalTextField] does, then
/// [BrutalThemeData.textFieldStyle].
///
/// ```dart
/// const BrutalPasswordField(labelText: 'Password', helperText: 'At least 12 characters')
/// ```
class BrutalPasswordField extends StatelessWidget {
  /// A password field.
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

  /// The password. Yours to dispose; given none, the field makes its own.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// The text over the box.
  final String? labelText;

  /// The grey words in the empty box.
  final String? hintText;

  /// Help under the box.
  final String? helperText;

  /// What is wrong, under the box in red.
  final String? errorText;

  /// Called on every edit.
  final ValueChanged<String>? onChanged;

  /// Called when the keyboard's action key is pressed.
  final ValueChanged<String>? onSubmitted;

  /// The keyboard's action key.
  final TextInputAction? textInputAction;

  /// What autofill may offer: a saved password, or a new one.
  final Iterable<String>? autofillHints;

  /// Formatters run on every edit.
  final List<TextInputFormatter>? inputFormatters;

  /// Whether it takes input.
  final bool enabled;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// The eye button's names while the text is hidden and shown, in that
  /// order (pass them in the app's language); null takes ui_core's.
  final (String show, String hide)? revealLabels;

  /// Wraps the editable in your own semantics in place of the field's name
  /// and hint (a form library that names, hints and announces its fields):
  /// the field then names nothing itself, so give the wrapper the name.
  final Widget Function(Widget input)? decorate;

  /// Wraps the drawn error line in place of its live region (a form library
  /// that announces the error itself).
  final Widget Function(Widget line)? failureLine;

  /// Called when the keyboard's action key finishes the edit, in place of
  /// the platform's (which lets go of the focus): move to the next field.
  final VoidCallback? onEditingComplete;

  /// The box's style, over [BrutalThemeData.textFieldStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `mouseCursor`, `depth`, `shadows`,
  /// `tapTargetSize`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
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

/// A bare one-line entry for a box the look draws round it.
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
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool enabled;
  final List<BrutalStyle?> layers;
  final String? hint;
  final String? semanticLabel;

  /// Whether the list it suggests from is open (a tag input's entry); null
  /// for an entry with no list.
  final bool? expanded;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// Given, Enter keeps the keyboard in the entry (Flutter's TextField lets
  /// go of it otherwise).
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
      child: RawTextEntryBox(
        minHeight:
            brutalGrownHeight(
              context,
              layered.minimumSize?.height ?? theme.controlHeight,
            ) -
            2 * theme.borderWidth,
        controller: controller,
        hint: hint == null
            ? null
            : Text(
                hint!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: words.copyWith(color: c.textMuted),
              ),
        child: Semantics(
          label: semanticLabel,
          hint: hint,
          expanded: expanded,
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

/// A field (or a select) and what stands round it, as one box's rules
/// shared: [before] and [after] are words in cells of their own (`https://`,
/// `.admit.events`, `kg`), apart from the entry on rules. A press anywhere
/// in the box puts the caret in it.
///
/// Reads [style]'s `fill` (the entry's background), `edge`, `foreground` (the
/// words), `padding` (the entry's), `minimumSize` and `textStyle` in its
/// states, then [BrutalThemeData.textFieldStyle]'s. The add-on cells stay
/// paper with muted words.
///
/// ```dart
/// const BrutalInputGroup(labelText: 'Your page', before: 'https://', after: '.admit.events', hintText: 'your-night')
/// ```
class BrutalInputGroup extends StatefulWidget {
  /// A field with add-on cells.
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

  /// The text entered. Yours to dispose; given none, it makes its own.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// The text over the box.
  final String? labelText;

  /// The box's style, over [BrutalThemeData.textFieldStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final BrutalStyle? style;

  /// The grey words in the empty entry.
  final String? hintText;

  /// Help under the box.
  final String? helperText;

  /// What is wrong, under the box in red.
  final String? errorText;

  /// The cell before the entry.
  final String? before;

  /// The cell after the entry.
  final String? after;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// Called on every edit.
  final ValueChanged<String>? onChanged;

  /// Called when the keyboard's action key is pressed.
  final ValueChanged<String>? onSubmitted;

  /// Whether it takes input.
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

/// A one-time code as a strip of square cells on shared rules, one a
/// character, over one real input: paste, a code from a text message and
/// Backspace work as in any field. The caret's cell carries a heavy bar at
/// its foot; [obscureText] shows a square for each character.
///
/// Reads [style]'s `fill`, `edge` (the box and the rules between cells),
/// `foreground` (the characters) and `textStyle` in its states, then
/// [BrutalThemeData.textFieldStyle]'s.
///
/// ```dart
/// BrutalCodeField(labelText: 'Code from your bank', onCompleted: (code) => verify(code))
/// ```
class BrutalCodeField extends StatefulWidget {
  /// A code of [length] characters.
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

  /// How many characters.
  final int length;

  /// The code. Yours to dispose; given none, it makes its own.
  final RawOtpController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// The text over the cells, and the field's name.
  final String? labelText;

  /// Help under the cells.
  final String? helperText;

  /// What is wrong, under the cells in red.
  final String? errorText;

  /// Called on every edit.
  final ValueChanged<String>? onChanged;

  /// Called once every cell holds a character.
  final ValueChanged<String>? onCompleted;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Whether it takes input.
  final bool enabled;

  /// Whether the characters are hidden.
  final bool obscureText;

  /// The keyboard's action key; null takes the platform's (done).
  final TextInputAction? textInputAction;

  /// Called with the code when the action key is pressed.
  final ValueChanged<String>? onSubmitted;

  /// Called when the action key finishes the edit, in place of the
  /// platform's.
  final VoidCallback? onEditingComplete;

  /// Wraps the input in your own semantics in place of the field's name
  /// ([BrutalTextField.decorate]).
  final Widget Function(Widget input)? decorate;

  /// Wraps the drawn error line in place of its live region.
  final Widget Function(Widget line)? failureLine;

  /// The cells' style, over [BrutalThemeData.textFieldStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth`, `shadows`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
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

/// The raised panel a field's suggestions stand on: a menu, so it reads
/// [BrutalThemeData.menuStyle]'s `fill` and `edge`. It lies on [field]'s
/// rule, below the field or above it, so the two meet on one rule as a
/// select's list meets its button.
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
        child: Padding(padding: EdgeInsets.all(theme.borderWidth), child: list),
      ),
    ),
  );
  if (field == null) return surface;
  return _OnFieldRule(field: field, rule: theme.borderWidth, child: surface);
}

/// Moves its child by one [rule] onto [field]'s edge: up over the field's
/// lower rule when it stands below the field, down over its upper rule
/// when above. The autocomplete lays the list against the field's outer
/// edge, on either side.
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

/// Holds one key for a field across its rebuilds, for its suggestions to
/// find it by.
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

/// What the suggestions say when nothing matches.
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

// A search's line where the rows would stand: [lead], then [words].
Widget _searchLine(BuildContext context, Widget lead, String words) {
  final theme = BrutalTheme.of(context);
  return SizedBox(
    width: double.infinity,
    child: Padding(
      padding: const EdgeInsets.all(BrutalSpacing.medium),
      child: Row(
        children: [
          lead,
          const SizedBox(width: BrutalSpacing.medium),
          Expanded(child: Text(words, style: theme.textTheme.secondary)),
        ],
      ),
    ),
  );
}

/// What the suggestions say while a search runs: a small spinner and
/// "Loading".
Widget _searching(BuildContext context) => _searchLine(
  context,
  const BrutalSpinner(size: 16),
  RawWidgetsLocalizations.of(context).loadingLabel,
);

/// What the suggestions say when a search failed: the failure, then "Try
/// again" as a row, highlighted while the keys are on it (ui_core moves them there on
/// Down), run by Enter or a press.
Widget _failed(BuildContext context, RawSearchError failed) {
  final theme = BrutalTheme.of(context);
  final words = RawWidgetsLocalizations.of(context);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _searchLine(
        context,
        brutalGlyph(
          context,
          RawGlyph.error,
          size: 16,
          color: theme.colors.danger,
        ),
        words.searchFailedMessage,
      ),
      SizedBox(
        height: theme.borderWidth,
        child: ColoredBox(color: theme.colors.foreground),
      ),
      MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: failed.retry,
          child: BrutalMenuRow(
            label: Text(words.retryButtonLabel),
            icon: brutalGlyph(context, BrutalGlyph.retry),
            states: {if (failed.focused) WidgetState.focused},
          ),
        ),
      ),
    ],
  );
}

/// A field that suggests: typing narrows a list of [options] dropped under
/// it; the arrows move through it and Enter takes one. With
/// [requireSelection] the text goes back to the chosen option when the field
/// is left.
///
/// With [search] the options come from a search that may take time and
/// fail (a server's): it runs once typing rests for [debounceDuration], the
/// list says "Loading" by a small spinner while it runs, and a failed one
/// says so over a "Try again" row that Down reaches and Enter or a press
/// runs, the keyboard staying in the field; only the latest words' result
/// shows. The behaviour is ui_core's ([RawCombobox]).
///
/// The box reads [style] as [BrutalTextField] does, then
/// [BrutalThemeData.textFieldStyle]; the list reads
/// [BrutalThemeData.menuStyle], as every menu does.
///
/// ```dart
/// BrutalCombobox<String>(labelText: 'Venue', options: venues, displayStringForOption: (v) => v, value: venue, onSelected: (v) => setState(() => venue = v))
/// ```
class BrutalCombobox<T extends Object> extends StatelessWidget {
  /// A combobox over [options].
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

  /// What may be chosen, when there is no [search].
  final Iterable<T> options;

  /// Finds the options for the text typed, in place of filtering
  /// [options]: a future for a search that takes time, which may fail.
  final RawOptionSearch<T>? search;

  /// How long typing rests before [search] runs; null runs it at every
  /// letter.
  final Duration? debounceDuration;

  /// Each option's words.
  final String Function(T option) displayStringForOption;

  /// Whether an option may be taken; a disabled option stands grey in the
  /// list, the keys pass it by and neither a press nor Enter takes it.
  final bool Function(T option)? isOptionEnabled;

  /// The option chosen.
  final T? value;

  /// Called with the option taken.
  final ValueChanged<T>? onSelected;

  /// The text over the box.
  final String? labelText;

  /// The grey words in the empty box.
  final String? hintText;

  /// Help under the box.
  final String? helperText;

  /// What is wrong, under the box in red.
  final String? errorText;

  /// The label as a widget, over [labelText]; a [Text] reads as its text.
  final Widget? label;

  /// The hint as a widget, over [hintText].
  final Widget? hint;

  /// The help as a widget, over [helperText].
  final Widget? helper;

  /// The error as a widget, over [errorText]; it marks the box as an error.
  final Widget? error;

  /// What the list says when nothing matches; null says the reader's word
  /// ([RawWidgetsLocalizations.noResultsLabel], "No results").
  final String? emptyText;

  /// Whether only an option may stand in the box.
  final bool requireSelection;

  /// Whether it takes input.
  final bool enabled;

  /// The box's style, over [BrutalThemeData.textFieldStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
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
        checked: states.contains(WidgetState.selected),
      ),
      surfaceBuilder: (context, list) =>
          _suggestions(context, list, field: key),
      emptyBuilder: (context) => _nothing(
        context,
        emptyText ?? RawWidgetsLocalizations.of(context).noResultsLabel,
      ),
      loadingBuilder: _searching,
      errorBuilder: _failed,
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

/// Values as tags in one box, with a field after them that suggests from
/// [options] (and, given [onCreate], makes a new value of its text on
/// Enter or a comma). Each tag is a ruled cell with a cross that removes
/// it; Backspace in the empty field takes the last.
///
/// With [search] the suggestions come from a search that may take time and
/// fail, as [BrutalCombobox]'s: "Loading" while it runs, a failure with
/// "Try again" when it fails.
///
/// The box reads [style]'s `fill`, `edge`, `foreground` (the field's words)
/// and `textStyle` in its states, then [BrutalThemeData.textFieldStyle]'s;
/// the suggestions read [BrutalThemeData.menuStyle]. The tags stay paper
/// cells, text colour while focused.
///
/// ```dart
/// BrutalTagInput<String>(labelText: 'Kinds of night', values: kinds, options: allKinds, displayStringForOption: (k) => k, onChanged: (next) => setState(() => kinds = next))
/// ```
class BrutalTagInput<T extends Object> extends StatefulWidget {
  /// Tags over [values].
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

  /// Whether an option may be taken; a disabled option stands grey among the
  /// suggestions, the keys pass it by and neither a press nor Enter takes it.
  final bool Function(T option)? isOptionEnabled;

  /// The values chosen, as tags.
  final List<T> values;

  /// Called with the new list.
  final ValueChanged<List<T>> onChanged;

  /// What the field suggests, when there is no [search].
  final Iterable<T> options;

  /// Finds the suggestions for the text typed, in place of filtering
  /// [options]: a future for a search that takes time, which may fail.
  final RawOptionSearch<T>? search;

  /// How long typing rests before [search] runs; null runs it at every
  /// letter.
  final Duration? debounceDuration;

  /// Each value's words.
  final String Function(T value) displayStringForOption;

  /// Makes a value of words that match no option; null: only options.
  final T? Function(String text)? onCreate;

  /// The text over the box.
  final String? labelText;

  /// The grey words in the empty field.
  final String? hintText;

  /// Help under the box.
  final String? helperText;

  /// What is wrong, under the box in red.
  final String? errorText;

  /// The most tags it holds.
  final int? maxTags;

  /// Whether it takes input.
  final bool enabled;

  /// The box's style, over [BrutalThemeData.textFieldStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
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
                  // The first line of tags stands as far under the box's rule
                  // as from its sides: the look's tight spacing here and the
                  // same again in each tag's slot.
                  padding:
                      layered.padding(Directionality.of(context)) ??
                      const EdgeInsetsDirectional.only(
                        start: BrutalSpacing.small,
                        top: BrutalSpacing.tight,
                        end: BrutalSpacing.small,
                      ),
                  // A chip group: each tag's target takes the room between the
                  // faces, so the tags' runs stand the look's spacing apart.
                  child: RawChipGroup(
                    spacing: BrutalSpacing.small,
                    // Where the entry takes a line of its own under the tags,
                    // the room between gives its node the look's tap floor
                    // where the line and the rule under it come to less.
                    runSpacing: math.max(
                      0.0,
                      RawTapTargets.of(context).sizeOn().height -
                          (theme.controlHeight - theme.borderWidth),
                    ),
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ...tags,
                      ConstrainedBox(
                        constraints: const BoxConstraints(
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
            checked: states.contains(WidgetState.selected),
          ),
          surfaceBuilder: (context, list) =>
              _suggestions(context, list, field: _box),
          loadingBuilder: _searching,
          errorBuilder: _failed,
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

  // The face's height, and the cross's cell.
  static const double _face = 28;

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
    // The face is 28 tall inside its rules. It stands in a slot that keeps
    // the look's tight spacing above and below it (so a line of tags never
    // sits on the box's rule, nor on the line before), or the tap floor where
    // that is taller; a chip group lets the slot reach into the room between
    // its runs. The cross's target is the floor's square at the chip's end,
    // over its cell and the label's end, reaching above and below the face.
    final floor = RawTapTargets.of(context).sizeOn();
    final style = theme.textTheme.label.copyWith(
      fontSize: 14,
      height: 20 / 14,
      color: words,
    );
    // The face grows with its words.
    final face = RawControlBox.grownHeight(context, _face, style);
    final outer = face + 2 * theme.borderWidth;
    final slot = math.max(floor.height, outer + 2 * BrutalSpacing.tight);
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
                    width: _face,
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
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: SizedBox.square(
                          dimension: _face,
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
                    )
                  : const SizedBox.expand(),
            ),
          ),
        ],
      ),
    );
  }
}

/// A tag's target: its surface laid out [minSize] at least, as a
/// [RawTapTargetPadding] stands it, so a [RawChipGroup] sees the surface inside it.
/// A press in the space above or below the surface goes to the point of the surface
/// straight across from it (over the cross, the cross), not to the surface's
/// centre (the tag's words, which take no press); the surface's own semantics,
/// its text and its cross's button, stay two nodes.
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

/// A label, help and an error round any [child] that is not a field of the
/// look's own (a segmented choice, a group of radios, a slider): the label
/// 8 px over it, the help or the error 8 px under it. A screen reader hears
/// the label as the control's name and the help or the error with it. A
/// child of one control (a slider, a switch) is one node named by the label;
/// a child of several (a stepper's buttons and number, segments, chips,
/// radios) keeps each control's own node, so a tap through the semantics
/// tree reaches the one under it, and the label names them as a group.
///
/// A layout with no surface of its own: its label reads
/// [BrutalThemeData.fieldLabelStyle] and its message
/// [BrutalThemeData.fieldMessageStyle].
///
/// ```dart
/// BrutalFormField(labelText: 'Seats', helperText: 'Standing has no seat number', child: BrutalSegmentedButton<String>(segments: const [BrutalSegment(value: 'stalls', label: Text('Stalls')), BrutalSegment(value: 'standing', label: Text('Standing'))], value: area, onChanged: (value) => setState(() => area = value)))
/// ```
class BrutalFormField extends StatelessWidget {
  /// [child] with its label, help and error.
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

  /// The control.
  final Widget child;

  /// The label over it.
  final String? labelText;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it in red; null when nothing.
  final String? errorText;

  /// The label as a widget, over [labelText]; a [Text] reads as its text.
  final Widget? label;

  /// The help as a widget, over [helperText].
  final Widget? helper;

  /// The error as a widget, over [errorText]; it marks the box as an error.
  final Widget? error;

  /// Whether it must be answered: the label says so.
  final bool required;

  /// Whether the control is on; off, the label is grey.
  final bool enabled;

  /// Whether the label, help and error join the control's own node: true
  /// always (one node for the whole child), false never (the label names
  /// the child as a group), null (the default) as the child's controls say:
  /// one control joins, several keep their own nodes.
  final bool? mergeSemantics;

  /// Its label's style, over [BrutalThemeData.formFieldStyle] (then
  /// [BrutalThemeData.fieldLabelStyle]): `foreground`, `padding` and
  /// `textStyle`.
  ///
  /// Reads only `foreground`, `padding` and `textStyle`.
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
    return RawInputDecorator(
      labelText: labelText ?? brutalTextOf(label),
      helperText: helperText ?? brutalTextOf(helper),
      errorText:
          errorText ?? (error == null ? null : brutalTextOf(error) ?? ''),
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
          ExcludeSemantics(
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
