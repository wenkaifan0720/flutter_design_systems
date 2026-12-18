import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'menu.dart';

/// A link: words in the light's colour that underline on hover, with no
/// plane of their own; a press drives them harder (the light's core by
/// night, the ink by day). Keyboard focus burns a bar along their foot.
///
/// ```dart
/// HologramLink(const Text('Open the timesheet'), onPressed: openTimesheet)
/// ```
///
/// {@category Actions}
class HologramLink extends StatelessWidget {
  /// A link of [child].
  const HologramLink(
    this.child, {
    super.key,
    required this.onPressed,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The words.
  final Widget child;

  /// Called on a tap or Enter; null disables the link.
  final VoidCallback? onPressed;

  /// What a screen reader says in place of the words.
  final String? semanticLabel;

  /// The focus node.
  final FocusNode? focusNode;

  /// Whether it takes focus first.
  final bool autofocus;

  /// Its style over [HologramThemeData.linkStyle]: `foregroundColor` (the
  /// words, per state), `textStyle`, `mouseCursor`.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final layers = [style, theme.linkStyle];
    // A line of words is shorter than a pointer's or a finger's reach: the
    // link takes a tap over the whole target, its words where they were.
    return RawTapTargetPadding(
      child: RawButton(
        mouseCursor: hologramCursor(layers),
        onPressed: onPressed,
        focusNode: focusNode,
        autofocus: autofocus,
        semanticLabel: semanticLabel,
        role: RawButtonRole.link,
        builder: (context, states, _) {
          final c = theme.colors;
          final look = RawStyleOf(layers, states);
          final off = states.contains(WidgetState.disabled);
          final hot =
              states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.pressed);
          // A press drives the light harder: by night to its white core,
          // by day to the deepest ink.
          final pressed = states.contains(WidgetState.pressed);
          final ink = off
              ? c.inkFaint
              : (look.foregroundColor ??
                    (pressed ? (c.isNight ? c.core : c.ink) : c.light));
          return HologramSurface(
            kind: HologramSurfaceKind.quiet,
            // The keyboard's focus only: a link has no plane to light.
            states: {
              if (states.contains(WidgetState.focused)) WidgetState.focused,
            },
            radius: 4,
            child: DefaultTextStyle.merge(
              style: theme.textTheme.body
                  .copyWith(
                    color: ink,
                    decoration: hot ? TextDecoration.underline : null,
                    decorationColor: ink,
                    decorationThickness: 1.5,
                  )
                  .merge(look.textStyle),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
    );
  }
}

// A row of parts in one frame of light: [parts] on segments inside a
// control's frame, a faint rule between two that are not lit.
class _GroupFrame extends StatelessWidget {
  const _GroupFrame({
    required this.children,
    required this.lit,
    this.enabled = true,
    this.expanded = false,
    this.style,
  });

  final List<Widget> children;
  final List<bool> lit;
  final bool enabled;
  final bool expanded;
  final RawStyleOf? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final frame = HologramSurface(
      kind: HologramSurfaceKind.control,
      states: {if (!enabled) WidgetState.disabled},
      color: style?.sideColor,
      radius: theme.controlRadius,
      // The frame's room above and below its keys is theirs to take a tap
      // over (_Part).
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: _Joined(
          expanded: expanded,
          children: [
            for (final (i, part) in children.indexed) ...[
              // One kind of widget whether it shows or not, so a key
              // beside it keeps its element (and its focus) as the light
              // moves.
              if (i > 0)
                SizedBox(
                  child: lit[i - 1] || lit[i]
                      ? null
                      : Padding(
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          child: ColoredBox(color: c.rule),
                        ),
                ),
              part,
            ],
          ],
        ),
      ),
    );
    // Not stretched: the frame holds its keys, wherever it is put.
    return expanded
        ? frame
        : Align(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: 1,
            heightFactor: 1,
            child: frame,
          );
  }
}

/// Joined keys in a row, a 1-px rule between each two, all at the tallest
/// key's height. [expanded], the keys share the row equally. Otherwise each
/// key keeps its own width while they all fit; where they don't (long words,
/// large text, a narrow window), the room is shared out, keys that need less
/// than a share keeping their own width, and the rest wrap their words.
class _Joined extends MultiChildRenderObjectWidget {
  const _Joined({required this.expanded, required super.children});

  final bool expanded;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderJoined(
    expanded: expanded,
    textDirection: Directionality.of(context),
  );

  @override
  void updateRenderObject(BuildContext context, _RenderJoined renderObject) {
    renderObject
      ..expanded = expanded
      ..textDirection = Directionality.of(context);
  }
}

class _JoinedData extends ContainerBoxParentData<RenderBox> {}

class _RenderJoined extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _JoinedData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _JoinedData> {
  _RenderJoined({required bool expanded, required TextDirection textDirection})
    // ignore: prefer_initializing_formals, the setters below relayout.
    : _expanded = expanded,
      // ignore: prefer_initializing_formals
      _textDirection = textDirection;

  bool get expanded => _expanded;
  bool _expanded;
  set expanded(bool value) {
    if (value == _expanded) return;
    _expanded = value;
    markNeedsLayout();
  }

  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  /// The rule between two keys.
  static const double _rule = 1;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _JoinedData) child.parentData = _JoinedData();
  }

  // The keys stand at even places, the rules at odd ones.
  List<RenderBox> get _all => getChildrenAsList();
  List<RenderBox> get _keys => [
    for (final (i, child) in _all.indexed)
      if (i.isEven) child,
  ];
  double get _rules => (_keys.length - 1).clamp(0, 1 << 20) * _rule;

  /// Each key's width in [maxWidth].
  List<double> _widths(double maxWidth) {
    final keys = _keys;
    if (keys.isEmpty) return const [];
    final natural = [
      for (final key in keys) key.getMaxIntrinsicWidth(double.infinity),
    ];
    if (maxWidth.isInfinite) return natural;
    final room = (maxWidth - _rules).clamp(0.0, double.infinity);
    if (expanded) return List.filled(keys.length, room / keys.length);
    final total = natural.fold(0.0, (a, b) => a + b);
    if (total <= room) return natural;
    // Share the room out: a key needing less than a share keeps its own
    // width; the share of the rest grows by what it leaves.
    final widths = List<double?>.filled(keys.length, null);
    var left = room;
    while (true) {
      final open = [
        for (var i = 0; i < keys.length; i++)
          if (widths[i] == null) i,
      ];
      if (open.isEmpty) break;
      final share = left / open.length;
      final fits = [
        for (final i in open)
          if (natural[i] <= share) i,
      ];
      if (fits.isEmpty) {
        for (final i in open) {
          widths[i] = share;
        }
        break;
      }
      for (final i in fits) {
        widths[i] = natural[i];
        left -= natural[i];
      }
    }
    return [for (final w in widths) w!];
  }

  Size _size(BoxConstraints constraints, {required bool dry}) {
    final keys = _keys;
    if (keys.isEmpty) return constraints.smallest;
    final widths = _widths(constraints.maxWidth);
    var height = constraints.minHeight;
    for (final (i, key) in keys.indexed) {
      final loose = BoxConstraints(
        minWidth: widths[i],
        maxWidth: widths[i],
        maxHeight: constraints.maxHeight,
      );
      final size = dry
          ? key.getDryLayout(loose)
          : (key..layout(loose, parentUsesSize: true)).size;
      if (size.height > height) height = size.height;
    }
    final width = widths.fold(0.0, (a, b) => a + b) + _rules;
    return constraints.constrain(Size(width, height));
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _size(constraints, dry: true);

  @override
  void performLayout() {
    size = _size(constraints, dry: false);
    final widths = _widths(constraints.maxWidth);
    final rtl = textDirection == TextDirection.rtl;
    var x = 0.0;
    var k = 0;
    for (final (i, child) in _all.indexed) {
      final width = i.isEven ? widths[k++] : _rule;
      child.layout(BoxConstraints.tightFor(width: width, height: size.height));
      (child.parentData! as _JoinedData).offset = Offset(
        rtl ? size.width - x - width : x,
        0,
      );
      x += width;
    }
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _keys.fold(0.0, (a, key) => a + key.getMinIntrinsicWidth(height)) +
      _rules;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _keys.fold(0.0, (a, key) => a + key.getMaxIntrinsicWidth(height)) +
      _rules;

  @override
  double computeMinIntrinsicHeight(double width) {
    final widths = _widths(width);
    var height = 0.0;
    for (final (i, key) in _keys.indexed) {
      final h = key.getMinIntrinsicHeight(widths[i]);
      if (h > height) height = h;
    }
    return height;
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    final widths = _widths(width);
    var height = 0.0;
    for (final (i, key) in _keys.indexed) {
      final h = key.getMaxIntrinsicHeight(widths[i]);
      if (h > height) height = h;
    }
    return height;
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToFirstActualBaseline(baseline);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

// One part of a group: its words and glyph on a segment, lit when chosen.
class _Part extends StatelessWidget {
  const _Part({
    required this.states,
    required this.layers,
    required this.label,
    this.icon,
    this.iconOnly = false,
    this.chosen = false,
  });

  final Set<WidgetState> states;
  final List<RawStyle?> layers;
  final String label;
  final Widget? icon;
  final bool iconOnly;
  final bool chosen;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final lit = {...states, if (chosen) WidgetState.selected};
    final look = RawStyleOf(layers, lit);
    final off = states.contains(WidgetState.disabled);
    final ink = off
        ? c.inkFaint
        : (look.foregroundColor ??
              (chosen
                  ? (c.isNight ? c.ink : c.onSolid)
                  : states.contains(WidgetState.hovered)
                  ? c.ink
                  : c.inkMuted));
    final glyph = icon;
    // The key takes a tap over the frame's room above and below it, and a
    // key of a glyph alone is at least as wide as a finger's reach.
    final reach = RawTapTargets.of(context).sizeOn();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: HologramSurface(
        kind: HologramSurfaceKind.segment,
        states: lit,
        color: look.sideColor,
        radius: theme.controlRadius - 3,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: iconOnly
                ? math.max(theme.controlHeight - 6, reach.width)
                : 48,
            minHeight: theme.controlHeight - 6,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: iconOnly ? 6 : 14,
              vertical: 4,
            ),
            child: Center(
              widthFactor: 1,
              child: iconOnly && glyph != null
                  ? IconTheme.merge(
                      data: IconThemeData(
                        color: look.iconColor ?? ink,
                        size: hologramGlyphSize(context, 18),
                      ),
                      child: glyph,
                    )
                  : HologramLabel(
                      label: Text(label, textAlign: TextAlign.center),
                      icon: glyph,
                      color: ink,
                      iconColor: look.iconColor,
                      style: theme.textTheme.label.merge(look.textStyle),
                      // Keys that share a narrow row wrap their words.
                      maxLines: 3,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A key of a [HologramButtonGroup].
///
/// {@category Actions}
@immutable
class HologramButtonGroupItem {
  /// A key reading [label] that does [onPressed].
  const HologramButtonGroupItem({
    required this.label,
    required this.onPressed,
    this.icon,
    this.statesController,
  });

  /// Its words; what a screen reader says when the group shows glyphs only.
  final String label;

  /// What it does; null disables it.
  final VoidCallback? onPressed;

  /// Its glyph.
  final Widget? icon;

  /// Drives its states from outside.
  final WidgetStatesController? statesController;
}

/// Keys that belong together in one frame of light: Previous and Next,
/// the alignments of a text. Each key does its own thing; for a choice
/// among them use [HologramToggleGroup] or [HologramSegmentedButton].
///
/// {@category Actions}
class HologramButtonGroup extends StatelessWidget {
  /// A group of [items].
  const HologramButtonGroup({
    super.key,
    required this.items,
    this.iconsOnly = false,
    this.semanticLabel,
    this.style,
  });

  /// The keys.
  final List<HologramButtonGroupItem> items;

  /// Whether the keys show their glyphs only (their words go to a screen
  /// reader).
  final bool iconsOnly;

  /// What a screen reader calls the group.
  final String? semanticLabel;

  /// Its style over [HologramThemeData.buttonGroupStyle]: `sideColor`,
  /// `foregroundColor`, `iconColor`, `textStyle`, per state.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, HologramTheme.of(context).buttonGroupStyle];
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: _GroupFrame(
        lit: [for (final _ in items) false],
        style: RawStyleOf(layers, const {}),
        children: [
          for (final item in items)
            RawButton(
              onPressed: item.onPressed,
              statesController: item.statesController,
              semanticLabel: iconsOnly && item.icon != null ? item.label : null,
              excludeSemantics: iconsOnly && item.icon != null,
              mouseCursor: hologramCursor(layers),
              builder: (context, states, _) => _Part(
                states: states,
                layers: layers,
                label: item.label,
                icon: item.icon,
                iconOnly: iconsOnly,
              ),
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(FlagProperty('iconsOnly', value: iconsOnly, ifTrue: 'icons only'));
  }
}

/// An option of a [HologramToggleGroup] or a [HologramSegmentedButton].
///
/// {@category Actions}
@immutable
class HologramToggleOption<T> {
  /// The option [value], reading [label].
  const HologramToggleOption({
    required this.value,
    required this.label,
    this.icon,
    this.enabled = true,
  });

  /// What it stands for.
  final T value;

  /// Its words; what a screen reader says when the group shows glyphs only.
  final String label;

  /// Its glyph.
  final Widget? icon;

  /// Whether it can be chosen.
  final bool enabled;
}

/// Options in one frame that turn on and off, each lit while it is on:
/// bold, italic and underline; the days of a week. One at a most with
/// [multiSelectionEnabled] false. Built on ui_core's `RawSegmentedButton`.
///
/// {@category Actions}
class HologramToggleGroup<T> extends StatelessWidget {
  /// A group of [options], [selected] on.
  const HologramToggleGroup({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelectionChanged,
    this.multiSelectionEnabled = true,
    this.emptySelectionAllowed = true,
    this.iconsOnly = false,
    this.semanticLabel,
    this.style,
  });

  /// The options.
  final List<HologramToggleOption<T>> options;

  /// The options on.
  final Set<T> selected;

  /// Called with the options on after a press; null disables the group.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// Whether more than one can be on.
  final bool multiSelectionEnabled;

  /// Whether none may be on.
  final bool emptySelectionAllowed;

  /// Whether the options show their glyphs only.
  final bool iconsOnly;

  /// What a screen reader calls the group.
  final String? semanticLabel;

  /// Its style over [HologramThemeData.toggleGroupStyle], per state.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, HologramTheme.of(context).toggleGroupStyle];
    final byValue = {for (final o in options) o.value: o};
    return RawSegmentedButton<T>(
      options: [for (final o in options) o.value],
      selected: selected,
      onSelectionChanged: onSelectionChanged,
      multiSelectionEnabled: multiSelectionEnabled,
      emptySelectionAllowed: emptySelectionAllowed,
      isEnabled: (v) => byValue[v]!.enabled,
      labelOf: (v) => byValue[v]!.label,
      semanticLabel: semanticLabel,
      minimumSize: Size.zero,
      mouseCursor: hologramCursor(layers),
      layoutBuilder: (context, items) => _GroupFrame(
        lit: [for (final o in options) selected.contains(o.value)],
        enabled: onSelectionChanged != null,
        style: RawStyleOf(layers, const {}),
        children: items,
      ),
      itemBuilder: (context, value, states) {
        final option = byValue[value]!;
        return _Part(
          states: states,
          layers: layers,
          label: option.label,
          icon: option.icon,
          iconOnly: iconsOnly,
          chosen: states.contains(WidgetState.selected),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('options', options.length))
      ..add(IterableProperty<T>('selected', selected));
  }
}

/// [HologramSegmentedButton] under the name it had before 5.0.0.
///
/// `dart fix --apply` renames it.
///
/// {@category Actions}
@Deprecated(
  'Use HologramSegmentedButton. This was deprecated in hologram_ui 5.0.0.',
)
typedef HologramSegmented<T> = HologramSegmentedButton<T>;

/// One of a few views or modes, as iOS's segmented control: the options in
/// one frame, the chosen one lit. [expanded] shares the width among them.
/// Built on ui_core's `RawSegmentedButton`.
///
/// {@category Actions}
class HologramSegmentedButton<T> extends StatelessWidget {
  /// A choice of [options], [value] chosen.
  const HologramSegmentedButton({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.expanded = false,
    this.semanticLabel,
    this.style,
  });

  /// The options.
  final List<HologramToggleOption<T>> options;

  /// The option chosen.
  final T? value;

  /// Called with the option chosen; null disables the control.
  final ValueChanged<T>? onChanged;

  /// Whether the options share the width they are given.
  final bool expanded;

  /// What a screen reader calls the control.
  final String? semanticLabel;

  /// Its style over [HologramThemeData.segmentedStyle], per state.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, HologramTheme.of(context).segmentedStyle];
    final byValue = {for (final o in options) o.value: o};
    final chosen = value;
    final change = onChanged;
    return RawSegmentedButton<T>(
      options: [for (final o in options) o.value],
      selected: {?chosen},
      onSelectionChanged: change == null
          ? null
          : (next) {
              if (next.isNotEmpty) change(next.first);
            },
      isEnabled: (v) => byValue[v]!.enabled,
      semanticLabel: semanticLabel,
      minimumSize: Size.zero,
      mouseCursor: hologramCursor(layers),
      layoutBuilder: (context, items) => _GroupFrame(
        lit: [for (final o in options) o.value == chosen],
        enabled: change != null,
        expanded: expanded,
        style: RawStyleOf(layers, const {}),
        children: items,
      ),
      itemBuilder: (context, v, states) {
        final option = byValue[v]!;
        return _Part(
          states: states,
          layers: layers,
          label: option.label,
          icon: option.icon,
          chosen: states.contains(WidgetState.selected),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('options', options.length))
      ..add(DiagnosticsProperty<T?>('value', value));
  }
}

/// A command of a [HologramSplitButton]'s menu.
typedef HologramSplitAction = RawSplitAction;

/// A key that does one thing, with a second key beside it that opens a
/// menu of related ones: Save, and Save as. The two stand apart by a hair,
/// each its own light, as Material's split button. Built on ui_core's
/// `RawSplitButton`.
///
/// {@category Actions}
class HologramSplitButton extends StatelessWidget {
  /// A split key reading [label].
  const HologramSplitButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.icon,
    this.menuLabel,
    this.style,
  }) : _primary = false;

  /// A split key in the vivid light of a primary key.
  const HologramSplitButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.icon,
    this.menuLabel,
    this.style,
  }) : _primary = true;

  final bool _primary;

  /// The main key's words.
  final String label;

  /// The main key's press; null disables it.
  final VoidCallback? onPressed;

  /// The menu's commands.
  final List<HologramSplitAction> actions;

  /// The main key's glyph.
  final Widget? icon;

  /// What a screen reader calls the menu key: the localized More options by
  /// default.
  final String? menuLabel;

  /// Its style over [HologramThemeData.splitButtonStyle], per state.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.splitButtonStyle];
    return RawSplitButton(
      label: label,
      onPressed: onPressed,
      actions: actions,
      menuLabel: menuLabel,
      minimumSize: Size.zero,
      placement: const RawPopoverPlacement(align: RawPopoverAlign.end, gap: 6),
      mouseCursor: hologramCursor(layers),
      layoutBuilder: (context, main, toggle) => IntrinsicHeight(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(child: main),
            const SizedBox(width: 2),
            toggle,
          ],
        ),
      ),
      buttonBuilder: (context, details) {
        final main = details.part == RawSplitPart.main;
        final states = {
          ...details.states,
          if (!main && details.isOpen) WidgetState.pressed,
        };
        final look = RawStyleOf(layers, states);
        final words =
            look.foregroundColor ??
            hologramWords(
              theme,
              states,
              _primary ? (c.isNight ? c.ink : c.onSolid) : c.ink,
            );
        return RawTapTargetPadding(
          child: HologramSurface(
            kind: _primary
                ? HologramSurfaceKind.primary
                : HologramSurfaceKind.control,
            states: states,
            color: look.sideColor,
            radius: theme.controlRadius,
            child: RawControlBox(
              minHeight: theme.controlHeight,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: main ? 16 : 9),
                child: Center(
                  widthFactor: 1,
                  child: main
                      ? HologramLabel(
                          label: Text(label),
                          icon: icon,
                          color: words,
                          iconColor: look.iconColor,
                          style: theme.textTheme.label.merge(look.textStyle),
                        )
                      : IconTheme.merge(
                          data: IconThemeData(
                            color: words,
                            size: hologramGlyphSize(context, 18),
                          ),
                          child: HologramTheme.glyph(
                            context,
                            details.isOpen
                                ? RawGlyph.collapse
                                : RawGlyph.expand,
                          ),
                        ),
                ),
              ),
            ),
          ),
        );
      },
      itemBuilder: (context, action, states) => HologramMenuRow(
        label: action.labelWidget ?? Text(action.label),
        leading: action.leading,
        states: states,
      ),
      surfaceBuilder: (context, info, items) => HologramPanel(
        animation: info.animation,
        buildDown: info.side == RawPopoverSide.below,
        child: MenuColumn(maxHeight: info.maxSize.height, items: items),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(FlagProperty('primary', value: _primary, ifTrue: 'primary'))
      ..add(IntProperty('actions', actions.length));
  }
}

/// A key of the keyboard in words: ⌘, Ctrl, K. A screen reader hears
/// [semanticLabel] or the key's name.
///
/// {@category Actions}
class HologramKbd extends StatelessWidget {
  /// A key reading [label].
  const HologramKbd(this.label, {super.key, this.semanticLabel, this.style});

  /// The key's words.
  final String label;

  /// What a screen reader says in place of [label].
  final String? semanticLabel;

  /// Its style over [HologramThemeData.kbdStyle]: `sideColor`,
  /// `foregroundColor`, `textStyle`.
  final RawStyle? style;

  /// The keys of [shortcut] in a row, said as one shortcut.
  static Widget shortcut(
    BuildContext context,
    MenuSerializableShortcut shortcut,
  ) => Semantics(
    label: rawShortcutLabel(context, shortcut),
    child: ExcludeSemantics(
      // A combination reads in its written order, right to left too.
      child: Row(
        textDirection: TextDirection.ltr,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, key) in rawShortcutKeys(
            context,
            shortcut,
          ).indexed) ...[if (i > 0) const SizedBox(width: 4), HologramKbd(key)],
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([style, theme.kbdStyle], const {});
    return Semantics(
      label: semanticLabel ?? label,
      child: ExcludeSemantics(
        child: HologramSurface(
          kind: HologramSurfaceKind.chip,
          color: look.sideColor,
          radius: 6,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 24),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: theme.textTheme.caption
                    .copyWith(color: look.foregroundColor ?? c.ink)
                    .merge(look.textStyle),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('label', label));
  }
}

/// A faint rule between a toolbar's groups of keys.
///
/// {@category Actions}
class HologramToolbarDivider extends StatelessWidget {
  /// A rule across a toolbar running along [direction].
  const HologramToolbarDivider({super.key, this.direction = Axis.horizontal});

  /// The toolbar's direction.
  final Axis direction;

  @override
  Widget build(BuildContext context) {
    final rule = HologramTheme.of(context).colors.rule;
    return direction == Axis.horizontal
        ? SizedBox(width: 1, height: 22, child: ColoredBox(color: rule))
        : SizedBox(width: 22, height: 1, child: ColoredBox(color: rule));
  }
}

/// A bar of keys for what is on the page, in a frame of light: one tab
/// stop, the arrows moving along it. With [overflowBuilder], what does not
/// fit goes to a menu at its end. Built on ui_core's `RawToolbar`.
///
/// {@category Actions}
class HologramToolbar extends StatelessWidget {
  /// A toolbar of [children].
  const HologramToolbar({
    super.key,
    required this.children,
    this.semanticLabel,
    this.direction = Axis.horizontal,
    this.overflowBuilder,
    this.framed = true,
    this.style,
  });

  /// The keys and [HologramToolbarDivider]s.
  final List<Widget> children;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Whether it runs across or down.
  final Axis direction;

  /// Builds the key that holds what does not fit.
  final RawToolbarOverflowBuilder? overflowBuilder;

  /// Whether it stands in a frame; false for one inside a bar of its own.
  final bool framed;

  /// Its style over [HologramThemeData.toolbarStyle]: `sideColor`,
  /// `padding`.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final look = RawStyleOf([style, theme.toolbarStyle], const {});
    final overflow = overflowBuilder;
    final Widget line = overflow == null
        // No scrollbar over the keys, as over a strip of tabs.
        ? ScrollConfiguration(
            behavior: ScrollConfiguration.of(context)
                .copyWith(scrollbars: false),
            child: SingleChildScrollView(
              scrollDirection: direction,
              child: Flex(
                direction: direction,
                mainAxisSize: MainAxisSize.min,
                spacing: 4,
                children: children,
              ),
            ),
          )
        : RawToolbarOverflow(
            direction: direction,
            spacing: 4,
            overflowBuilder: overflow,
            isSeparator: (i) => children[i] is HologramToolbarDivider,
            children: children,
          );
    return RawToolbar(
      orientation: direction,
      semanticLabel: semanticLabel,
      child: framed
          ? HologramSurface(
              kind: HologramSurfaceKind.plane,
              color: look.sideColor,
              radius: theme.controlRadius + 2,
              child: Padding(
                padding:
                    look.padding(Directionality.of(context)) ??
                    const EdgeInsets.all(4),
                child: line,
              ),
            )
          : line,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        EnumProperty<Axis>(
          'direction',
          direction,
          defaultValue: Axis.horizontal,
        ),
      );
  }
}
