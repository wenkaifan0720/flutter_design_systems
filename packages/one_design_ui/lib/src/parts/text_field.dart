import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/surface.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'field.dart';
import 'in_field.dart';
import 'screen.dart' show OneScreen;
import 'well.dart' show OneFieldButton, OneFieldEnd, oneFieldKeyTarget;

/// A text field. In a [Form] it can have a [validator]; elsewhere, give it an [errorText]. With [isFloating] it is
/// above the bottom of a page, for a message or a new entry.
///
/// ```dart
/// OneTextField(
///   labelText: 'Email',
///   keyboardType: TextInputType.emailAddress,
///   errorText: missing ? 'Add the part after the dot' : null,
///   onChanged: check,
/// )
/// ```
///
/// {@category Inputs}
class OneTextField extends StatefulWidget {
  /// A field for one line, or for several with [maxLines].
  const OneTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.leading,
    this.trailing,
    this.prefixText,
    this.suffixText,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.obscureText = false,
    this.autofillHints,
    this.inputFormatters,
    this.enabled = true,
    this.readOnly = false,
    this.isFloating = false,
    this.autofocus = false,
    this.maxLines = 1,
    this.minLines,
    this.textAlign = TextAlign.start,
    this.maxLength,
    this.suggestion,
    this.contextMenuBuilder = RawTextField.defaultContextMenuBuilder,
    this.statesController,
    this.style,
    this.validator,
    this.onSaved,
    this.autovalidateMode,
    this.required = false,
  });

  /// The text controller; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// The name for a screen reader, if there is no [labelText].
  final String? semanticLabel;

  /// What is before the text, such as an icon.
  final Widget? leading;

  /// What is after the text, such as an icon or a [OneFieldButton]. In a field with several lines it is beside the last
  /// one.
  final Widget? trailing;

  /// Text before the value that isn't part of it, such as a currency.
  final String? prefixText;

  /// Text after the value that isn't part of it, such as a unit.
  final String? suffixText;

  /// Called with the new text.
  final ValueChanged<String>? onChanged;

  /// Called with the text when Enter is pressed.
  final ValueChanged<String>? onSubmitted;

  /// Called before [onSubmitted]. With it, the focus doesn't move on.
  final VoidCallback? onEditingComplete;

  /// The kind of keyboard.
  final TextInputType? keyboardType;

  /// The keyboard's action button.
  final TextInputAction? textInputAction;

  /// Which letters the keyboard makes capitals.
  final TextCapitalization textCapitalization;

  /// Whether dots replace the characters, as in a password.
  final bool obscureText;

  /// What the device can fill in.
  final Iterable<String>? autofillHints;

  /// Rules for what can be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the text can be read and copied, but not changed.
  final bool readOnly;

  /// Whether it is above the bottom of a page, as in [OneScreen.foot], in a box and not with a line.
  final bool isFloating;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The greatest number of lines; null grows with the text.
  final int? maxLines;

  /// The smallest number of lines.
  final int? minLines;

  /// How the text is aligned: at the end for a number at the end of a row.
  final TextAlign textAlign;

  /// The greatest number of characters.
  final int? maxLength;

  /// A suggestion for the whole text, from its first letter. What it adds is shown in grey after the caret; null for
  /// none.
  ///
  /// Tab accepts all of it, Alt or, on Windows, Ctrl with an arrow key one word, and Escape hides it. A phone has a
  /// button for it.
  final String? suggestion;

  /// Builds the menu of selected text.
  final EditableTextContextMenuBuilder? contextMenuBuilder;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its style, over [OneThemeData.textFieldStyle]: the background, the outline, the text, the icons, the corners, the
  /// space inside and the smallest size.
  ///
  /// For a field without a frame, set [OneStyle.side] to [BorderSide.none] and give it a transparent
  /// [OneStyle.backgroundColor].
  final OneStyle? style;

  /// Checks the text in a [Form], and returns what is wrong, or null.
  final FormFieldValidator<String>? validator;

  /// Called with the text when the [Form] is saved.
  final FormFieldSetter<String>? onSaved;

  /// When [validator] is called without submitting the [Form].
  final AutovalidateMode? autovalidateMode;

  /// Whether it has to be filled in.
  final bool required;

  @override
  State<OneTextField> createState() => _OneTextFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(StringProperty('suggestion', suggestion, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'read only'))
      ..add(FlagProperty('isFloating', value: isFloating, ifTrue: 'floating'))
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

class _OneTextFieldState extends State<OneTextField> {
  TextEditingController? _ownText;
  FocusNode? _ownFocus;
  final ScrollController _scroll = ScrollController();

  TextEditingController get _text =>
      widget.controller ?? (_ownText ??= TextEditingController());

  FocusNode get _focus =>
      widget.focusNode ?? (_ownFocus ??= FocusNode(debugLabel: 'OneTextField'));

  @override
  void didUpdateWidget(OneTextField old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller ||
        old.focusNode != widget.focusNode) {
      if (widget.controller != null) {
        _ownText?.dispose();
        _ownText = null;
      }
      if (widget.focusNode != null) {
        _ownFocus?.dispose();
        _ownFocus = null;
      }
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    _ownText?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final validator = widget.validator;
    final saved = widget.onSaved;
    if (validator == null && saved == null) {
      return _field(context, widget.errorText, widget.onChanged);
    }
    return RawFormField<String>(
      focusNode: _focus,
      initialValue: _text.text,
      validator: validator == null ? null : (_) => validator(_text.text),
      onSaved: saved == null ? null : (_) => saved(_text.text),
      autovalidateMode: widget.autovalidateMode,
      enabled: widget.enabled,
      builder: (state) =>
          _field(context, widget.errorText ?? state.errorText, (value) {
            state.didChange(value);
            widget.onChanged?.call(value);
          }),
    );
  }

  Widget _field(
    BuildContext context,
    String? errorText,
    ValueChanged<String>? onChanged,
  ) {
    final theme = OneTheme.of(context);
    final c = theme.colors;
    final layers = [widget.style, theme.textFieldStyle];
    final steady = OnePart(context, layers, {
      if (!widget.enabled) WidgetState.disabled,
    });
    final floats = OneFieldShape.maybeOf(context)?.floats ?? false;
    final words = steady.text(
      floats ? theme.textTheme.bodyStrong : theme.textTheme.body,
      steady.ink(c.ink),
    );
    final raw = RawTextField(
      controller: _text,
      focusNode: _focus,
      statesController: widget.statesController,
      hintText: widget.hintText,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      obscureText: widget.obscureText,
      autofillHints: widget.autofillHints,
      inputFormatters: widget.inputFormatters,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      maxLines: widget.maxLines,
      minLines: widget.minLines,
      maxLength: widget.maxLength,
      suggestion: widget.suggestion,
      suggestionStyle: TextStyle(color: c.hint),
      suggestionButtonBuilder: (context, take) => _TakeButton(take: take),
      textAlign: widget.textAlign,
      onChanged: onChanged,
      onSubmitted: widget.onSubmitted,
      onEditingComplete: widget.onEditingComplete,
      contextMenuBuilder: widget.contextMenuBuilder,
      scrollController: _scroll,
      scrollPadding: oneRoomRoundLine(context),
      style: words,
      cursorColor: steady.accent,
      cursorWidth: 2,
      builder: (context, details) => _well(context, details, layers, words),
    );
    return oneField(
      isTyped: true,
      // One node for the name and the entry: it stays the same node as a
      // button comes and goes at the end of the field.
      labelText: widget.labelText ?? widget.semanticLabel,
      showsLabel: widget.labelText != null,
      helperText: widget.helperText,
      errorText: errorText,
      required: widget.required,
      enabled: widget.enabled,
      focusNode: _focus,
      child: raw,
    );
  }

  Widget _well(
    BuildContext context,
    RawTextFieldDetails details,
    List<OneStyle?> layers,
    TextStyle words,
  ) {
    final states = {
      ...details.states,
      if (details.hovered) WidgetState.hovered,
      if (details.isError) WidgetState.error,
    };
    final part = OnePart(context, layers, states);
    final c = part.colors;
    final oneLine = widget.maxLines == 1;
    final quiet = words.copyWith(
      color: part.isDisabled ? c.inkOff : c.inkMuted,
    );
    final shape = OneFieldShape.maybeOf(context);
    final onLine = shape == null && !widget.isFloating;
    final glyphs = IconThemeData(
      color: part.iconInk(onLine ? c.inkMuted : c.hint),
      size: onLine ? 20 : 22,
    );
    final least = part.look.minimumSize;
    final button = widget.trailing is OneFieldButton;
    final given = part.padding(
      onLine
          ? EdgeInsets.symmetric(vertical: 6, horizontal: part.fieldInset)
          : widget.isFloating
          ? EdgeInsetsDirectional.fromSTEB(
              19,
              part.room(13),
              button ? 8 : 19,
              part.room(13),
            )
          : EdgeInsetsDirectional.fromSTEB(
              17,
              part.room(12),
              button ? 8 : 17,
              part.room(12),
            ),
    );
    final size = BoxConstraints(
      minWidth: least?.width ?? 0,
      minHeight:
          least?.height ??
          (onLine
              ? oneFieldHeight(context, part)
              : part.height(shape?.height ?? 50)),
    );
    // Of several lines each is as far from the edge next to it as a line alone
    // is in the middle of the field, and so is a button at the last.
    final line = oneLine ? 0.0 : oneLineHeight(context, words);
    final lowest = math.max(
      size.minHeight,
      button ? oneFieldKeyTarget(context) : 0,
    );
    final more = oneLine
        ? 0.0
        : math.max(0.0, lowest - line - given.vertical) / 2;
    final room = given + EdgeInsets.symmetric(vertical: more);
    final tall = EdgeInsets.only(top: room.top, bottom: room.bottom);
    // As high as one line of the field.
    final high = math.max(size.minHeight, line + 2 * room.bottom);
    // Beside a line: in its middle. Beside several: at the first.
    Widget beside(Widget child) =>
        oneLine ? child : Padding(padding: tall, child: child);
    final row = Padding(
      padding: EdgeInsets.only(left: room.left, right: room.right),
      child: Row(
        // What stands at the end keeps to the last of several lines.
        crossAxisAlignment: oneLine
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Row(
              crossAxisAlignment: oneLine
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.start,
              children: [
                if (widget.leading case final lead?) ...[
                  beside(IconTheme.merge(data: glyphs, child: lead)),
                  SizedBox(width: onLine ? 10 : 9),
                ],
                if (widget.prefixText case final before?) ...[
                  beside(Text(_apart(before), style: quiet)),
                  const SizedBox(width: 6),
                ],
                Expanded(
                  child: Padding(
                    padding: tall,
                    child: oneEntry(
                      details,
                      part,
                      words,
                      hintText: widget.hintText,
                      oneLine: oneLine,
                    ),
                  ),
                ),
                if (widget.suffixText case final after?) ...[
                  const SizedBox(width: 6),
                  beside(Text(_apart(after), style: quiet)),
                ],
              ],
            ),
          ),
          if (widget.trailing case final end?) ...[
            SizedBox(width: button ? 4 : 10),
            ConstrainedBox(
              // As high as one line of the field at most, whatever it is itself.
              constraints: BoxConstraints(
                minHeight: oneLine ? 0 : line + 2 * room.bottom,
                maxHeight: high,
                // An icon button is as wide as that, too.
                maxWidth: end is OneIconButton ? high : double.infinity,
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: !button
                    ? OneInField(
                        most: high - 8,
                        child: IconTheme.merge(data: glyphs, child: end),
                      )
                    : onLine
                    ? OneFieldEnd(child: end)
                    : end,
              ),
            ),
          ],
        ],
      ),
    );
    // Several lines begin at the top of a field an app makes taller; a first
    // line alone stands in the middle, as in a field for one line.
    final whole = oneLine
        ? ConstrainedBox(constraints: size, child: row)
        : Align(
            alignment: AlignmentDirectional.topStart,
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: size,
              child: Align(heightFactor: 1, child: row),
            ),
          );
    return onLine
        ? OneFieldLine(part: part, child: whole)
        : OneSurface(
            states: states,
            feel: part.feel,
            washes: false,
            face: shape?.face(part) ?? _raised(part),
            child: whole,
          );
  }
}

// The piece a field lies on over the foot of a page: a pill for one line.
OneFace _raised(OnePart part) {
  final c = part.colors;
  return part.rimmedField(
    part
        .face(
          OneFace(
            fill: c.field,
            radius: 26,
            edge: part.isError ? c.danger : c.rule,
            edgeWidth: part.isError ? 1 : 0.7,
            lift: OneLift.low,
          ),
          rim: false,
        )
        // The caret says that it is used.
        .copyWith(line: 0),
    says: part.isError ? c.danger : null,
    width: 1,
  );
}

// What takes the suggested words, behind them: the Tab key's cap, or on a phone
// a small button with an arrow.
class _TakeButton extends StatefulWidget {
  const _TakeButton({required this.take});

  final VoidCallback take;

  @override
  State<_TakeButton> createState() => _TakeButtonState();
}

class _TakeButtonState extends State<_TakeButton> {
  bool _over = false;

  @override
  Widget build(BuildContext context) {
    final part = OnePart(context, const [], {if (_over) WidgetState.hovered});
    final c = part.colors;
    final touch = switch (RawPlatformScope.of(context)) {
      TargetPlatform.iOS || TargetPlatform.android => true,
      _ => false,
    };
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _over = true),
      onExit: (_) => setState(() => _over = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.take,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: 8),
          child: part.surface(
            OneFace(
              fill: part.ground.fillColor(c),
              radius: 6,
              smooth: OneFace.running,
            ),
            child: SizedBox(
              // No taller than a line of the text.
              height: 21,
              width: touch ? 38 : null,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: touch ? 0 : 8),
                child: Center(
                  widthFactor: touch ? null : 1,
                  child: touch
                      ? IconTheme.merge(
                          data: IconThemeData(
                            color: c.ink,
                            size: 16,
                            applyTextScaling: false,
                          ),
                          child: part.theme.glyphs.build(
                            context,
                            RawGlyph.forward,
                          ),
                        )
                      : MediaQuery.withNoTextScaling(
                          child: Text(
                            'Tab',
                            style: part.theme.textTheme.caption.copyWith(
                              color: c.inkMuted,
                            ),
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

/// The line below a field, such as a text field, a select or a number.
class OneFieldLine extends StatefulWidget {
  /// A line below [child], in the states of [part].
  const OneFieldLine({
    super.key,
    required this.part,
    this.isBoxed = false,
    this.line,
    required this.child,
  });

  /// The field.
  final OnePart part;

  /// Whether a box around it has the line already.
  final bool isBoxed;

  /// The colour of the line from a style; null takes that of [part].
  final Color? line;

  /// What is on it.
  final Widget child;

  @override
  State<OneFieldLine> createState() => _OneFieldLineState();
}

class _OneFieldLineState extends State<OneFieldLine> {
  bool _over = false;

  @override
  Widget build(BuildContext context) => widget.isBoxed
      ? widget.child
      : MouseRegion(
          hitTestBehavior: HitTestBehavior.translucent,
          onEnter: (_) => setState(() => _over = true),
          onExit: (_) => setState(() => _over = false),
          child: _lined(context),
        );

  Widget _lined(BuildContext context) {
    final OneFieldLine(:part, :child) = widget;
    final c = part.colors;
    final fill = part.look.backgroundColor;
    final line = part.isError
        ? c.danger
        : part.isFocused
        ? c.ink
        : part.isDisabled
        ? c.off.withValues(alpha: 0.4)
        : _over
        ? c.inkMuted
        : c.off;
    final face = part.rimmedField(
      part.face(
        OneFace(fill: c.wash.withValues(alpha: 0), radius: 8, edgeWidth: 1),
        rim: false,
      ),
      says: part.isError || part.isFocused ? line : null,
      width: 2,
    );
    // A style's line goes round it, in place of the one under it.
    if (part.look.side != null || part.look.shadows != null) {
      return OneSurface(
        feel: part.feel,
        face: face.copyWith(line: 0),
        child: child,
      );
    }
    if (!part.isError && OneInRow.of(context)) {
      return fill == null
          ? child
          : part.surface(
              OneFace(fill: fill, radius: 8),
              rim: false,
              child: child,
            );
    }
    final field = OneSprung(
      value: part.isError || part.isFocused ? 2 : 1,
      motion: OneMotion.color,
      effects: true,
      builder: (context, width, child) => DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: part.isError
                  ? line
                  : widget.line ?? face.rim?.color ?? line,
              width: width.clamp(1.0, 2.0),
            ),
          ),
        ),
        child: child,
      ),
      child: child,
    );
    // An app may give it a face.
    return fill == null
        ? field
        : part.surface(
            OneFace(fill: fill, radius: 8),
            rim: false,
            child: field,
          );
  }
}

/// Tells the text field in [child] to be a round box, as a search field is.
class OneFieldShape extends InheritedWidget {
  /// A field that is [height] high.
  const OneFieldShape({
    super.key,
    required this.height,
    this.floats = false,
    required super.child,
  });

  /// The height.
  final double height;

  /// Whether it is above a page.
  final bool floats;

  /// Its surface for [part].
  OneFace face(OnePart part) {
    final c = part.colors;
    return part.rimmedField(
      part
          .face(
            OneFace(
              fill: floats
                  ? c.card
                  : part.ground.isPage
                  ? part.ground.cardColor(c)
                  : part.ground.fillColor(c),
              radius: 100,
              edge: !floats && part.ground.isPage ? c.rule : null,
              edgeWidth: !floats && part.ground.isPage ? 0.7 : 0,
              through: floats ? OneFace.barThrough : 0,
              lift: floats ? OneLift.low : OneLift.none,
            ),
            rim: false,
          )
          // The caret says that it is used.
          .copyWith(line: 0),
      says: part.isError ? c.danger : null,
      width: 1,
    );
  }

  /// Those for the field at [context].
  static OneFieldShape? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OneFieldShape>();

  @override
  bool updateShouldNotify(OneFieldShape old) =>
      height != old.height || floats != old.floats;
}

/// The text of a field, and the hint while it is empty.
Widget oneEntry(
  RawTextFieldDetails details,
  OnePart part,
  TextStyle words, {
  required String? hintText,
  required bool oneLine,
}) => Stack(
  children: [
    // Suggested words stand where the hint would.
    if (details.isEmpty && details.suggested == null && hintText != null)
      Positioned.fill(
        child: ExcludeSemantics(
          child: Text(
            hintText,
            style: words.copyWith(
              color: part.isDisabled ? part.colors.inkOff : part.colors.hint,
            ),
            maxLines: oneLine ? 1 : null,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    details.editableText,
  ],
);

// [words] in the direction of their own first letter, whatever the field's:
// "https://" stays as written from right to left.
String _apart(String words) => '${Unicode.FSI}$words${Unicode.PDI}';
