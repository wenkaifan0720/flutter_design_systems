/// Buttons in a row, toggles, a button with a menu, and a link.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../primitives/words.dart';
import '../primitives/menu_marks.dart';
import '../primitives/type_ahead.dart';
import '../primitives/control.dart';
import '../primitives/menu.dart';
import '../primitives/style_slots.dart';
import '../primitives/pointer.dart';
import '../style.dart';
import '../theme.dart';
import 'pane.dart';

/// Buttons side by side, which wrap where they don't fit.
///
/// ```dart
/// TermButtonGroup(
///   semanticLabel: 'run actions',
///   children: [
///     TermButton(label: Text('rerun'), onPressed: () {}),
///     TermButton(label: Text('cancel'), onPressed: () {}),
///   ],
/// )
/// ```
class TermButtonGroup extends StatelessWidget {
  /// A row of [children].
  const TermButtonGroup({
    super.key,
    required this.children,
    this.semanticLabel,
    this.style,
  });

  /// The buttons.
  final List<Widget> children;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [TermComponentThemes.buttonGroup]. There is no frame until
  /// you give one.
  ///
  /// Uses only `backgroundColor`, `side`, `shape`, `borderRadius`, `corners`
  /// and `padding`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final direction = Directionality.of(context);
    final own = RawStyleOf([style, theme.components.buttonGroup], const {});
    final outline = termOutlineOf(own);
    final side = termSideGiven(own);
    final fill = own.backgroundColor;
    final framed = outline != null || side != null || fill != null;
    final room =
        own.padding(direction) ??
        (framed ? EdgeInsets.all(grid.cellWidth / 2) : EdgeInsets.zero);
    Widget group = TermNest(
      outline: outline,
      inset: math.min(
        math.min(room.left, room.right),
        math.min(room.top, room.bottom),
      ),
      controls: true,
      child: RawChipGroup(
        spacing: grid.cellWidth,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: children,
      ),
    );
    if (room != EdgeInsets.zero) group = Padding(padding: room, child: group);
    if (framed) {
      group = termBackgroundAs(
        outline,
        side,
        fill ?? const Color(0x00000000),
        group,
      );
    }
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: group,
    );
  }
}

/// A row of controls that belong together, such as those that format a text.
///
/// For the keyboard it is one stop: the arrow keys move between the controls.
/// From a search field or a slider in it, Tab goes on to the next control.
///
/// ```dart
/// TermToolbar(semanticLabel: 'formatting', children: [TermIconButton(glyph: Text('B'), semanticLabel: 'bold', selected: bold, onPressed: toggleBold)])
/// ```
class TermToolbar extends StatelessWidget {
  /// A row of [children].
  const TermToolbar({
    super.key,
    required this.children,
    this.semanticLabel,
    this.direction = Axis.horizontal,
    this.overflowBuilder,
  });

  /// The controls, such as [TermIconButton]s.
  final List<Widget> children;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether they are side by side or below each other.
  final Axis direction;

  /// Builds a button for the controls that don't fit, by their indexes in
  /// [children]; null makes the row scroll.
  final RawToolbarOverflowBuilder? overflowBuilder;

  @override
  Widget build(BuildContext context) {
    final grid = context.termGrid;
    final overflow = overflowBuilder;
    return RawToolbar(
      orientation: direction,
      semanticLabel: semanticLabel,
      child: overflow == null
          // No scrollbar: half a line high, it would lie over the controls.
          ? ScrollConfiguration(
              behavior: ScrollConfiguration.of(context)
                  .copyWith(scrollbars: false),
              child: SingleChildScrollView(
                scrollDirection: direction,
                child: Flex(
                  direction: direction,
                  mainAxisSize: MainAxisSize.min,
                  spacing: grid.cellWidth,
                  children: children,
                ),
              ),
            )
          : RawToolbarOverflow(
              direction: direction,
              spacing: grid.cellWidth,
              overflowBuilder: overflow,
              children: children,
            ),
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
      )
      ..add(
        ObjectFlagProperty<RawToolbarOverflowBuilder>.has(
          'overflowBuilder',
          overflowBuilder,
        ),
      );
  }
}

/// A few options in one pair of brackets, to choose one or, with
/// [multiSelectionEnabled], several.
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
  /// A choice from [options].
  const TermToggleGroup({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelectionChanged,
    required this.labelOf,
    this.labelBuilder,
    this.multiSelectionEnabled = false,
    this.emptySelectionAllowed = false,
    this.isEnabled,
    this.semanticLabel,
    this.style,
  });

  /// Its style, over [TermComponentThemes.toggleGroup]. `backgroundColor` is
  /// that of the chosen options, `sideColor` that of the brackets.
  ///
  /// Also uses `iconSize` and `tapTargetSize`.
  final TermStyle? style;

  /// The options.
  final List<T> options;

  /// The chosen options.
  final Set<T> selected;

  /// Called with the new choice; null disables them.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// The label of an option; a screen reader reads it too.
  final String Function(T value) labelOf;

  /// Builds what is shown for an option in place of its label, such as an icon.
  final Widget Function(T value)? labelBuilder;

  /// Whether several can be chosen.
  final bool multiSelectionEnabled;

  /// Whether pressing the only chosen one clears it.
  final bool emptySelectionAllowed;

  /// Whether an option can be chosen; null allows all.
  final bool Function(T value)? isEnabled;

  /// The name for a screen reader.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final floor = termMinTapTargetSize(context);
    final asked = RawStyleOf([
      style,
      theme.components.toggleGroup,
    ], const {}).tapTargetSize;
    final minimumSize = Size(
      math.max(grid.cols(3), asked?.width ?? 0),
      math.max(floor.height, asked?.height ?? 0),
    );
    Widget face(BuildContext context, T value, Set<WidgetState> states) {
      final own = RawStyleOf([style, theme.components.toggleGroup], states);
      return TermStateSprings(
        pressed: states.contains(WidgetState.pressed),
        focused: states.contains(WidgetState.focused),
        builder: (context, press, focus) => TermCellLabel(
          label: labelBuilder?.call(value) ?? Text(labelOf(value)),
          on: states.contains(WidgetState.selected),
          enabled: !states.contains(WidgetState.disabled),
          press: press,
          focus: focus,
          fill: own.backgroundColor,
          // Under the pointer the words of a choice not made take the accent.
          foreground:
              own.foregroundColor ??
              (termHovered(states) && !states.contains(WidgetState.selected)
                  ? theme.accent
                  : null),
          style: own,
        ),
      );
    }

    Widget layout(BuildContext context, List<Widget> items) => LayoutBuilder(
      builder: (context, constraints) {
        final group = RawStyleOf([
          style,
          theme.components.toggleGroup,
        ], const {});
        final edge = group.sideColor;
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
        // A rule between two choices is one cell.
        final width =
            labels +
            grid.cols(2) +
            grid.cellWidth * math.max(0, items.length - 1);
        if (width > constraints.maxWidth) {
          return Wrap(
            spacing: grid.cellWidth,
            children: [
              for (final item in items)
                TermBracketBand(edge: edge, style: group, child: item),
            ],
          );
        }
        return TermBracketBand(
          edge: edge,
          style: group,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (i, item) in items.indexed) ...[
                // One cell of the grid, wherever the platform measures
                // the glyph: Linux sets the face's advance a hair wider
                // (9.00006 px at 15 px), which put the strip a hair off its
                // cells and drew it unmirrored right to left.
                if (i > 0)
                  ExcludeSemantics(
                    child: SizedBox(
                      width: grid.cellWidth,
                      child: Text(
                        '│',
                        style: theme.textStyle.copyWith(color: theme.rule),
                        softWrap: false,
                        overflow: TextOverflow.visible,
                      ),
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
      mouseCursor: termStateCursor([
        style,
        TermTheme.of(context).components.toggleGroup,
      ]),
      options: options,
      selected: selected,
      onSelectionChanged: onSelectionChanged,
      multiSelectionEnabled: multiSelectionEnabled,
      emptySelectionAllowed: emptySelectionAllowed,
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

  // Whether the focused cell shows its focus: after a key, not after a press.
  late final RawFocusShown _focusShown = RawFocusShown((_) {
    if (mounted) setState(() {});
  });

  @override
  void dispose() {
    _focusShown.dispose();
    for (final node in _nodes.values) {
      node.dispose();
    }
    super.dispose();
  }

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
            onFocusChange: _focusShown.onFocusChange,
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
                        mouseCursor: termMouseCursorByState([
                          widget.group.style,
                          TermTheme.of(context).components.toggleGroup,
                        ]),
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
                                            _focusShown.value)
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

/// A button for one action, with a menu of similar ones beside it.
///
/// ```dart
/// TermSplitButton(
///   label: Text('deploy'),
///   onPressed: deploy,
///   actions: [RawSplitAction(label: 'deploy without cache', onPressed: fresh)],
/// )
/// ```
class TermSplitButton extends StatelessWidget {
  /// A button that calls [onPressed], with [actions] in its menu.
  const TermSplitButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.filled = false,
    this.menuLabel,
    this.style,
  });

  /// Its style, over [TermComponentThemes.splitButton]. The rows of the menu
  /// take [TermComponentThemes.menu].
  ///
  /// Also uses `iconSize` and `tapTargetSize`.
  final TermStyle? style;

  /// Its label.
  final Widget label;

  /// Called when the button is pressed; null disables it, but not its menu.
  final VoidCallback? onPressed;

  /// The actions in the menu.
  final List<RawSplitAction> actions;

  /// Whether it is filled, as [TermButton.filled] is.
  final bool filled;

  /// The name of the menu button for a screen reader.
  final String? menuLabel;

  @override
  Widget build(BuildContext context) {
    final grid = context.termGrid;
    final theme = TermTheme.of(context);
    final floor = termMinTapTargetSize(context);
    // The arrow's half is at least the floor wide (a finger's five cells),
    // its brackets moved out to the target's edges so the face is the
    // target: `[  ▾  ]` under a finger, `[ ▾ ]` under a pointer.
    final arrowPad = math.max(1, grid.colsIn(floor.width) ~/ 2);
    final asked = RawStyleOf([
      style,
      theme.components.splitButton,
    ], const {}).tapTargetSize;
    TermMenuMarks.watchInput();
    return RawSplitButton(
      label: termTextOf(label) ?? '',
      onPressed: onPressed,
      actions: actions,
      menuLabel: menuLabel,
      // The label takes what room the arrow leaves, shortening with an
      // ellipsis in place of running past a narrow screen.
      layoutBuilder: (context, main, toggle) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: main),
          toggle,
        ],
      ),
      minimumSize: Size(
        math.max(grid.cols(3), asked?.width ?? 0),
        math.max(floor.height, asked?.height ?? 0),
      ),
      buttonBuilder: (context, details) {
        final RawSplitButtonDetails(:part, :states, isOpen: open) = details;
        final own = RawStyleOf([style, theme.components.splitButton], states);
        return termCursorOver(
          [style, theme.components.splitButton],
          states,
          TermStateSprings(
            pressed: states.contains(WidgetState.pressed) || open,
            focused: states.contains(WidgetState.focused),
            builder: (context, press, focus) => TermBracketLabel(
              label: part == RawSplitPart.main
                  ? label
                  : Text(context.termGlyphs.dropdown),
              padCols: part == RawSplitPart.main ? 2 : arrowPad,
              filled: filled,
              enabled: !states.contains(WidgetState.disabled),
              press: press,
              focus: focus,
              fill: own.backgroundColor,
              foreground: own.foregroundColor,
              // Under the pointer its brackets take the accent, as a
              // button's do.
              edge:
                  own.sideColor ??
                  (termHovered(states) && !filled ? theme.accent : null),
              textStyle: own.textStyle,
              style: own,
            ),
          ),
        );
      },
      itemBuilder: (context, action, states) =>
          TermMenuRow(label: Text(action.label), states: states),
      surfaceBuilder: (context, info, items) => TermMenuReveal(
        info: info,
        child: TermPane(
          raised: true,
          focused: true,
          // A cell inside the frame each side, so a lit row's bar stands
          // clear of the frame's sides as of its top and bottom lines.
          padding: context.termGrid.cells(1),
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
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(IntProperty('actions', actions.length));
  }
}

/// A link in a text.
///
/// ```dart
/// TermLink(label: Text('the docs'), onPressed: () {})
/// ```
class TermLink extends StatelessWidget {
  /// A link that says [label].
  const TermLink({super.key, required this.label, this.onPressed, this.style});

  /// Its style, over [TermComponentThemes.link]. `backgroundColor` is that of a
  /// press and of the focus.
  ///
  /// Doesn't use `sideColor`. Also uses `iconSize` and `tapTargetSize`.
  final TermStyle? style;

  /// Its text.
  final Widget label;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final link = RawButton(
      onPressed: onPressed,
      role: RawButtonRole.link,
      semanticLabel: termTextOf(label),
      excludeSemantics: true,
      mouseCursor: termMouseCursor([
        style,
        TermTheme.of(context).components.link,
      ], enabled: onPressed != null),
      builder: (context, states, _) => TermStateSprings(
        pressed: states.contains(WidgetState.pressed),
        focused: states.contains(WidgetState.focused),
        builder: (context, press, focus) {
          final own = RawStyleOf([style, theme.components.link], states);
          // A link's words are the accent's already: under the pointer
          // they take the text's own colour, the underline kept.
          final ink = onPressed == null
              ? theme.rule
              : own.foregroundColor ??
                    termHoverTextColor(
                      theme,
                      theme.accent,
                      states,
                      to: theme.foreground,
                    );
          final pressed = press > 0.5;
          // The press: the words in inverse video of their ink. The
          // cursor: a block of the accent reaching half a cell past them
          // each side, into the spaces round a link in running text, so
          // the two never read as one.
          final words = pressed
              ? theme.background
              : termCursorTextColor(theme, ink, focus);
          // An outline round the words: a cell of room inside it, unless
          // the app gives its own.
          final padding =
              own.padding(Directionality.of(context)) ??
              (termOutlined(own)
                  ? EdgeInsets.symmetric(horizontal: context.termGrid.cellWidth)
                  : null);
          final words0 = termLabel(
            context,
            label,
            style: theme.textStyle
                .merge(own.textStyle)
                .copyWith(
                  color: words,
                  decoration: TextDecoration.underline,
                  decorationColor: words,
                ),
            iconSize: own.iconSize,
          );
          return TermCursorSpan(
            focus: pressed ? 0 : focus,
            child: termBackground(
              own,
              pressed ? own.backgroundColor ?? ink : const Color(0x00000000),
              termSized(
                own,
                padding == null
                    ? words0
                    : Padding(padding: padding, child: words0),
                alignment: AlignmentDirectional.center,
              ),
            ),
          );
        },
      ),
    );
    // Set in a sentence (a WidgetSpan of a paragraph), it is a run of its
    // words: the sentence scales it with the reader's text size, and it stands
    // no taller than the line, where a touch target would open a gap.
    final inSentence =
        context.findAncestorRenderObjectOfType<RenderParagraph>() != null;
    if (inSentence) return MediaQuery.withNoTextScaling(child: link);
    return TermTapTarget(
      size: RawStyleOf([style, theme.components.link], const {}).tapTargetSize,
      child: link,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      );
  }
}
