/// The select: a field's frame showing the chosen value and a `▾`, whose
/// press opens a menu of the choices, as wide as the field.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../primitives/field_cursor.dart';
import '../primitives/list_open.dart';
import '../primitives/menu_marks.dart';
import '../primitives/on_ink.dart';
import '../primitives/type_ahead.dart';
import '../primitives/field_frame.dart';
import '../primitives/control.dart';
import '../primitives/words.dart';
import '../style.dart';
import '../theme.dart';
import 'list_tile.dart';
import 'pane.dart';
import '../primitives/style_slots.dart';
import '../primitives/pointer.dart';

/// One choice in a [TermSelect]: its [value], the [label] shown, and an
/// optional dim [detail] beside it.
@immutable
class TermSelectItem<T> {
  /// A choice standing for [value].
  const TermSelectItem({
    required this.value,
    required this.label,
    this.child,
    this.detail,
    this.enabled = true,
  });

  /// What choosing it sets.
  final T value;

  /// Its text: what a screen reader hears, and what a typed letter jumps
  /// by.
  final String label;

  /// What it shows in place of [label]'s text, in the menu and in the
  /// field once chosen: an icon and text, say. Null: [label].
  final Widget? child;

  /// Dim text beside it: what it means, a count.
  final String? detail;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A select: the frame a [TermTextField] has, with the chosen [value]'s
/// label on its line and a `▾` at the end. A press, Return, Space or Down
/// opens a menu of [items] under it, exactly as wide as the field, the
/// chosen one in inverse video and the cursor on it. Up and Down move through
/// it, round from the last to the first, Home and End go to the ends, a
/// letter to the next item it starts; Return chooses, Escape closes it and
/// the keys are back on the field. The pointer over an item, and the keys
/// on one, mark it with the accent: its text, and a block at its start.
///
/// ```dart
/// TermSelect<String>(
///   labelText: 'environment',
///   value: environment,
///   items: const [
///     TermSelectItem(value: 'staging', label: 'staging'),
///     TermSelectItem(value: 'production', label: 'production'),
///   ],
///   onChanged: (value) => setState(() => environment = value),
/// )
/// ```
///
/// Reads [TermStyle]'s `edge` (the frame), `foreground` (the value) and
/// `textStyle`.
class TermSelect<T> extends StatefulWidget {
  /// A select over [items], in a three-line frame.
  const TermSelect({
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
    this.autofocus = false,
    this.style,
  }) : inline = false,
       labelCols = null;

  /// A select on one line, as a config file lays one out: the label, then
  /// the chosen value and its `▾` in brackets; the menu opens under the
  /// brackets, as wide as they are. [labelCols] gives the label a width in
  /// cells, as [TermTextField.inline] does.
  const TermSelect.inline({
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
    this.autofocus = false,
    this.style,
    this.labelCols,
  }) : inline = true;

  /// Whether it stands on one line ([TermSelect.inline]).
  final bool inline;

  /// On one line, the label's width in cells; null for the label's own.
  final int? labelCols;

  /// The choices.
  final List<TermSelectItem<T>> items;

  /// The chosen value, or null for none (the [hintText] shows).
  final T? value;

  /// Called with the value chosen; null disables the select.
  final ValueChanged<T>? onChanged;

  /// What the select is, cut into the frame's top line.
  final String? labelText;

  /// The dim text while nothing is chosen.
  final String? hintText;

  /// Help, cut into the bottom line.
  final String? helperText;

  /// What is wrong, in place of the help; null while it is fine.
  final String? errorText;

  /// The label as a widget, in place of [labelText]'s text (see
  /// [TermTextField.label]).
  final Widget? label;

  /// The hint as a widget, in place of [hintText], dim while nothing is
  /// chosen.
  final Widget? hint;

  /// The help as a widget, in place of [helperText].
  final Widget? helper;

  /// The error as a widget, in place of [errorText]: the field is in error
  /// while it is given.
  final Widget? error;

  /// {@macro term.focusNode}
  final FocusNode? focusNode;

  /// {@macro term.autofocus}
  final bool autofocus;

  /// Overrides, over the theme's [TermComponentThemes.select]: `edge` (the
  /// frame or the brackets), `foreground` (the value) and `textStyle` (its
  /// colour and weight). The menu's rows read [TermComponentThemes.menu].
  ///
  /// Reads only `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `mouseCursor`.
  final TermStyle? style;

  @override
  State<TermSelect<T>> createState() => _TermSelectState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(IntProperty('items', items.length))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('inline', value: inline, ifTrue: 'inline'))
      ..add(IntProperty('labelCols', labelCols, defaultValue: null))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

class _TermSelectState<T> extends State<TermSelect<T>> {
  FocusNode? _ownFocus;
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());
  final _menu = MenuController();

  @override
  void dispose() {
    _ownFocus?.dispose();
    super.dispose();
  }

  // Among the rows that can be chosen, the chosen one's place, or -1.
  int _chosenAt() => [
    for (final item in widget.items)
      if (item.enabled) item,
  ].indexWhere((item) => item.value == widget.value);

  @override
  Widget build(BuildContext context) {
    TermMenuMarks.watchInput();
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final cw = grid.cellWidth;
    final lh = grid.lineHeight;
    final enabled = widget.onChanged != null;
    final chosenAt = _chosenAt();
    // The row that takes the keys as the list mounts: the chosen one, else
    // the first that can be chosen.
    final wakeAt = chosenAt >= 0
        ? widget.items.indexWhere((i) => i.enabled && i.value == widget.value)
        : widget.items.indexWhere((i) => i.enabled);
    TermSelectItem<T>? chosen;
    for (final item in widget.items) {
      if (item.value == widget.value) chosen = item;
    }

    // The value at rest: its words' colour and weight.
    final rest = RawStyleOf(
      [widget.style, theme.components.select],
      {if (!enabled) WidgetState.disabled},
    );
    // What the field shows: the chosen value's words and the `▾`.
    // Under the keyboard's cursor its words are cut out of it.
    final value = Builder(
      builder: (context) => Row(
        children: [
          Expanded(
            child: termLabel(
              context,
              chosen == null
                  ? widget.hint ?? Text(widget.hintText ?? '')
                  : chosen.child ?? Text(chosen.label),
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: chosen == null
                  ? theme.dimStyle.copyWith(
                      color: TermFieldCursor.textColorOf(context, theme.dim),
                    )
                  : theme.textStyle
                        .merge(rest.textStyle)
                        .copyWith(
                          color: TermFieldCursor.textColorOf(
                            context,
                            enabled
                                ? rest.foregroundColor ?? theme.foreground
                                : theme.rule,
                          ),
                        ),
            ),
          ),
          SizedBox(width: cw),
          ExcludeSemantics(
            child: Text(
              context.termGlyphs.dropdown,
              style: theme.textStyle.copyWith(
                color: TermFieldCursor.textColorOf(
                  context,
                  enabled ? theme.accent : theme.rule,
                ),
              ),
            ),
          ),
        ],
      ),
    );

    // The field, its list open or not ([anchor] null: an off select, which
    // opens nothing and so hangs no list at all).
    Widget field(RawOverlayAnchor? anchor) => TermListOpen(
      open: anchor?.isOpen ?? false,
      child: RawInputDecorator(
        labelText: widget.labelText ?? termTextOf(widget.label),
        helperText: widget.helperText ?? termTextOf(widget.helper),
        errorText: widget.errorText ?? termTextOf(widget.error),
        isError: widget.error != null,
        enabled: enabled,
        focusNode: _focus,
        builder: (context, parts) {
          // The press, round the frame, or on one line round the brackets
          // alone: the label is the line's words.
          Widget press(Widget Function(Set<WidgetState> states) face) =>
              MergeSemantics(
                child: RawButton(
                  onPressed: termOpener(_focus, anchor),
                  focusNode: _focus,
                  autofocus: widget.autofocus,
                  // An off select opens nothing, so it says nothing of
                  // opening.
                  expanded: anchor?.isOpen,
                  isError: parts.isError,
                  semanticValue: chosen?.label,
                  shortcuts: const {
                    SingleActivator(LogicalKeyboardKey.arrowDown):
                        ActivateIntent(),
                  },
                  mouseCursor: termMouseCursor([
                    widget.style,
                    TermTheme.of(context).components.select,
                  ], enabled: enabled),
                  builder: (context, states, _) => face(states),
                ),
              );
          bool active(Set<WidgetState> states) =>
              states.contains(WidgetState.focused) || (anchor?.isOpen ?? false);
          if (widget.inline) {
            return TermFieldLine(
              parts: parts,
              active: false,
              style: RawStyleOf([
                widget.style,
                theme.components.select,
              ], const {}),
              labelCols: widget.labelCols,
              label: widget.label,
              helper: widget.helper,
              error: widget.error,
              control: (brackets) => press(
                (states) => brackets(
                  active(states),
                  RawStyleOf([
                        widget.style,
                        theme.components.select,
                      ], states).sideColor ??
                      ((termHovered(states) ||
                                  states.contains(WidgetState.pressed)) &&
                              !parts.isError
                          ? theme.accent
                          : null),
                ),
              ),
              child: parts.control,
            );
          }
          return press(
            (states) => TermStateSprings(
              pressed: states.contains(WidgetState.pressed),
              focused: states.contains(WidgetState.focused),
              builder: (context, press, focus) => TermFieldFrame(
                parts: parts,
                active: active(states),
                // Under the pointer or a finger the frame's line takes the
                // accent.
                edge:
                    RawStyleOf([
                      widget.style,
                      theme.components.select,
                    ], states).sideColor ??
                    ((termHovered(states) ||
                                states.contains(WidgetState.pressed)) &&
                            !parts.isError
                        ? theme.accent
                        : null),
                style: RawStyleOf([
                  widget.style,
                  theme.components.select,
                ], states),
                label: widget.label,
                helper: widget.helper,
                error: widget.error,
                // Held, the value line fills in as a key's face does, at
                // once under a finger: the line the list opens on.
                child: TermFieldCursor(
                  focus: math.max(press, focus),
                  child: parts.control,
                ),
              ),
            ),
          );
        },
        child: value,
      ),
    );

    if (!enabled) return field(null);
    return RawPopover(
      motion: RawMotion.spring(
        dampingRatio: context.termTheme.motion.reveal.dampingRatio,
        stiffness: context.termTheme.motion.reveal.stiffness,
      ),
      controller: _menu,
      arrowKeyNavigation: true,
      semanticLabel: widget.labelText ?? termTextOf(widget.label),
      placement: RawPopoverPlacement(
        gap: 0,
        margin: cw,
        preferredExtent: lh * 6,
      ),
      anchorBuilder: (context, anchor) => field(anchor),
      overlayBuilder: (context, info) => termOnPage(
        context,
        (context) => AnimatedBuilder(
          animation: info.animation,
          builder: (context, child) {
            // A spring only nears 1: within a hair of it, the menu is open.
            final v = info.animation.value;
            final t = v >= 0.995 ? 1.0 : v.clamp(0.0, 1.0);
            // On one line the menu starts under the brackets, not the label.
            final indent = widget.inline
                ? TermFieldLine.indentOf(
                    grid,
                    info.anchorRect.width,
                    widget.labelText ?? termTextOf(widget.label),
                    widget.labelCols,
                    hasLabel: widget.label != null,
                  )
                : 0.0;
            // As wide as the field's own box: a framed field's, all it is
            // given; an inline one's brackets, whole cells (the cells left
            // over past them stay empty under the list too).
            final w = info.anchorRect.width;
            final menu = Padding(
              padding: EdgeInsetsDirectional.only(start: indent),
              child: SizedBox(
                width: (indent > 0 ? grid.cols(grid.colsIn(w)) : w) - indent,
                child: child,
              ),
            );
            // Revealed from the field's side, the menu itself never moving:
            // as wide as it is from the first frame (widthFactor 1, so the
            // reveal never widens it to the screen), the same tree once open.
            return ClipRect(
              clipBehavior: t >= 1 ? Clip.none : Clip.hardEdge,
              child: Align(
                alignment: info.side == RawPopoverSide.above
                    ? AlignmentDirectional.bottomStart
                    : AlignmentDirectional.topStart,
                widthFactor: 1,
                heightFactor: t,
                child: menu,
              ),
            );
          },
          child: TermPane(
            raised: true,
            focused: true,
            // A cell inside the frame each side, as a menu's: the keys'
            // block and the chosen bar stand as far from the frame's sides
            // as from its top and bottom lines.
            padding: context.termGrid.cells(1),
            // The keys: the focus on the chosen one (it asks for it as it
            // mounts; with none chosen, the list's first) as the menu comes
            // up, a letter to the next it starts. Opened by the pointer, the
            // keys' block waits for a key: with nothing chosen, no row reads
            // current until then.
            child: TermTypeAhead(
              child: TermMenuMarks(
                quietFirst: chosenAt < 0,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (i, item) in widget.items.indexed)
                        TermListTile(
                          title: item.child ?? Text(item.label),
                          subtitle: item.detail == null
                              ? null
                              : Text(item.detail!),
                          selected: item.value == widget.value,
                          autofocus: i == wakeAt,
                          enabled: item.enabled,
                          option: true,
                          style: theme.components.menu,
                          onTap: item.enabled
                              ? () {
                                  info.close();
                                  widget.onChanged?.call(item.value);
                                }
                              : null,
                        ),
                    ],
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
