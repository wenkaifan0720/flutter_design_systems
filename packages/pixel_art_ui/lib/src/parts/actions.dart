import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/shape.dart';
import '../icons/icons.dart';
import '../theme/colors.dart';
import '../theme/materials.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'focus.dart';
import 'kit.dart';

// One key of a row joined edge to edge: its stepped corners only where the
// row ends, its start edge drawn over its neighbour's end edge, so one
// outline pixel parts two keys.
class _Segment extends StatelessWidget {
  const _Segment({
    required this.index,
    required this.count,
    required this.states,
    required this.child,
    this.ramp,
    this.latched = false,
    this.minWidth = 20,
    this.pad = 6,
  });

  final int index;
  final int count;
  final Set<WidgetState> states;
  final Widget Function(BuildContext context, Color ink) child;
  final PixelRamp? ramp;
  final bool latched;
  final int minWidth;
  final int pad;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final effects = theme.effects;
    final u = PixelGrid.of(context).unit;
    final band = effects.band;
    final state = pixelKeyState(states, latched: latched);
    final sink = pixelSink(state, effects);
    final r = ramp ?? c.key;
    final ink = state == PixelKeyState.disabled
        ? c.textFaint
        : (latched && ramp == null ? c.linkText : r.onFace);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final first = index == 0, last = index == count - 1;
    final leftEnd = rtl ? last : first, rightEnd = rtl ? first : last;
    return PixelFocusMark(
      shown: states.contains(WidgetState.focused),
      gap: -3,
      insets: EdgeInsets.only(
        top: sink.toDouble(),
        bottom: (band - sink).toDouble(),
      ),
      child: PixelPaint(
        minSize: (minWidth, 0),
        painter: (canvas) {
          final join = leftEnd ? 0 : 1;
          canvas.keyShape(
            pixelSegmentShape(
              canvas.width + join,
              canvas.height - band,
              PixelCorners.medium,
              left: leftEnd,
              right: rightEnd,
            ),
            r,
            colors: c,
            effects: effects,
            state: state,
            x: -join,
          );
        },
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            pad * u,
            (3 + sink) * u,
            pad * u,
            (3 + band - sink) * u,
          ),
          child: Center(widthFactor: 1, child: child(context, ink)),
        ),
      ),
    );
  }
}

Widget _segmentWords(
  BuildContext context,
  Color ink, {
  required String label,
  Widget? icon,
  bool iconOnly = false,
}) {
  final theme = PixelTheme.of(context);
  final glyph = icon;
  if (iconOnly && glyph != null) return pixelTinted(glyph, ink);
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (glyph != null) ...[pixelTinted(glyph, ink), const PixelGapX(3)],
      Flexible(
        child: pixelLabel(
          Text(label),
          style: theme.textTheme.label,
          color: ink,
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
  });

  /// The keys, in order.
  final List<PixelButtonGroupItem> items;

  /// Whether the keys show their glyphs alone (each item needs an icon).
  final bool iconsOnly;

  /// What a screen reader calls the group.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: semanticLabel,
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, item) in items.indexed)
            RawButton(
              onPressed: item.onPressed,
              statesController: item.statesController,
              semanticLabel: iconsOnly && item.icon != null ? item.label : null,
              excludeSemantics: iconsOnly && item.icon != null,
              mouseCursor: const WidgetStateMouseCursor.resolveWith(
                pixelClickCursor,
              ),
              builder: (context, states, _) => _Segment(
                index: i,
                count: items.length,
                states: states,
                minWidth: iconsOnly ? 18 : 20,
                pad: iconsOnly ? 3 : 6,
                child: (context, ink) => _segmentWords(
                  context,
                  ink,
                  label: item.label,
                  icon: item.icon,
                  iconOnly: iconsOnly,
                ),
              ),
            ),
        ],
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(FlagProperty('iconsOnly', value: iconsOnly, ifTrue: 'icons only'));
  }
}

/// One choice of a [PixelToggleGroup] or a [PixelSegmented].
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
  });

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
      mouseCursor: const WidgetStateMouseCursor.resolveWith(pixelClickCursor),
      itemBuilder: (context, value, states) {
        final option = byValue[value]!;
        return _Segment(
          index: order.indexOf(value),
          count: order.length,
          states: states,
          latched: states.contains(WidgetState.selected),
          minWidth: iconsOnly ? 18 : 20,
          pad: iconsOnly ? 3 : 6,
          child: (context, ink) => _segmentWords(
            context,
            ink,
            label: option.label,
            icon: option.icon,
            iconOnly: iconsOnly,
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

/// One choice of a few, set in a well: the chosen one is a raised key in
/// the fill colour, the others words on the well's floor (day, week,
/// month). All four arrows move the choice, as a radio group's do.
///
/// ```dart
/// PixelSegmented<String>(
///   options: const [PixelToggleOption(value: 'day', label: 'Day'), PixelToggleOption(value: 'week', label: 'Week')],
///   value: span,
///   onChanged: (v) => setState(() => span = v),
/// )
/// ```
///
/// {@category Buttons}
class PixelSegmented<T> extends StatelessWidget {
  /// A well of [options] with [value] chosen.
  const PixelSegmented({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.expanded = false,
    this.semanticLabel,
  });

  /// The choices, in order.
  final List<PixelToggleOption<T>> options;

  /// The chosen value.
  final T? value;

  /// Called with the choice; null turns it off.
  final ValueChanged<T>? onChanged;

  /// Whether it fills the width it is given, its choices sharing it.
  final bool expanded;

  /// What a screen reader calls it.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final effects = theme.effects;
    final u = PixelGrid.of(context).unit;
    final band = effects.band;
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
      mouseCursor: const WidgetStateMouseCursor.resolveWith(pixelClickCursor),
      layoutBuilder: (context, items) => PixelPaint(
        painter: (canvas) =>
            canvas.well(colors: c, effects: effects, disabled: change == null),
        child: Padding(
          padding: EdgeInsets.all(2 * u),
          child: Row(
            mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
            children: [
              for (final item in items) expanded ? Expanded(child: item) : item,
            ],
          ),
        ),
      ),
      itemBuilder: (context, v, states) {
        final option = byValue[v]!;
        final on = states.contains(WidgetState.selected);
        final off = states.contains(WidgetState.disabled);
        final pressed = states.contains(WidgetState.pressed);
        final hovered = states.contains(WidgetState.hovered);
        final sink = on && pressed ? band : 0;
        final ink = off
            ? c.textFaint
            : (on ? c.fill.onFace : (hovered ? c.text : c.textMuted));
        return PixelFocusMark(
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
                  c.fill,
                  colors: c,
                  effects: effects,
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
                  label: option.label,
                  icon: option.icon,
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
  }) : _primary = false;

  /// The screen's main action, in the fill colour.
  const PixelSplitButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.icon,
    this.menuLabel,
  }) : _primary = true;

  final bool _primary;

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
      mouseCursor: const WidgetStateMouseCursor.resolveWith(pixelClickCursor),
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
          ramp: ramp,
          latched: !main && details.isOpen,
          minWidth: main ? 24 : 16,
          pad: main ? 7 : 2,
          child: (context, ink) => main
              ? _segmentWords(context, ink, label: label, icon: icon)
              : PixelIcon(
                  details.isOpen ? PixelIcons.collapse : PixelIcons.expand,
                  color: ramp != null && details.isOpen ? ramp.onFace : ink,
                ),
        );
      },
      itemBuilder: (context, action, states) => pixelMenuRow(
        context,
        label: action.labelWidget ?? Text(action.label),
        leading: action.leading,
        states: states,
      ),
      surfaceBuilder: (context, info, items) => pixelMenuSurface(
        context,
        info.animation,
        IntrinsicWidth(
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
  });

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
    return RawButton(
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      statesController: statesController,
      role: RawButtonRole.link,
      mouseCursor: const WidgetStateMouseCursor.resolveWith(pixelClickCursor),
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        final pressed = states.contains(WidgetState.pressed);
        final hovered = states.contains(WidgetState.hovered);
        final ink = off ? c.textFaint : c.linkText;
        return PixelFocusMark(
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
                canvas.rect(0, y, canvas.width, 1, ink);
              } else {
                canvas.dots(0, y, canvas.width, ink);
              }
            },
            child: Padding(
              padding: EdgeInsets.only(bottom: u),
              child: pixelLabel(label, style: theme.textTheme.body, color: ink),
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
  const PixelKbd(this.label, {super.key, this.semanticLabel});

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
    final u = PixelGrid.of(context).unit;
    final band = theme.effects.band;
    return Semantics(
      label: semanticLabel ?? label,
      child: ExcludeSemantics(
        child: PixelPaint(
          minSize: (12, 0),
          painter: (canvas) => canvas.key(
            c.key,
            colors: c,
            effects: theme.effects,
            corner: PixelCorners.small,
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(3 * u, u, 3 * u, (1 + band) * u),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: pixelLabel(
                Text(label),
                style: theme.textTheme.caption,
                color: c.key.onFace,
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
  });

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
    final overflow = overflowBuilder;
    final Widget line = overflow == null
        ? SingleChildScrollView(
            scrollDirection: direction,
            child: Flex(
              direction: direction,
              mainAxisSize: MainAxisSize.min,
              spacing: grid.art(2),
              children: children,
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
                corner: PixelCorners.medium,
                raised: false,
              ),
              child: Padding(padding: EdgeInsets.all(grid.art(3)), child: line),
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
