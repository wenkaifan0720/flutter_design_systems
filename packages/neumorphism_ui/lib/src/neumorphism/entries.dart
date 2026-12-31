// Typed choices and text entry, using the look's moulded parts and inset shadows.

import 'dart:math' as math;
import 'dart:ui' show SemanticsRole;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart' show SemanticsValidationResult;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'helpers/icon_slot.dart';

import 'chrome_metrics.dart';
import 'controls.dart';
import 'fields.dart' show NeumorphicFormField;
import 'component_themes.dart';
import 'helpers/text_entry.dart';
import 'styled.dart';
import 'shapes.dart';
import 'helpers/corners.dart';
import 'helpers/geometry.dart'
    show neumorphicLinearGradient, neumorphicStrokePaint;
import 'helpers/cell_bank.dart';
import 'helpers/eased_lines.dart';
import 'helpers/reach.dart' show NeumorphicSurfacePlace, NeumorphicOwnRoot;
import 'helpers/error_line.dart';
import 'helpers/field_hooks.dart';
import 'helpers/panel.dart' show neumorphicFieldTextStart;
import 'editing.dart';
import 'frames.dart';
import 'localizations.dart';
import 'helpers/part_layout.dart';
import 'ornaments.dart';
import 'raised.dart';
import 'theme.dart';
import 'helpers/cap_label.dart';
import 'helpers/out_of_use.dart';
import 'helpers/moulded.dart';
import 'helpers/group_rows.dart' show NeumorphicGroupRowScope;
import 'helpers/relief.dart';
import 'helpers/slot.dart';
import 'helpers/inner_shade.dart' show NeumorphicOutline;

/// A search field, with a button to clear the text.
///
/// ```dart
/// NeumorphicSearchField(hintText: 'Search the shelf', onChanged: filter)
/// ```
class NeumorphicSearchField extends StatefulWidget {
  /// A search field.
  const NeumorphicSearchField({
    super.key,
    required this.hintText,
    this.labelText,
    this.controller,
    this.focusNode,
    this.autofocus = false,
    this.enabled = true,
    this.onChanged,
    this.onSubmitted,
    this.clearLabel,
    this.onEditingComplete,
    this.errorText,
    this.inputFormatters,
    this.autofillHints,
    this.keyboardType,
    this.style,
  });

  /// The style; it overrides [NeumorphicThemeData.textFieldStyle].
  final NeumorphicStyle? style;

  /// Called when the user submits the text, before [onSubmitted]. Null also moves the focus: to the next field for
  /// Next, and out of the field for Done.
  final VoidCallback? onEditingComplete;

  /// Shown while it is empty.
  final String hintText;

  /// The error text under it.
  final String? errorText;

  /// Rules for what can be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// What autofill can offer.
  final Iterable<String>? autofillHints;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// The label above it.
  final String? labelText;

  /// The name of the button that clears it, for a screen reader; null uses a text in the user's language.
  final String? clearLabel;

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Whether it can be used.
  final bool enabled;

  /// Called as the text changes, also when it is cleared.
  final ValueChanged<String>? onChanged;

  /// Called when the text is submitted.
  final ValueChanged<String>? onSubmitted;
  @override
  State<NeumorphicSearchField> createState() => _NeumorphicSearchFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<VoidCallback>.has(
          'onEditingComplete',
          onEditingComplete,
        ),
      )
      ..add(StringProperty('hintText', hintText))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        IterableProperty<TextInputFormatter>(
          'inputFormatters',
          inputFormatters,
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
        DiagnosticsProperty<TextInputType>(
          'keyboardType',
          keyboardType,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('clearLabel', clearLabel, defaultValue: null))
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
      ..add(
        DiagnosticsProperty<bool>('autofocus', autofocus, defaultValue: false),
      )
      ..add(DiagnosticsProperty<bool>('enabled', enabled, defaultValue: true))
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onSubmitted',
          onSubmitted,
        ),
      );
  }
}

class _NeumorphicSearchFieldState extends State<NeumorphicSearchField> {
  TextEditingController? _own;
  FocusNode? _ownNode;
  TextEditingController get _text =>
      widget.controller ?? (_own ??= TextEditingController());
  FocusNode get _node => widget.focusNode ?? (_ownNode ??= FocusNode());
  void _changed() => setState(() {});
  @override
  void initState() {
    super.initState();
    _text.addListener(_changed);
  }

  @override
  void didUpdateWidget(NeumorphicSearchField old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      (old.controller ?? _own)?.removeListener(_changed);
      _text.addListener(_changed);
    }
  }

  @override
  void dispose() {
    _text.removeListener(_changed);
    _own?.dispose();
    _ownNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The search glyph and the hint say what the field is: its label names the input and is not drawn.
    final hooks = NeumorphicFieldHooks.maybeOf(context);
    return RawEscapeClears(
      child: NeumorphicFieldHooks(
        decorate: hooks?.decorate,
        failureLine: hooks?.failureLine,
        nameOnly: true,
        child: NeumorphicTextField(
          style: widget.style,
          controller: _text,
          focusNode: _node,
          autofocus: widget.autofocus,
          enabled: widget.enabled,
          hintText: widget.hintText,
          labelText: widget.labelText,
          onChanged: widget.onChanged,
          onSubmitted: widget.onSubmitted,
          onEditingComplete: widget.onEditingComplete,
          errorText: widget.errorText,
          inputFormatters: widget.inputFormatters,
          autofillHints: widget.autofillHints,
          keyboardType: widget.keyboardType,
          textInputAction: TextInputAction.search,
          leading: neumorphicGlyph(context, RawGlyph.search, size: 20),
          // The key stands at its target in the field's key slot, which lets a target overhang the groove without
          // growing the field: a 32-tall box round it here stopped taps 8 short of the target above and below.
          trailing: _text.text.isEmpty
              ? null
              : NeumorphicRoundButton(
                  neumorphicGlyph(context, RawGlyph.close),
                  size: 32,
                  semanticLabel:
                      widget.clearLabel ??
                      NeumorphicLocalizations.of(context).clearSearch,
                  onPressed: !widget.enabled
                      ? null
                      : () {
                          _text.clear();
                          widget.onChanged?.call('');
                          _node.requestFocus();
                        },
                ),
        ),
      ),
    );
  }
}

/// A text field for several lines, such as a note or an address.
///
/// ```dart
/// NeumorphicTextArea(labelText: 'Notes', onChanged: saveDraft)
/// ```
class NeumorphicTextArea extends StatelessWidget {
  /// A field for several lines.
  const NeumorphicTextArea({
    super.key,
    this.autofocus = false,
    this.controller,
    this.initialValue,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.maxLines = 4,
    this.suggestion,
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
    this.enabled = true,
    this.maxLength,
    this.style,
  }) : assert(maxLines >= 1),
       assert((maxLength ?? 1) > 0);

  /// The style; it overrides [NeumorphicThemeData.textFieldStyle].
  final NeumorphicStyle? style;

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The first text, for a field without a [controller].
  final String? initialValue;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// The number of lines it shows. A longer text scrolls.
  final int maxLines;

  /// The whole text that the user is probably typing, or null. See [NeumorphicTextField.suggestion].
  final String? suggestion;

  /// The most characters it takes; null sets no limit.
  final int? maxLength;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text when it is submitted.
  final ValueChanged<String>? onSubmitted;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  @override
  Widget build(BuildContext context) => NeumorphicTextField(
    autofocus: autofocus,
    style: style,
    controller: controller,
    initialValue: initialValue,
    labelText: labelText,
    hintText: hintText,
    helperText: helperText,
    errorText: errorText,
    maxLines: maxLines,
    suggestion: suggestion,
    onChanged: onChanged,
    onSubmitted: onSubmitted,
    focusNode: focusNode,
    enabled: enabled,
    maxLength: maxLength,
    keyboardType: TextInputType.multiline,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextEditingController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('initialValue', initialValue, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(IntProperty('maxLines', maxLines, defaultValue: 4))
      ..add(StringProperty('suggestion', suggestion, defaultValue: null))
      ..add(IntProperty('maxLength', maxLength, defaultValue: null))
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
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<bool>('enabled', enabled, defaultValue: true))
      ..add(
        DiagnosticsProperty<bool>('autofocus', autofocus, defaultValue: false),
      );
  }
}

/// A field for a code, such as one from a text message, with a box for each character.
///
/// A code can be pasted or filled in by the phone.
///
/// ```dart
/// NeumorphicInputOtp(labelText: 'Verification code', length: 6, onCompleted: verify)
/// ```
class NeumorphicInputOtp extends StatefulWidget {
  /// A field for a code of [length] characters.
  const NeumorphicInputOtp({
    super.key,
    this.length = 6,
    this.controller,
    this.focusNode,
    this.labelText,
    this.helperText,
    this.errorText,
    this.onChanged,
    this.onCompleted,
    this.onSubmitted,
    this.onEditingComplete,
    this.textInputAction = TextInputAction.done,
    this.keyboardType = TextInputType.number,
    this.inputFormatters = const [],
    this.autofillHints = const [AutofillHints.oneTimeCode],
    this.enabled = true,
    this.autofocus = false,
    this.obscure = false,
    this.style,
  }) : assert(length > 0 && length <= 12);

  /// The style; it overrides [NeumorphicThemeData.textFieldStyle]. It is for each box.
  final NeumorphicStyle? style;

  /// How many characters the code has.
  final int length;

  /// The code; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// Called when the code changes.
  final ValueChanged<String>? onChanged;

  /// Called with the code when its last character is typed.
  final ValueChanged<String>? onCompleted;

  /// Called with the code when it is submitted, even if it isn't complete.
  final ValueChanged<String>? onSubmitted;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The action button of the on-screen keyboard.
  final TextInputAction textInputAction;

  /// The keyboard to show.
  final TextInputType keyboardType;

  /// Rules for what can be typed, such as only capital letters.
  final List<TextInputFormatter> inputFormatters;

  /// What autofill can offer; a code from a text message unless you set it.
  final Iterable<String> autofillHints;

  /// Called when the code is submitted. The field then keeps the focus.
  final VoidCallback? onEditingComplete;

  /// Whether the characters show as dots.
  final bool obscure;

  @override
  State<NeumorphicInputOtp> createState() => _NeumorphicCodeFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(IntProperty('length', length, defaultValue: 6))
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
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onSubmitted',
          onSubmitted,
        ),
      )
      ..add(DiagnosticsProperty<bool>('enabled', enabled, defaultValue: true))
      ..add(
        DiagnosticsProperty<bool>('autofocus', autofocus, defaultValue: false),
      )
      ..add(
        EnumProperty<TextInputAction>(
          'textInputAction',
          textInputAction,
          defaultValue: TextInputAction.done,
        ),
      )
      ..add(
        DiagnosticsProperty<TextInputType>(
          'keyboardType',
          keyboardType,
          defaultValue: TextInputType.number,
        ),
      )
      ..add(
        IterableProperty<TextInputFormatter>(
          'inputFormatters',
          inputFormatters,
          defaultValue: const <TextInputFormatter>[],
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
        ObjectFlagProperty<VoidCallback>.has(
          'onEditingComplete',
          onEditingComplete,
        ),
      )
      ..add(DiagnosticsProperty<bool>('obscure', obscure, defaultValue: false));
  }
}

class _NeumorphicCodeFieldState extends State<NeumorphicInputOtp> {
  // The code lives in the caller's controller when there is one: ui_core's
  // field reads and writes it, filters it, and leaves it the caller's.
  late RawOtpController _code = _make();

  RawOtpController _make() =>
      RawOtpController(length: widget.length, text: widget.controller);

  @override
  void didUpdateWidget(NeumorphicInputOtp old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller || old.length != widget.length) {
      final was = _code;
      _code = _make();
      WidgetsBinding.instance.addPostFrameCallback((_) => was.dispose());
    }
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    // A form that says the field's words itself (a kit adapter) wraps the code in them; else ui_core's decorator reads
    // the label, the help and the error on the code's one node.
    final hooks = NeumorphicFieldHooks.maybeOf(context);
    final decorate = hooks?.decorate;
    final failureLine = hooks?.failureLine;
    final states = <WidgetState>{
      if (!widget.enabled) WidgetState.disabled,
      if (widget.errorText != null || RawInputDecorator.isErrorOf(context))
        WidgetState.error,
    };
    final baseStyle = neumorphicStyleOf([
      widget.style,
      t.textFieldStyle,
    ], states);
    final shape = baseStyle.shape;
    final safe =
        shape?.dimensions.resolve(Directionality.of(context)) ??
        EdgeInsets.zero;
    final digitStyle = t.textTheme.title.merge(baseStyle.textStyle);
    final scaler = MediaQuery.textScalerOf(context);
    Widget cells(BuildContext context, List<Widget> slots) => LayoutBuilder(
      builder: (context, box) {
        final max = box.hasBoundedWidth ? box.maxWidth : 56.0 * slots.length;
        const gap = 8.0;
        // A cell is its widest figure and 8 each side: taken as a whole em, at twice the text six cells would want 56
        // each and the code would break into two rows of three, read as two codes.
        final figure = TextPainter(
          text: TextSpan(text: '0', style: digitStyle.tabular),
          textDirection: TextDirection.ltr,
          textScaler: scaler,
          maxLines: 1,
        )..layout();
        final digitWidth = figure.width + 16 + safe.horizontal;
        figure.dispose();
        final mostColumns = math.max(
          1,
          ((max + gap) / (digitWidth + gap)).floor(),
        );
        final rows = (slots.length / mostColumns).ceil();
        final columns = (slots.length / rows).ceil();
        final side = math.max(
          1.0,
          math.min(
            math.max(56.0, digitWidth),
            (max - gap * (columns - 1)) / columns,
          ),
        );
        final height = math.max(
          math.max(
            NeumorphicChromeMetrics.targetOf(context).height,
            baseStyle.minimumSize?.height ?? 0,
          ),
          scaler.scale(28) + 16 + safe.vertical,
        );
        // The rows planned, each as long as the first: a wrap packed as many as fit and left a short last row (4 and 2).
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var r = 0; r < rows; r++) ...[
              if (r > 0) const SizedBox(height: gap),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (
                    var i = r * columns;
                    i < math.min(slots.length, (r + 1) * columns);
                    i++
                  ) ...[
                    if (i > r * columns) const SizedBox(width: gap),
                    neumorphicOwnSize(
                      width: side,
                      height: height,
                      child: slots[i],
                    ),
                  ],
                ],
              ),
            ],
          ],
        );
      },
    );
    Widget cell(BuildContext context, RawOtpSlot slot) {
      // The next cell to fill deepens while the code has focus, and the caret's place is that cell; a filled cell of a
      // hidden code shows a dot.
      final lit = slot.active && slot.focused;
      final cellStates = {...states, if (lit) WidgetState.focused};
      final look = neumorphicStyleOf([
        widget.style,
        t.textFieldStyle,
      ], cellStates);
      return NeumorphicFieldBox(
        style: widget.style,
        states: cellStates,
        shape: shape,
        padding: EdgeInsets.zero,
        child: Center(
          child: Text(
            slot.obscured && slot.filled ? '•' : slot.character,
            style: t.textTheme.title
                .merge(look.textStyle)
                .copyWith(color: look.foregroundColor),
            maxLines: 1,
            overflow: TextOverflow.clip,
          ),
        ),
      );
    }

    final field = RawOtpField(
      controller: _code,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      enabled: widget.enabled,
      isError: widget.errorText != null,
      obscureText: widget.obscure,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      onSubmitted: widget.onSubmitted,
      onEditingComplete: widget.onEditingComplete,
      inputFormatters: widget.inputFormatters,
      autofillHints: widget.autofillHints,
      onChanged: widget.onChanged,
      onCompleted: widget.onCompleted,
      contextMenuBuilder: (context, anchors, items) =>
          NeumorphicTextContextMenu(anchors: anchors, buttonItems: items),
      layoutBuilder: cells,
      slotBuilder: cell,
    );
    final label = widget.labelText;
    final helper = widget.helperText;
    final error = widget.errorText;
    if (decorate != null) {
      // Under a form's hooks the form names the code and says its failure, on the code's one node.
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label != null) ...[
            ExcludeSemantics(
              child: Text(
                label,
                style: t.textTheme.caption.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          NeumorphicOutOfUse(
            off: !widget.enabled,
            child: MergeSemantics(child: decorate(field)),
          ),
          // The help or the failure eases in under the boxes.
          NeumorphicHintSlot(
            child: error != null
                ? KeyedSubtree(
                    key: const ValueKey<bool>(true),
                    child: (failureLine ?? (child) => child)(
                      NeumorphicErrorLine(
                        live: failureLine == null,
                        child: Text(error),
                      ),
                    ),
                  )
                : helper != null
                ? ExcludeSemantics(
                    key: const ValueKey<bool>(false),
                    child: Text(helper, style: t.textTheme.caption),
                  )
                : null,
          ),
        ],
      );
    }
    return RawInputDecorator(
      labelText: label ?? NeumorphicLocalizations.of(context).verificationCode,
      helperText: helper,
      errorText: error,
      isError: error != null,
      enabled: widget.enabled,
      focusNode: widget.focusNode,
      child: NeumorphicOutOfUse(off: !widget.enabled, child: field),
      builder: (context, parts) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label != null) ...[
            DefaultTextStyle.merge(
              style: t.textTheme.caption.copyWith(fontWeight: FontWeight.w700),
              child: parts.label ?? ExcludeSemantics(child: Text(label)),
            ),
            const SizedBox(height: 8),
          ],
          parts.control,
          // The help or the failure eases in under the boxes.
          NeumorphicHintSlot(
            child: error != null
                ? NeumorphicErrorLine(
                    live: false,
                    child: parts.error ?? Text(error),
                  )
                : helper != null
                ? DefaultTextStyle.merge(
                    style: t.textTheme.caption,
                    child:
                        parts.helper ?? ExcludeSemantics(child: Text(helper)),
                  )
                : null,
          ),
        ],
      ),
    );
  }
}

/// A field that opens a list to choose one option from. The arrow keys move through the list, Enter chooses and Escape
/// closes it.
///
/// ```dart
/// NeumorphicSelect<String>(labelText: 'Space', options: const [NeumorphicMenuItem('quiet', label: Text('Quiet room'))], value: space, onChanged: choose)
/// ```
class NeumorphicSelect<T> extends StatefulWidget {
  /// A select at [value].
  const NeumorphicSelect({
    super.key,
    this.focusNode,
    this.autofocus = false,
    required this.options,
    this.value,
    this.onChanged,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.style,
  });

  /// The style; it overrides [NeumorphicThemeData.textFieldStyle]. It is for the field.
  ///
  /// Also uses `overlayColor` and `tapTargetSize`.
  final NeumorphicStyle? style;

  /// The options, in order.
  final List<NeumorphicMenuItem<T>> options;

  /// The chosen value; null shows [hintText].
  final T? value;

  /// Called with the value the user chose; null disables it.
  final ValueChanged<T>? onChanged;

  /// The label above it.
  final String? labelText;

  /// Shown while nothing is chosen.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  @override
  State<NeumorphicSelect<T>> createState() => _NeumorphicSelectState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(IterableProperty<NeumorphicMenuItem<T>>('options', options))
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>('autofocus', autofocus, defaultValue: false),
      );
  }
}

class _NeumorphicSelectState<T> extends State<NeumorphicSelect<T>> {
  bool _open = false;
  // Whether the face has the keys' focus: its label is lit in the pigment's ink, as a text field's is.
  bool _focused = false;
  // The face, which the open list hangs from and matches in width.
  final _faceKey = GlobalKey();
  Future<void> _show() async {
    if (_open ||
        widget.onChanged == null ||
        !widget.options.any((o) => !o.divider && o.enabled)) {
      return;
    }
    final box =
        (_faceKey.currentContext ?? context).findRenderObject()! as RenderBox;
    setState(() => _open = true);
    final result = await showNeumorphicMenu<T>(
      context,
      anchor: box.localToGlobal(Offset.zero) & box.size,
      label: widget.labelText,
      matchWidth: true,
      textStart: neumorphicFieldTextStart(context, widget.style),
      items: [
        for (final item in widget.options)
          if (item.divider)
            NeumorphicMenuItem<T>.divider()
          else
            NeumorphicMenuItem<T>(
              item.value as T,
              label: item.label!,
              icon: item.icon,
              note: item.note,
              enabled: item.enabled,
              danger: item.danger,
              selected: item.value == widget.value,
            ),
      ],
    );
    if (!mounted) return;
    setState(() => _open = false);
    if (result != null) widget.onChanged?.call(result);
  }

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final selected = widget.options
        .where((o) => !o.divider && o.value == widget.value)
        .firstOrNull;
    final Widget value =
        selected?.label ??
        Text(widget.hintText ?? NeumorphicLocalizations.of(context).choose);
    final face = _face(t, value);
    final label = widget.labelText;
    final helper = widget.helperText;
    final error = widget.errorText;
    // The face names itself by its label and value (a button's name is its own); the help and the error are its
    // hint, from ui_core's decorator.
    return RawInputDecorator(
      helperText: helper,
      errorText: error,
      enabled: widget.onChanged != null,
      builder: (context, parts) => Column(
        mainAxisSize: MainAxisSize.min,
        // Start, not stretch: in a row of a toolbar (no width to stretch to) the face takes its own width.
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label != null) ...[
            // A focused select names itself in the pigment's ink, as a focused text field does.
            NeumorphicFieldLabel(
              focused: _focused,
              style: t.textTheme.caption.copyWith(fontWeight: FontWeight.w700),
              child: ExcludeSemantics(child: Text(label)),
            ),
            const SizedBox(height: 8),
          ],
          parts.control,
          // The help or the failure eases in under the face.
          NeumorphicHintSlot(
            child: error != null
                ? NeumorphicErrorLine(live: false, child: parts.error!)
                : helper != null
                ? DefaultTextStyle.merge(
                    style: t.textTheme.caption,
                    child: parts.helper!,
                  )
                : null,
          ),
        ],
      ),
      // The face takes its column; the open list matches it.
      child: LayoutBuilder(
        builder: (context, box) {
          final look = neumorphicStyleOf([
            widget.style,
            t.textFieldStyle,
          ], const {});
          final words = t.textTheme.body.merge(look.textStyle);
          final scaler = MediaQuery.textScalerOf(context);
          var widest = 0.0;
          for (final o in [
            for (final o in widget.options)
              if (!o.divider) neumorphicStringOf(o.label) ?? '',
            // The prompt too, so choosing never moves the face's end.
            widget.hintText ?? NeumorphicLocalizations.of(context).choose,
          ]) {
            final painter = TextPainter(
              text: TextSpan(text: o, style: words),
              textDirection: Directionality.of(context),
              textScaler: scaler,
              maxLines: 1,
            )..layout();
            widest = math.max(widest, painter.width);
            painter.dispose();
          }
          final own =
              (widest +
                      t.density
                          .padding(const EdgeInsets.symmetric(horizontal: 14))
                          .horizontal +
                      12 +
                      (look.iconSize ?? 18))
                  .ceilToDouble() +
              1;
          // In a column it takes the column, as every field does (Material's dropdown field too); alone in a row with no
          // bound (a filter in a toolbar), its widest option's width.
          if (box.hasBoundedWidth) return face;
          return SizedBox(
            width: math.min(own, neumorphicWideControlMax),
            child: face,
          );
        },
      ),
    );
  }

  Widget _face(NeumorphicThemeData t, Widget value) => NeumorphicTap(
    focusNode: widget.focusNode,
    autofocus: widget.autofocus,
    key: _faceKey,
    style: widget.style,
    themeStyle: t.textFieldStyle,
    expanded: _open,
    // A select is a field: its focus deepens its well (below) and lights its label, as a text field's does, and never
    // raises the face.
    showFocus: false,
    onStatesChanged: (states) {
      final focused = states.contains(WidgetState.focused);
      if (focused != _focused) setState(() => _focused = focused);
    },
    semanticLabel: [
      if (widget.labelText != null) widget.labelText!,
      ?neumorphicStringOf(value),
    ].join(', '),
    onPressed: widget.onChanged == null ? null : _show,
    // The arrows open it too, as Enter and Space do: its list opens on the chosen option, or the first, and the
    // arrows go on moving there.
    onKeyEvent: widget.onChanged == null
        ? null
        : (node, event) {
            if (event is KeyDownEvent &&
                (event.logicalKey == LogicalKeyboardKey.arrowDown ||
                    event.logicalKey == LogicalKeyboardKey.arrowUp)) {
              _show();
              return KeyEventResult.handled;
            }
            return KeyEventResult.ignored;
          },
    child: Builder(
      builder: (context) {
        // While its list is open the well rests: the list shows where the keys are.
        final states = {
          ...NeumorphicStatesScope.of(context),
          if (widget.errorText != null || RawInputDecorator.isErrorOf(context))
            WidgetState.error,
        }..removeWhere((s) => _open && s == WidgetState.focused);
        final look = neumorphicStyleOf([
          widget.style,
          t.textFieldStyle,
        ], states);
        return NeumorphicOutOfUse(
          // Disabled reads as the other fields do.
          off: widget.onChanged == null,
          child: NeumorphicStatesScope(
            states: states,
            child: NeumorphicFieldBox(
              style: widget.style,
              states: states,
              // The density's air, so the face keeps the control height (a button's beside it) at every density; a
              // height the app gives sets the face itself, its words centred in it as a text field's are.
              child: Padding(
                padding: neumorphicGivenSize(look) != null
                    ? EdgeInsets.zero
                    // Its air above and below alone: the box has the sides, as every field's.
                    : EdgeInsets.symmetric(
                        vertical: math.min(
                          t.density
                              .padding(const EdgeInsets.symmetric(vertical: 10))
                              .top,
                          (neumorphicFieldHeight(context) -
                                  neumorphicLineHeight(
                                    context,
                                    t.textTheme.body,
                                  )) /
                              2,
                        ),
                      ),
                child: Row(
                  children: [
                    Expanded(
                      child: neumorphicLabel(
                        neumorphicText(
                          value,
                          style: t.textTheme.body
                              .merge(look.textStyle)
                              .copyWith(color: look.foregroundColor),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    neumorphicGlyph(
                      context,
                      _open ? RawGlyph.collapse : RawGlyph.expand,
                      size: look.iconSize ?? 18,
                      color: look.foregroundColor,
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

/// A checkbox. With [tristate] it can also be partly checked. For one with a label, use a [NeumorphicCheckRow].
///
/// ```dart
/// NeumorphicCheckbox(value: agreed, semanticLabel: 'Agree', onChanged: change)
/// ```
class NeumorphicCheckbox extends StatelessWidget {
  /// A checkbox.
  const NeumorphicCheckbox({
    super.key,
    this.focusNode,
    this.autofocus = false,
    required this.value,
    required this.semanticLabel,
    this.onChanged,
    this.tristate = false,
    this.isError = false,
    this.style,
  }) : _round = false;

  /// A round checkbox, such as for a task that is done. It can't be partly checked.
  ///
  /// ```dart
  /// NeumorphicCheckbox.round(value: done, onChanged: change)
  /// ```
  const NeumorphicCheckbox.round({
    super.key,
    this.focusNode,
    this.autofocus = false,
    bool this.value = false,
    this.semanticLabel,
    this.onChanged,
    this.style,
  }) : tristate = false,
       isError = false,
       _round = true;

  final bool _round;

  /// The style; it overrides [NeumorphicThemeData.checkboxStyle].
  ///
  /// Also uses `overlayColor` and `tapTargetSize`.
  final NeumorphicStyle? style;

  /// Whether it is checked; null for partly checked, with [tristate].
  final bool? value;

  /// The name for a screen reader; null for a round one in a row that has the name.
  final String? semanticLabel;

  /// Called with the new value; null disables it.
  final ValueChanged<bool?>? onChanged;

  /// Whether a press can also set it to null, for partly checked.
  final bool tristate;

  /// Whether it shows an error.
  final bool isError;
  bool? get _next => !tristate
      ? !(value ?? false)
      : value == false
      ? true
      : value == true
      ? null
      : false;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    if (_round) {
      return _RoundCheck(
        focusNode: focusNode,
        autofocus: autofocus,
        value: value ?? false,
        onChanged: onChanged == null ? null : (v) => onChanged!(v),
        style: style,
        semanticLabel: semanticLabel,
      );
    }
    final t = NeumorphicTheme.of(context);
    final mark = t.shapes.corner(t.shapes.least);
    // Its own error, or the error of a field round it.
    final wrong = isError || RawInputDecorator.isErrorOf(context);
    // Laid out at its target (RawTapTargetPadding), the mark on the start keyline unless its slot says otherwise: the
    // press, the one spoken node and the box are one, so the words or key beside it never take a press a screen reader
    // says is the mark's. Handed a column's whole width, it stands at the start.
    final place = NeumorphicSurfacePlace.of(context);
    return NeumorphicOwnRoot(
      child: RawTapTargetPadding(
        minSize: NeumorphicChromeMetrics.targetOf(context),
        alignment: place,
        child: NeumorphicTap(
          focusNode: focusNode,
          autofocus: autofocus,
          style: style,
          themeStyle: t.checkboxStyle,
          shape: mark.fit(const Size.square(28)),
          checked: value == true,
          mixed: value == null,

          semanticLabel: semanticLabel,
          button: false,
          round: false,
          isError: wrong,
          focusInset:
              (NeumorphicChromeMetrics.targetOf(context).width - 28) / 2,
          // The box is a socket: keyboard focus deepens it, as it does a field's well, and nothing rises round it.
          showFocus: false,
          surfaceAlignment: place,
          onPressed: onChanged == null ? null : () => onChanged!(_next),
          child: SizedBox.fromSize(
            size: NeumorphicChromeMetrics.targetOf(context),
            child: Align(
              alignment: place,
              child: _CheckMark(
                value: value,
                enabled: onChanged != null,
                error: wrong,
                style: style,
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
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<bool>('value', value, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(FlagProperty('round', value: _round, ifTrue: 'round'))
      ..add(ObjectFlagProperty<ValueChanged<bool?>>.has('onChanged', onChanged))
      ..add(
        DiagnosticsProperty<bool>('tristate', tristate, defaultValue: false),
      )
      ..add(DiagnosticsProperty<bool>('isError', isError, defaultValue: false))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>('autofocus', autofocus, defaultValue: false),
      );
  }
}

/// The round form of a [NeumorphicCheckbox].
class _RoundCheck extends StatelessWidget {
  const _RoundCheck({
    this.focusNode,
    this.autofocus = false,
    this.value = false,
    this.onChanged,
    this.style,
    this.semanticLabel,
  });

  final String? semanticLabel;

  /// The style; it overrides [NeumorphicThemeData.checkboxStyle].
  final NeumorphicStyle? style;

  /// Whether it is checked.
  final bool value;

  /// Called with the new value; null disables it.
  final ValueChanged<bool>? onChanged;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final flat = NeumorphicFlatScope.of(context);
    final place = NeumorphicSurfacePlace.of(context);
    return RawTapTargetPadding(
      minSize: Size.square(
        math.max(NeumorphicChromeMetrics.targetOf(context).width, 28.0),
      ),
      alignment: place,
      child: neumorphicOwnSize(
        width: math.max(NeumorphicChromeMetrics.targetOf(context).width, 28.0),
        height: math.max(NeumorphicChromeMetrics.targetOf(context).width, 28.0),
        child: NeumorphicTap(
          focusNode: focusNode,
          autofocus: autofocus,
          style: style,
          themeStyle: t.checkboxStyle,
          shape: neumorphicHeldKey(t) ?? t.shapes.circle(28),
          checked: value,
          semanticLabel: semanticLabel,
          button: false,
          onPressed: onChanged == null ? null : () => onChanged!(!value),
          round: true,
          focusInset:
              (math.max(NeumorphicChromeMetrics.targetOf(context).width, 28.0) -
                  28) /
              2,
          surfaceAlignment: place,
          child: Builder(
            builder: (context) {
              final states = {
                ...NeumorphicStatesScope.of(context),
                if (value) WidgetState.selected,
              };
              final look = neumorphicStyleOf([style, t.checkboxStyle], states);
              var border =
                  look.shape ?? neumorphicHeldKey(t) ?? t.shapes.circle(28);
              if (border is NeumorphicBorder) {
                border = border.fit(const Size.square(28));
              }
              final shapeBorder = border;
              // A face of the ground's colour shows only by its shading: marked as the check's face for ui_core's
              // checks, which would place its edge by the shading's first dark pixel.
              return Align(
                alignment: place,
                child: SizedBox.square(
                  dimension: 28,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      neumorphicPaint(
                        28,
                        28,
                        (
                          c,
                          value,
                          flat,
                          shapeBorder,
                          look.backgroundColor,
                          look.foregroundColor,
                          look.sideColor,
                          look.side,
                          neumorphicElevation(t, look),
                        ),
                        (canvas, s) {
                          final shape = shapeBorder.neumorphicPath(
                            Offset.zero & s,
                          );
                          final mid = s.center(Offset.zero);
                          if (value) {
                            neumorphicPaintPressed(
                              canvas,
                              shape,
                              c,
                              light: (const Offset(-2, -2), 5),
                              dark: (const Offset(2, 2), 5),
                              flat: flat,
                              elevation: neumorphicElevation(t, look),
                              tone:
                                  neumorphicIsColourSurface(
                                    look.backgroundColor,
                                    c,
                                  )
                                  ? look.backgroundColor
                                  : null,
                              surface: look.backgroundColor == null
                                  ? null
                                  : neumorphicLinearGradient(
                                      Offset.zero & s,
                                      145,
                                      [
                                        look.backgroundColor!,
                                        look.backgroundColor!,
                                      ],
                                    ),
                            );
                          } else {
                            neumorphicPaintRaised(
                              canvas,
                              shape,
                              c,
                              light: (const Offset(-2, -2), 5),
                              dark: (const Offset(3, 3), 6),
                              flat: flat,
                              elevation: neumorphicElevation(t, look),
                              surface: look.backgroundColor == null
                                  ? null
                                  : neumorphicLinearGradient(
                                      Offset.zero & s,
                                      145,
                                      [
                                        look.backgroundColor!,
                                        look.backgroundColor!,
                                      ],
                                    ),
                            );
                            canvas.drawCircle(
                              mid,
                              7,
                              neumorphicStrokePaint(
                                look.foregroundColor ?? c.textTertiary,
                                2,
                              ),
                            );
                          }
                          // The check's own edge, printed only where asked for (a style's edge or side) or in
                          // high contrast: at rest the check reads by its moulding alone.
                          shapeBorder
                              .copyWith(
                                side:
                                    look.side ??
                                    (look.sideColor != null || t.highContrast
                                        ? BorderSide(
                                            color: look.sideColor ?? c.edge,
                                            width: neumorphicEdgeWidth,
                                          )
                                        : BorderSide.none),
                              )
                              .paint(canvas, Offset.zero & s);
                        },
                      ),
                      TweenAnimationBuilder<double>(
                        tween: Tween(end: value ? 1 : 0),
                        duration: NeumorphicMotion.of(context).state,
                        builder: (context, opacity, _) => opacity == 0
                            ? const SizedBox.shrink()
                            : Opacity(
                                opacity: opacity,
                                child: Center(
                                  child: neumorphicGlyph(
                                    context,
                                    RawGlyph.check,
                                    size: look.iconSize ?? 16,
                                    color:
                                        look.foregroundColor ?? c.textSecondary,
                                  ),
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// The box of a checkbox without its press, for a row that is pressed as a whole. Not exported.
Widget neumorphicRowCheckMark({
  required bool value,
  required bool enabled,
  NeumorphicStyle? style,
}) => _CheckMark(value: value, enabled: enabled, style: style);

class _CheckMark extends StatelessWidget {
  const _CheckMark({
    required this.value,
    required this.enabled,
    this.error = false,
    this.style,
  });
  final bool? value;
  final bool enabled, error;
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final states = {
      ...NeumorphicStatesScope.of(context),
      if (value != false) WidgetState.selected,
      if (!enabled) WidgetState.disabled,
      if (error) WidgetState.error,
    };
    final look = neumorphicStyleOf([style, t.checkboxStyle], states);
    // The style's size where it gives one, else the look's 28 between its least and its most.
    final box = neumorphicSizeOf(look, const Size.square(28));
    final diameter = math.max(box.width, box.height);
    var shape = neumorphicCut(context, look, t.shapes.corner(t.shapes.least));
    if (shape is NeumorphicBorder) shape = shape.fit(Size.square(diameter));
    // Selection shows by fill, as the switch's does: a checked well takes the pigment and its tick the pigment's ink,
    // unless the widget's style or the checkbox theme sets a fill of its own (those win, in that order). A box in error
    // still shows its value: its well stays bare and its edge and tick take the ink; the message goes under it.
    final pigmented = value != false && !error && look.backgroundColor == null;
    final needsEdge = look.sideColor == null && look.side == null;
    // An empty box prints no rim: it reads by its moulding alone, as every part does (high contrast prints its edge).
    final filled = pigmented
        ? NeumorphicStyle(
            backgroundColor: WidgetStatePropertyAll(t.colors.pigment),
          )
        : error && needsEdge
        // The look's own ink for a box in error, given for the error state itself.
        ? NeumorphicStyle(
            sideColor: WidgetStateProperty.resolveWith(
              (states) =>
                  states.contains(WidgetState.error) ? t.colors.text : null,
            ),
          )
        : null;
    return NeumorphicOutOfUse(
      off: !enabled,
      child: SizedBox.square(
        dimension: diameter,
        child: NeumorphicSurface(
          style: style?.merge(filled) ?? filled,
          themeStyle: t.checkboxStyle,
          shape: shape,
          states: states,
          cast: NeumorphicSurfaceLevel.groove,
          round: false,
          outlined: true,
          boundary: true,
          padding: EdgeInsets.zero,
          child: Center(
            child: AnimatedSwitcher(
              duration: NeumorphicMotion.of(context).state,
              child: value == false
                  ? null
                  : KeyedSubtree(
                      key: ValueKey((value, error)),
                      child: neumorphicGlyph(
                        context,
                        value == null ? RawGlyph.indeterminate : RawGlyph.check,
                        size: look.iconSize ?? 16,
                        color:
                            look.foregroundColor ??
                            (pigmented ? t.colors.onPigment : t.colors.text),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A checkbox with its label. One can press the whole row.
///
/// ```dart
/// NeumorphicCheckRow(label: Text('Remember this'), value: remember, onChanged: change)
/// ```
class NeumorphicCheckRow extends StatelessWidget {
  /// A checkbox called [label], checked if [value].
  const NeumorphicCheckRow({
    super.key,
    this.autofocus = false,
    required this.label,
    this.subtitle,
    required this.value,
    this.onChanged,
    this.tristate = false,
    this.focusNode,
    this.isError = false,
    this.style,
  });

  /// The style; it overrides [NeumorphicThemeData.checkboxStyle]. `textStyle` is for the label.
  ///
  /// Also uses `overlayColor` and `tapTargetSize`.
  final NeumorphicStyle? style;

  /// The label.
  final Widget label;

  /// The text below the label.
  final Widget? subtitle;

  /// Whether it is checked; null for partly checked, with [tristate].
  final bool? value;

  /// Called with the new value; null disables it.
  final ValueChanged<bool?>? onChanged;

  /// Whether a press can also set it to null, for partly checked.
  final bool tristate;

  /// Whether it shows an error.
  final bool isError;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    // In a grouped list the row is a band of its card, a breath inside its rim, as a list tile is: its focus lift goes
    // round that band and not round its words and its control. Elsewhere the row has no face to rise: its box's socket
    // deepens, as a lone checkbox's does.
    final cell = NeumorphicGroupRowScope.cellOf(context);
    // Its own error, or the error of a field round it.
    final wrong = isError || RawInputDecorator.isErrorOf(context);
    return NeumorphicTap(
      autofocus: autofocus,
      isError: wrong,
      // The row takes the style's colours, outline and room; its sizes are the mark's.
      style: neumorphicUnsized(style),
      themeStyle: neumorphicUnsized(t.checkboxStyle),
      checked: value == true,
      mixed: value == null,
      focusNode: focusNode,
      // A row that holds a control passes its press to the control: the row stays flat and the control moves.
      pressRelief: false,
      shape: cell?.border,
      surfaceOutset: cell?.outset ?? EdgeInsets.zero,
      focusReach: cell == null ? 1 : .5,
      showFocus: cell != null,

      button: false,
      semanticLabel: [
        ?neumorphicStringOf(label),
        ?neumorphicStringOf(subtitle),
      ].join(', '),
      onPressed: onChanged == null
          ? null
          : () => onChanged!(
              !tristate
                  ? !(value ?? false)
                  : value == false
                  ? true
                  : value == true
                  ? null
                  : false,
            ),
      child: Builder(
        builder: (context) {
          final look = neumorphicStyleOf(
            [style, t.checkboxStyle],
            {
              ...NeumorphicStatesScope.of(context),
              if (value != false) WidgetState.selected,
              if (onChanged == null) WidgetState.disabled,
              if (wrong) WidgetState.error,
            },
          );
          // 10 of air above and below at the standard density, 2 less a step denser, so the row stands at the medium
          // line (NeumorphicChromeMetrics.lineOf) beside the buttons and fields of its density.
          return Padding(
            padding: EdgeInsets.symmetric(
              vertical: math.max(0, 10 + t.density.heightDelta / 2),
            ),
            child: Row(
              children: [
                _CheckMark(
                  value: value,
                  enabled: onChanged != null,
                  error: wrong,
                  style: style,
                ),
                const SizedBox(width: 12),
                Expanded(
                  // A disabled row's words fade with its mark.
                  child: NeumorphicOutOfUse(
                    off: onChanged == null,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        neumorphicText(
                          label,
                          style: t.textTheme.body
                              .merge(look.textStyle)
                              .copyWith(color: look.foregroundColor),
                        ),
                        if (subtitle != null)
                          neumorphicText(
                            subtitle!,
                            style: t.textTheme.caption
                                .merge(look.textStyle)
                                .copyWith(color: look.foregroundColor),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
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
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(
        DiagnosticsProperty<Widget>('subtitle', subtitle, defaultValue: null),
      )
      ..add(DiagnosticsProperty<bool>('value', value, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<bool?>>.has('onChanged', onChanged))
      ..add(
        DiagnosticsProperty<bool>('tristate', tristate, defaultValue: false),
      )
      ..add(DiagnosticsProperty<bool>('isError', isError, defaultValue: false))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>('autofocus', autofocus, defaultValue: false),
      );
  }
}

/// An option of a [NeumorphicRadioGroup].
///
/// ```dart
/// NeumorphicRadio('next', label: Text('Next day'), note: Text('Tomorrow by 18:00'), trailingText: Text('£6.00'))
/// ```
@immutable
class NeumorphicRadio<T> {
  /// An option called [label] for [value].
  const NeumorphicRadio(
    this.value, {
    required this.label,
    this.note,
    this.trailingText,
    this.suffix,
    this.enabled = true,
  });

  /// Its value.
  final T value;

  /// Its label.
  final Widget label;

  /// A second text below the label.
  final Widget? note;

  /// A text at the end of the label's line, such as a price.
  final Widget? trailingText;

  /// A widget right after the label, such as the colours of a palette. A screen reader skips it.
  final Widget? suffix;

  /// Whether it can be chosen.
  final bool enabled;
  @override
  bool operator ==(Object other) =>
      other is NeumorphicRadio<T> &&
      other.value == value &&
      other.label == label &&
      other.note == note &&
      other.trailingText == trailingText &&
      other.suffix == suffix &&
      other.enabled == enabled;
  @override
  int get hashCode =>
      Object.hash(value, label, note, trailingText, suffix, enabled);
}

/// Radio buttons with labels, of which one can be chosen. The arrow keys choose the next or the previous one.
///
/// ```dart
/// NeumorphicRadioGroup<String>(semanticLabel: 'Time', options: const [NeumorphicRadio('day', label: Text('Day')), NeumorphicRadio('night', label: Text('Night'))], value: time, onChanged: choose)
/// ```
class NeumorphicRadioGroup<T> extends StatelessWidget {
  /// Radio buttons for [options], of which that with [value] is chosen.
  const NeumorphicRadioGroup({
    super.key,
    required this.semanticLabel,
    required this.options,
    this.value,
    this.onChanged,
    this.style,
    this.errorText,
  });

  /// The error text under it. In a [NeumorphicFormField], set the error there.
  final String? errorText;

  /// The style; it overrides [NeumorphicThemeData.radioStyle]. `textStyle` is for the labels.
  ///
  /// Also uses `overlayColor` and `tapTargetSize`.
  final NeumorphicStyle? style;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The options, in order.
  final List<NeumorphicRadio<T>> options;

  /// The value of the chosen option; null for none.
  final T? value;

  /// Called with the value of the chosen option; null disables the group.
  final ValueChanged<T>? onChanged;
  @override
  Widget build(BuildContext context) {
    assert(
      options.map((o) => o.value).toSet().length == options.length,
      'Radio values must be distinct.',
    );
    final errorText = this.errorText;
    if (errorText != null) {
      // The field writes the failure under the options and marks each of them; each keeps its own node.
      return NeumorphicFormField(
        errorText: errorText,
        enabled: onChanged != null,
        group: true,
        child: _group(),
      );
    }
    return _group();
  }

  Widget _group() {
    final takesChoice = onChanged != null;
    return Semantics(
      container: true,
      label: semanticLabel,
      explicitChildNodes: true,
      // Flutter's radio group: one Tab stop, on the chosen option or else the first one that can be chosen, and arrows
      // that choose as they move, wrapping and passing over options out of use. ui_core's keyboard fix inside it keeps
      // the Tab stop when the chosen option is out of use, and swaps Left and Right in right-to-left text.
      child: RadioGroup<T>(
        groupValue: value,
        // RadioGroup takes no null: a group that takes no choice is given a change that does nothing, and each option
        // is turned off.
        onChanged: (next) {
          if (next != null && next != value) onChanged?.call(next);
        },
        child: RawRadioGroupTraversal<T>(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final option in options)
                _NeumorphicRadioOption<T>(
                  key: ObjectKey(option.value),
                  option: option,
                  chosen: option.value == value,
                  enabled: option.enabled && takesChoice,
                  style: style,
                ),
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
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IterableProperty<NeumorphicRadio<T>>('options', options))
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged))
      ..add(StringProperty('errorText', errorText, defaultValue: null));
  }
}

/// An option of a [NeumorphicRadioGroup].
class _NeumorphicRadioOption<T> extends StatefulWidget {
  const _NeumorphicRadioOption({
    super.key,
    required this.option,
    required this.chosen,
    required this.enabled,
    this.style,
  });

  final NeumorphicRadio<T> option;

  /// Whether it is the chosen one.
  final bool chosen;

  /// Whether it can be chosen.
  final bool enabled;

  final NeumorphicStyle? style;

  @override
  State<_NeumorphicRadioOption<T>> createState() =>
      _NeumorphicRadioOptionState<T>();
}

class _NeumorphicRadioOptionState<T> extends State<_NeumorphicRadioOption<T>> {
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final o = widget.option;
    final style = widget.style;
    // The group's error, or the error of a field round it.
    final wrong = RawInputDecorator.isErrorOf(context);
    // One node for the option: RawRadio's (checked, one of a group, its focus and its tap), with its words.
    return MergeSemantics(
      child: RawRadio<T>(
        value: o.value,
        mouseCursor: WidgetStateMouseCursor.clickable,
        toggleable: false,
        focusNode: _focusNode,
        autofocus: false,
        groupRegistry: RadioGroup.maybeOf<T>(context),
        enabled: widget.enabled,
        builder: (context, radio) {
          final selected = radio.value ?? widget.chosen;
          return Semantics(
            validationResult: wrong
                ? SemanticsValidationResult.invalid
                : SemanticsValidationResult.none,
            label: [
              ?neumorphicStringOf(o.label),
              ?neumorphicStringOf(o.trailingText),
              ?neumorphicStringOf(o.note),
            ].join(', '),
            child: ExcludeSemantics(
              // All of it takes a press, its gaps too, as RawRadio's
              // detector finds only what the face paints.
              child: Listener(
                behavior: HitTestBehavior.opaque,
                child: NeumorphicTapSurface(
                  // RawRadio's hover, focus and out of use, and pressed while a press is down on it. The row draws the
                  // choice itself, in the socket's dot.
                  states: {
                    for (final state in radio.states)
                      if (state != WidgetState.selected) state,
                    if (radio.downPosition != null) WidgetState.pressed,
                  },
                  // The row takes the style's colours, outline and room; its sizes are the dot's.
                  style: neumorphicUnsized(style),
                  themeStyle: neumorphicUnsized(t.radioStyle),
                  // A row that holds a control passes its press to the control: the row stays flat and the control
                  // moves.
                  pressRelief: false,
                  // The row has no face to rise: keyboard focus deepens the option's socket, as it does a field's well.
                  showFocus: false,
                  child: Builder(
                    builder: (context) {
                      final states = {
                        ...NeumorphicStatesScope.of(context),
                        if (selected) WidgetState.selected,
                        if (!widget.enabled) WidgetState.disabled,
                        if (wrong) WidgetState.error,
                      };
                      final look = neumorphicStyleOf([
                        style,
                        t.radioStyle,
                      ], states);
                      // A socket in error takes the look's ink on its rim, as a checkbox's box does, unless the
                      // style draws an outline of its own; the dot keeps the choice.
                      final errorRim =
                          wrong && look.sideColor == null && look.side == null
                          ? NeumorphicStyle(
                              sideColor: WidgetStateProperty.resolveWith(
                                (states) => states.contains(WidgetState.error)
                                    ? t.colors.text
                                    : null,
                              ),
                            )
                          : null;
                      // The style's size where it gives one, else the look's 24 between its least and its most.
                      final box = neumorphicSizeOf(look, const Size.square(24));
                      final diameter = math.max(box.width, box.height);
                      var shape = look.shape ?? t.shapes.circle();
                      if (shape is NeumorphicBorder) {
                        shape = shape.fit(Size.square(diameter));
                      }
                      final words = t.textTheme.body
                          .merge(look.textStyle)
                          .copyWith(color: look.foregroundColor);
                      return NeumorphicOutOfUse(
                        off: !widget.enabled,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Row(
                            children: [
                              SizedBox.square(
                                dimension: diameter,
                                child: NeumorphicSurface(
                                  style: style?.merge(errorRim) ?? errorRim,
                                  themeStyle: t.radioStyle,
                                  shape: shape,
                                  states: states,
                                  // Always a socket, as the checkbox is always a well: the dot carries the choice. A
                                  // raised disc cast its light past its own edge (a hard light a pixel left of the column in dark,
                                  // ~3 px of glow), so the column read as the shadow's, not the disc's.
                                  cast: NeumorphicSurfaceLevel.groove,
                                  round: true,
                                  outlined: true,
                                  boundary: true,
                                  child: Center(
                                    // The chosen dot is a bead standing in the socket: half its width, with the
                                    // bead's own short shade on the socket's floor, so the choice reads at a
                                    // glance in a small part.
                                    child: AnimatedContainer(
                                      duration: NeumorphicMotion.of(context)
                                          .state,
                                      width: selected ? 12 : 0,
                                      height: selected ? 12 : 0,
                                      decoration: RawBoxDecoration(
                                        shape: BoxShape.circle,
                                        color:
                                            look.foregroundColor ??
                                            t.colors.mark,
                                        boxShadow: [
                                          if (selected &&
                                              !NeumorphicFlatScope.of(context))
                                            BoxShadow(
                                              color: t.colors.shadowDeep,
                                              offset: t.colors.lit(
                                                const Offset(1.5, 1.5),
                                              ),
                                              blurRadius: 3,
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              // Words keep to their own width before a suffix, so it stands right beside them.
                              if (o.suffix == null)
                                Expanded(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (o.trailingText == null)
                                        neumorphicText(o.label, style: words)
                                      else
                                        // The figure on the label's baseline; the label wraps before it moves the figure.
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.baseline,
                                          textBaseline: TextBaseline.alphabetic,
                                          children: [
                                            Expanded(
                                              child: neumorphicText(
                                                o.label,
                                                style: words,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            neumorphicText(
                                              o.trailingText!,
                                              style: words.tabular,
                                            ),
                                          ],
                                        ),
                                      if (o.note != null)
                                        neumorphicText(
                                          o.note!,
                                          style: t.textTheme.caption
                                              .merge(look.textStyle)
                                              .copyWith(
                                                color: look.foregroundColor,
                                              ),
                                        ),
                                    ],
                                  ),
                                )
                              else ...[
                                Flexible(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (o.trailingText == null)
                                        neumorphicText(o.label, style: words)
                                      else
                                        // The figure on the label's baseline; the label wraps before it moves the figure.
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.baseline,
                                          textBaseline: TextBaseline.alphabetic,
                                          children: [
                                            Expanded(
                                              child: neumorphicText(
                                                o.label,
                                                style: words,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            neumorphicText(
                                              o.trailingText!,
                                              style: words.tabular,
                                            ),
                                          ],
                                        ),
                                      if (o.note != null)
                                        neumorphicText(
                                          o.note!,
                                          style: t.textTheme.caption
                                              .merge(look.textStyle)
                                              .copyWith(
                                                color: look.foregroundColor,
                                              ),
                                        ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                o.suffix!,
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A button of a [NeumorphicSegmentedButton].
@immutable
class NeumorphicButtonSegment<T> {
  /// A button called [label] for [value].
  const NeumorphicButtonSegment(
    this.value, {
    required this.label,
    this.icon,
    this.semanticLabel,
    this.enabled = true,
  });

  /// Its value.
  final T value;

  /// Its label.
  final Widget label;

  /// An icon before the label.
  final Widget? icon;

  /// The name for a screen reader; null uses the text of [label].
  final String? semanticLabel;

  /// Whether it can be chosen.
  final bool enabled;
  @override
  bool operator ==(Object other) =>
      other is NeumorphicButtonSegment<T> &&
      other.value == value &&
      other.label == label &&
      other.icon == icon &&
      other.semanticLabel == semanticLabel &&
      other.enabled == enabled;
  @override
  int get hashCode => Object.hash(value, label, icon, semanticLabel, enabled);
}

/// Whether two colours differ enough to tell a state by colour alone.
bool _toldApart(Color a, Color b) =>
    (a.r - b.r).abs() + (a.g - b.g).abs() + (a.b - b.b).abs() > .1;

/// Whether the accent colour is too grey to show which option is chosen.
bool _greyChoice(NeumorphicColors c) {
  final p = c.pigment;
  final hue =
      math.max(p.r, math.max(p.g, p.b)) - math.min(p.r, math.min(p.g, p.b));
  return hue < .04 || !_toldApart(c.pigmentTextOnTint, c.text);
}

/// Options side by side in one frame, of which one is chosen. If they don't fit in a row, they are in several rows.
///
/// ```dart
/// NeumorphicSegmentedButton<String>(semanticLabel: 'Period', segments: const [NeumorphicButtonSegment('day', label: Text('Day')), NeumorphicButtonSegment('week', label: Text('Week'))], value: period, onChanged: choose)
/// ```
class NeumorphicSegmentedButton<T> extends StatelessWidget {
  /// A segmented button with [segments].
  const NeumorphicSegmentedButton({
    super.key,
    required this.semanticLabel,
    required this.segments,
    this.value,
    this.onChanged,
    this.style,
  });

  /// The style; it overrides [NeumorphicThemeData.segmentedButtonStyle]. It is for the options, in each state.
  ///
  /// Also uses `overlayColor` and `tapTargetSize`.
  final NeumorphicStyle? style;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The options, in order.
  final List<NeumorphicButtonSegment<T>> segments;

  /// The value of the chosen option; null for none.
  final T? value;

  /// Called with the value the user chose; null disables it.
  final ValueChanged<T>? onChanged;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final dir = Directionality.of(context);
    final bankLook = neumorphicStyleOf([
      style,
      t.segmentedButtonStyle,
    ], const {});
    final pad =
        bankLook.padding(dir) ??
        t.density.padding(
          const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        );
    // The chosen words stand in the full ink and bold, the others in the tertiary ink and regular, beside the chosen
    // well's depth: the choice never rests on the well alone. Every cell is measured at the chosen weight, so a choice
    // never reflows the bank.
    TextStyle words(bool selected) => t.textTheme.body
        .copyWith(
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? t.colors.text : t.colors.textTertiary,
        )
        .merge(bankLook.textStyle);
    final scaler = MediaQuery.textScalerOf(context);
    double boldWidth(String label) {
      final painter = TextPainter(
        text: TextSpan(text: label, style: words(true)),
        textDirection: dir,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final w = painter.width;
      painter.dispose();
      return w;
    }

    // A cell is no narrower than the medium line ([NeumorphicChromeMetrics.lineOf]): square at its least.
    var least = NeumorphicChromeMetrics.lineOf(context);
    for (final o in segments) {
      least = math.max(
        least,
        neumorphicWidestWord(
              neumorphicStringOf(o.label) ?? '',
              words(true),
              textScaler: scaler,
            ) +
            pad.horizontal +
            (o.icon == null ? 0 : (bankLook.iconSize ?? 18) + 8),
      );
    }
    final selectedIndex = segments.indexWhere((o) => o.value == value);
    return Align(
      alignment: AlignmentDirectional.topStart,
      heightFactor: 1,
      child: Semantics(
        container: true,
        role: SemanticsRole.radioGroup,
        label: semanticLabel,
        explicitChildNodes: true,
        child: _ChoiceSet(
          selectedIndex: selectedIndex,
          enabled: [for (final o in segments) o.enabled && onChanged != null],
          onChanged: (i) => onChanged?.call(segments[i].value),
          layout: (children) => NeumorphicCellBank(
            selected: selectedIndex,
            minCellWidth: least,
            side: bankLook.side,
            edge: bankLook.sideColor,
            look: bankLook,
            cell: neumorphicGivenSize(bankLook),
            // In a row with no bound the bank takes the look's 104 a choice, its total whatever the labels; cells
            // whose widest word won't fit that wrap to a second row rather than squeeze it.
            naturalWidth: segments.length * 104.0,
            contentHeight: (cellWidth) {
              var tallest = 0.0;
              for (final o in segments) {
                final painter =
                    TextPainter(
                      text: TextSpan(
                        text: neumorphicStringOf(o.label) ?? '',
                        style: words(true),
                      ),
                      textDirection: dir,
                      textScaler: scaler,
                    )..layout(
                      maxWidth: math.max(
                        0,
                        cellWidth -
                            pad.horizontal -
                            (o.icon == null
                                ? 0
                                : (bankLook.iconSize ?? 18) + 8),
                      ),
                    );
                tallest = math.max(tallest, painter.height);
                painter.dispose();
              }
              return tallest + pad.vertical;
            },
            children: children,
          ),
          item: (i, node, key) {
            final o = segments[i];
            final selected = o.value == value;
            final enabled = o.enabled && onChanged != null;
            return Builder(
              builder: (context) {
                final cell = NeumorphicCellScope.of(context);
                return NeumorphicTap(
                  style: style,
                  themeStyle: t.segmentedButtonStyle,
                  shape: cell.border,
                  focusReach: .5,
                  // The chosen cell is already in; a press on another shows it going in.
                  pressRelief: !selected,
                  hoverRelief: false,
                  focusNode: node,
                  onKeyEvent: (_, e) => key(e),
                  semanticLabel: o.semanticLabel ?? neumorphicStringOf(o.label),
                  selected: selected,
                  checked: selected,
                  inMutuallyExclusiveGroup: true,
                  button: false,
                  onPressed: enabled ? () => onChanged!(o.value) : null,
                  child: NeumorphicCellSurface(
                    child: Builder(
                      builder: (context) {
                        final states = {
                          ...NeumorphicStatesScope.of(context),
                          if (selected) WidgetState.selected,
                          if (!enabled) WidgetState.disabled,
                        };
                        final look = neumorphicStyleOf([
                          style,
                          t.segmentedButtonStyle,
                        ], states);
                        final fill = look.backgroundColor;
                        Widget face = NeumorphicOutOfUse(
                          off: !enabled,
                          child: Padding(
                            padding: pad,
                            child: Center(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (o.icon != null) ...[
                                    neumorphicIconSlot(
                                      o.icon,
                                      size: look.iconSize ?? 18,
                                      // On the selected wash a glyph takes the pigment's ink for words over a
                                      // wash, as the label's accent would: the raw pigment would read weaker.
                                      color:
                                          look.foregroundColor ??
                                          (selected
                                              ? t.colors.pigmentTextOnTint
                                              : t.colors.textTertiary),
                                    ),
                                    const SizedBox(width: 8),
                                  ],
                                  Flexible(
                                    child: neumorphicLabel(
                                      // As wide as its chosen (bold) words, centred in it: the words keep their place as the
                                      // choice moves.
                                      ConstrainedBox(
                                        constraints: BoxConstraints(
                                          minWidth: boldWidth(
                                            neumorphicStringOf(o.label) ?? '',
                                          ),
                                        ),
                                        child: neumorphicText(
                                          o.label,
                                          textAlign: TextAlign.center,
                                          style: words(selected)
                                              .merge(look.textStyle)
                                              .copyWith(
                                                color: look.foregroundColor,
                                                // A grey pigment (a grey on a grey) underlines the chosen words in
                                                // whichever of the two inks reads better on the wall, so the
                                                // choice never rests on the well alone.
                                                decoration:
                                                    selected &&
                                                        _greyChoice(t.colors)
                                                    ? TextDecoration.underline
                                                    : null,
                                                decorationColor:
                                                    RawPalette.mostReadable(
                                                      [
                                                        t
                                                            .colors
                                                            .pigmentTextOnTint,
                                                        t.colors.text,
                                                      ],
                                                      on: [t.colors.background],
                                                    ),
                                                decorationThickness: 2,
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
                        if (fill != null) {
                          // A style's own fill for the state, in the cell's exact outline.
                          face = DecoratedBox(
                            decoration: ShapeDecoration(
                              color: fill,
                              shape: cell.border,
                            ),
                            child: face,
                          );
                        }
                        return face;
                      },
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IterableProperty<NeumorphicButtonSegment<T>>('segments', segments))
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged));
  }
}

typedef _ChoiceItem = Widget Function(
  int index,
  FocusNode node,
  KeyEventResult Function(KeyEvent) key,
);

class _ChoiceSet extends StatefulWidget {
  const _ChoiceSet({
    required this.selectedIndex,
    required this.enabled,
    required this.onChanged,
    required this.item,
    required this.layout,
  });
  final int selectedIndex;
  final List<bool> enabled;
  final ValueChanged<int> onChanged;
  final _ChoiceItem item;
  final Widget Function(List<Widget>) layout;
  @override
  State<_ChoiceSet> createState() => _ChoiceSetState();
}

class _ChoiceSetState extends State<_ChoiceSet> {
  final _nodes = <FocusNode>[];
  void _resize() {
    while (_nodes.length > widget.enabled.length) {
      _nodes.removeLast().dispose();
    }
    while (_nodes.length < widget.enabled.length) {
      _nodes.add(FocusNode());
    }
  }

  @override
  void initState() {
    super.initState();
    _resize();
  }

  @override
  void didUpdateWidget(_ChoiceSet old) {
    super.didUpdateWidget(old);
    _resize();
  }

  @override
  void dispose() {
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  KeyEventResult _key(int index, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final enabled = [
      for (var i = 0; i < widget.enabled.length; i++)
        if (widget.enabled[i]) i,
    ];
    if (enabled.isEmpty) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final forward =
        key == LogicalKeyboardKey.arrowDown ||
        key ==
            (rtl
                ? LogicalKeyboardKey.arrowLeft
                : LogicalKeyboardKey.arrowRight);
    final back =
        key == LogicalKeyboardKey.arrowUp ||
        key ==
            (rtl
                ? LogicalKeyboardKey.arrowRight
                : LogicalKeyboardKey.arrowLeft);
    int? target;
    if (forward || back) {
      target =
          enabled[(enabled.indexOf(index) +
                  (forward ? 1 : -1) +
                  enabled.length) %
              enabled.length];
    }
    if (key == LogicalKeyboardKey.home) target = enabled.first;
    if (key == LogicalKeyboardKey.end) target = enabled.last;
    if (target == null) return KeyEventResult.ignored;
    _nodes[target].requestFocus();
    widget.onChanged(target);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final selected =
        widget.selectedIndex >= 0 && widget.enabled[widget.selectedIndex]
        ? widget.selectedIndex
        : widget.enabled.indexWhere((e) => e);
    return RawArrowKeyControl(
      child: widget.layout([
        for (var i = 0; i < widget.enabled.length; i++)
          Builder(
            builder: (context) {
              _nodes[i].skipTraversal = i != selected;
              return widget.item(i, _nodes[i], (event) => _key(i, event));
            },
          ),
      ]),
    );
  }
}

/// A rating with stars. A press, a drag or the arrow keys set it, and Home clears it. Without [onChanged] it only shows
/// the rating, also with a part of a star.
///
/// ```dart
/// NeumorphicRating(semanticLabel: 'Your rating', value: 4, onChanged: (stars) => setState(() => rating = stars))
/// ```
class NeumorphicRating extends StatelessWidget {
  /// A rating of [value].
  const NeumorphicRating({
    super.key,
    this.style,
    required this.semanticLabel,
    required this.value,
    this.count = 5,
    this.onChanged,
    this.enabled = true,
    this.size = 24,
  }) : assert(count > 0),
       assert(value >= 0 && value <= count);

  /// The name for a screen reader.
  final String semanticLabel;

  /// The number of filled stars, from 0 to [count].
  final double value;

  /// How many stars there are.
  final int count;

  /// Called with the new rating; null only shows it.
  final ValueChanged<int>? onChanged;

  /// Whether it can be changed, with [onChanged].
  final bool enabled;

  /// The width and height of a star, unless the style sets a size.
  final double size;

  /// The style; it overrides [NeumorphicThemeData.ratingStyle]. `backgroundColor` is for the filled stars.
  ///
  /// Doesn't use `foregroundColor`, `sideColor`, `side`, `textStyle` and `iconSize`. Also uses `tapTargetSize`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final words = NeumorphicLocalizations.of(context);
    final look = neumorphicStyleOf([
      style,
      t.ratingStyle,
    ], NeumorphicStatesScope.of(context));
    // A style's size is a star's.
    final size = neumorphicSizeOf(look, Size.square(this.size)).shortestSide;
    final relief = neumorphicElevation(t, look);
    Widget star(double fill) => SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _StarPainter(
          fill,
          t.colors,
          neumorphicRuleWidth,
          relief,
          NeumorphicFlatScope.of(context),
          rtl: Directionality.of(context) == TextDirection.rtl,
          tone: look.backgroundColor,
        ),
      ),
    );
    String say(double score) => words.ratingOf(score, count);
    // As wide as its stars wherever it stands: ui_core's rating takes a tap or a hover anywhere in its box (past the
    // last star, all of them), and a stretching column would make its box the column's width.
    final room = look.padding(Directionality.of(context));
    Widget own(Widget rating) => Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: room == null ? rating : Padding(padding: room, child: rating),
    );
    if (onChanged == null) {
      return own(
        RawRating(
          value: value,
          onChanged: null,
          readOnly: true,
          itemCount: count,
          semanticLabel: semanticLabel,
          semanticFormatterCallback: say,
          layoutBuilder: (context, items) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (i, item) in items.indexed) ...[
                if (i > 0) SizedBox(width: size / 6),
                item,
              ],
            ],
          ),
          itemBuilder: (context, item) => star(item.fill),
        ),
      );
    }
    final chosen = value.round();
    final target =
        look.tapTargetSize?.width ??
        math.max(size + 16, NeumorphicChromeMetrics.targetOf(context).width);
    final place = NeumorphicSurfacePlace.of(context);
    // A star held down sinks ([_StarTarget]). The rating's focus raises the whole row of stars ([_RatingRise]): the
    // rating is one stop, and the stars filled say the score the keys move.
    return own(
      NeumorphicOutOfUse(
        off: !enabled,
        // Each star stands at its target, the targets edge to edge, so a press anywhere on the row is one star's; its
        // face stands at the target's start (NeumorphicSurfacePlace), so the first star's face is on the row's edge.
        child: _RatingRise(
          count: count,
          target: target,
          size: size,
          place: place,
          builder: (lit) => RawRating(
            value: chosen.toDouble(),
            onChanged: enabled ? (score) => onChanged!(score.round()) : null,
            itemCount: count,
            semanticLabel: semanticLabel,
            semanticFormatterCallback: say,
            itemBuilder: (context, item) => _StarTarget(
              item: item,
              lit: lit,
              builder: (context, states) => NeumorphicTapSurface(
                states: states,
                shape: neumorphicCut(context, look, t.shapes.circle()),
                round: true,
                // A press sinks a disc 6 round the star wherever the star stands in its target.
                focusInset: (target - size) / 2,
                surfaceOutset: const EdgeInsets.all(6),
                surfaceAlignment: place,
                child: SizedBox.square(
                  dimension: target,
                  child: Align(
                    alignment: place,
                    child: star(item.fill >= 1 ? 1 : 0),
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
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(DoubleProperty('value', value))
      ..add(IntProperty('count', count, defaultValue: 5))
      ..add(ObjectFlagProperty<ValueChanged<int>>.has('onChanged', onChanged))
      ..add(DiagnosticsProperty<bool>('enabled', enabled, defaultValue: true))
      ..add(DoubleProperty('size', size, defaultValue: 24));
  }
}

/// A star that can be pressed. While it is pressed, only that star is pressed in.
class _StarTarget extends StatefulWidget {
  const _StarTarget({
    required this.item,
    required this.lit,
    required this.builder,
  });

  final RawRatingItemDetails item;

  /// Whether the rating shows the focus.
  final ValueNotifier<bool> lit;
  final Widget Function(BuildContext context, Set<WidgetState> states) builder;

  @override
  State<_StarTarget> createState() => _StarTargetState();
}

class _StarTargetState extends State<_StarTarget> {
  bool _down = false;

  void _press(bool down) {
    if (down != _down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final rating = widget.item.states;
    final disabled = rating.contains(WidgetState.disabled);
    // The rating reports a press on the star under the pointer, a drag's included.
    final pressed = rating.contains(WidgetState.pressed);
    // Every star hears the rating's states; the row rises while it shows its focus.
    widget.lit.value = rating.contains(WidgetState.focused);
    return Listener(
      // The whole target, not only the star's paint: a press anywhere on it is this star's.
      behavior: HitTestBehavior.opaque,
      onPointerDown: disabled ? null : (_) => _press(true),
      onPointerUp: (_) => _press(false),
      onPointerCancel: (_) => _press(false),
      child: widget.builder(context, {
        if ((pressed || _down) && !disabled) WidgetState.pressed,
        if (disabled) WidgetState.disabled,
      }),
    );
  }
}

/// Raises the row of stars with the keyboard focus.
class _RatingRise extends StatefulWidget {
  const _RatingRise({
    required this.count,
    required this.target,
    required this.size,
    required this.place,
    required this.builder,
  });

  final int count;
  final double target, size;
  final AlignmentGeometry place;
  final Widget Function(ValueNotifier<bool> lit) builder;

  @override
  State<_RatingRise> createState() => _RatingRiseState();
}

class _RatingRiseState extends State<_RatingRise> {
  final _lit = ValueNotifier(false);

  @override
  void dispose() {
    _lit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    return CustomPaint(
      foregroundPainter: _RatingRisePainter(
        _lit,
        t.colors,
        t.reliefDepth,
        t.shapes.capsule,
        widget.count,
        widget.target,
        widget.size,
        widget.place.resolve(Directionality.of(context)),
      ),
      child: widget.builder(_lit),
    );
  }
}

class _RatingRisePainter extends CustomPainter {
  _RatingRisePainter(
    this.lit,
    this.c,
    this.elevation,
    this.border,
    this.count,
    this.target,
    this.size,
    this.place,
  ) : super(repaint: lit);
  final ValueNotifier<bool> lit;
  final NeumorphicColors c;
  final NeumorphicReliefDepth elevation;

  /// The outline of the row.
  final OutlinedBorder border;
  final int count;
  final double target, size;
  final Alignment place;

  @override
  void paint(Canvas canvas, Size box) {
    if (!lit.value || count < 1) return;
    final first = Rect.fromLTWH(
      (target - size) * (place.x + 1) / 2,
      (box.height - size) * (place.y + 1) / 2,
      size,
      size,
    );
    final row = first
        .expandToInclude(first.shift(Offset(target * (count - 1), 0)))
        .inflate(6);
    neumorphicPaintFocusLift(
      canvas,
      border.neumorphicPath(row),
      c,
      elevation: elevation,
    );
  }

  @override
  bool shouldRepaint(_RatingRisePainter o) =>
      o.lit != lit ||
      o.c != c ||
      o.elevation != elevation ||
      o.border != border ||
      o.count != count ||
      o.target != target ||
      o.size != size ||
      o.place != place;
}

/// Draws a star: raised in the accent colour when it is filled, otherwise pressed in.
class _StarPainter extends CustomPainter {
  const _StarPainter(
    this.fill,
    this.colors,
    this.rule,
    this.elevation,
    this.flat, {
    this.rtl = false,
    this.tone,
  });

  /// Whether a star that is filled in part is filled from the right.
  final bool rtl;

  /// The colour of a filled star; null uses the accent colour.
  final Color? tone;
  final double fill, rule;
  final NeumorphicColors colors;
  final NeumorphicReliefDepth elevation;
  final bool flat;
  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2, centre = size.center(Offset.zero);
    // Plump points: a pressed or raised star reads at 24 px only if its arms have some width.
    final points = [
      for (var i = 0; i < 10; i++)
        centre +
            Offset(
                  math.cos(-math.pi / 2 + i * math.pi / 5),
                  math.sin(-math.pi / 2 + i * math.pi / 5),
                ) *
                (i.isEven ? r : r * .5),
    ];
    // Moulded, not cut: each point and each inner corner is rounded off (no sharp corner in a moulded surface), the
    // curve starting a fifth of the way along each arm.
    final star = Path();
    for (var i = 0; i < 10; i++) {
      final before = points[(i + 9) % 10], at = points[i];
      final after = points[(i + 1) % 10];
      final into = Offset.lerp(at, before, .2)!;
      final out = Offset.lerp(at, after, .2)!;
      i == 0 ? star.moveTo(into.dx, into.dy) : star.lineTo(into.dx, into.dy);
      star.quadraticBezierTo(at.dx, at.dy, out.dx, out.dy);
    }
    star.close();
    final box = Offset.zero & size;
    final d = (size.shortestSide / 24).clamp(.5, 1.5);
    // An empty star's floor is the quiet ink, the look's ink for a mark with no words, in light and dark mode: in the
    // well's own colour in light mode its shadow alone would show it, and five stars read as four.
    final floor = colors.quiet;
    if (fill < 1) {
      neumorphicPaintPressed(
        canvas,
        star,
        colors,
        light: (const Offset(-1, -1) * d, 2 * d),
        dark: (const Offset(1.2, 1.2) * d, 2.4 * d),
        surface: RawLinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [floor, floor],
        ).createShader(box),
        flat: flat,
        elevation: elevation,
      );
      if (flat) {
        canvas.drawPath(
          star,
          Paint()
            ..color = colors.quiet
            ..style = PaintingStyle.stroke
            ..strokeWidth = math.max(1.5, rule)
            ..strokeJoin = StrokeJoin.round,
        );
      }
    }
    if (fill > 0) {
      canvas.save();
      if (fill < 1) {
        // A part-given star: only its given part stands up.
        canvas.clipRect(
          Rect.fromLTWH(
            rtl ? size.width * (1 - fill) : 0,
            -8,
            size.width * fill,
            size.height + 16,
          ),
        );
      }
      neumorphicPaintRaised(
        canvas,
        star,
        colors,
        light: (const Offset(-1.2, -1.2) * d, 2.4 * d),
        dark: (const Offset(1.4, 1.4) * d, 3 * d),
        lightColor: Color.lerp(colors.highlight, colors.markHi, .35),
        surface: RawLinearGradient(
          begin: colors.light,
          end: -colors.light,
          colors: [
            tone ?? colors.markHi,
            tone ?? colors.mark,
            tone ?? colors.markDk,
          ],
          stops: const [0, .55, 1],
        ).createShader(box),
        flat: flat,
        elevation: elevation,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_StarPainter old) =>
      old.fill != fill ||
      old.colors != colors ||
      old.rule != rule ||
      old.elevation != elevation ||
      old.flat != flat ||
      old.rtl != rtl ||
      old.tone != tone;
}

/// A place to add files: a button that calls [onPressed], where the app opens a file picker, and the chosen [files],
/// each with a button to remove it. If the app accepts dropped files, set [active] while one is over it, and otherwise
/// [acceptsDrops] to false.
///
/// ```dart
/// NeumorphicFileUpload(hint: Text('PDF or image, up to 10 MB'), onPressed: pick, files: names, onRemove: remove)
/// ```
class NeumorphicFileUpload extends StatelessWidget {
  /// A place to add files.
  const NeumorphicFileUpload({
    super.key,
    this.style,
    this.title,
    this.hint,
    this.buttonLabel,
    this.onPressed,
    this.active = false,
    this.acceptsDrops = true,
    this.files = const [],
    this.onRemove,
    this.errorText,
  });

  /// The error text under it. In a [NeumorphicFormField], set the error there.
  final String? errorText;

  /// The title; null says "Drop files here" in the user's language, or nothing without [acceptsDrops].
  final Widget? title;

  /// The text below the title, such as which files can be used.
  final Widget? hint;

  /// The label of the button; null says "Choose files" in the user's language.
  final Widget? buttonLabel;

  /// Called when the button is pressed, to open a file picker; null disables it.
  final VoidCallback? onPressed;

  /// Whether a file is held over it.
  final bool active;

  /// Whether the app accepts dropped files. If false, the title "Drop files here" doesn't show.
  final bool acceptsDrops;

  /// The names of the chosen files.
  final List<String> files;

  /// Called with the index in [files] of the one to remove; null shows no buttons for it.
  final ValueChanged<int>? onRemove;

  /// The style; it overrides [NeumorphicThemeData.fileUploadStyle].
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final errorText = this.errorText;
    if (errorText == null) return _built(context);
    // The field writes the failure under the part, the look's mark leading it, and says it as the part's hint; the
    // part is heard as invalid.
    return NeumorphicFormField(
      errorText: errorText,
      enabled: onPressed != null,
      group: true,
      child: Semantics(
        validationResult: SemanticsValidationResult.invalid,
        child: Builder(builder: _built),
      ),
    );
  }

  Widget _built(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final words = NeumorphicLocalizations.of(context);
    final look = neumorphicStyleOf([
      style,
      t.fileUploadStyle,
    ], NeumorphicStatesScope.of(context));
    final Widget? heading = active
        ? Text(words.releaseToAdd)
        : title ?? (acceptsDrops ? Text(words.dropFiles) : null);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          container: true,
          label: heading == null ? null : neumorphicStringOf(heading),
          hint: neumorphicStringOf(hint),
          explicitChildNodes: true,
          child: neumorphicSized(
            look,
            NeumorphicSurface(
              cast: active
                  ? NeumorphicSurfaceLevel.part
                  : NeumorphicSurfaceLevel.groove,
              radius: t.shapes.well,
              outlined: active,
              style: neumorphicSurfaceStyle([style, t.fileUploadStyle]),
              states: {if (active) WidgetState.selected},
              padding:
                  look.padding(Directionality.of(context)) ??
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ExcludeSemantics(
                    child: NeumorphicIconWell(
                      neumorphicGlyph(
                        context,
                        RawGlyph.upload,
                        size: look.iconSize,
                        color: look.foregroundColor,
                      ),
                      live: active,
                    ),
                  ),
                  if (heading != null) ...[
                    const SizedBox(height: 12),
                    ExcludeSemantics(
                      child: neumorphicText(
                        heading,
                        style: t.textTheme.title
                            .merge(look.textStyle)
                            .copyWith(color: look.foregroundColor),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                  if (hint != null) ...[
                    SizedBox(height: heading == null ? 12 : 4),
                    ExcludeSemantics(
                      child: neumorphicText(
                        hint!,
                        style: t.textTheme.caption
                            .merge(look.textStyle)
                            .copyWith(color: look.foregroundColor),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  NeumorphicButton(
                    icon: neumorphicGlyph(context, RawGlyph.upload),
                    alignment: Alignment.center,
                    onPressed: onPressed,
                    child: buttonLabel ?? Text(words.chooseFiles),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (files.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (i, name) in files.indexed)
                NeumorphicChip(
                  label: Text(name),
                  onDeleted: onRemove == null ? null : () => onRemove!(i),
                ),
            ],
          ),
        ],
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('errorText', errorText, defaultValue: null));
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(
        FlagProperty(
          'acceptsDrops',
          value: acceptsDrops,
          ifFalse: 'takes no drops',
        ),
      )
      ..add(DiagnosticsProperty<Widget>('hint', hint, defaultValue: null))
      ..add(
        DiagnosticsProperty<Widget>(
          'buttonLabel',
          buttonLabel,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(DiagnosticsProperty<bool>('active', active, defaultValue: false))
      ..add(
        IterableProperty<String>(
          'files',
          files,
          defaultValue: const <String>[],
        ),
      )
      ..add(ObjectFlagProperty<ValueChanged<int>>.has('onRemove', onRemove));
  }
}
