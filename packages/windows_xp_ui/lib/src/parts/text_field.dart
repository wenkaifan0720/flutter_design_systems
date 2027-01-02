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
import 'field.dart';
import 'looks.dart';
import 'scroll_bar.dart';
import 'selected_text.dart';
import 'text_menu.dart';

/// A text field, with a label above it if you give one.
///
/// With [maxLines] above 1 or null it has several lines.
///
/// ```dart
/// WinXpTextField(labelText: 'Name:', onChanged: (value) => name = value)
/// ```
///
/// {@category Forms}
class WinXpTextField extends StatefulWidget {
  /// A text field.
  const WinXpTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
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
    this.contextMenuBuilder = WinXpTextContextMenu.editable,
    this.statesController,
    this.style,
  });

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it. The letter after an `&` is its access key, as in a
  /// [WinXpAccessText].
  final String? labelText;

  /// Grey text in it while it is empty, such as "Find a task". The fields of a
  /// desktop have a label instead.
  final String? hintText;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// A picture inside its edge, before the text, such as a [WinXpIcon].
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

  /// Builds its menu, for a right click or for selected text; null for none.
  final EditableTextContextMenuBuilder? contextMenuBuilder;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [WinXpThemeData.textFieldStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `padding`,
  /// `minimumSize` and `textStyle`.
  final WinXpStyle? style;

  @override
  State<WinXpTextField> createState() => _WinXpTextFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(IntProperty('maxLines', maxLines, defaultValue: 1));
  }
}

class _WinXpTextFieldState extends State<WinXpTextField> {
  TextEditingController? _ownController;
  FocusNode? _ownFocus;
  final ScrollController _scroll = ScrollController();
  final UndoHistoryController _undo = UndoHistoryController();

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  FocusNode get _focus =>
      widget.focusNode ??
      (_ownFocus ??= FocusNode(debugLabel: 'WinXpTextField'));

  @override
  void dispose() {
    _ownController?.dispose();
    _ownFocus?.dispose();
    _scroll.dispose();
    _undo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final grid = WinXpGrid.of(context);
    final disabled = !widget.enabled;
    final touched = WinXpTheme.isTouched(context);
    final layers = [widget.style, theme.textFieldStyle];
    final steady = WinXpStyleOf(layers, {if (disabled) WidgetState.disabled});
    final style = steady.text(theme.textTheme.body);
    final ink =
        steady.foregroundColor ?? (disabled ? c.disabledText : c.fieldText);
    // In a device box a length is in device pixels: the caret is one pixel wide
    // and as high as a line.
    final block = WinXpDeviceBox.blockScale(style, grid.devicePixelRatio);
    final line =
        (style.fontSize ?? winXpFontSize) *
        (style.height ?? winXpLine / winXpFontSize) *
        grid.devicePixelRatio /
        block;
    final sharp = isWinXpFont(style.fontFamily) && ink.a == 1;
    final apple =
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS;
    final scrolls =
        widget.maxLines != 1 &&
        switch (defaultTargetPlatform) {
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
        final menu? => (context, field) => winXpUnscaledMenu(
          field,
          menu(context, field),
        ),
        null => null,
      },
      builder: (context, details) {
        final states = details.states;
        final look = WinXpStyleOf(layers, states);
        final room =
            look.pixelPadding(grid, Directionality.of(context)) ??
            (touched
                ? (left: 12, top: 3, right: 12, bottom: 5)
                : (left: 3, top: 3, right: 3, bottom: 5));
        final unit = grid.unit;
        final (above, below) = winXpRoomAbout(
          context,
          winXpLineOf(context, style),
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
          child: WinXpDeviceUnits(
            style: style,
            child: WinXpSelectedText(
              controller: _controller,
              scroll: _scroll,
              color: c.selection,
              shown: details.focused,
              turnsLetters: !c.isDark,
              child: ScrollConfiguration(
                behavior: const _NoBars(),
                child: sharp ? WinXpSharpText(child: words) : words,
              ),
            ),
          ),
        );
        if (scrolls) {
          text = Padding(
            padding: EdgeInsets.all(edge * unit),
            child: WinXpScrollFrame(controller: _scroll, child: text),
          );
        }
        final trailing = widget.trailing;
        return WinXpPaint(
          minSize: look.pixelMinimumSize(grid) ?? (21, 21),
          painter: (canvas) => winXpFieldBox(
            canvas,
            c,
            disabled: disabled,
            surface: look.backgroundColor,
          ),
          child: trailing == null && leading == null
              ? text
              : Row(
                  children: [
                    if (leading != null)
                      winXpPadding(
                        context,
                        leading,
                        start: touched ? 10 : 5,
                        end: touched ? 8 : 4,
                      ),
                    Expanded(child: text),
                    ?trailing,
                    if (trailing != null) SizedBox(width: 2 * unit),
                  ],
                ),
        );
      },
    );
    final name = widget.semanticLabel;
    return WinXpField(
      labelText: widget.labelText,
      enabled: widget.enabled,
      focusNode: _focus,
      child: widget.labelText == null && name != null
          ? Semantics(label: name, child: field)
          : field,
    );
  }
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
