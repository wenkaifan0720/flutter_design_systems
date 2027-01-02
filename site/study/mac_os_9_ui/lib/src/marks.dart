part of '../stint_mac_os_9.dart';

/// A teammate: a person by their letters, an agent as a small computer.
class _Face extends StatelessWidget {
  const _Face(this.who, {this.size = 36, this.named = true}) : more = 0;

  /// The face for [more] of a team, who have no room beside the others.
  const _Face.more(this.more, {this.size = 36}) : who = '', named = true;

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
    // Mac OS 9 draws its pictures in 16 pixels and in 32; letters fit between.
    final pixels = size < 20
        ? 16
        : size < 30
        ? 24
        : 32;
    final width = context.px(pixels);
    return ExcludeSemantics(
      excluding: !named,
      child: agentOf(who) == null
          ? MacOs9Avatar(initials: letters, size: width, semanticLabel: name)
          : MacOs9Avatar.agent(
              initials: letters,
              size: width,
              semanticLabel: name,
            ),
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
      MacOs9Badge(context.words.number(count), semanticLabel: label);
}

/// The square of a teammate's or a project's part of a bar.
class _Swatch extends StatelessWidget {
  const _Swatch(this.at);

  final int at;

  @override
  Widget build(BuildContext context) =>
      ExcludeSemantics(child: MacOs9Swatch(at));
}

/// A sign on a raised square.
class _Tile extends StatelessWidget {
  const _Tile(this.icon);

  final MacOs9IconData icon;

  @override
  Widget build(BuildContext context) => _Raised(
    size: (32, 32),
    child: Center(child: MacOs9Icon(icon)),
  );
}

/// A surface as high as a button, in a black line: a card that is lifted, the
/// square under a sign.
class _Raised extends StatelessWidget {
  const _Raised({this.size, required this.child});

  final (int, int)? size;
  final Widget child;

  @override
  Widget build(BuildContext context) => MacOs9Paint(
    size: size,
    painter: (canvas) {
      final s = context.look.colors.shades;
      final w = canvas.width, h = canvas.height;
      canvas
        ..rect(0, 0, w, h, s[13])
        ..rect(1, 1, w - 2, 1, s[15])
        ..rect(1, 1, 1, h - 2, s[15])
        ..rect(1, h - 2, w - 2, 1, s[9])
        ..rect(w - 2, 1, 1, h - 2, s[9])
        ..outline(0, 0, w, h, s[0]);
    },
    child: child,
  );
}

/// Colours for the folders of the projects, in the order they come.
final _projectAccents = [
  MacOs9Accent.violet,
  MacOs9Accent.from(const Color(0xFF99CC99)),
  MacOs9Accent.from(const Color(0xFFFFCC66)),
  MacOs9Accent.from(const Color(0xFF66CCCC)),
  MacOs9Accent.from(const Color(0xFFFF99CC)),
  MacOs9Accent.from(const Color(0xFFFF9966)),
  MacOs9Accent.from(const Color(0xFF99CCFF)),
  MacOs9Accent.from(const Color(0xFFCCCC99)),
];

MacOs9Accent _accentOf(BuildContext context, String project) {
  final own = context.crew.signOf(project)?.sign;
  final at = own == null
      ? math.max(0, everyProject.indexWhere((p) => p.id == project))
      : own + 3;
  return _projectAccents[at % _projectAccents.length];
}

/// A project: its folder, in a colour of its own.
class _Folder extends StatelessWidget {
  const _Folder(this.project, {this.large = true});

  final String project;
  final bool large;

  @override
  Widget build(BuildContext context) => _Picture(
    large ? _largeFolder : _folder,
    accent: _accentOf(context, project),
  );
}

/// What [child] does when it is pressed, and a line round it while it has the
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
      builder: (context, states, child) => MacOs9Paint(
        foregroundPainter: (canvas) {
          if (!states.contains(WidgetState.focused)) return;
          canvas.outline(
            0,
            0,
            canvas.width,
            canvas.height,
            context.look.colors.focus,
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

  final MacOs9IconData icon;
  final String label;
  final String? hint;
  final VoidCallback? act;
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
    Widget button = bare
        ? _Press(
            onPressed: act,
            label: label,
            child: SizedBox.square(
              dimension: context.inHand
                  ? math.max(40, context.px(28))
                  : context.px(24),
              child: Center(child: MacOs9Icon(icon)),
            ),
          )
        : MacOs9IconButton(
            onPressed: act,
            icon: MacOs9Icon(icon),
            semanticLabel: label,
            style: MacOs9Style(
              minimumSize: WidgetStatePropertyAll(
                Size.square(
                  MacOs9Theme.isTouched(context)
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
    return MacOs9Tooltip(message: hint ?? label, child: button);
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
      return MacOs9GroupBox(label: Text(title), child: child);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MacOs9SectionHeader(title: Text(title), trailing: end),
        switch (ground) {
          _GroundOf.box => MacOs9GroupBox(child: child),
          _GroundOf.list => MacOs9List(children: [child]),
          _GroundOf.none => child,
        },
      ],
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
      !always && _InWindow.of(context) ? child : MacOs9GroupBox(child: child);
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
    row: MacOs9ListTile(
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
      style: act is IntrinsicWidth && MacOs9Theme.isTouched(context)
          ? MacOs9Style(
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
          final menu = MacOs9Select<int>(
            semanticLabel: menuLabel ?? label,
            value: open < 0 ? null : open,
            items: [
              for (final (i, name) in names.indexed)
                MacOs9SelectItem(value: i, label: name),
            ],
            onChanged: onChanged,
          );
          return wide ? SizedBox(width: box.maxWidth, child: menu) : menu;
        }
        final buttons = MacOs9SegmentedControl<int>(
          semanticLabel: label,
          expand: wide,
          segments: [
            for (final (i, name) in names.indexed)
              MacOs9Segment(value: i, label: name, semanticLabel: said?[i]),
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
            MacOs9Paint(
              minSize: (
                0,
                minutes[i] == 0 ? 1 : math.max(5, height * minutes[i] ~/ most),
              ),
              painter: (canvas) {
                final width = canvas.width, height = canvas.height;
                final bar = i == lit ? c.accent.dark : c.accent.light;
                canvas.rect(0, 0, width, height, c.shades[c.isDark ? 12 : 0]);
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
    final words = t.list.copyWith(color: c.text);
    final quiet = t.caption.copyWith(color: c.secondaryText);
    TableRow line(List<String> texts, TextStyle style, {bool over = true}) =>
        TableRow(
          decoration: over
              ? BoxDecoration(
                  border: Border(
                    top: BorderSide(color: c.shades[11], width: context.px(1)),
                  ),
                )
              : null,
          children: [
            for (final (i, text) in texts.indexed) cell(text, i, style),
          ],
        );
    return MacOs9List(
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
