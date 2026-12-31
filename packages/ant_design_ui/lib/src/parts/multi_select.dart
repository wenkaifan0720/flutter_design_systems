import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/metrics.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'dropdown.dart';
import 'field.dart';
import 'input.dart';
import 'opening.dart';
import 'options.dart';

/// A field to select several options, which it shows as tags. The user types to
/// find one.
///
/// With [onCreate], other texts can be added too. Backspace in the empty field
/// deletes the last tag.
///
/// ```dart
/// AntMultiSelect<String>(
///   labelText: 'Labels',
///   values: labels,
///   options: const ['Design', 'Research', 'Writing'],
///   onChanged: (next) => setState(() => labels = next),
/// )
/// ```
///
/// {@category Inputs}
class AntMultiSelect<T extends Object> extends StatefulWidget {
  /// A field with a tag for each of [values].
  const AntMultiSelect({
    super.key,
    required this.values,
    required this.onChanged,
    this.options = const [],
    this.search,
    this.debounceDuration,
    this.displayStringForOption = _words,
    this.isOptionEnabled,
    this.onCreate,
    this.maxCount,
    this.separators = const [','],
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.required = false,
    this.size,
    this.variant,
    this.style,
    this.popupStyle,
  });

  /// The values.
  final List<T> values;

  /// Called with the new values when a tag is added or deleted; null disables
  /// it.
  final ValueChanged<List<T>>? onChanged;

  /// The options, in order.
  final Iterable<T> options;

  /// Finds the options for the typed text, such as on a server, instead of
  /// [options].
  final FutureOr<Iterable<T>> Function(String query)? search;

  /// How long it waits after a key before it calls [search]; null doesn't wait.
  final Duration? debounceDuration;

  /// The label of an option.
  final String Function(T value) displayStringForOption;

  /// Whether an option can be selected; all can when null.
  final bool Function(T option)? isOptionEnabled;

  /// Makes a value from the typed text; null when the text isn't good. Without
  /// it only [options] can be chosen.
  final T? Function(String text)? onCreate;

  /// How many values it can have; null for no limit.
  final int? maxCount;

  /// The characters that end a tag, besides Enter.
  final List<String> separators;

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// The name for a screen reader; [labelText] when null.
  final String? semanticLabel;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  /// The size; when null, that of its form, or [AntSize.middle] without one.
  final AntSize? size;

  /// How the field looks; when null, as in its form.
  final AntFieldVariant? variant;

  /// Its style, over [AntThemeData.selectStyle].
  final AntStyle? style;

  /// The style of the list, over [AntThemeData.dropdownStyle].
  final AntStyle? popupStyle;

  static String _words(Object value) => value.toString();

  @override
  State<AntMultiSelect<T>> createState() => _AntMultiSelectState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('values', values))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<List<T>>>.has('onChanged', onChanged),
      )
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

class _AntMultiSelectState<T extends Object> extends State<AntMultiSelect<T>> {
  FocusNode? _own;
  bool _over = false;

  FocusNode get _focus =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'AntMultiSelect'));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  bool get _enabled => widget.onChanged != null;

  @override
  Widget build(BuildContext context) {
    final layers = antFieldLayers(
      widget.style,
      AntTheme.of(context).selectStyle,
      AntFormScope.variantOf(context, widget.variant),
    );
    final own = AntFormScope.sizeOf(context, widget.size);
    final name = widget.labelText ?? widget.semanticLabel;
    final change = widget.onChanged;
    return antField(
      size: own,
      labelText: name,
      showsLabel: widget.labelText != null,
      helperText: widget.helperText,
      errorText: widget.errorText,
      required: widget.required,
      enabled: _enabled,
      focusNode: _focus,
      child: IgnorePointer(
        ignoring: !_enabled,
        child: RawTagInput<T>(
          values: widget.values,
          onChanged: change ?? (_) {},
          options: widget.options,
          search: widget.search,
          debounceDuration: widget.debounceDuration,
          isOptionEnabled: widget.isOptionEnabled,
          highlightFollowsPointer: true,
          loadingBuilder: antOptionsLoading,
          errorBuilder: (context, error) =>
              antOptionsFailed(context, error, style: widget.popupStyle),
          displayStringForOption: widget.displayStringForOption,
          onCreate: widget.onCreate,
          maxTags: widget.maxCount,
          separators: widget.separators,
          controller: widget.controller,
          focusNode: _focus,
          semanticLabel: name,
          fieldBuilder: (context, field) => _entry(layers, own, field),
          tagBuilder: (context, value, tag) {
            final drawn = _tag(
              context,
              own,
              widget.displayStringForOption(value),
              focused: tag.focused,
              onDeleted: tag.onDeleted,
            );
            return _enabled ? tag.withRemoveTarget(drawn) : drawn;
          },
          optionBuilder: (context, option, states) => AntRow(
            label: Text(widget.displayStringForOption(option)),
            states: antOptionStates(states),
            style: widget.popupStyle,
          ),
          motion: antPopoverMotion,
          surfaceBuilder: (context, list) =>
              AntOptionsPiece(style: widget.popupStyle, child: list),
          layoutBuilder: (context, tags, field) => ListenableBuilder(
            listenable: _focus,
            builder: (context, _) => _box(layers, own, tags, field),
          ),
        ),
      ),
    );
  }

  Widget _entry(AntLayers layers, AntSize size, RawComboboxField field) {
    final part = AntPart(context, layers, {
      if (!_enabled) WidgetState.disabled,
    }, size: size);
    final style = _low(part, antEntryStyle(part));
    return RawTextField(
      controller: field.controller,
      focusNode: field.focusNode,
      enabled: _enabled,
      hintText: widget.values.isEmpty ? widget.hintText : null,
      onSubmitted: (_) => field.submit(),
      style: style,
      cursorColor: part.isMobile ? part.colors.primary.base : style.color!,
      cursorWidth: part.isMobile ? 2 : 1,
      builder: (context, details) => antEntry(
        details,
        part,
        style,
        hintText: widget.values.isEmpty ? widget.hintText : null,
        oneLine: true,
      ),
    );
  }

  // A tag is 8 lower than the box; 2 and the box's line are round it.
  double _tagHeight(AntPart part) {
    final scaler = MediaQuery.textScalerOf(context);
    if (part.isMobile) return scaler.scale(24);
    final words = part.words;
    final line = words.fontSize! * words.height!;
    return scaler.scale(line) + part.height - line - 8;
  }

  // Words in a line no higher than a tag.
  TextStyle _low(AntPart part, TextStyle style) => style.copyWith(
    height: math.min(
      style.height!,
      (part.isMobile ? 24 : part.height - 8) / style.fontSize!,
    ),
  );

  Widget _box(AntLayers layers, AntSize size, List<Widget> tags, Widget field) {
    final part = AntPart(context, layers, {
      if (!_enabled) WidgetState.disabled,
      if (_over) WidgetState.hovered,
      if (_focus.hasFocus) WidgetState.focused,
      if (widget.errorText != null || RawInputDecorator.isErrorOf(context))
        WidgetState.error,
    }, size: size);
    final phone = part.isMobile;
    final variant = AntFormScope.variantOf(context, widget.variant);
    final high = _tagHeight(part);
    final edge = antFieldEdge(part, variant);
    final pieces = Wrap(
      spacing: 4,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ...tags,
        ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: tags.isEmpty ? double.infinity : 48,
          ),
          child: SizedBox(
            height: high,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: tags.isEmpty ? null : 1,
              child: tags.isEmpty ? field : IntrinsicWidth(child: field),
            ),
          ),
        ),
      ],
    );
    final Widget body;
    if (phone) {
      body = pieces;
    } else {
      final active = _focus.hasFocus && _enabled;
      body = antUnderline(
        part,
        variant: variant,
        active: active,
        child: AntSurface(
          face: antFieldFace(part, variant: variant, active: active),
          child: Padding(
            padding: part.padding(
              EdgeInsetsDirectional.only(
                start: tags.isEmpty ? edge : 4,
                end: edge,
                top: 4,
                bottom: 4,
              ),
            ),
            child: Row(
              children: [
                Expanded(child: pieces),
                SizedBox(width: part.metrics.xs),
                AntIcon(
                  AntIcons.downOutlined,
                  size: part.type.small.fontSize,
                  color: part.iconInk(part.colors.textQuaternary),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return MouseRegion(
      onEnter: (_) => setState(() => _over = true),
      onExit: (_) => setState(() => _over = false),
      cursor: SystemMouseCursors.text,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: _enabled ? _focus.requestFocus : null,
        child: body,
      ),
    );
  }

  Widget _tag(
    BuildContext context,
    AntSize size,
    String words, {
    required bool focused,
    required VoidCallback onDeleted,
  }) {
    final part = AntPart(context, const [], {
      if (focused) WidgetState.focused,
      if (!_enabled) WidgetState.disabled,
    }, size: size);
    final c = part.colors;
    final style = _low(
      part,
      part.isMobile ? part.type.base : part.words,
    ).copyWith(color: part.inkOwn);
    final corners = part.corners;
    return part.surface(
      AntFace(
        fill: c.fillSecondary,
        radius: size == AntSize.small ? corners.xs : corners.sm,
      ),
      child: Container(
        constraints: BoxConstraints(minHeight: _tagHeight(part)),
        padding: EdgeInsetsDirectional.only(
          start: part.metrics.xs,
          end: part.metrics.xs / 2,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            Flexible(
              child: Text(
                words,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: style,
              ),
            ),
            // A screen reader takes a tag away with the tag's own action.
            if (_enabled) _TagCross(onPressed: onDeleted),
          ],
        ),
      ),
    );
  }
}

class _TagCross extends StatefulWidget {
  const _TagCross({required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<_TagCross> createState() => _TagCrossState();
}

class _TagCrossState extends State<_TagCross> {
  bool _over = false;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, const [], const {});
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _over = true),
      onExit: (_) => setState(() => _over = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: widget.onPressed,
        child: Padding(
          padding: EdgeInsets.all(part.isMobile ? 4 : 0),
          child: AntIcon(
            AntIcons.closeOutlined,
            size: 10,
            color: _over ? part.colors.text : part.colors.textTertiary,
          ),
        ),
      ),
    );
  }
}
