// Comic's menu bar, command palette, data table, scroll area, resizable split, reorderable list, swipe actions, pull
// to refresh and tree. ui_core provides the behaviour; each part here draws Comic's border, a caption fill for the
// highlighted item and a focus ring for the keyboard.
import 'package:flutter/foundation.dart';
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
import 'parts/row_frame.dart' show ComicRowFrame, ComicRowReach;
import 'frames.dart' show comicPanelInset;
import 'press.dart';
import 'raised.dart';
import 'rows.dart';
import 'styled.dart';
import 'tell.dart';
import 'theme.dart';
import 'knobs.dart' show ComicSpace;
import 'parts/cap_label.dart';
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

/// A row of menus across the head of a desktop window, each dropping a list of commands with their keys; arrow keys
/// walk the bar and the lists. An entry's `data`, a widget (an `Icon`, an image) or an `IconData`, is drawn beside its text.
///
/// ```dart
/// ComicMenuBar(menus: [RawMenuEntry(label: 'File', children: [RawMenuEntry(label: 'New', shortcut: ComicKbd.labelOf(context, const SingleActivator(LogicalKeyboardKey.keyN, control: true)))])])
/// ```
class ComicMenuBar extends StatelessWidget {
  /// Creates a [ComicMenuBar].
  const ComicMenuBar({
    super.key,
    this.style,
    required this.menus,
    this.semanticLabel,
  });

  /// This menu bar's style, over [ComicComponentThemes.menuStyle]: fill (the bar or the palette), side or edge (its border), padding.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle` and
  /// `iconSize`.
  final ComicStyle? style;

  /// The menus, in order; each one's `children` are its commands.
  final List<RawMenuEntry> menus;

  /// What a screen reader calls the bar.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final look = comicStyleOf([style, t.components.menuStyle], _none);
    final rim = comicBorderSide(t, look, c.nightLine, 3);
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
            return comicMenuRow(
              states,
              (states) => ComicMenuRowBox(
                states: states,
                label: Text(entry.label),
                icon: _glyphOf(entry.data),
                checked: entry.checked == true,
                isDestructiveAction: entry.isDestructiveAction,
                trailing: entry.isSubmenu
                    ? ComicGlyph(RawGlyph.chevronEnd, size: look.iconSize ?? 18)
                    : entry.shortcut == null
                    ? null
                    : Text(entry.shortcut!),
              ),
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
                    child: Text(
                      entry.label,
                      style: comicDisplayFor(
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

/// A command palette's field row. Under a pointer it shows the text cursor and takes the page's even tint in a
/// row's outline, as a field's frame does; none while the keys hold the field.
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

/// Rings its child while the keyboard is anywhere inside it.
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

/// A field over a list of commands that narrows as you type; arrows walk it and Enter runs one. Stands inline on a
/// page. [showComicCommand] raises the same palette over the page, for Ctrl+K. A command's `data`, a widget (an
/// `Icon`, an image) or an `IconData`, is drawn beside its text.
///
/// ```dart
/// ComicCommand(commands: [RawCommand(label: 'New issue', group: 'Issues', onPressed: create)])
/// ```
class ComicCommand extends StatelessWidget {
  /// Creates a [ComicCommand].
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

  /// This command's style, over [ComicComponentThemes.menuStyle]: fill (the bar or the palette), side or edge (its border), padding, iconSize (the search glyph and each command's).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `iconSize`.
  final ComicStyle? style;

  /// The commands, in the order they list with no query.
  final List<RawCommand> commands;

  /// The field's prompt.
  final String? hintText;

  /// What a screen reader calls the field and its results.
  final String? semanticLabel;

  /// Runs a chosen command; null runs its own `onPressed`.
  final ValueChanged<RawCommand>? onRun;

  /// The field's text; null keeps its own.
  final TextEditingController? controller;

  /// The field's focus node, if any; the palette makes its own when null.
  final FocusNode? focusNode;

  /// Whether the field takes focus when built.
  final bool autofocus;

  /// The results' greatest height before they scroll.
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

/// Raises the [ComicCommand] palette over the page with the field ready for typing. Choosing closes it, then runs the
/// command; Escape or a press on the scrim closes it and focus goes back where it was.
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
    // Screened with dots (law 1), over an overprint of the ground at night.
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

const double _columnFloor = 104, _checkCell = 52;

/// A table of records the reader can sort, page and pick from: press a heading to sort, press a row or its box to pick
/// it; arrows walk the rows. For a few plain facts use [ComicTable]. Too narrow for its columns, it scrolls sideways.
///
/// ```dart
/// ComicDataTable<Map<String, String>>(controller: issues, cellBuilder: (context, row, column) => Text(row[column.id] ?? ''))
/// ```
class ComicDataTable<R> extends StatelessWidget {
  /// Creates a [ComicDataTable] over [controller].
  const ComicDataTable({
    super.key,
    this.style,
    required this.controller,
    required this.cellBuilder,
    this.selectable = true,
    this.onActivate,
  });

  /// This data table's style, over [ComicComponentThemes.tableStyle]: fill (a row; at selected, a chosen row), side or edge (the rule under the head), shape (a row's focus), foreground and textStyle (the text).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
  final ComicStyle? style;

  /// The rows, columns, sort, page and selection.
  final RawDataTableController<R> controller;

  /// Draws one cell; a [Text] takes the table's type.
  final Widget Function(BuildContext context, R row, RawDataColumn<R> column)
  cellBuilder;

  /// Whether a press and Space pick rows, with a box on each.
  final bool selectable;

  /// A row's Enter, or its press when the table does not pick.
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
    final table = RawDataTable<R>(
      controller: controller,
      selectable: selectable,
      onActivate: onActivate,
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
                  color: look.sideColor ?? c.nightLine,
                  width: t.borderWidth(3),
                ),
          ),
        ),
        child: Row(
          children: [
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
            border: row.index == controller.pageRows.length - 1
                ? null
                : Border(
                    bottom: BorderSide(color: c.divider, width: t.rule()),
                  ),
          ),
          child: Row(
            children: [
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
    final need =
        controller.columns.length * _columnFloor +
        (selectable ? _checkCell : 0);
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
                  ? table
                  : SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SizedBox(width: need, child: table),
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
      ..add(ObjectFlagProperty<ValueChanged<R>>.has('onActivate', onActivate));
  }
}

/// A scrolling region whose bar is drawn in Comic's colour and stays out of the way until it is wanted. Give [child] a
/// scroll view on [controller]; arrow keys scroll it when it has a [semanticLabel].
///
/// ```dart
/// ComicScrollArea(controller: scroll, child: ListView(controller: scroll, children: rows))
/// ```
class ComicScrollArea extends StatelessWidget {
  /// Creates a [ComicScrollArea].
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

  /// This scroll area's style, over [ComicComponentThemes.scrollAreaStyle]: fill (the thumb; at pressed, the thumb held), shape.
  ///
  /// `side` doesn't apply: the thumb is a solid bar, with no border.
  ///
  /// Reads only `shape`, `borderRadius`, `corners` and `padding`.
  final ComicStyle? style;

  /// The scroll view's controller.
  final ScrollController controller;

  /// The scroll view.
  final Widget child;

  /// Which way it scrolls.
  final Axis axis;

  /// When the bar shows.
  final RawScrollbarVisibility visibility;

  /// What a screen reader calls the region.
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
                      : c.nightLine),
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

/// Two panes with a drawn rule between them that drags to share the space; arrow keys move it when it has the focus.
///
/// ```dart
/// ComicResizable(first: list, second: detail, minFirst: 200, minSecond: 280)
/// ```
class ComicResizable extends StatelessWidget {
  /// Creates a [ComicResizable].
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

  /// This resizable's style, over [ComicComponentThemes.dividerStyle]: side or edge (the rule between the panes), fill (the grip at rest).
  ///
  /// `minimumSize`, `maximumSize` and `fixedSize` don't apply: its panes take the space its parent gives, and the rule between them is the theme's stroke.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius` and `corners`.
  final ComicStyle? style;

  /// The pane before the rule.
  final Widget first;

  /// The pane after the rule.
  final Widget second;

  /// How the panes sit: side by side, or stacked.
  final Axis axis;

  /// [first]'s share, when the caller holds it.
  final double? fraction;

  /// [first]'s share to begin with, when the widget holds it.
  final double initialFraction;

  /// Told the new share as the rule moves.
  final ValueChanged<double>? onChanged;

  /// The least space the first pane keeps.
  final double minFirst;

  /// The least space the second pane keeps.
  final double minSecond;

  /// What a screen reader calls the rule.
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
              color: look.sideColor ?? look.side?.color ?? c.nightLine,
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
                              : c.nightLine,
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

/// Rows the reader can put in their own order: drag a row by its dots, or long press it; a screen reader gets move up
/// and move down.
///
/// ```dart
/// ComicReorderableListView<String>(items: names, labelOf: (n) => n, onReorder: move, itemBuilder: (context, n) => Text(n))
/// ```
class ComicReorderableListView<T extends Object> extends StatelessWidget {
  /// Creates a [ComicReorderableListView].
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

  /// This reorderable list view's style, over [ComicComponentThemes.listTileStyle]: fill (the rows' background), side or edge (the border and the rules).
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final ComicStyle? style;

  /// The rows, in their order.
  final List<T> items;

  /// Told the row moved from one index to another.
  final void Function(int from, int to) onReorder;

  /// Draws a row's words.
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// What a screen reader calls a row.
  final String Function(T item) labelOf;

  /// A row's identity, when the item itself is not.
  final Object Function(T item)? keyOf;

  /// Whether the list is only as tall as its rows.
  final bool shrinkWrap;

  /// The scroll position.
  final ScrollController? controller;

  /// Space around the rows.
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
                color: look.sideColor ?? c.nightLine,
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
                      child: itemBuilder(context, item),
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

/// A row with commands hidden behind its edge: slide it to show them, press one, or slide all the way to run the first.
/// A destructive one is drawn in the danger tone. An action's `data`, a widget (an `Icon`, an image) or an `IconData`, is drawn over its text.
/// In a `ComicListSection` the row slides up to the section's border and its commands run to the border. Keep every action
/// reachable another way.
///
/// ```dart
/// ComicSwipeActions(endActions: [RawSwipeAction(label: 'Delete', data: ComicGlyphs.trash2, onPressed: remove, isDestructiveAction: true)], child: row)
/// ```
class ComicSwipeActions extends StatefulWidget {
  /// Creates a [ComicSwipeActions].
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

  /// This swipe actions's style, over [ComicComponentThemes.listTileStyle]: fill and foreground (each action behind the row but a destructive one).
  ///
  /// `padding` doesn't apply: each action fills its share of the row, its glyph and words on its middle.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle` and
  /// `iconSize`.
  final ComicStyle? style;

  /// The row.
  final Widget child;

  /// The commands behind its start edge.
  final List<RawSwipeAction> startActions;

  /// The commands behind its end edge.
  final List<RawSwipeAction> endActions;

  /// Each command's least width; a command whose words need more (at a large text size) takes what they need.
  final double actionExtent;

  /// Whether a slide all the way runs the first command.
  final bool fullSwipe;

  /// Told when the commands show and hide.
  final ValueChanged<bool>? onOpenChanged;

  /// Whether the end commands show from the start.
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

/// Where a list section's border stands from one of its rows, read as `ComicListSection` lays them out: null outside a
/// section, or beside another row's action. The section pads its rows by its panel's inset at either side and by the
/// gap its rows' reach leaves of that inset above and below; its first row adds the group's end above itself, its last
/// below. swipe_row_rim_test measures the panel's border itself, so the two stay tied.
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

  /// How far past the row's edges the cut stands.
  final EdgeInsets room;

  @override
  Rect getClip(Size size) => room.inflateRect(Offset.zero & size);

  @override
  bool shouldReclip(_SwipeClip old) => old.room != room;
}

/// A list that refreshes when pulled down from its top: the dial fills as it is pulled, spins while [onRefresh] runs and
/// ticks when done. Give it a scrolling [child].
///
/// ```dart
/// ComicRefreshIndicator(onRefresh: load, child: ListView(children: rows))
/// ```
class ComicRefreshIndicator extends StatelessWidget {
  /// Creates a [ComicRefreshIndicator].
  const ComicRefreshIndicator({
    super.key,
    this.style,
    required this.onRefresh,
    required this.child,
  });

  /// This refresh indicator's style, over [ComicComponentThemes.progressStyle]: handed to its [ComicCircularProgressIndicator], which reads it over its part theme.
  ///
  /// Reads only `fill`, `foreground`, `edge` and `side`.
  final ComicStyle? style;

  /// Runs the refresh.
  final Future<void> Function() onRefresh;

  /// The scrolling list.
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

/// A nested list that opens and closes: folders, chapters, an org chart. Press a parent to open it, a leaf to activate
/// it; arrows walk it and left and right fold it.
///
/// ```dart
/// ComicTreeView<String>(controller: tree, labelOf: (n) => n, onActivate: open)
/// ```
class ComicTreeView<T extends Object> extends StatelessWidget {
  /// Creates a [ComicTreeView].
  const ComicTreeView({
    this.labelBuilder,
    super.key,
    this.style,
    required this.controller,
    required this.labelOf,
    this.onActivate,
    this.semanticLabel,
  });

  /// Draws a row's words as a widget in place of [labelOf]'s string, which stays what a screen reader and type-ahead read.
  final Widget Function(BuildContext context, T node)? labelBuilder;

  /// This tree view's style, over [ComicComponentThemes.treeStyle]: shape (a row's surface), foreground and textStyle (the rows' words).
  ///
  /// `side` doesn't apply: a row is a flat band under a pointer or a choice, with no border.
  ///
  /// Reads only `foreground`, `shape`, `borderRadius`, `corners` and
  /// `textStyle`.
  final ComicStyle? style;

  /// The nodes, what is open and what is picked.
  final RawTreeController<T> controller;

  /// A node's words.
  final String Function(T node) labelOf;

  /// Told when a leaf is pressed, or a row gets Enter.
  final ValueChanged<T>? onActivate;

  /// What a screen reader calls the tree.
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

/// The mark an entry's `data` carries: a widget as it is (an [Icon], an image, a mark of the app's own), an
/// [IconData] as an [Icon], anything else none.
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
