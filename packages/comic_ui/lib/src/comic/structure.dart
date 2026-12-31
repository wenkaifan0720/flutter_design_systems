// Comic's menu bar, command palette, data table, scroll area, resizable split, reorderable list, swipe actions, pull
// to refresh and tree. ui_core provides the behaviour; each part here draws Comic's border, a caption fill for the
// highlighted item and a focus ring for the keyboard.
import 'package:flutter/foundation.dart';

import 'dart:math' as math;

import 'package:ui_core/ui_core.dart';
import 'package:flutter/widgets.dart';

import 'component_themes.dart';

import 'controls.dart';
import 'parts/lettering.dart' show comicDisplayFor;
import 'parts/swipe_rule.dart';
import 'layout.dart';
import 'localizations.dart';
import 'moves.dart';
import 'parts/pop.dart';
import 'parts/reach.dart' show ComicRingInClip;
import 'parts/row_frame.dart'
    show ComicListPosition, ComicRowFrame, ComicRowReach;
import 'frames.dart' show comicPanelInset;
import 'press.dart';
import 'raised.dart';
import 'rows.dart';
import 'styled.dart';
import 'tell.dart';
import 'theme.dart';
import 'knobs.dart' show ComicSpace;
import 'parts/cap_label.dart';
import 'parts/content.dart' show comicText;
import 'parts/style_guard.dart';
import 'parts/menu_rows.dart';
import 'action_rows.dart' show comicRaisedSurface;
import 'inputs.dart' show ComicBareEditor;
import 'parts/corners.dart';
import 'parts/glyph_box.dart' show ComicGlyphBox;
import 'parts/glyph.dart';

bool _lit(Set<WidgetState> states) =>
    !states.contains(WidgetState.disabled) &&
    (states.contains(WidgetState.focused) ||
        states.contains(WidgetState.pressed) ||
        states.contains(WidgetState.selected));

const Set<WidgetState> _none = {};
const Set<WidgetState> _focused = {WidgetState.focused};

/// A row of menus for a desktop window.
///
/// The arrow keys move along the bar and through the open menu. An icon goes
/// into an entry's `leading`.
///
/// ```dart
/// ComicMenuBar(menus: [RawMenuEntry(label: 'File', children: [RawMenuEntry(label: 'New', shortcut: ComicKbd.labelOf(context, const SingleActivator(LogicalKeyboardKey.keyN, control: true)))])])
/// ```
class ComicMenuBar extends StatelessWidget {
  /// A menu bar with [menus].
  const ComicMenuBar({
    super.key,
    this.style,
    required this.menus,
    this.semanticLabel,
  });

  /// Its style, over [ComicComponentThemes.menuStyle].
  ///
  /// Doesn't use `foregroundColor`. Also uses `iconSize`.
  final ComicStyle? style;

  /// The menus, in order.
  final List<RawMenuEntry> menus;

  /// The name for a screen reader.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final look = comicStyleOf([style, t.components.menuStyle], _none);
    final rim = comicBorderSide(t, look, c.darkModeLine, 3);
    final shape = (comicPartShape(
      t,
      look,
      RawCorner.medium,
    )).copyWith(side: rim);
    final itemShape = comicInsetShape(
      comicPartShape(t, look, RawCorner.medium),
      rim.width + 4,
    );
    return comicSized(
      look,
      RawMenuBar(
        menus: menus,
        semanticLabel:
            semanticLabel ?? RawWidgetsLocalizations.of(context).menuBarLabel,
        barBuilder: (context, items) => DecoratedBox(
          decoration: ShapeDecoration(
            color: look.backgroundColor ?? c.card,
            shape: shape,
          ),
          child: Padding(
            padding:
                (look.padding(Directionality.of(context)) ??
                        EdgeInsets.all(rim.width + 4))
                    .add(shape.dimensions),
            // No scrollbar over the menus, as over a strip of tabs.
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context)
                  .copyWith(scrollbars: false),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final (i, item) in items.indexed) ...[
                      if (i > 0) const SizedBox(width: ComicSpace.fine),
                      item,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        itemBuilder: (context, entry, level, states) {
          if (level == RawMenuLevel.menu) {
            return comicMenuEntryRow(
              entry,
              menus,
              states,
              iconOf: (entry) => _glyphOf(entry.data),
              arrowSize: look.iconSize,
            );
          }
          final lit = _lit(states), off = states.contains(WidgetState.disabled);
          final ink = lit
              ? c.onCaption
              : off
              ? c.textSecondary
              : c.text;
          return ConstrainedBox(
            constraints: BoxConstraints(minHeight: comicTargetOf(context)),
            // A menu's name under the pointer takes the pointer's tint, as a button does; lit, it is the open
            // one or the keys'.
            child: ComicHighlight(
              states: {
                if (!off && !lit && states.contains(WidgetState.hovered))
                  WidgetState.hovered,
              },
              shape: itemShape,
              ring: false,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  shape: itemShape,
                  color: lit ? c.caption : const Color(0x00000000),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: ComicSpace.gap,
                  ),
                  // Its own height: under a parent that hands a tall loose height the bar stays a bar, and its menus
                  // open under it.
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: comicText(
                      entry.labelWidget ?? Text(entry.label),
                      comicDisplayFor(
                        entry.label,
                        t.type.button.merge(look.textStyle),
                        locale: Localizations.maybeLocaleOf(context),
                      ).copyWith(color: ink),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
        dividerBuilder: (context) => Padding(
          padding: const EdgeInsets.symmetric(vertical: ComicSpace.tight),
          child: SizedBox(
            height: t.rule(),
            child: ColoredBox(color: c.divider),
          ),
        ),
        surfaceBuilder: (context, info, items) => comicRaisedSurface(
          context,
          info.animation,
          info.maxSize,
          items,
          width: 280,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(IterableProperty<RawMenuEntry>('menus', menus))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

RawCommandPalette _palette(
  BuildContext context, {
  required List<RawCommand> commands,
  required bool autofocus,
  required double maxHeight,
  String? hint,
  String? label,
  ValueChanged<RawCommand>? onRun,
  TextEditingController? controller,
  FocusNode? focusNode,
  double? iconSize,
}) => RawCommandPalette(
  commands: commands,
  focusNode: focusNode,
  autofocus: autofocus,
  maxHeight: maxHeight,
  onSelected: onRun,
  controller: controller,
  semanticLabel:
      label ?? RawWidgetsLocalizations.of(context).commandPaletteLabel,
  resultsMessage: RawWidgetsLocalizations.of(context)
      .commandPaletteResultsMessage,
  // A tap anywhere in the field's row, the glass too, reaches the field: the row is the box a screen reader outlines.
  fieldBuilder: (context, field) => _PointedField(
    focusNode: field.focusNode,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: field.focusNode.requestFocus,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: ComicSpace.near),
        child: Row(
          children: [
            ComicGlyph(
              RawGlyph.search,
              size: iconSize ?? 20,
              color: ComicTheme.of(context).colors.text,
            ),
            const SizedBox(width: ComicSpace.close),
            Expanded(
              child: ComicBareEditor(
                focusNode: field.focusNode,
                controller: field.controller,
                semanticLabel:
                    label ??
                    RawWidgetsLocalizations.of(context).commandPaletteLabel,
                hint: hint ?? ComicLocalizations.of(context).searchCommands,
                onEditingComplete: field.submit,
              ),
            ),
          ],
        ),
      ),
    ),
  ),
  // The keyboard's row is the lit one; a resting pointer must not light a second.
  itemBuilder: (context, command, states) => ComicMenuRowBox(
    states: states.difference(const {WidgetState.hovered}),
    label: Text(command.label),
    icon: _glyphAt(_glyphOf(command.data), iconSize),
    trailing: command.shortcut == null ? null : Text(command.shortcut!),
  ),
  groupBuilder: (context, group) {
    final t = ComicTheme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        ComicSpace.near,
        ComicSpace.close,
        ComicSpace.near,
        ComicSpace.tight,
      ),
      child: Text(
        upperCaseFor(group, Localizations.maybeLocaleOf(context)),
        semanticsLabel: group,
        style: t.type.label.copyWith(color: t.colors.textSecondary),
      ),
    );
  },
  emptyBuilder: (context) {
    final t = ComicTheme.of(context);
    return Padding(
      padding: const EdgeInsets.all(ComicSpace.wide),
      child: Text(
        RawWidgetsLocalizations.of(context).noResultsLabel,
        style: t.type.body,
        textAlign: TextAlign.center,
      ),
    );
  },
  layoutBuilder: (context, field, results) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      field,
      Flexible(child: ComicRuled(child: results)),
    ],
  ),
);

/// The search field of a command palette.
class _PointedField extends StatefulWidget {
  const _PointedField({required this.focusNode, required this.child});

  final FocusNode focusNode;
  final Widget child;

  @override
  State<_PointedField> createState() => _PointedFieldState();
}

class _PointedFieldState extends State<_PointedField> {
  bool _on = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
    cursor: SystemMouseCursors.text,
    onEnter: (_) => setState(() => _on = true),
    onExit: (_) => setState(() => _on = false),
    child: ListenableBuilder(
      listenable: widget.focusNode,
      builder: (context, child) => ComicHighlight(
        states: {if (_on && !widget.focusNode.hasFocus) WidgetState.hovered},
        shape: comicMenuRowShape(ComicTheme.of(context)),
        ring: false,
        child: child!,
      ),
      child: widget.child,
    ),
  );
}

/// Shows the focus around [child] while something in it has the keyboard focus.
class _FocusWithin extends StatefulWidget {
  const _FocusWithin({required this.shape, required this.child});

  final OutlinedBorder shape;
  final Widget child;

  @override
  State<_FocusWithin> createState() => _FocusWithinState();
}

class _FocusWithinState extends State<_FocusWithin> {
  bool _focus = false;

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onFocusChange: (on) => setState(() => _focus = on),
    child: ComicHighlight(
      states: _focus ? _focused : _none,
      shape: widget.shape,
      tint: false,
      child: widget.child,
    ),
  );
}

/// A search field over a list of commands, for a page. The arrow keys move
/// through them and Enter runs one.
///
/// [showComicCommand] opens one over the page.
///
/// ```dart
/// ComicCommand(commands: [RawCommand(label: 'New issue', group: 'Issues', onPressed: create)])
/// ```
class ComicCommand extends StatelessWidget {
  /// A palette with [commands].
  const ComicCommand({
    super.key,
    this.style,
    required this.commands,
    this.hintText,
    this.semanticLabel,
    this.onRun,
    this.controller,
    this.focusNode,
    this.autofocus = false,
    this.maxHeight = 320,
  });

  /// Its style, over [ComicComponentThemes.menuStyle].
  ///
  /// Also uses `iconSize`.
  final ComicStyle? style;

  /// The commands, in the order they have before a search.
  final List<RawCommand> commands;

  /// The hint in the field; [ComicLocalizations.searchCommands] when null.
  final String? hintText;

  /// The name for a screen reader; ui_core's when null.
  final String? semanticLabel;

  /// Called with the chosen command, in place of its own `onPressed`.
  final ValueChanged<RawCommand>? onRun;

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// The focus node of the search field; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The most height of the list. Longer lists scroll.
  final double maxHeight;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final look = comicStyleOf([style, t.components.menuStyle], const {});
    return comicSized(
      look,
      _FocusWithin(
        shape: comicPartShape(
          t,
          comicStyleOf([style, t.components.menuStyle], _none),
          RawCorner.medium,
        ),
        // A palette standing in the page: no plate, which is for one floating over it.
        child: ComicRaisedFrame(
          style: style,
          plate: false,
          child: _palette(
            context,
            commands: commands,
            focusNode: focusNode,
            autofocus: autofocus,
            maxHeight: maxHeight,
            hint: hintText,
            label: semanticLabel,
            onRun: onRun,
            controller: controller,
            iconSize: look.iconSize,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(IterableProperty<RawCommand>('commands', commands))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<RawCommand>>.has('onRun', onRun))
      ..add(
        DiagnosticsProperty<TextEditingController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      )
      ..add(DoubleProperty('maxHeight', maxHeight, defaultValue: 320));
  }
}

/// Opens a [ComicCommand] with [commands] over the page.
///
/// Choosing a command closes it and runs the command. Escape or a press outside
/// only closes it.
///
/// ```dart
/// showComicCommand(context, commands: [RawCommand(label: 'New issue', onPressed: create)])
/// ```
Future<void> showComicCommand(
  BuildContext context, {
  required List<RawCommand> commands,
  String? hintText,
  String? label,
  double maxHeight = 340,
}) {
  final carry = comicCarryTo(
    context,
    Navigator.of(context, rootNavigator: true),
  );
  return showRawCommandPalette(
    context: context,
    // Screened with dots (law 1), over an overprint of the ground in dark mode.
    barrierBuilder: (context, animation) => ComicScreenScrim(
      animation: animation,
      color: ComicTheme.of(context).colors.scrim,
    ),
    barrierLabel: RawWidgetsLocalizations.of(context)
        .commandPaletteBarrierLabel,
    palette: (run) => _palette(
      context,
      commands: commands,
      autofocus: true,
      maxHeight: maxHeight,
      hint: hintText,
      label: label,
      onRun: run,
    ),
    surfaceBuilder: (context, palette) => carry(
      context,
      Padding(
        padding: const EdgeInsets.all(ComicSpace.gap),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ComicRaisedFrame(child: palette),
        ),
      ),
    ),
  );
}

const double _columnFloor = 104, _checkCell = 52, _openCell = 40;

/// A table whose rows can be sorted, selected, filtered and paged. With
/// [detailBuilder] a row opens to show more.
///
/// ```dart
/// ComicDataTable<Map<String, String>>(controller: issues, cellBuilder: (context, row, column) => Text(row[column.id] ?? ''))
/// ```
class ComicDataTable<R> extends StatelessWidget {
  /// A table with the rows of [controller].
  const ComicDataTable({
    super.key,
    this.style,
    required this.controller,
    required this.cellBuilder,
    this.detailBuilder,
    this.selectable = true,
    this.onActivate,
  });

  /// Its style, over [ComicComponentThemes.tableStyle].
  final ComicStyle? style;

  /// The rows, columns, order, page and selection. Dispose it yourself.
  final RawDataTableController<R> controller;

  /// Builds a cell.
  final Widget Function(BuildContext context, R row, RawDataColumn<R> column)
  cellBuilder;

  /// Builds what a row shows when it is open; null for a row that can't be
  /// opened.
  ///
  /// An arrow at the start of the row opens it.
  final Widget? Function(BuildContext context, R row)? detailBuilder;

  /// Whether rows can be selected, with a checkbox on each.
  final bool selectable;

  /// Called with a row when the user presses Enter on it, or presses it when
  /// the rows aren't [selectable].
  final ValueChanged<R>? onActivate;

  // At least the touch target tall: a heading sorts, a row picks.
  Widget _cell(
    double floor,
    bool numeric,
    Widget child, [
    EdgeInsetsGeometry? room,
  ]) => ConstrainedBox(
    constraints: BoxConstraints(minHeight: floor),
    child: Padding(
      padding:
          room ??
          const EdgeInsets.symmetric(
            horizontal: ComicSpace.near,
            vertical: ComicSpace.close,
          ),
      child: Align(
        alignment: numeric
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: child,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final words = ComicLocalizations.of(context);
    final look = comicStyleOf([style, t.components.tableStyle], const {});
    final rowShape = comicShapeOr(look, t.shapes.small, t, RawCorner.small);
    final floor = comicTargetOf(context);
    final opens = detailBuilder != null;
    Border? under(RawDataRowDetails<R> row) =>
        row.index == controller.pageRows.length - 1
        ? null
        : Border(
            bottom: BorderSide(color: c.divider, width: t.rule()),
          );
    // The arrow a press opens the row by; a row with nothing inside keeps its room. The row itself says whether it is
    // open.
    Widget opener(RawDataRowDetails<R> row) => SizedBox(
      width: _openCell,
      height: floor,
      child: switch (row.toggleExpanded) {
        null => null,
        final toggle => ExcludeSemantics(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: toggle,
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: Center(
                child: ComicGlyph(
                  row.isExpanded ? RawGlyph.collapse : RawGlyph.expand,
                  size: 20,
                  color: c.text,
                ),
              ),
            ),
          ),
        ),
      },
    );
    Widget table(double? view) => RawDataTable<R>(
      controller: controller,
      selectable: selectable,
      onActivate: onActivate,
      detailBuilder: detailBuilder,
      viewportWidth: view,
      motion: RawMotion.timed(
        duration: t.motion.move,
        curve: t.motion.standard,
      ),
      // A strip of the page set into the table, from the row's rule to the next.
      detailRowBuilder: (context, row, detail, animation) => SizeTransition(
        sizeFactor: animation,
        alignment: Alignment.topCenter,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(color: c.inset, border: under(row)),
          padding: const EdgeInsetsDirectional.fromSTEB(
            _openCell + ComicSpace.near,
            ComicSpace.near,
            ComicSpace.near,
            ComicSpace.gap,
          ),
          child: DefaultTextStyle.merge(
            style: comicTextStyle(t.type.body, look),
            child: detail,
          ),
        ),
      ),
      sortedHint: (direction) => direction == RawSortDirection.ascending
          ? RawWidgetsLocalizations.of(context)
                .dataTableSortedHint(RawSortDirection.ascending)
          : RawWidgetsLocalizations.of(context)
                .dataTableSortedHint(RawSortDirection.descending),
      headerBuilder: (context, column, sort, states) => ComicHighlight(
        states: states,
        shape: rowShape,
        child: _cell(
          floor,
          column.numeric,
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Centred on its capitals, as every control's label is: laid out by its line box it drew 0.6 to 0.8 device
              // px low under FreeType's hinting (Linux), where the row check reads the row's centres.
              Flexible(
                child: ComicCapLabel(
                  child: Text(
                    column.label,
                    style: comicTextStyle(t.type.title, look),
                  ),
                ),
              ),
              if (sort != null) ...[
                const SizedBox(width: ComicSpace.tight),
                ComicGlyph(
                  sort == RawSortDirection.ascending
                      ? RawGlyph.sortAscending
                      : RawGlyph.sortDescending,
                  size: 18,
                  color: c.text,
                ),
              ],
            ],
          ),
          look.padding(Directionality.of(context)),
        ),
      ),
      headerRowBuilder: (context, cells) => DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            bottom:
                look.side ??
                BorderSide(
                  color: look.sideColor ?? c.darkModeLine,
                  width: t.borderWidth(3),
                ),
          ),
        ),
        child: Row(
          children: [
            if (opens) const SizedBox(width: _openCell),
            if (selectable)
              SizedBox(
                width: _checkCell,
                child: Center(
                  child: ComicCheckbox(
                    value: switch (controller.pageSelection) {
                      RawDataTableSelection.none => false,
                      RawDataTableSelection.some => null,
                      RawDataTableSelection.all => true,
                    },
                    tristate: true,
                    semanticLabel: words.selectPage,
                    onChanged: (_) => controller.togglePage(),
                  ),
                ),
              ),
            for (final cell in cells) Expanded(child: cell),
          ],
        ),
      ),
      cellBuilder: (context, row, column) => _cell(
        floor,
        column.numeric,
        DefaultTextStyle.merge(
          style: comicTextStyle(
            column.numeric ? t.type.body.tabular : t.type.body,
            look,
          ),
          child: cellBuilder(context, row, column),
        ),
        look.padding(Directionality.of(context)),
      ),
      rowBuilder: (context, row, cells) => ComicHighlight(
        states: row.states,
        shape: rowShape,
        // A Container, so the rule under a row is room of its own: the row's words stand on the middle of what is above
        // it, not on the middle of the row and its rule (ui_core's checks: 0.8 px low at 1440).
        child: Container(
          decoration: BoxDecoration(
            color: row.selected
                ? look.at({WidgetState.selected}).backgroundColor ??
                      c.currentUserBackground
                : look.backgroundColor,
            border: under(row),
          ),
          child: Row(
            children: [
              if (opens) opener(row),
              if (selectable)
                // The row is the tab stop and says it is picked; the box is only for the pointer.
                SizedBox(
                  width: _checkCell,
                  child: Center(
                    child: ExcludeFocus(
                      child: ExcludeSemantics(
                        child: ComicCheckbox(
                          value: row.selected,
                          semanticLabel: words.selectRow,
                          onChanged: (_) => row.toggle(),
                        ),
                      ),
                    ),
                  ),
                ),
              for (final cell in cells) Expanded(child: cell),
            ],
          ),
        ),
      ),
    );
    // Large text needs more room for a word.
    final least = math.max(
      _columnFloor,
      MediaQuery.textScalerOf(context).scale(84),
    );
    final need =
        controller.columns.length * least +
        (selectable ? _checkCell : 0) +
        (opens ? _openCell : 0);
    return comicSized(
      look,
      ListenableBuilder(
        listenable: controller,
        builder: (context, _) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(
              builder: (context, box) => box.maxWidth >= need
                  ? table(null)
                  : SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SizedBox(width: need, child: table(box.maxWidth)),
                    ),
            ),
            if (controller.pageCount > 1) ...[
              const SizedBox(height: ComicSpace.near),
              Center(
                child: ComicPagination(
                  pageCount: controller.pageCount,
                  page: controller.page,
                  onPageChanged: controller.goToPage,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(
        DiagnosticsProperty<RawDataTableController<R>>(
          'controller',
          controller,
        ),
      )
      ..add(
        FlagProperty(
          'selectable',
          value: selectable,
          ifFalse: 'selectable: false',
          defaultValue: true,
        ),
      )
      ..add(
        ObjectFlagProperty<Widget? Function(BuildContext context, R row)>.has(
          'detailBuilder',
          detailBuilder,
        ),
      )
      ..add(ObjectFlagProperty<ValueChanged<R>>.has('onActivate', onActivate));
  }
}

/// A scroll view with a scroll bar that can be dragged.
///
/// The arrow keys, Page Up, Page Down, Home and End scroll it while it has the
/// focus.
///
/// ```dart
/// ComicScrollArea(controller: scroll, child: ListView(controller: scroll, children: rows))
/// ```
class ComicScrollArea extends StatelessWidget {
  /// A scroll bar for [child].
  const ComicScrollArea({
    super.key,
    this.style,
    required this.controller,
    required this.child,
    this.axis = Axis.vertical,
    this.visibility = RawScrollbarVisibility.auto,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  });

  /// Its style, over [ComicComponentThemes.scrollAreaStyle].
  ///
  /// Uses only `backgroundColor`, `shape`, `borderRadius`, `corners` and
  /// `padding` for the bar.
  final ComicStyle? style;

  /// The controller of [child]. Give it the same one.
  final ScrollController controller;

  /// The scroll view.
  final Widget child;

  /// The direction it scrolls in.
  final Axis axis;

  /// When the scroll bar shows.
  final RawScrollbarVisibility visibility;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// {@macro comic.focusNode}
  final FocusNode? focusNode;

  /// {@macro comic.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final look = comicStyleOf([style, t.components.scrollAreaStyle], const {});
    return RawScrollArea(
      focusNode: focusNode,
      autofocus: autofocus,
      controller: controller,
      axis: axis,
      visibility: visibility,
      semanticLabel: semanticLabel,
      // The thumb is there or it isn't: a cut, not a fade (law 6).
      thumbBuilder: (context, thumb) => Visibility.maintain(
        visible: thumb.visible,
        child: Padding(
          padding:
              look.padding(Directionality.of(context)) ??
              const EdgeInsets.all(ComicSpace.nib),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color:
                  look.at(thumb.states).backgroundColor ??
                  (thumb.states.contains(WidgetState.pressed)
                      ? c.caption
                      : c.darkModeLine),
              shape: comicShapeOr(
                look,
                t.shapes.capsule,
                t,
                RawCorner.extraSmall,
              ),
            ),
          ),
        ),
      ),
      frameBuilder: (context, states, area) => ComicHighlight(
        states: states.contains(WidgetState.focused) ? _focused : _none,
        shape: t.shapes.small,
        tint: false,
        child: area,
      ),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(DiagnosticsProperty<ScrollController>('controller', controller))
      ..add(EnumProperty<Axis>('axis', axis, defaultValue: Axis.vertical))
      ..add(
        EnumProperty<RawScrollbarVisibility>(
          'visibility',
          visibility,
          defaultValue: RawScrollbarVisibility.auto,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      );
  }
}

/// Two panes with a divider that can be dragged, such as a list beside its
/// details. For three panes, put one in another.
///
/// The arrow keys move the divider too, and Enter closes the first pane or
/// opens it again.
///
/// ```dart
/// ComicResizable(first: list, second: detail, minFirst: 200, minSecond: 280)
/// ```
class ComicResizable extends StatelessWidget {
  /// [first] and [second] with a divider between them.
  const ComicResizable({
    super.key,
    this.style,
    required this.first,
    required this.second,
    this.axis = Axis.horizontal,
    this.fraction,
    this.initialFraction = .5,
    this.onChanged,
    this.minFirst = 0,
    this.minSecond = 0,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  }) : assert(
         fraction == null || (fraction >= 0 && fraction <= 1),
         'the first pane\'s share runs from 0 to 1',
       );

  /// Its style, over [ComicComponentThemes.dividerStyle].
  ///
  /// Doesn't use `foregroundColor`, `padding`, `textStyle`, `minimumSize`,
  /// `maximumSize` and `fixedSize`.
  final ComicStyle? style;

  /// The first pane, at the start or at the top.
  final Widget first;

  /// The second pane.
  final Widget second;

  /// Whether the panes stand side by side or below each other.
  final Axis axis;

  /// The first pane's share of the size, from 0 to 1; null keeps it inside,
  /// starting with [initialFraction].
  final double? fraction;

  /// The first pane's share at first, when [fraction] is null.
  final double initialFraction;

  /// Called with the first pane's new share.
  final ValueChanged<double>? onChanged;

  /// The least size of the first pane.
  final double minFirst;

  /// The least size of the second pane.
  final double minSecond;

  /// The divider's name for a screen reader; "Resize" in the app's language
  /// when null.
  final String? semanticLabel;

  /// {@macro comic.focusNode}
  final FocusNode? focusNode;

  /// {@macro comic.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final look = comicStyleOf([style, t.components.dividerStyle], const {});
    final thickness = t.borderWidth(3);
    return RawSplitView(
      focusNode: focusNode,
      autofocus: autofocus,
      first: first,
      second: second,
      axis: axis,
      fraction: fraction,
      initialFraction: initialFraction,
      onChanged: onChanged,
      minFirst: minFirst,
      minSecond: minSecond,
      dividerThickness: thickness,
      hitExtent: 20,
      semanticLabel: semanticLabel ?? ComicLocalizations.of(context).resize,
      dividerBuilder: (context, states, axis) {
        final lit = _lit(states);
        final across = axis == Axis.horizontal;
        return Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(
              color: look.sideColor ?? look.side?.color ?? c.darkModeLine,
            ),
            OverflowBox(
              minWidth: across ? 14 : 40,
              maxWidth: across ? 14 : 40,
              minHeight: across ? 40 : 14,
              maxHeight: across ? 40 : 14,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: lit ? c.caption : (look.backgroundColor ?? c.card),
                  shape:
                      comicShapeOr(
                        look,
                        t.shapes.capsule,
                        t,
                        RawCorner.extraSmall,
                      ).copyWith(
                        side: BorderSide(
                          color: states.contains(WidgetState.focused)
                              ? t.focus.color
                              : c.darkModeLine,
                          width: thickness,
                        ),
                      ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(EnumProperty<Axis>('axis', axis, defaultValue: Axis.horizontal))
      ..add(DoubleProperty('fraction', fraction, defaultValue: null))
      ..add(
        DoubleProperty('initialFraction', initialFraction, defaultValue: .5),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has('onChanged', onChanged),
      )
      ..add(DoubleProperty('minFirst', minFirst, defaultValue: 0))
      ..add(DoubleProperty('minSecond', minSecond, defaultValue: 0))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      );
  }
}

class _GripPainter extends CustomPainter {
  const _GripPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final dots = Paint()..color = color;
    final middle = size.center(Offset.zero);
    for (final x in [-3.5, 3.5]) {
      for (final y in [-6.0, 0.0, 6.0]) {
        canvas.drawCircle(middle + Offset(x, y), 1.75, dots);
      }
    }
  }

  @override
  bool shouldRepaint(_GripPainter old) => old.color != color;
}

/// A list whose rows can be moved: by the grip at their start, with a long
/// press on a touch screen, or with Alt and the Up and Down keys.
///
/// ```dart
/// ComicReorderableListView<String>(items: names, labelOf: (n) => n, onReorder: move, itemBuilder: (context, n) => Text(n))
/// ```
class ComicReorderableListView<T extends Object> extends StatelessWidget {
  /// A list of [items].
  const ComicReorderableListView({
    super.key,
    this.style,
    required this.items,
    required this.onReorder,
    required this.itemBuilder,
    required this.labelOf,
    this.keyOf,
    this.shrinkWrap = false,
    this.controller,
    this.padding,
  });

  /// Its style, over [ComicComponentThemes.listTileStyle].
  ///
  /// Doesn't use `foregroundColor`.
  final ComicStyle? style;

  /// The items, in their order.
  final List<T> items;

  /// Called with the old and the new index of an item. The new one counts
  /// without the item: remove it first, then insert it there.
  final void Function(int from, int to) onReorder;

  /// Builds an item.
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// The name of an item for a screen reader.
  final String Function(T item) labelOf;

  /// The key of an item, when the item itself can't be one.
  final Object Function(T item)? keyOf;

  /// Whether it is as tall as its rows, for a page that scrolls. Otherwise it
  /// scrolls itself.
  final bool shrinkWrap;

  /// The scroll controller, when it scrolls itself.
  final ScrollController? controller;

  /// The space around the rows.
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final look = comicStyleOf([style, t.components.listTileStyle], const {});
    final shape = comicShapeOr(look, t.shapes.small, t, RawCorner.small)
        .copyWith(
          side:
              look.side ??
              BorderSide(
                color: look.sideColor ?? c.darkModeLine,
                width: t.borderWidth(3),
              ),
        );
    return comicSized(
      look,
      RawReorderableList<T>(
        items: items,
        onReorder: onReorder,
        labelOf: labelOf,
        keyOf: keyOf,
        shrinkWrap: shrinkWrap,
        controller: controller,
        padding: look.padding(Directionality.of(context)) ?? padding,
        movedMessage: RawWidgetsLocalizations.of(context)
            .reorderableListMovedMessage,
        // The carried row is lifted off the page: it stands on its print (law 4) until it is put down.
        proxyDecorator: (child, index, animation) => ComicPlated(
          down: false,
          shape: comicShapeOr(look, t.shapes.small, t, RawCorner.small),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: look.backgroundColor ?? c.card,
              shape: shape,
            ),
            child: child,
          ),
        ),
        itemBuilder: (context, item, reorder) => DecoratedBox(
          decoration: BoxDecoration(
            border: reorder.index == reorder.count - 1
                ? null
                : Border(
                    bottom: BorderSide(
                      color: look.sideColor ?? c.divider,
                      width: t.rule(),
                    ),
                  ),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: comicTargetOf(context)),
            child: Row(
              children: [
                // The grip is the row's second Tab stop. Rows stand edge to edge, so held by the keyboard it pops inside
                // itself: its print along its bottom and end.
                reorder.buildHandle(
                  (context, states, _) => ComicPopInside(
                    child: ComicHighlight(
                      states: states.contains(WidgetState.focused)
                          ? _focused
                          : _none,
                      shape: t.shapes.small,
                      tint: false,
                      child: comicOwnSize(
                        width: 40,
                        height: comicTargetOf(context),
                        child: CustomPaint(
                          painter: _GripPainter(
                            states.contains(WidgetState.focused)
                                ? c.text
                                : c.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      end: 12,
                      top: 8,
                      bottom: 8,
                    ),
                    child: DefaultTextStyle.merge(
                      style: t.type.body.merge(look.textStyle),
                      // The list draws the lines between its rows, so a tile in it has none above.
                      child: ComicListPosition(
                        first: true,
                        child: itemBuilder(context, item),
                      ),
                    ),
                  ),
                ),
              ],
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
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(IterableProperty<T>('items', items))
      ..add(
        ObjectFlagProperty<void Function(int from, int to)>.has(
          'onReorder',
          onReorder,
        ),
      )
      ..add(
        ObjectFlagProperty<Widget Function(BuildContext context, T item)>.has(
          'itemBuilder',
          itemBuilder,
        ),
      )
      ..add(ObjectFlagProperty<String Function(T item)>.has('labelOf', labelOf))
      ..add(ObjectFlagProperty<Object Function(T item)>.has('keyOf', keyOf))
      ..add(
        FlagProperty(
          'shrinkWrap',
          value: shrinkWrap,
          ifTrue: 'shrinkWrap',
          defaultValue: false,
        ),
      )
      ..add(
        DiagnosticsProperty<ScrollController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: null,
        ),
      );
  }
}

/// A row that shows actions when it is swiped to the side.
///
/// A screen reader and the keyboard get the actions as a menu, but not
/// everybody finds them, so put them in another place too.
///
/// ```dart
/// ComicSwipeActions(endActions: [RawSwipeAction(label: 'Delete', data: ComicGlyphs.trash2, onPressed: remove, isDestructiveAction: true)], child: row)
/// ```
class ComicSwipeActions extends StatefulWidget {
  /// [child] with actions behind it.
  const ComicSwipeActions({
    super.key,
    this.style,
    required this.child,
    this.startActions = const [],
    this.endActions = const [],
    this.actionExtent = 88,
    this.fullSwipe = true,
    this.onOpenChanged,
    this.initiallyOpen = false,
  });

  /// Its style, over [ComicComponentThemes.listTileStyle].
  ///
  /// Doesn't use `sideColor` and `padding`. Also uses `iconSize`.
  final ComicStyle? style;

  /// The row.
  final Widget child;

  /// The actions at the start of the row, with the outermost first.
  final List<RawSwipeAction> startActions;

  /// The actions at the end of the row, with the outermost first.
  final List<RawSwipeAction> endActions;

  /// The least width of an action, in logical pixels. A longer label makes them
  /// wider.
  final double actionExtent;

  /// Whether a long swipe runs the outermost action.
  final bool fullSwipe;

  /// Called with true when it opens and false when it closes.
  final ValueChanged<bool>? onOpenChanged;

  /// Whether the actions show at first, as a hint that the row can be swiped.
  final bool initiallyOpen;

  @override
  State<ComicSwipeActions> createState() => _ComicSwipeActionsState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(
        IterableProperty<RawSwipeAction>(
          'startActions',
          startActions,
          defaultValue: const [],
        ),
      )
      ..add(
        IterableProperty<RawSwipeAction>(
          'endActions',
          endActions,
          defaultValue: const [],
        ),
      )
      ..add(DoubleProperty('actionExtent', actionExtent, defaultValue: 88))
      ..add(
        FlagProperty(
          'fullSwipe',
          value: fullSwipe,
          ifFalse: 'fullSwipe: false',
          defaultValue: true,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<bool>>.has(
          'onOpenChanged',
          onOpenChanged,
        ),
      )
      ..add(
        FlagProperty(
          'initiallyOpen',
          value: initiallyOpen,
          ifTrue: 'initiallyOpen',
          defaultValue: false,
        ),
      );
  }
}

class _ComicSwipeActionsState extends State<ComicSwipeActions> {
  // Whether the keyboard is in the row itself (not in its commands).
  bool _rowFocused = false;

  // Each command is [ComicSwipeActions.actionExtent] wide, or as wide as its words (at their armed weight) and the
  // plate's room either side of them, whichever is more: at a large text size a command grows rather than cutting its
  // words at the plate's edges.
  double _extent(BuildContext context, ComicThemeData t) {
    var extent = widget.actionExtent;
    for (final action in [...widget.startActions, ...widget.endActions]) {
      final words = TextPainter(
        text: TextSpan(
          text: action.label,
          style: t.type.small.copyWith(fontWeight: FontWeight.w700),
        ),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      if (words.width + 2 * ComicSpace.close > extent) {
        extent = words.width + 2 * ComicSpace.close;
      }
      words.dispose();
    }
    return extent.ceilToDouble();
  }

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final look = comicStyleOf([
      widget.style,
      t.components.listTileStyle,
    ], const {});
    // While the keyboard is in the row the cut stands the ring's width further out, so the row's own ring shows whole.
    final ring = _rowFocused ? t.focus.gap + t.focus.width : 0.0;
    // In a list section the strip runs to the section's rim: the row slides up to the rim and its keys reach it, never
    // over it, while the row itself keeps its place.
    final rim = _sectionRim(context, t);
    Widget row = Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: (focused) => setState(() => _rowFocused = focused),
      child: widget.child,
    );
    if (rim != null) row = Padding(padding: rim.edges, child: row);
    final strip = ComicRingInClip(
      child: ComicSwipeRuleAnchor(
        child: RawSwipeActions(
          startActions: widget.startActions,
          endActions: widget.endActions,
          actionExtent: _extent(context, t),
          fullSwipe: widget.fullSwipe,
          onOpenChanged: widget.onOpenChanged,
          initiallyOpen: widget.initiallyOpen,
          actionBuilder: (context, action, state) {
            final fill = action.isDestructiveAction
                ? c.tones.danger
                : (look.backgroundColor ?? c.caption);
            final ink = action.isDestructiveAction
                ? c.card
                : (look.foregroundColor ?? c.onCaption);
            // A plate runs the row's full height and takes the control step, as
            // every framed part does; its wash and its pop take that same plate.
            final plate = comicShapeOr(
              look,
              t.shapes.small,
              t,
              RawCorner.small,
            );
            final face = ComicHighlight(
              states: state.states,
              shape: plate,
              tintColor: ink,
              ring: false,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: fill,
                  shape: look.side == null
                      ? plate
                      : plate.copyWith(side: look.side),
                ),
                child: ClipRect(
                  child: OverflowBox(
                    maxWidth: double.infinity,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_glyphOf(action.data) case final glyph?)
                            ComicGlyphBox(
                              glyph,
                              size: look.iconSize ?? 20,
                              color: ink,
                            ),
                          Text(
                            action.label,
                            softWrap: false,
                            style: t.type.small
                                .merge(look.textStyle)
                                .copyWith(
                                  color: ink,
                                  fontWeight: state.armed
                                      ? FontWeight.w700
                                      : null,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
            if (!state.states.contains(WidgetState.focused)) return face;
            return Stack(
              fit: StackFit.expand,
              children: [
                face,
                // The plates stand edge to edge in a clipped strip, so the keyboard's plate pops inside itself: its
                // print along its bottom and end, a band of the card inside it.
                Positioned.fill(
                  child: ComicPopInside(
                    child: ComicHighlight(
                      states: state.states,
                      shape: plate,
                      tint: false,
                      ringGap: c.card,
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              ],
            );
          },
          child: row,
        ),
      ),
    );
    if (rim == null) {
      // Alone, a slid row is cut at the row's edge, so it never runs over what stands beside the row.
      return ClipRect(clipper: _SwipeClip(EdgeInsets.all(ring)), child: strip);
    }
    // Cut at the rim at either side, above the first row and below the last; between rows at the row's own edge.
    return comicSized(
      look,
      ComicRowReach(
        reach: rim.edges,
        child: ClipRect(
          clipper: _SwipeClip(
            EdgeInsets.only(
              top: rim.first ? 0 : ring,
              bottom: rim.last ? 0 : ring,
            ),
          ),
          child: strip,
        ),
      ),
    );
  }
}

/// The distance from a row to the outline of the `ComicListSection` it is in;
/// null outside one.
({EdgeInsets edges, bool first, bool last})? _sectionRim(
  BuildContext context,
  ComicThemeData t,
) {
  if (ComicRowFrame.maybeOf(context) == null) return null;
  final direction = Directionality.of(context);
  final inset =
      (comicStyleOf([t.components.cardStyle], const {}).padding(direction) ??
              comicPanelInset(t))
          .resolve(direction);
  final gap = inset.left - ComicRowFrame.reachOf(context).left;
  final ends = ComicRowFrame.endsOf(context);
  final first = ends.top > 0, last = ends.bottom > 0;
  return (
    edges: EdgeInsets.fromLTRB(
      inset.left,
      first ? ends.top + gap : 0,
      inset.right,
      last ? ends.bottom + gap : 0,
    ),
    first: first,
    last: last,
  );
}

class _SwipeClip extends CustomClipper<Rect> {
  const _SwipeClip(this.room);

  /// How far the row may paint outside its bounds.
  final EdgeInsets room;

  @override
  Rect getClip(Size size) => room.inflateRect(Offset.zero & size);

  @override
  bool shouldReclip(_SwipeClip old) => old.room != room;
}

/// A list that is loaded again when the user pulls it down at its top.
///
/// ```dart
/// ComicRefreshIndicator(onRefresh: load, child: ListView(children: rows))
/// ```
class ComicRefreshIndicator extends StatelessWidget {
  /// A list that calls [onRefresh].
  const ComicRefreshIndicator({
    super.key,
    this.style,
    required this.onRefresh,
    required this.child,
  });

  /// Its style, over [ComicComponentThemes.progressStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `sideColor` and `side`.
  final ComicStyle? style;

  /// Loads the list again. The indicator is shown until the `Future` completes.
  final Future<void> Function() onRefresh;

  /// The list.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return RawRefreshIndicator(
      onRefresh: onRefresh,
      refreshLabel: RawWidgetsLocalizations.of(context).refreshLabel,
      refreshingMessage: RawWidgetsLocalizations.of(context).refreshingMessage,
      doneMessage: RawWidgetsLocalizations.of(context).refreshedMessage,
      indicatorBuilder: (context, state) {
        final c = ComicTheme.of(context).colors;
        return Center(
          child: ExcludeSemantics(
            child: switch (state.mode) {
              RawRefreshIndicatorMode.done => ComicGlyph(
                RawGlyph.check,
                size: 26,
                color: c.text,
              ),
              RawRefreshIndicatorMode.refresh => ComicCircularProgressIndicator(
                style: style,
                size: 28,
              ),
              _ => ComicCircularProgressIndicator(
                style: style,
                value: state.progress.clamp(0.0, 1.0),
                size: 28,
                color: state.mode == RawRefreshIndicatorMode.armed
                    ? c.caption
                    : null,
              ),
            },
          ),
        );
      },
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
    );
    properties.add(
      ObjectFlagProperty<Future<void> Function()>.has('onRefresh', onRefresh),
    );
  }
}

/// A tree of rows that open to show others, such as folders with files.
///
/// It is one Tab stop: Up and Down move, Right opens a row, Left closes it,
/// Space selects it and Enter calls [onActivate].
///
/// ```dart
/// ComicTreeView<String>(controller: tree, labelOf: (n) => n, onActivate: open)
/// ```
class ComicTreeView<T extends Object> extends StatelessWidget {
  /// A tree with the items of [controller].
  const ComicTreeView({
    this.labelBuilder,
    super.key,
    this.style,
    required this.controller,
    required this.labelOf,
    this.onActivate,
    this.semanticLabel,
  });

  /// Builds the label of an item, in place of the text of [labelOf]. A screen
  /// reader still reads that text.
  final Widget Function(BuildContext context, T node)? labelBuilder;

  /// Its style, over [ComicComponentThemes.treeStyle].
  ///
  /// Uses only `foregroundColor`, `shape`, `borderRadius`, `corners` and
  /// `textStyle`.
  final ComicStyle? style;

  /// The items, and which of them are open and selected. Dispose it yourself.
  final RawTreeController<T> controller;

  /// The label of an item.
  final String Function(T node) labelOf;

  /// Called with an item on Enter, or when one with nothing inside is pressed.
  final ValueChanged<T>? onActivate;

  /// The name for a screen reader.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final look = comicStyleOf([style, t.components.treeStyle], const {});
    return RawTree<T>(
      controller: controller,
      labelOf: labelOf,
      onActivate: onActivate,
      semanticLabel: semanticLabel,
      levelHint: RawWidgetsLocalizations.of(context).treeLevelHint,
      // A tree keeps a picked row, chosen as Comic prints every chosen thing (the caption's yellow, a press's dots on it),
      // and the keyboard's row wears the ring: lit by focus as a menu's row is, it could not be told from a pointer's,
      // which lights it as it lights a menu's row.
      rowBuilder: (context, item) => Stack(
        children: [
          ComicMenuRowBox(
            states: item.states.difference(const {WidgetState.focused}),
            checked: item.selected,
            mark: false,
            shape: look.shape,
            foreground: look.foregroundColor,
            textStyle: look.textStyle,
            label:
                labelBuilder?.call(context, item.row.node) ??
                Text(labelOf(item.row.node)),
            lead: 20.0 * item.row.depth + (item.hasChildren ? 0 : 30),
            icon: !item.hasChildren
                ? null
                : ComicGlyph(
                    item.expanded ? RawGlyph.expand : RawGlyph.chevronEnd,
                  ),
          ),
          if (item.states.contains(WidgetState.focused))
            // Rows stand edge to edge, so the keyboard's row pops inside itself: its print along its bottom and end.
            Positioned.fill(
              child: ComicPopInside(
                child: ComicHighlight(
                  states: _focused,
                  shape: comicShapeOr(look, comicMenuRowShape(t), t),
                  tint: false,
                  // On a picked row the print stands on the fill: a band of the card's colour keeps it apart.
                  ringGap: t.colors.card,
                  child: const SizedBox.expand(),
                ),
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
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(DiagnosticsProperty<RawTreeController<T>>('controller', controller))
      ..add(ObjectFlagProperty<String Function(T node)>.has('labelOf', labelOf))
      ..add(
        ObjectFlagProperty<Widget Function(BuildContext context, T node)>.has(
          'labelBuilder',
          labelBuilder,
        ),
      )
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onActivate', onActivate))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// The icon in an entry's `data`: a widget or an [IconData].
// [glyph] at [size] where an app's style gives one, else at its row's own size.
Widget? _glyphAt(Widget? glyph, double? size) => glyph == null || size == null
    ? glyph
    : IconTheme.merge(
        data: IconThemeData(size: size),
        child: glyph,
      );

Widget? _glyphOf(Object? data) => switch (data) {
  final Widget widget => widget,
  final IconData glyph => Icon(glyph),
  _ => null,
};
