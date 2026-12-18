import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/shape.dart';
import '../icons/icons.dart';
import '../theme/colors.dart';
import '../theme/materials.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'focus.dart';
import 'kit.dart';
import 'segment_row.dart';
import 'select.dart';

MouseCursor _cursor(List<PixelStyle?> layers) =>
    WidgetStateMouseCursor.resolveWith(
      (states) => PixelStyleOf(layers, states).cursor(pixelClickCursor(states)),
    );

// One key of a row joined edge to edge: its stepped corners only where the
// row ends, its start edge drawn over its neighbour's end edge, so one
// outline pixel parts two keys.
class _Segment extends StatelessWidget {
  const _Segment({
    required this.index,
    required this.count,
    required this.states,
    required this.layers,
    required this.child,
    this.ramp,
    this.latched = false,
    this.minWidth = 20,
    this.pad = 6,
  });

  final int index;
  final int count;
  final Set<WidgetState> states;
  final List<PixelStyle?> layers;
  final Widget Function(BuildContext context, Color ink, PixelStyleOf look)
  child;
  final PixelRamp? ramp;
  final bool latched;
  final int minWidth;
  final int pad;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final effects = theme.effects;
    final grid = PixelGrid.of(context);
    final u = grid.unit;
    final look = PixelStyleOf(layers, states);
    final band = look.band(effects.band);
    final state = pixelKeyState(states, latched: latched);
    final sink = pixelSink(state, band);
    final r = look.ramp(ramp ?? c.key);
    final ink = state == PixelKeyState.disabled
        ? c.textFaint
        : look.words(latched && ramp == null ? c.linkText : r.onFace);
    final room =
        look.artPadding(grid, Directionality.of(context)) ??
        (left: pad, top: 3, right: pad, bottom: 3);
    // A segment's neighbours stand against it, so its target can't reach
    // past its face across the bar: a narrow one (a glyph alone) is as wide
    // as the reach itself, and the bar's height reaches above and below.
    final reach = RawTapTargets.of(context).sizeOn();
    final own = look.artMinimumSize(grid) ?? (minWidth, 0);
    final least = (math.max(own.$1, grid.ceil(reach.width)), own.$2);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final first = index == 0, last = index == count - 1;
    final leftEnd = rtl ? last : first, rightEnd = rtl ? first : last;
    return RawTapTargetPadding(
      minSize: Size(0, reach.height),
      child: PixelFocusMark(
        shown: states.contains(WidgetState.focused),
        gap: -3,
        insets: EdgeInsets.only(
          top: sink.toDouble(),
          bottom: (band - sink).toDouble(),
        ),
        child: PixelPaint(
          minSize: least,
          painter: (canvas) {
            final join = leftEnd ? 0 : 1;
            canvas.keyShape(
              pixelSegmentShape(
                canvas.width + join,
                canvas.height - band,
                look.cornerSteps(
                  PixelCorners.medium,
                  height: canvas.height - band,
                ),
                left: leftEnd,
                right: rightEnd,
              ),
              r,
              colors: c,
              effects: effects,
              state: state,
              front: band,
              x: -join,
            );
          },
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              room.left * u,
              (room.top + sink) * u,
              room.right * u,
              (room.bottom + band - sink) * u,
            ),
            child: Center(widthFactor: 1, child: child(context, ink, look)),
          ),
        ),
      ),
    );
  }
}

Widget _segmentWords(
  BuildContext context,
  Color ink,
  PixelStyleOf look, {
  required String label,
  Widget? icon,
  bool iconOnly = false,
  bool wraps = false,
}) {
  final theme = PixelTheme.of(context);
  final glyph = icon;
  final glyphInk = look.iconColor ?? ink;
  if (iconOnly && glyph != null) return pixelTinted(glyph, glyphInk);
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (glyph != null) ...[pixelTinted(glyph, glyphInk), const PixelGapX(3)],
      Flexible(
        // Words its share of the width cannot hold on a line take the lines
        // they need.
        child: pixelLabel(
          Text(label, textAlign: wraps ? TextAlign.center : null),
          style: look.text(theme.textTheme.label),
          color: ink,
          maxLines: wraps ? null : 1,
          alignment: wraps
              ? AlignmentDirectional.topCenter
              : AlignmentDirectional.centerStart,
        ),
      ),
    ],
  );
}

/// One key of a [PixelButtonGroup].
///
/// {@category Buttons}
@immutable
class PixelButtonGroupItem {
  /// A key reading [label] that does [onPressed]; null turns it off.
  const PixelButtonGroupItem({
    required this.label,
    required this.onPressed,
    this.icon,
    this.statesController,
  });

  /// Its states, to read them or hold one on.
  final WidgetStatesController? statesController;

  /// Its words; with [PixelButtonGroup.iconsOnly], its name to a screen
  /// reader.
  final String label;

  /// What a press does; null turns it off.
  final VoidCallback? onPressed;

  /// A glyph before its words: usually a [PixelIcon].
  final Widget? icon;
}

/// Keys joined edge to edge on one band: actions that belong together
/// (copy, paste, share). Each key sinks on its own; the row keeps its
/// stepped corners at its two ends. Keys too wide for the row scroll along
/// it.
///
/// ```dart
/// PixelButtonGroup(items: [
///   PixelButtonGroupItem(label: 'Copy', onPressed: copy),
///   PixelButtonGroupItem(label: 'Share', onPressed: share),
/// ])
/// ```
///
/// {@category Buttons}
class PixelButtonGroup extends StatelessWidget {
  /// A row of [items].
  const PixelButtonGroup({
    super.key,
    required this.items,
    this.iconsOnly = false,
    this.semanticLabel,
    this.style,
  });

  /// Overrides, over [PixelThemeData.buttonGroupStyle], for each state: each key's face
  /// (`backgroundColor`, or a whole `PixelStyleSlots.ramp`), its words and
  /// glyph (`foregroundColor`, `iconColor`, `textStyle`), its outline
  /// (`sideColor`), the row's end corners (`corners`), the room inside
  /// (`padding`), the least size (`minimumSize`), the front band (`depth`)
  /// and the cursor (`mouseCursor`).
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `iconColor`,
  /// `sideColor`, `corners`, `padding`, `minimumSize`, `textStyle`, `depth`,
  /// `mouseCursor` and `slots`.
  final PixelStyle? style;

  /// The keys, in order.
  final List<PixelButtonGroupItem> items;

  /// Whether the keys show their glyphs alone (each item needs an icon).
  final bool iconsOnly;

  /// What a screen reader calls the group.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final layers = [style, PixelTheme.of(context).buttonGroupStyle];
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      // No scrollbar over the keys, as over a strip of tabs.
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (i, item) in items.indexed)
                RawButton(
                  onPressed: item.onPressed,
                  statesController: item.statesController,
                  semanticLabel: iconsOnly && item.icon != null
                      ? item.label
                      : null,
                  excludeSemantics: iconsOnly && item.icon != null,
                  mouseCursor: _cursor(layers),
                  builder: (context, states, _) => _Segment(
                    index: i,
                    count: items.length,
                    states: states,
                    layers: layers,
                    minWidth: iconsOnly ? 18 : 20,
                    pad: iconsOnly ? 3 : 6,
                    child: (context, ink, look) => _segmentWords(
                      context,
                      ink,
                      look,
                      label: item.label,
                      icon: item.icon,
                      iconOnly: iconsOnly,
                    ),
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
      ..add(IntProperty('items', items.length))
      ..add(FlagProperty('iconsOnly', value: iconsOnly, ifTrue: 'icons only'));
  }
}

/// One choice of a [PixelToggleGroup] or a [PixelSegmentedButton].
///
/// {@category Buttons}
@immutable
class PixelToggleOption<T> {
  /// A choice of [value] reading [label].
  const PixelToggleOption({
    required this.value,
    required this.label,
    this.icon,
    this.enabled = true,
  });

  /// The value it stands for.
  final T value;

  /// Its words; its name to a screen reader when only its glyph shows.
  final String label;

  /// A glyph before its words: usually a [PixelIcon].
  final Widget? icon;

  /// Whether it can be chosen.
  final bool enabled;
}

/// Toggles joined edge to edge: each key latches half down while it is on
/// (bold, italic, underline), any number at once. One tab stop; the arrows
/// move along it and Space turns a key on or off.
///
/// ```dart
/// PixelToggleGroup<String>(
///   options: const [PixelToggleOption(value: 'b', label: 'Bold'), PixelToggleOption(value: 'i', label: 'Italic')],
///   selected: marks,
///   onSelectionChanged: (next) => setState(() => marks = next),
/// )
/// ```
///
/// {@category Buttons}
class PixelToggleGroup<T> extends StatelessWidget {
  /// Toggles over [options], those in [selected] on.
  const PixelToggleGroup({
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

  /// Overrides, over [PixelThemeData.toggleGroupStyle], for each state: each key's face (selected while it is on)
  /// (`backgroundColor`, or a whole `PixelStyleSlots.ramp`), its words and
  /// glyph (`foregroundColor`, `iconColor`, `textStyle`), its outline
  /// (`sideColor`), the row's end corners (`corners`), the room inside
  /// (`padding`), the least size (`minimumSize`), the front band (`depth`)
  /// and the cursor (`mouseCursor`).
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `iconColor`,
  /// `sideColor`, `corners`, `padding`, `minimumSize`, `textStyle`, `depth`,
  /// `mouseCursor` and `slots`.
  final PixelStyle? style;

  /// The toggles, in order.
  final List<PixelToggleOption<T>> options;

  /// The values that are on.
  final Set<T> selected;

  /// Called with the new set; null turns the group off.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// Whether more than one may be on. One at a time answers as a radio
  /// group does.
  final bool multiSelectionEnabled;

  /// Whether none may be on.
  final bool emptySelectionAllowed;

  /// Whether the keys show their glyphs alone (each option needs an icon).
  final bool iconsOnly;

  /// What a screen reader calls the group.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final layers = [style, PixelTheme.of(context).toggleGroupStyle];
    final byValue = {for (final o in options) o.value: o};
    final order = [for (final o in options) o.value];
    return RawSegmentedButton<T>(
      options: order,
      selected: selected,
      onSelectionChanged: onSelectionChanged,
      multiSelectionEnabled: multiSelectionEnabled,
      emptySelectionAllowed: emptySelectionAllowed,
      isEnabled: (v) => byValue[v]!.enabled,
      labelOf: (v) => byValue[v]!.label,
      semanticLabel: semanticLabel,
      minimumSize: Size.zero,
      mouseCursor: _cursor(layers),
      layoutBuilder: (context, items) => PixelSegmentRow(children: items),
      itemBuilder: (context, value, states) {
        final option = byValue[value]!;
        return _Segment(
          index: order.indexOf(value),
          count: order.length,
          states: states,
          layers: layers,
          latched: states.contains(WidgetState.selected),
          minWidth: iconsOnly ? 18 : 20,
          pad: iconsOnly ? 3 : 6,
          child: (context, ink, look) => _segmentWords(
            context,
            ink,
            look,
            label: option.label,
            icon: option.icon,
            iconOnly: iconsOnly,
            wraps: true,
          ),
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

/// [PixelSegmentedButton] under the name it had before 5.0.0.
///
/// `dart fix --apply` renames it.
///
/// {@category Buttons}
@Deprecated(
  'Use PixelSegmentedButton. This was deprecated in pixel_art_ui 5.0.0.',
)
typedef PixelSegmented<T> = PixelSegmentedButton<T>;

/// One choice of a few, set in a well: the chosen one is a raised key in
/// the fill colour, the others words on the well's floor (day, week,
/// month). All four arrows move the choice, as a radio group's do.
///
/// ```dart
/// PixelSegmentedButton<String>(
///   options: const [PixelToggleOption(value: 'day', label: 'Day'), PixelToggleOption(value: 'week', label: 'Week')],
///   value: span,
///   onChanged: (v) => setState(() => span = v),
/// )
/// ```
///
/// {@category Buttons}
class PixelSegmentedButton<T> extends StatelessWidget {
  /// A well of [options] with [value] chosen.
  const PixelSegmentedButton({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.expanded = false,
    this.semanticLabel,
    this.style,
  });

  /// Overrides, over [PixelThemeData.segmentedStyle], for each state: the chosen key's
  /// face (`backgroundColor` while selected, or a whole
  /// `PixelStyleSlots.ramp`), each choice's words and glyph
  /// (`foregroundColor`, `iconColor`, `textStyle`), the chosen key's outline
  /// (`sideColor`) and front band (`depth`), and the cursor (`mouseCursor`).
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `iconColor`,
  /// `sideColor`, `textStyle`, `depth`, `mouseCursor` and `slots`.
  final PixelStyle? style;

  /// The choices, in order.
  final List<PixelToggleOption<T>> options;

  /// The chosen value.
  final T? value;

  /// Called with the choice; null turns it off.
  final ValueChanged<T>? onChanged;

  /// Whether it fills the width it is given, its choices sharing it: equally
  /// while that holds every choice's words on a line, by what each needs
  /// after that.
  final bool expanded;

  /// What a screen reader calls it.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final effects = theme.effects;
    final u = PixelGrid.of(context).unit;
    final layers = [style, theme.segmentedStyle];
    final band = PixelStyleOf(layers, const {
      WidgetState.selected,
    }).band(effects.band);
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
      mouseCursor: _cursor(layers),
      layoutBuilder: (context, items) => PixelPaint(
        painter: (canvas) =>
            canvas.well(colors: c, effects: effects, disabled: change == null),
        child: Padding(
          padding: EdgeInsets.all(2 * u),
          child: PixelSegmentRow(expanded: expanded, children: items),
        ),
      ),
      itemBuilder: (context, v, states) {
        final option = byValue[v]!;
        final on = states.contains(WidgetState.selected);
        final off = states.contains(WidgetState.disabled);
        final pressed = states.contains(WidgetState.pressed);
        final hovered = states.contains(WidgetState.hovered);
        final sink = on && pressed ? band : 0;
        final look = PixelStyleOf(layers, states);
        final ramp = on ? look.ramp(c.fill) : c.fill;
        final ink = off
            ? c.textFaint
            : look.words(on ? ramp.onFace : (hovered ? c.text : c.textMuted));
        // The well's row stands at least as high as a finger's or a
        // pointer's reach.
        return RawTapTargetPadding(
          minSize: Size(0, RawTapTargets.of(context).sizeOn().height),
          child: PixelFocusMark(
            shown: states.contains(WidgetState.focused),
            gap: on ? -3 : -2,
            insets: on
                ? EdgeInsets.only(
                    top: sink.toDouble(),
                    bottom: (band - sink).toDouble(),
                  )
                : EdgeInsets.zero,
            child: PixelPaint(
              minSize: (20, 0),
              painter: (canvas) {
                if (on) {
                  canvas.key(
                    ramp,
                    colors: c,
                    effects: effects,
                    front: band,
                    corner: PixelCorners.small,
                    state: off
                        ? PixelKeyState.disabled
                        : (pressed
                              ? PixelKeyState.pressed
                              : (hovered
                                    ? PixelKeyState.hover
                                    : PixelKeyState.rest)),
                  );
                } else if (!off && (hovered || pressed)) {
                  canvas.ditherShape(
                    PixelShape.box(
                      canvas.width,
                      canvas.height,
                      PixelCorners.small,
                    ),
                    c.key.shade,
                    pressed ? 8 : 4,
                  );
                }
              },
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  5 * u,
                  (2 + sink) * u,
                  5 * u,
                  (2 + band - sink) * u,
                ),
                child: Center(
                  widthFactor: 1,
                  child: _segmentWords(
                    context,
                    ink,
                    look,
                    label: option.label,
                    icon: option.icon,
                    wraps: true,
                  ),
                ),
              ),
            ),
          ),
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

/// One action in a [PixelSplitButton]'s menu.
///
/// {@category Buttons}
typedef PixelSplitAction = RawSplitAction;

/// A split key: the main action and, joined to it, a small key with an
/// arrow that unrolls a menu of the others. Each half sinks and takes the
/// focus on its own; Down opens the menu, Escape closes it.
///
/// ```dart
/// PixelSplitButton(
///   label: 'Save',
///   onPressed: save,
///   actions: [PixelSplitAction(label: 'Save a copy', onPressed: saveCopy)],
/// )
/// ```
///
/// {@category Buttons}
class PixelSplitButton extends StatelessWidget {
  /// A split key in the key colour.
  const PixelSplitButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.icon,
    this.menuLabel,
    this.style,
  }) : _primary = false;

  /// The screen's main action, in the fill colour.
  const PixelSplitButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.icon,
    this.menuLabel,
    this.style,
  }) : _primary = true;

  final bool _primary;

  /// Overrides, over [PixelThemeData.splitButtonStyle], for each state: each half's face (the arrow half selected while its menu is open)
  /// (`backgroundColor`, or a whole `PixelStyleSlots.ramp`), its words and
  /// glyph (`foregroundColor`, `iconColor`, `textStyle`), its outline
  /// (`sideColor`), the row's end corners (`corners`), the room inside
  /// (`padding`), the least size (`minimumSize`), the front band (`depth`)
  /// and the cursor (`mouseCursor`).
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `iconColor`,
  /// `sideColor`, `corners`, `padding`, `minimumSize`, `textStyle`, `depth`,
  /// `mouseCursor` and `slots`.
  final PixelStyle? style;

  /// The main action's words.
  final String label;

  /// The main action; null turns the main half off (the menu stays).
  final VoidCallback? onPressed;

  /// The menu's actions.
  final List<PixelSplitAction> actions;

  /// A glyph before the words: usually a [PixelIcon].
  final Widget? icon;

  /// What a screen reader calls the arrow half.
  final String? menuLabel;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final ramp = _primary ? c.fill : null;
    final layers = [style, theme.splitButtonStyle];
    return RawSplitButton(
      label: label,
      onPressed: onPressed,
      actions: actions,
      menuLabel: menuLabel,
      minimumSize: Size.zero,
      placement: RawPopoverPlacement(
        align: RawPopoverAlign.end,
        gap: grid.art(1),
      ),
      mouseCursor: _cursor(layers),
      layoutBuilder: (context, main, toggle) => IntrinsicHeight(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(child: main),
            toggle,
          ],
        ),
      ),
      buttonBuilder: (context, details) {
        final main = details.part == RawSplitPart.main;
        return _Segment(
          index: main ? 0 : 1,
          count: 2,
          states: details.states,
          layers: layers,
          ramp: ramp,
          latched: !main && details.isOpen,
          minWidth: main ? 24 : 16,
          pad: main ? 7 : 2,
          child: (context, ink, look) => main
              ? _segmentWords(context, ink, look, label: label, icon: icon)
              : PixelIcon(
                  details.isOpen ? PixelIcons.collapse : PixelIcons.expand,
                  color: ramp != null && details.isOpen ? ramp.onFace : ink,
                ),
        );
      },
      itemBuilder: (context, action, states) => PixelMenuRow(
        label: action.labelWidget ?? Text(action.label),
        leading: action.leading,
        states: states,
      ),
      surfaceBuilder: (context, info, items) => PixelMenuWindow(
        animation: info.animation,
        child: IntrinsicWidth(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: items,
          ),
        ),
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

/// A link: words in the link colour on a dotted rule, for a way somewhere
/// else. A pointer makes the rule whole, a press washes a dither under the
/// words; the corner brackets show its focus.
///
/// ```dart
/// PixelLink(const Text('Forgot your password?'), onPressed: recover)
/// ```
///
/// {@category Buttons}
class PixelLink extends StatelessWidget {
  /// A link reading [label] that does [onPressed]; null turns it off.
  const PixelLink(
    this.label, {
    super.key,
    required this.onPressed,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
  });

  /// Overrides, over [PixelThemeData.linkStyle], for each state: its words
  /// (`foregroundColor`, `textStyle`), the rule under them (`sideColor`,
  /// else the words' colour) and the cursor (`mouseCursor`).
  ///
  /// Reads only `foregroundColor`, `sideColor`, `textStyle` and
  /// `mouseCursor`.
  final PixelStyle? style;

  /// The words: usually a [Text], set in the body face.
  final Widget label;

  /// What a press does; null turns it off.
  final VoidCallback? onPressed;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// What a screen reader says, when the words are not enough.
  final String? semanticLabel;

  /// Its states, to read them or hold one on.
  final WidgetStatesController? statesController;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final u = PixelGrid.of(context).unit;
    final layers = [style, theme.linkStyle];
    return RawButton(
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      statesController: statesController,
      role: RawButtonRole.link,
      mouseCursor: _cursor(layers),
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        final pressed = states.contains(WidgetState.pressed);
        final hovered = states.contains(WidgetState.hovered);
        final look = PixelStyleOf(layers, states);
        final ink = off ? c.textFaint : look.words(c.linkText);
        final rule = off ? ink : look.outline(ink);
        // A line of words is shorter than a finger's reach: the link takes
        // a tap over the whole target, its words where they were.
        return RawTapTargetPadding(
          child: PixelFocusMark(
            shown: states.contains(WidgetState.focused),
            child: PixelPaint(
              painter: (canvas) {
                if (pressed) {
                  canvas.dither(
                    0,
                    0,
                    canvas.width,
                    canvas.height - 1,
                    c.key.shade,
                    8,
                  );
                }
              },
              foregroundPainter: (canvas) {
                if (off) return;
                final y = canvas.height - 1;
                if (hovered || pressed) {
                  canvas.rect(0, y, canvas.width, 1, rule);
                } else {
                  canvas.dots(0, y, canvas.width, rule);
                }
              },
              child: Padding(
                padding: EdgeInsets.only(bottom: u),
                child: pixelLabel(
                  label,
                  style: look.text(theme.textTheme.body),
                  color: ink,
                ),
              ),
            ),
          ),
        );
      },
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

/// A key's cap that names a key on the keyboard (Ctrl, K, Esc), as a
/// shortcut is written beside a menu row or in help: a small key on its
/// band, its legend in the caption face.
///
/// ```dart
/// const Row(mainAxisSize: MainAxisSize.min, children: [PixelKbd('Ctrl'), PixelGapX(2), PixelKbd('K')])
/// ```
///
/// {@category Buttons}
class PixelKbd extends StatelessWidget {
  /// A cap reading [label].
  const PixelKbd(this.label, {super.key, this.semanticLabel, this.style});

  /// Overrides, over [PixelThemeData.kbdStyle], for each state: the cap's face
  /// (`backgroundColor`, or a whole `PixelStyleSlots.ramp`), its legend
  /// (`foregroundColor`, `textStyle`), its outline (`sideColor`), its
  /// corners (`corners`), the room inside (`padding`), the least size
  /// (`minimumSize`) and the front band (`depth`).
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `sideColor`,
  /// `corners`, `padding`, `minimumSize`, `textStyle`, `depth` and `slots`.
  final PixelStyle? style;

  /// What is printed on the cap.
  final String label;

  /// What a screen reader says for it; null, [label].
  final String? semanticLabel;

  /// The caps of [shortcut] as the platform writes them (⌘ K on a Mac,
  /// Ctrl K elsewhere), a gap between them.
  static Widget shortcut(
    BuildContext context,
    MenuSerializableShortcut shortcut,
  ) => Semantics(
    label: rawShortcutLabel(context, shortcut),
    child: ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, key) in rawShortcutKeys(
            context,
            shortcut,
          ).indexed) ...[if (i > 0) const PixelGapX(2), PixelKbd(key)],
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final u = grid.unit;
    final look = PixelStyleOf([style, theme.kbdStyle], const {});
    final band = look.band(theme.effects.band);
    final ramp = look.ramp(c.key);
    final room =
        look.artPadding(grid, Directionality.of(context)) ??
        (left: 3, top: 1, right: 3, bottom: 1);
    return Semantics(
      label: semanticLabel ?? label,
      child: ExcludeSemantics(
        child: PixelPaint(
          minSize: look.artMinimumSize(grid) ?? (12, 0),
          painter: (canvas) => canvas.key(
            ramp,
            colors: c,
            effects: theme.effects,
            front: band,
            corner: look.cornerSteps(
              PixelCorners.small,
              height: canvas.height - band,
            ),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              room.left * u,
              room.top * u,
              room.right * u,
              (room.bottom + band) * u,
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: pixelLabel(
                Text(label),
                style: look.text(theme.textTheme.caption),
                color: look.words(ramp.onFace),
                alignment: Alignment.center,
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

/// A dotted rule between a [PixelToolbar]'s groups of controls.
///
/// {@category Buttons}
class PixelToolbarDivider extends StatelessWidget {
  /// A rule across a toolbar's line.
  const PixelToolbarDivider({super.key, this.direction = Axis.horizontal});

  /// The toolbar's direction: a rule down a row, across a column.
  final Axis direction;

  @override
  Widget build(BuildContext context) {
    final c = PixelTheme.of(context).colors;
    return direction == Axis.horizontal
        ? PixelPaint(
            size: (1, 16),
            painter: (canvas) =>
                canvas.dotsDown(0, 0, canvas.height, c.textFaint),
          )
        : PixelPaint(
            size: (16, 1),
            painter: (canvas) => canvas.dots(0, 0, canvas.width, c.textFaint),
          );
  }
}

/// The controls that act on one thing (an editor's formatting, a list's
/// commands) on one strip. Put [PixelIconButton]s, [PixelButton]s, a
/// [PixelToggleGroup] and [PixelToolbarDivider]s in it.
///
/// The strip is one tab stop: Tab lands on the control used last, the next
/// Tab leaves; the arrows move between the controls and wrap, Home and End
/// go to the ends, and a text field keeps its own arrows. With
/// [overflowBuilder] the controls that do not fit fold into the control it
/// builds (a "more" key and its menu); without, the strip scrolls.
///
/// ```dart
/// PixelToolbar(semanticLabel: 'Formatting', children: [
///   PixelIconButton(icon: const PixelIcon(PixelIcons.edit), semanticLabel: 'Edit', onPressed: edit),
/// ])
/// ```
///
/// {@category Buttons}
class PixelToolbar extends StatelessWidget {
  /// A toolbar of [children].
  const PixelToolbar({
    super.key,
    required this.children,
    this.semanticLabel,
    this.direction = Axis.horizontal,
    this.overflowBuilder,
    this.framed = true,
    this.style,
  });

  /// Overrides, over [PixelThemeData.toolbarStyle], for each state: the strip's face
  /// (`backgroundColor`, or a whole `PixelStyleSlots.ramp`), its outline
  /// (`sideColor`), its corners (`corners`) and the room inside (`padding`,
  /// 3 art pixels of its own).
  ///
  /// Reads only `backgroundColor`, `sideColor`, `corners`, `padding`
  /// and `slots`.
  final PixelStyle? style;

  /// The controls, in order.
  final List<Widget> children;

  /// What a screen reader calls the toolbar ("Formatting").
  final String? semanticLabel;

  /// Along a row (the default) or down a column.
  final Axis direction;

  /// Builds the control that holds the children that do not fit, given
  /// their indexes; null: the strip scrolls instead.
  final RawToolbarOverflowBuilder? overflowBuilder;

  /// Whether the strip is drawn (a flat window round the controls); false
  /// for a toolbar set in a bar of its own.
  final bool framed;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final grid = PixelGrid.of(context);
    final look = PixelStyleOf([style, theme.toolbarStyle], const {});
    final room =
        look.artPadding(grid, Directionality.of(context)) ??
        (left: 3, top: 3, right: 3, bottom: 3);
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
                spacing: grid.art(2),
                children: children,
              ),
            ),
          )
        : RawToolbarOverflow(
            direction: direction,
            spacing: grid.art(2),
            overflowBuilder: overflow,
            isSeparator: (i) => children[i] is PixelToolbarDivider,
            children: children,
          );
    return RawToolbar(
      orientation: direction,
      semanticLabel: semanticLabel,
      child: framed
          ? PixelPaint(
              painter: (canvas) => canvas.window(
                colors: theme.colors,
                effects: theme.effects,
                ramp: look.ramp(theme.colors.surface),
                corner: look.cornerSteps(
                  PixelCorners.medium,
                  height: canvas.height,
                ),
                raised: false,
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  grid.art(room.left),
                  grid.art(room.top),
                  grid.art(room.right),
                  grid.art(room.bottom),
                ),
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
