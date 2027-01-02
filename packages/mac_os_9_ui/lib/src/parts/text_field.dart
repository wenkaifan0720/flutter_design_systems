import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../grid/device_box.dart';
import '../grid/grid.dart';
import '../grid/row.dart';
import '../grid/sharp_text.dart';
import '../theme/colors.dart';
import '../theme/fonts.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'icon.dart';
import 'selected_text.dart';
import 'window_scope.dart';

/// A text field, with a label above it if you give one.
///
/// With [maxLines] above 1 or null it has several lines.
///
/// ```dart
/// MacOs9TextField(labelText: 'Name:', onChanged: (value) => name = value)
/// ```
///
/// {@category Forms}
class MacOs9TextField extends StatefulWidget {
  /// A text field.
  const MacOs9TextField({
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
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.textAlign = TextAlign.start,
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
    this.statesController,
    this.style,
  });

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it. In a dialog the label stands before it: see
  /// [MacOs9Field].
  final String? labelText;

  /// Grey text in it while it is empty, such as "Find a task". The fields of a
  /// desktop have a label instead.
  final String? hintText;

  /// What helps to fill in the field, in small letters under it.
  final String? helperText;

  /// What is wrong with the text, in red under the field instead of
  /// [helperText].
  final String? errorText;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// Something before the text, such as an icon.
  final Widget? leading;

  /// Something after the text, such as a small button.
  final Widget? trailing;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user presses Return, or the button for done
  /// on an on-screen keyboard.
  final ValueChanged<String>? onSubmitted;

  /// Called when the user submits the text, before [onSubmitted].
  final VoidCallback? onEditingComplete;

  /// The kind of keyboard to show, such as one for numbers.
  final TextInputType? keyboardType;

  /// What the button for done on an on-screen keyboard says and does.
  final TextInputAction? textInputAction;

  /// How text is capitalised while typing.
  final TextCapitalization textCapitalization;

  /// How the text is aligned.
  final TextAlign textAlign;

  /// Whether the text is hidden.
  final bool obscureText;

  /// What autofill can fill in.
  final Iterable<String>? autofillHints;

  /// Rules for what can be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the text can be selected but not changed.
  final bool readOnly;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The most lines it grows to; null for no limit.
  final int? maxLines;

  /// The least lines it shows.
  final int? minLines;

  /// The most characters; null for no limit.
  final int? maxLength;

  /// How the text could go on, in pale letters after the typed ones, such as
  /// `See you on Monday` for `See`: the whole text, as the field shows it only
  /// while it begins with what is typed. Tab or the arrow at its end takes it, and
  /// Escape hides it.
  final String? suggestion;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [MacOs9ThemeData.textFieldStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `padding`,
  /// `minimumSize` and `textStyle`.
  final MacOs9Style? style;

  @override
  State<MacOs9TextField> createState() => _MacOs9TextFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(StringProperty('suggestion', suggestion, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(IntProperty('maxLines', maxLines, defaultValue: 1));
  }
}

class _MacOs9TextFieldState extends State<MacOs9TextField> {
  TextEditingController? _ownController;
  FocusNode? _ownFocus;
  final ScrollController _scroll = ScrollController();

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  FocusNode get _focus =>
      widget.focusNode ??
      (_ownFocus ??= FocusNode(debugLabel: 'MacOs9TextField'));

  @override
  void dispose() {
    _ownController?.dispose();
    _ownFocus?.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final disabled = !widget.enabled;
    final layers = [widget.style, theme.textFieldStyle];
    final steady = MacOs9StyleOf(layers, {if (disabled) WidgetState.disabled});
    // With a finger there is room for the letters of lists in a long text.
    final style = steady.text(
      widget.maxLines != 1 && MacOs9Theme.isTouched(context)
          ? theme.textTheme.list
          : theme.textTheme.body,
    );
    // What is in a field stays as black when it is switched off.
    final ink = steady.foregroundColor ?? c.fieldText;
    // In a device box a length is in device pixels: the caret is one pixel wide
    // and as high as a line.
    final block = MacOs9DeviceBox.blockScale(style, grid.devicePixelRatio);
    final line =
        (style.fontSize ?? 12) *
        (style.height ?? 16 / 12) *
        grid.devicePixelRatio /
        block;
    final sharp = isMacOs9Font(style.fontFamily) && ink.a == 1;
    final tall =
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS;
    final field = RawTextField(
      controller: _controller,
      focusNode: _focus,
      statesController: widget.statesController,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      textAlign: widget.textAlign,
      obscureText: widget.obscureText,
      autofillHints: widget.autofillHints,
      inputFormatters: widget.inputFormatters,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      hintText: widget.hintText,
      maxLines: widget.maxLines,
      minLines: widget.minLines,
      maxLength: widget.maxLength,
      suggestion: widget.suggestion,
      suggestionStyle: TextStyle(color: c.secondaryText),
      suggestionButtonBuilder: (context, take) => _TakeButton(take: take),
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      onEditingComplete: widget.onEditingComplete,
      style: style.copyWith(color: ink),
      cursorWidth: grid.devicePixels / block,
      // On iOS and macOS Flutter draws the caret two pixels taller than asked
      // and centres it.
      cursorHeight: line - (tall ? 2 : 0),
      cursorRadius: Radius.zero,
      cursorOpacityAnimates: false,
      cursorOffset: Offset.zero,
      cursorColor: ink,
      selectionColor: const Color(0x00000000),
      scrollController: _scroll,
      builder: (context, details) {
        final states = details.states;
        final look = MacOs9StyleOf(layers, states);
        final touched = MacOs9Theme.isTouched(context);
        final room =
            look.pixelPadding(grid, Directionality.of(context)) ??
            (touched
                ? (left: 10, top: 4, right: 10, bottom: 4)
                : (left: 5, top: 4, right: 5, bottom: 4));
        final (above, below) = macOs9RoomAbout(
          context,
          macOs9LineOf(context, style),
          room.top,
          room.bottom,
        );
        final hint = details.hintText;
        final words = hint == null
            ? details.editableText
            : RawTextFieldHint(
                field: details,
                fadeDuration: Duration.zero,
                hint: Text(
                  hint,
                  maxLines: widget.maxLines,
                  overflow: TextOverflow.ellipsis,
                  textAlign: widget.textAlign,
                  style: style.copyWith(color: c.disabledText),
                ),
              );
        final MacOs9TextField(:leading, :trailing) = widget;
        final arrows = MacOs9FieldWithArrows.isIn(context);
        final Widget text = MacOs9DeviceUnits(
          style: style,
          child: MacOs9SelectedText(
            controller: _controller,
            scroll: _scroll,
            color: c.selection,
            shown: details.focused,
            child: sharp ? MacOs9SharpText(child: words) : words,
          ),
        );
        if (MacOs9FieldInFrame.isIn(context)) return text;
        Widget onLine(Widget part) => Padding(
          padding: EdgeInsets.only(
            top: grid.size(above),
            bottom: grid.size(below),
          ),
          child: part,
        );
        Widget beside(Widget part) => part is Text
            ? macOs9Label(
                part,
                style: style,
                color: disabled ? c.disabledText : c.secondaryText,
              )
            : part;
        final face = MacOs9Paint(
          minSize:
              look.pixelMinimumSize(grid) ??
              (24, arrows ? MacOs9FieldWithArrows.height : 24),
          painter: (canvas) => macOs9FieldFace(
            canvas,
            0,
            0,
            canvas.width,
            canvas.height,
            c,
            states: macOs9Shown(context, {
              ...states,
              if (RawInputDecorator.isErrorOf(context)) WidgetState.error,
            }),
            color: look.backgroundColor ?? c.field,
            rings: !arrows,
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              grid.size(room.left),
              0,
              grid.size(room.right),
              0,
            ),
            child: MacOs9Row(
              children: [
                if (leading != null)
                  onLine(
                    macOs9Padding(
                      context,
                      beside(leading),
                      end: touched ? 8 : 4,
                    ),
                  ),
                Expanded(child: onLine(text)),
                if (trailing != null)
                  // It may be higher than a line.
                  onLine(
                    MacOs9Align(
                      height: macOs9LineOf(context, style),
                      child: macOs9Padding(context, beside(trailing), start: 4),
                    ),
                  ),
              ],
            ),
          ),
        );
        // With little arrows the room for a finger is round both.
        return RawTapTargetPadding(
          minSize: arrows ? Size.zero : null,
          mergeSemantics: false,
          child: face,
        );
      },
    );
    return macOs9Named(
      widget.labelText == null ? widget.semanticLabel : null,
      MacOs9Field(
        labelText: widget.labelText,
        helperText: widget.helperText,
        errorText: widget.errorText,
        enabled: widget.enabled,
        focusNode: _focus,
        child: field,
      ),
    );
  }
}

/// Draws the sunk surface of a field over [w] by [h] pixels at [x], [y]. With
/// [rings] it has the lines of the focus, which reach a pixel further.
void macOs9FieldFace(
  MacOs9Canvas canvas,
  int x,
  int y,
  int w,
  int h,
  MacOs9Colors c, {
  Set<WidgetState> states = const {},
  required Color color,
  bool rings = true,
}) {
  final s = c.shades;
  final disabled = states.contains(WidgetState.disabled);
  canvas
    ..rect(x + 1, y + 1, w - 2, h - 2, color)
    ..outline(
      x + 1,
      y + 1,
      w - 2,
      h - 2,
      disabled
          ? s[5]
          : states.contains(WidgetState.error)
          ? c.error
          : s[0],
    );
  if (states.contains(WidgetState.focused)) {
    if (rings) {
      macOs9FocusLines(canvas, x + 1, y + 1, w - 2, h - 2, c.focus);
    }
  } else if (!disabled) {
    canvas
      ..rect(x, y, w - 1, 1, s[8])
      ..rect(x, y + 1, 1, h - 2, s[8])
      ..rect(x + w - 1, y + 1, 1, h - 1, s[15])
      ..rect(x + 1, y + h - 1, w - 2, 1, s[15]);
  }
}

/// Says that the field in [child] has little arrows beside it: it is a pixel
/// higher than others, and the lines of the focus are drawn round both.
class MacOs9FieldWithArrows extends InheritedWidget {
  /// The field in [child] draws no lines of the focus.
  const MacOs9FieldWithArrows({super.key, required super.child});

  /// The least height of the field, in pixels.
  static const int height = 25;

  /// Whether the field at [context] is one.
  static bool isIn(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MacOs9FieldWithArrows>() !=
      null;

  @override
  bool updateShouldNotify(MacOs9FieldWithArrows oldWidget) => false;
}

/// Says that the field in [child] is a part of something that draws the frame:
/// it has the text alone.
class MacOs9FieldInFrame extends InheritedWidget {
  /// The field in [child] has no frame of its own.
  const MacOs9FieldInFrame({super.key, required super.child});

  /// Whether the field at [context] is one.
  static bool isIn(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MacOs9FieldInFrame>() != null;

  @override
  bool updateShouldNotify(MacOs9FieldInFrame oldWidget) => false;
}

// What takes the suggestion: the key's name, or an arrow under a finger.
class _TakeButton extends StatelessWidget {
  const _TakeButton({required this.take});

  final VoidCallback take;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final touched = MacOs9Theme.isTouched(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: take,
      child: macOs9Padding(
        context,
        MacOs9Paint(
          // No taller than a line of the text.
          size: (touched ? 32 : 24, touched ? 18 : 12),
          painter: (canvas) {
            final w = canvas.width, h = canvas.height;
            canvas
              ..rect(0, 0, w, h, c.shades[14])
              ..outline(0, 0, w, h, c.disabledText);
            if (touched) {
              final arrow = MacOs9Icons.next.picture;
              canvas.picture(
                arrow,
                (w - arrow.width) ~/ 2,
                (h - arrow.height) ~/ 2,
                c,
                color: c.text,
                directional: true,
              );
            }
          },
          child: touched
              ? null
              : Center(
                  child: macOs9Label(
                    const Text('Tab', textScaler: TextScaler.noScaling),
                    style: theme.textTheme.caption.copyWith(
                      height: grid.size(10) / theme.textTheme.caption.fontSize!,
                    ),
                    color: c.text,
                  ),
                ),
        ),
        start: 6,
      ),
    );
  }
}
