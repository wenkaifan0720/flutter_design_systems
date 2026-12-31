import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../icons/marks.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/metrics.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'compact.dart';
import 'field.dart';
import 'in_field.dart';

/// A text field.
///
/// On a phone it has no box, and its label is above the text. Put several into
/// an [AntForm].
///
/// With an [errorText], or an error from its [validator], it is red and shows
/// the error below it.
///
/// ```dart
/// AntInput(
///   labelText: 'Email',
///   keyboardType: TextInputType.emailAddress,
///   errorText: missing ? 'Add the part after the @' : null,
///   onChanged: check,
/// )
/// ```
///
/// {@category Inputs}
class AntInput extends StatefulWidget {
  /// A text field. Set [maxLines] for more than one line.
  const AntInput({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.prefix,
    this.suffix,
    this.allowClear = false,
    this.showCount = false,
    this.size,
    this.variant,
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
    this.autofocus = false,
    this.maxLines = 1,
    this.minLines,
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

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// What is before the text, such as an icon or a currency.
  final Widget? prefix;

  /// What is after the text, such as a unit, an icon or an [AntButton].
  final Widget? suffix;

  /// Whether a button that deletes the text is shown when there is some.
  final bool allowClear;

  /// Whether it shows the number of characters, and [maxLength] if it is set.
  final bool showCount;

  /// The size on a desktop; when null, that of its form, or [AntSize.middle]
  /// without one.
  final AntSize? size;

  /// How the field looks; when null, as in its form.
  final AntFieldVariant? variant;

  /// Called with the text when it changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user presses Enter, or the button for done
  /// on an on-screen keyboard.
  final ValueChanged<String>? onSubmitted;

  /// Called when the user presses Enter, or the button for done on an on-screen
  /// keyboard. The field then keeps the focus.
  final VoidCallback? onEditingComplete;

  /// The type of the on-screen keyboard, such as one for numbers.
  final TextInputType? keyboardType;

  /// What the button for done on an on-screen keyboard says.
  final TextInputAction? textInputAction;

  /// Which letters the on-screen keyboard writes as capitals.
  final TextCapitalization textCapitalization;

  /// Whether the text is hidden, for a password.
  final bool obscureText;

  /// What the device can fill in, such as an e-mail address.
  final Iterable<String>? autofillHints;

  /// Change or limit the text while it is typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the text can only be read and copied.
  final bool readOnly;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The most lines it shows before it scrolls; null grows with the text.
  final int? maxLines;

  /// The least lines it shows.
  final int? minLines;

  /// The most characters; null for no limit.
  final int? maxLength;

  /// A whole text that starts with what the user typed. The rest is shown after
  /// the cursor, and the Tab key, or a button on a phone, takes it. Null for
  /// none.
  final String? suggestion;

  /// Builds the menu for selected text, with actions such as copy and paste.
  final EditableTextContextMenuBuilder? contextMenuBuilder;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [AntThemeData.inputStyle].
  final AntStyle? style;

  /// Checks the text in a Flutter [Form] and returns the error, or null when it
  /// is good.
  final FormFieldValidator<String>? validator;

  /// Called with the text when the [Form] is saved.
  final FormFieldSetter<String>? onSaved;

  /// When [validator] checks the text without being asked.
  final AutovalidateMode? autovalidateMode;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  @override
  State<AntInput> createState() => _AntInputState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'read only'))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

class _AntInputState extends State<AntInput> {
  TextEditingController? _ownText;
  FocusNode? _ownFocus;

  TextEditingController get _text =>
      widget.controller ?? (_ownText ??= TextEditingController());

  FocusNode get _focus =>
      widget.focusNode ?? (_ownFocus ??= FocusNode(debugLabel: 'AntInput'));

  @override
  void didUpdateWidget(AntInput old) {
    super.didUpdateWidget(old);
    if (widget.controller != null) {
      _ownText?.dispose();
      _ownText = null;
    }
    if (widget.focusNode != null) {
      _ownFocus?.dispose();
      _ownFocus = null;
    }
  }

  @override
  void dispose() {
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
    final size = AntFormScope.sizeOf(context, widget.size);
    final variant = AntFormScope.variantOf(context, widget.variant);
    final layers = antFieldLayers(
      widget.style,
      AntTheme.of(context).inputStyle,
      variant,
    );
    final part = AntPart(context, layers, {
      if (!widget.enabled) WidgetState.disabled,
    }, size: size);
    final style = antEntryStyle(part);
    return antField(
      size: size,
      // One node for the name and the entry: it stays the same node as a
      // cross comes and goes at the end of the field.
      labelText: widget.labelText ?? widget.semanticLabel,
      showsLabel: widget.labelText != null,
      helperText: widget.helperText,
      errorText: errorText,
      required: widget.required,
      enabled: widget.enabled,
      focusNode: _focus,
      child: RawTextField(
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
        suggestionStyle: TextStyle(color: part.colors.textTertiary),
        suggestionButtonBuilder: (context, take) => AntTakeButton(take: take),
        onChanged: onChanged,
        onSubmitted: widget.onSubmitted,
        onEditingComplete: widget.onEditingComplete,
        contextMenuBuilder: widget.contextMenuBuilder,
        style: style,
        cursorColor: part.isMobile ? part.colors.primary.base : style.color!,
        cursorWidth: part.isMobile ? 2 : 1,
        builder: (context, details) => AntEntryBox(
          details: details,
          layers: layers,
          size: size,
          variant: variant,
          hintText: widget.hintText,
          multiline: widget.maxLines != 1,
          prefix: widget.prefix,
          suffix: widget.suffix,
          count: widget.showCount
              ? ListenableBuilder(
                  listenable: _text,
                  builder: (context, _) {
                    final used = _text.text.characters.length;
                    final most = widget.maxLength;
                    return Text(most == null ? '$used' : '$used / $most');
                  },
                )
              : null,
          onClear: !widget.allowClear || widget.readOnly
              ? null
              : () {
                  _text.clear();
                  onChanged?.call('');
                },
        ),
      ),
    );
  }
}

/// The style of the text in a field.
TextStyle antEntryStyle(AntPart part) {
  // A phone's fields are pale as a whole when they are off.
  final phone = part.isMobile;
  return part.text(
    phone ? part.type.large : part.words,
    part.ink(phone ? part.colors.text : part.inkOwn),
  );
}

/// The box of a field, with its text and what is beside it.
class AntEntryBox extends StatefulWidget {
  /// A box for the text of [details].
  const AntEntryBox({
    super.key,
    required this.details,
    required this.layers,
    required this.size,
    required this.variant,
    required this.hintText,
    this.multiline = false,
    this.prefix,
    this.suffix,
    this.count,
    this.onClear,
    this.corners,
    this.textAlign = TextAlign.start,
  });

  /// The text and the states of the field.
  final RawTextFieldDetails details;

  /// The styles; the first one wins.
  final AntLayers layers;

  /// The size.
  final AntSize size;

  /// How the box looks.
  final AntFieldVariant variant;

  /// Shown while it is empty.
  final String? hintText;

  /// Whether it has several lines.
  final bool multiline;

  /// What is before the text.
  final Widget? prefix;

  /// What is after the text.
  final Widget? suffix;

  /// The number of characters, as a text.
  final Widget? count;

  /// Deletes the text; null shows no button for it.
  final VoidCallback? onClear;

  /// The corners, when they aren't those of its size, such as beside a button.
  final BorderRadius? corners;

  /// The alignment of [hintText].
  final TextAlign textAlign;

  @override
  State<AntEntryBox> createState() => _AntEntryBoxState();
}

class _AntEntryBoxState extends State<AntEntryBox> {
  // Whether the keyboard brought the focus: a phone's field without a box
  // shows a ring then.
  late final RawFocusShown _ring;
  bool _was = false;

  bool get _focused =>
      widget.details.states.contains(WidgetState.focused) &&
      !widget.details.states.contains(WidgetState.disabled);

  @override
  void initState() {
    super.initState();
    _ring = RawFocusShown((_) {
      if (mounted) setState(() {});
    });
    _was = _focused;
    if (_was) _ring.onFocusChange(true);
  }

  @override
  void didUpdateWidget(AntEntryBox old) {
    super.didUpdateWidget(old);
    if (_focused == _was) return;
    _was = _focused;
    // Outside the build that brought the news.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _ring.onFocusChange(_was);
    });
  }

  @override
  void dispose() {
    _ring.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final part = AntPart(
      context,
      widget.layers,
      widget.details.states,
      size: widget.size,
    );
    final style = antEntryStyle(part);
    final entry = antEntry(
      widget.details,
      part,
      style,
      hintText: widget.hintText,
      oneLine: !widget.multiline,
      textAlign: widget.textAlign,
    );
    return part.isMobile
        ? _phone(context, part, style, entry)
        : _box(part, style, entry);
  }

  Widget _aside(AntPart part, TextStyle style, Widget child, {Color? color}) {
    final ink = part.iconInk(color ?? antAside(part));
    return AntWords(
      style: style.copyWith(color: ink),
      icon: ink,
      iconSize: part.look.iconSize ?? style.fontSize,
      child: child,
    );
  }

  Widget? _cross(AntPart part, {required double size, required Color color}) {
    final clear = widget.onClear;
    if (clear == null) return null;
    final shows = !widget.details.isEmpty && !part.isDisabled;
    // It keeps its room, so that the text does not move as it comes.
    return Visibility.maintain(
      visible: shows,
      child: AntClearCross(size: size, color: color, onPressed: clear),
    );
  }

  Widget _box(AntPart part, TextStyle style, Widget entry) {
    final c = part.colors;
    final active = _focused;
    final line = style.fontSize! * style.height!;
    final face = AntJoint.faceOf(
      part,
      antFieldFace(part, variant: widget.variant, active: active),
    );
    final corners = widget.corners;
    final count = widget.count;
    final note = style.copyWith(color: c.textTertiary);
    final least = part.look.minimumSize;
    final cross = _cross(
      part,
      size: part.type.small.fontSize!,
      color: c.textQuaternary,
    );
    final room = part.padding(
      EdgeInsets.symmetric(
        horizontal: antFieldEdge(part, widget.variant),
        vertical: (part.height - line).clamp(0, 99) / 2,
      ),
    );
    // What stands beside the words has the middle of their first line and is no
    // higher than a field of one line, a button too.
    final high =
        MediaQuery.textScalerOf(context).scale(style.fontSize!) *
            style.height! +
        room.vertical;
    // The same space after a button with a surface as above it, however large
    // the area is that can be pressed.
    final own = widget.suffix;
    final faced = antHasFace(own);
    final sign = faced && (own! as AntButton).child == null;
    final after = faced ? AntInField.endOf(high, part.height) : null;
    final rtl = part.direction == TextDirection.rtl;
    Widget beside(
      Widget child, {
      double most = double.infinity,
      bool atEnd = false,
    }) => ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: widget.multiline ? high : 0,
        maxHeight: high,
        maxWidth: most,
      ),
      child: AntInField(
        most: high - 8,
        atEnd: atEnd,
        child: Center(widthFactor: 1, heightFactor: 1, child: child),
      ),
    );
    final box = AntSurface(
      face: corners == null || face.corners != null
          ? face
          : face.copyWith(corners: corners),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: least?.width ?? 0,
          minHeight: least?.height ?? part.height,
        ),
        child: Padding(
          padding: EdgeInsets.only(
            left: rtl ? after ?? room.left : room.left,
            right: rtl ? room.right : after ?? room.right,
          ),
          child: Row(
            crossAxisAlignment: widget.multiline
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              if (widget.prefix case final own?)
                beside(
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 4),
                    child: _aside(part, style, own),
                  ),
                ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(top: room.top, bottom: room.bottom),
                  child: entry,
                ),
              ),
              if (cross != null)
                AntReach(
                  child: beside(
                    Padding(
                      padding: const EdgeInsetsDirectional.only(start: 4),
                      child: cross,
                    ),
                  ),
                ),
              if (count != null)
                beside(
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 4),
                    child: ExcludeSemantics(
                      child: DefaultTextStyle(style: note, child: count),
                    ),
                  ),
                ),
              if (own != null)
                AntReach(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(start: 4),
                    child: beside(
                      _aside(part, style, own),
                      most: sign ? high : double.infinity,
                      atEnd: faced,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    return antUnderline(
      part,
      variant: widget.variant,
      active: active,
      child: box,
    );
  }

  Widget _phone(
    BuildContext context,
    AntPart part,
    TextStyle style,
    Widget entry,
  ) {
    final c = part.colors;
    final count = widget.count;
    final cross = _cross(part, size: 15, color: c.textQuaternary);
    final row = Row(
      crossAxisAlignment: widget.multiline
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        if (widget.prefix case final own?)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: _aside(part, style, own),
          ),
        Expanded(child: entry),
        if (cross != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 8),
            child: cross,
          ),
        if (widget.suffix case final own?)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 8),
            // On a phone the field is as high as the button needs.
            child: AntInField(
              most: double.infinity,
              atEnd: antHasFace(own),
              child: _aside(part, style, own),
            ),
          ),
      ],
    );
    return antPale(
      part,
      AntSurface(
        face: part.rimmed(
          AntFace(
            fill: part.look.backgroundColor ?? c.container.withValues(alpha: 0),
            line: part.look.sideColor,
            radius: part.corners.base,
            corners: part.look.borderRadius?.resolve(part.direction),
            focus: _ring.value && _focused,
            focusGap: 3,
          ),
        ),
        child: Padding(
          padding: part.padding(EdgeInsets.zero),
          child: count == null
              ? row
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    row,
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        heightFactor: 1,
                        child: ExcludeSemantics(
                          child: DefaultTextStyle(
                            style: style.copyWith(color: c.textTertiary),
                            child: count,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// The text of a field, or [hintText] while it is empty.
Widget antEntry(
  RawTextFieldDetails details,
  AntPart part,
  TextStyle style, {
  required String? hintText,
  required bool oneLine,
  TextAlign textAlign = TextAlign.start,
}) => Stack(
  children: [
    if (details.isEmpty && hintText != null)
      Positioned.fill(
        child: ExcludeSemantics(
          child: Text(
            hintText,
            style: style.copyWith(color: part.colors.textQuaternary),
            textAlign: textAlign,
            maxLines: oneLine ? 1 : null,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    details.editableText,
  ],
);

/// The button that takes a suggested text: the word "Tab", or an arrow on a
/// phone.
class AntTakeButton extends StatefulWidget {
  /// A button that calls [take].
  const AntTakeButton({super.key, required this.take});

  /// Called when it is pressed.
  final VoidCallback take;

  @override
  State<AntTakeButton> createState() => _AntTakeButtonState();
}

class _AntTakeButtonState extends State<AntTakeButton> {
  bool _over = false;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, const [], const {});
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
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: _over ? c.fillSecondary : c.fillTertiary,
              borderRadius: BorderRadius.circular(part.corners.sm),
            ),
            child: SizedBox(
              // No taller than a line of the text.
              height: 18,
              width: touch ? 36 : null,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: touch ? 0 : 6),
                child: Center(
                  widthFactor: touch ? null : 1,
                  child: touch
                      ? AntIcon(
                          AntIcons.rightOutlined,
                          size: 12,
                          color: c.textSecondary,
                        )
                      : MediaQuery.withNoTextScaling(
                          child: Text(
                            'Tab',
                            style: part.type.small.copyWith(
                              fontSize: 11,
                              height: 1,
                              color: c.textSecondary,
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

/// The button that deletes the text of a field.
class AntClearCross extends StatelessWidget {
  /// A button in [size].
  const AntClearCross({
    super.key,
    required this.size,
    required this.color,
    required this.onPressed,
  });

  /// The width of the icon.
  final double size;

  /// The colour when it isn't hovered.
  final Color color;

  /// Called when it is pressed.
  final VoidCallback onPressed;

  @override
  // The field keeps the keyboard: Tab goes on to the next field, and Escape or
  // the backspace key empty this one.
  Widget build(BuildContext context) => ExcludeFocus(
    child: AntReach(
      child: RawButton(
        onPressed: onPressed,
        semanticLabel: RawWidgetsLocalizations.of(context).clearButtonTooltip,
        builder: (context, states, _) {
          final part = AntPart(context, const [], states);
          final c = part.colors;
          return AntWords(
            style: part.type.base.copyWith(
              color: part.isMobile
                  ? (part.isPressed ? c.textTertiary : color)
                  : part.pick(color, c.textTertiary, c.text),
            ),
            iconSize: size,
            child: Padding(
              padding: EdgeInsets.all(part.isMobile ? 4 : 0),
              child: AntIcon(
                part.isMobile
                    ? AntMarks.closeCircle
                    : AntIcons.closeCircleFilled,
              ),
            ),
          );
        },
      ),
    ),
  );
}

/// A field to search, with a button at its end. On a phone it is a grey field
/// with an icon.
///
/// ```dart
/// AntSearch(
///   hintText: 'Search tasks',
///   onSubmitted: search,
/// )
/// ```
///
/// {@category Inputs}
class AntSearch extends StatefulWidget {
  /// A field for a search.
  const AntSearch({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.semanticLabel,
    this.size,
    this.allowClear = true,
    this.showButton = true,
    this.enterButton = false,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.autofocus = false,
    this.style,
  });

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The name for a screen reader, when there is no [labelText]; "Search" in
  /// the app's language when null.
  final String? semanticLabel;

  /// The size on a desktop; when null, that of its form, or [AntSize.middle]
  /// without one.
  final AntSize? size;

  /// Whether a button that deletes the text is shown when there is some.
  final bool allowClear;

  /// Whether it has a button at its end on a desktop. Without it, an icon is
  /// before the text.
  final bool showButton;

  /// Whether that button is in the main colour.
  final bool enterButton;

  /// Called with the text when it changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text when Enter or the button is pressed.
  final ValueChanged<String>? onSubmitted;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [AntThemeData.inputStyle].
  final AntStyle? style;

  @override
  State<AntSearch> createState() => _AntSearchState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'off'))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

class _AntSearchState extends State<AntSearch> {
  TextEditingController? _own;
  FocusNode? _ownFocus;

  TextEditingController get _text =>
      widget.controller ?? (_own ??= TextEditingController());

  FocusNode get _focus =>
      widget.focusNode ?? (_ownFocus ??= FocusNode(debugLabel: 'AntSearch'));

  @override
  void didUpdateWidget(AntSearch old) {
    super.didUpdateWidget(old);
    if (widget.focusNode != null) {
      _ownFocus?.dispose();
      _ownFocus = null;
    }
    if (widget.controller != null) {
      _own?.dispose();
      _own = null;
    }
  }

  @override
  void dispose() {
    _own?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  void _clear() {
    _text.clear();
    widget.onChanged?.call('');
  }

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final size = AntFormScope.sizeOf(context, widget.size);
    final variant = AntFormScope.variantOf(context, null);
    final theme = AntTheme.of(context);
    final phone = theme.isMobile;
    final layers = antFieldLayers(
      widget.style,
      theme.inputStyle,
      // A phone's always has its box.
      phone ? AntFieldVariant.outlined : variant,
    );
    final part = AntPart(context, layers, {
      if (!widget.enabled) WidgetState.disabled,
    }, size: size);
    final joined = !phone && widget.showButton;
    final round = Radius.circular(part.radius);
    final style = phone
        ? part.text(
            part.type.base.copyWith(height: 19 / 15),
            part.ink(part.colors.text),
          )
        : antEntryStyle(part);
    final field = RawEscapeClears(
      child: RawTextField(
        controller: _text,
        focusNode: _focus,
        hintText: widget.hintText,
        enabled: widget.enabled,
        autofocus: widget.autofocus,
        textInputAction: TextInputAction.search,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        style: style,
        cursorColor: phone ? part.colors.primary.base : style.color!,
        cursorWidth: phone ? 2 : 1,
        builder: (context, details) => phone
            ? _phoneBox(context, details, layers, style)
            : AntEntryBox(
                details: details,
                layers: layers,
                size: size,
                variant: variant,
                hintText: widget.hintText,
                prefix: joined ? null : const AntIcon(AntIcons.searchOutlined),
                onClear: widget.allowClear ? _clear : null,
                corners: joined
                    ? BorderRadiusDirectional.horizontal(start: round)
                          .resolve(part.direction)
                    : null,
              ),
      ),
    );
    final whole = !joined
        ? field
        : Row(
            children: [
              // The text field is as high as its box for a screen reader, too.
              Expanded(child: Semantics(container: true, child: field)),
              // One line between them, not two.
              Transform.translate(
                offset: Offset(part.direction == TextDirection.ltr ? -1 : 1, 0),
                child: AntButton.icon(
                  type: widget.enterButton
                      ? AntButtonType.primary
                      : AntButtonType.standard,
                  size: size,
                  icon: const AntIcon(AntIcons.searchOutlined),
                  semanticLabel: words.searchFieldLabel,
                  style: AntStyle(
                    // It reaches the field's end, over the line it lies on.
                    minimumSize: WidgetStatePropertyAll(
                      Size(
                        part.height + (widget.enterButton ? 15 : 1),
                        part.height,
                      ),
                    ),
                    borderRadius: WidgetStatePropertyAll(
                      BorderRadiusDirectional.horizontal(end: round),
                    ),
                  ),
                  onPressed: !widget.enabled
                      ? null
                      : () => widget.onSubmitted?.call(_text.text),
                ),
              ),
            ],
          );
    return antField(
      size: size,
      labelText:
          widget.labelText ?? widget.semanticLabel ?? words.searchFieldLabel,
      showsLabel: widget.labelText != null,
      enabled: widget.enabled,
      focusNode: _focus,
      // The button is reached apart from the field.
      mergeSemantics: joined ? false : null,
      bare: true,
      child: whole,
    );
  }

  Widget _phoneBox(
    BuildContext context,
    RawTextFieldDetails details,
    AntLayers layers,
    TextStyle style,
  ) {
    final part = AntPart(context, layers, details.states);
    final c = part.colors;
    final active = part.isFocused && !part.isDisabled;
    return antPale(
      part,
      AntSurface(
        face: part.rimmed(
          AntFace(
            fill:
                part.look.backgroundColor ??
                (active ? c.container : c.fillTertiary),
            line: part.look.sideColor ?? (active ? c.primary.base : null),
            radius: part.corner(6),
            corners: part.look.borderRadius?.resolve(part.direction),
          ),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 32),
          child: Padding(
            padding: part.padding(
              const EdgeInsetsDirectional.only(start: 9, end: 9),
            ),
            child: Row(
              children: [
                AntIcon(
                  AntMarks.search,
                  size: part.look.iconSize ?? 16,
                  color: part.iconInk(c.textQuaternary),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Stack(
                    children: [
                      if (details.isEmpty && widget.hintText != null)
                        Positioned.fill(
                          child: ExcludeSemantics(
                            child: Text(
                              widget.hintText!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: style.copyWith(
                                color: active
                                    ? c.textQuaternary
                                    : c.textTertiary,
                              ),
                            ),
                          ),
                        ),
                      details.editableText,
                    ],
                  ),
                ),
                if (widget.allowClear && !details.isEmpty && widget.enabled)
                  AntClearCross(
                    size: 15,
                    color: c.textQuaternary,
                    onPressed: _clear,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
