/// Lacquer's fields: a sunk lacquer well with a hairline rim. Focus lays a
/// polished brass band inside it, brightest at its start; an error sets a
/// vermilion seal at its end. The select opens a lacquer menu on its value.
library;

import 'dart:async' show scheduleMicrotask;
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'fonts.dart';
import 'border.dart';
import 'corners.dart';
import 'entry_well.dart';
import 'keep_in_view.dart';
import 'paint.dart';
import 'spring_value.dart';
import 'type_ahead.dart';
import 'ornaments.dart';
import 'theme.dart';

/// A field's label: tracked capitals over it, vermilion when it is wrong.
///
/// ```dart
/// const LacquerFieldLabel('Title')
/// ```
class LacquerFieldLabel extends StatelessWidget {
  /// A label reading [text].
  const LacquerFieldLabel(
    this.text, {
    super.key,
    this.enabled = true,
    this.error = false,
  });

  /// Its words (set in capitals).
  final String text;

  /// Whether the field it names is on.
  final bool enabled;

  /// Whether the field is wrong.
  final bool error;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: LacquerSpacing.small),
      child: Text(
        text.toUpperCase(),
        style: theme.textTheme.label.copyWith(
          color: !enabled
              ? c.inkDisabled
              : error
              ? c.danger
              : c.inkMuted,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('text', text));
  }
}

/// A control with its label over it and its help or error under it, on
/// ui_core's `RawInputDecorator` (a screen reader hears the control named
/// by the label, its help and its error).
///
/// ```dart
/// LacquerField(labelText: 'Shelf', child: picker)
/// ```
class LacquerField extends StatelessWidget {
  /// [child] with its label, help and error.
  const LacquerField({
    super.key,
    required this.child,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.enabled = true,
    this.focusNode,
    this.mergeSemantics,
  });

  /// The control.
  final Widget child;

  /// What the control is.
  final String? labelText;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it.
  final String? errorText;

  /// Whether an answer is required.
  final bool required;

  /// Whether the control takes input.
  final bool enabled;

  /// The control's focus node, so a tap on the label focuses it.
  final FocusNode? focusNode;

  /// Whether the control is one node named by the label.
  final bool? mergeSemantics;

  @override
  Widget build(BuildContext context) => RawInputDecorator(
    labelText: labelText,
    helperText: helperText,
    errorText: errorText == '' ? null : errorText,
    invalid: errorText == '',
    required: required,
    enabled: enabled,
    focusNode: focusNode,
    mergeSemantics: mergeSemantics,
    builder: (context, parts) {
      final theme = LacquerTheme.of(context);
      final c = theme.colors;
      final secondary = theme.textTheme.secondary;
      final line = (secondary.fontSize ?? 14) * (secondary.height ?? 1);
      final label = parts.labelText;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (label != null)
            // A screen reader hears the label with the control. Under the
            // exclusion the annotation adds nothing it hears; it marks the
            // words as naming a control that is off, as the control's own
            // semantics say, for a check that reads them on screen.
            ExcludeSemantics(
              child: Semantics(
                enabled: parts.enabled ? null : false,
                child: LacquerFieldLabel(
                  parts.required ? '$label *' : label,
                  enabled: parts.enabled,
                  error: parts.error != null || parts.invalid,
                ),
              ),
            ),
          parts.control,
          if (parts.error != null)
            Padding(
              padding: const EdgeInsets.only(top: LacquerSpacing.small),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: line,
                    child: Center(
                      child: Icon(
                        LucideIcons.triangleAlert,
                        size: 15,
                        color: c.danger,
                      ),
                    ),
                  ),
                  const SizedBox(width: LacquerSpacing.small),
                  Expanded(
                    child: DefaultTextStyle(
                      style: secondary.copyWith(color: c.danger),
                      child: parts.error!,
                    ),
                  ),
                ],
              ),
            )
          else if (parts.helper != null && !parts.invalid)
            Padding(
              padding: const EdgeInsets.only(top: LacquerSpacing.small),
              child: DefaultTextStyle(style: secondary, child: parts.helper!),
            ),
        ],
      );
    },
    child: child,
  );
}

/// The well a field and a select stand in: sunk lacquer, a hairline rim,
/// the polished band of focus inside it ([focus], 0 to 1, brightest at
/// the reading start) and the seal at its end when [error].
class LacquerWell extends StatelessWidget {
  /// A well round [child].
  const LacquerWell({
    super.key,
    required this.child,
    this.focus = 0,
    this.hover = 0,
    this.error = false,
    this.enabled = true,
    this.fill,
    this.minHeight = 48,
    this.corners,
  });

  /// What stands in it.
  final Widget child;

  /// How far the focus band has come up.
  final double focus;

  /// How far a hover has lifted it.
  final double hover;

  /// Whether to set the seal at its end.
  final bool error;

  /// Whether it takes input.
  final bool enabled;

  /// Its fill, over the look's sunk lacquer.
  final Color? fill;

  /// Its least height.
  final double minHeight;

  /// The step each corner takes over the well's own (a field's style's
  /// `corners`), held to Lacquer's limits.
  final RawCorners? corners;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    final shape = lacquerShape(theme, RawCorner.small, corners: corners);
    return CustomPaint(
      painter: _WellPainter(
        shape: shape,
        fill: fill ?? (enabled ? c.sunk : c.disabled),
        rim: enabled ? c.lineStrong : Color.lerp(c.ground, c.ink, 0.14)!,
        lift: c.ink.withValues(alpha: 0.05 * hover),
        wash: c.wash,
        focus: focus,
        stroke: theme.stroke,
        direction: dir,
        radius: theme.shapeScheme.corners.small,
        trim: theme.trim,
        pins: enabled ? c.metal : Color.lerp(c.ground, c.ink, 0.22)!,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight),
        child: Row(
          children: [
            Expanded(child: child),
            if (error && enabled)
              const Padding(
                padding: EdgeInsetsDirectional.only(end: 12),
                child: LacquerSeal(),
              ),
          ],
        ),
      ),
    );
  }
}

class _WellPainter extends CustomPainter {
  const _WellPainter({
    required this.shape,
    required this.fill,
    required this.rim,
    required this.lift,
    required this.wash,
    required this.focus,
    required this.stroke,
    required this.direction,
    required this.radius,
    required this.trim,
    required this.pins,
  });

  final LacquerTrim trim;
  final Color pins;
  final ShapeBorder shape;
  final Color fill;
  final Color rim;
  final Color lift;
  final Color wash;
  final double focus;
  final double stroke;
  final TextDirection direction;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawPath(
      shape.getOuterPath(rect, textDirection: direction),
      Paint()..color = rim,
    );
    final inner = shape.getOuterPath(
      rect.deflate(stroke),
      textDirection: direction,
    );
    canvas.drawPath(inner, Paint()..color = fill);
    if (lift.a > 0) canvas.drawPath(inner, Paint()..color = lift);
    canvas.save();
    canvas.clipPath(inner);
    lacquerPaintWash(
      canvas,
      rect.deflate(stroke),
      LacquerWashShape.band,
      wash,
      focus,
      direction: direction,
      radius: math.max(0, radius - stroke),
    );
    canvas.restore();
    lacquerPaintTrim(
      canvas,
      rect,
      trim,
      pins,
      shape: LacquerTrimShape.brackets,
      radius: radius,
      stroke: stroke,
    );
  }

  @override
  bool shouldRepaint(_WellPainter old) =>
      old.shape != shape ||
      old.fill != fill ||
      old.rim != rim ||
      old.lift != lift ||
      old.wash != wash ||
      old.focus != focus ||
      old.stroke != stroke ||
      old.trim != trim ||
      old.pins != pins ||
      old.direction != direction;
}

/// A text field: its label in tracked capitals over a sunk lacquer well.
/// Focus lays a polished brass band inside the well, brightest at its
/// start; an error sets a vermilion seal at its end and its words under
/// it. In a `RawForm` give it a [validator].
///
/// ```dart
/// LacquerTextField(labelText: 'Author', controller: author)
/// ```
class LacquerTextField extends StatefulWidget {
  /// A text field.
  const LacquerTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.enabled = true,
    this.readOnly = false,
    this.obscureText = false,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.validator,
    this.onSaved,
    this.autovalidateMode,
    this.maxLines = 1,
    this.minLines,
    this.leading,
    this.trailing,
    this.style,
  });

  /// Its words; the field makes its own when null.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// What it asks for, over it.
  final String? labelText;

  /// Words shown while it is empty.
  final String? hintText;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it; the seal stands at its end.
  final String? errorText;

  /// Its name to a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// Whether it takes input.
  final bool enabled;

  /// Whether its words can be read and copied but not changed.
  final bool readOnly;

  /// Whether its words are hidden (a password).
  final bool obscureText;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// The keyboard it asks for.
  final TextInputType? keyboardType;

  /// The keyboard's action key.
  final TextInputAction? textInputAction;

  /// How the keyboard capitalises.
  final TextCapitalization textCapitalization;

  /// What autofill may put in it.
  final Iterable<String>? autofillHints;

  /// What its input passes through.
  final List<TextInputFormatter>? inputFormatters;

  /// Called as its words change.
  final ValueChanged<String>? onChanged;

  /// Called on the keyboard's action key.
  final ValueChanged<String>? onSubmitted;

  /// Called when editing ends.
  final VoidCallback? onEditingComplete;

  /// In a `RawForm`: what is wrong with its words, or null.
  final FormFieldValidator<String>? validator;

  /// In a `RawForm`: called with its words when the form saves.
  final FormFieldSetter<String>? onSaved;

  /// In a `RawForm`: when it checks itself.
  final AutovalidateMode? autovalidateMode;

  /// Its most lines; null grows without end.
  final int? maxLines;

  /// Its fewest lines.
  final int? minLines;

  /// A glyph at its start.
  final Widget? leading;

  /// A glyph or a button at its end.
  final Widget? trailing;

  /// Overrides, over [LacquerThemeData.textFieldStyle].
  ///
  /// Its `corners` (one step on all four, square to medium) round the part
  /// in the theme's scale; `shape` wins over them.
  final LacquerStyle? style;

  @override
  State<LacquerTextField> createState() => _LacquerTextFieldState();
}

class _LacquerTextFieldState extends State<LacquerTextField> {
  TextEditingController? _ownController;
  FocusNode? _ownFocus;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  FocusNode get _focus =>
      widget.focusNode ??
      (_ownFocus ??= FocusNode(debugLabel: 'LacquerTextField'));

  @override
  void dispose() {
    _ownController?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final validator = widget.validator;
    if (validator == null && widget.onSaved == null) {
      return _field(context, widget.errorText, widget.onChanged);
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
    return LacquerField(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: errorText,
      enabled: widget.enabled,
      focusNode: _focus,
      child: LacquerEntryWell(
        controller: _controller,
        focusNode: _focus,
        style: widget.style,
        error: errorText != null,
        hintText: widget.hintText,
        semanticLabel: widget.semanticLabel ?? widget.labelText,
        enabled: widget.enabled,
        readOnly: widget.readOnly,
        obscureText: widget.obscureText,
        autofocus: widget.autofocus,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        textCapitalization: widget.textCapitalization,
        autofillHints: widget.autofillHints,
        inputFormatters: widget.inputFormatters,
        onChanged: onChanged,
        onSubmitted: widget.onSubmitted,
        onEditingComplete: widget.onEditingComplete,
        maxLines: widget.maxLines,
        minLines: widget.minLines,
        leading: widget.leading,
        trailing: widget.trailing,
      ),
    );
  }
}

/// One choice in a [LacquerSelect].
///
/// ```dart
/// const LacquerSelectItem(value: 'fiction', label: 'Fiction')
/// ```
@immutable
class LacquerSelectItem<T> {
  /// A choice.
  const LacquerSelectItem({
    required this.value,
    required this.label,
    this.enabled = true,
  });

  /// What choosing it gives.
  final T value;

  /// Its words.
  final String label;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A select: a lacquer well showing the chosen [value]'s words, a chevron
/// at its end. Pressed (or Down, Up, Space or Enter on it) it opens a
/// lacquer menu over the page on the chosen row. Keyboard focus lays the
/// field's polished band in it.
///
/// ```dart
/// LacquerSelect<String>(labelText: 'Shelf', value: shelf, items: shelves, onChanged: setShelf)
/// ```
class LacquerSelect<T> extends StatefulWidget {
  /// A select over [items].
  const LacquerSelect({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.semanticLabel,
    this.hintText,
    this.helperText,
    this.errorText,
    this.focusNode,
    this.style,
  });

  /// The choices.
  final List<LacquerSelectItem<T>> items;

  /// The chosen value; null shows [hintText].
  final T? value;

  /// Called with a new choice; null turns the select off.
  final ValueChanged<T>? onChanged;

  /// The words over the select.
  final String? labelText;

  /// The select's name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// The words shown while nothing is chosen.
  final String? hintText;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it.
  final String? errorText;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Overrides, over [LacquerThemeData.selectStyle].
  ///
  /// Its `corners` (one step on all four, square to medium) round the part
  /// in the theme's scale; `shape` wins over them.
  final LacquerStyle? style;

  @override
  State<LacquerSelect<T>> createState() => _LacquerSelectState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(IntProperty('items', items.length));
  }
}

class _LacquerSelectState<T> extends State<LacquerSelect<T>> {
  FocusNode? _ownFocus;

  FocusNode get _focus =>
      widget.focusNode ??
      (_ownFocus ??= FocusNode(debugLabel: 'LacquerSelect'));

  bool _byPointer = false;

  @override
  void dispose() {
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final enabled = widget.onChanged != null;
    final chosen = widget.items
        .where((i) => i.value == widget.value)
        .firstOrNull;
    final look = RawStyleOf([widget.style, theme.selectStyle], const {});
    final height = look.minimumSize?.height ?? 48;

    Widget well(RawOverlayAnchor? anchor) {
      final open = anchor?.isOpen ?? false;
      return Listener(
        onPointerDown: (_) => _byPointer = true,
        child: RawButton(
          onPressed: anchor == null
              ? null
              : () {
                  if (anchor.isOpen || _focus.hasPrimaryFocus) {
                    anchor.toggle();
                    return;
                  }
                  _focus.requestFocus();
                  scheduleMicrotask(anchor.open);
                },
          onKeyEvent: anchor == null
              ? null
              : (node, event) {
                  if (event is KeyDownEvent) _byPointer = false;
                  final arrow =
                      event.logicalKey == LogicalKeyboardKey.arrowDown ||
                      event.logicalKey == LogicalKeyboardKey.arrowUp;
                  if (event is! KeyDownEvent || !arrow || anchor.isOpen) {
                    return KeyEventResult.ignored;
                  }
                  anchor.open();
                  return KeyEventResult.handled;
                },
          focusNode: _focus,
          expanded: anchor?.isOpen,
          semanticLabel: widget.semanticLabel,
          semanticValue: chosen?.label,
          excludeSemantics: true,
          builder: (context, states, _) {
            final focus = states.contains(WidgetState.focused) || open;
            final hover = states.contains(WidgetState.hovered);
            final words = !enabled
                ? c.inkDisabled
                : chosen == null
                ? c.inkMuted
                : c.ink;
            return RawTapTargetPadding(
              child: LacquerSpringValue(
                value: focus ? 1 : 0,
                spring: LacquerMotion.focus,
                spatial: false,
                builder: (context, f, _) => LacquerSpringValue(
                  value: hover && !focus ? 1 : 0,
                  spring: LacquerMotion.hover,
                  spatial: false,
                  builder: (context, h, _) => LacquerWell(
                    focus: f,
                    hover: h,
                    error: widget.errorText != null,
                    enabled: enabled,
                    minHeight: height,
                    corners: look.corners,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: 14,
                        end: 12,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: RawCapCenter(
                              capHeightFactor: lacquerCapHeightFactor,
                              child: Text(
                                chosen?.label ?? widget.hintText ?? '',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.body.copyWith(
                                  color: words,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: LacquerSpacing.small),
                          Icon(
                            LucideIcons.chevronDown,
                            size: 18,
                            color: enabled ? c.inkMuted : c.inkDisabled,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      );
    }

    final Widget box = !enabled
        ? well(null)
        : RawPopover(
            arrowKeyNavigation: true,
            semanticLabel: widget.semanticLabel ?? widget.labelText,
            placement: const RawPopoverPlacement(
              gap: LacquerSpacing.tight + 2,
              margin: LacquerSpacing.small,
            ),
            dampingRatio: LacquerMotion.panel.dampingRatio,
            stiffness: LacquerMotion.panel.stiffness,
            anchorBuilder: (context, anchor) => well(anchor),
            overlayBuilder: (context, info) => LacquerMenuReveal(
              animation: info.animation,
              below: info.side != RawPopoverSide.above,
              child: _SelectList<T>(
                items: widget.items,
                value: widget.value,
                lightChosen: !_byPointer,
                maxHeight: info.maxSize.height,
                onChosen: (v) {
                  info.close();
                  widget.onChanged!(v);
                },
              ),
            ),
          );
    return LacquerField(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      enabled: enabled,
      focusNode: _focus,
      child: box,
    );
  }
}

/// How an open menu arrives: it fades in and settles the last few pixels
/// toward its field; it leaves the same way.
///
/// ```dart
/// LacquerMenuReveal(animation: info.animation, child: menu)
/// ```
class LacquerMenuReveal extends StatelessWidget {
  /// Reveals [child] as [animation] runs.
  const LacquerMenuReveal({
    super.key,
    required this.animation,
    required this.child,
    this.below = true,
  });

  /// From 0 (gone) to 1 (open).
  final Animation<double> animation;

  /// Whether it opens below its field.
  final bool below;

  /// The menu.
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: animation,
    child: child,
    builder: (context, child) {
      final t = animation.value.clamp(0.0, 1.0);
      return Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, (1 - t) * (below ? -6 : 6)),
          child: child,
        ),
      );
    },
  );
}

/// The lacquer panel a menu's rows stand on: raised lacquer, a brass
/// hairline rim, a soft shadow.
///
/// ```dart
/// LacquerMenuPanel(child: Column(children: rows))
/// ```
class LacquerMenuPanel extends StatelessWidget {
  /// A panel round [child].
  const LacquerMenuPanel({super.key, required this.child, this.maxHeight});

  /// The rows.
  final Widget child;

  /// The tallest it stands before its rows scroll.
  final double? maxHeight;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final shape = lacquerShape(
      theme,
      RawCorner.small,
      side: BorderSide(
        color: Color.lerp(c.line, c.metal, 0.45)!,
        width: theme.stroke,
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: LacquerSpacing.small),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: c.raised,
          shape: shape,
          shadows: [
            BoxShadow(
              color: const Color(0xFF000000).withValues(
                alpha: c.brightness == Brightness.dark ? 0.55 : 0.16,
              ),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: CustomPaint(
          foregroundPainter: LacquerTrimPainter(
            theme.trim,
            c.metal,
            radius: theme.shapeScheme.corners.small,
            stroke: theme.stroke,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: maxHeight ?? double.infinity,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(LacquerSpacing.tight),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// One row of a menu: its words on the panel, the lit row lifted, the
/// chosen one with a brass check at its end. Where the keys light one row
/// and the pointer rests on another (a command palette's), the pointer's row
/// is [hovered]: the polish alone, so one row reads as the lit one.
///
/// ```dart
/// const LacquerMenuRow(label: 'Fiction', chosen: true)
/// ```
class LacquerMenuRow extends StatelessWidget {
  /// A row reading [label].
  const LacquerMenuRow({
    super.key,
    required this.label,
    this.chosen = false,
    this.lit = false,
    this.hovered = false,
    this.enabled = true,
    this.leading,
    this.trailing,
    this.isDestructiveAction = false,
  });

  /// Its words.
  final String label;

  /// Whether it is the chosen one.
  final bool chosen;

  /// Whether it is the lit row.
  final bool lit;

  /// Whether the pointer rests on it while the keys light another row: the
  /// lit row's faint polish without its brass lines.
  final bool hovered;

  /// Whether it can be chosen.
  final bool enabled;

  /// A glyph before the words.
  final Widget? leading;

  /// What follows the words in the quieter ink: an item's keys (⌘D).
  final Widget? trailing;

  /// Whether choosing it destroys something.
  final bool isDestructiveAction;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final words = !enabled
        ? c.inkDisabled
        : isDestructiveAction
        ? c.danger
        : c.ink;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: LacquerSpringValue(
        value: lit && enabled ? 1 : 0,
        spring: LacquerMotion.hover,
        spatial: false,
        // The lit row (the keyboard's, or in a menu the pointer's) takes a
        // faint polish and the brass end lines inside its ends, never red; a
        // hovered row takes the polish alone.
        builder: (context, t, child) => CustomPaint(
          foregroundPainter: _MenuRowLines(c.accent, t),
          child: LacquerSpringValue(
            value: (lit || hovered) && enabled ? 1 : 0,
            spring: LacquerMotion.hover,
            spatial: false,
            builder: (context, polish, child) => DecoratedBox(
              decoration: BoxDecoration(
                color: c.ink.withValues(alpha: 0.08 * polish),
                borderRadius: BorderRadius.circular(
                  math.max(0, theme.shapeScheme.corners.small - 2),
                ),
              ),
              child: child,
            ),
            child: child,
          ),
        ),
        child: Padding(
          // The panel's inset (4) and this (10) put a row's words on the
          // field's words (14 in from its edge).
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: [
              if (leading != null) ...[
                IconTheme.merge(
                  data: IconThemeData(size: 18, color: words),
                  child: leading!,
                ),
                const SizedBox(width: LacquerSpacing.medium),
              ],
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.body.copyWith(
                    color: words,
                    fontWeight: chosen ? FontWeight.w500 : FontWeight.w400,
                  ),
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: LacquerSpacing.regular),
                DefaultTextStyle(
                  style: theme.textTheme.secondary.copyWith(
                    color: enabled ? c.inkMuted : c.inkDisabled,
                  ),
                  child: trailing!,
                ),
              ],
              if (chosen) ...[
                const SizedBox(width: LacquerSpacing.medium),
                Icon(LucideIcons.check, size: 18, color: c.accent),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuRowLines extends CustomPainter {
  const _MenuRowLines(this.color, this.t);

  final Color color;
  final double t;

  @override
  void paint(Canvas canvas, Size size) =>
      lacquerPaintEndLines(canvas, Offset.zero & size, color, t, inset: 4);

  @override
  bool shouldRepaint(_MenuRowLines old) => old.color != color || old.t != t;
}

class _SelectList<T> extends StatefulWidget {
  const _SelectList({
    required this.items,
    required this.value,
    required this.lightChosen,
    required this.maxHeight,
    required this.onChosen,
  });

  final List<LacquerSelectItem<T>> items;
  final T? value;
  final bool lightChosen;
  final double maxHeight;
  final ValueChanged<T> onChosen;

  @override
  State<_SelectList<T>> createState() => _SelectListState<T>();
}

class _SelectListState<T> extends State<_SelectList<T>> {
  late final List<FocusNode> _nodes = [
    for (final item in widget.items) FocusNode(debugLabel: item.label),
  ];

  late final int _first = () {
    final items = widget.items;
    final at = items.indexWhere((i) => i.enabled && i.value == widget.value);
    return at >= 0 ? at : items.indexWhere((i) => i.enabled);
  }();

  late int? _lit = widget.lightChosen && _first >= 0 ? _first : null;

  late bool _quiet = _first >= 0;

  @override
  void initState() {
    super.initState();
    lacquerKeepInView(_nodes);
    for (final (i, node) in _nodes.indexed) {
      node.addListener(() {
        if (!node.hasPrimaryFocus) return;
        if (_quiet) {
          _quiet = false;
          if (i == _first) return;
        }
        if (_lit != i) setState(() => _lit = i);
      });
    }
  }

  @override
  void dispose() {
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    return LacquerMenuPanel(
      maxHeight: widget.maxHeight,
      child: LacquerTypeAhead(
        labels: [for (final item in items) item.label],
        nodes: [
          for (final (i, item) in items.indexed)
            item.enabled ? _nodes[i] : null,
        ],
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, item) in items.indexed)
              MouseRegion(
                onEnter: item.enabled
                    ? (_) {
                        if (_lit != i) setState(() => _lit = i);
                        _nodes[i].requestFocus();
                      }
                    : null,
                child: RawButton(
                  onPressed: item.enabled
                      ? () => widget.onChosen(item.value)
                      : null,
                  focusNode: _nodes[i],
                  autofocus: i == _first,
                  selected: item.value == widget.value,
                  semanticSelected: item.value == widget.value,
                  semanticLabel: item.label,
                  excludeSemantics: true,
                  builder: (context, states, _) => LacquerMenuRow(
                    label: item.label,
                    enabled: item.enabled,
                    chosen: item.value == widget.value,
                    lit:
                        item.enabled &&
                        (_lit == i || states.contains(WidgetState.pressed)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
