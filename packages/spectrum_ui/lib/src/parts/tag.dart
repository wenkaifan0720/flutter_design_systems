import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/scale.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'text_field.dart';

/// A small label for a category, a filter that is on or off, or a chosen value
/// that can be removed.
///
/// ```dart
/// SpectrumTag(
///   label: const Text('Print'),
///   selected: printed,
///   onSelected: (on) => setState(() => printed = on),
/// )
/// ```
///
/// Put several into a [SpectrumTagGroup].
///
/// {@category Inputs}
class SpectrumTag extends StatelessWidget {
  /// A tag with [label].
  const SpectrumTag({
    super.key,
    required this.label,
    this.icon,
    this.selected = false,
    this.onSelected,
    this.onPressed,
    this.onRemoved,
    this.removeLabel,
    this.emphasized = false,
    this.size,
    this.enabled = true,
    this.focusNode,
    this.statesController,
    this.style,
  }) : assert(
         onSelected == null || onPressed == null,
         'a press chooses the tag or acts, not both',
       );

  /// The label.
  final Widget label;

  /// An icon or a small avatar before the label.
  final Widget? icon;

  /// Whether it is selected.
  final bool selected;

  /// Called with the new value when pressed; null means it can't be selected.
  /// It can't be combined with [onPressed].
  final ValueChanged<bool>? onSelected;

  /// Called when pressed, for a tag that does something else than being
  /// selected.
  final VoidCallback? onPressed;

  /// Called when its remove button is pressed; null shows no button.
  final VoidCallback? onRemoved;

  /// The name of the remove button for a screen reader; "Delete" and the label
  /// when null.
  final String? removeLabel;

  /// Whether it has the accent colour while it is selected, instead of black.
  final bool emphasized;

  /// The size; when null, that of its form, or medium without one.
  final SpectrumSize? size;

  /// Whether it can be used.
  final bool enabled;

  /// The focus node of a tag that can be pressed; null creates one.
  final FocusNode? focusNode;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [SpectrumThemeData.tagStyle].
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    if (onRemoved == null) return _tag(context);
    final cross = _cross(context);
    if (onSelected == null && onPressed == null) {
      return IntrinsicWidth(
        child: RawListRow(
          control: cross,
          builder: (context, room) => _tag(context, room: room),
        ),
      );
    }
    final width = SpectrumPart(
      context,
      _layers(context),
      const {},
      size: _size(context),
    ).height;
    // The press of the tag ends where the cross begins.
    return _Hovered(
      builder: (context, over) => Stack(
        children: [
          Padding(
            padding: EdgeInsetsDirectional.only(end: width),
            child: _tag(context, isOver: over, crossWidth: width),
          ),
          PositionedDirectional(
            end: 0,
            top: 0,
            bottom: 0,
            width: width,
            // What the tag opens isn't the cross's.
            child: RawOpener(
              isOpen: null,
              child: ExcludeFocus(
                excluding: SpectrumOneStop.of(context),
                child: Center(child: cross),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cross(BuildContext context) => spectrumTagCross(
    semanticLabel:
        removeLabel ??
        [
          RawWidgetsLocalizations.of(context).deleteButtonTooltip,
          ?switch (label) {
            Text(:final data?) => data,
            Text(:final textSpan?) => textSpan.toPlainText(),
            _ => null,
          },
        ].join(' '),
    onPressed: enabled ? onRemoved : null,
    size: _size(context),
    style: selected && enabled
        ? SpectrumStyle(
            iconColor: WidgetStatePropertyAll(
              _ink(SpectrumPart(context, _layers(context), _still)),
            ),
          )
        : null,
  );

  Set<WidgetState> get _still => {if (selected) WidgetState.selected};

  SpectrumSize _size(BuildContext context) =>
      SpectrumFormScope.sizeOf(context, size);

  List<SpectrumStyle?> _layers(BuildContext context) => [
    style,
    SpectrumTheme.of(context).tagStyle,
  ];

  Color _ink(SpectrumPart part) => part.ink(
    part.isDisabled
        ? part.colors.disabled
        : selected
        ? emphasized
              ? const Color(0xFFFFFFFF)
              : part.colors.gray[25]
        : part.inkOwn,
  );

  // [room] is the place of the cross in the tag, and [crossWidth] the width of
  // one beside it, where the tag's surface goes on.
  Widget _tag(
    BuildContext context, {
    Widget? room,
    bool isOver = false,
    double crossWidth = 0,
  }) {
    final change = onSelected;
    final press =
        onPressed ?? (change == null ? null : () => change(!selected));
    if (press == null) {
      return MergeSemantics(
        child: _Hovered(
          builder: (context, over) => _face(context, {
            ..._still,
            if (!enabled) WidgetState.disabled,
            if (over && enabled) WidgetState.hovered,
          }, room: room),
        ),
      );
    }
    return RawButton(
      onPressed: enabled ? press : null,
      selected: selected,
      semanticSelected: change == null ? null : selected,
      focusNode: focusNode,
      statesController: statesController,
      mouseCursor: SpectrumPart.cursor(_layers(context), enabled: enabled),
      builder: (context, states, _) => SpectrumPressable(
        child: _face(context, {
          ...SpectrumOpener.statesOf(context, states),
          if (isOver && enabled) WidgetState.hovered,
        }, crossWidth: crossWidth),
      ),
    );
  }

  Widget _face(
    BuildContext context,
    Set<WidgetState> states, {
    Widget? room,
    double crossWidth = 0,
  }) {
    final part = SpectrumPart(
      context,
      _layers(context),
      states,
      size: _size(context),
    );
    final c = part.colors;
    final ink = _ink(part);
    final sign = icon;
    final (rest, active) = !selected
        ? (c.gray[100], c.gray[200])
        : emphasized
        ? c.strongFill(c.accent)
        : (c.body, c.heading);
    final face = SpectrumFace(
      fill: part.isDisabled
          ? c.disabledFill
          : part.isActive
          ? active
          : rest,
      radius: part.radius,
    );
    final content = ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: part.look.minimumSize?.width ?? part.height,
        minHeight: part.look.minimumSize?.height ?? part.heightOf(context),
      ),
      child: Padding(
        padding: part.padding(
          EdgeInsetsDirectional.only(
            start: sign == null ? part.edge : part.edge - part.iconInset,
            end: crossWidth > 0
                ? part.gap
                : room == null
                ? part.edge
                : 0,
          ),
        ),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: SpectrumWords(
            style: part.text(part.words, ink),
            icon: part.iconInk(ink),
            iconSize: part.look.iconSize ?? part.line,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: part.gap,
              children: [
                ?sign,
                Flexible(child: label),
                ?room,
              ],
            ),
          ),
        ),
      ),
    );
    if (crossWidth == 0) return part.surface(face, child: content);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        PositionedDirectional(
          start: 0,
          end: -crossWidth,
          top: 0,
          bottom: 0,
          child: part.surface(face, child: const SizedBox.expand()),
        ),
        content,
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(
        ObjectFlagProperty<ValueChanged<bool>>.has('onSelected', onSelected),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(ObjectFlagProperty<VoidCallback>.has('onRemoved', onRemoved))
      ..add(StringProperty('removeLabel', removeLabel, defaultValue: null))
      ..add(FlagProperty('emphasized', value: emphasized, ifTrue: 'emphasized'))
      ..add(EnumProperty<SpectrumSize>('size', size, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifTrue: 'enabled'))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

// Tells [builder] whether a pointer is over it.
class _Hovered extends StatefulWidget {
  const _Hovered({required this.builder});

  final Widget Function(BuildContext context, bool over) builder;

  @override
  State<_Hovered> createState() => _HoveredState();
}

class _HoveredState extends State<_Hovered> {
  bool _over = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _over = true),
    onExit: (_) => setState(() => _over = false),
    child: widget.builder(context, _over),
  );
}

/// Several [SpectrumTag]s with a label, in as many lines as they need.
///
/// ```dart
/// SpectrumTagGroup(
///   labelText: 'Kinds',
///   children: [
///     for (final kind in kinds)
///       SpectrumTag(label: Text(kind), onRemoved: () => remove(kind)),
///   ],
/// )
/// ```
///
/// {@category Inputs}
class SpectrumTagGroup extends StatelessWidget {
  /// A group of [children].
  const SpectrumTagGroup({
    super.key,
    required this.children,
    this.labelText,
    this.helperText,
    this.errorText,
    this.action,
    this.emptyText,
    this.size,
  });

  /// The tags.
  final List<Widget> children;

  /// The label.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// Something after the last tag, such as a button that removes all.
  final Widget? action;

  /// Shown while there are no tags.
  final String? emptyText;

  /// The size of the label and the texts; when null, that of its form, or
  /// medium without one.
  final SpectrumSize? size;

  @override
  Widget build(BuildContext context) {
    final own = SpectrumFormScope.sizeOf(context, size);
    final part = SpectrumPart(context, const [], const {}, size: own);
    final none = emptyText;
    return spectrumField(
      size: own,
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      fills: false,
      mergeSemantics: false,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: labelText == null ? 0 : 4),
        child: children.isEmpty && none != null
            ? Text(none, style: part.words.copyWith(color: part.colors.body))
            : RawWrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [...children, ?action],
              ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('children', children.length))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(StringProperty('emptyText', emptyText, defaultValue: null))
      ..add(EnumProperty<SpectrumSize>('size', size, defaultValue: null));
  }
}
