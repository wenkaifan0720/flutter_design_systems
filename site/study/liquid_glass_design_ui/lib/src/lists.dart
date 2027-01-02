part of '../stint_liquid_glass_design.dart';

/// What lies in a list's card from side to side and keeps its own room there.
abstract interface class _Bleeds {}

/// Parts that are rows of a list wherever they stand.
abstract interface class _HasRows {
  List<Widget> rowsIn(BuildContext context);
}

/// Round a [_PickingList].
class _Listed extends InheritedWidget {
  const _Listed({this.opens = true, required super.child});

  /// Whether a row that is chosen opens beside the list; elsewhere a tap opens it over the page.
  final bool opens;

  @override
  bool updateShouldNotify(_Listed old) => opens != old.opens;
}

/// A list whose rows are picked along their circles, as in Mail, and else open: beside it by the arrow keys too, or over it.
class _PickingList extends StatefulWidget {
  const _PickingList({
    required this.ids,
    required this.picked,
    required this.picking,
    required this.onPicking,
    required this.onPicked,
    required this.onMarked,
    required this.open,
    required this.onOpen,
    required this.nameOf,
    required this.child,
  });

  final List<String> ids;
  final Set<String> picked;
  final bool picking;
  final ValueChanged<bool> onPicking;
  final ValueChanged<Set<String>> onPicked, onMarked;
  final String? open;
  final ValueChanged<String>? onOpen;
  final String Function(String id) nameOf;
  final Widget child;

  @override
  State<_PickingList> createState() => _PickingListState();
}

class _PickingListState extends State<_PickingList> {
  // Two fingers have begun it, and it isn't built with that yet.
  bool _begun = false;

  @override
  void didUpdateWidget(_PickingList old) {
    super.didUpdateWidget(old);
    _begun = false;
  }

  void _chose(Set<String> chosen) {
    if (widget.picking || _begun) return widget.onPicked(chosen);
    if (chosen.length == 1) {
      if (widget.picked.isNotEmpty) widget.onMarked(const {});
      return widget.onOpen?.call(chosen.single);
    }
    if (chosen.isEmpty) return;
    // With Shift or Command there are several. A Mac's list only marks them: their menu is about all of them.
    if (GlassDevice.of(context) == GlassDevice.desktop) return widget.onMarked(chosen);
    widget.onPicking(true);
    widget.onPicked(chosen);
  }

  // On a Mac Escape ends it, however it began.
  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape ||
        GlassDevice.of(context) != GlassDevice.desktop ||
        !widget.picking && widget.picked.isEmpty) {
      return KeyEventResult.ignored;
    }
    widget.picking ? widget.onPicking(false) : widget.onMarked(const {});
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    // Two fingers on the rows begin it on a phone or an iPad, Shift or Command and a click on a Mac.
    final touch = widget.picking || GlassDevice.of(context) == GlassDevice.mobile;
    return _Listed(
      opens: widget.onOpen != null,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: _key,
        child: RawListSelection<String>(
          values: widget.ids,
          selected: widget.picking || widget.picked.isNotEmpty ? widget.picked : {?widget.open},
          multiple: true,
          arrowsSelect: widget.onOpen != null,
          editing: widget.picking,
          onEditingChanged: touch
              ? (on) {
                  _begun = on;
                  widget.onPicking(on);
                }
              : null,
          onChanged: _chose,
          labelOf: widget.nameOf,
          child: widget.child,
        ),
      ),
    );
  }
}

/// What such a list gives a row of it.
class _ListedRow extends InheritedWidget {
  const _ListedRow(this.on, {required super.child});

  final RawListSelectionItemDetails on;

  @override
  bool updateShouldNotify(_ListedRow old) => on.focusNode != old.on.focusNode || on.press != old.on.press || on.editing != old.on.editing;
}

/// A row of a list: a task, a chat, a file, a teammate.
class _Row extends StatelessWidget implements _Bleeds {
  const _Row({
    super.key,
    this.leading,
    required this.title,
    this.titleLines = 2,
    this.facts,
    this.factLines,
    this.trailing,
    this.act,
    this.faced = false,
    this.selected = false,
    this.onPressed,
    this.onHold,
  });

  final Widget? leading, trailing, act;

  /// Whether [act] has a face of its own, which ends where the row's words may.
  final bool faced;
  final String title;
  final String? facts;
  final int titleLines;
  final int? factLines;
  final bool selected;
  final VoidCallback? onPressed, onHold;

  @override
  Widget build(BuildContext context) {
    // Large text puts what a row says at its end under its words.
    final under = largeText(context) && trailing != null && act == null;
    final end = [if (!under) ?trailing, if (act != null) const StintRowSpace()];
    final edge = EdgeInsetsDirectional.only(end: faced ? _inset(context).right : 0);
    final listed = context.dependOnInheritedWidgetOfExactType<_ListedRow>()?.on, picking = listed?.editing ?? false;
    final opens = picking || (context.dependOnInheritedWidgetOfExactType<_Listed>()?.opens ?? false);
    // What can be pressed on a row is heard, and pressed, by itself.
    final row = StintRow(
      reach: edge,
      // What one sees of it ends where the lines between the rows do.
      control: act == null
          ? null
          : faced
          ? act
          : Padding(
              // A face is all drawn; a sign has air round it, 8 or so, within what one can press.
              padding: EdgeInsetsDirectional.only(
                end: act is GiveTo
                    ? _inset(context).right
                    : GlassDevice.of(context) == GlassDevice.desktop
                    ? 4
                    : 10,
              ),
              child: selected && !context.isPhone && !picking ? _OnAccent(child: act!) : act,
            ),
      row: GlassListRow(
        // Part of the row to a screen reader, as its words are.
        leading: onHold == null ? leading : Semantics(onLongPress: onHold, child: leading),
        title: Text(title, maxLines: titleLines, overflow: TextOverflow.ellipsis),
        subtitle: facts == null && !under
            ? null
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  // At the accessibility sizes one line is too few words; an iPhone's Messages has two at every size.
                  if (facts case final facts?) Text(facts, maxLines: largeText(context) ? math.max(factLines ?? 3, 2) : factLines ?? 3, overflow: TextOverflow.ellipsis),
                  if (under) trailing!,
                ],
              ),
        trailing: switch (end) {
          [] => null,
          [final one] => one,
          _ => Row(mainAxisSize: MainAxisSize.min, spacing: 8, children: end),
        },
        // Beside the page it opens a row is marked; while rows are picked the circles say which.
        selected: selected && !context.isPhone && !picking,
        focusNode: listed?.focusNode,
        onTap: opens ? listed?.press ?? onPressed : onPressed,
      ),
    );
    return faced ? Padding(padding: edge, child: row) : row;
  }
}

/// What stands at a row's end, under each other; large text sets it on a line of its own under the row's words.
class _Ends extends StatelessWidget {
  const _Ends(this.parts);

  final List<Widget> parts;

  @override
  Widget build(BuildContext context) => largeText(context)
      ? Wrap(spacing: 10, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: parts)
      : Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: 4,
          // One alone keeps to the line of the row's name.
          children: [...parts, if (parts.length == 1) const SizedBox(height: 18)],
        );
}

/// Rows that come and go: in a section they are its rows.
class _Rows<T> extends StatelessWidget implements _HasRows {
  const _Rows(this.items, {required this.keyOf, required this.builder});

  final List<T> items;
  final Object? Function(T item) keyOf;
  final RawAnimatedRowBuilder<T> builder;

  @override
  List<Widget> rowsIn(BuildContext context) => [
    for (final item in items) KeyedSubtree(key: ValueKey(keyOf(item)), child: Builder(builder: (context) => builder(context, item))),
  ];

  @override
  Widget build(BuildContext context) => GlassAnimatedRows<T>(
    items: items,
    keyOf: keyOf,
    itemBuilder: (context, item) => _About(item, child: builder(context, item)),
  );
}

/// What the row built here is about.
class _About extends InheritedWidget {
  const _About(this.item, {required super.child});

  final Object? item;

  static Object? of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_About>()?.item;

  @override
  bool updateShouldNotify(_About old) => item != old.item;
}

/// Names and what they are, a row each.
class _Terms extends StatelessWidget implements _HasRows {
  const _Terms(this.terms);

  final List<(String, String, VoidCallback?)> terms;

  @override
  List<Widget> rowsIn(BuildContext context) => [
    for (final (name, value, onPressed) in terms)
      GlassListRow(title: Text(name), additionalInfo: Text(value), accessory: onPressed == null ? GlassRowAccessory.none : GlassRowAccessory.chevron, onTap: onPressed),
  ];

  @override
  Widget build(BuildContext context) => GlassListSection(margin: EdgeInsets.zero, children: rowsIn(context));
}

/// Lines that unfold, a row each.
class _Folds extends StatelessWidget implements _HasRows {
  const _Folds(this.folds);

  final List<({String title, String facts, Widget child})> folds;

  @override
  List<Widget> rowsIn(BuildContext context) => [
    for (final (:title, :facts, :child) in folds)
      GlassDisclosure(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title),
            Text(facts, style: context.kit.text(context).quiet),
          ],
        ),
        children: [Padding(padding: _inset(context), child: child)],
      ),
  ];

  @override
  Widget build(BuildContext context) => GlassListSection(margin: EdgeInsets.zero, children: rowsIn(context));
}

/// The room between a card's edge and what isn't a row on it.
EdgeInsets _inset(BuildContext context) =>
    GlassDevice.of(context) == GlassDevice.desktop ? const EdgeInsets.symmetric(horizontal: 12, vertical: 8) : const EdgeInsets.symmetric(horizontal: 20, vertical: 14);

/// [child] as something in a list's card: with a row's room beside it, unless it has that of its own.
Widget _inCard(BuildContext context, Widget child) => switch (child) {
  _Bleeds() || FileDropTarget() => child,
  // A Mac's settings are rows like the others, whatever sets them; that says the name too.
  SettingLine(:final name, :final control) when GlassDevice.of(context) == GlassDevice.desktop && !largeText(context) => GlassListRow(
    title: ExcludeSemantics(child: Text(name)),
    trailing: control,
  ),
  _ => Padding(
    padding: EdgeInsets.symmetric(horizontal: _inset(context).left),
    child: _HasRoom(child: child),
  ),
};

/// Whether what is built here has a row's room beside it already.
class _HasRoom extends InheritedWidget {
  const _HasRoom({required super.child});
  static bool of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_HasRoom>() != null;
  @override
  bool updateShouldNotify(_HasRoom old) => false;
}

/// Rows that belong together, a line between two of them.
class _Together extends StatelessWidget implements _Bleeds {
  const _Together(this.rows);

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final has = _HasRoom.of(context), line = context.kit.rule(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, row) in rows.indexed) ...[
          if (i > 0) has ? line : _inCard(context, line),
          if (has) row else _inCard(context, row),
        ],
      ],
    );
  }
}

/// A title over a card, and what stands at its end.
class _Head extends StatelessWidget {
  const _Head(this.title, {this.end});

  final String title;
  final Widget? end;

  @override
  Widget build(BuildContext context) => end == null
      ? Text(title)
      : Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          spacing: 8,
          children: [
            Expanded(child: Text(title)),
            DefaultTextStyle.merge(
              style: const TextStyle(fontWeight: FontWeight.w400, fontFeatures: [FontFeature.tabularFigures()]),
              child: end!,
            ),
          ],
        );
}

/// A part of a page under its title: rows on a list's card, or what else [child] is.
class _Section extends StatelessWidget {
  const _Section({required this.title, this.end, this.bare = false, required this.child});

  final String title;
  final Widget? end;

  /// Whether what is in it has cards of its own.
  final bool bare;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final head = _Head(title, end: end), part = child;
    if (bare) {
      final desk = GlassDevice.of(context) == GlassDevice.desktop, text = context.kit.text(context);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // As a list's section has its title.
          Padding(
            padding: EdgeInsets.fromLTRB(_inset(context).left, desk ? 14 : 9.4, _inset(context).left, desk ? 8 : 8.9),
            child: Semantics(
              header: true,
              child: DefaultTextStyle.merge(
                // As high in its line as a list's section has its title: the two may stand beside each other.
                style: text.name.copyWith(color: desk ? null : text.faint, leadingDistribution: TextLeadingDistribution.even),
                child: head,
              ),
            ),
          ),
          part,
          const SizedBox(height: 17.5),
        ],
      );
    }
    return GlassListSection(
      margin: EdgeInsets.zero,
      header: head,
      children: switch (part) {
        _HasRows() => (part as _HasRows).rowsIn(context),
        Lines(:final lines) => [for (final line in lines) _inCard(context, line)],
        // A table's rows keep that room beside their words themselves.
        _HoursTable() => [Padding(padding: EdgeInsets.symmetric(vertical: _inset(context).top), child: part)],
        _ => [Padding(padding: _inset(context), child: part)],
      },
    );
  }
}

/// A plain card on the page, as wide as a list's: content, not glass.
class _Card extends StatelessWidget {
  const _Card({this.room = 17.5, required this.child});

  /// The room under it, and over it.
  final double room;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final inset = GlassDevice.of(context) == GlassDevice.desktop ? const EdgeInsets.all(12) : const EdgeInsets.symmetric(horizontal: 20, vertical: 16);
    // An inspector is a pane already: what is in it needs no card.
    if (StintPane.of(context) == StintPaneKind.side) return StintRoom(padding: inset, child: child);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: room),
      child: GlassCard(shadow: false, padding: EdgeInsets.zero, child: StintRoom(padding: inset, child: child)),
    );
  }
}
