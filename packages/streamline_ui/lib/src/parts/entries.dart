import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons.dart';
import '../material/metal.dart';
import '../material/paint.dart';
import '../material/part.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'menus.dart';
import 'rim_scroll.dart';

/// Builds [builder] with whether focus is anywhere inside it, and the
/// keyboard (or the caret, with [typing]) is what put it there.
class FocusWithin extends StatefulWidget {
  /// Builds [builder] with focus within it.
  const FocusWithin({super.key, required this.builder, this.typing = false});

  /// Builds the child with whether the keyboard put focus within it.
  final Widget Function(BuildContext context, bool focused) builder;

  /// Whether focus a caret brought counts too.
  final bool typing;

  @override
  State<FocusWithin> createState() => _FocusWithinState();
}

class _FocusWithinState extends State<FocusWithin> {
  bool _has = false;
  bool _keys =
      FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addHighlightModeListener(_mode);
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_mode);
    super.dispose();
  }

  void _mode(FocusHighlightMode mode) {
    final keys = mode == FocusHighlightMode.traditional;
    if (keys != _keys) setState(() => _keys = keys);
  }

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onFocusChange: (has) => setState(() => _has = has),
    child: widget.builder(context, _has && (_keys || widget.typing)),
  );
}

/// A field's window round [child]: the dial behind glass in a chrome
/// bezel (or a seat), lit from below while anything in it has focus, a red
/// jewel at its end for an error.
class FieldWindow extends StatelessWidget {
  /// A window round [child].
  const FieldWindow({
    required this.kind,
    super.key,
    required this.child,
    required this.enabled,
    required this.error,
    this.onTap,
  });

  /// The kind of part it is drawn for, whose choice to sit in a seat it
  /// follows ([StreamlineMerges.byKind]).
  final Type kind;

  /// What the window holds.
  final Widget child;

  /// Called on a press on the window beside, above or below its line: the
  /// field takes focus, as a press on its words would give it.
  final VoidCallback? onTap;

  /// Whether the field takes input.
  final bool enabled;

  /// Whether it shows an error.
  final bool error;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final seated = streamlineSeated(context, kind);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final radius = m.theme.shapes.field;
    return FocusWithin(
      typing: true,
      builder: (context, focused) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: fieldHeight),
        child: _pressable(
          MetalPart(
            states: {
              if (focused) WidgetState.focused,
              if (!enabled) WidgetState.disabled,
              if (error) WidgetState.error,
            },
            paint: (c, s, v) => m.window(
              c,
              rr(Offset.zero & s, radius),
              v,
              seated,
              error: error,
              rtl: rtl,
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  // A press anywhere on the window puts the caret in its line: the text
  // cursor shows all over it, the hand over its keys. Round the [window], not
  // in it: a part lets a press through to what lies under it, and a tag
  // input would hand its line the press a second time.
  Widget _pressable(Widget window) => onTap == null
      ? window
      : MouseRegion(
          cursor: enabled ? SystemMouseCursors.text : MouseCursor.defer,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: enabled ? onTap : null,
            child: window,
          ),
        );
}

/// A bare line of text for a window: no frame of its own.
class FieldPane extends StatelessWidget {
  /// A line of text edited through [controller].
  const FieldPane({
    super.key,
    required this.controller,
    required this.focusNode,
    this.hintText,
    this.enabled = true,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
    this.onEditingComplete,
    this.onSubmitted,
    this.style,
    this.air = fieldAir,
  });

  /// Holds its words.
  final TextEditingController controller;

  /// Its focus node.
  final FocusNode focusNode;

  /// A hint while it is empty.
  final String? hintText;

  /// Whether it takes input.
  final bool enabled;

  /// The keyboard it asks for.
  final TextInputType keyboardType;

  /// What it lets through.
  final List<TextInputFormatter>? inputFormatters;

  /// Called when editing ends with the action key.
  final VoidCallback? onEditingComplete;

  /// Called on Enter.
  final ValueChanged<String>? onSubmitted;

  /// Its words' style; the field's body style when null.
  final TextStyle? style;

  /// The room over and under the line: a tap there reaches it too.
  final double air;

  @override
  Widget build(BuildContext context) {
    final theme = StreamlineTheme.of(context);
    final c = theme.colors;
    final shown =
        style ?? theme.textTheme.body.copyWith(fontSize: 16, color: c.ink);
    return RawTextField(
      controller: controller,
      focusNode: focusNode,
      hintText: hintText,
      enabled: enabled,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      onEditingComplete: onEditingComplete,
      onSubmitted: onSubmitted,
      style: shown,
      cursorColor: c.accent,
      cursorErrorColor: c.error,
      selectionColor: c.lamp.withValues(alpha: 0.4),
      builder: (context, field) => Padding(
        padding: EdgeInsets.symmetric(vertical: air),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          child: FieldList.say(
            context,
            RawTextFieldHint(
              field: field,
              hint: Text(
                field.hintText ?? '',
                style: TextStyle(color: c.inkSoft),
                strutStyle: StrutStyle.fromTextStyle(
                  shown,
                  forceStrutHeight: true,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A small catalin key seated in a field's window: clear, reveal, step. It
/// travels into its seat when pressed; held ([selected]) it stays in.
///
/// ```dart
/// StreamlineTextField(
///   label: 'Code',
///   trailing: StreamlineFieldButton(
///     icon: const StreamlineIcon(StreamlineIcons.copy),
///     semanticLabel: 'Copy',
///     onPressed: copy,
///   ),
/// )
/// ```
///
/// {@category Inputs}
class StreamlineFieldButton extends StatelessWidget {
  /// A key showing [icon].
  const StreamlineFieldButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.selected,
  });

  /// Its icon, usually a [StreamlineIcon].
  final Widget icon;

  /// What a screen reader says.
  final String semanticLabel;

  /// What it does; null turns it off.
  final VoidCallback? onPressed;

  /// Whether it is held in, for a key that toggles; null for one that
  /// doesn't.
  final bool? selected;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    semanticLabel: semanticLabel,
    semanticSelected: selected,
    selected: selected ?? false,
    minimumSize: const Size.square(40),
    builder: (context, states, _) {
      final m = Metal.of(context);
      final held = selected ?? false;
      return SizedBox.square(
        dimension: 34,
        child: MetalPart(
          states: states,
          on: held ? 1 : 0,
          onCurve: Curves.easeOutCubic,
          // A catalin key seated in the window, as the step keys are;
          // held in while [selected].
          paint: (c, s, v) => m.catalin(
            c,
            m.frame(c, stadium(Offset.zero & s), 2.6, true, focus: v.focus),
            m.colors.neutral,
            v,
            latch: v.on,
          ),
          travel: (v) => 1.4 * v.press + 1.2 * v.on,
          child: Center(
            child: KeyIcon(
              size: 17,
              most: 22,
              color: m.colors.onNeutral,
              child: icon,
            ),
          ),
        ),
      );
    },
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'held in'));
  }
}

/// A field for a search: a window with a lens engraved at its start and a
/// key that clears it once it holds words. Enter runs [onSubmitted].
///
/// ```dart
/// StreamlineSearchField(
///   hintText: 'Stations',
///   onChanged: (words) => setState(() => query = words),
/// )
/// ```
///
/// {@category Inputs}
class StreamlineSearchField extends StatefulWidget {
  /// A search field.
  const StreamlineSearchField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.hintText,
    this.semanticLabel,
    this.onChanged,
    this.onEditingComplete,
    this.onSubmitted,
    this.enabled = true,
    this.autofocus = false,
  });

  /// Holds its words; one of its own when null.
  final TextEditingController? controller;

  /// Its focus node.
  final FocusNode? focusNode;

  /// A label above it.
  final String? label;

  /// A hint while it is empty.
  final String? hintText;

  /// What a screen reader calls it: [label] when null, and the app
  /// language's word for search with no label either.
  final String? semanticLabel;

  /// Called as the words change.
  final ValueChanged<String>? onChanged;

  /// Called on Enter, before [onSubmitted]; given, the field keeps the focus.
  final VoidCallback? onEditingComplete;

  /// Called on Enter.
  final ValueChanged<String>? onSubmitted;

  /// Whether it takes words.
  final bool enabled;

  /// Whether it takes focus when it first shows.
  final bool autofocus;

  @override
  State<StreamlineSearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<StreamlineSearchField> {
  TextEditingController? _own;
  TextEditingController get _controller =>
      widget.controller ?? (_own ??= TextEditingController());
  bool _empty = true;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_changed);
    _empty = _controller.text.isEmpty;
  }

  @override
  void didUpdateWidget(StreamlineSearchField old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      (old.controller ?? _own)?.removeListener(_changed);
      _controller.addListener(_changed);
      _empty = _controller.text.isEmpty;
    }
  }

  void _changed() {
    final empty = _controller.text.isEmpty;
    if (empty != _empty) setState(() => _empty = empty);
  }

  @override
  void dispose() {
    _controller.removeListener(_changed);
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final name =
        widget.semanticLabel ??
        (widget.label == null ? words.searchFieldLabel : null);
    return StreamlineTextField(
      controller: _controller,
      focusNode: widget.focusNode,
      label: widget.label,
      semanticLabel: name,
      hintText: widget.hintText,
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      textInputAction: TextInputAction.search,
      onChanged: widget.onChanged,
      onEditingComplete: widget.onEditingComplete,
      onSubmitted: widget.onSubmitted,
      leading: const StreamlineIcon(StreamlineIcons.search),
      trailing: _empty || !widget.enabled
          ? null
          : StreamlineFieldButton(
              icon: const StreamlineIcon(StreamlineIcons.clear),
              semanticLabel: words.clearButtonTooltip,
              onPressed: () {
                _controller.clear();
                widget.onChanged?.call('');
              },
            ),
    );
  }
}

/// A field for a password: its letters hidden, with an eye key that shows
/// them while it is held in. They hide again when the field loses focus,
/// unless [hideOnBlur] is false.
///
/// ```dart
/// StreamlinePasswordField(
///   label: 'Password',
///   onChanged: (p) => password = p,
/// )
/// ```
///
/// {@category Inputs}
class StreamlinePasswordField extends StatefulWidget {
  /// A password field.
  const StreamlinePasswordField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.autofocus = false,
    this.hideOnBlur = true,
    this.textInputAction,
    this.autofillHints = const [AutofillHints.password],
  });

  /// Holds the password.
  final TextEditingController? controller;

  /// Its focus node.
  final FocusNode? focusNode;

  /// A label above it.
  final String? label;

  /// A hint while it is empty.
  final String? hintText;

  /// A note below it.
  final String? helperText;

  /// An error below it, in place of the note.
  final String? errorText;

  /// Called as it changes.
  final ValueChanged<String>? onChanged;

  /// Called on Enter.
  final ValueChanged<String>? onSubmitted;

  /// Whether it takes input.
  final bool enabled;

  /// Whether it takes focus when it first shows.
  final bool autofocus;

  /// Whether the letters hide again when the field loses focus.
  final bool hideOnBlur;

  /// The keyboard's action key.
  final TextInputAction? textInputAction;

  /// What a password manager may fill it with.
  final Iterable<String> autofillHints;

  @override
  State<StreamlinePasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<StreamlinePasswordField> {
  FocusNode? _own;
  FocusNode get _focus => widget.focusNode ?? (_own ??= FocusNode());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RawPasswordReveal(
    focusNode: _focus,
    hideOnBlur: widget.hideOnBlur,
    builder: (context, password) => StreamlineTextField(
      controller: widget.controller,
      focusNode: _focus,
      label: widget.label,
      hintText: widget.hintText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      obscureText: password.obscured,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: widget.textInputAction,
      autofillHints: widget.autofillHints,
      trailing: StreamlineFieldButton(
        icon: StreamlineIcon(
          password.obscured ? StreamlineIcons.reveal : StreamlineIcons.conceal,
        ),
        semanticLabel: password.toggleLabel,
        selected: !password.obscured,
        onPressed: widget.enabled ? password.toggle : null,
      ),
    ),
  );
}

/// A number field: figures in a window, with two small catalin keys at its
/// end that step the value down and up. Arrow keys step it too, Page Up and
/// Page Down by [pageStep]; typing a number past [min] or [max] holds it
/// there.
///
/// ```dart
/// StreamlineNumberField(
///   label: 'Travellers',
///   value: travellers,
///   min: 1,
///   max: 9,
///   onChanged: (v) => setState(() => travellers = v),
/// )
/// ```
///
/// {@category Inputs}
class StreamlineNumberField extends StatelessWidget {
  /// A number field showing [value].
  const StreamlineNumberField({
    super.key,
    required this.value,
    required this.onChanged,
    this.min,
    this.max,
    this.step = 1,
    this.pageStep,
    this.fractionDigits,
    this.controller,
    this.focusNode,
    this.autofocus = false,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.semanticFormatterCallback,
  });

  /// The value, or null for none.
  final double? value;

  /// Called with the new value; null turns the field off.
  final ValueChanged<double?>? onChanged;

  /// The least it takes.
  final double? min;

  /// The most it takes.
  final double? max;

  /// What a key or an arrow steps it by.
  final double step;

  /// What Page Up and Page Down step it by.
  final double? pageStep;

  /// The figures after the point it shows; as [step] needs when null.
  final int? fractionDigits;

  /// Holds its words.
  final TextEditingController? controller;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Whether it takes focus when it first shows.
  final bool autofocus;

  /// A label above it.
  final String? label;

  /// A hint while it is empty.
  final String? hintText;

  /// A note below it.
  final String? helperText;

  /// An error below it, in place of the note.
  final String? errorText;

  /// What a screen reader calls it; [label] when null.
  final String? semanticLabel;

  /// How a screen reader says the value.
  final String Function(double value)? semanticFormatterCallback;

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;
    final error = errorText != null;
    // The line's node, for a press on the window round it.
    FocusNode? line;
    return FieldFrame(
      label: label,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      focusNode: focusNode,
      window: RawNumberField(
        value: value,
        onChanged: onChanged,
        min: min,
        max: max,
        step: step,
        pageStep: pageStep,
        fractionDigits: fractionDigits,
        controller: controller,
        focusNode: focusNode,
        autofocus: autofocus,
        semanticLabel: semanticLabel ?? label,
        semanticFormatterCallback: semanticFormatterCallback,
        fieldBuilder: (context, field) {
          final theme = StreamlineTheme.of(context);
          line = field.focusNode;
          return FieldPane(
            controller: field.controller,
            focusNode: field.focusNode,
            keyboardType: field.keyboardType,
            inputFormatters: field.inputFormatters,
            onEditingComplete: field.onEditingComplete,
            hintText: hintText,
            enabled: enabled,
            style: theme.textTheme.body.copyWith(
              fontSize: 16,
              color: theme.colors.ink,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          );
        },
        buttonBuilder: (context, button) =>
            _StepKey(states: button.states, up: button.isIncrement),
        layoutBuilder: (context, field, decrement, increment) => FieldWindow(
          kind: StreamlineNumberField,
          enabled: enabled,
          error: error,
          onTap: () => line?.requestFocus(),
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: 18,
              end: windowKeyEnd(error: error),
            ),
            child: Row(
              children: [
                Expanded(child: field),
                const Gap(8),
                decrement,
                const Gap(5),
                increment,
              ],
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
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min))
      ..add(DoubleProperty('max', max))
      ..add(DoubleProperty('step', step));
  }
}

/// A step key of a number field: a small catalin key seated in the window.
class _StepKey extends StatelessWidget {
  const _StepKey({required this.states, required this.up});

  final Set<WidgetState> states;
  final bool up;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final c = m.colors;
    return SizedBox(
      width: 38,
      height: 34,
      child: MetalPart(
        states: states,
        paint: (cv, s, v) {
          final face = m.frame(
            cv,
            stadium(Offset.zero & s),
            2.6,
            true,
            focus: v.focus,
          );
          m.catalin(cv, face, c.neutral, v);
        },
        travel: (v) => 1.4 * v.press,
        child: Center(
          child: KeyIcon(
            size: 16,
            most: 22,
            color: c.onNeutral,
            child: StreamlineIcon(
              up ? StreamlineIcons.plus : StreamlineIcons.minus,
            ),
          ),
        ),
      ),
    );
  }
}

/// A field for a one-time code: a row of small windows, one figure in
/// each, filled as the code is typed or pasted. [onCompleted] runs once
/// every window holds a figure.
///
/// ```dart
/// StreamlineOtpField(
///   label: 'Code from the text message',
///   onCompleted: verify,
/// )
/// ```
///
/// {@category Inputs}
class StreamlineOtpField extends StatelessWidget {
  /// A code field of [length] windows.
  const StreamlineOtpField({
    super.key,
    this.length = 6,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.onCompleted,
    this.label,
    this.helperText,
    this.errorText,
    this.obscureText = false,
    this.enabled = true,
    this.autofocus = false,
    this.semanticLabel,
  });

  /// How many figures the code has.
  final int length;

  /// Holds the code.
  final RawOtpController? controller;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Called as the code changes.
  final ValueChanged<String>? onChanged;

  /// Called with the whole code.
  final ValueChanged<String>? onCompleted;

  /// A label above it.
  final String? label;

  /// A note below it.
  final String? helperText;

  /// An error below it, in place of the note.
  final String? errorText;

  /// Whether the figures show as dots.
  final bool obscureText;

  /// Whether it takes input.
  final bool enabled;

  /// Whether it takes focus when it first shows.
  final bool autofocus;

  /// What a screen reader calls it; [label] when null.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final c = theme.colors;
    final error = errorText != null;
    final scaler = MediaQuery.textScalerOf(context);
    final tall = math.max(54.0, scaler.scale(22) + 26);
    final style = theme.textTheme.title.copyWith(
      color: enabled ? c.ink : c.inkSoft,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return FieldFrame(
      label: label,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      focusNode: focusNode,
      group: true,
      window: LayoutBuilder(
        builder: (context, box) {
          // The windows narrow to fit, never past a figure's room.
          final room = box.maxWidth - 6 * (length - 1);
          final cell = math.max(
            scaler.scale(22) * 0.9,
            math.min(math.max(44.0, scaler.scale(20) + 22), room / length),
          );
          final seated = streamlineSeated(context, StreamlineOtpField);
          // The field's text input lies over its windows: the window under
          // the mouse catches the reflection.
          return PartHover(
            spread: false,
            child: RawOtpField(
              length: length,
              controller: controller,
              focusNode: focusNode,
              onChanged: onChanged,
              onCompleted: onCompleted,
              enabled: enabled,
              isError: error,
              obscureText: obscureText,
              autofocus: autofocus,
              semanticLabel: semanticLabel ?? label,
              textDirection: TextDirection.ltr,
              layoutBuilder: (context, slots) => Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: slots,
              ),
              slotBuilder: (context, slot) => SizedBox(
                width: cell,
                height: tall,
                child: MetalPart(
                  states: {
                    if (slot.active && slot.focused) WidgetState.focused,
                    if (slot.hovered) WidgetState.hovered,
                    if (!slot.enabled) WidgetState.disabled,
                    if (slot.isError) WidgetState.error,
                  },
                  paint: (cv, s, v) => m.window(
                    cv,
                    rr(Offset.zero & s, math.min(12, s.width / 3)),
                    v,
                    seated,
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Text(
                        slot.obscured && slot.filled ? '•' : slot.character,
                        style: style,
                      ),
                      if (slot.active && slot.focused && !slot.filled)
                        Container(
                          width: 2,
                          height: tall * 0.4,
                          color: c.accent,
                        ),
                    ],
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
      ..add(IntProperty('length', length))
      ..add(FlagProperty('obscureText', value: obscureText, ifTrue: 'hidden'));
  }
}

/// A field that suggests as it is typed in: a window, and below it a menu
/// plate of the [options] that match. Arrows walk the rows; Enter takes
/// one. The key at the window's end, a select's, opens the list and shuts
/// it. With [requireSelection], words that match no option are not kept.
///
/// ```dart
/// StreamlineCombobox<String>(
///   label: 'Station',
///   options: stations,
///   displayStringForOption: (s) => s,
///   onSelected: (s) => setState(() => station = s),
/// )
/// ```
///
/// {@category Inputs}
class StreamlineCombobox<T extends Object> extends StatelessWidget {
  /// A combobox over [options].
  const StreamlineCombobox({
    super.key,
    required this.options,
    required this.displayStringForOption,
    required this.onSelected,
    this.value,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.enabled = true,
    this.requireSelection = false,
    this.isOptionEnabled,
    this.controller,
    this.focusNode,
  });

  /// What it suggests.
  final Iterable<T> options;

  /// An option's words.
  final String Function(T option) displayStringForOption;

  /// Called with the option taken.
  final ValueChanged<T>? onSelected;

  /// The option taken, if any.
  final T? value;

  /// A label above it.
  final String? label;

  /// A hint while it is empty.
  final String? hintText;

  /// A note below it.
  final String? helperText;

  /// An error below it, in place of the note.
  final String? errorText;

  /// Whether it takes input.
  final bool enabled;

  /// Whether only an option may be kept.
  final bool requireSelection;

  /// Whether an option may be taken; all may when null.
  final bool Function(T option)? isOptionEnabled;

  /// Holds its words.
  final TextEditingController? controller;

  /// Its focus node.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final theme = StreamlineTheme.of(context);
    final c = theme.colors;
    return RawCombobox<T>(
      options: options,
      value: value,
      onSelected: onSelected,
      displayStringForOption: displayStringForOption,
      requireSelection: requireSelection,
      isOptionEnabled: isOptionEnabled,
      controller: controller,
      focusNode: focusNode,
      semanticLabel: label,
      fieldBuilder: (context, field) => FieldList(
        open: field.isOpen,
        child: StreamlineTextField(
          controller: field.controller,
          focusNode: field.focusNode,
          label: label,
          hintText: hintText,
          helperText: helperText,
          errorText: errorText,
          enabled: enabled,
          onEditingComplete: field.submit,
          trailing: ListKey(field: field, enabled: enabled),
        ),
      ),
      optionBuilder: (context, option, states) => StreamlineMenuItem(
        label: displayStringForOption(option),
        states: states,
        highlighted:
            states.contains(WidgetState.focused) ||
            states.contains(WidgetState.hovered),
        chosen: option == value,
      ),
      surfaceBuilder: (context, list) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: StreamlineMenuSurface(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: RimScroll(
              clip: false,
              rowExtent: menuRowHeight,
              child: list,
            ),
          ),
        ),
      ),
      emptyBuilder: (context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Text(
          RawWidgetsLocalizations.of(context).noResultsLabel,
          style: theme.textTheme.small.copyWith(color: c.inkSoft),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(
        FlagProperty(
          'requireSelection',
          value: requireSelection,
          ifTrue: 'options only',
        ),
      );
  }
}

/// A line of text with fixed nameplates in one window: a currency before
/// it, a unit after it, a key at its end. The plates are plain chrome,
/// screwed to the dial, with their words engraved: they never travel. A
/// press anywhere on the window puts the caret in the line.
///
/// ```dart
/// StreamlineInputGroup(
///   label: 'Fare',
///   prefix: '€',
///   suffix: 'per seat',
///   keyboardType: const TextInputType.numberWithOptions(decimal: true),
/// )
/// ```
///
/// {@category Inputs}
class StreamlineInputGroup extends StatefulWidget {
  /// A line of text with [prefix] and [suffix] plates.
  const StreamlineInputGroup({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.prefix,
    this.suffix,
    this.trailing,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
    this.enabled = true,
  });

  /// Holds its words; one of its own when null.
  final TextEditingController? controller;

  /// Its focus; one of its own when null.
  final FocusNode? focusNode;

  /// The engraved label above it.
  final String? label;

  /// A hint while it is empty.
  final String? hintText;

  /// Help below it.
  final String? helperText;

  /// What is wrong, below it in the error ink, with the red jewel lit.
  final String? errorText;

  /// What a screen reader calls it, when it has no [label].
  final String? semanticLabel;

  /// The plate before the line: a currency, a scheme.
  final String? prefix;

  /// The plate after the line: a unit, a domain.
  final String? suffix;

  /// A key at the window's end, such as a [StreamlineFieldButton].
  final Widget? trailing;

  /// Called as its words change.
  final ValueChanged<String>? onChanged;

  /// Called on Enter.
  final ValueChanged<String>? onSubmitted;

  /// The keyboard it asks for.
  final TextInputType keyboardType;

  /// What it lets through.
  final List<TextInputFormatter>? inputFormatters;

  /// Whether it takes input.
  final bool enabled;

  @override
  State<StreamlineInputGroup> createState() => _InputGroupState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('prefix', prefix, defaultValue: null))
      ..add(StringProperty('suffix', suffix, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

class _InputGroupState extends State<StreamlineInputGroup> {
  TextEditingController? _ownController;
  FocusNode? _ownNode;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());
  FocusNode get _node =>
      widget.focusNode ??
      (_ownNode ??= FocusNode(debugLabel: 'StreamlineInputGroup'));

  @override
  void initState() {
    super.initState();
    _controller.addListener(_changed);
  }

  @override
  void didUpdateWidget(StreamlineInputGroup old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      (old.controller ?? _ownController)?.removeListener(_changed);
      _controller.addListener(_changed);
    }
  }

  String? _last;

  void _changed() {
    final text = _controller.text;
    if (text == _last) return;
    _last = text;
    widget.onChanged?.call(text);
  }

  @override
  void dispose() {
    _controller.removeListener(_changed);
    _ownController?.dispose();
    _ownNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final w = widget;
    final error = w.errorText != null;
    final seated = streamlineSeated(context, StreamlineInputGroup);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return FieldFrame(
      label: w.label,
      helperText: w.helperText,
      errorText: w.errorText,
      enabled: w.enabled,
      focusNode: _node,
      window: RawInputGroup(
        focusNode: _node,
        enabled: w.enabled,
        isError: error,
        builder: (context, states, child) => ConstrainedBox(
          constraints: const BoxConstraints(minHeight: fieldHeight),
          child: MetalPart(
            states: states,
            paint: (cv, s, v) => m.window(
              cv,
              rr(Offset.zero & s, m.theme.shapes.field),
              v,
              seated,
              error: error,
              rtl: rtl,
            ),
            child: child,
          ),
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            w.prefix == null ? 18 : 9,
            0,
            switch (w.trailing) {
              StreamlineFieldButton() => fieldKeyEnd(error: error),
              null => error ? Metal.windowJewelRoom + 4 : 9,
              _ => windowKeyEnd(error: error),
            },
            0,
          ),
          child: Row(
            children: [
              if (w.prefix case final p?) ...[
                _Nameplate(p, enabled: w.enabled),
                const Gap(10),
              ],
              Expanded(
                child: Semantics(
                  label: w.label == null ? w.semanticLabel : null,
                  child: FieldPane(
                    controller: _controller,
                    focusNode: _node,
                    hintText: w.hintText,
                    enabled: w.enabled,
                    keyboardType: w.keyboardType,
                    inputFormatters: w.inputFormatters,
                    onSubmitted: w.onSubmitted,
                  ),
                ),
              ),
              if (w.suffix case final s?) ...[
                const Gap(10),
                _Nameplate(s, enabled: w.enabled),
              ],
              if (w.trailing case final t?) ...[const Gap(6), t],
              if (w.suffix == null && w.trailing == null) const Gap(9),
            ],
          ),
        ),
      ),
    );
  }
}

/// A fixed chrome plate screwed to a window's dial, its words engraved.
class _Nameplate extends StatelessWidget {
  const _Nameplate(this.words, {required this.enabled});

  final String words;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    return InkPaint(
      painter: _NameplatePainter(m),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: 30,
          minHeight: math.max(30, scaler.scale(13) + 14),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9),
          child: Center(
            widthFactor: 1,
            child: Text(
              words,
              maxLines: 1,
              style: m
                  .engraved(size: 13)
                  .copyWith(
                    letterSpacing: 0.3,
                    color: enabled ? null : m.colors.inkSoft,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NameplatePainter extends CustomPainter {
  _NameplatePainter(this.m);

  final Metal m;

  @override
  void paint(Canvas c, Size s) {
    final r = rr(Offset.zero & s, 6);
    c
      ..rrect(r, m.platePaint(r.outerRect))
      ..rrect(r.deflate(0.5), Ink(const Color(0x59000000)), stroke: 1);
    m.glint(c, r, inset: 1.6, length: math.min(s.width * 0.3, 18.0));
  }

  @override
  bool shouldRepaint(_NameplatePainter old) => old.m != m;
}
