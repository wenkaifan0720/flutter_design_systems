/// A text field and what stands beside its text in one frame. Not exported.
library;

import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../components/icon_button.dart';
import '../components/pressable.dart';
import '../glyphs.dart';
import '../localizations.dart';
import '../shapes.dart';
import '../theme.dart';
import 'cap_label.dart';
import 'controls.dart';
import 'field.dart';
import 'give_way_row.dart';
import 'kit_paint.dart';
import 'message_reveal.dart';
import 'styled.dart';
import 'tap_band.dart';
import 'text_entry.dart';

/// A text field with [prefix] and [suffix] behind hairlines in its frame, its
/// label above and its help or error text below.
class MinimalFieldGroup extends StatelessWidget {
  /// A group around a text field.
  const MinimalFieldGroup({
    super.key,
    required this.controller,
    required this.focusNode,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.prefix,
    this.suffix,
    this.leading,
    this.trailing,
    this.mono = false,
    this.enabled = true,
    this.readOnly = false,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.autofillHints,
    this.textDirection,
    this.onChanged,
    this.onSubmitted,
    this.style,
    this.autofocus = false,
  });

  /// The text.
  final TextEditingController controller;

  /// The focus of the text.
  final FocusNode focusNode;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it; the border turns red.
  final String? errorText;

  /// Whether the label has an asterisk.
  final bool required;

  /// Before the text, behind a hairline: [MinimalFieldWords] or a
  /// [MinimalFieldButton].
  final Widget? prefix;

  /// After the text, as [prefix].
  final Widget? suffix;

  /// Something before the text and after [prefix].
  final Widget? leading;

  /// Something after the text and before [suffix].
  final Widget? trailing;

  /// Whether the text is in Geist Mono.
  final bool mono;

  /// Whether it can be used.
  final bool enabled;

  /// {@macro minimal.readOnly}
  final bool readOnly;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// The keyboard's action button.
  final TextInputAction? textInputAction;

  /// Rules for what can be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// What autofill can offer.
  final Iterable<String>? autofillHints;

  /// The direction of the frame and its text, where it isn't that of the
  /// language.
  final TextDirection? textDirection;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the keyboard's action button is pressed.
  final ValueChanged<String>? onSubmitted;

  /// Its style, over [MinimalComponentThemes.textField].
  final MinimalStyle? style;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final valueStyle = mono ? t.monoValue : t.body;
    final ink = enabled ? t.foreground : t.mutedForeground;
    // The group's resting style: its words' `textStyle` and the room
    // (`padding`) its line keeps from the rim.
    final rest = RawStyleOf([style, t.components.textField], const {});
    final room = rest.paddingIn(context);
    final direction = textDirection ?? Directionality.of(context);
    final rtl = direction == TextDirection.rtl;
    // Text or an icon at the edge of the group is where a text field's is. The
    // border is drawn round this and then kept clear once more.
    final edge = math.max(
      0.0,
      minimalFieldTextStart(context, style) -
          2 * rest.borderSide(t.border, t.borderWidth).width,
    );
    final startRoom = room == null
        ? prefix == null
              ? edge
              : MinimalFieldMetrics.inset
        : (rtl ? room.right : room.left);
    final endRoom = room == null
        ? trailing == null && suffix == null
              ? edge
              : MinimalFieldMetrics.inset
        : (rtl ? room.left : room.right);

    Widget field = MinimalBareTextField(
      controller: controller,
      focusNode: focusNode,
      autofocus: autofocus,
      enabled: enabled,
      readOnly: readOnly,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      inputFormatters: inputFormatters,
      autofillHints: autofillHints,
      textDirection: textDirection,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      style: rest.text(valueStyle, ink),
      hint: hintText,
      hintStyle: rest.text(valueStyle, t.mutedForeground),
    );
    // The line by its capitals: caret, hint and taps move with it.
    field = minimalCapLabel(field);

    // Something fixed behind a hairline; no grey well.
    Widget addOn(Widget content, {required bool start}) {
      final side = minimalLineSide(t.border, t.hairline);
      return DecoratedBox(
        decoration: BoxDecoration(
          border: BorderDirectional(
            end: start ? side : BorderSide.none,
            start: start ? BorderSide.none : side,
          ),
        ),
        child: DefaultTextStyle.merge(
          style: rest.text(valueStyle, t.mutedForeground),
          child: content,
        ),
      );
    }

    final before = prefix, after = suffix;
    final lead = leading, end = trailing;
    final tall =
        (rest.minimumSize?.height ??
            minimalGrownHeight(
              context,
              t.density.height(MinimalChromeMetrics.control),
            )) -
        // Its rim, and as much clear inside it.
        4 * t.borderWidth;
    // The field takes the room its add-ons leave; in a narrow column (or
    // at large text) the add-ons' words give way before the field drops
    // under a touch target's width, so the group never overflows.
    final cells = <Widget>[];
    final fixed = <int>{};
    void hold(Widget cell) {
      fixed.add(cells.length);
      cells.add(cell);
    }

    if (before != null) {
      // Heard after the field's name, as the words it is read with.
      cells.add(addOn(before, start: true));
    }
    hold(SizedBox.square(dimension: startRoom));
    if (lead != null) {
      hold(
        Center(
          child: IconTheme.merge(
            data: IconThemeData(size: rest.iconSize ?? MinimalIconSize.i16),
            child: lead,
          ),
        ),
      );
      hold(const SizedBox.square(dimension: MinimalSpacing.s8));
    }
    final grow = cells.length;
    cells.add(
      // The entry is the field's own element, which has the name and the help.
      Center(child: MinimalFieldTarget(node: false, child: field)),
    );
    if (end != null) {
      hold(const SizedBox.square(dimension: MinimalSpacing.s4));
      hold(
        // A button is as high as the group inside its rim, whatever its size
        // elsewhere.
        Center(
          child: ConstrainedBox(
            constraints: BoxConstraints.loose(
              Size(end is MinimalIconButton ? tall : double.infinity, tall),
            ),
            child: end,
          ),
        ),
      );
      hold(const SizedBox.square(dimension: MinimalSpacing.s2));
    } else {
      hold(SizedBox.square(dimension: endRoom));
    }
    if (after != null) {
      cells.add(addOn(after, start: false));
    }
    final row = IntrinsicHeight(
      child: MinimalGiveWayRow(
        stretch: true,
        fixed: fixed,
        grow: grow,
        growMin: minimalTapTargetHeight(context),
        children: cells,
      ),
    );

    final group = ListenableBuilder(
      listenable: focusNode,
      child: row,
      builder: (context, row) => RawInputGroup(
        focusNode: focusNode,
        enabled: enabled,
        isError: errorText != null || MinimalFieldErrorScope.of(context),
        child: row!,
        builder: (context, states, child) {
          final so = RawStyleOf([style, t.components.textField], states);
          final shape = so.outline(t, RawCorner.small);
          // The ring is the text's: a button in the frame shows its own.
          final within = enabled && focusNode.hasFocus;
          return Container(
            // A style's `fixedSize` and `maximumSize` hold the group as
            // `minimumSize` grows it.
            constraints: so.boxConstraints(
              BoxConstraints(
                minHeight:
                    so.minimumSize?.height ??
                    minimalGrownHeight(
                      context,
                      t.density.height(MinimalChromeMetrics.control),
                    ),
              ),
            ),
            decoration: minimalFrame(
              shape,
              fill:
                  so.backgroundColor ??
                  (states.off || readOnly ? t.sunken : t.card),
              side: so.borderSide(
                states.wrong
                    ? t.destructive
                    : within
                    ? t.ring
                    : t.border,
                t.borderWidth,
              ),
            ),
            foregroundDecoration: minimalFocusEdge(
              t,
              shown: within,
              invalid: states.wrong,
              shape: shape,
            ),
            child: minimalClip(
              // Right inside the side the frame draws (a style's own width).
              MinimalShapes.inset(
                shape,
                so.borderSide(t.border, t.borderWidth).width,
              ),
              child: Padding(
                padding:
                    EdgeInsets.all(
                      so.borderSide(t.border, t.borderWidth).width,
                    ) +
                    EdgeInsets.only(
                      top: room?.top ?? 0,
                      bottom: room?.bottom ?? 0,
                    ),
                child: child,
              ),
            ),
          );
        },
      ),
    );

    return minimalFramedField(
      context,
      label: labelText,
      helper: helperText,
      error: errorText,
      required: required,
      enabled: enabled,
      focusNode: focusNode,
      // At a finger the group stands in a band as tall as the floor, its
      // add-ons a finger wide.
      child: minimalTapStrip(
        context,
        Directionality(textDirection: direction, child: group),
      ),
    );
  }
}

/// Fixed words in a [MinimalFieldGroup].
class MinimalFieldWords extends StatelessWidget {
  /// Shows [text], which a screen reader reads as [semanticsLabel].
  const MinimalFieldWords(this.text, {super.key, this.semanticsLabel});

  /// What is shown.
  final String text;

  /// What is heard in place of [text].
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) => Container(
    alignment: Alignment.center,
    padding: const EdgeInsets.symmetric(horizontal: MinimalFieldMetrics.inset),
    // On the typed text's capitals, as the field beside it is.
    child: minimalCapLabel(
      Text(
        text,
        semanticsLabel: semanticsLabel,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
      ),
    ),
  );
}

/// A button in a [MinimalFieldGroup] that opens a list, such as of countries.
class MinimalFieldButton extends StatefulWidget {
  /// A button that says [text], and [semanticLabel] to a screen reader.
  const MinimalFieldButton(
    this.text, {
    super.key,
    required this.semanticLabel,
    required this.open,
  });

  /// What it says.
  final String text;

  /// What a screen reader reads in place of [text].
  final String semanticLabel;

  /// Opens the list beside the button, at the context it is given, until it is
  /// closed; null disables the button.
  final Future<void> Function(BuildContext button)? open;

  @override
  State<MinimalFieldButton> createState() => _MinimalFieldButtonState();
}

class _MinimalFieldButtonState extends State<MinimalFieldButton> {
  bool _isOpen = false;

  Future<void> _open() async {
    if (_isOpen) return;
    setState(() => _isOpen = true);
    await widget.open?.call(context);
    if (mounted) setState(() => _isOpen = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final enabled = widget.open != null;
    return RawOpener(
      isOpen: _isOpen,
      child: MinimalPressable(
        onPressed: enabled ? _open : null,
        enabled: enabled,
        semanticLabel: widget.semanticLabel,
        shape: t.shapes.small,
        // The frame around it cuts off what is outside.
        focusInside: true,
        child: ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsetsDirectional.only(
              start: MinimalFieldMetrics.inset,
              end: MinimalSpacing.s8,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: minimalCapLabel(
                    Text(
                      widget.text,
                      style: TextStyle(
                        color: enabled ? t.foreground : t.mutedForeground,
                      ),
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox.square(dimension: MinimalSpacing.s4),
                MinimalGlyph(
                  RawGlyph.dropdown,
                  size: MinimalIconSize.i14,
                  color: t.textTertiary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// [child] with its label above and its help or error text below.
Widget minimalFramedField(
  BuildContext context, {
  required String? label,
  required String? helper,
  required String? error,
  required bool enabled,
  required Widget child,
  FocusNode? focusNode,
  bool required = false,
}) {
  final t = context.minimalTheme;
  final column = RawInputDecorator(
    labelText: label,
    helperText: helper,
    errorText: error,
    required: required,
    requiredHint: MinimalLocalizations.of(context).required,
    enabled: enabled,
    focusNode: focusNode,
    child: child,
    builder: (context, parts) {
      final name = parts.label;
      final message = parts.error ?? parts.helper;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (name != null) ...[
            DefaultTextStyle.merge(
              style: t.caption.medium.c(t.foreground),
              child: parts.required
                  ? Row(
                      children: [
                        Flexible(child: name),
                        ExcludeSemantics(
                          child: Text(
                            ' *',
                            style: t.caption.medium.c(t.textTertiary),
                          ),
                        ),
                      ],
                    )
                  : name,
            ),
            const SizedBox.square(dimension: MinimalChromeMetrics.iconGap),
          ],
          parts.control,
          // The line grows open and fades in (and out), never jumps.
          MinimalMessageReveal(
            id: parts.errorText,
            child: !(message != null)
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.only(
                      top: MinimalChromeMetrics.iconGap,
                    ),
                    child: DefaultTextStyle.merge(
                      style: t.caption.c(
                        parts.errorText != null
                            ? t.destructiveText
                            : t.mutedForeground,
                      ),
                      child: message,
                    ),
                  ),
          ),
        ],
      );
    },
  );
  return enabled ? column : Opacity(opacity: t.disabledOpacity, child: column);
}
