part of 'text_field.dart';

/// A tag input: the chosen values as tags in a well, the words being typed
/// on a line under them. Enter or a separator (a comma) makes the words a
/// tag: one of the [options] it suggests in a menu window under the well,
/// or, with [onCreate], the words themselves. Backspace on empty words
/// moves to the last tag; Backspace or Delete on a tag, or its cross,
/// removes it.
///
/// ```dart
/// PixelTagInput<String>(labelText: 'Genres', values: genres, options: allGenres, onChanged: (v) => setState(() => genres = v))
/// ```
///
/// {@category Forms}
class PixelTagInput<T extends Object> extends StatefulWidget {
  /// A tag input holding [values].
  const PixelTagInput({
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

  /// The chosen values, in order.
  final List<T> values;

  /// Called with the new list when a tag is added or removed.
  final ValueChanged<List<T>> onChanged;

  /// What typing suggests (less what is chosen).
  final Iterable<T> options;

  /// A value's words.
  final String Function(T value) displayStringForOption;

  /// Makes a value of typed words, or null to refuse them; null takes only
  /// the [options].
  final T? Function(String words)? onCreate;

  /// The most tags it takes; null, no limit.
  final int? maxTags;

  /// Typed text that ends a tag.
  final List<String> separators;

  /// The words being typed; null, its own.
  final TextEditingController? controller;

  /// The typing line's focus node.
  final FocusNode? focusNode;

  /// The words over the well.
  final String? labelText;

  /// The words on an empty typing line while no tag is chosen.
  final String? hintText;

  /// Help under the well.
  final String? helperText;

  /// What is wrong, under the well.
  final String? errorText;

  /// Whether it takes input.
  final bool enabled;

  /// Overrides, over [PixelThemeData.tagInputStyle] (then
  /// [PixelThemeData.textFieldStyle]), for the well in each state: its face
  /// (`backgroundColor`), outline (`sideColor`) and room inside
  /// (`padding`, 5, 3, 4, 3 art pixels of its own); and the tags' face
  /// (a whole `PixelStyleSlots.ramp`).
  ///
  /// Reads only `backgroundColor`, `sideColor`, `padding` and `slots`.
  final PixelStyle? style;

  /// Overrides, over [PixelThemeData.menuStyle], for the suggestions, as
  /// [PixelMenuWindow.style] and [PixelMenuRow.style] read them.
  final PixelStyle? menuStyle;

  @override
  State<PixelTagInput<T>> createState() => _PixelTagInputState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('values', values))
      ..add(IntProperty('maxTags', maxTags, defaultValue: null));
  }
}

class _PixelTagInputState<T extends Object> extends State<PixelTagInput<T>> {
  FocusNode? _own;
  FocusNode get _focus =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'PixelTagInput'));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final grid = PixelGrid.of(context);
    final layers = [widget.style, theme.tagInputStyle, theme.textFieldStyle];
    final enabled = widget.enabled;
    final show = widget.displayStringForOption;
    return PixelField(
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
        fieldBuilder: (context, field) => PixelTextField._bare(
          controller: field.controller,
          focusNode: field.focusNode,
          hintText: widget.values.isEmpty ? widget.hintText : null,
          enabled: enabled,
          onEditingComplete: field.submit,
          style: widget.style,
        ),
        tagBuilder: (context, value, tag) => _InputTag(
          label: show(value),
          focused: tag.focused,
          onDeleted: enabled ? tag.onDeleted : null,
          layers: layers,
        ),
        optionBuilder: (context, option, states) => PixelMenuRow(
          label: Text(show(option)),
          states: states,
          style: widget.menuStyle,
        ),
        // Two art pixels under the well, clear of its focus brackets.
        surfaceBuilder: (context, list) => Padding(
          padding: EdgeInsets.only(top: grid.art(2)),
          child: PixelMenuWindow(
            style: widget.menuStyle,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: grid.art(3)),
              child: list,
            ),
          ),
        ),
        layoutBuilder: (context, tags, field) => RawInputGroup(
          focusNode: _focus,
          enabled: enabled,
          isError: RawInputDecorator.isErrorOf(context),
          builder: (context, states, child) {
            final look = PixelStyleOf(layers, states);
            final room =
                look.artPadding(grid, Directionality.of(context)) ??
                pixelInsetsFor(Directionality.of(context), 3, 3, 3, 3);
            return PixelFocusMark(
              shown: states.contains(WidgetState.focused),
              child: PixelPaint(
                minSize: (24, 20),
                painter: (canvas) => canvas.well(
                  colors: theme.colors,
                  effects: theme.effects,
                  hovered: states.contains(WidgetState.hovered),
                  disabled: !enabled,
                  error: states.contains(WidgetState.error),
                  fill: enabled ? look.backgroundColor : null,
                  edge: look.sideColor,
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    grid.art(room.left),
                    grid.art(room.top),
                    grid.art(room.right),
                    grid.art(room.bottom),
                  ),
                  child: child,
                ),
              ),
            );
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (tags.isNotEmpty) ...[
                Wrap(
                  spacing: grid.art(2),
                  runSpacing: grid.art(2),
                  children: tags,
                ),
                const PixelGapY(2),
              ],
              field,
            ],
          ),
        ),
      ),
    );
  }
}

// A tag in the well: a small tile of the fill colour, its words and a cross
// that removes it; the corner brackets when the keyboard is on it.
class _InputTag extends StatelessWidget {
  const _InputTag({
    required this.label,
    required this.focused,
    required this.onDeleted,
    required this.layers,
  });

  final String label;
  final bool focused;
  final VoidCallback? onDeleted;
  final List<PixelStyle?> layers;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final ramp =
        PixelStyleOf(layers, const {}).slot(PixelStyleSlots.ramp) ?? c.fill;
    final delete = onDeleted;
    final ink = delete == null ? c.textFaint : ramp.onFace;
    return RawTapTargetPadding(
      child: PixelFocusMark(
        shown: focused,
        child: PixelPaint(
          minSize: (0, 14),
          painter: (canvas) {
            final s = PixelShape.box(
              canvas.width,
              canvas.height,
              PixelCorners.small,
            );
            if (delete == null) {
              canvas
                ..shape(s, c.well.face)
                ..runs(s.outline(), c.textFaint);
              return;
            }
            canvas
              ..shape(s, ramp.face)
              ..runs(s.outline(), ramp.edge);
          },
          child: Padding(
            // Over and under the words, so no letter's tail meets the edge.
            padding: EdgeInsetsDirectional.fromSTEB(
              grid.art(3),
              grid.art(2),
              grid.art(delete == null ? 3 : 1),
              grid.art(2),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: pixelLabel(
                    Text(label),
                    style: theme.textTheme.label,
                    color: ink,
                  ),
                ),
                if (delete != null) ...[
                  const PixelGapX(1),
                  ExcludeSemantics(
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: delete,
                        child: PixelIcon(PixelIcons.close, color: ink),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
