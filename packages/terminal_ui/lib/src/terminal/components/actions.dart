/// Actions beyond the one button: buttons side by side, toggles in one pair
/// of brackets, a button with a menu of the same action's variants, and a
/// link in running text.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../primitives/key_focus.dart';
import '../primitives/menu_marks.dart';
import '../primitives/type_ahead.dart';
import '../primitives/control.dart';
import '../primitives/menu.dart';
import '../style.dart';
import '../theme.dart';
import 'pane.dart';

/// Buttons on one line, a cell apart, as a program's toolbar prints them:
/// `[ rerun ] [ cancel ] [ logs ]`. Where the line is short they wrap.
///
/// ```dart
/// TermButtonGroup(
///   semanticLabel: 'run actions',
///   children: [
///     TermButton(label: 'rerun', onPressed: () {}),
///     TermButton(label: 'cancel', onPressed: () {}),
///   ],
/// )
/// ```
class TermButtonGroup extends StatelessWidget {
  /// [children] on one line.
  const TermButtonGroup({
    super.key,
    required this.children,
    this.semanticLabel,
  });

  /// The buttons.
  final List<Widget> children;

  /// What a screen reader calls the group.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final grid = context.termGrid;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: RawChipGroup(
        spacing: grid.cellWidth,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: children,
      ),
    );
  }
}

/// Toggles in one pair of brackets, `[ list │ tiles │ log ]`, each chosen
/// one in inverse video: one choice ([multiSelectionEnabled] false, a
/// segmented control) or each on its own (a toggle group).
///
/// One choice that is never empty is a group of radios: one Tab stop, on
/// the chosen one; all four arrows move and choose, round the ends and past
/// one turned off; Home and End choose the first and the last. Otherwise
/// the arrows move along it, and Space and Return press.
///
/// ```dart
/// TermToggleGroup<String>(
///   options: const ['list', 'tiles'],
///   selected: {view},
///   labelOf: (v) => v,
///   onSelectionChanged: (s) => setState(() => view = s.first),
/// )
/// ```
class TermToggleGroup<T> extends StatelessWidget {
  /// Toggles over [options].
  const TermToggleGroup({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelectionChanged,
    required this.labelOf,
    this.multiSelectionEnabled = false,
    this.emptySelectionAllowed = false,
    this.selectFollowsFocus = false,
    this.isEnabled,
    this.semanticLabel,
    this.style,
  });

  /// Overrides, over the theme's [TermThemeData.toggleGroupStyle]: `fill`
  /// (the chosen cells), `foreground` (the words) and `edge` (the
  /// brackets).
  final TermStyle? style;

  /// The choices, in order.
  final List<T> options;

  /// The chosen ones.
  final Set<T> selected;

  /// Called with the new choice; null disables the group.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// The words for an option.
  final String Function(T value) labelOf;

  /// Whether each toggles on its own.
  final bool multiSelectionEnabled;

  /// Whether the last chosen one may be pressed off.
  final bool emptySelectionAllowed;

  /// Whether the arrows choose as they move, in a group whose choice may
  /// be emptied. One choice that may not always chooses as they move.
  final bool selectFollowsFocus;

  /// Whether an option can be pressed; null: every one.
  final bool Function(T value)? isEnabled;

  /// What a screen reader calls the group.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final floor = grid.ceil(RawTapTargets.of(context).floorOn());
    final minimumSize = Size(grid.cols(3), floor.height);
    Widget face(BuildContext context, T value, Set<WidgetState> states) {
      final own = TermStyleOf([style, theme.toggleGroupStyle], states);
      return TermStateSprings(
        pressed: states.contains(WidgetState.pressed),
        focused: states.contains(WidgetState.focused),
        builder: (context, press, focus) => TermCellFace(
          label: labelOf(value),
          on: states.contains(WidgetState.selected),
          enabled: !states.contains(WidgetState.disabled),
          press: press,
          focus: focus,
          fill: own.fill,
          foreground: own.foreground,
        ),
      );
    }

    Widget layout(BuildContext context, List<Widget> items) => LayoutBuilder(
      builder: (context, constraints) {
        final edge = TermStyleOf([
          style,
          theme.toggleGroupStyle,
        ], const {}).edge;
        // The words measured as they are set, not counted in cells: a
        // script the face lacks (Arabic, say) falls back to another face
        // whose letters are not the grid's.
        final scaler = MediaQuery.textScalerOf(context);
        final direction = Directionality.of(context);
        double measure(String text) {
          final painter = TextPainter(
            text: TextSpan(text: text, style: theme.textStyle),
            textScaler: scaler,
            textDirection: direction,
            maxLines: 1,
          )..layout();
          final width = painter.width;
          painter.dispose();
          return width;
        }

        final labels = options.fold<double>(
          0,
          (sum, option) =>
              sum +
              math.max(grid.cols(3), measure(labelOf(option)) + grid.cols(2)),
        );
        final width =
            labels +
            grid.cols(2) +
            measure('│') * math.max(0, items.length - 1);
        if (width > constraints.maxWidth) {
          return Wrap(
            spacing: grid.cellWidth,
            children: [
              for (final item in items)
                TermBracketBand(edge: edge, child: item),
            ],
          );
        }
        return TermBracketBand(
          edge: edge,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (i, item) in items.indexed) ...[
                if (i > 0)
                  ExcludeSemantics(
                    child: Text(
                      '│',
                      style: theme.textStyle.copyWith(color: theme.rule),
                    ),
                  ),
                item,
              ],
            ],
          ),
        );
      },
    );

    if (!multiSelectionEnabled && !emptySelectionAllowed) {
      return _radios(context, minimumSize, face, layout);
    }
    return RawSegmentedButton<T>(
      options: options,
      selected: selected,
      onSelectionChanged: onSelectionChanged,
      multiSelectionEnabled: multiSelectionEnabled,
      emptySelectionAllowed: emptySelectionAllowed,
      selectFollowsFocus: selectFollowsFocus,
      isEnabled: isEnabled,
      labelOf: labelOf,
      semanticLabel: semanticLabel,
      minimumSize: minimumSize,
      itemBuilder: face,
      layoutBuilder: layout,
    );
  }

  bool _enabled(T value) =>
      onSelectionChanged != null && (isEnabled?.call(value) ?? true);

  // One choice that is never empty: Flutter's RadioGroup, each cell a
  // RawRadio.
  Widget _radios(
    BuildContext context,
    Size minimumSize,
    Widget Function(BuildContext, T, Set<WidgetState>) face,
    Widget Function(BuildContext, List<Widget>) layout,
  ) => _ToggleRadios<T>(
    group: this,
    minimumSize: minimumSize,
    face: face,
    layout: layout,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('selected', selected))
      ..add(
        FlagProperty(
          'multiSelectionEnabled',
          value: multiSelectionEnabled,
          ifTrue: 'multiple',
        ),
      );
  }
}

// A one-choice TermToggleGroup that is never empty: radios in Flutter's
// RadioGroup, with ui_core's keyboard fix inside it. Tab stops once, on the
// chosen cell; every arrow moves and chooses, round the ends and past a cell
// turned off, Left and Right swapped right to left; Home and End choose the
// first and the last that can be chosen.
class _ToggleRadios<T> extends StatefulWidget {
  const _ToggleRadios({
    required this.group,
    required this.minimumSize,
    required this.face,
    required this.layout,
  });

  final TermToggleGroup<T> group;
  final Size minimumSize;
  final Widget Function(BuildContext, T, Set<WidgetState>) face;
  final Widget Function(BuildContext, List<Widget>) layout;

  @override
  State<_ToggleRadios<T>> createState() => _ToggleRadiosState<T>();
}

class _ToggleRadiosState<T> extends State<_ToggleRadios<T>> {
  final _nodes = <T, FocusNode>{};

  // The cell under the pointer, in any highlight mode, as a pressable shows
  // it (RawRadio's own hover shows in the traditional mode only).
  T? _pointerOver;

  @override
  void initState() {
    super.initState();
    TermKeyFocus.addListener(_inputChanged);
  }

  @override
  void dispose() {
    TermKeyFocus.removeListener(_inputChanged);
    for (final node in _nodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  void _inputChanged() => setState(() {});

  T? get _chosen {
    final selected = widget.group.selected;
    return selected.isEmpty ? null : selected.first;
  }

  void _choose(T? value) {
    if (value != null && value != _chosen) {
      widget.group.onSelectionChanged?.call({value});
    }
  }

  // Home and End choose the first and the last that can be chosen.
  KeyEventResult _ends(FocusNode _, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (key != LogicalKeyboardKey.home && key != LogicalKeyboardKey.end) {
      return KeyEventResult.ignored;
    }
    final options = widget.group.options;
    final order = key == LogicalKeyboardKey.home ? options : options.reversed;
    for (final value in order) {
      if (!widget.group._enabled(value)) continue;
      _choose(value);
      _nodes[value]?.requestFocus();
      break;
    }
    return KeyEventResult.handled;
  }

  void _hover(T value, bool over) {
    if (over) {
      if (_pointerOver != value) setState(() => _pointerOver = value);
    } else if (_pointerOver == value) {
      setState(() => _pointerOver = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final group = widget.group;
    final options = group.options;
    for (final value in _nodes.keys.toSet().difference(options.toSet())) {
      _nodes.remove(value)!.dispose();
    }
    final minimumSize = widget.minimumSize;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: group.semanticLabel,
      child: RadioGroup<T>(
        groupValue: _chosen,
        onChanged: _choose,
        child: RawRadioGroupTraversal<T>(
          child: Focus(
            canRequestFocus: false,
            skipTraversal: true,
            includeSemantics: false,
            onKeyEvent: _ends,
            child: Builder(
              builder: (context) {
                final registry = RadioGroup.maybeOf<T>(context);
                return widget.layout(context, [
                  for (final value in options)
                    // One node a cell: RawRadio's (checked, one of a group,
                    // its focus and its tap) with the words.
                    MergeSemantics(
                      key: ObjectKey(value),
                      child: RawRadio<T>(
                        value: value,
                        mouseCursor: WidgetStateMouseCursor.clickable,
                        toggleable: false,
                        focusNode: _nodes[value] ??= FocusNode(),
                        autofocus: false,
                        groupRegistry: registry,
                        enabled: group._enabled(value),
                        builder: (context, radio) => Semantics(
                          label: group.labelOf(value),
                          child: ExcludeSemantics(
                            child: MouseRegion(
                              onEnter: (_) => _hover(value, true),
                              onExit: (_) => _hover(value, false),
                              // The whole cell, at least the floor, takes
                              // the press.
                              child: MetaData(
                                behavior: HitTestBehavior.opaque,
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    minWidth: minimumSize.width,
                                    minHeight: minimumSize.height,
                                  ),
                                  child: Center(
                                    widthFactor: 1,
                                    heightFactor: 1,
                                    child: widget.face(context, value, {
                                      // The cursor after a key only, as a
                                      // pressable's.
                                      for (final s in radio.states)
                                        if (s != WidgetState.focused ||
                                            TermKeyFocus.shown)
                                          s,
                                      if (_pointerOver == value &&
                                          group._enabled(value))
                                        WidgetState.hovered,
                                      if (radio.downPosition != null)
                                        WidgetState.pressed,
                                    }),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ]);
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// A button with a menu of the same action's other ways:
/// `[ deploy ][▾]`. The label runs [onPressed]; the arrow opens [actions]
/// under it, revealed in place.
///
/// ```dart
/// TermSplitButton(
///   label: 'deploy',
///   onPressed: deploy,
///   actions: [RawSplitAction(label: 'deploy without cache', onPressed: fresh)],
/// )
/// ```
class TermSplitButton extends StatelessWidget {
  /// A split button running [onPressed], its menu [actions].
  const TermSplitButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.filled = false,
    this.menuLabel,
    this.style,
  });

  /// Overrides for both halves, over the theme's
  /// [TermThemeData.splitButtonStyle]: `fill`, `foreground`, `edge` and
  /// `textStyle`, as a [TermButton] reads them. The menu's rows read
  /// [TermThemeData.menuStyle].
  final TermStyle? style;

  /// The main half's words.
  final String label;

  /// What the main half does; null disables it (the menu stays).
  final VoidCallback? onPressed;

  /// The menu's actions.
  final List<RawSplitAction> actions;

  /// Whether it is the screen's primary action, filled in the accent.
  final bool filled;

  /// What a screen reader calls the arrow.
  final String? menuLabel;

  @override
  Widget build(BuildContext context) {
    final grid = context.termGrid;
    final theme = TermTheme.of(context);
    final floor = grid.ceil(RawTapTargets.of(context).floorOn());
    // The arrow's half is at least the floor wide (a finger's five cells),
    // its brackets moved out to the target's edges so the face is the
    // target: `[  ▾  ]` under a finger, `[ ▾ ]` under a pointer.
    final arrowPad = math.max(1, grid.colsIn(floor.width) ~/ 2);
    TermMenuMarks.watchInput();
    return RawSplitButton(
      label: label,
      onPressed: onPressed,
      actions: actions,
      menuLabel: menuLabel,
      minimumSize: Size(grid.cols(3), floor.height),
      buttonBuilder: (context, details) {
        final RawSplitButtonDetails(:part, :states, isOpen: open) = details;
        final own = TermStyleOf([style, theme.splitButtonStyle], states);
        return TermStateSprings(
          pressed: states.contains(WidgetState.pressed) || open,
          focused: states.contains(WidgetState.focused),
          builder: (context, press, focus) => TermBracketFace(
            label: part == RawSplitPart.main ? label : '▾',
            padCols: part == RawSplitPart.main ? 2 : arrowPad,
            filled: filled,
            enabled: !states.contains(WidgetState.disabled),
            press: press,
            focus: focus,
            fill: own.fill,
            foreground: own.foreground,
            edge: own.edge,
            textStyle: own.textStyle,
          ),
        );
      },
      itemBuilder: (context, action, states) =>
          TermMenuRow(label: action.label, states: states),
      surfaceBuilder: (context, info, items) => TermMenuReveal(
        info: info,
        child: TermPane(
          raised: true,
          focused: true,
          // A cell inside the frame each side, so a lit row's bar stands
          // clear of the frame's sides as of its top and bottom lines.
          padding: const TermInset(),
          // A letter takes the keys to the next action it starts; one row
          // current, shown once the keys or the pointer move.
          child: TermTypeAhead(
            child: TermMenuMarks(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: items,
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
    properties
      ..add(StringProperty('label', label))
      ..add(IntProperty('actions', actions.length));
  }
}

/// A link in running text: its words underlined in the accent, a press in
/// inverse video of the words' ink, the keyboard's focus the cursor, a
/// block of the accent half a cell past the words each side. A screen
/// reader hears a link.
///
/// ```dart
/// TermLink(label: 'the docs', onPressed: () {})
/// ```
class TermLink extends StatelessWidget {
  /// A link saying [label].
  const TermLink({super.key, required this.label, this.onPressed, this.style});

  /// Overrides, over the theme's [TermThemeData.linkStyle]: `fill` (the
  /// block under focus and a press) and `foreground` (the words).
  final TermStyle? style;

  /// Its words.
  final String label;

  /// Where it goes; null disables it.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    return TermTapTarget(
      child: RawButton(
        onPressed: onPressed,
        link: true,
        button: false,
        semanticLabel: label,
        excludeSemantics: true,
        mouseCursor: onPressed == null
            ? SystemMouseCursors.basic
            : SystemMouseCursors.click,
        builder: (context, states, _) => TermStateSprings(
          pressed: states.contains(WidgetState.pressed),
          focused: states.contains(WidgetState.focused),
          builder: (context, press, focus) {
            final own = TermStyleOf([style, theme.linkStyle], states);
            final ink = onPressed == null
                ? theme.rule
                : own.foreground ?? theme.accent;
            final pressed = press > 0.5;
            // The press: the words in inverse video of their ink. The
            // cursor: a block of the accent reaching half a cell past them
            // each side, into the spaces round a link in running text, so
            // the two never read as one.
            final words = pressed
                ? theme.background
                : termCursorInk(theme, ink, focus);
            return TermCursorSpan(
              focus: pressed ? 0 : focus,
              child: ColoredBox(
                color: pressed ? own.fill ?? ink : const Color(0x00000000),
                child: Text(
                  label,
                  style: theme.textStyle.copyWith(
                    color: words,
                    decoration: TextDecoration.underline,
                    decorationColor: words,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      );
  }
}
