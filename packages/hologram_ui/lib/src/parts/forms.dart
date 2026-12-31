import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/effects.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'editing.dart';
import 'field_rows.dart';
import 'menu.dart';
import 'text_field.dart';

/// Several checkboxes with a heading above and a help or error text below.
///
/// A screen reader uses the heading as the name of the group. With an
/// [errorText] all its checkboxes show the error.
///
/// {@category Inputs}
class HologramCheckboxGroup extends StatelessWidget {
  /// A group of [children].
  const HologramCheckboxGroup({
    super.key,
    required this.children,
    this.legendText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.enabled = true,
  });

  /// The checkboxes.
  final List<Widget> children;

  /// The heading above the group.
  final String? legendText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// Whether a choice is needed. There is a star after the heading, and a
  /// screen reader says so.
  final bool required;

  /// Whether the heading and the help text look enabled. Disable the checkboxes
  /// themselves too.
  final bool enabled;

  @override
  Widget build(BuildContext context) => HologramField(
    labelText: legendText,
    helperText: helperText,
    errorText: errorText,
    required: required,
    enabled: enabled,
    mergeSemantics: false,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, child) in children.indexed) ...[
          if (i > 0) const SizedBox(height: 2),
          child,
        ],
      ],
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('legendText', legendText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null));
  }
}

// A field's words with no frame of its own, for a frame that holds more:
// tags, add-ons.
class _BareField extends StatelessWidget {
  const _BareField({
    required this.controller,
    required this.focusNode,
    this.hintText,
    this.enabled = true,
    this.keyboardType,
    this.onEditingComplete,
    this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String? hintText;
  final bool enabled;
  final TextInputType? keyboardType;
  final VoidCallback? onEditingComplete;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final text = theme.textTheme.body.copyWith(
      color: enabled ? c.ink : c.inkFaint,
    );
    final hint = hintText;
    return RawTextField(
      controller: controller,
      focusNode: focusNode,
      hintText: hint,
      enabled: enabled,
      keyboardType: keyboardType,
      onEditingComplete: onEditingComplete,
      onChanged: onChanged,
      contextMenuBuilder: HologramTextContextMenu.editable,
      style: text,
      cursorColor: c.light,
      cursorErrorColor: c.danger,
      cursorWidth: 2,
      cursorRadius: const Radius.circular(1),
      builder: (context, details) => ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 60),
        child: Stack(
          alignment: AlignmentDirectional.centerStart,
          children: [
            if (details.isEmpty && hint != null)
              Positioned.fill(
                child: IgnorePointer(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      hint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.copyWith(color: c.inkFaint),
                    ),
                  ),
                ),
              ),
            details.editableText,
          ],
        ),
      ),
    );
  }
}

// The frame round a field and what it holds: a control's, lit when
// anything inside has the focus.
// As tall as a text field: its height, and the words' growth with the
// reader's text size.
double _frameHeight(BuildContext context, RawStyleOf look) {
  final theme = HologramTheme.of(context);
  final body = theme.textTheme.body;
  final line = (body.fontSize ?? 15) * (body.height ?? 1.4);
  final grown =
      MediaQuery.textScalerOf(context).scale(body.fontSize ?? 15) *
          (body.height ?? 1.4) -
      line;
  return look.minimumSize?.height ??
      theme.density.height(theme.controlHeight) + (grown > 0 ? grown : 0);
}

Widget _groupFrame(
  BuildContext context,
  Set<WidgetState> states,
  List<RawStyle?> layers,
  Widget child, {
  EdgeInsetsGeometry? padding,
}) {
  final theme = HologramTheme.of(context);
  final look = RawStyleOf(layers, states);
  return HologramSurface(
    kind: HologramSurfaceKind.control,
    states: states,
    color: look.sideColor,
    effects: look.effects,
    radius: theme.controlRadius,
    child: ConstrainedBox(
      constraints: BoxConstraints(minHeight: _frameHeight(context, look)),
      child: Padding(
        padding:
            look.padding(Directionality.of(context)) ??
            padding ??
            theme.density.padding(
              const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            ),
        child: child,
      ),
    ),
  );
}

// A tag in a field: a chip of light with its words and a key to take it
// away, lit at its edge while the keyboard is on it.
class _FieldTag extends StatelessWidget {
  const _FieldTag({
    required this.label,
    required this.focused,
    required this.onDeleted,
    this.deleteLabel,
    this.dim,
    this.effects,
  });

  final String label;
  final HologramEffects? effects;
  final bool focused;
  final VoidCallback? onDeleted;
  final String? deleteLabel;

  // Whether it reads as off: by default when it has no delete key.
  final bool? dim;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final delete = onDeleted;
    final off = dim ?? delete == null;
    // A finger's key is as high as the tag, so a field is no higher with one.
    final air = delete != null && RawTapTargets.of(context).sizeOn().height > 26
        ? 0.0
        : 3.0;
    return HologramSurface(
      kind: HologramSurfaceKind.chip,
      states: {if (focused) WidgetState.focused, if (off) WidgetState.disabled},
      effects: effects,
      radius: hologramRoundEnd(theme),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          10,
          air,
          delete == null ? 10 : 4,
          air,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.caption.copyWith(
                  color: off ? c.inkFaint : c.ink,
                ),
              ),
            ),
            if (delete != null) ...[
              const SizedBox(width: 2),
              // The tag's own keys (Backspace, Delete) speak for it; this
              // one is for a pointer and a screen reader.
              ExcludeFocus(
                child: RawTapTargetPadding(
                  child: RawButton(
                    onPressed: delete,
                    semanticLabel: deleteLabel,
                    excludeSemantics: deleteLabel != null,
                    mouseCursor: hologramCursor(const []),
                    builder: (context, states, _) => HologramSurface(
                      kind: HologramSurfaceKind.quiet,
                      states: states,
                      effects: effects,
                      radius: hologramRoundEnd(theme),
                      child: SizedBox.square(
                        dimension: hologramGlyphSize(context, 14) + 6,
                        child: Center(
                          child: IconTheme.merge(
                            data: IconThemeData(
                              color: c.inkMuted,
                              size: hologramGlyphSize(context, 14),
                            ),
                            child: HologramTheme.glyph(context, RawGlyph.close),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A field for several tags.
///
/// A text becomes a tag with Enter or a comma, chosen from the [options] that
/// match, or new with [onCreate]. Backspace at the start of the field and the
/// arrow keys go to the tags.
///
/// {@category Inputs}
class HologramTagInput<T extends Object> extends StatefulWidget {
  /// A field with the tags [values].
  const HologramTagInput({
    super.key,
    required this.values,
    required this.onChanged,
    this.options = const [],
    this.displayStringForOption = _words,
    this.onCreate,
    this.maxTags,
    this.separators = const [','],
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.enabled = true,
    this.style,
    this.menuStyle,
  });

  static String _words(Object value) => value.toString();

  /// The tags.
  final List<T> values;

  /// Called with the tags after one was added or removed.
  final ValueChanged<List<T>> onChanged;

  /// The options to choose from.
  final Iterable<T> options;

  /// The text of a tag.
  final String Function(T value) displayStringForOption;

  /// Makes a tag from a text that isn't in [options]; null allows only the
  /// options.
  final T? Function(String words)? onCreate;

  /// The most tags.
  final int? maxTags;

  /// The characters that end a tag, besides Enter.
  final List<String> separators;

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// Shown while there are no tags.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// Whether it can be used.
  final bool enabled;

  /// Its style, over [HologramThemeData.tagInputStyle] and then
  /// [HologramThemeData.textFieldStyle].
  ///
  /// Uses `sideColor` for the surface and its border, `padding` and
  /// `minimumSize`.
  final RawStyle? style;

  /// The style of the list and its rows, as [HologramMenu.style].
  final RawStyle? menuStyle;

  @override
  State<HologramTagInput<T>> createState() => _HologramTagInputState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('values', values))
      ..add(IntProperty('maxTags', maxTags, defaultValue: null));
  }
}

class _HologramTagInputState<T extends Object>
    extends State<HologramTagInput<T>> {
  FocusNode? _own;

  FocusNode get _focus =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'HologramTagInput'));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final layers = [widget.style, theme.tagInputStyle, theme.textFieldStyle];
    final enabled = widget.enabled;
    final show = widget.displayStringForOption;
    final words = RawWidgetsLocalizations.of(context);
    return HologramField(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      enabled: enabled,
      focusNode: _focus,
      child: RawTagInput<T>(
        values: widget.values,
        onChanged: widget.onChanged,
        options: widget.options,
        displayStringForOption: show,
        onCreate: widget.onCreate,
        maxTags: widget.maxTags,
        separators: widget.separators,
        highlightFollowsPointer: true,
        focusedByKeysOnly: true,
        controller: widget.controller,
        focusNode: _focus,
        semanticLabel: widget.labelText,
        fieldBuilder: (context, field) => _BareField(
          controller: field.controller,
          focusNode: field.focusNode,
          hintText: widget.values.isEmpty ? widget.hintText : null,
          enabled: enabled,
          onEditingComplete: field.submit,
        ),
        tagBuilder: (context, value, tag) => _FieldTag(
          label: show(value),
          focused: tag.focused,
          onDeleted: enabled ? tag.onDeleted : null,
          deleteLabel: '${words.deleteButtonTooltip} ${show(value)}',
          effects: RawStyleOf(layers, const {}).effects,
        ),
        optionBuilder: (context, option, states) => HologramMenuRow(
          label: Text(show(option)),
          states: states,
          style: widget.menuStyle,
        ),
        motion: HologramTheme.of(context).motion.materialize,
        surfaceBuilder: (context, list) => Padding(
          // On both sides: the list may open upwards.
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: HologramPanel(
            animation: RawCombobox.animationOf(context),
            buildDown: RawCombobox.sideOf(context) != RawPopoverSide.above,
            style: widget.menuStyle,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: HologramFieldRows(child: list),
            ),
          ),
        ),
        layoutBuilder: (context, tags, field) => RawInputGroup(
          focusNode: _focus,
          enabled: enabled,
          isError: RawInputDecorator.isErrorOf(context),
          builder: (context, states, child) => _groupFrame(
            context,
            states,
            layers,
            child,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          ),
          // In the middle, where the reader's letters make the field higher.
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1,
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ...tags,
                // The words take the rest of the line, or a line of their
                // own.
                RawTapTargetPadding(
                  alignment: AlignmentDirectional.centerStart,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      // The hint of an empty field has the whole line.
                      minWidth: tags.isEmpty ? double.infinity : 0,
                    ),
                    child: Padding(
                      // Without tags the text starts where a text field's does.
                      padding: EdgeInsetsDirectional.only(
                        start: tags.isEmpty ? 6 : 0,
                      ),
                      child: IntrinsicWidth(stepWidth: 120, child: field),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A text field with something before or after the text in the same frame, such
/// as a unit, the start of an address or a button.
///
/// ```dart
/// HologramInputGroup(
///   leading: const Text('https://'),
///   trailing: HologramFieldButton(icon: copyGlyph, semanticLabel: 'Copy', onPressed: copy),
///   controller: address,
/// )
/// ```
///
/// {@category Inputs}
class HologramInputGroup extends StatefulWidget {
  /// A text field between [leading] and [trailing].
  const HologramInputGroup({
    super.key,
    this.leading,
    this.trailing,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.keyboardType,
    this.onChanged,
    this.enabled = true,
    this.textDirection,
    this.style,
  });

  /// What is before the text, such as an icon or "https://".
  final Widget? leading;

  /// What is after the text, such as a unit or a button.
  final Widget? trailing;

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// The type of keyboard.
  final TextInputType? keyboardType;

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// Whether it can be used.
  final bool enabled;

  /// The direction of the text and of what is beside it, when it isn't that of
  /// the page, as for an address in an app from right to left. Null uses that
  /// of the page, as the label and the help text always do.
  final TextDirection? textDirection;

  /// Its style, over [HologramThemeData.inputGroupStyle] and then
  /// [HologramThemeData.textFieldStyle].
  ///
  /// Uses `sideColor` for the surface and its border, `padding` and
  /// `minimumSize`.
  final RawStyle? style;

  @override
  State<HologramInputGroup> createState() => _HologramInputGroupState();
}

class _HologramInputGroupState extends State<HologramInputGroup> {
  TextEditingController? _ownText;
  FocusNode? _ownFocus;

  TextEditingController get _text =>
      widget.controller ?? (_ownText ??= TextEditingController());

  FocusNode get _focus =>
      widget.focusNode ??
      (_ownFocus ??= FocusNode(debugLabel: 'HologramInputGroup'));

  @override
  void dispose() {
    _ownText?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final layers = [widget.style, theme.inputGroupStyle, theme.textFieldStyle];
    final enabled = widget.enabled;
    // The room over and under the words is theirs: what stands beside them is as
    // high as the frame at most, so the group is no higher with a button in it.
    final look = RawStyleOf(layers, const {});
    final own = look.padding(Directionality.of(context));
    final room = theme.density.padding(
      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    );
    final edge = theme.density.padding(const EdgeInsets.only(left: 14)).left;
    final air = own == null ? room.top : 0.0;
    final tall = _frameHeight(context, look) - (own?.vertical ?? 0);
    Widget addOn(Widget part) => DefaultTextStyle(
      style: theme.textTheme.body.copyWith(
        color: enabled ? c.inkMuted : c.inkFaint,
      ),
      child: IconTheme.merge(
        data: IconThemeData(
          color: enabled ? c.inkMuted : c.inkFaint,
          size: hologramGlyphSize(context, 18),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: tall),
          child: part,
        ),
      ),
    );
    final lead = widget.leading;
    final end = widget.trailing;
    final row = Row(
      children: [
        if (lead != null) ...[addOn(lead), const SizedBox(width: 8)],
        Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: air),
            child: _BareField(
              controller: _text,
              focusNode: _focus,
              hintText: widget.hintText,
              enabled: enabled,
              keyboardType: widget.keyboardType,
              onChanged: widget.onChanged,
            ),
          ),
        ),
        if (end != null) ...[const SizedBox(width: 8), addOn(end)],
      ],
    );
    final direction = widget.textDirection;
    return HologramField(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      enabled: enabled,
      focusNode: _focus,
      child: RawInputGroup(
        focusNode: _focus,
        enabled: enabled,
        isError: widget.errorText != null,
        builder: (context, states, child) => _groupFrame(
          context,
          states,
          layers,
          child,
          // Text at the edge of the field is where a text field's is.
          padding: EdgeInsetsDirectional.only(
            start: lead == null ? edge : room.left,
            end: end == null ? edge : room.left,
          ),
        ),
        child: direction == null
            ? row
            : Directionality(textDirection: direction, child: row),
      ),
    );
  }
}

/// A field to choose several options from a list.
///
/// The chosen ones are shown as tags. The list stays open while the user
/// chooses, and closes with Escape or a press outside.
///
/// {@category Inputs}
class HologramMultiSelect<T> extends StatelessWidget {
  /// A field for [options], with [values] chosen.
  const HologramMultiSelect({
    super.key,
    required this.options,
    required this.values,
    required this.labelOf,
    required this.onChanged,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.style,
    this.menuStyle,
  });

  /// The options.
  final List<T> options;

  /// The chosen options.
  final Set<T> values;

  /// The text of an option.
  final String Function(T value) labelOf;

  /// Called with the chosen options after a change; null disables it.
  final ValueChanged<Set<T>>? onChanged;

  /// The label above it.
  final String? labelText;

  /// Shown while nothing is chosen.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// The name for a screen reader, for a field without a label.
  final String? semanticLabel;

  /// The style of the field, over [HologramThemeData.multiSelectStyle] and then
  /// [HologramThemeData.textFieldStyle].
  ///
  /// Uses `sideColor` for the surface and its border, `padding`, `minimumSize`
  /// and `mouseCursor`.
  final RawStyle? style;

  /// The style of the list and its rows, as [HologramMenu.style].
  final RawStyle? menuStyle;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.multiSelectStyle, theme.textFieldStyle];
    final change = onChanged;
    final enabled = change != null;
    final words = RawWidgetsLocalizations.of(context);
    final chosen = [
      for (final o in options)
        if (values.contains(o)) o,
    ];
    void flip(T option) {
      final next = {...values};
      if (!next.remove(option)) next.add(option);
      change?.call(next);
    }

    return HologramField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      child: RawPopover(
        motion: theme.motion.materialize,
        arrowKeyNavigation: true,
        semanticLabel: semanticLabel ?? labelText,
        placement: const RawPopoverPlacement(gap: 6, matchAnchorWidth: true),
        anchorBuilder: (context, anchor) => RawButton(
          onPressed: enabled ? anchor.toggle : null,
          // Its field names it (a semanticLabel of its own names it outside
          // one); what is chosen is its value.
          semanticLabel: semanticLabel,
          semanticValue: chosen.isEmpty
              ? hintText
              : chosen.map(labelOf).join(words.listSeparator),
          expanded: anchor.isOpen,
          excludeSemantics: true,
          mouseCursor: hologramCursor(layers),
          builder: (context, states, _) => _groupFrame(
            context,
            {...states, if (errorText != null) WidgetState.error},
            layers,
            padding: const EdgeInsetsDirectional.fromSTEB(8, 6, 12, 6),
            Row(
              children: [
                Expanded(
                  child: chosen.isEmpty
                      ? Padding(
                          padding: const EdgeInsetsDirectional.only(start: 6),
                          child: Text(
                            hintText ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.body.copyWith(
                              color: c.inkFaint,
                            ),
                          ),
                        )
                      : Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final o in chosen)
                              // A tag here only shows the choice: the
                              // field is one key, and the panel's rows
                              // undo a choice.
                              _FieldTag(
                                label: labelOf(o),
                                focused: false,
                                onDeleted: null,
                                dim: !enabled,
                                effects: RawStyleOf(layers, const {}).effects,
                              ),
                          ],
                        ),
                ),
                const SizedBox(width: 8),
                IconTheme.merge(
                  data: IconThemeData(
                    color: enabled ? c.inkMuted : c.inkFaint,
                    size: hologramGlyphSize(context, 18),
                  ),
                  child: HologramTheme.glyph(
                    context,
                    anchor.isOpen ? RawGlyph.collapse : RawGlyph.expand,
                  ),
                ),
              ],
            ),
          ),
        ),
        overlayBuilder: (context, info) => HologramPanel(
          animation: info.animation,
          buildDown: info.side == RawPopoverSide.below,
          style: menuStyle,
          child: HologramFieldRows(
            child: MenuColumn(
              maxHeight: info.maxSize.height,
              items: [
                for (final o in options)
                  RawButton(
                    onPressed: () => flip(o),
                    checked: values.contains(o),
                    semanticLabel: labelOf(o),
                    excludeSemantics: true,
                    builder: (context, states, _) => HologramMenuRow(
                      label: Text(labelOf(o)),
                      states: states,
                      chosen: values.contains(o),
                      style: menuStyle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('options', options.length))
      ..add(IterableProperty<T>('values', values));
  }
}
