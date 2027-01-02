import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../icons.dart';
import '../material/metal.dart';
import '../material/paint.dart';
import '../material/part.dart';
import '../theme/theme.dart';
import '../theme/style.dart';
import 'button.dart';
import 'common.dart';
import 'field.dart';
import 'field_rows.dart';
import 'in_field.dart';
import 'menus.dart';
import 'rim_scroll.dart';

/// Tells [builder] whether the focus is anywhere inside it and came by the
/// keyboard, or, with [typing], by a press into its text.
class FocusWithin extends StatefulWidget {
  /// Builds [builder] with the focus inside it.
  const FocusWithin({super.key, required this.builder, this.typing = false});

  /// Builds the child, with whether the focus inside it should show.
  final Widget Function(BuildContext context, bool focused) builder;

  /// Whether the focus also shows when a press into the text brought it.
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

/// The box of a field round [child]: glass over its background, in a chrome
/// edge or a recess. It is lit from below while anything in it has the focus,
/// and an error lights a red mark at its end.
class FieldWindow extends StatelessWidget {
  /// The box round [child].
  const FieldWindow({
    required this.kind,
    super.key,
    required this.child,
    required this.enabled,
    required this.error,
    this.onTap,
    this.height,
  });

  /// The least height; null uses a field's, with the theme's density.
  final double? height;

  /// The kind of component it is drawn for, which decides whether it stands in
  /// a recess ([StreamlineMerges.byKind]).
  final Type kind;

  /// The content.
  final Widget child;

  /// Called when the box is pressed beside its text, so that the field can take
  /// the focus.
  final VoidCallback? onTap;

  /// Whether it can be used.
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
        constraints: BoxConstraints(
          minHeight: height ?? m.theme.density.height(fieldHeight, least: 24),
        ),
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

/// One line to type in, for the box of a field. It has no edge of its own.
class FieldPane extends StatelessWidget {
  /// A line that edits the text of [controller].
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

  /// The text.
  final TextEditingController controller;

  /// The focus node.
  final FocusNode focusNode;

  /// Shown while it is empty.
  final String? hintText;

  /// Whether it can be used.
  final bool enabled;

  /// The keyboard to show.
  final TextInputType keyboardType;

  /// Formatters that change or limit what is typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Called when the action button of the keyboard is pressed.
  final VoidCallback? onEditingComplete;

  /// Called with Enter.
  final ValueChanged<String>? onSubmitted;

  /// The style of the text; null uses a field's.
  final TextStyle? style;

  /// The space above and below the text, which takes a press too.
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
        padding: EdgeInsets.symmetric(vertical: airOf(theme, air)),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          child: FieldList.say(
            context,
            RawCapCenter(
              child: RawTextFieldHint(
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
      ),
    );
  }
}

/// A small button inside a field, as to clear or copy its text. With [selected]
/// true it stays down.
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
  /// A button with [icon].
  const StreamlineFieldButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.selected,
  });

  /// The icon, usually a [StreamlineIcon].
  final Widget icon;

  /// The name for a screen reader.
  final String semanticLabel;

  /// Called when pressed; null disables the button.
  final VoidCallback? onPressed;

  /// Whether it is down, for a button that switches something on and off; null
  /// for any other.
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
            m.frame(c, m.key(Offset.zero & s), 2.6, true, focus: v.focus),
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

/// A field to search with. It has a search icon at the start and, once it has
/// text, a button that clears it. Enter calls [onSubmitted].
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
    this.style,
  });

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? label;

  /// Shown while it is empty.
  final String? hintText;

  /// The name for a screen reader. Null uses [label] or, without one, "Search"
  /// in the user's language.
  final String? semanticLabel;

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// Called with Enter, before [onSubmitted]. When given, the field keeps the
  /// focus.
  final VoidCallback? onEditingComplete;

  /// Called with Enter.
  final ValueChanged<String>? onSubmitted;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [StreamlineThemeData.textFieldStyle]. Uses the same as
  /// [StreamlineTextField.style].
  final StreamlineStyle? style;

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
    return RawEscapeClears(
      child: StreamlineTextField(
        style: widget.style,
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
      ),
    );
  }
}

/// A field for a password. Its text is hidden, and a button with an eye shows
/// it. It is hidden again when the field loses the focus, unless [hideOnBlur]
/// is false.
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
    this.style,
  });

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? label;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// Called with Enter.
  final ValueChanged<String>? onSubmitted;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Whether the text is hidden again when the field loses the focus.
  final bool hideOnBlur;

  /// The action button of the keyboard.
  final TextInputAction? textInputAction;

  /// What a password manager may fill in.
  final Iterable<String> autofillHints;

  /// Its style, over [StreamlineThemeData.textFieldStyle]. Uses the same as
  /// [StreamlineTextField.style].
  final StreamlineStyle? style;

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
      style: widget.style,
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

/// A field for a number, with two buttons that lower and raise it. The arrow
/// keys change it too, and Page Up and Page Down by [pageStep]. A number typed
/// below [min] or above [max] becomes [min] or [max].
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
  /// A number field with [value].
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
    this.style,
  });

  /// The number; null when it is empty.
  final double? value;

  /// Called with the new number, or with null when it is cleared; null disables
  /// the field.
  final ValueChanged<double?>? onChanged;

  /// The least number.
  final double? min;

  /// The largest number.
  final double? max;

  /// How much a button or an arrow key changes it.
  final double step;

  /// How much Page Up and Page Down change it.
  final double? pageStep;

  /// The number of decimals; null shows as many as [step] needs.
  final int? fractionDigits;

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The label above it.
  final String? label;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// The name for a screen reader; null uses [label].
  final String? semanticLabel;

  /// Writes the number for a screen reader.
  final String Function(double value)? semanticFormatterCallback;

  /// Its style, over [StreamlineThemeData.numberFieldStyle]. Uses
  /// `backgroundColor` for the field, `foregroundColor`, `textStyle`,
  /// `borderRadius`, `minimumSize` for the height, and its effects
  /// ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, StreamlineTheme.of(context).numberFieldStyle],
    _build,
    ground: DressedGround.window,
  );

  Widget _build(BuildContext context) {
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
          height: RawStyleOf([
            style,
            StreamlineTheme.of(context).numberFieldStyle,
          ], const {}).minimumSize?.height,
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
                AppContent.lit(child: decrement),
                const Gap(5),
                AppContent.lit(child: increment),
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

/// One of the two buttons that lower and raise the number.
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
            m.key(Offset.zero & s),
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

/// A field for a one-time code: a row of boxes, one for each digit, which fill
/// while the code is typed or pasted. [onCompleted] is called when all are
/// full.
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
  /// A field for a code of [length] digits.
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
    this.style,
  });

  /// The number of digits.
  final int length;

  /// The code; null creates a controller.
  final RawOtpController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Called when the code changes.
  final ValueChanged<String>? onChanged;

  /// Called with the complete code.
  final ValueChanged<String>? onCompleted;

  /// The label above it.
  final String? label;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// Whether the digits show as dots.
  final bool obscureText;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The name for a screen reader; null uses [label].
  final String? semanticLabel;

  /// Its style, over [StreamlineThemeData.otpFieldStyle]. Uses
  /// `backgroundColor` for the boxes, `foregroundColor`, `textStyle`,
  /// `borderRadius`, `minimumSize` for the height, and its effects
  /// ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, StreamlineTheme.of(context).otpFieldStyle],
    _build,
    ground: DressedGround.window,
  );

  Widget _build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final c = theme.colors;
    final error = errorText != null;
    final scaler = MediaQuery.textScalerOf(context);
    final look = RawStyleOf([this.style, theme.otpFieldStyle], const {});
    final corner = radiusOf(look, Directionality.of(context)) ?? m.corner(12);
    final tall = math.max(heightOf(context, look, 54), scaler.scale(22) + 26);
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
                    rr(Offset.zero & s, math.min(corner, s.width / 3)),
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

/// A field that suggests [options] in a list below it while the user types. The
/// arrow keys move through the list, and Enter takes an option. The button at
/// the end opens and closes the list. With [requireSelection], text that
/// matches no option isn't kept.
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
  /// A combobox with [options].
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
    this.style,
    this.menuStyle,
  });

  /// The options it suggests.
  final Iterable<T> options;

  /// The text of an option.
  final String Function(T option) displayStringForOption;

  /// Called with the option the user took.
  final ValueChanged<T>? onSelected;

  /// The chosen option; null when none is.
  final T? value;

  /// The label above it.
  final String? label;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// Whether it can be used.
  final bool enabled;

  /// Whether only an option is kept, not other text.
  final bool requireSelection;

  /// Whether an option can be chosen; null allows all.
  final bool Function(T option)? isOptionEnabled;

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style, over [StreamlineThemeData.textFieldStyle]. Uses the same as
  /// [StreamlineTextField.style].
  final StreamlineStyle? style;

  /// The style of the list, over [StreamlineThemeData.menuStyle].
  final StreamlineStyle? menuStyle;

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
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
      controller: controller,
      focusNode: focusNode,
      semanticLabel: label,
      fieldBuilder: (context, field) => FieldList(
        open: field.isOpen,
        child: StreamlineTextField(
          style: style,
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
      motion: fieldListMotion(context),
      surfaceBuilder: (context, list) => Padding(
        // On both sides: the list may open upwards.
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: StreamlineMenuSurface(
          animation: RawCombobox.animationOf(context),
          style: menuStyle,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: RimScroll(
              clip: false,
              rowExtent: menuRowHeightOf(context),
              child: StreamlineFieldRows(child: list),
            ),
          ),
        ),
      ),
      emptyBuilder: (context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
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

/// A text field with a fixed text before it, as a currency, one after it, as a
/// unit, and a widget at its end, as a button. A press anywhere in the box puts
/// the cursor into the text.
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
  /// A field with [prefix] before the text and [suffix] after it.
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
    this.style,
  });

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? label;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText]. It also lights a
  /// red mark in the field.
  final String? errorText;

  /// The name for a screen reader, when it has no [label].
  final String? semanticLabel;

  /// The fixed text before it, as a currency.
  final String? prefix;

  /// The fixed text after it, as a unit.
  final String? suffix;

  /// A widget at the end of the field, as a [StreamlineFieldButton].
  final Widget? trailing;

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// Called with Enter.
  final ValueChanged<String>? onSubmitted;

  /// The keyboard to show.
  final TextInputType keyboardType;

  /// Formatters that change or limit what is typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Whether it can be used.
  final bool enabled;

  /// Its style, over [StreamlineThemeData.inputGroupStyle]. Uses
  /// `backgroundColor` for the field, `foregroundColor`, `textStyle`,
  /// `borderRadius` and its effects ([StreamlineFinishStyle.asStyle],
  /// [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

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
  Widget build(BuildContext context) => dressed(
    context,
    [widget.style, StreamlineTheme.of(context).inputGroupStyle],
    _build,
    ground: DressedGround.window,
  );

  Widget _build(BuildContext context) {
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
          constraints: BoxConstraints(
            minHeight: m.theme.density.height(fieldHeight, least: 24),
          ),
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
              final t? when streamlineHasFace(t) => buttonEnd(
                t,
                m.theme.density.height(fieldHeight, least: 24),
                error: error,
              ),
              null => error ? Metal.windowJewelRoom + 4 : 9,
              _ => windowKeyEnd(error: error),
            },
            0,
          ),
          child: Row(
            children: [
              if (w.prefix case final p?) ...[
                AppContent.lit(child: _Nameplate(p, enabled: w.enabled)),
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
                AppContent.lit(child: _Nameplate(s, enabled: w.enabled)),
              ],
              if (w.trailing case final t?) ...[
                const Gap(6),
                StreamlineInField(
                  most: m.theme.density.height(fieldHeight, least: 24) - 16,
                  child: AppContent.orWords(t, key: t is StreamlineFieldButton),
                ),
              ],
              if (w.suffix == null && w.trailing == null) const Gap(9),
            ],
          ),
        ),
      ),
    );
  }
}

/// The fixed text before or after a field, on a small chrome plate.
class _Nameplate extends StatelessWidget {
  const _Nameplate(this.words, {required this.enabled});

  final String words;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    return StreamlinePaint(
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
    final r = rr(Offset.zero & s, m.corner(6));
    c
      ..rrect(r, m.platePaint(r.outerRect))
      ..rrect(r.deflate(0.5), Ink(const Color(0x59000000)), stroke: 1);
    m.glint(c, r, inset: 1.6, length: math.min(s.width * 0.3, 18.0));
  }

  @override
  bool shouldRepaint(_NameplatePainter old) => old.m != m;
}
