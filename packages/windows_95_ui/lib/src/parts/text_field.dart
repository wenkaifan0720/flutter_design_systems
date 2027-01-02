import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/device_box.dart';
import '../grid/grid.dart';
import '../grid/sharp_text.dart';
import '../theme/fonts.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'editing.dart';
import 'field.dart';
import 'field_button.dart';
import 'scroll_bar.dart';
import 'selected_text.dart';

/// A text field, with a label above it if you give one.
///
/// With [maxLines] above 1 or null it has several lines.
///
/// ```dart
/// Win95TextField(labelText: 'Name:', onChanged: (value) => name = value)
/// ```
///
/// {@category Forms}
class Win95TextField extends StatefulWidget {
  /// A text field.
  const Win95TextField({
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
    this.contextMenuBuilder = Win95TextContextMenu.editable,
    this.statesController,
    this.style,
  });

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it. The letter after an `&` is its access key, as in a
  /// [Win95AccessText].
  final String? labelText;

  /// Grey text in it while it is empty, such as "Find a task". The fields of a
  /// desktop have a label instead.
  final String? hintText;

  /// What helps to fill in the field, below it.
  final String? helperText;

  /// What is wrong with the value, in red below the field instead of
  /// [helperText].
  final String? errorText;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// A picture inside its edge, before the text, such as a [Win95Icon].
  final Widget? leading;

  /// A picture or a button inside its edge, at the end.
  final Widget? trailing;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user presses Enter, or the button for done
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

  /// How the text could go on, in grey after the typed letters, such as
  /// `See you on Monday` for `See`: the whole text, as the field shows it only
  /// while it begins with what is typed. Tab or the button at its end takes it,
  /// and Escape hides it.
  final String? suggestion;

  /// Builds its menu, for a right click or for selected text; null for none.
  final EditableTextContextMenuBuilder? contextMenuBuilder;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [Win95ThemeData.textFieldStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `padding`,
  /// `minimumSize` and `textStyle`.
  final Win95Style? style;

  @override
  State<Win95TextField> createState() => _Win95TextFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(IntProperty('maxLines', maxLines, defaultValue: 1));
  }
}

class _Win95TextFieldState extends State<Win95TextField> {
  TextEditingController? _ownController;
  FocusNode? _ownFocus;
  final ScrollController _scroll = ScrollController();
  final UndoHistoryController _undo = UndoHistoryController();

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  FocusNode get _focus =>
      widget.focusNode ??
      (_ownFocus ??= FocusNode(debugLabel: 'Win95TextField'));

  @override
  void dispose() {
    _ownController?.dispose();
    _ownFocus?.dispose();
    _scroll.dispose();
    _undo.dispose();
    super.dispose();
  }

  // What stands beside the text: words, such as a unit, a little quieter than it.
  Widget _beside(
    BuildContext context,
    Widget part,
    TextStyle style, {
    required bool disabled,
    required double above,
    required double below,
  }) {
    if (part is! Text && part is! Win95InFieldLine) return part;
    final c = Win95Theme.of(context).colors;
    return Padding(
      padding: EdgeInsets.only(top: above, bottom: below),
      child: part is! Text
          ? part
          : win95Label(
              context,
              part,
              style: style,
              color: disabled ? c.disabledText : c.secondaryText,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final disabled = !widget.enabled;
    final touched = Win95Theme.isTouched(context);
    final layers = [widget.style, theme.textFieldStyle];
    final steady = Win95StyleOf(layers, {if (disabled) WidgetState.disabled});
    final style = steady.text(theme.textTheme.body);
    final ink =
        steady.foregroundColor ?? (disabled ? c.disabledText : c.fieldText);
    // In a device box a length is in device pixels: the caret is one pixel wide
    // and as high as a line.
    final block = Win95DeviceBox.blockScale(style, grid.devicePixelRatio);
    final line =
        (style.fontSize ?? win95FontSize) *
        (style.height ?? win95Line / win95FontSize) *
        grid.devicePixelRatio /
        block;
    final sharp = isWin95Font(style.fontFamily) && ink.a == 1;
    final platform = RawPlatformScope.of(context);
    final apple =
        platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;
    final scrolls =
        widget.maxLines != 1 &&
        switch (platform) {
          TargetPlatform.macOS ||
          TargetPlatform.windows ||
          TargetPlatform.linux => true,
          _ => false,
        };
    final field = RawTextField(
      controller: _controller,
      focusNode: _focus,
      statesController: widget.statesController,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      textAlign: widget.textAlign,
      obscureText: widget.obscureText,
      obscuringCharacter: '*',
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
      // Flutter draws an Apple caret two pixels taller than asked and centres
      // it.
      cursorHeight: line - (apple ? 2 : 0),
      cursorRadius: Radius.zero,
      cursorOpacityAnimates: false,
      cursorOffset: Offset.zero,
      cursorColor: ink,
      selectionColor: const Color(0x00000000),
      scrollController: _scroll,
      undoController: _undo,
      contextMenuBuilder: switch (widget.contextMenuBuilder) {
        final menu? => (context, field) => win95UnscaledMenu(
          field,
          menu(context, field),
        ),
        null => null,
      },
      selectionControls: win95SelectionControls(
        context,
        scale: block / grid.devicePixelRatio,
      ),
      magnifierConfiguration: Win95TextMagnifier.configuration,
      builder: (context, details) {
        final states = details.states;
        final look = Win95StyleOf(layers, states);
        final bare = Win95FieldInFrame.isIn(context);
        final room = bare
            ? (left: 0, top: 0, right: 0, bottom: 0)
            : look.pixelPadding(grid, Directionality.of(context)) ??
                  (touched
                      ? (left: 12, top: 3, right: 12, bottom: 5)
                      : (left: 3, top: 3, right: 3, bottom: 5));
        final unit = grid.unit;
        final (above, below) = win95RoomAbout(
          context,
          win95LineOf(context, style),
          room.top,
          room.bottom,
        );
        // The bar of several lines stands at the edge, which is two pixels wide.
        final edge = scrolls ? 2 : 0;
        final leading = widget.leading;
        final hint = details.hintText;
        final rtl = Directionality.of(context) == TextDirection.rtl;
        int side(int room, {required bool starts}) =>
            leading != null && starts ? 0 : math.max(0, room - edge);
        Widget words = details.editableText;
        if (hint != null) {
          words = RawTextFieldHint(
            field: details,
            fadeDuration: Duration.zero,
            hint: Text(
              hint,
              maxLines: widget.maxLines,
              overflow: TextOverflow.ellipsis,
              textAlign: widget.textAlign,
              style: style.copyWith(
                color: disabled ? c.disabledText : c.secondaryText,
              ),
            ),
          );
        }
        Widget text = Padding(
          padding: EdgeInsets.fromLTRB(
            side(room.left, starts: !rtl) * unit,
            math.max(0, above - edge) * unit,
            side(room.right, starts: rtl) * unit,
            math.max(0, below - edge) * unit,
          ),
          child: Win95DeviceUnits(
            style: style,
            child: Win95SelectedText(
              controller: _controller,
              scroll: _scroll,
              color: c.selection,
              shown: details.focused,
              turnsLetters: !c.isDark,
              child: ScrollConfiguration(
                behavior: const _NoBars(),
                child: sharp ? Win95SharpText(child: words) : words,
              ),
            ),
          ),
        );
        // A screen reader finds all of it, not only the line of letters.
        text = RawTapTargetPadding(
          minSize: Size.zero,
          // With something beside it, its name lies on the text alone.
          mergeSemantics:
              !Win95FieldWithArrows.isIn(context) &&
              widget.leading == null &&
              widget.trailing == null,
          child: text,
        );
        if (bare) return text;
        if (scrolls) {
          text = Padding(
            padding: EdgeInsets.all(edge * unit),
            child: Win95ScrollFrame(controller: _scroll, child: text),
          );
        }
        final trailing = widget.trailing;
        return Win95Paint(
          minSize: look.pixelMinimumSize(grid) ?? (21, 21),
          painter: (canvas) => canvas
            ..rect(
              0,
              0,
              canvas.width,
              canvas.height,
              look.backgroundColor ?? (disabled ? c.face : c.field),
            )
            ..edge(Win95Edge.field, c),
          child: trailing == null && leading == null
              ? text
              : Row(
                  children: [
                    if (leading != null)
                      win95Padding(
                        context,
                        _beside(
                          context,
                          leading,
                          style,
                          disabled: disabled,
                          above: above * unit,
                          below: below * unit,
                        ),
                        start: leading is Win95AtFieldEdge
                            ? 2
                            : touched
                            ? 10
                            : 5,
                        end: touched ? 8 : 4,
                      ),
                    Expanded(child: text),
                    if (trailing is Win95AtFieldEdge) ...[
                      trailing,
                      SizedBox(width: 2 * unit),
                    ] else if (trailing != null)
                      win95Padding(
                        context,
                        _beside(
                          context,
                          trailing,
                          style,
                          disabled: disabled,
                          above: above * unit,
                          below: below * unit,
                        ),
                        start: touched ? 8 : 4,
                        end: touched ? 12 : 5,
                      ),
                  ],
                ),
        );
      },
    );
    // Its name and its error are round it.
    final name = widget.labelText == null ? widget.semanticLabel : null;
    // The text keeps its node while what stands beside it comes and goes.
    Widget named(Widget field) => name == null
        ? field
        : RawInputDecorator(
            labelText: name,
            builder: (context, parts) => parts.control,
            child: field,
          );
    if (Win95FieldWithArrows.isIn(context) &&
        widget.labelText == null &&
        widget.helperText == null &&
        widget.errorText == null) {
      return named(field);
    }
    return named(
      Win95Field(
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

// What takes the suggested words: the name of the key, or an arrow for a finger.
class _TakeButton extends StatelessWidget {
  const _TakeButton({required this.take});

  final VoidCallback take;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final style = theme.textTheme.body;
    final line = win95LineOf(context, style);
    final times = win95TimesOf(context, style);
    final touched = Win95Theme.isTouched(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: take,
      child: win95Padding(
        context,
        Win95Paint(
          // No taller than a line of the text.
          size: (
            touched ? 36 * times : win95WidthOf(context, 'Tab', style) + 6,
            line,
          ),
          painter: (canvas) {
            final w = canvas.width, h = canvas.height;
            canvas
              ..rect(0, 0, w, h, c.face)
              ..outline(0, 0, w, h, c.shadow);
            if (touched) {
              canvas.bitmap(
                win95ArrowBeside,
                (w - win95ArrowBeside.width * times) ~/ 2,
                (h - win95ArrowBeside.height * times) ~/ 2,
                c.text,
                times: times,
                directional: true,
              );
            }
          },
          child: touched
              ? null
              : win95Padding(
                  context,
                  win95Label(
                    context,
                    const Text('Tab', textDirection: TextDirection.ltr),
                    style: style,
                    color: c.text,
                  ),
                  start: 3,
                ),
        ),
        start: 6,
      ),
    );
  }
}

/// Says that the field in [child] has little arrows beside it, and is one control
/// with them for a screen reader.
class Win95FieldWithArrows extends InheritedWidget {
  /// The field in [child] is a part of another control.
  const Win95FieldWithArrows({super.key, required super.child});

  /// Whether the field at [context] is one.
  static bool isIn(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Win95FieldWithArrows>() !=
      null;

  @override
  bool updateShouldNotify(Win95FieldWithArrows oldWidget) => false;
}

/// Draws the text fields in [child] without an edge, for a field that has one
/// round more than their text.
class Win95FieldInFrame extends InheritedWidget {
  /// Text fields without an edge.
  const Win95FieldInFrame({super.key, required super.child});

  /// Whether [context] is in one.
  static bool isIn(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Win95FieldInFrame>() != null;

  @override
  bool updateShouldNotify(Win95FieldInFrame oldWidget) => false;
}

// The field puts its bar beside the text itself.
class _NoBars extends ScrollBehavior {
  const _NoBars();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}
