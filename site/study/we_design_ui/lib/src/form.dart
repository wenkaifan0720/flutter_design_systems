part of '../stint_we_design.dart';

/// A row of a list or a form. In a [_Group] it stands with the others; alone it
/// is a group of its own, and on white its words begin where the others do.
class _Cell extends StatelessWidget {
  const _Cell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => _InList.of(context)
      ? child
      : _OnWhite.of(context) && !_OnWhite.sheetOf(context)
      ? StintRow(
          reach: const EdgeInsets.symmetric(horizontal: _side),
          row: child,
        )
      : _Group(children: [child]);
}

/// Fields that belong together, one under the other in the same group.
class _Fields extends StatelessWidget {
  const _Fields(this.fields);

  final List<Widget> fields;

  @override
  Widget build(BuildContext context) => _InList.of(context)
      ? Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: _apart(fields),
        )
      : _Group(children: fields);
}

List<Widget> _apart(List<Widget> cells) => [
  for (final (i, cell) in cells.indexed) ...[
    if (i > 0) const _Rule(inset: _side, reach: false),
    cell,
  ],
];

/// Rows on white with thin lines between them: from edge to edge on a phone, a
/// block on a wider page and in a sheet. On white already they stand on it.
class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => _OnWhite.sheetOf(context)
      ? _InList(child: WeListGroup(inset: true, children: children))
      : _OnWhite.of(context)
      ? StintRow(
          reach: const EdgeInsets.symmetric(horizontal: _side),
          row: _InList(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: _apart(children),
            ),
          ),
        )
      : _Across(
          child: _InList(
            child: WeListGroup(inset: !context.isPhone, children: children),
          ),
        );
}

/// A form: its fields are rows of one group, and what is none of them, a
/// question with its answers or the two ways out, stands under it.
class _Form extends StatelessWidget {
  const _Form(this.parts);

  final List<Widget> parts;

  static bool _isCell(Widget part) => switch (part) {
    _Cell() || _Fields() || _Row() || _StartsWith() || FileDropTarget() => true,
    Column(:final children) => children.any(_isCell),
    _ => false,
  };

  static Iterable<Widget> _cellsOf(Widget part) => switch (part) {
    _Fields(:final fields) => fields.expand(_cellsOf),
    Column(:final children) => children.expand(_cellsOf),
    _ when _isCell(part) => [part],
    // What is wrong with the fields over it.
    _ => [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: _side, vertical: 8),
        child: part,
      ),
    ],
  };

  @override
  Widget build(BuildContext context) {
    final groups = <Widget>[];
    var cells = <Widget>[];
    void close() {
      if (cells.isEmpty) return;
      groups.add(_Group(children: cells));
      cells = [];
    }

    for (final part in parts) {
      if (_isCell(part)) {
        cells.addAll(_cellsOf(part));
      } else {
        close();
        groups.add(part);
      }
    }
    close();
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: groups,
    );
  }
}

/// A choice in a line of words has their size.
WeStyle _asWords(BuildContext context) => WeStyle(
  textStyle: WidgetStatePropertyAll(
    TextStyle(
      fontSize: context.type.body.fontSize,
      height: context.type.body.height,
    ),
  ),
  padding: const WidgetStatePropertyAll(
    EdgeInsets.symmetric(horizontal: 8, vertical: 4),
  ),
);

/// A name in the column of the fields' names, and what else than a field there
/// is to answer it with. Large words have the name over it.
class _Named extends StatelessWidget {
  const _Named(this.name, {required this.child});

  final String name;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final style = context.type.body;
    final words = ExcludeSemantics(child: Text(name, style: style));
    final over = MediaQuery.textScalerOf(context).scale(style.fontSize!) > 21;
    final child = WeTheme(
      data: context.look.copyWith(
        chipStyle: _asWords(context),
        segmentedStyle: _asWords(context),
      ),
      child: this.child,
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: name,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: context.isDesktop ? 44 : 56),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: _side,
            vertical: context.isDesktop ? 4 : 8,
          ),
          child: over
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [words, child],
                )
              : Row(
                  children: [
                    SizedBox(
                      width: 105,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: words,
                      ),
                    ),
                    Expanded(child: child),
                  ],
                ),
        ),
      ),
    );
  }
}

/// The lines of a section on white, each as high as a row.
class _Lines extends StatelessWidget {
  const _Lines(this.lines);

  final List<Widget> lines;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, line) in lines.indexed) ...[
        if (i > 0) const _Rule(),
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: context.isDesktop ? 44 : 56),
          child: line,
        ),
      ],
    ],
  );
}

/// A row of a list: a task, a project, a person.
class _Row extends StatelessWidget {
  const _Row({
    super.key,
    this.leading,
    required this.title,
    required this.titleLines,
    this.facts,
    this.factLines,
    this.trailing,
    this.act,
    required this.selected,
    this.onPressed,
    this.onHold,
  });

  final Widget? leading, trailing, act;
  final String title;
  final String? facts;
  final int titleLines;
  final int? factLines;
  final bool selected;
  final VoidCallback? onPressed, onHold;

  @override
  Widget build(BuildContext context) {
    final end = [?trailing, if (act case final act?) StintRowKey(child: act)];
    final row = StintWholeRow(
      child: WeListTile(
        // Part of the row to a screen reader, as its words are.
        leading: onHold == null
            ? leading
            : Semantics(onLongPress: onHold, child: leading),
        title: Text(
          title,
          maxLines: titleLines,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: facts == null
            ? null
            : Text(
                facts!,
                maxLines: factLines ?? 3,
                overflow: TextOverflow.ellipsis,
                style: context.type.secondary,
              ),
        trailing: switch (end) {
          [] => null,
          [final one] => one,
          _ => Row(mainAxisSize: MainAxisSize.min, spacing: 8, children: end),
        },
        selected: selected,
        onTap: onPressed,
      ),
    );
    return _Cell(child: row);
  }
}

/// A field that starts with [value] and keeps its own words.
class _StartsWith extends StatefulWidget {
  const _StartsWith(this.value, {required this.builder});

  final String value;
  final Widget Function(BuildContext context, TextEditingController controller)
  builder;

  @override
  State<_StartsWith> createState() => _StartsWithState();
}

class _StartsWithState extends State<_StartsWith> {
  late final controller = TextEditingController(text: widget.value);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, controller);
}
