import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/effects.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'menu.dart';
import 'whole_words.dart';

/// A link, in the accent colour and underlined under the pointer.
///
/// ```dart
/// HologramLink(const Text('Open the timesheet'), onPressed: openTimesheet)
/// ```
///
/// {@category Actions}
class HologramLink extends StatelessWidget {
  /// A link with [child] as its text.
  const HologramLink(
    this.child, {
    super.key,
    required this.onPressed,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The text.
  final Widget child;

  /// Called on a tap or Enter; null disables the link.
  final VoidCallback? onPressed;

  /// What a screen reader says instead of the text.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [HologramThemeData.linkStyle].
  ///
  /// Uses `foregroundColor`, `textStyle` and `mouseCursor`.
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
          // A press drives the light harder: in dark mode to its white core,
          // in light mode to the deepest ink.
          final pressed = states.contains(WidgetState.pressed);
          final ink = off
              ? c.inkFaint
              : (look.foregroundColor ??
                    (pressed ? (c.isDark ? c.core : c.ink) : c.light));
          return HologramSurface(
            kind: HologramSurfaceKind.quiet,
            // The keyboard's focus only: a link has no plane to light.
            states: {
              if (states.contains(WidgetState.focused)) WidgetState.focused,
            },
            effects: look.effects,
            radius: hologramCorner(theme, 4),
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
      effects: style?.effects,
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

/// Buttons in a row with a line between them, all as high as the highest.
///
/// With [expanded] they share the width equally. Otherwise each is as wide as
/// its label while they fit; when they don't, they share the width and the
/// longer labels wrap.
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

  /// The width of the line between two buttons.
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

  /// The width of each button in [maxWidth].
  List<double> _widths(double maxWidth) {
    final keys = _keys;
    if (keys.isEmpty) return const [];
    final natural = [
      for (final key in keys) key.getMaxIntrinsicWidth(double.infinity),
    ];
    if (maxWidth.isInfinite) return natural;
    final room = (maxWidth - _rules).clamp(0.0, double.infinity);
    if (expanded) {
      return _wholeWords(
        List.filled(keys.length, room / keys.length),
        natural,
        room,
      );
    }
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
    return _wholeWords([for (final w in widths) w!], natural, room);
  }

  /// [widths], changed so that the longest word of each button fits. Where
  /// [room] is too small for that, all labels get smaller by the same amount.
  List<double> _wholeWords(
    List<double> widths,
    List<double> natural,
    double room,
  ) {
    final least = [
      for (final key in _keys) key.getMinIntrinsicWidth(double.infinity),
    ];
    final n = widths.length;
    if (!widths.indexed.any((w) => w.$2 < least[w.$1] - .01)) {
      return widths;
    }
    double sum(List<double> of) => of.fold(0.0, (a, b) => a + b);
    final need = sum(least), spare = room - need, wish = sum(natural) - need;
    if (spare < 0) {
      const inset = 2 * _keyInset;
      final words = need - n * inset;
      final smaller = words <= 0
          ? 1.0
          : math.max(0.0, (room - n * inset) / words);
      return [for (final w in least) inset + (w - inset) * smaller];
    }
    return [
      for (var i = 0; i < n; i++)
        spare < wish
            ? least[i] + (natural[i] - least[i]) * spare / wish
            : natural[i] + (spare - wish) / n,
    ];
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

// The room beside a joined key's words.
const _keyInset = 14.0;

// One part of a group: its words and glyph on a segment, lit when chosen.
class _Part extends StatelessWidget {
  const _Part({
    required this.states,
    required this.layers,
    required this.label,
    this.icon,
    this.iconOnly = false,
    this.chosen = false,
    this.still = false,
  });

  final Set<WidgetState> states;
  final List<RawStyle?> layers;
  final String label;
  final Widget? icon;
  final bool iconOnly;
  final bool chosen;

  /// Whether only the text changes under the pointer, as for a choice between
  /// names.
  final bool still;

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
                  ? (c.isDark ? c.ink : c.onSolid)
                  : states.contains(WidgetState.hovered)
                  ? c.ink
                  : c.inkMuted));
    final glyph = icon;
    // The key takes a tap over the frame's room above and below it, and a
    // key of a glyph alone is at least as wide as a finger's reach.
    final reach = RawTapTargets.of(context).sizeOn();
    final shown = still ? lit.difference(const {WidgetState.hovered}) : lit;
    final radius = math.max(0.0, theme.controlRadius - 3);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: HologramSurface(
        kind: HologramSurfaceKind.segment,
        states: shown,
        color: look.sideColor,
        effects: look.effects,
        light: hologramSetIn(
          theme,
          HologramSurfaceKind.segment,
          shown,
          color: look.sideColor,
          effects: look.effects,
          radius: radius,
        ),
        radius: radius,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: iconOnly
                ? math.max(
                    theme.density.height(theme.controlHeight - 6),
                    reach.width,
                  )
                : 48,
            minHeight: theme.density.height(theme.controlHeight - 6),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: iconOnly ? 6 : _keyInset,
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
                  // Keys that share a narrow row wrap between their words.
                  : WholeWords(
                      child: HologramLabel(
                        label: Text(label, textAlign: TextAlign.center),
                        icon: glyph,
                        color: ink,
                        iconColor: look.iconColor,
                        style: theme.textTheme.label.merge(look.textStyle),
                        maxLines: 3,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A button of a [HologramButtonGroup].
///
/// {@category Actions}
@immutable
class HologramButtonGroupItem {
  /// A button with a [label] that calls [onPressed].
  const HologramButtonGroupItem({
    required this.label,
    required this.onPressed,
    this.icon,
    this.statesController,
  });

  /// The label, or the name for a screen reader when the group shows only
  /// icons.
  final String label;

  /// Called on a tap; null disables the button.
  final VoidCallback? onPressed;

  /// The icon.
  final Widget? icon;

  /// The states of the button, to read or to set.
  final WidgetStatesController? statesController;
}

/// Buttons that belong together in one frame, such as Previous and Next.
///
/// Each has an action of its own. To choose between options use a
/// [HologramToggleGroup] or a [HologramSegmentedButton].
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

  /// The buttons.
  final List<HologramButtonGroupItem> items;

  /// Whether only the icons are shown.
  final bool iconsOnly;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [HologramThemeData.buttonGroupStyle].
  ///
  /// Uses `sideColor` for the frame and the surfaces, `foregroundColor`,
  /// `iconColor`, `textStyle` and `mouseCursor`.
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
  /// An option for [value], with a [label].
  const HologramToggleOption({
    required this.value,
    required this.label,
    this.icon,
    this.enabled = true,
  });

  /// The value it stands for.
  final T value;

  /// The label, or the name for a screen reader when the group shows only
  /// icons.
  final String label;

  /// The icon.
  final Widget? icon;

  /// Whether it can be chosen.
  final bool enabled;
}

/// Options in one frame to switch on and off, such as bold, italic and
/// underline.
///
/// With [multiSelectionEnabled] false, only one can be on.
///
/// {@category Actions}
class HologramToggleGroup<T> extends StatelessWidget {
  /// A group of [options], with [selected] on.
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

  /// The options that are on.
  final Set<T> selected;

  /// Called with the options that are on after a tap; null disables the group.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// Whether several can be on.
  final bool multiSelectionEnabled;

  /// Whether all can be off.
  final bool emptySelectionAllowed;

  /// Whether only the icons are shown.
  final bool iconsOnly;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [HologramThemeData.toggleGroupStyle].
  ///
  /// Uses `sideColor` for the frame and the surfaces, `foregroundColor`,
  /// `iconColor`, `textStyle` and `mouseCursor`.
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

/// The old name of [HologramSegmentedButton]. `dart fix --apply` renames it.
///
/// {@category Actions}
@Deprecated(
  'Use HologramSegmentedButton. This was deprecated in hologram_ui 5.0.0.',
)
typedef HologramSegmented<T> = HologramSegmentedButton<T>;

/// A few options in one frame, of which one is chosen, such as the views of a
/// page.
///
/// With [expanded] they share the width equally.
///
/// {@category Actions}
class HologramSegmentedButton<T> extends StatelessWidget {
  /// The [options], with [value] chosen.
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

  /// The chosen option.
  final T? value;

  /// Called with the new option; null disables it.
  final ValueChanged<T>? onChanged;

  /// Whether the options share the width equally.
  final bool expanded;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [HologramThemeData.segmentedStyle].
  ///
  /// Uses `sideColor` for the frame and the surface, `foregroundColor`,
  /// `iconColor`, `textStyle` and `mouseCursor`.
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
        final chosen = states.contains(WidgetState.selected);
        return _Part(
          // The chosen one has nothing more to do under a pointer.
          states: {
            for (final state in states)
              if (!chosen || state != WidgetState.hovered) state,
          },
          still: true,
          layers: layers,
          label: option.label,
          icon: option.icon,
          chosen: chosen,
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

/// An action in the menu of a [HologramSplitButton].
typedef HologramSplitAction = RawSplitAction;

/// A button with a second one beside it that opens a menu with related actions,
/// such as "Save" and "Save as".
///
/// {@category Actions}
class HologramSplitButton extends StatelessWidget {
  /// A button with a [label] and a menu.
  const HologramSplitButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.icon,
    this.menuLabel,
    this.style,
  }) : _primary = false;

  /// A button for the main action of a page, with a menu.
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

  /// The label.
  final String label;

  /// Called on a tap on the button with the label; null disables it.
  final VoidCallback? onPressed;

  /// The actions in the menu.
  final List<HologramSplitAction> actions;

  /// The icon of the button with the label.
  final Widget? icon;

  /// The name of the menu button for a screen reader; null uses "More options"
  /// in the user's language.
  final String? menuLabel;

  /// Its style, over [HologramThemeData.splitButtonStyle].
  ///
  /// Uses `sideColor` for the surfaces and their borders, `foregroundColor`,
  /// `iconColor`, `textStyle` and `mouseCursor`.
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
              _primary ? (c.isDark ? c.ink : c.onSolid) : c.ink,
            );
        return RawTapTargetPadding(
          child: HologramSurface(
            kind: _primary
                ? HologramSurfaceKind.primary
                : HologramSurfaceKind.control,
            states: states,
            color: look.sideColor,
            effects: look.effects,
            radius: theme.controlRadius,
            child: RawControlBox(
              minHeight: theme.density.height(theme.controlHeight),
              child: Padding(
                padding: theme.density.padding(
                  EdgeInsets.symmetric(horizontal: main ? 16 : 9),
                ),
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

/// The name of a key on the keyboard, such as Ctrl or K.
///
/// {@category Actions}
class HologramKbd extends StatelessWidget {
  /// A key with this [label].
  const HologramKbd(this.label, {super.key, this.semanticLabel, this.style});

  /// The name of the key.
  final String label;

  /// What a screen reader says instead of the label.
  final String? semanticLabel;

  /// Its style, over [HologramThemeData.kbdStyle].
  ///
  /// Uses `sideColor` for the surface and its border, `foregroundColor` and
  /// `textStyle`.
  final RawStyle? style;

  /// The keys of a [shortcut] in a row, which a screen reader reads as one.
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
          effects: look.effects,
          radius: hologramCorner(theme, 6),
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

/// A thin line between the groups of a [HologramToolbar].
///
/// {@category Actions}
class HologramToolbarDivider extends StatelessWidget {
  /// A line for a toolbar in this [direction].
  const HologramToolbarDivider({super.key, this.direction = Axis.horizontal});

  /// The direction of the toolbar.
  final Axis direction;

  @override
  Widget build(BuildContext context) {
    final rule = HologramTheme.of(context).colors.rule;
    return direction == Axis.horizontal
        ? SizedBox(width: 1, height: 22, child: ColoredBox(color: rule))
        : SizedBox(width: 22, height: 1, child: ColoredBox(color: rule));
  }
}

/// A bar of buttons for the content of a page.
///
/// Tab goes to the bar, and the arrow keys move along it. From a search field
/// or a slider in it, Tab goes on to the next control. With [overflowBuilder]
/// the buttons that don't fit go into a menu.
///
/// {@category Actions}
class HologramToolbar extends StatelessWidget {
  /// A toolbar with [children].
  const HologramToolbar({
    super.key,
    required this.children,
    this.semanticLabel,
    this.direction = Axis.horizontal,
    this.overflowBuilder,
    this.framed = true,
    this.style,
  });

  /// The buttons and [HologramToolbarDivider]s.
  final List<Widget> children;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether it goes across or down.
  final Axis direction;

  /// Builds the button for those that don't fit.
  final RawToolbarOverflowBuilder? overflowBuilder;

  /// Whether it has a frame; use false inside another bar.
  final bool framed;

  /// Its style, over [HologramThemeData.toolbarStyle].
  ///
  /// Uses `sideColor` for the frame, and `padding`.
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
              effects: look.effects,
              radius: hologramRounder(theme.controlRadius, 2, own: 10),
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
