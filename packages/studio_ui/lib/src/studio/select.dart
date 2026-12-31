/// [StudioSelect], and the list of rows that every open list and menu uses.
library;

import 'dart:async' show scheduleMicrotask;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'lettering.dart';
import 'parts/control_light.dart';
import 'parts/field_frame.dart';
import 'parts/field_rows.dart';

import 'parts/list_keys.dart';
import 'parts/stepper_glyph.dart';
import 'surface.dart';
import 'theme.dart';

/// An option of a [StudioSelect].
@immutable
class StudioSelectItem<T> {
  /// An option for [value] with [label].
  const StudioSelectItem({
    required this.value,
    required this.label,
    this.enabled = true,
  });

  /// The value that choosing it gives.
  final T value;

  /// Its label.
  final String label;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A field that opens a list to choose one option from. The list opens at the
/// chosen option, which has a light.
///
/// The up and down arrow keys open it and move through it. Typing a letter goes
/// to the next option that begins with it, Enter or Space chooses and Escape
/// closes the list.
///
/// ```dart
/// StudioSelect<String>(labelText: 'Quality', value: q, items: const [StudioSelectItem(value: 'hi', label: 'High')], onChanged: (v) => setState(() => q = v))
/// ```
class StudioSelect<T> extends StatefulWidget {
  /// A select with [items], of which the one for [value] is chosen.
  const StudioSelect({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.label,
    this.hint,
    this.helper,
    this.error,
    this.focusNode,
    this.optionBuilder,
    this.style,
  });

  /// The options, in order.
  final List<StudioSelectItem<T>> items;

  /// The value of the chosen option; null when none is.
  final T? value;

  /// Called with the value the user chose; null disables it.
  final ValueChanged<T>? onChanged;

  /// The label above it.
  final String? labelText;

  /// Shown while nothing is chosen.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// A widget in place of [errorText].
  final Widget? error;

  /// Builds an option in place of its label, in the list and in the field. The
  /// label stays its name. A [Text] in it gets the row's text style.
  final Widget Function(BuildContext context, T value)? optionBuilder;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Its style, over [StudioComponentThemes.select].
  ///
  /// Also uses `motion`.
  final StudioStyle? style;

  @override
  State<StudioSelect<T>> createState() => _StudioSelectState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(StringProperty('label', labelText, defaultValue: null))
      ..add(IntProperty('items', items.length))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

class _StudioSelectState<T> extends State<StudioSelect<T>> {
  FocusNode? _ownFocus;

  FocusNode get _focus =>
      widget.focusNode ?? (_ownFocus ??= FocusNode(debugLabel: 'StudioSelect'));

  @override
  void dispose() {
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final StudioSelect(
      :items,
      :value,
      :onChanged,
      labelText: label,
      hintText: hint,
      helperText: helper,
      errorText: error,
      :style,
    ) = widget;
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final enabled = onChanged != null;
    // Its own error, or the field's round it.
    final invalid =
        error != null ||
        widget.error != null ||
        RawInputDecorator.isErrorOf(context);
    final chosen = items.where((i) => i.value == value).firstOrNull;
    // As tall as a text field: the control height, taller as the chosen line
    // grows with the reader's text size.
    final height = RawControlBox.grownHeight(
      context,
      RawStyleOf([
            style,
            theme.components.select,
          ], const {}).minimumSize?.height ??
          theme.controlHeight,
      theme.textTheme.body,
    );

    Widget window(RawOverlayAnchor? anchor) {
      final open = anchor?.isOpen ?? false;
      return RawButton(
        onPressed: anchor == null
            ? null
            : () {
                if (anchor.isOpen || _focus.hasPrimaryFocus) {
                  anchor.toggle();
                  return;
                }
                // Focus first, as a click does a native select, so the list
                // gives the keyboard back here when it closes.
                _focus.requestFocus();
                scheduleMicrotask(anchor.open);
              },
        onKeyEvent: anchor == null
            ? null
            : (node, event) {
                final arrow =
                    event.logicalKey == LogicalKeyboardKey.arrowDown ||
                    event.logicalKey == LogicalKeyboardKey.arrowUp;
                if (event is! KeyDownEvent || !arrow || anchor.isOpen) {
                  return KeyEventResult.ignored;
                }
                anchor.open();
                return KeyEventResult.handled;
              },
        focusNode: _focus,
        expanded: anchor?.isOpen,
        isError: invalid,
        // Named by its field, which reads the label on this node; a name of
        // its own would be read twice.
        semanticValue: chosen?.label,
        builder: (context, states, _) {
          final layered = RawStyleOf(
            [style, theme.components.select],
            {...states, if (invalid) WidgetState.error},
          );
          final words =
              layered.foregroundColor ??
              (!enabled
                  ? c.onDisplayMuted
                  : chosen == null
                  ? c.onDisplayMuted
                  : c.onDisplay);
          final face = layered.on(
            c.displayDecoration.copyWith(
              radius: theme.radiusKey,
              fill: enabled ? null : Color.lerp(c.display, c.panelLow, 0.4),
              // The window glows from inside as it opens or takes the
              // keyboard; half lit under a finger, faintly under a pointer.
              // In error the glow is the danger light's.
              recessGlow: invalid
                  ? c.danger.withValues(alpha: 0.85)
                  : states.contains(WidgetState.pressed) && !open
                  ? c.indicator.withValues(alpha: 0.45)
                  : states.contains(WidgetState.hovered) && enabled && !open
                  ? c.indicator.withValues(alpha: 0.22)
                  : c.indicator.withValues(alpha: 0),
              focus: states.contains(WidgetState.focused) || open
                  ? c.focusRing
                  : c.focusRing.withValues(alpha: 0),
            ),
          );
          return SizedBox(
            height: height,
            child: AnimatedStudioSurface(
              style: layered,
              states: states,
              decoration: face,
              motion: StudioTheme.of(context).motion.lamp,
              child: Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding:
                          layered.padding(Directionality.of(context)) ??
                          const EdgeInsetsDirectional.only(
                            start: StudioSpacing.medium + StudioSpacing.hair,
                          ),
                      child: RawCapCenter(
                        capHeightFactor: theme.capHeightFactor,
                        child: StudioSlotText(
                          chosen != null
                              ? widget.optionBuilder?.call(
                                      context,
                                      chosen.value,
                                    ) ??
                                    Text(chosen.label)
                              : studioTextOr(widget.hint, hint) ??
                                    const Text(''),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: layered.text(
                            theme.textTheme.body.copyWith(color: words),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: height,
                    child: Center(
                      child: StudioStepperGlyph(
                        color: !enabled
                            ? c.disabled
                            : open
                            ? c.litLegend
                            : c.onDisplayMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    }

    // The window is one node, its press and its words: the field merges a
    // lone control with its label.
    final Widget box = !enabled
        ? MergeSemantics(child: window(null))
        : RawPopover(
            motion: RawMotion.spring(
              dampingRatio: StudioTheme.of(context).motion.overlay.dampingRatio,
              stiffness: StudioTheme.of(context).motion.overlay.stiffness,
            ),
            arrowKeyNavigation: true,
            // The list names itself by its options; the field is heard by
            // its label once, on the field.
            placement: const RawPopoverPlacement(
              gap: StudioSpacing.tight,
              margin: StudioSpacing.small,
            ),
            anchorBuilder: (context, anchor) =>
                MergeSemantics(child: window(anchor)),
            overlayBuilder: (context, info) => FadeTransition(
              opacity: info.animation,
              child: StudioFieldRows(
                child: StudioMenuList<T>(
                  items: [
                    for (final i in items)
                      StudioMenuEntry(
                        value: i.value,
                        label:
                            widget.optionBuilder?.call(context, i.value) ??
                            Text(i.label),
                        enabled: i.enabled,
                      ),
                  ],
                  value: value,
                  rowHeight: height,
                  onChosen: (v) {
                    info.close();
                    onChanged(v);
                  },
                ),
              ),
            ),
          );
    return StudioFieldFrame(
      labelText: label,
      helperText: helper,
      errorText: error,
      label: widget.label,
      helper: widget.helper,
      error: widget.error,
      enabled: enabled,
      child: box,
    );
  }
}

/// A row of a [StudioMenuList].
@immutable
class StudioMenuEntry<T> {
  /// A row for [value] with [label].
  const StudioMenuEntry({
    required this.value,
    required this.label,
    this.semanticLabel,
    this.enabled = true,
    this.checked,
    this.icon,
    this.shortcut,
    this.isDestructiveAction = false,
  });

  /// The value that choosing it gives.
  final T value;

  /// Its label.
  final Widget label;

  /// The name for a screen reader and for finding it by typing; null uses the
  /// text of [label].
  final String? semanticLabel;

  /// Whether it can be chosen.
  final bool enabled;

  /// Whether it is the current choice, with a light of its own that is on or
  /// off. Null has none, or follows [StudioMenuList.value].
  final bool? checked;

  /// An icon before the label.
  final Widget? icon;

  /// The keyboard shortcut to show at the end, as `⌘ S`. The list doesn't
  /// listen for it.
  final String? shortcut;

  /// Whether it destroys something; its label is then in the danger colour.
  final bool isDestructiveAction;

  String? get _said => semanticLabel ?? studioPlainText(label);
}

/// The rows of an open select or menu, for a list of your own. The focus begins
/// at the row for [value], or at the first one.
///
/// ```dart
/// StudioMenuList<int>(items: const [StudioMenuEntry(value: 1, label: Text('One'))], value: 1, onChosen: print)
/// ```
class StudioMenuList<T> extends StatefulWidget {
  /// A list with [items], of which the one for [value] is chosen.
  const StudioMenuList({
    super.key,
    required this.items,
    required this.onChosen,
    this.value,
    this.rowHeight,
    this.showLamps = true,
    this.style,
  });

  /// Its style, over [StudioComponentThemes.menuRow].
  ///
  /// Doesn't use `depth`.
  final StudioStyle? style;

  /// The rows, in order.
  final List<StudioMenuEntry<T>> items;

  /// The value of the chosen row; null when none is.
  final T? value;

  /// The height of a row; null uses the theme's height for controls.
  final double? rowHeight;

  /// Called with the value of the row the user chose.
  final ValueChanged<T> onChosen;

  /// Whether each row has space for a light at its end, as in a select.
  final bool showLamps;

  @override
  State<StudioMenuList<T>> createState() => _StudioMenuListState<T>();
}

class _StudioMenuListState<T> extends State<StudioMenuList<T>> {
  late final List<FocusNode> _nodes = [
    for (final item in widget.items) FocusNode(debugLabel: item._said),
  ];

  bool _pointer = false;

  // The row the keys start on, from the list's first frame: the chosen one,
  // else the first that takes a press.
  late final int _first = () {
    final items = widget.items;
    final at = items.indexWhere((i) => i.enabled && i.value == widget.value);
    return at >= 0 ? at : items.indexWhere((i) => i.enabled);
  }();

  @override
  void initState() {
    super.initState();
    studioKeepInView(_nodes);
  }

  @override
  void dispose() {
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: widget.style,
    component: StudioTheme.of(context).components.menuRow,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final items = widget.items;
    final rowHeight = widget.rowHeight ?? theme.controlHeight;
    const inset = StudioMetrics.recessInset;
    return StudioListBezel(
      padding: EdgeInsets.zero,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: rowHeight * 6.5 + inset * 2),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(inset),
          child: StudioTypeAhead(
            labels: [for (final item in items) item._said ?? ''],
            nodes: [
              for (final (i, item) in items.indexed)
                item.enabled ? _nodes[i] : null,
            ],
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, item) in items.indexed)
                  MouseRegion(
                    // Not a finger's hover: the web sends one as a finger lifts, and no
                    // exit follows it.
                    onHover: item.enabled
                        ? (event) {
                            if (event.kind == PointerDeviceKind.touch) return;
                            if (!_nodes[i].hasPrimaryFocus) {
                              _nodes[i].requestFocus();
                            }
                            if (!_pointer) setState(() => _pointer = true);
                          }
                        : null,
                    child: _row(i, item, rowHeight),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(int i, StudioMenuEntry<T> item, double rowHeight) {
    final isValue = item.value == widget.value && widget.value != null;
    final isChosen = item.checked ?? isValue;
    return RawButton(
      onPressed: item.enabled ? () => widget.onChosen(item.value) : null,
      focusNode: _nodes[i],
      autofocus: i == _first,
      selected: isValue,
      semanticSelected: widget.showLamps ? isValue : null,
      checked: item.checked,
      semanticLabel: item._said,
      excludeSemantics: item.semanticLabel != null,
      // The pointer's row takes the focus, so the keys go on from it, and stays lit when the pointer leaves the
      // list: the row hears its own node, which a builder's context (above the key's focus) can't read.
      builder: (context, states, _) => ListenableBuilder(
        listenable: _nodes[i],
        builder: (context, _) => StudioMenuRow(
          label: item.label,
          icon: item.icon,
          trailing: item.shortcut == null ? null : Text(item.shortcut!),
          states: states,
          highlighted:
              states.contains(WidgetState.focused) ||
              (item.enabled && states.contains(WidgetState.hovered)) ||
              (_pointer && _nodes[i].hasPrimaryFocus),
          chosen: isChosen,
          showLamp: widget.showLamps || item.checked != null,
          isDestructiveAction: item.isDestructiveAction,
          height: rowHeight,
        ),
      ),
    );
  }
}

/// The surface that Studio's open lists stand on, with a metal edge and a
/// shadow, for a list of your own.
///
/// ```dart
/// StudioListBezel(child: Column(children: rows))
/// ```
class StudioListBezel extends StatelessWidget {
  /// A surface round [child].
  const StudioListBezel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(StudioMetrics.recessInset),
  });

  /// The list.
  final Widget child;

  /// The space round the list.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final c = StudioTheme.of(context).colors;
    final night = c.brightness == Brightness.dark;
    return DecoratedBox(
      decoration: RawBoxDecoration(
        borderRadius: BorderRadius.circular(
          StudioTheme.of(context).radiusBank + _bezelRim,
        ),
        boxShadow: [
          BoxShadow(
            color: c.shadow.withValues(alpha: night ? 0.55 : 0.22),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: CustomPaint(
        // In dark mode the rim is laid over the glass's edge, so the glass's
        // own contact shadow can't darken it; in light mode that shadow shades
        // the rim's lower edge, as it always has.
        painter: night
            ? null
            : _BezelRimPainter(c, StudioTheme.of(context).radiusBank),
        foregroundPainter: night
            ? _BezelRimPainter(
                c,
                StudioTheme.of(context).radiusBank,
                over: true,
              )
            : null,
        child: Padding(
          padding: const EdgeInsets.all(_bezelRim),
          child: StudioSurface(
            decoration: StudioDecoration(
              fill: c.display,
              fillLow: c.displayLow,
              depth: StudioDepth.level,
              radius: StudioTheme.of(context).radiusBank,
              foreground: c.onDisplay,
            ),
            child: RawClipRRect(
              borderRadius: BorderRadius.circular(
                StudioTheme.of(context).radiusBank,
              ),
              // The list lies on glass: a key on it stands with no socket.
              child: StudioGroundScope(
                ground: StudioGround.glass,
                child: Padding(padding: padding, child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// How wide the bezel's metal rim is.
const double _bezelRim = 2;

// The light the bezel's top edge catches in dark mode: brighter than the
// panels' faint edge, as bare aluminium catches more of the room's light than
// graphite does.
const Color _nightEdgeLight = Color(0x59FFFFFF);

// The bezel's metal rim, framing the glass, its top edge catching the light, so
// an open list stands apart from any glass under it. In light mode it is the
// bars' anodised tone, and the list's shadow on the pale panel parts it from
// what lies under it. In dark mode a field's glass is as black as the list's
// and no shadow reads on it, so the rim is the caps' brushed aluminium, lit
// from above: falling from the caps' tone to halfway to their lower tone, it
// stands clear of the glass on both sides of it, all round, and its top edge
// catches the room's light.
class _BezelRimPainter extends CustomPainter {
  _BezelRimPainter(this.colors, this.radius, {this.over = false});

  final StudioColors colors;

  // The glass's corners, the theme's bank.
  final double radius;

  // Whether the rim is laid over the glass's edge rather than under it.
  final bool over;

  @override
  void paint(Canvas canvas, Size size) {
    final night = colors.brightness == Brightness.dark;
    final outline = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius + _bezelRim),
    );
    final metal = Paint()
      ..shader = RawGradient.linear(
        Offset.zero,
        Offset(0, size.height),
        night
            ? [colors.cap, Color.lerp(colors.cap, colors.capLow, 0.5)!]
            : [colors.bar, colors.barLow],
      );
    if (over) {
      // Laid over the glass: only the ring round it.
      canvas.drawDRRect(outline, outline.deflate(_bezelRim), metal);
    } else {
      // Under the glass: the whole plate, the glass painting the middle.
      canvas.drawRRect(outline, metal);
    }
    // The top edge catches the light: the crescent between the outline and
    // the outline a pixel lower.
    canvas.save();
    canvas.clipRRect(RawClipRRect.outlineOf(outline));
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRRect(outline)
        ..addRRect(outline.shift(const Offset(0, 1))),
      Paint()..color = night ? _nightEdgeLight : colors.edgeLight,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BezelRimPainter old) =>
      old.colors != colors || old.over != over || old.radius != radius;
}

/// How a row in an open list looks in [states]. It only draws; the list has to
/// handle the focus and a press, as [StudioMenuList] does.
///
/// ```dart
/// StudioMenuRow(label: Text('High'), states: states, chosen: true, showLamp: true)
/// ```
class StudioMenuRow extends StatelessWidget {
  /// A row with [label].
  const StudioMenuRow({
    super.key,
    required this.label,
    this.states = const <WidgetState>{},
    this.highlighted,
    this.chosen,
    this.showLamp = false,
    this.icon,
    this.trailing,
    this.isDestructiveAction = false,
    this.height,
    this.style,
  });

  /// Its style, over [StudioComponentThemes.menuRow].
  ///
  /// Also uses `motion`.
  final StudioStyle? style;

  /// The label.
  final Widget label;

  /// Its states: focused, hovered, pressed, selected or disabled.
  final Set<WidgetState> states;

  /// Whether the label is lit; null does so with the focus or the pointer on
  /// it.
  final bool? highlighted;

  /// Whether it is the chosen row; null reads it from [states].
  final bool? chosen;

  /// Whether it has a light at its end, which is on when chosen.
  final bool showLamp;

  /// An icon before the label.
  final Widget? icon;

  /// A widget at the end, as a shortcut or a number.
  final Widget? trailing;

  /// Whether it destroys something; its label is then in the danger colour.
  final bool isDestructiveAction;

  /// The height; null uses the theme's height for controls.
  final double? height;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.menuRow,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final disabled = states.contains(WidgetState.disabled);
    final cue = highlighted == false || disabled
        ? 0.0
        : highlighted == true ||
              states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.focused)
        ? 0.72
        : 0.0;
    final pressed = states.contains(WidgetState.pressed);
    final isChosen = chosen ?? states.contains(WidgetState.selected);
    final words = disabled
        ? c.disabled
        : isDestructiveAction
        ? c.dangerLegend
        : Color.lerp(c.onDisplay, c.litLegend, cue)!;
    final slot = RawStyleOf([style, theme.components.menuRow], states).reliefOn(
      StudioDecoration(
        fill: Color.lerp(c.displayLow, c.shadow, 0.06)!,
        fillLow: Color.lerp(c.display, c.shadow, 0.03)!,
        depth: StudioDepth.sunk,
        radius: theme.radiusBank - StudioMetrics.recessInset,
        foreground: words,
        presence: pressed && !disabled ? 1 : 0,
      ),
    );
    return SizedBox(
      height: height ?? theme.controlHeight,
      child: AnimatedStudioSurface(
        decoration: slot,
        motion: StudioTheme.of(context).motion.lamp,
        // In the list of a field a row's words stand on the field's words;
        // the lamp at the end.
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            start: StudioFieldRows.insetOf(context),
            end: StudioSpacing.medium,
          ),
          child: Row(
            children: [
              if (icon != null) ...[
                IconTheme.merge(
                  data: IconThemeData(
                    size: StudioIconSizes.regular,
                    color: words,
                  ),
                  child: icon!,
                ),
                const SizedBox(width: StudioSpacing.medium),
              ],
              Expanded(
                child: RawCapCenter(
                  capHeightFactor: theme.capHeightFactor,
                  child: StudioSlotText(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.body.copyWith(
                      color: words,
                      fontWeight: isChosen ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: StudioSpacing.medium),
                DefaultTextStyle.merge(
                  style: theme.textTheme.secondary.copyWith(
                    color: disabled ? c.disabled : c.onDisplayMuted,
                  ),
                  child: trailing!,
                ),
              ],
              if (showLamp) ...[
                const SizedBox(width: StudioSpacing.medium),
                StudioControlLamp(on: isChosen && !disabled, states: states),
              ],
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
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(DiagnosticsProperty<bool>('chosen', chosen, defaultValue: null));
  }
}
