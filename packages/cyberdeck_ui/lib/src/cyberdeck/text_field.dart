/// Cyberdeck's text field: a cut well with a 1 px line, its label in small
/// tracked capitals over it. Focus fills the cut corners with pips and
/// leaves the line as it is; an error closes the well's end with a solid
/// block of the danger text colour and turns its label red.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cut.dart';
import 'field_text.dart';
import 'label.dart';
import 'text_selection.dart';
import 'theme.dart';

/// The text over a field: small tracked capitals in the muted text colour, red
/// while the field is wrong.
///
/// ```dart
/// const CyberdeckFieldLabel(Text('Title'))
/// ```
class CyberdeckFieldLabel extends StatelessWidget {
  /// A label reading [label].
  const CyberdeckFieldLabel(
    this.label, {
    super.key,
    this.enabled = true,
    this.isError = false,
  });

  /// The label's words: a [Text] is set in small tracked capitals; any other
  /// widget is laid out as given.
  final Widget label;

  /// Whether the field it names is on.
  final bool enabled;

  /// Whether the field it names is wrong.
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final pipColor = !enabled
        ? c.textFaint
        : (isError ? c.danger : cyberdeckRailColor(c));
    return Padding(
      padding: const EdgeInsets.only(bottom: CyberdeckSpacing.small),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: CustomPaint(
              size: const Size.square(6),
              painter: _LabelDiamondPainter(pipColor),
            ),
          ),
          const SizedBox(width: CyberdeckSpacing.small),
          Flexible(
            child: cyberdeckText(
              context,
              label,
              caps: true,
              inherit: false,
              style: cyberdeckLabelStyle(context, theme.textTheme.caption)
                  .copyWith(
                    color: !enabled
                        ? c.textFaint
                        : (isError ? c.danger : c.textMuted),
                  ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<Widget>('label', label));
  }
}

/// The line under a field: what is wrong ([errorText], announced as it
/// appears) in the danger text colour, else a [helperText].
///
/// ```dart
/// const CyberdeckFieldMessage(errorText: 'Give the book a title.')
/// ```
class CyberdeckFieldMessage extends StatelessWidget {
  /// A message under a field.
  const CyberdeckFieldMessage({
    super.key,
    this.helperText,
    this.errorText,
    this.helper,
    this.error,
  });

  /// Help with the field.
  final String? helperText;

  /// What is wrong; an empty string marks the field wrong without words.
  final String? errorText;

  /// Help with the field, any widget, in place of [helperText].
  final Widget? helper;

  /// What is wrong, any widget, in place of [errorText].
  final Widget? error;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final style = theme.textTheme.secondary;
    final errorText = this.errorText;
    final error =
        this.error ??
        (errorText == null || errorText.isEmpty ? null : Text(errorText));
    if (error != null) {
      return Padding(
        padding: const EdgeInsets.only(top: CyberdeckSpacing.tight),
        child: Semantics(
          liveRegion: true,
          child: cyberdeckText(
            context,
            error,
            style: style.copyWith(color: theme.colors.danger),
          ),
        ),
      );
    }
    if (errorText != null) return const SizedBox.shrink();
    final helper =
        this.helper ?? (helperText == null ? null : Text(helperText!));
    if (helper != null) {
      return Padding(
        padding: const EdgeInsets.only(top: CyberdeckSpacing.tight),
        child: cyberdeckText(context, helper, style: style),
      );
    }
    return const SizedBox.shrink();
  }
}

/// A text field: a cut well as tall as a button, with a [labelText] over it
/// and a [helperText] or an [errorText] under it. Its text is centred on
/// their capitals. Focus fills the cut corners with pips; while
/// [errorText] is set, a solid block of the danger text colour closes the well's
/// end. With a [validator] it checks itself in a `RawForm`, as
/// `TextFormField` does.
///
/// ```dart
/// CyberdeckTextField(labelText: 'Title', controller: title, onChanged: rename)
/// ```
class CyberdeckTextField extends StatefulWidget {
  /// A text field.
  const CyberdeckTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.label,
    this.hint,
    this.helper,
    this.error,
    this.semanticLabel,
    this.leading,
    this.trailing,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.validator,
    this.onSaved,
    this.autovalidateMode,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.obscureText = false,
    this.autofillHints,
    this.inputFormatters,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.maxLines = 1,
    this.minLines,
    this.style,
    this.statesController,
  }) : assert(
         label == null || labelText == null,
         'Give a label or a labelText, not both.',
       ),
       assert(
         hint == null || hintText == null,
         'Give a hint or a hintText, not both.',
       ),
       assert(
         helper == null || helperText == null,
         'Give a helper or a helperText, not both.',
       ),
       assert(
         error == null || errorText == null,
         'Give an error or an errorText, not both.',
       );

  /// The text; the field keeps its own when null.
  final TextEditingController? controller;

  /// The field's focus node.
  final FocusNode? focusNode;

  /// The text over the field.
  final String? labelText;

  /// The text in an empty field.
  final String? hintText;

  /// Help under the field.
  final String? helperText;

  /// What is wrong, under the field.
  final String? errorText;

  /// The text over the field, any widget, in place of [labelText]: a
  /// [Text] is set in the label's capitals.
  final Widget? label;

  /// The text in an empty field, any widget, in place of [hintText].
  final Widget? hint;

  /// Help under the field, any widget, in place of [helperText].
  final Widget? helper;

  /// What is wrong under the field, any widget, in place of [errorText];
  /// it marks the field wrong as [errorText] does.
  final Widget? error;

  /// The field's name for a screen reader, when there is no [labelText]
  /// (or [label] [Text]).
  final String? semanticLabel;

  /// A glyph at the field's start (a search field's).
  final Widget? leading;

  /// A glyph or a short word at the field's end.
  final Widget? trailing;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the reader submits.
  final ValueChanged<String>? onSubmitted;

  /// Called when the reader finishes editing.
  final VoidCallback? onEditingComplete;

  /// Checks the text in a `RawForm`, as `TextFormField`'s does. Null: no
  /// check.
  final FormFieldValidator<String>? validator;

  /// Called with the text when the form saves.
  final FormFieldSetter<String>? onSaved;

  /// When the [validator] runs by itself: on the form's submit only when
  /// null.
  final AutovalidateMode? autovalidateMode;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// The keyboard's action key.
  final TextInputAction? textInputAction;

  /// How the keyboard capitalises.
  final TextCapitalization textCapitalization;

  /// Whether the text is hidden (a password).
  final bool obscureText;

  /// What autofill may offer.
  final Iterable<String>? autofillHints;

  /// Rules for what may be entered.
  final List<TextInputFormatter>? inputFormatters;

  /// Whether the field is on.
  final bool enabled;

  /// Whether the text can be read and selected but not changed.
  final bool readOnly;

  /// Whether the field takes focus when it first appears.
  final bool autofocus;

  /// The most lines the field grows to; null for no limit.
  final int? maxLines;

  /// The fewest lines it shows.
  final int? minLines;

  /// Overrides for the well, over [CyberdeckThemeData.textFieldStyle]:
  /// `fill` its base, `overlay` over it by state, `edge` or `side` its
  /// line, `foreground` its text, `textStyle` their style, `shape` and
  /// `corners` its cuts, `minimumSize` its height, `padding` its inner
  /// margin, `iconSize` its glyphs.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final CyberdeckStyle? style;

  /// States to hold on (a hover, a focus), as a state sheet does; the
  /// field's own focus and hover still show.
  final WidgetStatesController? statesController;

  @override
  State<CyberdeckTextField> createState() => _CyberdeckTextFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

class _CyberdeckTextFieldState extends State<CyberdeckTextField> {
  TextEditingController? _ownController;
  FocusNode? _ownFocus;
  late final RawFocusShown _pipFocus;
  bool _hovered = false;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  FocusNode get _focus =>
      widget.focusNode ??
      (_ownFocus ??= FocusNode(debugLabel: 'CyberdeckTextField'));

  @override
  void initState() {
    super.initState();
    _pipFocus = RawFocusShown((_) => _changed());
    _focus.addListener(_focusChanged);
    if (_focus.hasFocus) _focusChanged();
    widget.statesController?.addListener(_changed);
  }

  @override
  void didUpdateWidget(CyberdeckTextField old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      (old.focusNode ?? _ownFocus)?.removeListener(_focusChanged);
      _focus.addListener(_focusChanged);
      _focusChanged();
    }
    if (old.statesController != widget.statesController) {
      old.statesController?.removeListener(_changed);
      widget.statesController?.addListener(_changed);
    }
  }

  void _focusChanged() => _pipFocus.onFocusChange(_focus.hasFocus);

  void _changed() => setState(() {});

  @override
  void dispose() {
    _focus.removeListener(_focusChanged);
    _pipFocus.dispose();
    widget.statesController?.removeListener(_changed);
    _ownController?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final validator = widget.validator;
    if (validator == null && widget.onSaved == null) {
      return _field(
        context,
        widget.errorText ?? (widget.error == null ? null : ''),
        widget.onChanged,
      );
    }
    return RawFormField<String>(
      focusNode: _focus,
      initialValue: _controller.text,
      validator: validator == null ? null : (_) => validator(_controller.text),
      onSaved: widget.onSaved == null
          ? null
          : (_) => widget.onSaved!(_controller.text),
      autovalidateMode: widget.autovalidateMode,
      enabled: widget.enabled,
      builder: (state) => _field(
        context,
        widget.errorText ??
            (widget.error == null ? null : '') ??
            state.errorText,
        (value) {
          state.didChange(value);
          widget.onChanged?.call(value);
        },
      ),
    );
  }

  Widget _field(
    BuildContext context,
    String? errorText,
    ValueChanged<String>? onChanged,
  ) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final forced = widget.statesController?.value ?? const <WidgetState>{};
    final wrong = errorText != null;
    final states = <WidgetState>{
      if (!widget.enabled) WidgetState.disabled,
      if (widget.enabled &&
          (_focus.hasFocus || forced.contains(WidgetState.focused)))
        WidgetState.focused,
      if (widget.enabled && (_hovered || forced.contains(WidgetState.hovered)))
        WidgetState.hovered,
      if (wrong) WidgetState.error,
    };
    final layered = RawStyleOf([widget.style, theme.textFieldStyle], states);
    final words = theme.textTheme.body
        .merge(layered.textStyle)
        .copyWith(
          color:
              layered.foregroundColor ??
              (widget.enabled ? c.text : c.textFaint),
        );
    final oneLine = widget.maxLines == 1;
    final height = layered.minimumSize?.height ?? theme.controlHeight;
    final dir = Directionality.of(context);
    final (:border, :defaultCut) = cyberdeckCut(
      theme,
      RawCorner.medium,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    final hint =
        widget.hint ??
        (widget.hintText == null ? null : Text(widget.hintText!));
    return RawTextField(
      controller: _controller,
      focusNode: _focus,
      style: cyberdeckFieldBaseStyle(theme).merge(words),
      cursorColor: c.line,
      cursorWidth: 2,
      obscureText: widget.obscureText,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      autofillHints: widget.autofillHints,
      inputFormatters: widget.inputFormatters,
      onChanged: onChanged,
      onSubmitted: widget.onSubmitted,
      onEditingComplete: widget.onEditingComplete,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      maxLines: widget.maxLines,
      minLines: widget.minLines,
      selectionColor: c.line.withValues(alpha: 0.32),
      keyboardAppearance: c.brightness,
      contextMenuBuilder: CyberdeckTextSelectionMenu.editable,
      selectionControls: CyberdeckTextSelectionControls.forPlatform(
        defaultTargetPlatform,
      ),
      magnifierConfiguration: CyberdeckTextMagnifier.configuration,
      builder: (context, field) {
        final Widget editable = cyberdeckSized(
          layered,
          RawTextEntryBox(
            minHeight: height,
            controller: _controller,
            maxLines: widget.maxLines,
            hint: hint == null
                ? null
                : DefaultTextStyle.merge(
                    maxLines: oneLine ? 1 : widget.maxLines,
                    overflow: widget.maxLines == null
                        ? null
                        : TextOverflow.ellipsis,
                    style: words.copyWith(color: c.textFaint),
                    child: hint,
                  ),
            child: field.editableText,
          ),
        );
        // The field is a node of its own wherever it stands, as every control is: a box round it that is a node (a
        // banner, an app bar, a group an app labels) keeps its words, and the field keeps its own name.
        final named = Semantics(
          container: true,
          label:
              widget.semanticLabel ??
              widget.labelText ??
              cyberdeckSemanticLabelOf(widget.label),
          hint: widget.hintText ?? cyberdeckSemanticLabelOf(widget.hint),
          child: editable,
        );
        final inset = layered.padding(dir);
        final pad = CyberdeckSpacing.medium + theme.density.paddingDelta / 2;
        final base =
            layered.backgroundColor ?? (widget.enabled ? c.well : c.disabled);
        final fill = cyberdeckStateFill(
          layered,
          states,
          rest: base,
          stated: states.contains(WidgetState.hovered)
              ? cyberdeckOver(base, c.text, 0.05)
              : base,
        );
        final glyph = layered.iconSize ?? 20;
        const cap = 26.0;
        final clampInk = wrong
            ? c.danger
            : (states.contains(WidgetState.hovered)
                  ? c.line
                  : cyberdeckRailColor(c));
        final fieldEdge = cyberdeckStateEdge(
          layered,
          (!widget.enabled
              ? c.background.withValues(alpha: 0)
              // The field being typed in takes the line's ink and a heavier
              // stroke, as a select's field and a number field's do.
              : (wrong
                    ? c.danger
                    : states.contains(WidgetState.focused)
                    ? c.line
                    : c.edge)),
        );
        final well = MouseRegion(
          cursor: widget.enabled
              ? SystemMouseCursors.text
              : SystemMouseCursors.basic,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: CyberdeckPips(
            shown:
                widget.enabled &&
                (_pipFocus.value || forced.contains(WidgetState.focused)),
            color: c.focus,
            border: border,
            spec: CyberdeckPipSpec.cut(defaultCut),
            child: CyberdeckSurface(
              style: layered,
              border: border,
              fill: fill,
              edge: fieldEdge,
              width: !widget.enabled
                  ? 0
                  : layered.side?.width ??
                        (wrong || states.contains(WidgetState.focused)
                            ? theme.stroke * 1.5
                            : theme.stroke),
              foreground: words.color!,
              duration: RawMotion.durationOf(
                CyberdeckMotion.of(context, own: layered.motion).state,
              ),
              curve: RawMotion.curveOf(
                CyberdeckMotion.of(context, own: layered.motion).state,
              ),
              builder: (context, fg) => CustomPaint(
                foregroundPainter: !widget.enabled
                    ? CyberdeckDashedBevelPainter(
                        border: border,
                        color: cyberdeckStateEdge(
                          layered,
                          wrong ? c.danger : c.textFaint,
                        ),
                        strokeWidth: layered.side?.style == BorderStyle.none
                            ? 0
                            : layered.side?.width ?? 1,
                        direction: dir,
                      )
                    : (theme.effects.frameBrackets
                          ? CyberdeckCornerClampsPainter(
                              border: border,
                              color: clampInk,
                              direction: dir,
                              strokeWidth: 2,
                              wing: 6,
                              inset: 0.75,
                            )
                          : null),
                child: Stack(
                  children: [
                    if (wrong)
                      Positioned.fill(
                        child: ClipPath(
                          clipper: ShapeBorderClipper(
                            shape: border,
                            textDirection: dir,
                          ),
                          child: Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: SizedBox(
                              width: cap,
                              height: double.infinity,
                              child: CustomPaint(
                                painter: _ErrorCapPainter(
                                  fill: c.danger,
                                  mark: c.onDanger,
                                  direction: dir,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    Row(
                      crossAxisAlignment: oneLine
                          ? CrossAxisAlignment.center
                          : CrossAxisAlignment.start,
                      children: [
                        if (widget.leading != null)
                          Padding(
                            padding: EdgeInsetsDirectional.only(
                              start: inset?.left ?? pad,
                              top: oneLine ? 0 : inset?.top ?? pad,
                            ),
                            child: IconTheme.merge(
                              data: IconThemeData(
                                size: glyph,
                                color: widget.enabled
                                    ? c.textMuted
                                    : c.textFaint,
                              ),
                              child: widget.leading!,
                            ),
                          ),
                        Expanded(
                          child: Padding(
                            padding:
                                inset ?? EdgeInsets.symmetric(horizontal: pad),
                            child: oneLine
                                ? RawCapCenter(
                                    capHeightFactor:
                                        theme.textTheme.typeface.capHeight,
                                    child: named,
                                  )
                                : named,
                          ),
                        ),
                        if (widget.trailing != null)
                          Padding(
                            padding: EdgeInsetsDirectional.only(
                              end: inset?.right ?? pad,
                            ),
                            child: DefaultTextStyle(
                              style: theme.textTheme.mono,
                              child: IconTheme.merge(
                                data: IconThemeData(
                                  size: glyph,
                                  color: c.textMuted,
                                ),
                                child: widget.trailing!,
                              ),
                            ),
                          ),
                        if (wrong) const SizedBox(width: cap),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.label ??
                    (widget.labelText == null ? null : Text(widget.labelText!))
                case final label?)
              ExcludeSemantics(
                child: CyberdeckFieldLabel(
                  label,
                  enabled: widget.enabled,
                  isError: wrong,
                ),
              ),
            well,
            CyberdeckFieldMessage(
              helperText: widget.helperText,
              errorText: errorText,
              helper: widget.helper,
              error: widget.error,
            ),
          ],
        );
      },
    );
  }
}

class _LabelDiamondPainter extends CustomPainter {
  const _LabelDiamondPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    paintCyberdeckDiamond(
      canvas,
      Offset(size.width / 2, size.height / 2),
      size.width / 2,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_LabelDiamondPainter old) => old.color != color;
}

class _ErrorCapPainter extends CustomPainter {
  const _ErrorCapPainter({
    required this.fill,
    required this.mark,
    required this.direction,
  });

  final Color fill;
  final Color mark;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final rtl = direction == TextDirection.rtl;
    // Solid danger cap
    canvas.drawRect(Offset.zero & size, Paint()..color = fill);
    // Crisp 4px inner vertical hazard seam
    final seamX = rtl ? size.width - 4 : 0.0;
    canvas
      ..save()
      ..clipRect(Rect.fromLTWH(seamX, 0, 4, size.height));
    final seamPaint = Paint()..color = mark.withValues(alpha: 0.35);
    for (var y = -6.0; y < size.height + 6; y += 6) {
      canvas.drawPath(
        Path()
          ..moveTo(seamX, y + 3)
          ..lineTo(seamX + 4, y)
          ..lineTo(seamX + 4, y + 3)
          ..lineTo(seamX, y + 6)
          ..close(),
        seamPaint,
      );
    }
    canvas.restore();
    // Bold geometric exclamation mark (colorblind-safe alert glyph)
    final cx = rtl ? (size.width - 4) / 2 : 4 + (size.width - 4) / 2;
    final cy = size.height / 2;
    final markPaint = Paint()..color = mark;
    canvas.drawRect(Rect.fromLTWH(cx - 1.25, cy - 7, 2.5, 9), markPaint);
    paintCyberdeckDiamond(canvas, Offset(cx, cy + 5.5), 2.0, markPaint);
  }

  @override
  bool shouldRepaint(_ErrorCapPainter old) =>
      old.fill != fill || old.mark != mark || old.direction != direction;
}
