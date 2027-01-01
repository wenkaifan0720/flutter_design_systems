import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show TextInputFormatter;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'focus_line.dart';
import 'text_field.dart' show weEntry, weWellFace;

/// A small button at the end of a field, such as to open a calendar.
///
/// ```dart
/// WeTextField(
///   labelText: 'Address',
///   trailing: WeFieldButton(
///     icon: const WeIcon(WeIcons.copy),
///     semanticLabel: 'Copy',
///     onPressed: copy,
///   ),
/// )
/// ```
///
/// {@category Inputs}
class WeFieldButton extends StatelessWidget {
  /// A button with [icon].
  const WeFieldButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.isSelected,
    this.style,
  });

  /// The icon.
  final Widget icon;

  /// The name for a screen reader.
  final String semanticLabel;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// Whether it is on, for a button that can be on or off; null for another
  /// one.
  final bool? isSelected;

  /// Its style, over `iconColor` and `foregroundColor` of
  /// [WeThemeData.iconButtonStyle].
  ///
  /// Uses only these, `iconSize`, `backgroundColor`, the border,
  /// `borderRadius` and `shadows`.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onFocusChange: context
        .getInheritedWidgetOfExactType<_WellScope>()
        ?.onButton,
    child: RawButton(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      semanticSelected: isSelected,
      selected: isSelected ?? false,
      builder: (context, states, _) => WePressable(
        minSize: Size.square(
          RawTapTargets.of(context).inputOn() == RawInput.touch ? 44 : 30,
        ),
        child: weFieldKey(context, icon, states, style: style),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

/// The space after a [WeFieldButton] at the end of a field.
double weKeySide(BuildContext context) =>
    weSide - (RawTapTargets.of(context).inputOn() == RawInput.touch ? 12 : 10);

/// The [icon] of a small button in a field, in a square of at least [least].
Widget weFieldKey(
  BuildContext context,
  Widget icon,
  Set<WidgetState> states, {
  WeStyle? style,
  Color? ink,
  double least = 40,
}) {
  final part = WePart(context, [
    style,
    weItemStyle(WeTheme.of(context).iconButtonStyle),
  ], states);
  final size = RawStyleOf([style], states).iconSize ?? 20;
  final own = part.iconInk(ink ?? part.colors.inkMuted);
  return part.surface(
    WeFace(
      veil: part.isPressed ? null : part.veil,
      radius: part.corners.control,
    ),
    child: SizedBox.square(
      dimension: math.max(
        least,
        MediaQuery.textScalerOf(context).scale(size) + 8,
      ),
      child: Center(
        child: IconTheme.merge(
          data: IconThemeData(
            // Half as strong while it is held.
            color: part.isPressed ? own.withValues(alpha: own.a / 2) : own,
            size: size,
          ),
          child: icon,
        ),
      ),
    ),
  );
}

/// The box of a field with more than a text in it, such as tags, with the label
/// of the field.
class WeWell extends StatefulWidget {
  /// A box around [child].
  const WeWell({
    super.key,
    required this.layers,
    this.enabled = true,
    this.isError = false,
    this.active = false,
    this.padding = const EdgeInsets.symmetric(horizontal: weSide, vertical: 8),
    this.nameOver = false,
    this.named = true,
    this.whole = false,
    this.firstRow,
    this.lead = 0,
    this.writes = false,
    this.onTap,
    required this.child,
  });

  /// The styles; the first one wins.
  final List<WeStyle?> layers;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it has an error.
  final bool isError;

  /// Whether it looks focused without the focus, such as while a file is
  /// dragged over it.
  final bool active;

  /// The space inside.
  final EdgeInsetsGeometry padding;

  /// Whether the label is always above the content.
  final bool nameOver;

  /// Whether it shows the label. When false, its content does.
  final bool named;

  /// Whether the content stays on one line, and moves below the label when
  /// there is no space.
  final bool whole;

  /// The height of the first row, when there can be several. The label is
  /// beside that one.
  final double? firstRow;

  /// The space that the content has before its text.
  final double lead;

  /// Whether a press on the label or the empty space gives the focus to the
  /// first text field in it.
  final bool writes;

  /// Called when the empty space is pressed.
  final VoidCallback? onTap;

  /// The content.
  final Widget child;

  @override
  State<WeWell> createState() => _WeWellState();
}

class _WeWellState extends State<WeWell> {
  final FocusNode _inside = FocusNode(
    canRequestFocus: false,
    skipTraversal: true,
  );
  bool _hovered = false;
  bool _focused = false;
  // The buttons in it that have the focus: the line is theirs then.
  int _onButton = 0;

  void _button(bool has) {
    if (!mounted) return;
    setState(() => _onButton = math.max(0, _onButton + (has ? 1 : -1)));
  }

  @override
  void dispose() {
    _inside.dispose();
    super.dispose();
  }

  EdgeInsets _room(WePart part) {
    final room = part.padding(widget.padding);
    return part.direction == TextDirection.ltr
        ? room.copyWith(left: math.max(0, room.left - widget.lead))
        : room.copyWith(right: math.max(0, room.right - widget.lead));
  }

  void _write() => _inside.traversalDescendants.firstOrNull?.requestFocus();

  @override
  Widget build(BuildContext context) {
    final focused = _focused && _onButton == 0;
    final states = {
      if (_hovered) WidgetState.hovered,
      if (focused || widget.active) WidgetState.focused,
      if (widget.isError || RawInputDecorator.isErrorOf(context))
        WidgetState.error,
      if (!widget.enabled) WidgetState.disabled,
    };
    final part = WePart(context, widget.layers, states);
    final room = _room(part);
    final Widget box = ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: part.look.minimumSize?.width ?? 0,
        minHeight:
            part.look.minimumSize?.height ?? weFieldHeight(context, part),
      ),
      child: Padding(
        padding: room,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          child: widget.named
              ? weNamed(
                  context,
                  over: widget.nameOver,
                  top: 8,
                  beside: math.max(0, part.fieldRoom - room.top),
                  lead: widget.lead,
                  whole: widget.whole,
                  tuck: 4,
                  firstRow: widget.firstRow,
                  child: widget.child,
                )
              : widget.child,
        ),
      ),
    );
    final press = widget.onTap ?? (widget.writes ? _write : null);
    return Focus(
      focusNode: _inside,
      includeSemantics: false,
      onFocusChange: (has) => setState(() {
        _focused = has;
        if (!has) _onButton = 0;
      }),
      child: MouseRegion(
        cursor: press == null || !widget.enabled
            ? MouseCursor.defer
            : SystemMouseCursors.text,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: WeFocusLine(
          focused: focused,
          builder: (context, line) => WeSurface(
            face: weWellFace(context, part, line: line || widget.active),
            child: _WellScope(
              onButton: _button,
              child: press == null
                  ? box
                  : GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      excludeFromSemantics: true,
                      onTap: widget.enabled ? press : null,
                      child: box,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WellScope extends InheritedWidget {
  const _WellScope({required this.onButton, required super.child});

  // Told as a button takes the focus, and as it gives it away.
  final ValueChanged<bool> onButton;

  @override
  bool updateShouldNotify(_WellScope old) => false;
}

/// A line of typed text without a box, for a [WeWell].
class WeEntry extends StatelessWidget {
  /// A line with [controller].
  const WeEntry({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.layers,
    this.hintText,
    this.keyboardType,
    this.inputFormatters,
    this.onEditingComplete,
    this.onSubmitted,
    this.enabled = true,
    this.padding = EdgeInsets.zero,
    this.minSize = Size.zero,
    this.suffix,
    this.named = false,
  });

  /// The controller of the text.
  final TextEditingController controller;

  /// The focus node.
  final FocusNode focusNode;

  /// The styles; the first one wins.
  final List<WeStyle?> layers;

  /// Shown while it is empty.
  final String? hintText;

  /// The type of the on-screen keyboard.
  final TextInputType? keyboardType;

  /// Change or limit the text while it is typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Called when the user presses Enter, or the button for done on an on-screen
  /// keyboard. The field then keeps the focus.
  final VoidCallback? onEditingComplete;

  /// Called with the text when Enter is pressed.
  final ValueChanged<String>? onSubmitted;

  /// Whether it can be used.
  final bool enabled;

  /// The space around it, which can be pressed too.
  final EdgeInsetsGeometry padding;

  /// The least size of the area that can be pressed.
  final Size minSize;

  /// Whether it shows the label of the field, which can then be pressed too.
  final bool named;

  /// What is after the text, such as a unit. It can be pressed too.
  final Widget? suffix;

  @override
  Widget build(BuildContext context) {
    final part = WePart(context, layers, {if (!enabled) WidgetState.disabled});
    final words = part.text(part.type.body, part.ink(part.colors.ink));
    return RawTextField(
      controller: controller,
      focusNode: focusNode,
      hintText: hintText,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      enabled: enabled,
      onEditingComplete: onEditingComplete,
      onSubmitted: onSubmitted,
      style: words,
      cursorColor: part.colors.accent,
      builder: (context, details) {
        final line = weEntry(
          details,
          part,
          words,
          hintText: hintText,
          oneLine: true,
        );
        final entry = Padding(
          padding: padding,
          child: suffix == null
              ? ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: minSize.width,
                    minHeight: minSize.height,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: 1,
                    heightFactor: 1,
                    child: line,
                  ),
                )
              : Row(
                  spacing: 6,
                  children: [
                    Flexible(child: IntrinsicWidth(child: line)),
                    suffix!,
                  ],
                ),
        );
        return named
            ? Padding(
                padding: const EdgeInsetsDirectional.only(start: weSide),
                child: weNamed(context, child: entry),
              )
            : entry;
      },
    );
  }
}

/// A piece of a [WeWell] that is edited without a cursor, such as the day of a
/// date.
class WeWellSpot extends StatelessWidget {
  /// A background for [child].
  const WeWellSpot({super.key, required this.active, required this.child});

  /// Whether it is being edited.
  final bool active;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = WeTheme.of(context);
    return WeSurface(
      face: WeFace(
        fill: active ? theme.colors.line : const Color(0x00000000),
        radius: theme.corners.tag,
      ),
      child: child,
    );
  }
}
