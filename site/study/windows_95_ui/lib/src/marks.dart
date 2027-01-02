part of '../stint_windows_95.dart';

/// A teammate: a person by their letters, an agent as a small computer.
class _Face extends StatelessWidget {
  const _Face(this.who, {this.size = 36, this.named = true}) : more = 0;

  /// The face for [more] of a team, who have no room beside the others.
  const _Face.more(this.more, {this.size = 36})
    : who = '',
      named = true;

  final String who;
  final int more;
  final double size;

  /// Whether a screen reader says whose it is; not where the name stands beside
  /// it.
  final bool named;

  @override
  Widget build(BuildContext context) {
    final name = nameOnFace(context, who, more: more);
    final letters = initialsOf(context.words.avatarName(name));
    final isAgent = agentOf(who) != null;
    // In 16 pixels there is no room for letters.
    final width = context.px(size < 30 ? 24 : 32);
    return ExcludeSemantics(
      excluding: !named,
      child: size < 20 && more == 0
          ? _Drawing(
              isAgent ? _Pictures.agent : _Pictures.person,
              label: name,
            )
          : isAgent
          ? Win95Avatar.agent(
              initials: letters,
              size: width,
              semanticLabel: name,
            )
          : Win95Avatar(initials: letters, size: width, semanticLabel: name),
    );
  }
}

/// How much is new, at the end of a row.
class _Count extends StatelessWidget {
  const _Count(this.count, {this.label});

  final int count;

  /// The same in words.
  final String? label;

  @override
  Widget build(BuildContext context) =>
      Win95Badge(context.words.number(count), semanticLabel: label);
}

/// The square of a teammate's or a project's part of a bar.
class _Swatch extends StatelessWidget {
  const _Swatch(this.at);

  final int at;

  @override
  Widget build(BuildContext context) =>
      ExcludeSemantics(child: Win95Swatch(at));
}

/// A sign on a raised square.
class _Tile extends StatelessWidget {
  const _Tile(this.icon);

  final Win95IconData icon;

  @override
  Widget build(BuildContext context) => _Raised(
    size: (32, 32),
    child: Center(child: Win95Icon(icon)),
  );
}

/// A surface as high as a button: a card that is lifted, the square under a sign.
class _Raised extends StatelessWidget {
  const _Raised({this.size, required this.child});

  final (int, int)? size;
  final Widget child;

  @override
  Widget build(BuildContext context) => Win95Paint(
    size: size,
    painter: (canvas) => canvas
      ..rect(0, 0, canvas.width, canvas.height, context.look.colors.face)
      ..edge(Win95Edge.window, context.look.colors),
    child: child,
  );
}

/// The folder of a project.
class _Folder extends StatelessWidget {
  const _Folder({this.large = true});

  final bool large;

  @override
  Widget build(BuildContext context) => large
      ? const Win95Picture(Win95Pictures.folder)
      : const _Drawing(_Pictures.folder);
}

/// A small picture beside words, which grows with them.
class _Drawing extends StatelessWidget {
  const _Drawing(this.picture, {this.label});

  final Win95PictureData picture;

  /// What a screen reader says for it.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final grid = Win95Grid.of(context);
    final atFirst = Win95Grid(
      pixelSize: Win95Theme.of(context).pixelSize,
      devicePixelRatio: grid.devicePixelRatio,
    );
    // A button and a row enlarge their picture themselves.
    final times = grid.devicePixels > atFirst.devicePixels
        ? 1
        : context.kit.faceGrowth(context).round();
    final drawn = Win95Picture(picture, semanticLabel: label);
    return times == 1
        ? drawn
        : Win95GridScope(
            grid: grid.enlarged(times),
            child: drawn,
          );
  }
}

/// What [child] does when it is pressed, and dots round it while it has the
/// focus.
class _Press extends StatelessWidget {
  const _Press({
    required this.onPressed,
    required this.label,
    this.expanded,
    required this.child,
  });

  final VoidCallback? onPressed;
  final String label;
  final bool? expanded;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    expanded: expanded,
    child: RawButton(
      onPressed: onPressed,
      semanticLabel: label,
      mouseCursor: SystemMouseCursors.basic,
      child: ExcludeSemantics(child: child),
      builder: (context, states, child) => Win95Paint(
        foregroundPainter: (canvas) {
          if (!states.contains(WidgetState.focused)) return;
          canvas.dots(
            0,
            0,
            canvas.width,
            canvas.height,
            context.look.colors.text,
          );
        },
        child: child!,
      ),
    ),
  );
}

/// A button with a sign for its words, which a pointer brings up beside it. A
/// [bare] one is the sign alone: at a row's end, beside a heading.
class _IconAct extends StatelessWidget {
  const _IconAct({
    required this.icon,
    required this.label,
    required this.act,
    this.hint,
    this.bare = false,
    this.besideField = false,
    this.badge,
  });

  final Win95IconData icon;
  final String label;
  final String? hint;
  final VoidCallback? act;

  /// Whether it has no edge but under the pointer; in the bar over a page each has
  /// one.
  final bool bare;

  /// Whether it is as high as the field it stands beside, not as a button.
  final bool besideField;
  final (int, String)? badge;

  @override
  Widget build(BuildContext context) {
    final news = switch (badge) {
      (final count, final words) when count > 0 => (count, words),
      _ => null,
    };
    final inBar = _Bar.holds(context);
    Widget button = bare && !inBar
        ? _Press(
            onPressed: act,
            label: label,
            child: SizedBox.square(
              dimension: context.inHand
                  ? math.max(40, context.px(28))
                  : context.px(24),
              child: Center(child: Win95Icon(icon)),
            ),
          )
        : Win95IconButton(
            onPressed: act,
            icon: Win95Icon(icon),
            semanticLabel: label,
            style: inBar
                ? null
                : Win95Style(
                    minimumSize: WidgetStatePropertyAll(
                      Size.square(
                        Win95Theme.isTouched(context)
                            ? math.max(40, context.px(30))
                            : context.px(besideField ? 24 : 20),
                      ),
                    ),
                  ),
          );
    if (news case (final count, final words)) {
      button = MergeSemantics(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            button,
            PositionedDirectional(
              top: -context.px(6),
              end: -context.px(6),
              child: IgnorePointer(child: _Count(count, label: words)),
            ),
          ],
        ),
      );
    }
    return Win95Tooltip(message: hint ?? label, child: button);
  }
}

/// What a part of a page stands on: a box, a list round its rows, or nothing
/// where what it holds has edges of its own.
enum _GroundOf { box, list, none }

class _Ground extends InheritedWidget {
  const _Ground(this.ground, {required super.child});

  final _GroundOf ground;

  static _GroundOf of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Ground>()?.ground ??
      _GroundOf.box;

  @override
  bool updateShouldNotify(_Ground old) => ground != old.ground;
}

/// A part of a page under its title.
class _Section extends StatelessWidget {
  const _Section(this.title, {this.end, this.ground, required this.child});

  final String title;
  final Widget? end;
  final _GroundOf? ground;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final asked = this.ground ?? _Ground.of(context);
    final ground = asked == _GroundOf.box && _InWindow.of(context)
        ? _GroundOf.none
        : asked;
    // The line of a box holds its title, where nothing stands beside it and there
    // is room for all of it.
    final isShort =
        !context.inHand ||
        widthOfAll(context, [
              TextSpan(text: title),
            ], context.look.textTheme.body) <
            MediaQuery.sizeOf(context).width - context.px(52);
    if (ground == _GroundOf.box && end == null && isShort) {
      return Win95GroupBox(
        label: Semantics(header: true, child: KitText(title)),
        child: child,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Heading(title, end: end),
        switch (ground) {
          _GroundOf.box => Win95GroupBox(child: child),
          _GroundOf.list => Win95List(children: [child]),
          _GroundOf.none => child,
        },
      ],
    );
  }
}

/// The title over a list: on a desk a plain label, as a dialog has it, and in the
/// hand bold, with a line after it.
class _Heading extends StatelessWidget {
  const _Heading(this.title, {this.end});

  final String title;
  final Widget? end;

  @override
  Widget build(BuildContext context) {
    if (context.inHand) {
      return Win95SectionHeader(title: Text(title), trailing: end);
    }
    final text = context.kit.text(context);
    return Padding(
      padding: EdgeInsets.only(bottom: context.px(4)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: context.px(8),
        children: [
          Flexible(
            child: Semantics(
              header: true,
              child: KitText(title, style: text.row),
            ),
          ),
          if (end case final end?)
            DefaultTextStyle.merge(style: text.quiet, child: end),
        ],
      ),
    );
  }
}

/// A box round [child], or no more than it in a window of its own, unless it
/// is [always] one.
class _Plate extends StatelessWidget {
  const _Plate({this.always = false, required this.child});

  final bool always;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      !always && _InWindow.of(context) ? child : Win95GroupBox(child: child);
}

/// Round what stands in a window of its own already: its parts draw no box.
class _InWindow extends InheritedWidget {
  const _InWindow({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InWindow>() != null;

  @override
  bool updateShouldNotify(_InWindow oldWidget) => false;
}

/// A row of a list: a mark, its words, and at its end a word or a button with a
/// press of its own.
class _Row extends StatelessWidget {
  const _Row({
    super.key,
    this.leading,
    this.trailing,
    this.act,
    this.selected = false,
    required this.onPressed,
    required this.title,
    this.facts,
  });

  final Widget? leading, trailing;
  final Widget? act;
  final bool selected;
  final VoidCallback? onPressed;
  final Widget title;
  final Widget? facts;

  @override
  Widget build(BuildContext context) => StintRow(
    control: switch (act) {
      final act? => Padding(
        padding: EdgeInsetsDirectional.only(end: context.px(6)),
        child: act,
      ),
      null => null,
    },
    row: Win95ListTile(
      leading: leading,
      title: title,
      description: facts,
      trailing: act == null
          ? trailing
          : Row(
              mainAxisSize: MainAxisSize.min,
              spacing: context.px(8),
              children: [?trailing, const StintRowSpace()],
            ),
      isSelected: selected,
      onPressed: onPressed,
      // A button with words, which may have the default's ring, needs air.
      style: act is IntrinsicWidth && Win95Theme.isTouched(context)
          ? Win95Style(
              minimumSize: WidgetStatePropertyAll(Size(0, context.px(56))),
            )
          : null,
    ),
  );
}

/// One of a few [names]: buttons in a row, or a pop-up menu where they have no
/// room.
class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    this.menuLabel,
    required this.names,
    this.short,
    this.said,
    required this.open,
    this.wide = false,
    required this.onChanged,
  });

  final String label;

  /// What the pop-up menu is called, if not [label].
  final String? menuLabel;
  final List<String> names;

  /// The names where there is no room for [names].
  final List<String>? short;

  /// What a screen reader says for each, if not its name.
  final List<String>? said;
  final int open;

  /// Whether the buttons share all the room there is.
  final bool wide;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final style = context.look.textTheme.body;
    double widthOf(List<String> names) =>
        names.length *
        ([
              for (final name in names)
                widthOfAll(context, [TextSpan(text: name)], style),
            ].reduce(math.max) +
            context.px(14));
    return LayoutBuilder(
      builder: (context, box) {
        final names = switch (short) {
          final short? when widthOf(this.names) > box.maxWidth => short,
          _ => this.names,
        };
        if (widthOf(names) > box.maxWidth) {
          final menu = Win95Select<int>(
            semanticLabel: menuLabel ?? label,
            value: open < 0 ? null : open,
            items: [
              for (final (i, name) in names.indexed)
                Win95SelectItem(value: i, label: name),
            ],
            onChanged: onChanged,
          );
          return wide ? SizedBox(width: box.maxWidth, child: menu) : menu;
        }
        final buttons = Win95SegmentedControl<int>(
          semanticLabel: label,
          expand: wide,
          segments: [
            for (final (i, name) in names.indexed)
              Win95Segment(value: i, label: name, semanticLabel: said?[i]),
          ],
          value: open,
          onChanged: onChanged,
        );
        return wide
            ? buttons
            : Align(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: 1,
                heightFactor: 1,
                child: buttons,
              );
      },
    );
  }
}

/// Keeps what is written in a field that has no [controller].
class _Written extends StatefulWidget {
  const _Written({this.controller, this.value, required this.builder});

  final TextEditingController? controller;
  final String? value;
  final Widget Function(TextEditingController controller) builder;

  @override
  State<_Written> createState() => _WrittenState();
}

class _WrittenState extends State<_Written> {
  late final _own = TextEditingController(text: widget.value);

  @override
  void dispose() {
    if (widget.controller == null) _own.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(widget.controller ?? _own);
}

/// A few days' minutes as columns, how many over each; an empty day is a line.
/// With [onPressed] a day can be picked.
class _DayBars extends StatelessWidget {
  const _DayBars({
    required this.label,
    required this.names,
    required this.minutes,
    required this.lit,
    this.height = 84,
    this.onPressed,
  });

  final String label;
  final List<String> names;
  final List<int> minutes;

  /// The day that is lit.
  final int lit;

  /// The height of the longest, in pixels.
  final int height;
  final ValueChanged<int>? onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.look.textTheme, c = context.look.colors;
    final w = context.words;
    final most = math.max(1, minutes.reduce(math.max));
    final quiet = t.caption.copyWith(color: c.secondaryText);
    Widget word(String text, TextStyle style) => KitText(
      text,
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.visible,
      textAlign: TextAlign.center,
      style: style,
    );
    final value = t.caption.copyWith(color: c.text);
    bool fits(Iterable<String> words, TextStyle style, double room) =>
        words.every(
          (word) => widthOfAll(context, [TextSpan(text: word)], style) < room,
        );
    Widget column(int i, {required String name, required bool isSaid}) =>
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: context.px(3),
          children: [
            word(minutes[i] == 0 || !isSaid ? '' : w.hours(minutes[i]), value),
            Win95Paint(
              minSize: (
                0,
                minutes[i] == 0 ? 1 : math.max(5, height * minutes[i] ~/ most),
              ),
              painter: (canvas) {
                final width = canvas.width, height = canvas.height;
                final bar = i == lit
                    ? c.progress
                    : Color(c.isDark ? 0xFF1C7670 : 0xFF008080);
                canvas.rect(0, 0, width, height, c.darkShadow);
                if (height > 2) canvas.rect(1, 1, width - 2, height - 2, bar);
              },
            ),
            word(name, i == lit ? quiet.copyWith(color: c.text) : quiet),
          ],
        );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: LayoutBuilder(
        builder: (context, box) {
          final gap = context.px(6);
          final room = (box.maxWidth + gap) / names.length;
          // Large words: the days by their letters, and the hours of the lit one.
          final shown = fits(names, quiet, room) ? names : w.weekdayLetters;
          final all = fits(minutes.map(w.hours), value, room);
          return Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: gap,
            children: [
              for (final (i, name) in names.indexed)
                Expanded(
                  child: switch ((
                    w.said(name, w.duration(minutes[i])),
                    column(i, name: shown[i], isSaid: all || i == lit),
                  )) {
                    (final said, final column) when onPressed == null =>
                      Semantics(
                        container: true,
                        label: said,
                        child: ExcludeSemantics(child: column),
                      ),
                    (final said, final column) => Semantics(
                      selected: i == lit,
                      child: _Press(
                        label: said,
                        onPressed: () => onPressed!(i),
                        child: column,
                      ),
                    ),
                  },
                ),
            ],
          );
        },
      ),
    );
  }
}

/// How long everybody worked on each project: a table with lines between its
/// columns, and the sums under it.
class _HoursTable extends StatelessWidget {
  const _HoursTable({
    required this.label,
    required this.head,
    required this.rows,
    required this.total,
  });

  final String label;
  final List<String> head;
  final List<List<String>> rows;
  final List<String> total;

  @override
  Widget build(BuildContext context) {
    final t = context.look.textTheme, c = context.look.colors;
    Widget cell(String text, int column, TextStyle style) => Padding(
      padding: EdgeInsets.symmetric(
        horizontal: context.px(6),
        vertical: context.px(3),
      ),
      child: KitText(
        text,
        textAlign: column == 0 ? TextAlign.start : TextAlign.end,
        style: style,
      ),
    );
    final words = t.body.copyWith(color: c.text);
    final quiet = t.caption.copyWith(color: c.secondaryText);
    TableRow line(List<String> texts, TextStyle style, {bool over = true}) =>
        TableRow(
          decoration: over
              ? BoxDecoration(
                  border: Border(
                    top: BorderSide(color: c.divider, width: context.px(1)),
                  ),
                )
              : null,
          children: [
            for (final (i, text) in texts.indexed) cell(text, i, style),
          ],
        );
    return Win95List(
      semanticLabel: label,
      children: [
        Table(
          columnWidths: const {0: FlexColumnWidth(1.4)},
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          children: [
            line(head, quiet, over: false),
            for (final row in rows) line(row, words),
            line(total, t.body.copyWith(color: c.text)),
          ],
        ),
      ],
    );
  }
}

/// The bar over a page in the hand. It has its own size for the buttons in it.
class _Bar extends InheritedWidget {
  const _Bar({required super.child});

  static bool holds(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Bar>() != null;

  @override
  bool updateShouldNotify(_Bar old) => false;
}
