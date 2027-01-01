import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show TextInputFormatter;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'text_field.dart' show hyperEntry, hyperWellFace;

/// A small button at the end of a field, such as one that clears it.
///
/// ```dart
/// HyperTextField(
///   labelText: 'Address',
///   trailing: HyperFieldButton(
///     icon: const HyperIcon(HyperIcons.copy),
///     semanticLabel: 'Copy',
///     onPressed: copy,
///   ),
/// )
/// ```
///
/// {@category Inputs}
class HyperFieldButton extends StatelessWidget {
  /// A button with [icon].
  const HyperFieldButton({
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

  /// Whether it is on; null for a button that is never on or off.
  final bool? isSelected;

  /// Its style, over [HyperThemeData.iconButtonStyle]: the background and the
  /// icon.
  final HyperStyle? style;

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
      builder: (context, states, _) => HyperPressable(
        minSize: Size.square(hyperKeyExtent(context)),
        child: hyperFieldKey(context, icon, states, style: style),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

/// The size of the area of a [HyperFieldButton] that can be pressed.
double hyperKeyExtent(BuildContext context) =>
    RawTapTargets.of(context).inputOn() == RawInput.touch ? 44 : 30;

/// The space after a [HyperFieldButton], so that its icon lines up with the
/// arrows of a select.
double hyperKeySide(BuildContext context) =>
    RawTapTargets.of(context).inputOn() == RawInput.touch ? 3 : 10;

/// What a small button in a field looks like.
Widget hyperFieldKey(
  BuildContext context,
  Widget icon,
  Set<WidgetState> states, {
  HyperStyle? style,
}) {
  final part = HyperPart(context, [
    for (final layer in [style, HyperTheme.of(context).iconButtonStyle])
      hyperItemStyle(layer),
  ], states);
  final c = part.colors;
  return part.surface(
    HyperFace(fill: c.wash.withValues(alpha: 0), radius: 14),
    child: SizedBox.square(
      dimension: 28,
      child: Center(
        child: IconTheme.merge(
          data: IconThemeData(color: part.iconInk(c.inkMuted), size: 20),
          child: icon,
        ),
      ),
    ),
  );
}

/// The box of a field with more in it than one line of text, such as tags.
class HyperWell extends StatefulWidget {
  /// A box around [child].
  const HyperWell({
    super.key,
    required this.layers,
    this.enabled = true,
    this.isError = false,
    this.active = false,
    this.takesCaret = true,
    this.padding,
    this.onTap,
    required this.child,
  });

  /// Its styles, of which the first wins.
  final List<HyperStyle?> layers;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it has an error.
  final bool isError;

  /// Whether it has the outline of the focus without it, as while a file is
  /// over it.
  final bool active;

  /// Whether something in it is typed in.
  final bool takesCaret;

  /// The space inside; null for that of a field with a line of text.
  final EdgeInsetsGeometry? padding;

  /// Called when its empty space is pressed.
  final VoidCallback? onTap;

  /// What is in it.
  final Widget child;

  @override
  State<HyperWell> createState() => _HyperWellState();
}

class _HyperWellState extends State<HyperWell> {
  bool _focused = false;

  // How many of its buttons have the focus: one, or for a moment two. Such a
  // button has a line of its own.
  int _onButton = 0;

  void _button(bool has) {
    if (!mounted) return;
    setState(() => _onButton = math.max(0, _onButton + (has ? 1 : -1)));
  }

  @override
  Widget build(BuildContext context) {
    final states = {
      if (widget.active || widget.takesCaret && _focused && _onButton == 0)
        WidgetState.focused,
      if (widget.isError || RawInputDecorator.isErrorOf(context))
        WidgetState.error,
      if (!widget.enabled) WidgetState.disabled,
    };
    final part = HyperPart(context, widget.layers, states);
    final Widget box = ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: part.look.minimumSize?.width ?? 0,
        minHeight:
            part.look.minimumSize?.height ?? hyperFieldHeight(context, part),
      ),
      child: Padding(
        padding: part.padding(
          widget.padding ??
              EdgeInsets.symmetric(horizontal: 16, vertical: part.room(15)),
        ),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          child: _WellScope(onButton: _button, child: widget.child),
        ),
      ),
    );
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: (has) => setState(() {
        _focused = has;
        // A button that was taken away with the focus on it doesn't say so.
        if (!has) _onButton = 0;
      }),
      child: MouseRegion(
        opaque: false,
        cursor: widget.onTap == null || !widget.enabled
            ? MouseCursor.defer
            : SystemMouseCursors.text,
        child: HyperSurface(
          states: states,
          feel: part.feel,
          washes: false,
          face: hyperWellFace(part),
          child: widget.onTap == null
              ? box
              : GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  excludeFromSemantics: true,
                  onTap: widget.enabled ? widget.onTap : null,
                  child: box,
                ),
        ),
      ),
    );
  }
}

// The box round a field's small buttons.
class _WellScope extends InheritedWidget {
  const _WellScope({required this.onButton, required super.child});

  // Told as a button takes the focus, and as it gives it away.
  final ValueChanged<bool> onButton;

  @override
  bool updateShouldNotify(_WellScope old) => false;
}

/// A line of typed text without a box, for a [HyperWell].
class HyperEntry extends StatefulWidget {
  /// A line with the text of [controller].
  const HyperEntry({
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
    this.suffix,
  });

  /// The text controller.
  final TextEditingController controller;

  /// The focus node.
  final FocusNode focusNode;

  /// Its styles, of which the first wins.
  final List<HyperStyle?> layers;

  /// Shown while it is empty.
  final String? hintText;

  /// The kind of keyboard.
  final TextInputType? keyboardType;

  /// Rules for what can be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Called when the keyboard's action button is pressed.
  final VoidCallback? onEditingComplete;

  /// Called with the text when Enter is pressed.
  final ValueChanged<String>? onSubmitted;

  /// Whether it can be used.
  final bool enabled;

  /// The space around the text, which can be pressed too.
  final EdgeInsetsGeometry padding;

  /// What is after the text. A press on it starts typing too.
  final Widget? suffix;

  @override
  State<HyperEntry> createState() => _HyperEntryState();
}

class _HyperEntryState extends State<HyperEntry> {
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final part = HyperPart(context, widget.layers, {
      if (!widget.enabled) WidgetState.disabled,
    });
    final words = part.text(
      part.theme.textTheme.body,
      part.ink(part.colors.ink),
    );
    return RawTextField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      hintText: widget.hintText,
      keyboardType: widget.keyboardType,
      inputFormatters: widget.inputFormatters,
      enabled: widget.enabled,
      onEditingComplete: widget.onEditingComplete,
      onSubmitted: widget.onSubmitted,
      scrollController: _scroll,
      style: words,
      cursorColor: part.accent,
      cursorWidth: 2,
      builder: (context, details) => Padding(
        padding: widget.padding,
        child: Row(
          children: [
            Expanded(
              child: hyperEntry(
                details,
                part,
                words,
                hintText: widget.hintText,
                oneLine: true,
              ),
            ),
            if (widget.suffix case final after?) ...[
              const SizedBox(width: 8),
              after,
            ],
          ],
        ),
      ),
    );
  }
}

/// A piece of a [HyperWell] that is changed without a cursor, such as a day or
/// an hour. It has a pale background while it is [active].
class HyperWellSpot extends StatelessWidget {
  /// Marks [child] as such a piece.
  const HyperWellSpot({super.key, required this.active, required this.child});

  /// Whether it is the one that is being changed.
  final bool active;

  /// What is edited.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final part = HyperPart(context, const [], const {});
    return HyperSurface(
      washes: false,
      face: HyperFace(
        fill: part.accent.withValues(alpha: active ? 0.4 : 0),
        radius: 6,
      ),
      child: child,
    );
  }
}
