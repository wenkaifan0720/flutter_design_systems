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
    final grid = PixelGrid.of(context);
    final u = grid.unit;
    final look = PixelStyleOf(layers, states);
    final effects = look.relief(theme.relief);
    final band = look.band(effects.band);
    final state = pixelKeyState(states, latched: latched);
    final sink = pixelSink(state, band);
    final r = look.ramp(ramp ?? c.key);
    final ink = state == PixelKeyState.disabled
        ? c.textFaint
        : look.words(latched && ramp == null ? c.linkText : r.onFace);
    final room =
        look.artPadding(grid, Directionality.of(context)) ??
        pixelRoom(theme, (left: pad, top: 3, right: pad, bottom: 3));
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

/// A button in a [PixelButtonGroup].
///
/// {@category Buttons}
@immutable
class PixelButtonGroupItem {
  /// A button labelled [label].
  const PixelButtonGroupItem({
    required this.label,
    required this.onPressed,
    this.icon,
    this.statesController,
  });

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// The label. With [PixelButtonGroup.iconsOnly] it is the name for a screen
  /// reader.
  final String label;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// An icon before the label.
  final Widget? icon;
}

/// Buttons for actions that belong together, such as copy and paste, joined in
/// a row.
///
/// A row that is too wide scrolls.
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
  /// A row of buttons for [items].
  const PixelButtonGroup({
    super.key,
    required this.items,
    this.iconsOnly = false,
    this.semanticLabel,
    this.style,
  });

  /// Its style, over [PixelThemeData.buttonGroupStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `iconColor`, `sideColor`,
  /// `corners`, `padding`, `minimumSize`, `textStyle`, `depth`, `mouseCursor`
  /// and `slots`.
  final PixelStyle? style;

  /// The buttons, in order.
  final List<PixelButtonGroupItem> items;

  /// Whether buttons with an icon show only the icon.
  final bool iconsOnly;

  /// The name for a screen reader.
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

/// An option of a [PixelToggleGroup] or a [PixelSegmentedButton].
///
/// {@category Buttons}
@immutable
class PixelToggleOption<T> {
  /// The option [value], labelled [label].
  const PixelToggleOption({
    required this.value,
    required this.label,
    this.icon,
    this.enabled = true,
  });

  /// The value.
  final T value;

  /// The label. When only the icon is shown, it is the name for a screen
  /// reader.
  final String label;

  /// An icon before the label.
  final Widget? icon;

  /// Whether it can be chosen.
  final bool enabled;
}

/// Buttons joined in a row, each of which can be on or off, such as bold and
/// italic.
///
/// The Tab key reaches the group once; the arrow keys move inside it, and Space
/// turns a button on or off.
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
  /// A button for each of [options]; those in [selected] are on.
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

  /// Its style, over [PixelThemeData.toggleGroupStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `iconColor`, `sideColor`,
  /// `corners`, `padding`, `minimumSize`, `textStyle`, `depth`, `mouseCursor`
  /// and `slots`.
  final PixelStyle? style;

  /// The toggles, in order.
  final List<PixelToggleOption<T>> options;

  /// The values that are on.
  final Set<T> selected;

  /// Called with all the values that are on after a press; null disables it.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// Whether several can be on; false allows one.
  final bool multiSelectionEnabled;

  /// Whether all of them can be off.
  final bool emptySelectionAllowed;

  /// Whether options with an icon show only the icon.
  final bool iconsOnly;

  /// The name for a screen reader.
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

/// The old name of [PixelSegmentedButton].
///
/// `dart fix --apply` renames it.
///
/// {@category Buttons}
@Deprecated(
  'Use PixelSegmentedButton. This was deprecated in pixel_art_ui 5.0.0.',
)
typedef PixelSegmented<T> = PixelSegmentedButton<T>;

/// One option out of a few, side by side, such as day, week and month.
///
/// The arrow keys choose another one.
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
  /// The [options], with [value] chosen.
  const PixelSegmentedButton({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.expanded = false,
    this.semanticLabel,
    this.style,
  });

  /// Its style, over [PixelThemeData.segmentedStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `iconColor`, `sideColor`,
  /// `textStyle`, `depth`, `mouseCursor` and `slots`.
  final PixelStyle? style;

  /// The options, in order.
  final List<PixelToggleOption<T>> options;

  /// The chosen value.
  final T? value;

  /// Called with the value the user chose; null disables it.
  final ValueChanged<T>? onChanged;

  /// Whether it fills the width. The options are then equally wide, or as wide
  /// as their labels need.
  final bool expanded;

  /// The name for a screen reader.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final u = PixelGrid.of(context).unit;
    final layers = [style, theme.segmentedStyle];
    final chosenLook = PixelStyleOf(layers, const {WidgetState.selected});
    final effects = chosenLook.relief(theme.relief);
    final band = chosenLook.band(effects.band);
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
        final sink = on && pressed ? band : 0;
        final look = PixelStyleOf(layers, {
          for (final state in states)
            if (!on || state != WidgetState.hovered) state,
        });
        final ramp = on ? look.ramp(c.fill) : c.fill;
        final ink = off
            ? c.textFaint
            // A mouse lays nothing under a name; a press does.
            : look.words(on ? ramp.onFace : (pressed ? c.text : c.textMuted));
        // The well's row stands at least as high as a finger's or a
        // pointer's reach.
        return RawTapTargetPadding(
          minSize: Size(0, RawTapTargets.of(context).sizeOn().height),
          child: PixelFocusMark(
            shown: states.contains(WidgetState.focused),
            gap: on ? -3 : -2,
            color: on ? ink : null,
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
                              : PixelKeyState.rest),
                  );
                } else if (!off && pressed) {
                  canvas.ditherShape(
                    PixelShape.box(
                      canvas.width,
                      canvas.height,
                      PixelCorners.small,
                    ),
                    c.key.shade,
                    8,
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

/// An action in the menu of a [PixelSplitButton].
///
/// {@category Buttons}
typedef PixelSplitAction = RawSplitAction;

/// A button for the main action, joined to a small one that opens a menu with
/// others.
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
  /// A plain split button.
  const PixelSplitButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.icon,
    this.menuLabel,
    this.style,
  }) : _primary = false;

  /// A split button in the main colour, for the main action of a page.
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

  /// Its style, over [PixelThemeData.splitButtonStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `iconColor`, `sideColor`,
  /// `corners`, `padding`, `minimumSize`, `textStyle`, `depth`, `mouseCursor`
  /// and `slots`.
  final PixelStyle? style;

  /// The main action's label.
  final String label;

  /// Called when the button is pressed; null disables it, but not the menu.
  final VoidCallback? onPressed;

  /// The actions in the menu.
  final List<PixelSplitAction> actions;

  /// An icon before the label.
  final Widget? icon;

  /// The menu button's name for a screen reader.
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

/// A text that opens another page or a website.
///
/// ```dart
/// PixelLink(const Text('Forgot your password?'), onPressed: recover)
/// ```
///
/// {@category Buttons}
class PixelLink extends StatelessWidget {
  /// A link with the text [label].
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

  /// Its style, over [PixelThemeData.linkStyle].
  ///
  /// Uses only `foregroundColor`, `sideColor`, `textStyle` and `mouseCursor`.
  final PixelStyle? style;

  /// The text.
  final Widget label;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The name for a screen reader; the text when null.
  final String? semanticLabel;

  /// The states it shows; null creates a controller.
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

/// A key on the keyboard, such as Ctrl or Esc, beside a row of a menu or in a
/// help text.
///
/// ```dart
/// const Row(mainAxisSize: MainAxisSize.min, children: [PixelKbd('Ctrl'), PixelGapX(2), PixelKbd('K')])
/// ```
///
/// {@category Buttons}
class PixelKbd extends StatelessWidget {
  /// A key with [label].
  const PixelKbd(this.label, {super.key, this.semanticLabel, this.style});

  /// Its style, over [PixelThemeData.kbdStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `sideColor`, `corners`,
  /// `padding`, `minimumSize`, `textStyle`, `depth` and `slots`.
  final PixelStyle? style;

  /// What is on the key.
  final String label;

  /// The name for a screen reader; null uses [label].
  final String? semanticLabel;

  /// The keys of a Flutter shortcut, as the platform writes them: `⇧ ⌘ N` on a
  /// Mac, `Ctrl Shift N` elsewhere.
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
    final band = look.band(look.relief(theme.relief).band);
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
            effects: look.relief(theme.relief),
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

/// A dotted line between groups of buttons in a [PixelToolbar].
///
/// {@category Buttons}
class PixelToolbarDivider extends StatelessWidget {
  /// A line for a toolbar in [direction].
  const PixelToolbarDivider({super.key, this.direction = Axis.horizontal});

  /// The direction of the toolbar, not that of the line.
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

/// A group of buttons for one thing, such as the text of a document. Put
/// [PixelIconButton]s, [PixelButton]s, a [PixelToggleGroup] and
/// [PixelToolbarDivider]s in it.
///
/// The Tab key reaches the group once, and the arrow keys move inside it. From
/// a search field or a slider in it, Tab goes on to the next control. Buttons
/// that don't fit scroll, or go into the menu that [overflowBuilder] builds.
///
/// ```dart
/// PixelToolbar(semanticLabel: 'Formatting', children: [
///   PixelIconButton(icon: const PixelIcon(PixelIcons.edit), semanticLabel: 'Edit', onPressed: edit),
/// ])
/// ```
///
/// {@category Buttons}
class PixelToolbar extends StatelessWidget {
  /// A toolbar with [children].
  const PixelToolbar({
    super.key,
    required this.children,
    this.semanticLabel,
    this.direction = Axis.horizontal,
    this.overflowBuilder,
    this.framed = true,
    this.style,
  });

  /// Its style, over [PixelThemeData.toolbarStyle].
  ///
  /// Uses only `backgroundColor`, `sideColor`, `corners`, `padding` and
  /// `slots`.
  final PixelStyle? style;

  /// The buttons.
  final List<Widget> children;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether the buttons are in a row or in a column.
  final Axis direction;

  /// Builds a menu for the buttons that don't fit, given their indexes in
  /// [children]. When null, the toolbar scrolls.
  final RawToolbarOverflowBuilder? overflowBuilder;

  /// Whether it has a background and an outline.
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
                effects: look.relief(theme.relief),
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
