import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'editing.dart';
import 'menu.dart';
import 'text_field.dart';

/// A group of checkboxes: a [legendText] over them, a [helperText] or an
/// [errorText] under the last. The legend names the group to a screen
/// reader; with an [errorText], every checkbox in it shows the error.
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

  /// Its checkboxes.
  final List<Widget> children;

  /// What the group is, over it.
  final String? legendText;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it, in place of [helperText].
  final String? errorText;

  /// Whether a choice is required: a star after the legend, and said.
  final bool required;

  /// Whether its words read as on; the checkboxes turn off on their own.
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
Widget _groupFrame(
  BuildContext context,
  Set<WidgetState> states,
  List<RawStyle?> layers,
  Widget child, {
  EdgeInsetsGeometry? padding,
}) {
  final theme = HologramTheme.of(context);
  final look = RawStyleOf(layers, states);
  // As tall as a text field: its height, and the words' growth with the
  // reader's text size.
  final body = theme.textTheme.body;
  final line = (body.fontSize ?? 15) * (body.height ?? 1.4);
  final grown =
      MediaQuery.textScalerOf(context).scale(body.fontSize ?? 15) *
          (body.height ?? 1.4) -
      line;
  return HologramSurface(
    kind: HologramSurfaceKind.control,
    states: states,
    color: look.sideColor,
    radius: theme.controlRadius,
    child: ConstrainedBox(
      constraints: BoxConstraints(
        minHeight:
            look.minimumSize?.height ??
            theme.controlHeight + (grown > 0 ? grown : 0),
      ),
      child: Padding(
        padding:
            look.padding(Directionality.of(context)) ??
            padding ??
            const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
  });

  final String label;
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
    return HologramSurface(
      kind: HologramSurfaceKind.chip,
      states: {if (focused) WidgetState.focused, if (off) WidgetState.disabled},
      radius: 999,
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          10,
          3,
          delete == null ? 10 : 4,
          3,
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
                      radius: 999,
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

/// A field of tags: words become a tag on Enter or a comma, chosen from
/// [options] in a panel as they match, or made new by [onCreate]. Backspace
/// at the field's start reaches the last tag; the arrows walk the tags.
/// Built on ui_core's `RawTagInput`.
///
/// {@category Inputs}
class HologramTagInput<T extends Object> extends StatefulWidget {
  /// A field of [values].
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

  /// Called with the tags after one is added or taken away.
  final ValueChanged<List<T>> onChanged;

  /// What it offers as the words match.
  final Iterable<T> options;

  /// A tag's words.
  final String Function(T value) displayStringForOption;

  /// Makes a tag of words no option matches; null takes options only.
  final T? Function(String words)? onCreate;

  /// The most tags it takes.
  final int? maxTags;

  /// What ends a tag besides Enter.
  final List<String> separators;

  /// Its words.
  final TextEditingController? controller;

  /// The focus node.
  final FocusNode? focusNode;

  /// Its label, over it.
  final String? labelText;

  /// Its hint, in it while there are no tags.
  final String? hintText;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it in the danger light.
  final String? errorText;

  /// Whether it takes words.
  final bool enabled;

  /// Its style over [HologramThemeData.tagInputStyle], then the text
  /// field's: `sideColor`, `padding`, `minimumSize`.
  final RawStyle? style;

  /// The panel's and its rows' style, as [HologramMenu.style].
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
        ),
        optionBuilder: (context, option, states) => HologramMenuRow(
          label: Text(show(option)),
          states: states,
          style: widget.menuStyle,
        ),
        surfaceBuilder: (context, list) => Padding(
          padding: const EdgeInsets.only(top: 6),
          child: HologramPanel(
            buildDown: true,
            style: widget.menuStyle,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: list,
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
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          ),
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
                child: IntrinsicWidth(stepWidth: 120, child: field),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A field and what belongs with it in one frame: a unit after a figure, a
/// scheme before an address, a key that copies. The frame lights when the
/// field has the focus. Built on ui_core's `RawInputGroup`.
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
  /// A field between [leading] and [trailing].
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

  /// What stands before the words: a glyph, a scheme, a key.
  final Widget? leading;

  /// What stands after them: a unit, a key.
  final Widget? trailing;

  /// Its words.
  final TextEditingController? controller;

  /// The field's focus node.
  final FocusNode? focusNode;

  /// Its label, over it.
  final String? labelText;

  /// Its hint, in it while it is empty.
  final String? hintText;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it in the danger light.
  final String? errorText;

  /// The keyboard it asks for.
  final TextInputType? keyboardType;

  /// Called as the words change.
  final ValueChanged<String>? onChanged;

  /// Whether it takes words.
  final bool enabled;

  /// The direction of the words and add-ons, where it is not the page's:
  /// left to right for an address in a right-to-left app, as a browser
  /// keeps a URL field. Null: the page's. The label and the help keep the
  /// page's.
  final TextDirection? textDirection;

  /// Its style over [HologramThemeData.inputGroupStyle], then the text
  /// field's.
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
    Widget addOn(Widget part) => DefaultTextStyle(
      style: theme.textTheme.body.copyWith(
        color: enabled ? c.inkMuted : c.inkFaint,
      ),
      child: IconTheme.merge(
        data: IconThemeData(
          color: enabled ? c.inkMuted : c.inkFaint,
          size: hologramGlyphSize(context, 18),
        ),
        child: part,
      ),
    );
    final lead = widget.leading;
    final end = widget.trailing;
    final row = Row(
      children: [
        if (lead != null) ...[addOn(lead), const SizedBox(width: 8)],
        Expanded(
          child: _BareField(
            controller: _text,
            focusNode: _focus,
            hintText: widget.hintText,
            enabled: enabled,
            keyboardType: widget.keyboardType,
            onChanged: widget.onChanged,
          ),
        ),
        if (end != null) ...[const SizedBox(width: 8), addOn(end)],
      ],
    );
    final own = widget.textDirection;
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
        builder: (context, states, child) =>
            _groupFrame(context, states, layers, child),
        child: own == null
            ? row
            : Directionality(textDirection: own, child: row),
      ),
    );
  }
}

/// A choice of several from a list: the chosen ones as tags in a field,
/// and a panel of the options under it, each checked when chosen; a press
/// on a checked one undoes it. The panel stays open while choosing; Escape
/// or a press outside closes it.
///
/// {@category Inputs}
class HologramMultiSelect<T> extends StatelessWidget {
  /// A choice among [options], [values] chosen.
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

  /// The options chosen.
  final Set<T> values;

  /// An option's words.
  final String Function(T value) labelOf;

  /// Called with the options chosen after a change; null disables it.
  final ValueChanged<Set<T>>? onChanged;

  /// Its label, over it.
  final String? labelText;

  /// Its hint, in it while none is chosen.
  final String? hintText;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it in the danger light.
  final String? errorText;

  /// What a screen reader calls it, without a label.
  final String? semanticLabel;

  /// The field's style over [HologramThemeData.multiSelectStyle].
  final RawStyle? style;

  /// The panel's and its rows' style, as [HologramMenu.style].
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
                          padding: const EdgeInsetsDirectional.only(start: 4),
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
