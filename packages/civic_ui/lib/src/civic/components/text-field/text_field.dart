import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/glyph_slot.dart';
import '../../parts/content.dart';
import '../../parts/corners.dart';
import '../../parts/field_frame.dart';
import '../../parts/list_open.dart';
import '../../parts/paint.dart';
import '../../parts/spring.dart';
import '../../parts/style_slots.dart';
import '../../parts/field_text.dart';
import '../../theme.dart';
import 'text_selection.dart';

/// A field to type a short text.
///
/// For several lines use a [CivicTextArea], for a password a
/// [CivicPasswordField].
///
/// It isn't part of Flutter's `Form`: check the text yourself when the user
/// saves, and give the error as [errorText]. A [CivicErrorSummary] at the top
/// of the form lists all errors.
///
/// ```dart
/// void save() => setState(() {
///   postcodeError = postcode.trim().isEmpty ? 'Enter your postcode' : null;
/// });
/// ```
///
/// ```dart
/// CivicTextField(
///   labelText: 'Postcode',
///   widthInCharacters: 10,
///   autofillHints: const [AutofillHints.postalCode],
///   errorText: postcodeError,
///   onChanged: (value) => postcode = value,
/// )
/// ```
class CivicTextField extends StatefulWidget {
  /// A text field.
  const CivicTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.helperText,
    this.errorText,
    this.label,
    this.helper,
    this.error,
    this.hint,
    this.hintText,
    this.suggestion,
    this.prefix,
    this.suffix,
    this.suffixIcon,
    this.widthInCharacters,
    this.isPageHeading = false,
    this.isQuestion = false,
    this.isError = false,
    this.enabled = true,
    this.readOnly = false,
    this.obscureText = false,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.autofillHints,
    this.maxLines = 1,
    this.minLines,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.style,
  }) : assert(maxLines == null || maxLines > 0),
       assert(minLines == null || minLines > 0),
       assert(widthInCharacters == null || widthInCharacters > 0),
       assert(
         (prefix == null && suffix == null && suffixIcon == null) ||
             maxLines == 1,
         'A joined cell stands beside one line.',
       );

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// {@macro civic.focusNode}
  final FocusNode? focusNode;

  /// The label.
  final String? labelText;

  /// The help text under the label.
  final String? helperText;

  /// The error text; null when there is no error.
  final String? errorText;

  /// A widget as the label, instead of [labelText].
  final Widget? label;

  /// A widget as the help text, instead of [helperText].
  final Widget? helper;

  /// A widget as the error text, instead of [errorText]. When it isn't a
  /// [Text], set [errorText] too, for a screen reader.
  final Widget? error;

  /// Shown while it is empty. Put what people need to know in [helperText],
  /// because this disappears when they type.
  final String? hintText;

  /// The whole text as it could go on, starting with what is already typed. The
  /// rest is shown in grey after the cursor; Tab accepts it, Escape hides it,
  /// and on a phone a small button accepts it.
  final String? suggestion;

  /// A widget to show while it is empty, instead of [hintText].
  final Widget? hint;

  /// Something in a box before the text, such as `Text('£')`. A screen reader
  /// skips it, so say it in [labelText] too.
  final Widget? prefix;

  /// Something in a box after the text, such as `Text('kg')`. A screen reader
  /// skips it, so say it in [labelText] too.
  final Widget? suffix;

  /// A button at the end, as tall and as wide as the field is tall, such as one
  /// to search.
  final Widget? suffixIcon;

  /// The width, as a number of characters, such as 4 for a year; null fills the
  /// space.
  final int? widthInCharacters;

  /// Whether the label is the heading of the page, for a page with one
  /// question.
  final bool isPageHeading;

  /// Whether the label is larger, for a question that isn't one of several
  /// fields in a form.
  final bool isQuestion;

  /// Whether it has the colour of an error without an [errorText].
  final bool isError;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the text can only be read and copied.
  final bool readOnly;

  /// Whether the text is hidden, for a password.
  final bool obscureText;

  /// {@macro civic.autofocus}
  final bool autofocus;

  /// The type of keyboard, such as one for numbers.
  final TextInputType? keyboardType;

  /// What the button for done on the keyboard says.
  final TextInputAction? textInputAction;

  /// Which letters the keyboard writes as capitals.
  final TextCapitalization textCapitalization;

  /// Change or limit the text while it is typed.
  final List<TextInputFormatter>? inputFormatters;

  /// What the device can fill in, such as an e-mail address.
  final Iterable<String>? autofillHints;

  /// The most lines it grows to; null for no limit.
  final int? maxLines;

  /// The least lines it shows.
  final int? minLines;

  /// Called with the text while it changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user presses the button for done on the
  /// keyboard. The field then loses the focus; to keep it, use only
  /// [onEditingComplete].
  final ValueChanged<String>? onSubmitted;

  /// Called when the user presses the button for done on the keyboard. The
  /// field then keeps the focus.
  final VoidCallback? onEditingComplete;

  /// Its style, over [CivicThemeData.textFieldStyle].
  final CivicStyle? style;

  /// The width of a field for a number of [characters] in the text style
  /// [words].
  static double widthFor(int characters, TextStyle words) {
    final size = words.fontSize ?? 19;
    return characters * size * 0.62 + 2 * (_inset + CivicMetrics.edge) + 4;
  }

  static const double _inset = CivicSpacing.s12;

  @override
  State<CivicTextField> createState() => _CivicTextFieldState();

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
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('helper', helper, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('error', error, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('hint', hint, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('suggestion', suggestion, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('prefix', prefix, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('suffix', suffix, defaultValue: null))
      ..add(
        DiagnosticsProperty<Widget>(
          'suffixIcon',
          suffixIcon,
          defaultValue: null,
        ),
      )
      ..add(
        IntProperty('widthInCharacters', widthInCharacters, defaultValue: null),
      )
      ..add(
        FlagProperty(
          'isPageHeading',
          value: isPageHeading,
          ifTrue: 'page heading',
        ),
      )
      ..add(FlagProperty('isQuestion', value: isQuestion, ifTrue: 'question'))
      ..add(FlagProperty('isError', value: isError, ifTrue: 'error'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'readOnly'))
      ..add(
        FlagProperty('obscureText', value: obscureText, ifTrue: 'obscureText'),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<TextInputType>(
          'keyboardType',
          keyboardType,
          defaultValue: null,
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
        EnumProperty<TextCapitalization>(
          'textCapitalization',
          textCapitalization,
          defaultValue: TextCapitalization.none,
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
        IterableProperty<String>(
          'autofillHints',
          autofillHints,
          defaultValue: null,
        ),
      )
      ..add(IntProperty('maxLines', maxLines, defaultValue: 1))
      ..add(IntProperty('minLines', minLines, defaultValue: null))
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
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

class _CivicTextFieldState extends State<CivicTextField> {
  TextEditingController? _ownController;
  FocusNode? _ownFocus;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void didUpdateWidget(CivicTextField old) {
    super.didUpdateWidget(old);
    // Flutter's TextField's swap: the words carry over when the caller
    // takes its controller back, and the field's own goes when one comes.
    if (widget.controller == null && old.controller != null) {
      _ownController = TextEditingController.fromValue(old.controller!.value);
    } else if (widget.controller != null && old.controller == null) {
      _ownController?.dispose();
      _ownController = null;
    }
  }

  @override
  void dispose() {
    _ownController?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final so = RawStyleOf(
      [widget.style, t.textFieldStyle],
      {
        if (!widget.enabled) WidgetState.disabled,
        if (widget.errorText != null ||
            widget.error != null ||
            widget.isError ||
            RawInputDecorator.isErrorOf(context))
          WidgetState.error,
      },
    );
    final words = context.civicText.body
        .merge(so.textStyle)
        .copyWith(
          color:
              so.foregroundColor ??
              (widget.enabled ? t.textPrimary : t.textDisabled),
        );
    // The label, the box and the help are the field's builder: a tap or a
    // long press anywhere in them reaches the field, as on Flutter's text
    // field's decoration.
    return RawTextField(
      controller: _controller,
      focusNode: _focus,
      style: civicFieldBaseStyle(t).merge(words),
      cursorColor: t.textPrimary,
      cursorWidth: 2,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      obscureText: widget.obscureText,
      autofocus: widget.autofocus,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      inputFormatters: widget.inputFormatters,
      autofillHints: widget.autofillHints,
      maxLines: widget.obscureText ? 1 : widget.maxLines,
      minLines: widget.minLines,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      onEditingComplete: widget.onEditingComplete,
      selectionColor: t.action.withValues(alpha: 0.28),
      keyboardAppearance: t.brightness,
      suggestion: widget.suggestion,
      suggestionStyle: TextStyle(color: t.textSecondary),
      suggestionButtonBuilder: (context, take) => _TakeKey(take: take),
      contextMenuBuilder: CivicTextSelectionMenu.editable,
      selectionControls: CivicTextSelectionControls.forPlatform(
        RawPlatformScope.of(context),
      ),
      magnifierConfiguration: CivicTextMagnifier.configuration,
      builder: (context, field) => _decorated(context, field),
    );
  }

  Widget _decorated(BuildContext context, RawTextFieldDetails field) {
    final t = context.civicTheme;
    final text = context.civicText;
    final enabled = widget.enabled;
    final hasError =
        widget.errorText != null ||
        widget.error != null ||
        widget.isError ||
        RawInputDecorator.isErrorOf(context);
    final said = civicFieldText(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      label: widget.label,
      helper: widget.helper,
      error: widget.error,
    );
    final oneLine = widget.maxLines == 1 || widget.obscureText;
    return RawInputDecorator(
      labelText: said.label,
      helperText: said.helper,
      errorText: said.error,
      isError: widget.error != null,
      enabled: enabled,
      focusNode: _focus,
      builder: (context, parts) {
        final so = RawStyleOf(
          [widget.style, t.textFieldStyle],
          {
            if (!enabled) WidgetState.disabled,
            if (hasError) WidgetState.error,
            if (parts.focused) WidgetState.focused,
          },
        );
        final words = text.body
            .merge(so.textStyle)
            .copyWith(
              color:
                  so.foregroundColor ??
                  (enabled ? t.textPrimary : t.textDisabled),
            );
        final fill =
            so.backgroundColor ?? (enabled ? t.background : t.disabledFill);
        final stateSide = civicSignalSide(t, so);
        final edge =
            so.sideColor ??
            (!enabled
                ? t.rule
                : hasError
                ? t.danger
                : civicFieldEdgeColorOf(t, so));
        final ew = civicFieldEdgeOf(t, so);
        final height = civicGrownControlHeightOf(context, so);
        final outline = civicFieldOutline(t, so, most: height / 2);
        final width = widget.widthInCharacters;
        // One control: a focus on the box or on what is joined to it (the
        // search button) rings the whole.
        Widget well = RawInputGroup(
          focusNode: _focus,
          enabled: enabled,
          isError: hasError,
          mouseCursor: enabled
              ? SystemMouseCursors.text
              : SystemMouseCursors.basic,
          builder: (context, states, line) => CivicSpringValue(
            value: states.contains(WidgetState.focused) ? 1 : 0,
            role: CivicMotionRole.focus,
            effects: true,
            child: line,
            builder: (context, focus, line) => civicCast(
              so.shadows,
              outline ?? const RoundedRectangleBorder(),
              CustomPaint(
                painter: CivicWellPainter(
                  fill: fill,
                  edgeColor: edge,
                  // An error doubles the edge, as a focus does: the focus then
                  // takes it to its own colour at the same width.
                  stateSide: stateSide,
                  edge: hasError && enabled
                      ? ew +
                            CivicMetrics.focusEdgeGrowth *
                                (1 - focus.clamp(0.0, 1.0))
                      : ew,
                  focus: focus,
                  focusColor: t.focus,
                  focusEdgeColor: t.border,
                  shape: outline,
                  textDirection: Directionality.of(context),
                ),
                child: line,
              ),
            ),
          ),
          child: _line(
            context,
            parts.control,
            oneLine,
            height: height,
            ew: ew,
            // In error the rule between a prefix or suffix and the words is
            // the input's own edge, red as the rest of it (a GOV.UK prefix
            // has no inner border of its own).
            edgeColor: hasError && enabled
                ? stateSide?.color ?? edge
                : civicFieldEdgeColorOf(t, so),
            boxWidth: width == null
                ? null
                : CivicTextField.widthFor(
                        width,
                        words.copyWith(
                          fontSize: MediaQuery.textScalerOf(context)
                              .scale(words.fontSize ?? 0),
                        ),
                      ) -
                      2 * ew,
          ),
        );
        if (width != null) {
          // The line hugs what it holds: the box sized for the characters
          // and whatever is joined to it.
          well = Align(
            alignment: AlignmentDirectional.centerStart,
            child: well,
          );
        }
        return CivicFieldFrame(
          parts: civicFieldSlots(
            context,
            parts,
            label: widget.label,
            helper: widget.helper,
            error: widget.error,
          ),
          isPageHeading: widget.isPageHeading,
          isLegend: widget.isQuestion,
          control: civicWidthOf(so, well),
        );
      },
      child: _editable(
        context,
        field.editableText,
        suggested: field.suggested != null,
      ),
    );
  }

  Widget _editable(
    BuildContext context,
    Widget input, {
    required bool suggested,
  }) {
    final t = context.civicTheme;
    final text = context.civicText;
    final so = RawStyleOf(
      [widget.style, t.textFieldStyle],
      {
        if (!widget.enabled) WidgetState.disabled,
        if (widget.errorText != null ||
            widget.error != null ||
            widget.isError ||
            RawInputDecorator.isErrorOf(context))
          WidgetState.error,
      },
    );
    final words = text.body
        .merge(so.textStyle)
        .copyWith(
          color:
              so.foregroundColor ??
              (widget.enabled ? t.textPrimary : t.textDisabled),
        );
    final editable = Semantics(
      // A combobox's input says whether its list is open.
      expanded: CivicListOpen.maybeOf(context),
      child: input,
    );
    final hint = widget.hintText ?? civicTextOf(widget.hint);
    // Suggested words stand where the placeholder would.
    final shown = suggested
        ? null
        : widget.hint ??
              switch (widget.hintText) {
                final words? => Text(words),
                null => null,
              };
    final ew = civicFieldEdgeOf(t, so);
    final box = RawTextEntryBox(
      minHeight: civicGrownControlHeightOf(context, so) - 2 * ew,
      controller: shown == null ? null : _controller,
      hint: shown == null
          ? null
          : civicText(
              shown,
              words.copyWith(color: t.textSecondary),
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
            ),
      maxLines: widget.obscureText ? 1 : widget.maxLines,
      child: editable,
    );
    final oneLine = widget.maxLines == 1 || widget.obscureText;
    final entry = oneLine
        ? RawCapCenter(capHeightFactor: context.civicText.capHeight, child: box)
        : box;
    // The help and the error are the field's hint; the placeholder only
    // where there is neither.
    final typed =
        hint == null ||
            widget.helperText != null ||
            widget.helper != null ||
            widget.errorText != null ||
            RawInputDecorator.isErrorOf(context) ||
            widget.error != null
        ? entry
        : Semantics(hint: hint, child: entry);
    // The seat: the box's whole width inside its edge is the field's (it is
    // in the field's builder, so a tap in the padding beside the words places
    // the caret as a tap on them does), and the entry is the field's one
    // node, its label's, as a clear key comes and goes beside it (on the web
    // a new node is a new input, and the keys typed while it is made are
    // lost).
    return TextFieldTapRegion(
      child: MouseRegion(
        cursor: widget.enabled
            ? SystemMouseCursors.text
            : SystemMouseCursors.basic,
        child: Padding(
          padding:
              so.padding(Directionality.of(context)) ??
              const EdgeInsets.symmetric(horizontal: CivicTextField._inset),
          // Inside the edge; the seat runs under it, so the input is the
          // box's whole height to a tap and to a screen reader.
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: ew),
            child: typed,
          ),
        ),
      ),
    );
  }

  /// The line of the field, with what is before and after the text.
  Widget _line(
    BuildContext context,
    Widget control,
    bool oneLine, {
    required double height,
    required double ew,
    required Color edgeColor,
    double? boxWidth,
  }) {
    final t = context.civicTheme;
    final so = RawStyleOf([widget.style, t.textFieldStyle], const {});
    // A joined cell: a box's height inside the edge, on the band's grey; in
    // an app's outline, its outer corners the box's less the edge,
    // concentric, square where it meets the words.
    final inner = height - 2 * ew;
    final ink = context.civicText.label.copyWith(color: t.textPrimary);
    final outline = civicFieldOutline(t, so, most: height / 2);
    final frame = outline == null
        ? null
        : civicInset(outline, ew, Directionality.of(context));
    Widget box(Widget child, {required bool margin}) => ExcludeSemantics(
      child: Container(
        margin: margin ? EdgeInsets.symmetric(vertical: ew) : null,
        constraints: BoxConstraints(minWidth: 40, minHeight: inner),
        padding: const EdgeInsets.symmetric(horizontal: CivicSpacing.s12),
        alignment: Alignment.center,
        color: t.surface,
        child: RawCapCenter(
          capHeightFactor: context.civicText.capHeight,
          child: DefaultTextStyle(
            style: ink,
            child: IconTheme.merge(
              data: IconThemeData(
                color: t.textPrimary,
                size: so.iconSize ?? CivicSpacing.s20,
                applyTextScaling: true,
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
    Widget cell(Widget child, {required bool atStart}) => switch (frame) {
      final frame? => Padding(
        padding: EdgeInsets.symmetric(vertical: ew),
        child: ClipPath.shape(
          shape: civicSeamed(frame, start: atStart, end: !atStart),
          child: box(child, margin: false),
        ),
      ),
      null => box(child, margin: true),
    };
    final prefix = widget.prefix;
    final suffix = widget.suffix;
    final suffixIcon = widget.suffixIcon;
    final editable = Align(
      alignment: oneLine
          ? AlignmentDirectional.centerStart
          : AlignmentDirectional.topStart,
      heightFactor: 1,
      child: control,
    );
    // Each of the line's pieces keeps inside the edge above and below.
    final line = Padding(
      padding: EdgeInsetsDirectional.only(
        start: ew,
        end: suffixIcon == null ? ew : height,
      ),
      child: Row(
        mainAxisSize: boxWidth == null ? MainAxisSize.max : MainAxisSize.min,
        crossAxisAlignment: oneLine
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          if (prefix != null) ...[
            cell(prefix, atStart: true),
            _divider(ew, inner, edgeColor),
          ],
          if (boxWidth == null)
            Expanded(child: editable)
          else
            Flexible(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: boxWidth),
                child: editable,
              ),
            ),
          if (suffix != null) ...[
            _divider(ew, inner, edgeColor),
            cell(suffix, atStart: false),
          ],
        ],
      ),
    );
    if (suffixIcon == null) return line;
    // The control stands over the end edge, as tall as the box however
    // large the words grow it.
    return Stack(
      children: [
        line,
        PositionedDirectional(
          top: 0,
          bottom: 0,
          end: 0,
          width: height,
          child: suffixIcon,
        ),
      ],
    );
  }

  Widget _divider(double ew, double inner, Color color) => Padding(
    padding: EdgeInsets.symmetric(vertical: ew),
    child: SizedBox(
      width: ew,
      height: inner,
      child: ColoredBox(color: color),
    ),
  );
}

// What takes the suggested words, behind them: the Tab key's cap, or on a phone
// a small button with an arrow.
class _TakeKey extends StatelessWidget {
  const _TakeKey({required this.take});

  final VoidCallback take;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final touch = switch (RawPlatformScope.of(context)) {
      TargetPlatform.iOS || TargetPlatform.android => true,
      _ => false,
    };
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: take,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: CivicSpacing.s8),
          child: DecoratedBox(
            // A small key on its edge, no taller than a line of the text.
            decoration: RawShapeDecoration(
              color: t.secondaryFill,
              shape: t.shapeScheme.corners.border(RawCorner.extraSmall),
              shadows: [
                BoxShadow(
                  color: t.secondaryEdge,
                  offset: const Offset(0, CivicMetrics.edge),
                ),
              ],
            ),
            child: SizedBox(
              height: 18,
              width: touch ? 32 : null,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: touch ? 0 : CivicSpacing.s4 + CivicSpacing.s2,
                ),
                child: Center(
                  widthFactor: touch ? null : 1,
                  child: touch
                      ? CivicGlyph(
                          RawGlyph.forward,
                          size: 14,
                          color: t.onSecondary,
                          applyTextScaling: false,
                        )
                      : Text(
                          'Tab',
                          textScaler: TextScaler.noScaling,
                          style: context.civicText.caption.copyWith(
                            fontSize: 13,
                            height: 1,
                            fontWeight: FontWeight.w700,
                            color: t.onSecondary,
                          ),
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
