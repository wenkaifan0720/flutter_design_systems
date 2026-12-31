part of 'text_field.dart';

/// A text field for several values, each shown as a tag.
///
/// Enter or one of the [separators] adds a value. Backspace in the empty field
/// goes to the last tag, and deletes it when it is pressed again.
///
/// ```dart
/// PixelTagInput<String>(labelText: 'Genres', values: genres, options: allGenres, onChanged: (v) => setState(() => genres = v))
/// ```
///
/// {@category Forms}
class PixelTagInput<T extends Object> extends StatefulWidget {
  /// A field with [values].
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

  /// The values, in order.
  final List<T> values;

  /// Called with the new tags.
  final ValueChanged<List<T>> onChanged;

  /// The options it suggests while the user types.
  final Iterable<T> options;

  /// The text of a value.
  final String Function(T value) displayStringForOption;

  /// Makes a value from the typed text, or returns null to refuse it. When this
  /// is null, only [options] can be added.
  final T? Function(String words)? onCreate;

  /// The most tags; null for any number.
  final int? maxTags;

  /// The characters that end a tag, besides Enter.
  final List<String> separators;

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// Shown while there are no values.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// Whether it can be used.
  final bool enabled;

  /// Its style, over [PixelThemeData.tagInputStyle], then
  /// [PixelThemeData.textFieldStyle].
  ///
  /// Uses only `backgroundColor`, `sideColor`, `padding` and `slots` for the
  /// box, and `foregroundColor` and `textStyle` for the typed text.
  final PixelStyle? style;

  /// The style of the list of options, over [PixelThemeData.menuStyle].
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
        highlightFollowsPointer: true,
        focusedByKeysOnly: true,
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
        tagBuilder: (context, value, tag) {
          final drawn = _InputTag(
            label: show(value),
            focused: tag.focused,
            onDeleted: enabled ? tag.onDeleted : null,
            layers: layers,
          );
          return enabled ? tag.withRemoveTarget(drawn) : drawn;
        },
        optionBuilder: (context, option, states) => PixelMenuRow(
          label: Text(show(option)),
          states: states,
          style: widget.menuStyle,
        ),
        // Two art pixels off the well, clear of its focus brackets.
        motion: theme.motion.travel(3),
        surfaceBuilder: (context, list) => Padding(
          padding: EdgeInsets.symmetric(vertical: grid.art(2)),
          child: PixelMenuWindow(
            animation: RawCombobox.animationOf(context),
            style: widget.menuStyle,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: grid.art(3)),
              child: PixelFieldRows(child: list),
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
                pixelRoom(theme, (left: 3, top: 3, right: 3, bottom: 3));
            return PixelFocusMark(
              shown: states.contains(WidgetState.focused),
              child: PixelPaint(
                minSize: (24, pixelLeast(theme, 20)),
                painter: (canvas) => canvas.well(
                  colors: theme.colors,
                  effects: look.relief(theme.relief),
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
              // The text starts where a text field's does.
              Padding(
                padding: EdgeInsetsDirectional.only(
                  start: grid.art(
                    pixelRoom(theme, (
                      left: 2,
                      top: 0,
                      right: 0,
                      bottom: 0,
                    )).left,
                  ),
                ),
                child: field,
              ),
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
      // The tag's own node says its words and removes it.
      mergeSemantics: false,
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
