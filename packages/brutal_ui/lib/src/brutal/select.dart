/// [BrutalSelect], a field to choose one of several values.
library;

import 'dart:async' show scheduleMicrotask;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'shared/group_clip.dart';
import 'shared/pointer_rule.dart';
import 'shared/drop_mark.dart';
import 'shared/field_frame.dart';
import 'shared/keep_in_view.dart';
import 'shared/keyed_row.dart';
import 'shared/type_ahead.dart';
import 'shared/state_rule.dart';
import 'surface.dart';
import 'theme.dart';
import 'shared/on_ink.dart';
import 'shared/slot.dart';

/// A choice of a [BrutalSelect].
@immutable
class BrutalSelectItem<T> {
  /// A choice for [value] with a [label].
  const BrutalSelectItem({
    required this.value,
    required this.label,
    this.enabled = true,
  });

  /// The value.
  final T value;

  /// The label.
  final Widget label;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A field to choose one value from a list that opens below it.
///
/// Enter, Space, Up or Down opens the list, and typing goes to the choice that
/// starts with the letter. Escape closes it.
///
/// ```dart
/// BrutalSelect<String>(labelText: 'City', value: city, items: const [BrutalSelectItem(value: 'north', label: Text('North quarter')), BrutalSelectItem(value: 'harbour', label: Text('Harbour'))], onChanged: (value) => setState(() => city = value))
/// ```
class BrutalSelect<T> extends StatefulWidget {
  /// A field with the choices [items].
  const BrutalSelect({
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
    this.style,
  });

  /// The choices.
  final List<BrutalSelectItem<T>> items;

  /// The selected value; null shows [hintText].
  final T? value;

  /// Called with the chosen value; null disables the field.
  final ValueChanged<T>? onChanged;

  /// The label above the field.
  final String? labelText;

  /// The text while nothing is selected.
  final String? hintText;

  /// The help text below the field.
  final String? helperText;

  /// The error text below the field.
  final String? errorText;

  /// A label of your own, instead of [labelText].
  final Widget? label;

  /// A widget while nothing is selected, instead of [hintText].
  final Widget? hint;

  /// A help text of your own, instead of [helperText].
  final Widget? helper;

  /// An error of your own, instead of [errorText].
  final Widget? error;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// The style of the field, over [BrutalThemeData.textFieldStyle]. The list
  /// uses [BrutalThemeData.menuStyle].
  ///
  /// Uses `backgroundColor`, `sideColor`, `foregroundColor`, `padding`, the
  /// height of `minimumSize`, `textStyle` and `mouseCursor`.
  final BrutalStyle? style;

  @override
  State<BrutalSelect<T>> createState() => _BrutalSelectState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(IntProperty('items', items.length))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

class _BrutalSelectState<T> extends State<BrutalSelect<T>> {
  // The box's focus node when the app gives none, as a text field keeps
  // one: a press focuses the box, so the list gives the keyboard back here.
  FocusNode? _ownFocus;

  FocusNode get _focus =>
      widget.focusNode ?? (_ownFocus ??= FocusNode(debugLabel: 'BrutalSelect'));

  @override
  void dispose() {
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final BrutalSelect(
      :items,
      :value,
      :onChanged,
      :labelText,
      :hintText,
      :helperText,
      :errorText,
      :style,
    ) = widget;
    // Its own error, or that of a field round it.
    final wrong =
        errorText != null ||
        widget.error != null ||
        RawInputDecorator.isErrorOf(context);
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final enabled = onChanged != null;
    final chosen = items.where((i) => i.value == value).firstOrNull;
    final side =
        RawStyleOf([
          style,
          theme.textFieldStyle,
        ], const {}).minimumSize?.height ??
        theme.controlHeight;
    final height = brutalGrownHeight(context, side);
    // The box. Disabled (no [onChanged]) it opens nothing, so it is drawn
    // without the overlay and says nothing about opening.
    Widget face(RawOverlayAnchor? anchor) {
      final open = anchor?.isOpen ?? false;
      return RawSelectKeys(
        isOpen: open,
        onOpen: anchor?.open,
        child: RawButton(
          mouseCursor: brutalCursor([style, theme.textFieldStyle]),
          onPressed: anchor == null
              ? null
              : () {
                  final node = _focus;
                  if (anchor.isOpen || node.hasPrimaryFocus) {
                    anchor.toggle();
                    return;
                  }
                  // A press focuses the box first, as a click does a native
                  // select, and opens the list once the focus has landed: the
                  // list gives the keyboard back here when it closes.
                  node.requestFocus();
                  scheduleMicrotask(anchor.open);
                },
          focusNode: _focus,
          expanded: anchor?.isOpen,
          // Named by its field (ui_core's RawInputDecorator), with its help.
          semanticValue: brutalTextOf(chosen?.label),
          builder: (context, states, _) {
            final layered = RawStyleOf(
              [style, theme.textFieldStyle],
              {...states, if (wrong) WidgetState.error},
            );
            final rule =
                layered.ruleColor(c) ??
                (!enabled
                    ? c.disabled
                    : wrong
                    ? c.danger
                    : c.foreground);
            final ink =
                layered.foregroundColor ??
                (enabled ? c.foreground : c.disabled);
            final held = enabled && states.contains(WidgetState.pressed);
            return ConstrainedBox(
              constraints: layered.boxOf(
                BoxConstraints.tightFor(height: height),
              ),
              child: BrutalRuledSurface(
                states: states,
                motion: BrutalTheme.of(context).motion.color,
                decoration: layered.form(
                  BrutalSurfaceDecoration(
                    fill: layered.backgroundColor ?? c.surface,
                    border: rule,
                    foreground: ink,
                    // Focused and closed: open, the list says so and the
                    // keyboard is in it (a ring would stub out beside its top).
                    focus: states.contains(WidgetState.focused) && !open
                        ? (wrong
                              ? c.danger
                              : theme.focusColorOn(
                                  layered.backgroundColor ?? c.surface,
                                ))
                        : rule.withValues(alpha: 0),
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding:
                            layered.padding(Directionality.of(context)) ??
                            const EdgeInsets.symmetric(
                              horizontal: BrutalSpacing.medium,
                            ),
                        child: brutalSlot(
                          chosen?.label ?? widget.hint ?? Text(hintText ?? ''),
                          layered.text(
                            theme.textTheme.body.copyWith(
                              color: !enabled
                                  ? c.disabled
                                  : chosen == null
                                  ? c.textMuted
                                  : ink,
                            ),
                          ),
                          (w, s) => RawCapCenter(
                            capHeightFactor: BrutalTheme.of(context)
                                .capHeightFactor,
                            child: Text(
                              w,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: s,
                            ),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: theme.borderWidth,
                      child: ColoredBox(color: rule),
                    ),
                    // Held down, the chevron's cell turns over, as a cell does
                    // under a press.
                    SizedBox(
                      width: side - 2 * theme.borderWidth,
                      child: ColoredBox(
                        color: held ? rule : rule.withValues(alpha: 0),
                        child: Center(
                          child: BrutalDropMark(
                            open: open,
                            color: held
                                ? layered.backgroundColor ?? c.surface
                                : ink,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    }

    final Widget box = !enabled
        ? face(null)
        : RawPopover(
            motion: RawMotion.spring(
              dampingRatio: BrutalTheme.of(context)
                  .motion
                  .overlaySpring
                  .dampingRatio,
              stiffness: BrutalTheme.of(context).motion.overlaySpring.stiffness,
            ),
            arrowKeyNavigation: true,
            semanticLabel: labelText,
            placement: RawPopoverPlacement(
              gap: -theme.borderWidth,
              margin: BrutalSpacing.small,
            ),
            anchorBuilder: (context, anchor) => face(anchor),
            overlayBuilder: (context, info) => brutalOnPage(
              context,
              (context) => FadeTransition(
                opacity: info.animation,
                child: BrutalRowsIn(
                  shape:
                      RawStyleOf([
                        theme.menuStyle,
                      ], const {}).outlineIn(theme) ??
                      theme.shape,
                  rule: theme.borderWidth,
                  child: _SelectList<T>(
                    items: items,
                    value: value,
                    rowHeight: height,
                    onChosen: (v) {
                      info.close();
                      onChanged(v);
                    },
                  ),
                ),
              ),
            ),
          );
    return BrutalFieldFrame(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      label: widget.label,
      helper: widget.helper,
      error: widget.error,
      enabled: enabled,
      child: box,
    );
  }
}

class _SelectList<T> extends StatefulWidget {
  const _SelectList({
    required this.items,
    required this.value,
    required this.rowHeight,
    required this.onChosen,
  });

  final List<BrutalSelectItem<T>> items;
  final T? value;
  final double rowHeight;
  final ValueChanged<T> onChosen;

  @override
  State<_SelectList<T>> createState() => _SelectListState<T>();
}

class _SelectListState<T> extends State<_SelectList<T>> {
  late final List<FocusNode> _nodes = [
    for (final item in widget.items)
      FocusNode(debugLabel: brutalTextOf(item.label)),
  ];

  // Whether a pointer has moved over the list: from then on the keyboard's row
  // is lit even where the platform shows no focus after a touch.
  bool _pointer = false;

  // The keyboard's row changes without the platform showing it, after a touch.
  void _moved() {
    if (_pointer && mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    for (final node in _nodes) {
      node.addListener(_moved);
    }
    brutalKeepInView(_nodes);
  }

  @override
  void dispose() {
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    final value = widget.value;
    final rowHeight = widget.rowHeight;
    final onChosen = widget.onChosen;
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final panel = RawStyleOf([theme.menuStyle], const {});
    final ruleColor = panel.side?.color ?? panel.sideColor ?? theme.ruleColor;
    // The rule is drawn over the list, so the list itself is the field's
    // width from the field's edge; its rows stand inside the rule.
    return BrutalSurface(
      decoration: panel.form(
        BrutalSurfaceDecoration(
          fill: panel.backgroundColor ?? c.surface,
          border: ruleColor,
          foreground: c.foreground,
          shadow: theme.shadowColor,
          borderWidth: 0,
        ),
      ),
      child: brutalShapedClip(
        theme,
        shape: panel.outlineIn(theme),
        DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: brutalFrame(
            theme,
            ruleColor,
            theme.borderWidth,
            shape: panel.outlineIn(theme),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: rowHeight * 6.5),
            child: SingleChildScrollView(
              padding: EdgeInsets.all(theme.borderWidth),
              child: BrutalTypeAhead(
                labels: [
                  for (final item in items) brutalTextOf(item.label) ?? '',
                ],
                nodes: [
                  for (final (i, item) in items.indexed)
                    item.enabled ? _nodes[i] : null,
                ],
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, item) in items.indexed) ...[
                      if (i > 0)
                        SizedBox(
                          height: theme.borderWidth,
                          child: ColoredBox(color: ruleColor),
                        ),
                      MouseRegion(
                        // A move, not a row scrolled under a resting pointer,
                        // takes the keyboard to the pointer's row.
                        onHover: item.enabled
                            ? (e) {
                                // Not a finger's hover: the web sends one as a finger lifts, and no
                                // exit follows it.
                                if (e.kind == PointerDeviceKind.touch) return;
                                if (!_nodes[i].hasPrimaryFocus) {
                                  _nodes[i].requestFocus();
                                }
                                if (!_pointer) setState(() => _pointer = true);
                              }
                            : null,
                        child: RawButton(
                          onPressed: item.enabled
                              ? () => onChosen(item.value)
                              : null,
                          focusNode: _nodes[i],
                          // The chosen row takes the keyboard as the list
                          // opens, and the popover keeps it in view.
                          autofocus: item.enabled && item.value == value,
                          selected: item.value == value,
                          semanticSelected: item.value == value,
                          semanticLabel: brutalTextOf(item.label),
                          builder: (context, states, _) {
                            final row = RawStyleOf([theme.menuStyle], states);
                            // Ink is the chosen item, or the one pressed on the way
                            // to choosing it; where the pointer or the keyboard is,
                            // a line inside the row: never a second ink row.
                            final lit =
                                item.enabled &&
                                (item.value == value ||
                                    states.contains(WidgetState.pressed));
                            // The pointer moves the keyboard (above): one row
                            // is lit, the keyboard's, whether or not the
                            // platform shows focus after a touch.
                            final here =
                                states.contains(WidgetState.focused) ||
                                (_pointer && _nodes[i].hasPrimaryFocus);
                            final words =
                                row.foregroundColor ??
                                (!item.enabled
                                    ? c.disabled
                                    : row.backgroundColor != null
                                    ? c.onColor(row.backgroundColor!)
                                    : lit
                                    ? c.paper
                                    : c.foreground);
                            return SizedBox(
                              height: rowHeight - theme.borderWidth,
                              child: BrutalKeyedRow(
                                color: !here
                                    ? null
                                    : lit || row.backgroundColor != null
                                    ? words
                                    : c.foreground,
                                child: AnimatedBrutalSurface(
                                  motion: BrutalTheme.of(context).motion.color,
                                  decoration: row.formCell(
                                    context,
                                    BrutalSurfaceDecoration(
                                      fill:
                                          row.backgroundColor ??
                                          (lit
                                              ? c.foreground
                                              : c.foreground.withValues(
                                                  alpha: 0,
                                                )),
                                      border: c.foreground.withValues(alpha: 0),
                                      foreground: words,
                                      borderWidth: 0,
                                    ),
                                  ),
                                  child: Padding(
                                    padding:
                                        row.padding(
                                          Directionality.of(context),
                                        ) ??
                                        const EdgeInsets.symmetric(
                                          horizontal: BrutalSpacing.medium,
                                        ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: brutalSlot(
                                            item.label,
                                            row.text(
                                              theme.textTheme.body.copyWith(
                                                color: words,
                                                fontWeight: item.value == value
                                                    ? FontWeight.w700
                                                    : FontWeight.w400,
                                              ),
                                            ),
                                            (w, s) => RawCapCenter(
                                              capHeightFactor: BrutalTheme.of(
                                                context,
                                              ).capHeightFactor,
                                              child: Text(
                                                w,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: s,
                                              ),
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        if (item.value == value)
                                          SizedBox.square(
                                            dimension: 12,
                                            child: ColoredBox(color: words),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
