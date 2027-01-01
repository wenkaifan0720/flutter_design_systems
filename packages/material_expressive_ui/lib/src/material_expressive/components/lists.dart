/// Lists: rows, sections, headers and dividers, and rows that can be moved,
/// swiped or opened.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../parts/cap_label.dart';
import '../parts/part_style.dart';
import '../parts/corners.dart';
import '../parts/expand_glyph.dart';
import '../parts/state_container.dart' show ExpressiveFocusRingBox;
import '../parts/style_side.dart';
import '../parts/styled_content.dart';
import '../elevation.dart';
import '../icons.dart';
import '../internal/tokens/behavior.g.dart';
import '../internal/tokens/divider_tokens.g.dart';
import '../internal/tokens/expanded_list_tokens.g.dart';
import '../internal/tokens/keys.g.dart';
import '../internal/tokens/list_tokens.g.dart';
import '../internal/tokens/reorder_list_tokens.g.dart';
import '../internal/tokens/reveal_list_tokens.g.dart';
import '../internal/tokens/small_icon_button_tokens.g.dart';
import '../motion.dart';
import '../shape.dart';
import '../spacing.dart';
import '../states.dart';
import '../strings.dart';
import '../theme.dart';
import '../parts/style_layers.dart';
import '../parts/child_widgets.dart';

import '../glyphs.dart';
import 'selection.dart'
    show ExpressiveCheckboxRow, ExpressiveSwitch, ExpressiveSwitchRow;

// ---------------------------------------------------------------------------
// Where an item sits
// ---------------------------------------------------------------------------

/// The place of a row in its section, and the section's colours and corners.
class _Segment extends InheritedWidget {
  const _Segment({
    required super.child,
    this.index,
    this.reorder,
    this.count,
    this.containerColor,
    this.corners,
    this.outer,
  });

  /// The index in the section; null outside one.
  final int? index;
  final RawReorderItemDetails? reorder;

  /// The number of rows in the section; null outside one.
  final int? count;

  /// The background of the rows.
  final Color? containerColor;

  /// The corners of this row, when something else decides them.
  final ExpressiveCornerBorder? corners;

  /// The outer corners of the section.
  final ExpressiveCornerBorder? outer;

  bool get segmented => index != null && count != null;

  static _Segment? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Segment>();

  @override
  bool updateShouldNotify(_Segment oldWidget) =>
      reorder != oldWidget.reorder ||
      index != oldWidget.index ||
      count != oldWidget.count ||
      containerColor != oldWidget.containerColor ||
      corners != oldWidget.corners ||
      outer != oldWidget.outer;
}

/// Marks the row that is being dragged.
class _Dragged extends InheritedWidget {
  const _Dragged({required super.child});

  static bool at(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Dragged>() != null;

  @override
  bool updateShouldNotify(_Dragged oldWidget) => false;
}

/// The shape of row [index] of [count].
ExpressiveCornerBorder _segmentShape(
  ExpressiveShapes s,
  int index,
  int count, {
  ExpressiveCornerBorder? outer,
}) {
  final base = s.of(ExpressiveListTokens.itemContainerExpressiveShape);
  outer ??= s.of(ExpressiveListTokens.containerShape);
  final first = index == 0;
  final last = index == count - 1;
  return ExpressiveCornerBorder(
    topStart: first ? outer.topStart : base.topStart,
    topEnd: first ? outer.topEnd : base.topEnd,
    bottomEnd: last ? outer.bottomEnd : base.bottomEnd,
    bottomStart: last ? outer.bottomStart : base.bottomStart,
    style: outer.style,
    keepsBody: outer.keepsBody,
  );
}

/// The usual shape of a row at [context].
ExpressiveCornerBorder _restingShape(BuildContext context) {
  final s = context.expressiveTheme.shapes;
  final segment = _Segment.of(context);
  return segment?.corners ??
      (segment != null && segment.segmented
          ? _segmentShape(
              s,
              segment.index!,
              segment.count!,
              outer: segment.outer,
            )
          : s.of(ExpressiveListTokens.itemContainerExpressiveShape));
}

// ---------------------------------------------------------------------------
// Colours
// ---------------------------------------------------------------------------

/// The colours of a row in one state.
@immutable
class _Palette {
  const _Palette({
    required this.container,
    required this.content,
    required this.leading,
    required this.trailing,
    required this.overline,
    required this.supporting,
  });

  /// The colours of a row for its state.
  factory _Palette.of(
    BuildContext context, {
    required bool enabled,
    required bool selected,
    required bool dragged,
    required bool segmented,
    Color? container,
  }) {
    final c = context.expressiveTheme.colors;
    Color faded(ExpressiveColorRole role, double opacity) =>
        c.role(role).withValues(alpha: opacity);
    final base =
        container ??
        c.role(
          segmented
              ? ExpressiveListTokens.itemSegmentedContainerColor
              : ExpressiveListTokens.itemContainerColor,
        );
    if (!enabled) {
      return _Palette(
        container: base,
        content: faded(
          ExpressiveListTokens.itemDisabledLabelTextColor,
          ExpressiveListTokens.itemDisabledLabelTextOpacity,
        ),
        leading: faded(
          ExpressiveListTokens.itemDisabledLeadingIconColor,
          ExpressiveListTokens.itemDisabledLeadingIconOpacity,
        ),
        trailing: faded(
          ExpressiveListTokens.itemDisabledTrailingIconColor,
          ExpressiveListTokens.itemDisabledTrailingIconOpacity,
        ),
        overline: faded(
          ExpressiveListTokens.itemDisabledOverlineColor,
          ExpressiveListTokens.itemDisabledOverlineOpacity,
        ),
        supporting: faded(
          ExpressiveListTokens.itemDisabledSupportingTextColor,
          ExpressiveListTokens.itemDisabledSupportingTextOpacity,
        ),
      );
    }
    if (dragged) {
      return _Palette(
        container: c.role(ExpressiveReorderListTokens.itemContainerColor),
        content: c.role(ExpressiveReorderListTokens.itemLabelTextColor),
        leading: c.role(ExpressiveReorderListTokens.itemLeadingIconColor),
        trailing: c.role(ExpressiveReorderListTokens.itemTrailingIconColor),
        overline: c.role(ExpressiveReorderListTokens.itemOverlineColor),
        supporting: c.role(ExpressiveReorderListTokens.itemSupportingTextColor),
      );
    }
    if (selected) {
      return _Palette(
        container: c.role(ExpressiveListTokens.itemSelectedContainerColor),
        content: c.role(ExpressiveListTokens.itemSelectedLabelTextColor),
        leading: c.role(ExpressiveListTokens.itemSelectedLeadingIconColor),
        trailing: c.role(ExpressiveListTokens.itemSelectedTrailingIconColor),
        overline: c.role(ExpressiveListTokens.itemSelectedOverlineColor),
        supporting: c.role(
          ExpressiveListTokens.itemSelectedSupportingTextColor,
        ),
      );
    }
    return _Palette(
      container: base,
      content: c.role(ExpressiveListTokens.itemLabelTextColor),
      leading: c.role(ExpressiveListTokens.itemLeadingIconColor),
      trailing: c.role(ExpressiveListTokens.itemTrailingIconColor),
      overline: c.role(ExpressiveListTokens.itemOverlineColor),
      supporting: c.role(ExpressiveListTokens.itemSupportingTextColor),
    );
  }

  final Color container;
  final Color content;
  final Color leading;
  final Color trailing;
  final Color overline;
  final Color supporting;

  /// These with the style from the [theme].
  _Palette themed(
    ExpressiveComponentThemeData theme,
    Set<WidgetState> states, {
    required bool ownContainer,
  }) {
    if (theme.isEmpty) return this;
    Color on(Color fallback) => ExpressiveComponentThemeData.resolve(
      theme.foregroundColor,
      states,
      fallback,
    );
    return _Palette(
      container: ownContainer
          ? container
          : ExpressiveComponentThemeData.resolve(
              theme.backgroundColor,
              states,
              container,
            ),
      content: on(content),
      leading: on(leading),
      trailing: on(trailing),
      overline: on(overline),
      supporting: on(supporting),
    );
  }

  static _Palette lerp(_Palette a, _Palette b, double t) => _Palette(
    container: Color.lerp(a.container, b.container, t)!,
    content: Color.lerp(a.content, b.content, t)!,
    leading: Color.lerp(a.leading, b.leading, t)!,
    trailing: Color.lerp(a.trailing, b.trailing, t)!,
    overline: Color.lerp(a.overline, b.overline, t)!,
    supporting: Color.lerp(a.supporting, b.supporting, t)!,
  );

  @override
  bool operator ==(Object other) =>
      other is _Palette &&
      other.container == container &&
      other.content == content &&
      other.leading == leading &&
      other.trailing == trailing &&
      other.overline == overline &&
      other.supporting == supporting;

  @override
  int get hashCode =>
      Object.hash(container, content, leading, trailing, overline, supporting);
}

// ---------------------------------------------------------------------------
// List item
// ---------------------------------------------------------------------------

enum _ItemKind { click, select, toggle }

/// A row of a list: a [title], with something before, after, above or below it.
///
/// With [onTap] it can be pressed. Use [ExpressiveListTile.selectable] for one
/// choice of several, and [ExpressiveListTile.toggleable] for something that is
/// on or off.
///
/// ```dart
/// ExpressiveListTile(title: Text('Wi-Fi'), subtitle: Text('Home network'), leading: Icon(ExpressiveSymbols.wifi), onTap: openWifi)
/// ```
class ExpressiveListTile extends StatefulWidget {
  /// A row with [title].
  const ExpressiveListTile({
    required this.title,
    this.style,
    this.overline,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.onLongPress,
    this.enabled = true,
    this.dragged = false,
    this.expanded,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : _kind = _ItemKind.click,
       selected = false,
       onChanged = null;

  /// A row that is one choice of several, as a radio button.
  const ExpressiveListTile.selectable({
    required this.title,
    this.style,
    required this.selected,
    required this.onTap,
    this.overline,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onLongPress,
    this.enabled = true,
    this.dragged = false,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : _kind = _ItemKind.select,
       expanded = null,
       onChanged = null;

  /// A row that is on or off, as a checkbox.
  ///
  /// Put an `ExpressiveSwitch.mark` or an `ExpressiveCheckbox.mark` at its end
  /// to show it.
  const ExpressiveListTile.toggleable({
    required this.title,
    this.style,
    required bool value,
    required this.onChanged,
    this.overline,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onLongPress,
    this.enabled = true,
    this.dragged = false,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : _kind = _ItemKind.toggle,
       selected = value,
       onTap = null,
       expanded = null;

  final _ItemKind _kind;

  /// Its style, over [ExpressiveThemeData.listTileTheme].
  ///
  /// Also uses `mouseCursor` and `tapTargetSize`.
  final ExpressiveComponentThemeData? style;

  /// The title.
  final Widget title;

  /// A small text above the title.
  final Widget? overline;

  /// A text below the title.
  final Widget? subtitle;

  /// Something at the start, such as an icon or an avatar.
  final Widget? leading;

  /// Something at the end, such as a short text, an icon or a switch.
  final Widget? trailing;

  /// Called when pressed; null for a row that can't be pressed.
  final VoidCallback? onTap;

  /// Called on a long press.
  final VoidCallback? onLongPress;

  /// Called with the new value of a row that is on or off.
  final ValueChanged<bool>? onChanged;

  /// Whether it is selected or on.
  final bool selected;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it is being dragged. An [ExpressiveReorderableListView] sets it by
  /// itself.
  final bool dragged;

  /// Whether what it opens is shown; null when it opens nothing.
  final bool? expanded;

  /// The name for a screen reader, in place of the text in the row.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The usual space around the content.
  static const EdgeInsetsDirectional defaultContentPadding =
      EdgeInsetsDirectional.fromSTEB(
        ExpressiveListTokens.itemLeadingSpace,
        ExpressiveListTokens.itemTopSpace,
        ExpressiveListTokens.itemTrailingSpace,
        ExpressiveListTokens.itemBottomSpace,
      );

  @override
  State<ExpressiveListTile> createState() => _ExpressiveListTileState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback?>.has('onTap', onTap))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onLongPress', onLongPress))
      ..add(ObjectFlagProperty<ValueChanged<bool>?>.has('onChanged', onChanged))
      ..add(DiagnosticsProperty<bool>('selected', selected))
      ..add(DiagnosticsProperty<bool>('enabled', enabled, defaultValue: true))
      ..add(FlagProperty('dragged', value: dragged, ifTrue: 'dragged'))
      ..add(
        DiagnosticsProperty<bool?>('expanded', expanded, defaultValue: null),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode?>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

class _ExpressiveListTileState extends State<ExpressiveListTile> {
  final WidgetStatesController _states = WidgetStatesController();

  @override
  void initState() {
    super.initState();
    _states.addListener(_statesChanged);
  }

  @override
  void dispose() {
    _states.removeListener(_statesChanged);
    _states.dispose();
    super.dispose();
  }

  bool _focused = false;
  bool _hovered = false;
  bool _pressed = false;

  /// Follows the focus and the pointer, which change its shape.
  void _statesChanged() {
    final focused = _states.value.contains(WidgetState.focused);
    final hovered = _states.value.contains(WidgetState.hovered);
    final pressed = _states.value.contains(WidgetState.pressed);
    if (!mounted ||
        (focused == _focused && hovered == _hovered && pressed == _pressed)) {
      return;
    }
    setState(() {
      _focused = focused;
      _hovered = hovered;
      _pressed = pressed;
    });
  }

  VoidCallback? get _onPressed => switch (widget._kind) {
    _ItemKind.toggle =>
      widget.onChanged == null
          ? null
          : () => widget.onChanged!(!widget.selected),
    _ => widget.onTap,
  };

  bool get _interactive => _onPressed != null || widget.onLongPress != null;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final s = t.shapes;
    final segment = _Segment.of(context);
    final segmented = segment?.segmented ?? false;
    final dragged = widget.dragged || _Dragged.at(context);
    final enabled = widget.enabled;
    final ownContainer = segment?.containerColor;
    final component = ownContainer == null
        ? t.listTileTheme
        : t.listTileTheme.copyWith(
            // The row supplies its native state palette (including selected and
            // dragged fills); a per-widget style can still override it.
            backgroundColor: const WidgetStatePropertyAll(null),
          );
    final styled = component.layeredUnder(widget.style);
    final states = <WidgetState>{
      ...expressiveComponentStates(enabled: enabled, selected: widget.selected),
      if (dragged) WidgetState.dragged,
      if (_focused) WidgetState.focused,
      if (_hovered) WidgetState.hovered,
      if (_pressed) WidgetState.pressed,
    };
    final customShape = styled.outlineIn(t, states);

    final customText = styled.textStyle?.resolve(states);
    final customIconSize = styled.iconSize?.resolve(states);
    final palette = _Palette.of(
      context,
      enabled: enabled,
      selected: widget.selected,
      dragged: dragged,
      segmented: segmented,
      container: ownContainer,
    ).themed(styled, states, ownContainer: false);

    // ListItemShapes.shapeForInteraction: pressed, then dragged, then
    // selected, then focused, then hovered, then the base shape (the
    // pressable resolves pressed and selected; the rest is settled here).
    final base =
        segment?.corners ??
        (segmented
            ? _segmentShape(
                s,
                segment!.index!,
                segment.count!,
                outer: segment.outer,
              )
            : s.of(ExpressiveListTokens.itemContainerExpressiveShape));
    // A segment's style corners reach the group's outer edge only.
    final reach = segmented
        ? ExpressiveOuterCorners.inColumn(segment!.index!, segment.count!)
        : ExpressiveOuterCorners.all;
    final draggedShape = s.of(ExpressiveReorderListTokens.itemShape);
    // A section's style stands for the section's 16dp in the morphs that
    // take it (focused, pressed, selected): a chosen row in a square
    // section is square.
    final outer = segment?.outer;
    final rest = dragged
        ? draggedShape
        : _focused
        ? outer ??
              s.of(ExpressiveListTokens.itemFocusedContainerExpressiveShape)
        : _hovered
        ? s.of(ExpressiveListTokens.itemHoveredContainerExpressiveShape)
        : base;
    final shapes = ExpressivePressShapes(
      shape: rest,
      pressed:
          outer ??
          s.of(ExpressiveListTokens.itemPressedContainerExpressiveShape),
      selected: dragged
          ? draggedShape
          : outer ??
                s.of(ExpressiveListTokens.itemSelectedContainerExpressiveShape),
    );
    final outline = expressiveStyleOutline(styled.outline, states);
    final side =
        expressiveStyleSide(styled.side, states) ??
        BorderSide.none.copyWith(
          color: outline,
          style: outline == null ? null : BorderStyle.solid,
        );
    final inset =
        customShape != null ||
            expressiveStyleSide(styled.side, states) != null ||
            outline != null
        ? (customShape ??
                  shapes.resolve(pressed: _pressed, selected: widget.selected))
              .copyWith(side: side)
              .dimensions
              .resolve(Directionality.of(context))
        : EdgeInsets.zero;
    const elevation = ExpressiveStateElevation(
      rest: ExpressiveListTokens.itemContainerElevation,
      dragged: ExpressiveListTokens.itemDraggedContainerElevation,
    );

    final direction = Directionality.of(context);
    // Density moves the row's height, never where its content starts: the
    // side insets are the list's keyline, shared with its section header,
    // its dividers and the page around it.
    final own = ExpressiveListTile.defaultContentPadding.resolve(direction);
    final padding =
        (styled.padding?.resolve(states)?.resolve(direction) ??
            t.density.padding(own).copyWith(left: own.left, right: own.right)) +
        inset;
    final minimum = styled.minimumSize?.resolve(states);
    final textScaler = MediaQuery.textScalerOf(context);

    Widget content(_Palette p) => ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: minimum?.width ?? 0,
        minHeight: minimum?.height ?? 0,
      ),
      child: Padding(
        padding: padding,
        child: _ItemLayout(
          trailingSpace: ExpressiveListTokens.itemBetweenSpace,
          verticalPadding: padding.vertical,
          heightAdjustment: t.density.vertical * 4,
          multilineHeight: textScaler.scale(
            ExpressiveListItemBehavior.supportingMultilineHeight,
          ),
          textDirection: direction,
          leading: widget.leading == null
              ? null
              : _decorate(
                  context,
                  color: p.leading,
                  type: ExpressiveListTokens.itemLeadingAvatarLabelFont,
                  iconSize:
                      customIconSize ??
                      ExpressiveListTokens.itemLeadingIconSize,
                  textStyle: customText,
                  padding: const EdgeInsetsDirectional.only(
                    end: ExpressiveListTokens.itemBetweenSpace,
                  ),
                  child: widget.leading!,
                ),
          trailing: widget.trailing == null
              ? null
              : _decorate(
                  context,
                  color: p.trailing,
                  type: ExpressiveListTokens.itemTrailingSupportingTextFont,
                  iconSize:
                      customIconSize ??
                      ExpressiveListTokens.itemTrailingIconSize,
                  textStyle: customText,
                  padding: EdgeInsetsDirectional.zero,
                  child: widget.trailing!,
                ),
          overline: widget.overline == null
              ? null
              : _text(
                  context,
                  p.overline,
                  ExpressiveListTokens.itemOverlineFont,
                  widget.overline!,
                  textStyle: customText,
                ),
          // A one-line row's title sits on its container's middle: centred by
          // its capitals. With an overline or a supporting line it is one
          // of a stack, placed, not centred.
          headline: widget.overline == null && widget.subtitle == null
              ? expressiveCapLabel(
                  _text(
                    context,
                    p.content,
                    ExpressiveListTokens.itemLabelTextFont,
                    widget.title,
                    textStyle: customText,
                  ),
                )
              : _text(
                  context,
                  p.content,
                  ExpressiveListTokens.itemLabelTextFont,
                  widget.title,
                  textStyle: customText,
                ),
          supporting: widget.subtitle == null
              ? null
              : _text(
                  context,
                  p.supporting,
                  ExpressiveListTokens.itemSupportingTextFont,
                  widget.subtitle!,
                  textStyle: customText,
                ),
        ),
      ),
    );

    return ExpressiveSpringTween<_Palette>(
      value: palette,
      motion: ExpressiveListItemBehavior.colorMotion,
      lerp: _Palette.lerp,
      builder: (context, p, _) {
        if (_interactive) {
          // A switch at a toggled item's end: heard as a switch, on or off.
          final switched =
              widget._kind == _ItemKind.toggle &&
              widget.trailing is ExpressiveSwitch;
          final pressable = ExpressivePressable(
            style: widget.style,
            componentStyle: component,
            shapes: shapes,
            outerCorners: reach,
            motion: ExpressiveListItemBehavior.shapeMotion,
            // Rows stack flush: the ring stands inside the row, as
            // Material's web list items draw it, where the next row's
            // container cannot cover it.
            focusInward: true,
            color: p.container,
            contentColor: p.content,
            selected: widget.selected,
            dragged: dragged,
            role: switch (widget._kind) {
              _ItemKind.click => ExpressivePressRole.button,
              _ItemKind.select => ExpressivePressRole.radio,
              _ItemKind.toggle =>
                switched
                    ? ExpressivePressRole.none
                    : ExpressivePressRole.checkbox,
            },
            elevation: elevation,
            elevationMotion: ExpressiveListItemBehavior.elevationMotion,
            statesController: _states,
            semanticLabel: widget.semanticLabel,
            focusNode: widget.focusNode,
            autofocus: widget.autofocus,
            onPressed: enabled ? _onPressed : null,
            onLongPress: enabled ? widget.onLongPress : null,
            child: Semantics(expanded: widget.expanded, child: content(p)),
          );
          return switched
              ? MergeSemantics(
                  child: Semantics(toggled: widget.selected, child: pressable),
                )
              : pressable;
        }
        WidgetStatePropertyAll<T>? now<T>(WidgetStateProperty<T?>? slot) {
          final value = slot?.resolve(states);
          return value == null ? null : WidgetStatePropertyAll<T>(value);
        }

        return _StaticItem(
          // A still row casts and sizes itself as a pressable one does.
          componentStyle: ExpressiveComponentThemeData(
            maximumSize: now(styled.maximumSize),
            fixedSize: now(styled.fixedSize),
            elevation: now(styled.elevation),
            shadows: now(styled.shadows),
          ),
          shape:
              customShape ??
              expressiveCornersOver(
                context.expressiveTheme,
                styled.corners?.resolve(states),
                dragged ? draggedShape : base,
                reach: reach,
              ),
          side: side,
          overlay: styled.overlayColor?.resolve(states),
          color: p.container,
          contentColor: p.content,
          dragged: dragged,
          elevation: elevation,
          enabled: enabled,
          expanded: widget.expanded,
          semanticLabel: widget.semanticLabel,
          child: content(p),
        );
      },
    );
  }

  /// Gives what is at the start or the end its colour, text style and size.
  static Widget _decorate(
    BuildContext context, {
    required Color color,
    required ExpressiveTypeKey type,
    required double iconSize,
    TextStyle? textStyle,
    required EdgeInsetsDirectional padding,
    required Widget child,
  }) => Padding(
    padding: padding,
    child: ExpressiveShrinkTapTargets(
      child: IconTheme.merge(
        data: IconThemeData(color: color, size: iconSize),
        child: DefaultTextStyle.merge(
          style: context.expressiveTheme.type
              .of(type)
              .merge(textStyle)
              .copyWith(color: color),
          child: child,
        ),
      ),
    ),
  );

  static Widget _text(
    BuildContext context,
    Color color,
    ExpressiveTypeKey type,
    Widget child, {
    TextStyle? textStyle,
  }) => DefaultTextStyle.merge(
    style: context.expressiveTheme.type
        .of(type)
        .merge(textStyle)
        .copyWith(color: color),
    child: IconTheme.merge(
      data: IconThemeData(color: color),
      child: child,
    ),
  );
}

/// A row that can't be pressed.
class _StaticItem extends StatelessWidget {
  const _StaticItem({
    required this.componentStyle,
    required this.shape,
    required this.side,
    required this.overlay,
    required this.color,
    required this.contentColor,
    required this.dragged,
    required this.elevation,
    required this.enabled,
    required this.expanded,
    required this.semanticLabel,
    required this.child,
  });

  /// The style of the row.
  final ExpressiveComponentThemeData componentStyle;

  final OutlinedBorder shape;
  final BorderSide side;
  final Color? overlay;
  final Color color;
  final Color contentColor;
  final bool dragged;
  final ExpressiveStateElevation elevation;
  final bool enabled;
  final bool? expanded;
  final String? semanticLabel;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final layers = context.expressiveTheme.stateLayers;
    final dragLayer = dragged
        ? layers.layerOf(contentColor, const <WidgetState>{WidgetState.dragged})
        : null;
    return ExpressiveSemanticsGroup(
      child: Semantics(
        enabled: enabled ? null : false,
        expanded: expanded,
        label: semanticLabel,
        child: ExpressiveSpringShape(
          value: shape,
          motion: ExpressiveListItemBehavior.shapeMotion,
          builder: (context, shape, _) => ExpressiveSurface(
            componentStyle: componentStyle,
            shape: shape,
            side: side,
            color: Color.alphaBlend(overlay ?? expressiveTransparent, color),
            contentColor: contentColor,
            shadowElevation: elevation.resolve(<WidgetState>{
              if (dragged) WidgetState.dragged,
            }),
            elevationMotion: ExpressiveListItemBehavior.elevationMotion,
            child: dragLayer == null
                ? child
                : Stack(
                    children: <Widget>[
                      child,
                      Positioned.fill(
                        child: IgnorePointer(
                          child: ColoredBox(color: dragLayer),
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

// ---------------------------------------------------------------------------
// The item's layout: InteractiveListItemMeasurePolicy
// ---------------------------------------------------------------------------

enum _Slot { leading, trailing, overline, headline, supporting }

class _ItemLayout
    extends SlottedMultiChildRenderObjectWidget<_Slot, RenderBox> {
  const _ItemLayout({
    required this.trailingSpace,
    required this.verticalPadding,
    this.heightAdjustment = 0,
    required this.multilineHeight,
    required this.textDirection,
    required this.headline,
    this.leading,
    this.trailing,
    this.overline,
    this.supporting,
  });

  final double trailingSpace;
  final double verticalPadding;
  final double heightAdjustment;
  final double multilineHeight;
  final TextDirection textDirection;
  final Widget? leading;
  final Widget? trailing;
  final Widget? overline;
  final Widget headline;
  final Widget? supporting;

  @override
  Iterable<_Slot> get slots => _Slot.values;

  @override
  Widget? childForSlot(_Slot slot) => switch (slot) {
    _Slot.leading => leading,
    _Slot.trailing => trailing,
    _Slot.overline => overline,
    _Slot.headline => headline,
    _Slot.supporting => supporting,
  };

  @override
  _RenderItemLayout createRenderObject(BuildContext context) =>
      _RenderItemLayout(
        trailingSpace: trailingSpace,
        verticalPadding: verticalPadding,
        heightAdjustment: heightAdjustment,
        multilineHeight: multilineHeight,
        textDirection: textDirection,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderItemLayout renderObject,
  ) {
    renderObject
      ..trailingSpace = trailingSpace
      ..verticalPadding = verticalPadding
      ..heightAdjustment = heightAdjustment
      ..multilineHeight = multilineHeight
      ..textDirection = textDirection;
  }
}

/// Measures a widget, or lays it out.
typedef _Measure = Size Function(RenderBox child, BoxConstraints constraints);

class _RenderItemLayout extends RenderBox
    with SlottedContainerRenderObjectMixin<_Slot, RenderBox> {
  _RenderItemLayout({
    required this._trailingSpace,
    required this._verticalPadding,
    required this._heightAdjustment,
    required this._multilineHeight,
    required this._textDirection,
  });

  double _trailingSpace;
  set trailingSpace(double value) {
    if (value == _trailingSpace) return;
    _trailingSpace = value;
    markNeedsLayout();
  }

  double _heightAdjustment;
  set heightAdjustment(double value) {
    if (value == _heightAdjustment) return;
    _heightAdjustment = value;
    markNeedsLayout();
  }

  double _verticalPadding;
  set verticalPadding(double value) {
    if (value == _verticalPadding) return;
    _verticalPadding = value;
    markNeedsLayout();
  }

  double _multilineHeight;
  set multilineHeight(double value) {
    if (value == _multilineHeight) return;
    _multilineHeight = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  RenderBox? get _leading => childForSlot(_Slot.leading);
  RenderBox? get _trailing => childForSlot(_Slot.trailing);
  RenderBox? get _overline => childForSlot(_Slot.overline);
  RenderBox? get _headline => childForSlot(_Slot.headline);
  RenderBox? get _supporting => childForSlot(_Slot.supporting);

  @override
  // In reading order: a screen reader hears the row as it reads, its
  // trailing part (a status tag) after its title and line.
  Iterable<RenderBox> get children => <RenderBox?>[
    _leading,
    _overline,
    _headline,
    _supporting,
    _trailing,
  ].whereType<RenderBox>();

  /// The least height for the lines there are.
  static double _containerHeight(bool overline, bool supporting, bool multi) {
    if ((overline && supporting) || multi) {
      return ExpressiveListTokens.itemThreeLineContainerHeight;
    }
    if (overline || supporting) {
      return ExpressiveListTokens.itemTwoLineContainerHeight;
    }
    return ExpressiveListTokens.itemOneLineContainerHeight;
  }

  /// The height from which the content is at the top and not in the middle.
  static double get _breakpoint =>
      (ExpressiveListTokens.itemThreeLineContainerHeight +
              ExpressiveListTokens.itemTwoLineContainerHeight) *
          0.5 -
      ExpressiveListTokens.itemTopSpace -
      ExpressiveListTokens.itemBottomSpace;

  /// The distance from the top.
  static double _align(double size, double space) =>
      space < _breakpoint ? (space - size) * 0.5 : 0;

  /// Whether there is room for what is at the end beside the text. If not, it
  /// goes below.
  bool _besideWords(double room, double trailing) {
    bool fits(RenderBox? words) =>
        words == null ||
        RawBesideOrUnder.hasRoomBeside(
          words,
          width: room,
          end: trailing,
          spacing: _trailingSpace,
        );
    // The lines over and under the title give way to a small part, a switch
    // or a glyph.
    return fits(_headline) &&
        (trailing * 2 <= room || (fits(_overline) && fits(_supporting)));
  }

  ({
    Size size,
    Size leading,
    Size trailing,
    Size overline,
    Size headline,
    Size supporting,
    bool under,
  })
  _measure(BoxConstraints constraints, _Measure measure) {
    final loose = BoxConstraints(
      maxWidth: constraints.maxWidth,
      maxHeight: constraints.maxHeight,
    );
    BoxConstraints offset(double x, double y) => BoxConstraints(
      maxWidth: math.max(0, loose.maxWidth - x),
      maxHeight: math.max(0, loose.maxHeight - y),
    );
    Size sized(RenderBox? child, BoxConstraints c) =>
        child == null ? Size.zero : measure(child, c);

    var x = 0.0;
    var y = 0.0;
    final leading = sized(_leading, loose);
    x += leading.width;
    var trailing = sized(
      _trailing,
      offset(x + (_trailing == null ? 0 : _trailingSpace), 0),
    );
    final room = loose.maxWidth - x;
    final under = _trailing != null && !_besideWords(room, trailing.width);
    if (under) {
      trailing = sized(_trailing, offset(x, 0));
    } else if (_trailing != null) {
      x += _trailingSpace + trailing.width;
    }
    final overline = sized(_overline, offset(x, 0));
    y += overline.height;
    final headline = sized(_headline, offset(x, y));
    y += headline.height;
    final supporting = sized(_supporting, offset(x, y));

    final multi = _supporting != null && supporting.height > _multilineHeight;
    final main =
        overline.height +
        headline.height +
        supporting.height +
        (under ? trailing.height : 0);
    final width = constraints.hasBoundedWidth
        ? constraints.maxWidth
        : x +
              math.max(
                headline.width,
                math.max(overline.width, supporting.width),
              );
    final calculated = math.max(
      leading.height,
      math.max(main, trailing.height),
    );
    final defaultMin = math.max(
      0.0,
      _containerHeight(_overline != null, _supporting != null, multi) +
          _heightAdjustment -
          _verticalPadding,
    );
    final minHeight = constraints.minHeight == 0
        ? math.min(defaultMin, constraints.maxHeight)
        : constraints.minHeight;
    final height = math.min(
      math.max(calculated, minHeight),
      constraints.maxHeight,
    );
    return (
      size: Size(width, height),
      leading: leading,
      trailing: trailing,
      overline: overline,
      headline: headline,
      supporting: supporting,
      under: under,
    );
  }

  static Size _layout(RenderBox child, BoxConstraints c) {
    child.layout(c, parentUsesSize: true);
    return child.size;
  }

  static Size _dry(RenderBox child, BoxConstraints c) => child.getDryLayout(c);

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      constraints.constrain(_measure(constraints, _dry).size);

  @override
  void performLayout() {
    final m = _measure(constraints, _layout);
    size = constraints.constrain(m.size);
    final rtl = _textDirection == TextDirection.rtl;
    void place(RenderBox? child, double left, double top) {
      if (child == null) return;
      (child.parentData! as BoxParentData).offset = Offset(
        rtl ? size.width - left - child.size.width : left,
        top,
      );
    }

    place(_leading, 0, _align(m.leading.height, size.height));
    final mainX = m.leading.width;
    final total =
        m.overline.height +
        m.headline.height +
        m.supporting.height +
        (m.under ? m.trailing.height : 0);
    var y = _align(total, size.height);
    place(_overline, mainX, y);
    y += m.overline.height;
    place(_headline, mainX, y);
    y += m.headline.height;
    place(_supporting, mainX, y);
    y += m.supporting.height;
    if (m.under) {
      place(_trailing, mainX, y);
    } else {
      place(
        _trailing,
        size.width - m.trailing.width,
        _align(m.trailing.height, size.height),
      );
    }
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _intrinsicWidth((child) => child.getMinIntrinsicWidth(height));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _intrinsicWidth((child) => child.getMaxIntrinsicWidth(height));

  double _intrinsicWidth(double Function(RenderBox) of) {
    double w(RenderBox? child) => child == null ? 0 : of(child);
    return w(_leading) +
        math.max(w(_headline), math.max(w(_overline), w(_supporting))) +
        (_trailing == null ? 0 : _trailingSpace + w(_trailing));
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _intrinsicHeight(width, (child, w) => child.getMinIntrinsicHeight(w));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _intrinsicHeight(width, (child, w) => child.getMaxIntrinsicHeight(w));

  /// The height that the row needs at this width.
  double _intrinsicHeight(double width, double Function(RenderBox, double) of) {
    var remaining = width;
    double take(RenderBox? child) {
      if (child == null) return 0;
      final h = of(child, remaining);
      remaining = math.max(
        0,
        remaining - child.getMaxIntrinsicWidth(double.infinity),
      );
      return h;
    }

    final leading = take(_leading);
    final end = _trailing?.getMaxIntrinsicWidth(double.infinity) ?? 0;
    final under = _trailing != null && !_besideWords(remaining, end);
    final double trailing;
    if (under) {
      trailing = of(_trailing!, remaining);
    } else {
      if (_trailing != null) {
        remaining = math.max(0, remaining - _trailingSpace);
      }
      trailing = take(_trailing);
    }
    double h(RenderBox? child) => child == null ? 0 : of(child, remaining);
    final overline = h(_overline);
    final supporting = h(_supporting);
    final headline = h(_headline);
    final multi = supporting > _multilineHeight;
    final main = overline + headline + supporting + (under ? trailing : 0);
    final min = math.max(
      0.0,
      _containerHeight(overline > 0, supporting > 0, multi) - _verticalPadding,
    );
    return math.max(math.max(leading, math.max(main, trailing)), min);
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final headline = _headline;
    if (headline == null) return null;
    final distance = headline.getDistanceToActualBaseline(baseline);
    if (distance == null) return null;
    return distance + (headline.parentData! as BoxParentData).offset.dy;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in children) {
      context.paintChild(
        child,
        offset + (child.parentData! as BoxParentData).offset,
      );
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in children) {
      final parentData = child.parentData! as BoxParentData;
      final hit = result.addWithPaintOffset(
        offset: parentData.offset,
        position: position,
        hitTest: (result, transformed) =>
            child.hitTest(result, position: transformed),
      );
      if (hit) return true;
    }
    return false;
  }
}

// ---------------------------------------------------------------------------
// Sections
// ---------------------------------------------------------------------------

/// Whether a divider goes to the edges.
enum ExpressiveDividerInset {
  /// From edge to edge.
  none,

  /// With a space at the start.
  start,

  /// With a space at both ends.
  both,
}

/// Rows that belong together, with an optional [header] above and [footer]
/// below.
///
/// Its children are [ExpressiveListTile]s, or widgets around them. For a
/// setting use an [ExpressiveListTile.toggleable]; an [ExpressiveSwitchRow] or
/// an [ExpressiveCheckboxRow] doesn't take the section's shape.
///
/// ```dart
/// ExpressiveListSection(header: const Text('Network'), children: [ExpressiveListTile(title: const Text('Wi-Fi'), onTap: openWifi), ExpressiveListTile(title: const Text('Bluetooth'), onTap: openBluetooth)])
/// ```
class ExpressiveListSection extends StatelessWidget {
  /// A section with the rows [children].
  const ExpressiveListSection({
    required this.children,
    this.header,
    this.footer,
    this.segmented = true,
    this.divider,
    this.containerColor,
    this.style,
    super.key,
  });

  /// Its style, over [ExpressiveThemeData.listSectionTheme].
  ///
  /// `backgroundColor` is for the rows, and `textStyle` and `foregroundColor`
  /// for the [footer]. Uses only these and `shape`, `corners`, `padding` and
  /// `borderRadius`.
  final ExpressiveComponentThemeData? style;

  /// The items.
  final List<Widget> children;

  /// The title above the rows.
  final Widget? header;

  /// A text below the rows.
  final Widget? footer;

  /// Whether the rows have a small space between them and round outer corners.
  /// If false, it is a plain list.
  final bool segmented;

  /// The line between the rows of a plain list; null for none.
  final ExpressiveDividerInset? divider;

  /// The background of the rows; when null, that of the style, or else the
  /// theme's.
  final Color? containerColor;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final own = ExpressivePartStyle(t.listSectionTheme, style);
    final count = children.length;
    final padding = own.padding;
    final outer = _sectionOuter(t, own, Directionality.of(context));
    return _padded(
      padding,
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (header != null) ExpressiveSectionHeader(header!),
          for (var i = 0; i < count; i++) ...<Widget>[
            if (i > 0 && segmented)
              const SizedBox(height: ExpressiveListTokens.segmentedGap)
            else if (i > 0 && divider != null)
              ExpressiveDivider(inset: divider!),
            _Segment(
              index: segmented ? i : null,
              count: segmented ? count : null,
              outer: segmented ? outer : null,
              containerColor:
                  containerColor ??
                  own.background ??
                  (segmented ? t.colors.surfaceContainer : null),
              child: children[i],
            ),
          ],
          if (footer != null)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                ExpressiveListTokens.itemLeadingSpace,
                ExpressiveSpacing.s8,
                ExpressiveListTokens.itemTrailingSpace,
                ExpressiveSpacing.s0,
              ),
              child: expressiveTextChild(
                footer!,
                style: own.text(
                  t.type.of(ExpressiveListTokens.itemSupportingTextFont),
                  color: t.colors.role(
                    ExpressiveListTokens.itemSupportingTextColor,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// The outer corners from the style; null when it has none.
  static ExpressiveCornerBorder? _sectionOuter(
    ExpressiveThemeData t,
    ExpressivePartStyle own,
    TextDirection direction,
  ) {
    final base = t.shapes.of(ExpressiveListTokens.containerShape);
    final drawn =
        own.layered.outlineIn(t, own.states) ??
        (own.corners == null
            ? null
            : expressiveCornersOver(t, own.corners, base));
    ExpressiveCornerSize dp(Radius r) => ExpressiveCornerSize.dp(r.x);
    return switch (drawn) {
      final ExpressiveCornerBorder border => border,
      StadiumBorder() || CircleBorder() => ExpressiveCornerBorder.all(
        const ExpressiveCornerSize.fraction(.5),
        style: base.style,
        keepsBody: base.keepsBody,
      ),
      RoundedRectangleBorder(:final borderRadius) ||
      RawCornerBorder(:final borderRadius) => switch (borderRadius.resolve(
        direction,
      )) {
        final r => ExpressiveCornerBorder(
          topStart: dp(direction == TextDirection.rtl ? r.topRight : r.topLeft),
          topEnd: dp(direction == TextDirection.rtl ? r.topLeft : r.topRight),
          bottomEnd: dp(
            direction == TextDirection.rtl ? r.bottomLeft : r.bottomRight,
          ),
          bottomStart: dp(
            direction == TextDirection.rtl ? r.bottomRight : r.bottomLeft,
          ),
          style: drawn is RawCornerBorder ? drawn.style : base.style,
          keepsBody: base.keepsBody,
        ),
      },
      _ => null,
    };
  }

  /// [child] with the space [padding] around it.
  static Widget _padded(EdgeInsetsGeometry? padding, Widget child) =>
      padding == null ? child : Padding(padding: padding, child: child);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('header', header, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('footer', footer, defaultValue: null))
      ..add(
        DiagnosticsProperty<bool>('segmented', segmented, defaultValue: true),
      )
      ..add(
        EnumProperty<ExpressiveDividerInset>(
          'divider',
          divider,
          defaultValue: null,
        ),
      )
      ..add(ColorProperty('containerColor', containerColor, defaultValue: null))
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// A heading above a list or a section, with an optional [trailing] button.
///
/// ```dart
/// ExpressiveSectionHeader(Text('Recent'))
/// ```
class ExpressiveSectionHeader extends StatelessWidget {
  /// A heading with [label].
  const ExpressiveSectionHeader(
    this.label, {
    this.trailing,
    this.style,
    super.key,
  });

  /// The heading.
  final Widget label;

  /// Something at the end, such as a button "See all".
  final Widget? trailing;

  /// Its style, over [ExpressiveThemeData.sectionHeaderTheme].
  ///
  /// Doesn't use `overlayColor`, `iconSize` and `motion`.
  final ExpressiveComponentThemeData? style;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final own = ExpressivePartStyle(t.sectionHeaderTheme, style);
    final name = expressiveChildText(label);
    final header = own.paint(
      t,
      Padding(
        padding:
            own.padding ??
            const EdgeInsetsDirectional.fromSTEB(
              ExpressiveListTokens.itemLeadingSpace,
              ExpressiveSpacing.s16,
              ExpressiveListTokens.itemTrailingSpace,
              ExpressiveSpacing.s8,
            ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Semantics(
                header: true,
                child: expressiveTextChild(
                  label,
                  style: own.text(t.type.titleSmall, color: t.colors.primary),
                ),
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
    // For the contents of a page.
    return name == null
        ? header
        : RawContentsHeading(
            label: name,
            includeSemantics: false,
            child: header,
          );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// A thin line between two things.
///
/// ```dart
/// ExpressiveDivider(inset: ExpressiveDividerInset.start)
/// ```
class ExpressiveDivider extends StatelessWidget {
  /// A line across, or down when [vertical].
  const ExpressiveDivider({
    this.inset = ExpressiveDividerInset.none,
    this.vertical = false,
    this.style,
    super.key,
  });

  /// Its style, over [ExpressiveThemeData.dividerTheme].
  ///
  /// Uses only `foregroundColor` for its colour, `side` for its colour and
  /// width, and `padding` for the space at its ends.
  final ExpressiveComponentThemeData? style;

  /// Whether it keeps a space at its ends.
  final ExpressiveDividerInset inset;

  /// Whether it goes down and not across.
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final own = ExpressivePartStyle(t.dividerTheme, style);
    final side = own.side;
    final color =
        own.foreground ??
        side?.color ??
        t.colors.role(ExpressiveDividerTokens.color);
    final thickness = side?.width ?? ExpressiveDividerTokens.thickness;
    final start = inset == ExpressiveDividerInset.none
        ? ExpressiveSpacing.s0
        : ExpressiveListTokens.dividerLeadingSpace;
    final end = inset == ExpressiveDividerInset.both
        ? ExpressiveListTokens.dividerTrailingSpace
        : ExpressiveSpacing.s0;
    final line = ColoredBox(color: color);
    return ExcludeSemantics(
      child: vertical
          ? Padding(
              padding: own.padding ?? EdgeInsets.only(top: start, bottom: end),
              child: SizedBox(
                width: thickness,
                height: double.infinity,
                child: line,
              ),
            )
          : Padding(
              padding:
                  own.padding ??
                  EdgeInsetsDirectional.only(start: start, end: end),
              child: SizedBox(
                width: double.infinity,
                height: thickness,
                child: line,
              ),
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        EnumProperty<ExpressiveDividerInset>(
          'inset',
          inset,
          defaultValue: ExpressiveDividerInset.none,
        ),
      )
      ..add(FlagProperty('vertical', value: vertical, ifTrue: 'vertical'))
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

// ---------------------------------------------------------------------------
// Reorderable list
// ---------------------------------------------------------------------------

/// A list whose rows can be moved by dragging them.
///
/// Every row needs a key. Put an [ExpressiveReorderHandle] at the end of a row
/// to drag it by. In a page that scrolls the list is as tall as its rows.
///
/// ```dart
/// ExpressiveReorderableListView(itemCount: tasks.length, onReorder: move, itemBuilder: (context, i) => ExpressiveListTile(key: ValueKey(tasks[i]), title: Text(tasks[i]), trailing: ExpressiveReorderHandle(index: i)))
/// ```
class ExpressiveReorderableListView extends StatelessWidget {
  /// A list with [itemCount] rows.
  const ExpressiveReorderableListView({
    required this.itemCount,
    required this.itemBuilder,
    required this.onReorder,
    this.segmented = true,
    this.containerColor,
    super.key,
  });

  /// How many rows there are.
  final int itemCount;

  /// Builds the row with this index. It needs a key.
  final IndexedWidgetBuilder itemBuilder;

  /// Called with the old and the new index of the moved row.
  final void Function(int from, int to) onReorder;

  /// Whether the rows have a small space between them and round outer corners.
  final bool segmented;

  /// The background of the rows; the theme's when null.
  final Color? containerColor;

  @override
  Widget build(BuildContext context) {
    final items = List<Widget>.generate(
      itemCount,
      (index) => itemBuilder(context, index),
    );
    assert(
      items.every((item) => item.key != null),
      'a reorderable item needs a key',
    );
    return RawReorderableList<Widget>(
      items: items,
      keyOf: (item) => item.key!,
      labelOf: (item) {
        if (item is ExpressiveListTile) {
          final label = item.semanticLabel;
          if (label != null) return label;
          final title = item.title;
          if (title is Text) {
            final text =
                title.semanticsLabel ??
                title.data ??
                title.textSpan?.toPlainText();
            if (text != null) return text;
          }
        }
        return ExpressiveLocalizations.of(context).reorder;
      },
      shrinkWrap: true,
      longPressToDrag: false,
      onReorder: onReorder,
      proxyDecorator: (child, index, animation) => _Dragged(child: child),
      itemBuilder: (context, item, reorder) => Padding(
        padding: EdgeInsets.only(
          bottom: segmented && reorder.index < itemCount - 1
              ? ExpressiveListTokens.segmentedGap
              : 0,
        ),
        child: _Segment(
          index: segmented ? reorder.index : null,
          count: segmented ? itemCount : null,
          reorder: reorder,
          containerColor: containerColor,
          child: item,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('itemCount', itemCount))
      ..add(
        ObjectFlagProperty<IndexedWidgetBuilder>.has(
          'itemBuilder',
          itemBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<void Function(int from, int to)>.has(
          'onReorder',
          onReorder,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>('segmented', segmented, defaultValue: true),
      )
      ..add(
        ColorProperty('containerColor', containerColor, defaultValue: null),
      );
  }
}

/// The handle to drag a row of an [ExpressiveReorderableListView].
class ExpressiveReorderHandle extends StatelessWidget {
  /// A handle for the row at [index].
  const ExpressiveReorderHandle({
    required this.index,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// Its style. The theme has none for it.
  ///
  /// Uses only `foregroundColor`, `outline`, `side`, `shape`, `corners`,
  /// `iconSize` and `borderRadius`. The outline is that of the focus ring.
  final ExpressiveComponentThemeData? style;

  /// The index of the row.
  final int index;

  /// The name for a screen reader; "Reorder" when null.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final own = ExpressivePartStyle(
      const ExpressiveComponentThemeData(),
      style,
    );
    final layered = const ExpressiveComponentThemeData().layeredUnder(style);
    final glyph = MouseRegion(
      cursor: SystemMouseCursors.grab,
      child: ExpressiveGlyph(
        RawGlyph.dragHandle,
        color: own.foreground,
        size: own.iconSize,
        semanticLabel:
            semanticLabel ?? ExpressiveLocalizations.of(context).reorder,
      ),
    );
    final reorder = _Segment.of(context)?.reorder;
    if (reorder == null || reorder.index != index) {
      return ReorderableDragStartListener(index: index, child: glyph);
    }
    return reorder.handle(
      Builder(
        builder: (context) {
          final focused = Focus.of(context).hasPrimaryFocus;
          final theme = context.expressiveTheme;
          const focusedStates = <WidgetState>{WidgetState.focused};
          final focusStyle = ExpressivePartStyle(
            const ExpressiveComponentThemeData(),
            style,
            focusedStates,
          );
          final ring = focusStyle.outline ?? theme.colors.secondary;
          // The ring follows a style's outline (shape, radius or corners)
          // and takes its side's width.
          final ringShape = expressiveOutline(
            theme,
            layered,
            focusedStates,
            theme.shapes.full,
          );
          final ringWidth = focusStyle.side?.width ?? 2;
          return ExpressiveSpringColor(
            value: focused ? ring : ring.withValues(alpha: 0),
            motion: ExpressiveMotionKey.fastEffects,
            builder: (context, color, child) => DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: ShapeDecoration(
                shape: ringShape.copyWith(
                  side: BorderSide(color: color, width: ringWidth),
                ),
              ),
              child: child,
            ),
            child: glyph,
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('index', index))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

// ---------------------------------------------------------------------------
// Swipe: the anchored drag (Compose's AnchoredDraggable, as SwipeToDismissBox
// uses it)
// ---------------------------------------------------------------------------

/// The direction of a swipe.
enum ExpressiveSwipeDirection {
  /// From the start to the end.
  startToEnd,

  /// From the end to the start.
  endToStart,
}

/// A row that follows a swipe, and then stays open or goes back.
mixin _AnchoredSwipe<T extends StatefulWidget>
    on State<T>, SingleTickerProviderStateMixin<T> {
  late final AnimationController offset = AnimationController.unbounded(
    vsync: this,
  );

  /// Where the row was when the swipe started.
  double settled = 0;

  /// The places where the row can stay.
  List<double> anchorsFor(double width);

  /// Called when the row stays at [anchor].
  void onSettled(double anchor, double width);

  bool get swipeEnabled;

  double _width = 0;

  bool get _rtl => Directionality.of(context) == TextDirection.rtl;

  @override
  void dispose() {
    offset.dispose();
    super.dispose();
  }

  void _onDragStart(DragStartDetails _) => offset.stop();

  void _onDragUpdate(DragUpdateDetails details) {
    final anchors = anchorsFor(_width);
    final delta = (details.primaryDelta ?? 0) * (_rtl ? -1 : 1);
    offset.value = (offset.value + delta).clamp(
      anchors.reduce(math.min),
      anchors.reduce(math.max),
    );
  }

  void _onDragEnd(DragEndDetails details) {
    final velocity = (details.primaryVelocity ?? 0) * (_rtl ? -1 : 1);
    springTo(_target(anchorsFor(_width), velocity), velocity: velocity);
  }

  /// Moves the row to [target].
  Future<void> springTo(double target, {double velocity = 0}) async {
    final spring = ExpressiveMotion.of(context)
        .spring(ExpressiveMotionKey.defaultSpatial);
    await offset.springTo(target, spring, velocity: velocity);
    if (!mounted || offset.value != target) return;
    settled = target;
    onSettled(target, _width);
  }

  static double _closest(List<double> anchors, double at, bool upwards) {
    final ahead = anchors.where((a) => upwards ? a >= at : a <= at);
    final pool = ahead.isEmpty ? anchors : ahead;
    return pool.reduce((a, b) => (a - at).abs() <= (b - at).abs() ? a : b);
  }

  double _target(List<double> anchors, double velocity) {
    final at = offset.value;
    if (!anchors.contains(settled)) return _closest(anchors, at, true);
    if (at == settled) return settled;
    if (velocity.abs() >=
        ExpressiveSwipeToDismissBoxBehavior.velocityThreshold) {
      return _closest(anchors, at, velocity > 0);
    }
    final next = _closest(anchors, at, at > settled);
    return (at - settled).abs() >=
            ExpressiveSwipeToDismissBoxBehavior.positionalThreshold
        ? next
        : settled;
  }

  /// The row over what is behind it.
  Widget swipeBox({
    required Widget Function(double logical) background,
    required Widget content,
  }) => LayoutBuilder(
    builder: (context, constraints) {
      _width = constraints.maxWidth;
      return GestureDetector(
        behavior: HitTestBehavior.translucent,
        // A screen reader gets the row's actions, not the swipe.
        excludeFromSemantics: true,
        onHorizontalDragStart: swipeEnabled ? _onDragStart : null,
        onHorizontalDragUpdate: swipeEnabled ? _onDragUpdate : null,
        onHorizontalDragEnd: swipeEnabled ? _onDragEnd : null,
        child: AnimatedBuilder(
          animation: offset,
          builder: (context, child) {
            final logical = offset.value;
            return Stack(
              children: <Widget>[
                // The band fills the row's box in the row's resting shape
                // (a segmented section's 16dp and 4dp corners), so mid-swipe
                // its corners and the row's go together.
                if (logical != 0)
                  Positioned.fill(
                    child: ClipPath(
                      clipper: ShapeBorderClipper(
                        shape: _restingShape(context),
                        textDirection: Directionality.of(context),
                      ),
                      child: background(logical),
                    ),
                  ),
                Transform.translate(
                  offset: Offset(_rtl ? -logical : logical, 0),
                  child: child,
                ),
              ],
            );
          },
          child: content,
        ),
      );
    },
  );
}

/// A row that can be swiped away. Remove it from your list in [onDismissed].
///
/// It goes only in [directions]; at first from the end to the start, since a
/// swipe from the start edge goes back on a phone.
///
/// ```dart
/// ExpressiveSwipeToDismiss(key: ValueKey(mail.id), onDismissed: (_) => archive(mail), child: ExpressiveListTile(title: Text(mail.subject)))
/// ```
class ExpressiveSwipeToDismiss extends StatefulWidget {
  /// A row that can be swiped away.
  const ExpressiveSwipeToDismiss({
    required this.child,
    required this.onDismissed,
    this.directions = const <ExpressiveSwipeDirection>{
      ExpressiveSwipeDirection.endToStart,
    },
    this.background,
    this.dismissLabel,
    super.key,
  });

  /// The row.
  final Widget child;

  /// Called with the direction when the row is gone.
  final ValueChanged<ExpressiveSwipeDirection> onDismissed;

  /// The directions in which it can be swiped away.
  final Set<ExpressiveSwipeDirection> directions;

  /// What is behind the row while it moves; red with an icon to delete when
  /// null.
  final Widget Function(
    BuildContext context,
    ExpressiveSwipeDirection direction,
  )?
  background;

  /// Whether it can be swiped away.
  bool get enabled => directions.isNotEmpty;

  /// The name of the action for a screen reader; "Delete" when null.
  final String? dismissLabel;

  @override
  State<ExpressiveSwipeToDismiss> createState() =>
      _ExpressiveSwipeToDismissState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<ValueChanged<ExpressiveSwipeDirection>>.has(
          'onDismissed',
          onDismissed,
        ),
      )
      ..add(
        IterableProperty<ExpressiveSwipeDirection>(
          'directions',
          directions,
          defaultValue: const <ExpressiveSwipeDirection>{
            ExpressiveSwipeDirection.endToStart,
          },
        ),
      )
      ..add(StringProperty('dismissLabel', dismissLabel, defaultValue: null));
  }
}

class _ExpressiveSwipeToDismissState extends State<ExpressiveSwipeToDismiss>
    with
        SingleTickerProviderStateMixin,
        _AnchoredSwipe<ExpressiveSwipeToDismiss> {
  bool _dismissed = false;

  @override
  bool get swipeEnabled => widget.enabled && !_dismissed;

  @override
  List<double> anchorsFor(double width) => <double>[
    0,
    if (widget.directions.contains(ExpressiveSwipeDirection.startToEnd)) width,
    if (widget.directions.contains(ExpressiveSwipeDirection.endToStart)) -width,
  ];

  @override
  void onSettled(double anchor, double width) {
    if (anchor == 0 || _dismissed) return;
    setState(() => _dismissed = true);
    widget.onDismissed(
      anchor > 0
          ? ExpressiveSwipeDirection.startToEnd
          : ExpressiveSwipeDirection.endToStart,
    );
  }

  Widget _defaultBackground(ExpressiveSwipeDirection direction) {
    final c = context.expressiveTheme.colors;
    return ColoredBox(
      color: c.errorContainer,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(
          start: ExpressiveListTokens.itemLeadingSpace,
          end: ExpressiveListTokens.itemTrailingSpace,
        ),
        child: Align(
          alignment: direction == ExpressiveSwipeDirection.endToStart
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          child: Icon(
            ExpressiveSymbols.delete,
            color: c.onErrorContainer,
            size: ExpressiveListTokens.itemTrailingIconSize,
          ),
        ),
      ),
    );
  }

  void _dismissBy(ExpressiveSwipeDirection direction) {
    springTo(
      direction == ExpressiveSwipeDirection.endToStart ? -_width : _width,
    );
  }

  @override
  Widget build(BuildContext context) {
    final actions = <CustomSemanticsAction, VoidCallback>{
      if (swipeEnabled)
        CustomSemanticsAction(
          label:
              widget.dismissLabel ?? ExpressiveLocalizations.of(context).delete,
        ): () =>
            _dismissBy(widget.directions.first),
    };
    return RawWebSemanticsActions(
      actions: actions,
      child: swipeBox(
        background: (logical) {
          final direction = logical < 0
              ? ExpressiveSwipeDirection.endToStart
              : ExpressiveSwipeDirection.startToEnd;
          return ExcludeSemantics(
            child:
                widget.background?.call(context, direction) ??
                _defaultBackground(direction),
          );
        },
        content: RawControlActions(actions: actions, child: widget.child),
      ),
    );
  }
}

/// An action of an [ExpressiveSwipeActions].
@immutable
class ExpressiveSwipeAction {
  /// An action with [label] and [icon].
  const ExpressiveSwipeAction({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.emphasized = false,
    this.isDestructiveAction = false,
    this.style,
  });

  /// Its style, over [ExpressiveThemeData.iconButtonTheme].
  ///
  /// Doesn't use `corners`, `padding`, `minimumSize`, `textStyle` and
  /// `iconSize`. Also uses `mouseCursor` and `tapTargetSize`.
  final ExpressiveComponentThemeData? style;

  /// The name, for a tooltip and a screen reader.
  final Widget label;

  /// The icon.
  final Widget icon;

  /// Called on a tap. The row closes after it.
  final VoidCallback onPressed;

  /// Whether it is the most important action, which has the main colour.
  final bool emphasized;

  /// Whether the action destroys something, such as deleting. It then has the
  /// colour of errors.
  final bool isDestructiveAction;
}

/// A row that shows actions when it is swiped to the side.
///
/// A screen reader and the keyboard get the actions too, but not everybody
/// finds them, so put them in another place as well.
///
/// ```dart
/// ExpressiveSwipeActions(trailing: [ExpressiveSwipeAction(label: const Text('Delete'), icon: const Icon(ExpressiveSymbols.delete), isDestructiveAction: true, onPressed: delete), ExpressiveSwipeAction(label: const Text('Archive'), icon: const Icon(ExpressiveSymbols.archive), onPressed: archive)], child: const ExpressiveListTile(title: Text('Trip')))
/// ```
class ExpressiveSwipeActions extends StatefulWidget {
  /// [child] with actions behind it.
  const ExpressiveSwipeActions({
    required this.child,
    this.leading = const <ExpressiveSwipeAction>[],
    this.trailing = const <ExpressiveSwipeAction>[],
    this.allowsFullSwipe = false,
    super.key,
  });

  /// The row.
  final Widget child;

  /// The actions at the start of the row, the outermost first.
  final List<ExpressiveSwipeAction> leading;

  /// The actions at the end of the row, the outermost first.
  final List<ExpressiveSwipeAction> trailing;

  /// Whether a swipe across the whole row calls the outermost action at once.
  final bool allowsFullSwipe;

  /// Whether it can be swiped.
  bool get enabled => leading.isNotEmpty || trailing.isNotEmpty;

  @override
  State<ExpressiveSwipeActions> createState() => _ExpressiveSwipeActionsState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        IterableProperty<ExpressiveSwipeAction>(
          'leading',
          leading,
          defaultValue: const <ExpressiveSwipeAction>[],
        ),
      )
      ..add(
        IterableProperty<ExpressiveSwipeAction>(
          'trailing',
          trailing,
          defaultValue: const <ExpressiveSwipeAction>[],
        ),
      )
      ..add(
        FlagProperty(
          'allowsFullSwipe',
          value: allowsFullSwipe,
          ifTrue: 'allowsFullSwipe',
        ),
      );
  }
}

class _ExpressiveSwipeActionsState extends State<ExpressiveSwipeActions>
    with
        SingleTickerProviderStateMixin,
        _AnchoredSwipe<ExpressiveSwipeActions> {
  final _rowFocus = FocusNode(debugLabel: 'Swipe actions');
  final _actionFocus = FocusNode(debugLabel: 'Revealed action');
  FocusNode? _returnFocus;

  @override
  void dispose() {
    _rowFocus.dispose();
    _actionFocus.dispose();
    super.dispose();
  }

  Future<void> _closeFromKeys() async {
    final previous = _returnFocus;
    _returnFocus = null;
    if (previous != null &&
        previous.context != null &&
        previous.canRequestFocus) {
      previous.requestFocus();
    }
    await springTo(0);
  }

  Future<void> _openFromKeys(bool leading) async {
    final count = leading ? widget.leading.length : widget.trailing.length;
    final destination = _revealWidth(count) * (leading ? 1 : -1);
    _returnFocus ??= FocusManager.instance.primaryFocus;
    await springTo(destination);
    if (mounted && settled == destination) _actionFocus.requestFocus();
  }

  KeyEventResult _key(FocusNode _, KeyEvent event) {
    if (event is! KeyDownEvent || !widget.enabled) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final open = settled != 0 || offset.value.abs() > .01;
    if (key == LogicalKeyboardKey.escape && open) {
      _closeFromKeys();
      return KeyEventResult.handled;
    }
    if (key != LogicalKeyboardKey.arrowLeft &&
        key != LogicalKeyboardKey.arrowRight) {
      return KeyEventResult.ignored;
    }
    final leading =
        (key == LogicalKeyboardKey.arrowRight) ==
        (Directionality.of(context) == TextDirection.ltr);
    if (open && leading != (offset.value > 0)) {
      _closeFromKeys();
      return KeyEventResult.handled;
    }
    if ((leading ? widget.leading : widget.trailing).isEmpty) {
      return KeyEventResult.ignored;
    }
    if (!open) _openFromKeys(leading);
    return KeyEventResult.handled;
  }

  @override
  bool get swipeEnabled => widget.enabled;

  /// The width of [count] actions.
  static double _revealWidth(int count) => count == 0
      ? 0
      : ExpressiveListTokens.itemLeadingSpace +
            count * ExpressiveSmallIconButtonTokens.containerHeight +
            (count - 1) * ExpressiveSpacing.s8 +
            ExpressiveListTokens.itemTrailingSpace;

  @override
  List<double> anchorsFor(double width) => <double>{
    0,
    if (widget.leading.isNotEmpty) _revealWidth(widget.leading.length),
    if (widget.leading.isNotEmpty && widget.allowsFullSwipe) width,
    if (widget.trailing.isNotEmpty) -_revealWidth(widget.trailing.length),
    if (widget.trailing.isNotEmpty && widget.allowsFullSwipe) -width,
  }.toList();

  @override
  void onSettled(double anchor, double width) {
    setState(() {});
    if (!widget.allowsFullSwipe ||
        _returnFocus != null ||
        width == 0 ||
        anchor.abs() != width) {
      return;
    }
    final actions = anchor > 0 ? widget.leading : widget.trailing;
    actions.first.onPressed();
    springTo(0);
  }

  void _run(ExpressiveSwipeAction action) {
    _closeFromKeys();
    action.onPressed();
  }

  Widget _actions(List<ExpressiveSwipeAction> actions, bool leading) {
    final ordered = leading ? actions : actions.reversed.toList();
    return Align(
      alignment: leading
          ? AlignmentDirectional.centerStart
          : AlignmentDirectional.centerEnd,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(
          start: ExpressiveListTokens.itemLeadingSpace,
          end: ExpressiveListTokens.itemTrailingSpace,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: ExpressiveSpacing.s8,
          children: <Widget>[
            for (final action in ordered)
              _RevealButton(
                action: action,
                focusNode: identical(action, actions.first)
                    ? _actionFocus
                    : null,
                onPressed: () => _run(action),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final actions = <CustomSemanticsAction, VoidCallback>{
      if (widget.enabled)
        for (final action in <ExpressiveSwipeAction>[
          ...widget.leading,
          ...widget.trailing,
        ])
          CustomSemanticsAction(label: expressiveChildText(action.label) ?? ''):
              action.onPressed,
    };
    final pressed = switch (widget.child) {
      final ExpressiveListTile tile =>
        tile.enabled &&
            (tile.onTap != null ||
                tile.onLongPress != null ||
                tile.onChanged != null),
      _ => false,
    };
    return RawWebSemanticsActions(
      // Open, the actions' own buttons are there.
      actions: settled == 0 ? actions : const {},
      child: Focus(
        focusNode: _rowFocus,
        canRequestFocus: widget.enabled,
        skipTraversal: pressed,
        // A row that can be pressed has the focus on its own button.
        includeSemantics: !pressed,
        onKeyEvent: _key,
        child: Builder(
          builder: (context) => ExpressiveFocusRingBox(
            focused: Focus.of(context).hasPrimaryFocus,
            shape:
                _Segment.of(context)?.corners ??
                context.expressiveTheme.shapes.small,
            child: swipeBox(
              background: (logical) => logical > 0
                  ? _actions(widget.leading, true)
                  : _actions(widget.trailing, false),
              // Open, a tap on the row closes it instead of reaching the row.
              content: GestureDetector(
                behavior: HitTestBehavior.deferToChild,
                onTap: settled == 0 ? null : _closeFromKeys,
                child: AbsorbPointer(
                  absorbing: settled != 0,
                  child: RawControlActions(
                    actions: actions,
                    child: widget.child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The button of one action.
class _RevealButton extends StatelessWidget {
  const _RevealButton({
    required this.action,
    required this.onPressed,
    this.focusNode,
  });

  final ExpressiveSwipeAction action;
  final VoidCallback onPressed;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final c = t.colors;
    final emphasized = action.emphasized || action.isDestructiveAction;
    final Color container;
    final Color content;
    if (action.isDestructiveAction) {
      container = c.error;
      content = c.onError;
    } else if (emphasized) {
      container = c.role(
        ExpressiveRevealListTokens.itemActionIconButtonContainerColor,
      );
      content = c.role(
        ExpressiveRevealListTokens.itemActionButtonIconIconColor,
      );
    } else {
      container = c.role(
        ExpressiveRevealListTokens.itemIconButtonContainerColor,
      );
      content = c.role(ExpressiveRevealListTokens.itemButtonIconIconColor);
    }
    return ExpressivePressable(
      style: action.style,
      componentStyle: t.iconButtonTheme,
      shapes: ExpressivePressShapes.all(
        t.shapes.of(
          emphasized
              ? ExpressiveRevealListTokens.itemIconButtonActionContainerShape
              : ExpressiveRevealListTokens.itemIconButtonContainerShape,
        ),
      ),
      motion: ExpressiveListItemBehavior.shapeMotion,
      color: container,
      contentColor: content,
      semanticLabel: expressiveChildText(action.label),
      tooltip: expressiveChildText(action.label),
      onPressed: onPressed,
      focusNode: focusNode,
      child: ExpressiveStyledContent(
        minimumSize: const Size.square(
          ExpressiveSmallIconButtonTokens.containerHeight,
        ),
        iconSize: ExpressiveSmallIconButtonTokens.iconSize,
        child: expressivePlainIconChild(action.icon),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Accordion
// ---------------------------------------------------------------------------

/// A row that opens and closes what is below it.
///
/// It keeps by itself whether it is open, or you give it [expanded] and
/// [onExpansionChanged]. In an [ExpressiveAccordion] give it a [value].
///
/// ```dart
/// ExpressiveDisclosure(title: Text('Shipping'), child: Text('Ships in two days.'))
/// ```
class ExpressiveDisclosure extends StatefulWidget {
  /// A row with [title] that opens [child].
  const ExpressiveDisclosure({
    required this.title,
    required this.child,
    this.overline,
    this.subtitle,
    this.leading,
    this.expanded,
    this.initiallyExpanded = false,
    this.onExpansionChanged,
    this.enabled = true,
    this.contentPadding,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.value,
    this.headingLevel,
    super.key,
  });

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// What identifies it in an [ExpressiveAccordion], which then keeps whether
  /// it is open.
  final Object? value;

  /// The level of the title as a heading for a screen reader, from 1 to 6. When
  /// null, that of the [ExpressiveAccordion].
  final int? headingLevel;

  /// The style of the row and of what it opens, over
  /// [ExpressiveThemeData.listTileTheme].
  ///
  /// Also uses `mouseCursor` and `tapTargetSize`.
  final ExpressiveComponentThemeData? style;

  /// The title.
  final Widget title;

  /// A small text above the title.
  final Widget? overline;

  /// A text below the title.
  final Widget? subtitle;

  /// Something before the title, such as an icon.
  final Widget? leading;

  /// What it shows when it is open.
  final Widget child;

  /// Whether it is open, when you keep that yourself.
  final bool? expanded;

  /// Whether it is open at first, when it keeps that itself.
  final bool initiallyExpanded;

  /// Called with the new value when the user opens or closes it.
  final ValueChanged<bool>? onExpansionChanged;

  /// Whether it can be opened and closed.
  final bool enabled;

  /// The space around [child]; that of a row when null.
  final EdgeInsetsGeometry? contentPadding;

  @override
  State<ExpressiveDisclosure> createState() => _ExpressiveDisclosureState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<FocusNode?>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<bool?>('expanded', expanded, defaultValue: null),
      )
      ..add(
        FlagProperty(
          'initiallyExpanded',
          value: initiallyExpanded,
          ifTrue: 'initiallyExpanded',
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<bool>?>.has(
          'onExpansionChanged',
          onExpansionChanged,
        ),
      )
      ..add(DiagnosticsProperty<bool>('enabled', enabled, defaultValue: true))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry?>(
          'contentPadding',
          contentPadding,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Object>('value', value, defaultValue: null))
      ..add(IntProperty('headingLevel', headingLevel, defaultValue: null));
  }
}

class _ExpressiveDisclosureState extends State<ExpressiveDisclosure> {
  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final s = t.shapes;
    final segment = _Segment.of(context);
    final section = _ExpressiveAccordionScope.maybeOf(context);
    final outer = s.of(ExpressiveExpandedListTokens.containerShape);
    final inner = s.of(ExpressiveListTokens.itemContainerExpressiveShape);
    final header = ExpressiveCornerBorder(
      topStart: outer.topStart,
      topEnd: outer.topEnd,
      bottomEnd: inner.bottomEnd,
      bottomStart: inner.bottomStart,
      style: outer.style,
      keepsBody: outer.keepsBody,
    );
    final body = ExpressiveCornerBorder(
      topStart: inner.topStart,
      topEnd: inner.topEnd,
      bottomEnd: outer.bottomEnd,
      bottomStart: outer.bottomStart,
      style: outer.style,
      keepsBody: outer.keepsBody,
    );
    final container =
        segment?.containerColor ??
        t.colors.role(
          ExpressiveExpandedListTokens.expandedItemSegmentedContainerColor,
        );
    return RawDisclosure(
      value: widget.value,
      expanded: widget.expanded,
      initiallyExpanded: widget.initiallyExpanded,
      onExpansionChanged: widget.onExpansionChanged,
      enabled: widget.enabled,
      heading: section != null || widget.headingLevel != null,
      headingLevel: widget.headingLevel ?? section?.headingLevel,
      regionLabel: expressiveChildText(widget.title),
      // The content opens on the default spatial spring; Reduce Motion cuts.
      motion: t.motion.tokenOf(ExpressiveMotionKey.defaultSpatial),
      layoutBuilder: (context, header, body) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[header, ?body],
      ),
      headerBuilder: (context, details) => _Segment(
        index: segment?.index,
        count: segment?.count,
        containerColor: segment?.containerColor,
        corners: details.isExpanded ? header : segment?.corners,
        child: ExpressiveListTile(
          style: widget.style,
          title: widget.title,
          overline: widget.overline,
          subtitle: widget.subtitle,
          leading: widget.leading,
          trailing: ExpressiveExpandGlyph(expanded: details.isExpanded),
          enabled: widget.enabled,
          focusNode: widget.focusNode,
          autofocus: widget.autofocus,
          onTap: details.toggle ?? () {},
        ),
      ),
      bodyBuilder: (context, details) => AnimatedBuilder(
        animation: details.animation,
        builder: (context, child) => ClipRect(
          child: Align(
            alignment: AlignmentDirectional.topStart,
            heightFactor: math.max(0, details.animation.value),
            child: child,
          ),
        ),
        // The answer's container spans the heading's width, open or opening.
        child: Padding(
          padding: const EdgeInsets.only(
            top: ExpressiveListTokens.segmentedGap,
          ),
          child: SizedBox(
            width: double.infinity,
            child: ExpressiveSurface(
              style: widget.style,
              componentStyle: t.listTileTheme,
              states: {
                WidgetState.selected,
                if (!widget.enabled) WidgetState.disabled,
              },
              padding:
                  widget.contentPadding ??
                  ExpressiveListTile.defaultContentPadding,
              shape: body,
              color: container,
              contentColor: t.colors.role(
                ExpressiveListTokens.itemSupportingTextColor,
              ),
              child: DefaultTextStyle.merge(
                style: t.type
                    .of(ExpressiveListTokens.itemSupportingTextFont)
                    .merge(
                      t.listTileTheme
                          .layeredUnder(widget.style)
                          .textStyle
                          ?.resolve({
                            WidgetState.selected,
                            if (!widget.enabled) WidgetState.disabled,
                          }),
                    ),
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Sections that open and close under their titles, such as questions with
/// their answers.
///
/// Give each [ExpressiveDisclosure] in it a `value`. The accordion remembers
/// which are open, from [initiallyExpanded] on. To keep that yourself, set
/// [expanded] and change it in [onExpansionChanged].
///
/// ```dart
/// ExpressiveAccordion<String>(multiple: false, children: const [ExpressiveDisclosure(value: 'shipping', title: Text('Shipping'), child: Text('Ships in two days.')), ExpressiveDisclosure(value: 'returns', title: Text('Returns'), child: Text('Thirty days.'))])
/// ```
class ExpressiveAccordion<T> extends StatelessWidget {
  /// An accordion with [children].
  const ExpressiveAccordion({
    required this.children,
    this.expanded,
    this.initiallyExpanded = const {},
    this.onExpansionChanged,
    this.multiple = true,
    this.collapsible = true,
    this.headingLevel,
    this.header,
    this.containerColor,
    super.key,
  });

  /// The sections.
  final List<Widget> children;

  /// The values of the open sections, when you keep them yourself.
  final Set<T>? expanded;

  /// The values of the rows that are open at first, when [expanded] is null.
  final Set<T> initiallyExpanded;

  /// Called with the values of the open sections when one opens or closes.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// Whether several can be open at once.
  final bool multiple;

  /// Whether the last open section can be closed, when only one can be open.
  final bool collapsible;

  /// The level of the titles as headings, from 1 to 6. A section's own
  /// `headingLevel` comes first.
  final int? headingLevel;

  /// The title above the sections.
  final Widget? header;

  /// The background of the sections; the theme's when null.
  final Color? containerColor;

  @override
  Widget build(BuildContext context) => RawAccordion<T>(
    expanded: expanded,
    initiallyExpanded: initiallyExpanded,
    onExpansionChanged: onExpansionChanged,
    multiple: multiple,
    collapsible: collapsible,
    child: _ExpressiveAccordionScope(
      headingLevel: headingLevel,
      child: ExpressiveListSection(
        header: header,
        containerColor: containerColor,
        children: children,
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('expanded', expanded, defaultValue: null))
      ..add(
        IterableProperty<T>(
          'initiallyExpanded',
          initiallyExpanded,
          defaultValue: const <Never>{},
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>>.has(
          'onExpansionChanged',
          onExpansionChanged,
        ),
      )
      ..add(FlagProperty('multiple', value: multiple, ifFalse: 'one open'))
      ..add(
        FlagProperty(
          'collapsible',
          value: collapsible,
          ifFalse: 'not collapsible',
        ),
      )
      ..add(IntProperty('headingLevel', headingLevel, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('header', header, defaultValue: null))
      ..add(
        ColorProperty('containerColor', containerColor, defaultValue: null),
      );
  }
}

// Tells an ExpressiveDisclosure it is a section of an ExpressiveAccordion: a
// heading, at the accordion's level.
class _ExpressiveAccordionScope extends InheritedWidget {
  const _ExpressiveAccordionScope({
    required this.headingLevel,
    required super.child,
  });

  final int? headingLevel;

  static _ExpressiveAccordionScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ExpressiveAccordionScope>();

  @override
  bool updateShouldNotify(_ExpressiveAccordionScope old) =>
      headingLevel != old.headingLevel;
}

// ---------------------------------------------------------------------------
// Grid
// ---------------------------------------------------------------------------

/// A grid of cells, for pictures or cards. It builds only what can be seen.
///
/// Give it a number of [columns], or a [minItemWidth] to have as many as fit.
/// In a page that scrolls, set [shrinkWrap].
///
/// ```dart
/// ExpressiveGrid(itemCount: photos.length, columns: 3, itemBuilder: (context, i) => photoTile(photos[i]))
/// ```
class ExpressiveGrid extends StatelessWidget {
  /// A grid with [itemCount] cells.
  const ExpressiveGrid({
    required this.itemCount,
    required this.itemBuilder,
    this.columns = 2,
    this.minItemWidth,
    this.spacing = ExpressiveSpacing.s8,
    this.childAspectRatio = 1,
    this.itemHeight,
    this.padding,
    this.controller,
    this.shrinkWrap = false,
    this.physics,
    super.key,
  });

  /// How many cells there are.
  final int itemCount;

  /// Builds the cell with this index.
  final IndexedWidgetBuilder itemBuilder;

  /// The number of columns, when there is no [minItemWidth].
  final int columns;

  /// The least width of a cell; there are as many columns as fit.
  final double? minItemWidth;

  /// The space between the cells.
  final double spacing;

  /// The width of a cell divided by its height.
  final double childAspectRatio;

  /// The height of a cell, in place of [childAspectRatio].
  final double? itemHeight;

  /// The space around the grid.
  final EdgeInsetsGeometry? padding;

  /// The scroll controller.
  final ScrollController? controller;

  /// Whether it is as high as its cells and doesn't scroll by itself. It then
  /// builds all of them.
  final bool shrinkWrap;

  /// How it scrolls. When null, it doesn't scroll with [shrinkWrap].
  final ScrollPhysics? physics;

  @override
  Widget build(BuildContext context) => GridView.builder(
    controller: controller,
    padding: padding ?? EdgeInsets.zero,
    shrinkWrap: shrinkWrap,
    physics:
        physics ?? (shrinkWrap ? const NeverScrollableScrollPhysics() : null),
    itemCount: itemCount,
    itemBuilder: itemBuilder,
    gridDelegate: _GridCells(
      columns: columns,
      minItemWidth: minItemWidth,
      spacing: spacing,
      childAspectRatio: childAspectRatio,
      itemHeight: itemHeight,
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('itemCount', itemCount))
      ..add(
        ObjectFlagProperty<IndexedWidgetBuilder>.has(
          'itemBuilder',
          itemBuilder,
        ),
      )
      ..add(IntProperty('columns', columns, defaultValue: 2))
      ..add(DoubleProperty('minItemWidth', minItemWidth, defaultValue: null))
      ..add(
        DoubleProperty('spacing', spacing, defaultValue: ExpressiveSpacing.s8),
      )
      ..add(
        DoubleProperty('childAspectRatio', childAspectRatio, defaultValue: 1),
      )
      ..add(DoubleProperty('itemHeight', itemHeight, defaultValue: null))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry?>(
          'padding',
          padding,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ScrollController?>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('shrinkWrap', value: shrinkWrap, ifTrue: 'shrinkWrap'))
      ..add(
        DiagnosticsProperty<ScrollPhysics?>(
          'physics',
          physics,
          defaultValue: null,
        ),
      );
  }
}

/// The places of the cells.
class _GridCells extends SliverGridDelegate {
  const _GridCells({
    required this.columns,
    required this.minItemWidth,
    required this.spacing,
    required this.childAspectRatio,
    required this.itemHeight,
  });

  final int columns;
  final double? minItemWidth;
  final double spacing;
  final double childAspectRatio;
  final double? itemHeight;

  @override
  SliverGridLayout getLayout(SliverConstraints constraints) {
    final width = constraints.crossAxisExtent;
    final count = minItemWidth == null
        ? math.max(1, columns)
        : math.max(1, ((width + spacing) / (minItemWidth! + spacing)).floor());
    final cell = math.max(0.0, (width - spacing * (count - 1)) / count);
    final height = itemHeight ?? cell / childAspectRatio;
    return SliverGridRegularTileLayout(
      crossAxisCount: count,
      mainAxisStride: height + spacing,
      crossAxisStride: cell + spacing,
      childMainAxisExtent: height,
      childCrossAxisExtent: cell,
      reverseCrossAxis: axisDirectionIsReversed(constraints.crossAxisDirection),
    );
  }

  @override
  bool shouldRelayout(_GridCells oldDelegate) =>
      columns != oldDelegate.columns ||
      minItemWidth != oldDelegate.minItemWidth ||
      spacing != oldDelegate.spacing ||
      childAspectRatio != oldDelegate.childAspectRatio ||
      itemHeight != oldDelegate.itemHeight;
}
