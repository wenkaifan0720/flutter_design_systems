part of '../stint_ledger.dart';

/// The sizes of the words are those of Ledger's own scale; nothing on a page is outside
/// them.
///
/// The clock 60; a page's title 38, on a phone the 24 of a bar; the book's name, a
/// sheet's title and a figure 28, its unit six tenths of that; the name of a thing 24; a
/// row, a key, a field and running words 15; hours in their columns 14, in the
/// typewriter face; the line under a name 13; what is small 12: a date, a note, a
/// count at a head's end; the capitals of a head 11, and the words under a phone's
/// signs.
LedgerThemeData _sized(LedgerThemeData t) {
  final row = t.rowTitle;
  LedgerStyle words(double line) => _rowWords(t, line);
  final key = LedgerStyle(
    textStyle: WidgetStatePropertyAll(TextStyle(fontSize: row.fontSize)),
  );
  final parts = t.components;
  return t.copyWith(
    meta: t.meta.copyWith(fontSize: 12, height: 16 / 12),
    navLink: t.navLink.copyWith(fontSize: row.fontSize),
    components: parts.copyWith(
      button: key.merge(parts.button),
      filledButton: key.merge(parts.filledButton),
      inkButton: key.merge(parts.inkButton),
      textButton: key.merge(parts.textButton),
      // Its ring stands 2 round it.
      segmentedControl: words(16)
          .merge(
            LedgerStyle(
              minimumSize: WidgetStatePropertyAll(Size(0, _keyHeight(t) - 4)),
            ),
          )
          .merge(parts.segmentedControl),
      toggleGroup: words(16).merge(_asHighAsAKey(t)).merge(parts.toggleGroup),
      textField: key.merge(parts.textField),
      select: key.merge(parts.select),
      tabs: words(20).merge(parts.tabs),
      emptyState: LedgerStyle(
        textStyle: WidgetStatePropertyAll(
          TextStyle(
            fontSize: t.sheetTitle.fontSize,
            height: t.sheetTitle.height,
          ),
        ),
      ).merge(parts.emptyState),
    ),
  );
}

/// What is pressed says its words as a row does, on a [line] so high.
LedgerStyle _rowWords(LedgerThemeData t, double line) => LedgerStyle(
  textStyle: WidgetStatePropertyAll(
    TextStyle(
      fontFamily: t.rowTitle.fontFamily,
      fontFamilyFallback: t.rowTitle.fontFamilyFallback,
      fontSize: t.rowTitle.fontSize,
      height: line / t.rowTitle.fontSize!,
      letterSpacing: 0,
    ),
  ),
);

/// How high every key stands, and a field with a frame: lower on a computer.
double _keyHeight(LedgerThemeData t) => t.density.height(40);

LedgerStyle _asHighAsAKey(LedgerThemeData t) =>
    LedgerStyle(minimumSize: WidgetStatePropertyAll(Size(0, _keyHeight(t))));

/// What the marks of a list take: the words after them begin on one line. On Today
/// they are the faces of who asks, who is at work, and the plan's rings.
const _markWidth = 28.0, _faceWidth = 36.0;

const _agentSigns = <String, IconData>{
  'quill': LucideIcons.feather,
  'tally': LucideIcons.tally5,
  'pin': LucideIcons.pin,
};

const _projectIcons = [
  LucideIcons.panelsTopLeft,
  LucideIcons.bookOpen,
  LucideIcons.shapes,
  LucideIcons.signpost,
  LucideIcons.printer,
];

/// The signs a new project can have.
const _projectSigns = [
  LucideIcons.leaf,
  LucideIcons.map,
  LucideIcons.camera,
  LucideIcons.palette,
  LucideIcons.bird,
  LucideIcons.trees,
  LucideIcons.megaphone,
  LucideIcons.store,
];

/// The ink the agents write in, so that nobody takes their lines for a person's:
/// blue, or where the book itself is written or sealed in blue, a plum.
Color _agentInk(LedgerThemeData t) {
  bool near(double hue, Color color, double least) {
    final chroma =
        math.max(color.r, math.max(color.g, color.b)) -
        math.min(color.r, math.min(color.g, color.b));
    if (chroma < .12) return false;
    final apart = (HSLColor.fromColor(color).hue - hue).abs();
    return math.min(apart, 360 - apart) < least;
  }

  final hue = const [224.0, 318.0, 24.0].firstWhere(
    (hue) => !near(hue, t.accent, 50) && !near(hue, t.textPrimary, 40),
    orElse: () => 318,
  );
  return HSLColor.fromAHSL(
    1,
    hue,
    t.isDark ? .68 : .56,
    t.isDark ? .77 : .38,
  ).toColor();
}

/// Whose hand the words under it are in. An agent writes in its own ink; what it
/// wrote is in the book's once Maya has [signed] it.
class _Hand extends InheritedWidget {
  const _Hand({
    required this.ink,
    this.signed = false,
    this.asks = false,
    required super.child,
  });

  final Color? ink;
  final bool signed;

  /// Whether the names under it are the questions of Today.
  final bool asks;

  static _Hand? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Hand>();

  @override
  bool updateShouldNotify(_Hand old) =>
      old.ink != ink || old.signed != signed || old.asks != asks;
}

/// The colour a teammate has in a bar: a person a shade of the book's inks, an
/// agent the agents' own.
Color _shadeOf(BuildContext context, String who) {
  final t = context.ledgerTheme;
  if (agentOf(who) != null) return _agentInk(t);
  final i = team.indexWhere((person) => person.id == who);
  return switch (i % 5) {
    0 => t.textPrimary,
    1 => t.accent,
    2 => Color.lerp(t.background, t.textPrimary, .5)!,
    3 => Color.lerp(t.background, t.accent, .5)!,
    _ => Color.lerp(t.background, t.textPrimary, .28)!,
  };
}

/// The colour a project has in a bar.
Color _projectShade(BuildContext context, String? project) {
  final t = context.ledgerTheme;
  final i = context.crew.c.everyProject.indexWhere((p) => p.id == project);
  return switch (math.max(0, i) % 4) {
    0 => t.textPrimary,
    1 => t.accent,
    2 => Color.lerp(t.background, t.textPrimary, .45)!,
    _ => Color.lerp(t.background, t.accent, .5)!,
  };
}

/// [text] in capitals, as the book's small heads are set.
String _capitals(BuildContext context, String text) =>
    upperCaseFor(text, Localizations.maybeLocaleOf(context));

/// [minutes] in whole hours, as a project's hours are counted.
int _whole(int minutes) => (minutes / 60).round() * 60;

/// A teammate's picture. People are round with their initials in ink, agents a
/// square stamp in their own ink.
class _Face extends StatelessWidget {
  const _Face(this.who, {this.size = 36}) : more = 0;

  /// The face for [more] of a team, who have no room beside the others.
  const _Face.more(this.more, {this.size = 36}) : who = '';

  final String who;
  final int more;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final name = nameOnFace(context, who, more: more), sign = _agentSigns[who];
    final ink = sign == null ? t.textPrimary : _agentInk(t);
    return Semantics(
      image: true,
      label: name,
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: size,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: sign == null ? t.surface : ink.withValues(alpha: .07),
              border: Border.all(
                color: sign == null ? t.borderStrong : ink,
                width: sign == null || size < 30 ? 1 : 1.5,
              ),
              borderRadius: BorderRadius.circular(
                sign == null ? size / 2 : math.max(3, size * .14),
              ),
            ),
            child: Center(
              child: sign == null
                  ? MediaQuery.withNoTextScaling(
                      child: Text(
                        initialsOf(name),
                        maxLines: 1,
                        softWrap: false,
                        style: t.initials.copyWith(
                          fontSize: size * .44,
                          height: 1,
                          color: ink,
                        ),
                      ),
                    )
                  : Icon(sign, size: size * .54, color: ink),
            ),
          ),
        ),
      ),
    );
  }
}

/// Maya's initials, as she puts them to an agent's entry.
class _Initials extends StatelessWidget {
  const _Initials();

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    return ExcludeSemantics(
      child: Text(
        context.words.mayaInitials,
        style: t.monogram.copyWith(
          fontSize: 19,
          height: 1,
          color: t.accentText,
        ),
      ),
    );
  }
}

/// A project's sign: in a row its line alone, over a page on a ring.
class _ProjectMark extends StatelessWidget {
  const _ProjectMark(this.project, {this.small = false});

  final String project;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final icon = switch (context.crew.signOf(project)) {
      (:final sign, hue: _)? => _projectSigns[sign],
      null =>
        _projectIcons[math.max(
          0,
          everyProject.indexWhere((p) => p.id == project),
        )],
    };
    return small
        ? SizedBox(
            width: _markWidth,
            child: Icon(
              icon,
              size: LedgerIconSize.i18,
              color: context.ledgerTheme.textSecondary,
            ),
          )
        : LedgerGlyph(Icon(icon));
  }
}

/// A button with a sign for its words, which stand beside it under a pointer.
class _IconAct extends StatelessWidget {
  const _IconAct({
    required this.icon,
    required this.label,
    required this.act,
    this.hint,
    this.small = false,
    this.past = 8,
  });

  final IconData icon;
  final String label;
  final String? hint;
  final VoidCallback? act;
  final bool small;

  /// How far a [small] one reaches past its line's end, so that its sign stands
  /// on the page's edge, as words do.
  final double past;

  @override
  Widget build(BuildContext context) {
    final key = LedgerTooltip(
      message: hint ?? label,
      child: LedgerIconButton(
        Icon(icon),
        semanticLabel: label,
        size: small ? LedgerIconButtonSize.small : LedgerIconButtonSize.medium,
        tapAlignment: small
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.center,
        onPressed: act,
      ),
    );
    if (!small) return key;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Transform.translate(
      offset: Offset(rtl ? -past : past, 0),
      child: key,
    );
  }
}

/// The hairline between two things.
class _Rule extends StatelessWidget {
  const _Rule({this.strong = false});

  final bool strong;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    return SizedBox(
      height: 1,
      child: ColoredBox(color: strong ? t.headRule : t.hairline),
    );
  }
}

/// Rows under each other on the lines of the paper.
class _Ruled extends StatelessWidget {
  const _Ruled(this.rows);

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, row) in rows.indexed) ...[if (i > 0) const _Rule(), row],
    ],
  );
}

/// A line of the book that presses. Its fill reaches past the list's edges into
/// the page's margin, so that its words stand on those edges.
class _Line extends StatelessWidget {
  const _Line({
    super.key,
    this.leading,
    required this.words,
    this.trailing,
    this.act,
    this.selected = false,
    this.opensHere = false,
    this.onPressed,
  });

  final Widget? leading;
  final Widget words;
  final Widget? trailing;

  /// A control at its end, with a press of its own.
  final Widget? act;
  final bool selected, opensHere;
  final VoidCallback? onPressed;

  static const reach = 12.0;

  /// Where the two lines of the keyboard's focus stand: within the row, under its
  /// words, as the row after it would lie on them.
  static const focusRoom = EdgeInsets.fromLTRB(reach, 0, reach, 10);

  /// How far the slot of [act] runs past what is drawn in it, a face: it ends on
  /// the edge.
  static double _past(Widget? act) => act is GiveTo ? 4 : 0;

  static BorderRadius cornersOf(LedgerThemeData t) =>
      BorderRadius.circular(t.shapeScheme.corners.radius(RawCorner.medium));

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme, corners = cornersOf(t);
    final line = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: reach,
        vertical: math.max(4, 12 + t.density.paddingDelta),
      ),
      child: Row(
        spacing: LedgerSpacing.s12,
        children: [
          ?leading,
          Expanded(child: words),
          ?trailing,
          if (act != null) const StintRowSpace(),
        ],
      ),
    );
    return StintRow(
      // Over the rules above and under it: its fill covers them.
      reach: const EdgeInsets.symmetric(horizontal: reach, vertical: 1),
      control: act,
      past: _past(act),
      row: DecoratedBox(
        decoration: BoxDecoration(
          color: selected ? t.selectedFill : null,
          borderRadius: corners,
          border: selected ? Border.all(color: t.selectedRing) : null,
        ),
        child: onPressed == null
            ? MergeSemantics(child: line)
            : MergeSemantics(
                child: LedgerPressable(
                  role: opensHere
                      ? LedgerPressRole.button
                      : LedgerPressRole.link,
                  excludeChild: false,
                  borderRadius: corners,
                  ringInsets: focusRoom,
                  onTap: onPressed,
                  child: line,
                ),
              ),
      ),
    );
  }
}

/// The views of a page as the tabs of a book, over the whole width of a phone.
class _Tabs extends StatelessWidget {
  const _Tabs({
    super.key,
    required this.names,
    required this.open,
    required this.onChanged,
    this.counts,
    this.badges = const {},
  });

  final List<String> names;
  final int open;
  final ValueChanged<int> onChanged;

  /// How much is in each.
  final List<int?>? counts;

  /// How much is new in a view, and the same in words.
  final Map<int, (int, String)> badges;

  // Ledger's tabs stand this far apart.
  static const _gap = 28.0;

  InlineSpan _name(BuildContext context, int i) => TextSpan(
    text: names[i],
    children: [
      if (badges[i] case (final count, final label)) ...[
        const TextSpan(text: '  ', semanticsLabel: ''),
        TextSpan(
          text: context.words.number(count),
          semanticsLabel: '${context.words.listSeparator}$label',
          style: context.ledgerTheme.amount.copyWith(
            color: context.ledgerTheme.accentText,
          ),
        ),
      ],
    ],
  );

  double _widthOf(BuildContext context, int i, List<int?>? counts) {
    final t = context.ledgerTheme;
    final count = counts?[i];
    return (widthOfAll(context, [_name(context, i)], t.rowTitle) +
            (count == null
                ? 0
                : 6 +
                      widthOfAll(context, [
                        TextSpan(text: context.words.number(count)),
                      ], t.meta)))
        .ceilToDouble();
  }

  /// The counts, where a phone has room for them after the names: every name is
  /// read in full first.
  List<int?>? _countsIn(BuildContext context, double room) {
    if (!context.isPhone) return counts;
    var all = _gap * (names.length - 1);
    for (final (i, _) in names.indexed) {
      all += _widthOf(context, i, counts);
    }
    return all <= room ? counts : null;
  }

  /// The least width of a tab with which all of them fill [room]: the ones with
  /// longer names keep their own.
  double _leastIn(BuildContext context, double room, List<int?>? counts) {
    final own = [
      for (final (i, _) in names.indexed) _widthOf(context, i, counts),
    ]..sort((a, b) => b.compareTo(a));
    var left = room - _gap * (names.length - 1);
    for (final (i, width) in own.indexed) {
      final each = left / (own.length - i);
      if (width <= each) return each.floorToDouble();
      left -= width;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final counts = _countsIn(context, box.maxWidth);
      return LedgerTabs(
        selectedIndex: open,
        onSelected: onChanged,
        counts: counts,
        style: context.isPhone
            ? LedgerStyle(
                minimumSize: WidgetStatePropertyAll(
                  Size(_leastIn(context, box.maxWidth, counts), 44),
                ),
              )
            : null,
        tabs: [
          for (final (i, _) in names.indexed) Text.rich(_name(context, i)),
        ],
      );
    },
  );
}

/// Whose hours went into something, in one bar hatched as the book's charts are;
/// with a [legend] each part is named under it.
class _HoursBar extends StatelessWidget {
  const _HoursBar({
    required this.label,
    required this.say,
    required this.parts,
    required this.left,
    required this.legend,
  });

  final String label;
  final String Function(int minutes) say;
  final List<RawMeterPart> parts;
  final (int, String)? left;
  final bool legend;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme, text = context.kit.text(context);
    final sum = parts.fold(0.0, (sum, part) => sum + part.value);
    return RawPartsMeter(
      parts: parts,
      total: left == null ? null : sum + left!.$1,
      freeLabel: left?.$2,
      formatValue: (minutes) => say(minutes.round()),
      semanticLabel: label,
      builder: (context, details) {
        final all = [...details.parts, ?details.free];
        Color colorOf(int i) => i < parts.length
            ? parts[i].color!
            : t.background.withValues(alpha: 0);
        final active = details.active;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RawPartsMeterBar(
              child: Padding(
                // More to point at than the bar itself.
                padding: const EdgeInsets.symmetric(vertical: LedgerSpacing.s6),
                child: Container(
                  height: 12,
                  decoration: BoxDecoration(
                    border: Border.all(color: t.borderStrong),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (i, part) in all.indexed)
                        if (part.share > 0)
                          Expanded(
                            flex: math.max(1, (part.share * 1000).round()),
                            child: AnimatedOpacity(
                              opacity: active == null || active == i ? 1 : .3,
                              duration: LedgerMotion.of(context).fastDuration,
                              child: ColoredBox(color: colorOf(i)),
                            ),
                          ),
                    ],
                  ),
                ),
              ),
            ),
            if (legend)
              for (final (i, part) in all.indexed)
                RawPartsMeterItem(
                  index: i,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: LedgerSpacing.s6,
                    ),
                    child: LedgerLeaderLine(
                      start: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: LedgerSpacing.s8,
                        children: [
                          _Swatch(colorOf(i)),
                          Flexible(child: Text(part.label, style: text.body)),
                        ],
                      ),
                      end: Text(part.valueText, style: t.amount),
                    ),
                  ),
                ),
          ],
        );
      },
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 10,
    child: DecoratedBox(decoration: BoxDecoration(color: color)),
  );
}

/// Names and what they are, a leader between them.
class _Terms extends StatelessWidget {
  const _Terms(this.terms);

  final List<(String, String, VoidCallback?)> terms;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme, text = context.kit.text(context);
    return LayoutBuilder(
      builder: (context, box) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (name, value, onPressed) in terms)
            () {
              final Widget line = Padding(
                padding: const EdgeInsets.symmetric(vertical: LedgerSpacing.s6),
                child: LedgerLeaderLine(
                  start: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: box.maxWidth * .45),
                    child: Text(name, style: text.quiet),
                  ),
                  end: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: box.maxWidth * .5),
                    child: Text(
                      value,
                      textAlign: TextAlign.end,
                      style: t.bodySmall.copyWith(
                        color: t.textPrimary,
                        decoration: onPressed == null
                            ? null
                            : TextDecoration.underline,
                        decorationColor: t.textTertiary,
                      ),
                    ),
                  ),
                ),
              );
              return onPressed == null
                  ? MergeSemantics(child: line)
                  : LedgerPressable(
                      onTap: onPressed,
                      semanticLabel: '$name, $value',
                      child: line,
                    );
            }(),
        ],
      ),
    );
  }
}

/// The minutes of a few days as bars in ink, today's in the seal's colour.
class _DayBars extends StatelessWidget {
  const _DayBars({
    required this.label,
    required this.names,
    required this.minutes,
    required this.today,
  });

  final String label;
  final List<String> names;
  final List<int> minutes;
  final int today;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme, w = context.words;
    final most = math.max(1, minutes.fold(0, math.max));
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: LedgerSpacing.s8,
        children: [
          for (final (i, name) in names.indexed)
            Expanded(
              child: Semantics(
                label: '$name: ${w.duration(minutes[i])}',
                excludeSemantics: true,
                child: Column(
                  spacing: LedgerSpacing.s6,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        minutes[i] == 0 ? '' : w.hours(minutes[i]),
                        style: t.meta.copyWith(color: t.textSecondary),
                      ),
                    ),
                    Container(
                      height: math.max(1, 64 * minutes[i] / most),
                      color: i == today ? t.accent : t.textPrimary,
                    ),
                    Text(
                      name,
                      maxLines: 1,
                      softWrap: false,
                      style: t.bodySmall.copyWith(
                        color: i == today ? t.textPrimary : t.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The people and what they worked on, in ruled columns that add up both ways.
class _HoursTable extends StatelessWidget {
  const _HoursTable({
    required this.label,
    required this.projects,
    required this.rows,
  });

  final String label;
  final List<String> projects;
  final List<(String, List<int>)> rows;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme, c = context.crew.c, w = c.words;
    int sum(Iterable<int> minutes) => minutes.fold(0, (a, b) => a + b);
    Widget cell(Widget child, {bool end = true, bool last = false}) => Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        end ? 12 : 0,
        9,
        last ? 0 : 12,
        9,
      ),
      child: Align(
        alignment: end
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: child,
      ),
    );
    Widget figure(int minutes, {bool all = false, bool last = false}) => cell(
      last: last,
      minutes == 0
          ? const SizedBox.shrink()
          : Text(
              w.duration(minutes),
              style: all ? t.amount.semibold : t.amount,
            ),
    );
    Widget head(String text, {bool end = true, bool last = false}) => cell(
      last: last,
      Text(
        text,
        textAlign: end ? TextAlign.end : TextAlign.start,
        style: t.bodySmall.copyWith(color: t.textSecondary),
      ),
      end: end,
    );
    final line = BorderSide(color: _ColumnRules.colorOf(t));
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: Table(
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        columnWidths: const {0: FlexColumnWidth(2)},
        border: TableBorder(
          verticalInside: line,
          horizontalInside: BorderSide(color: t.hairline),
        ),
        children: [
          TableRow(
            children: [
              head(w.name, end: false),
              for (final project in projects) head(c.projectName(project)),
              head(w.total, last: true),
            ],
          ),
          for (final (who, minutes) in rows)
            TableRow(
              children: [
                cell(
                  end: false,
                  Row(
                    spacing: LedgerSpacing.s12,
                    children: [
                      ExcludeSemantics(child: _Face(who, size: _markWidth)),
                      Flexible(
                        child: Text(
                          c.personName(who),
                          style: t.rowTitle.copyWith(
                            color: agentOf(who) == null ? null : _agentInk(t),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                for (final minutes in minutes) figure(minutes),
                figure(sum(minutes), all: true, last: true),
              ],
            ),
          TableRow(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: t.headRule, width: 2)),
            ),
            children: [
              cell(Text(w.everybody, style: t.rowTitle.semibold), end: false),
              for (final (i, _) in projects.indexed)
                figure(
                  sum([for (final (_, minutes) in rows) minutes[i]]),
                  all: true,
                ),
              figure(
                sum([for (final (_, minutes) in rows) sum(minutes)]),
                all: true,
                last: true,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A value that opens a small menu: the word, and an arrow after it.
class _Pick<T> extends StatelessWidget {
  const _Pick({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final name = options.firstWhere((o) => o.$1 == value).$2;
    return LedgerMenuAnchor<T>(
      semanticLabel: label,
      alignEnd: true,
      value: value,
      items: [
        for (final (option, name) in options)
          LedgerMenuItem(value: option, label: name),
      ],
      onChanged: onChanged,
      // Its fill reaches past the line's end, where its arrow stands.
      anchor: (context, anchor) => Transform.translate(
        offset: Offset(
          Directionality.of(context) == TextDirection.rtl ? -10 : 10,
          0,
        ),
        child: LedgerPressable(
          onTap: anchor.toggle,
          semanticLabel: '$label: $name',
          expanded: anchor.isOpen,
          borderRadius: _Line.cornersOf(t),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: LedgerSpacing.s6,
              children: [
                Flexible(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.rowTitle,
                  ),
                ),
                Icon(
                  LucideIcons.chevronDown,
                  size: LedgerIconSize.i16,
                  color: t.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A field that starts with [value].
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
