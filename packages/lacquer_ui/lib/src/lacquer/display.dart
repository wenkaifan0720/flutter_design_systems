/// Lacquer's display parts: a disclosure, a table, a description list, a
/// timeline, avatars, a badge, a framed picture, a skeleton, a meter, a
/// banner, a status view and a divider.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'feedback.dart' show LacquerSpinner;
import 'corners.dart';
import 'paint.dart';
import 'plate.dart';
import 'states.dart';
import 'words_fit.dart';
import 'lists.dart' show LacquerListGroup;
import 'theme.dart';

/// A heading that opens and closes what it holds: its words, a brass
/// chevron that turns as it opens; a press polishes it, keyboard focus
/// raises the brass end lines.
///
/// ```dart
/// LacquerDisclosure(
///   title: 'Reading notes',
///   child: Text('Kept on this phone only.'),
/// )
/// ```
class LacquerDisclosure extends StatefulWidget {
  /// A disclosure of [child] under [title].
  const LacquerDisclosure({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.expanded,
    this.initiallyExpanded = false,
    this.onExpansionChanged,
  });

  /// Its heading.
  final String title;

  /// What it holds.
  final Widget child;

  /// A line under the heading.
  final String? subtitle;

  /// Whether it is open, when the caller keeps it; null: it keeps its own.
  final bool? expanded;

  /// Whether it starts open when it keeps its own.
  final bool initiallyExpanded;

  /// It opened (true) or closed.
  final ValueChanged<bool>? onExpansionChanged;

  @override
  State<LacquerDisclosure> createState() => _LacquerDisclosureState();
}

class _LacquerDisclosureState extends State<LacquerDisclosure> {
  late bool _open = widget.initiallyExpanded;

  bool get _shown => widget.expanded ?? _open;

  void _toggle() {
    final next = !_shown;
    if (widget.expanded == null) setState(() => _open = next);
    widget.onExpansionChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final open = _shown;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        RawButton(
          onPressed: _toggle,
          expanded: open,
          semanticLabel: widget.title,
          excludeSemantics: true,
          builder: (context, states, _) => LacquerStateSprings(
            states: states,
            builder: (context, v, _) => CustomPaint(
              painter: LacquerPlatePainter(
                LacquerPlate(
                  shape: lacquerShape(theme, RawCorner.extraSmall),
                  colors: c,
                  overlay: lacquerPlateOverlay(
                    v,
                    c.ink,
                    metal: c.metal,
                    sheen: theme.ornament.polish,
                  ),
                  lines: c.accent,
                  linesT: v.focus,
                  linesInset: 4,
                ),
                Directionality.of(context),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: LacquerMetrics.controlHeight + 4,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: LacquerSpacing.small,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              widget.title,
                              style: theme.textTheme.body.copyWith(
                                color: c.ink,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            if (widget.subtitle != null)
                              Text(
                                widget.subtitle!,
                                style: theme.textTheme.secondary.copyWith(
                                  color: c.inkMuted,
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: LacquerSpacing.medium),
                      AnimatedRotation(
                        turns: open ? 0.5 : 0,
                        duration: still
                            ? Duration.zero
                            : const Duration(milliseconds: 200),
                        curve: Curves.easeOutCubic,
                        child: Icon(
                          LucideIcons.chevronDown,
                          size: 18,
                          color: c.metal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        ClipRect(
          child: AnimatedSize(
            duration: still ? Duration.zero : const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: AlignmentDirectional.topStart,
            child: open
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                    child: DefaultTextStyle(
                      style: theme.textTheme.body.copyWith(color: c.ink),
                      child: widget.child,
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('title', widget.title))
      ..add(FlagProperty('open', value: _shown, ifTrue: 'open'));
  }
}

/// Disclosures one under another, hairlines between them.
///
/// ```dart
/// LacquerDisclosureGroup(
///   children: [
///     LacquerDisclosure(title: 'Shipping', child: Text('Three days.')),
///     LacquerDisclosure(title: 'Returns', child: Text('Thirty days.')),
///   ],
/// )
/// ```
class LacquerDisclosureGroup extends StatelessWidget {
  /// A group of [children], each a [LacquerDisclosure].
  const LacquerDisclosureGroup({super.key, required this.children});

  /// The disclosures.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LacquerListGroup(children: children);
}

/// One column of a [LacquerTable].
@immutable
class LacquerTableColumn {
  /// A column headed [label].
  const LacquerTableColumn(this.label, {this.numeric = false, this.flex = 1});

  /// Its heading.
  final String label;

  /// Whether it holds figures: they stand at its end, in tabular figures.
  final bool numeric;

  /// Its share of the table's width.
  final int flex;
}

/// A table of words: headings in tracked capitals over a brass hairline,
/// rows between plain hairlines. Narrower than [minColumnWidth] a column,
/// it scrolls sideways.
///
/// ```dart
/// LacquerTable(
///   columns: const [LacquerTableColumn('Title'), LacquerTableColumn('Pages', numeric: true)],
///   rows: const [['Orlando', '329'], ['Beloved', '324']],
/// )
/// ```
class LacquerTable extends StatelessWidget {
  /// A table of [rows] under [columns].
  const LacquerTable({
    super.key,
    required this.columns,
    required this.rows,
    this.minColumnWidth = 96,
  });

  /// The columns.
  final List<LacquerTableColumn> columns;

  /// The rows, each a word per column.
  final List<List<String>> rows;

  /// The narrowest a column stands before the table scrolls.
  final double minColumnWidth;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final head = theme.textTheme.label.copyWith(color: c.inkMuted);
    TextStyle body(LacquerTableColumn col) => theme.textTheme.body.copyWith(
      color: c.ink,
      fontFeatures: col.numeric ? const [FontFeature.tabularFigures()] : null,
    );
    Widget cellOf(LacquerTableColumn col, Widget child) => Expanded(
      flex: col.flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: LacquerSpacing.small,
          vertical: LacquerSpacing.medium,
        ),
        child: Align(
          alignment: col.numeric
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          widthFactor: 1,
          child: child,
        ),
      ),
    );
    final table = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          container: true,
          child: Row(
            children: [
              for (final col in columns)
                cellOf(
                  col,
                  Text(
                    col.label.toUpperCase(),
                    semanticsLabel: col.label,
                    textAlign: col.numeric ? TextAlign.end : TextAlign.start,
                    style: head,
                  ),
                ),
            ],
          ),
        ),
        SizedBox(
          height: theme.stroke,
          child: ColoredBox(color: c.metal),
        ),
        for (final row in rows) ...[
          Semantics(
            container: true,
            child: Row(
              children: [
                for (final (i, col) in columns.indexed)
                  cellOf(
                    col,
                    Text(
                      i < row.length ? row[i] : '',
                      textAlign: col.numeric ? TextAlign.end : TextAlign.start,
                      style: body(col),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(
            height: theme.stroke,
            child: ColoredBox(color: c.line),
          ),
        ],
      ],
    );
    return LayoutBuilder(
      builder: (context, box) {
        final shares = columns.fold(0, (sum, col) => sum + col.flex);
        var least = 0.0;
        for (final (i, col) in columns.indexed) {
          final need = math.max(
            minColumnWidth,
            math.max(
                  lacquerWidestWord(
                    context,
                    [col.label.toUpperCase()],
                    head,
                    whole: true,
                  ),
                  lacquerWidestWord(context, [
                    for (final r in rows)
                      if (i < r.length) r[i],
                  ], body(col)),
                ) +
                2 * LacquerSpacing.small,
          );
          least = math.max(least, need * shares / math.max(1, col.flex));
        }
        if (!box.hasBoundedWidth || box.maxWidth >= least) return table;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(width: least, child: table),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('columns', columns.length))
      ..add(IntProperty('rows', rows.length));
  }
}

/// One term and what it says in a [LacquerDescriptionList].
@immutable
class LacquerDescription {
  /// [term] saying [description].
  const LacquerDescription(this.term, this.description);

  /// What is described.
  final String term;

  /// What it is.
  final String description;
}

/// Terms and what they say: each term in tracked capitals, its words
/// beside it on a wide screen (the two on one baseline) and under it on a
/// phone, hairlines between.
///
/// ```dart
/// LacquerDescriptionList(
///   entries: const [
///     LacquerDescription('Author', 'Virginia Woolf'),
///     LacquerDescription('Published', '1928'),
///   ],
/// )
/// ```
class LacquerDescriptionList extends StatelessWidget {
  /// A list of [entries].
  const LacquerDescriptionList({super.key, required this.entries});

  /// The terms and what they say.
  final List<LacquerDescription> entries;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final term = theme.textTheme.label.copyWith(color: c.inkMuted);
    final words = theme.textTheme.body.copyWith(color: c.ink);
    return LayoutBuilder(
      builder: (context, box) {
        final beside = box.maxWidth >= 480;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, e) in entries.indexed) ...[
              if (i > 0)
                SizedBox(
                  height: theme.stroke,
                  child: ColoredBox(color: c.line),
                ),
              MergeSemantics(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: LacquerSpacing.medium,
                  ),
                  child: beside
                      ? Row(
                          // The small capitals and the words beside them
                          // stand on one line, as type set together does.
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            SizedBox(
                              width: box.maxWidth / 3,
                              child: Text(
                                e.term.toUpperCase(),
                                semanticsLabel: e.term,
                                style: term,
                              ),
                            ),
                            Expanded(child: Text(e.description, style: words)),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              e.term.toUpperCase(),
                              semanticsLabel: e.term,
                              style: term,
                            ),
                            const SizedBox(height: LacquerSpacing.tight),
                            Text(e.description, style: words),
                          ],
                        ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('entries', entries.length));
  }
}

/// One moment of a [LacquerTimeline].
@immutable
class LacquerTimelineEntry {
  /// A moment named [title].
  const LacquerTimelineEntry({
    required this.title,
    this.time,
    this.body,
    this.done = true,
  });

  /// What happened.
  final String title;

  /// When, in the reader's words ("Nov 23").
  final String? time;

  /// More about it.
  final String? body;

  /// Whether it has happened: a solid brass lozenge, or an outlined one.
  final bool done;
}

/// Moments down a brass line: each a lozenge on the line (solid once it has
/// happened), its title, its time and its words beside it.
///
/// ```dart
/// LacquerTimeline(
///   entries: const [
///     LacquerTimelineEntry(title: 'Ordered', time: 'Nov 20'),
///     LacquerTimelineEntry(title: 'Delivered', time: 'Nov 23', done: false),
///   ],
/// )
/// ```
class LacquerTimeline extends StatelessWidget {
  /// A timeline of [entries], earliest first.
  const LacquerTimeline({super.key, required this.entries});

  /// The moments.
  final List<LacquerTimelineEntry> entries;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, e) in entries.indexed)
          MergeSemantics(
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 28,
                    child: CustomPaint(
                      painter: _TimelineMark(
                        done: e.done,
                        first: i == 0,
                        last: i == entries.length - 1,
                        nextDone: i + 1 < entries.length && entries[i + 1].done,
                        metal: c.metal,
                        line: c.line,
                        open: c.lineStrong,
                        stroke: theme.stroke,
                      ),
                    ),
                  ),
                  const SizedBox(width: LacquerSpacing.small),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        bottom: i == entries.length - 1
                            ? 0
                            : LacquerSpacing.large,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: LacquerSpacing.small,
                            crossAxisAlignment: WrapCrossAlignment.end,
                            children: [
                              Text(
                                e.title,
                                style: theme.textTheme.body.copyWith(
                                  color: e.done ? c.ink : c.inkMuted,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              if (e.time != null)
                                Text(
                                  e.time!,
                                  style: theme.textTheme.secondary.copyWith(
                                    color: c.inkMuted,
                                  ),
                                ),
                            ],
                          ),
                          if (e.body != null) ...[
                            const SizedBox(height: LacquerSpacing.tight),
                            Text(
                              e.body!,
                              style: theme.textTheme.secondary.copyWith(
                                color: c.inkMuted,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('entries', entries.length));
  }
}

class _TimelineMark extends CustomPainter {
  const _TimelineMark({
    required this.done,
    required this.first,
    required this.last,
    required this.nextDone,
    required this.metal,
    required this.line,
    required this.open,
    required this.stroke,
  });

  final bool done;
  final bool first;
  final bool last;
  final bool nextDone;
  final Color metal;
  final Color line;
  final Color open;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    const mark = 12.0;
    final centre = Offset(size.width / 2, 11);
    if (!last) {
      canvas.drawLine(
        Offset(centre.dx, centre.dy + mark / 2 + 3),
        Offset(centre.dx, size.height),
        Paint()
          ..color = done && nextDone ? metal : line
          ..strokeWidth = stroke,
      );
    }
    final path = lacquerLozengePath(centre, const Size.square(mark));
    if (done) {
      canvas.drawPath(path, Paint()..color = metal);
    } else {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..color = open,
      );
    }
  }

  @override
  bool shouldRepaint(_TimelineMark old) =>
      old.done != done ||
      old.first != first ||
      old.last != last ||
      old.nextDone != nextDone ||
      old.metal != metal ||
      old.line != line ||
      old.open != open ||
      old.stroke != stroke;
}

/// A person's disc: their picture, or their initials in brass on lacquer
/// (ebony by day), inside a brass rim. A screen reader hears the name.
///
/// ```dart
/// const LacquerAvatar(name: 'Virginia Woolf')
/// ```
class LacquerAvatar extends StatelessWidget {
  /// The disc of the person named [name].
  const LacquerAvatar({
    super.key,
    required this.name,
    this.image,
    this.size = 40,
  });

  /// Their name: said aloud, and its initials shown with no [image].
  final String name;

  /// Their picture.
  final ImageProvider? image;

  /// Its width and height.
  final double size;

  /// Up to two initials of [name].
  static String initialsOf(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '';
    final first = parts.first.characters.first;
    if (parts.length == 1) return first.toUpperCase();
    return (first + parts.last.characters.first).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final face = c.brightness == Brightness.dark ? c.raised : c.ebony;
    final ink = c.brightness == Brightness.dark
        ? c.accent
        : Color.lerp(c.metal, const Color(0xFFFFFFFF), 0.3)!;
    return Semantics(
      label: name,
      image: image != null,
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: size,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: c.metal, width: theme.stroke),
            ),
            child: ClipOval(
              child: image != null
                  ? Image(
                      image: image!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, _, _) => _initials(face, ink),
                    )
                  : _initials(face, ink),
            ),
          ),
        ),
      ),
    );
  }

  Widget _initials(Color face, Color ink) => Builder(
    builder: (context) => ColoredBox(
      color: face,
      child: Center(
        child: Text(
          initialsOf(name),
          textScaler: TextScaler.noScaling,
          style: LacquerTheme.of(context).textTheme.label
              .copyWith(fontSize: size * 0.36, height: 1, color: ink),
        ),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('name', name))
      ..add(DoubleProperty('size', size));
  }
}

/// Avatars overlapping in a row, each ringed in the ground; past [max] a
/// disc counts the rest. A screen reader hears every name.
///
/// ```dart
/// const LacquerAvatarGroup(
///   avatars: [LacquerAvatar(name: 'Ada Lovelace'), LacquerAvatar(name: 'Alan Turing')],
/// )
/// ```
class LacquerAvatarGroup extends StatelessWidget {
  /// A row of [avatars].
  const LacquerAvatarGroup({
    super.key,
    required this.avatars,
    this.max = 4,
    this.size = 36,
  }) : assert(max > 0);

  /// The people.
  final List<LacquerAvatar> avatars;

  /// How many show before a disc counts the rest.
  final int max;

  /// Each disc's width and height.
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final shown = avatars.take(max).toList();
    final rest = avatars.length - shown.length;
    final step = size * 0.7;
    final count = shown.length + (rest > 0 ? 1 : 0);
    Widget ringed(Widget child) => DecoratedBox(
      decoration: BoxDecoration(color: c.ground, shape: BoxShape.circle),
      child: Padding(padding: const EdgeInsets.all(2), child: child),
    );
    return Semantics(
      label: avatars.map((a) => a.name).join(', '),
      child: ExcludeSemantics(
        child: SizedBox(
          width: count == 0 ? 0 : step * (count - 1) + size + 4,
          height: size + 4,
          child: Stack(
            children: [
              for (final (i, a) in shown.indexed)
                PositionedDirectional(
                  start: step * i,
                  child: ringed(
                    LacquerAvatar(name: a.name, image: a.image, size: size),
                  ),
                ),
              if (rest > 0)
                PositionedDirectional(
                  start: step * shown.length,
                  child: ringed(
                    SizedBox.square(
                      dimension: size,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: c.surface,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: c.lineStrong,
                            width: theme.stroke,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            '+$rest',
                            textScaler: TextScaler.noScaling,
                            style: theme.textTheme.secondary.copyWith(
                              color: c.ink,
                              fontSize: size * 0.34,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('avatars', avatars.length))
      ..add(IntProperty('max', max));
  }
}

/// A count on a small lacquer pill with a brass rim, at [child]'s top end
/// (or on its own); past [maxCount] it reads "99+"; at 0 it steps away.
///
/// ```dart
/// LacquerBadge(
///   count: 3,
///   semanticLabel: '3 new',
///   child: Icon(LucideIcons.bell),
/// )
/// ```
class LacquerBadge extends StatelessWidget {
  /// A badge counting [count] over [child].
  const LacquerBadge({
    super.key,
    required this.count,
    this.child,
    this.maxCount = 99,
    this.semanticLabel,
  });

  /// What it counts.
  final int count;

  /// What it stands on; null: the pill on its own.
  final Widget? child;

  /// The largest count shown in full.
  final int maxCount;

  /// What a screen reader hears; null: the count.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final words = count > maxCount ? '$maxCount+' : '$count';
    final pill = Semantics(
      label: semanticLabel ?? words,
      child: ExcludeSemantics(
        child: Container(
          constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: c.lacquer,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: c.metal, width: theme.stroke),
          ),
          child: Center(
            widthFactor: 1,
            child: Text(
              words,
              style: theme.textTheme.secondary.copyWith(
                color: c.onLacquer,
                fontSize: 11.5,
                height: 1.2,
                fontWeight: FontWeight.w500,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      ),
    );
    if (child == null) return count <= 0 ? const SizedBox.shrink() : pill;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child!,
        if (count > 0) PositionedDirectional(top: -6, end: -8, child: pill),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('count', count));
  }
}

/// A picture in a frame strung with brass, its corners the look's cut; with
/// no picture (or one that fails) the frame holds a quiet sunk ground and a
/// glyph.
///
/// ```dart
/// const LacquerMedia(image: null, semanticLabel: 'The cover of Orlando')
/// ```
class LacquerMedia extends StatelessWidget {
  /// A framed [image] that a screen reader calls [semanticLabel].
  const LacquerMedia({
    super.key,
    required this.image,
    required this.semanticLabel,
    this.aspectRatio = 4 / 3,
    this.fit = BoxFit.cover,
  });

  /// The picture; null shows the empty frame.
  final ImageProvider? image;

  /// What it shows, for a screen reader.
  final String semanticLabel;

  /// Its shape.
  final double aspectRatio;

  /// How the picture fills the frame.
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final shape = lacquerShape(
      theme,
      RawCorner.medium,
      side: BorderSide(color: c.metal, width: theme.stroke),
    );
    final empty = ColoredBox(
      color: c.sunk,
      child: Center(
        child: Icon(LucideIcons.image, size: 28, color: c.inkMuted),
      ),
    );
    return Semantics(
      image: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: AspectRatio(
          aspectRatio: aspectRatio,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: ShapeDecoration(shape: shape),
            child: ClipPath(
              clipper: ShapeBorderClipper(shape: shape),
              child: image == null
                  ? empty
                  : Image(
                      image: image!,
                      fit: fit,
                      errorBuilder: (context, _, _) => empty,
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
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(DoubleProperty('aspectRatio', aspectRatio));
  }
}

/// A place a part will stand once it loads: a block in the hairline's tone
/// that breathes slowly between its full and half strength (still, at full,
/// under Reduce Motion), so it is never louder than the rows it stands for.
/// A screen reader skips it.
///
/// ```dart
/// const LacquerSkeleton(width: 160)
/// ```
class LacquerSkeleton extends StatefulWidget {
  /// A block [width] by [height].
  const LacquerSkeleton({super.key, this.width, this.height = 16});

  /// Its width; null: as wide as it may.
  final double? width;

  /// Its height.
  final double height;

  @override
  State<LacquerSkeleton> createState() => _LacquerSkeletonState();
}

class _LacquerSkeletonState extends State<LacquerSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (still) {
      _breath.stop();
    } else if (!_breath.isAnimating) {
      _breath.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _breath,
        builder: (context, _) => SizedBox(
          width: widget.width ?? double.infinity,
          height: widget.height,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              // The hairline between rows, at full and half strength: never
              // louder than a row's own line, on whatever lacquer it stands.
              color: c.line.withValues(
                alpha:
                    c.line.a *
                    (1 - 0.5 * Curves.easeInOut.transform(_breath.value)),
              ),
              shape: lacquerShape(theme, RawCorner.extraSmall),
            ),
          ),
        ),
      ),
    );
  }
}

/// A reading on a scale: its label and value over a sunk track, the
/// reading in brass (in the danger red past [high]).
///
/// ```dart
/// const LacquerMeter(value: 0.62, label: 'Storage', valueText: '6.2 of 10 GB')
/// ```
class LacquerMeter extends StatelessWidget {
  /// A meter reading [value] of [max].
  const LacquerMeter({
    super.key,
    required this.value,
    required this.label,
    this.max = 1,
    this.high,
    this.valueText,
  }) : assert(max > 0);

  /// The reading, from 0 to [max].
  final double value;

  /// What it measures.
  final String label;

  /// The top of the scale.
  final double max;

  /// Past this, the reading turns to the danger red; null: never.
  final double? high;

  /// The reading in words; null: a percentage.
  final String? valueText;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final t = (value / max).clamp(0.0, 1.0);
    final over = high != null && value > high!;
    final said = valueText ?? '${(t * 100).round()}%';
    return Semantics(
      label: label,
      value: said,
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.body.copyWith(color: c.ink),
                  ),
                ),
                Text(
                  said,
                  style: theme.textTheme.secondary.copyWith(
                    color: over ? c.danger : c.inkMuted,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: LacquerSpacing.small),
            SizedBox(
              height: 8,
              child: CustomPaint(
                painter: _MeterPainter(
                  t: t,
                  track: c.sunk,
                  rim: c.line,
                  fill: over ? c.danger : c.metal,
                  stroke: theme.stroke,
                  direction: Directionality.of(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('max', max));
  }
}

class _MeterPainter extends CustomPainter {
  const _MeterPainter({
    required this.t,
    required this.track,
    required this.rim,
    required this.fill,
    required this.stroke,
    required this.direction,
  });

  final double t;
  final Color track;
  final Color rim;
  final Color fill;
  final double stroke;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final whole = Offset.zero & size;
    final r = Radius.circular(size.height / 2);
    canvas
      ..drawRRect(RRect.fromRectAndRadius(whole, r), Paint()..color = track)
      ..drawRRect(
        RRect.fromRectAndRadius(whole.deflate(stroke / 2), r),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..color = rim,
      );
    if (t <= 0) return;
    final w = size.width * t;
    final part = direction == TextDirection.rtl
        ? Rect.fromLTWH(size.width - w, 0, w, size.height)
        : Rect.fromLTWH(0, 0, w, size.height);
    canvas.drawRRect(RRect.fromRectAndRadius(part, r), Paint()..color = fill);
  }

  @override
  bool shouldRepaint(_MeterPainter old) =>
      old.t != t ||
      old.track != track ||
      old.rim != rim ||
      old.fill != fill ||
      old.stroke != stroke ||
      old.direction != direction;
}

/// A notice across the page: a quiet lacquer panel with a band in its
/// tone at its start, a glyph in the tone, its title and words and its
/// actions. [live] has a screen reader say it as it arrives.
///
/// ```dart
/// LacquerBanner(
///   title: 'You are offline',
///   message: 'Changes will sync when you reconnect.',
///   tone: LacquerTone.warning,
/// )
/// ```
class LacquerBanner extends StatelessWidget {
  /// A banner titled [title].
  const LacquerBanner({
    super.key,
    required this.title,
    this.message,
    this.tone = LacquerTone.info,
    this.icon,
    this.actions = const [],
    this.live = false,
  });

  /// What it says first.
  final String title;

  /// More words under it.
  final String? message;

  /// Its tone.
  final LacquerTone tone;

  /// Its glyph; null: the tone's own.
  final Widget? icon;

  /// Buttons at its foot (text buttons).
  final List<Widget> actions;

  /// Whether a screen reader says it as it arrives.
  final bool live;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final ink = switch (tone) {
      LacquerTone.neutral => c.inkMuted,
      LacquerTone.info => c.info,
      LacquerTone.success => c.success,
      LacquerTone.warning =>
        c.brightness == Brightness.dark ? c.accent : c.warning,
      LacquerTone.danger => c.danger,
    };
    final glyph =
        icon ??
        Icon(switch (tone) {
          LacquerTone.neutral || LacquerTone.info => LucideIcons.info,
          LacquerTone.success => LucideIcons.circleCheck,
          LacquerTone.warning => LucideIcons.triangleAlert,
          LacquerTone.danger => LucideIcons.circleAlert,
        });
    final shape = lacquerShape(
      theme,
      RawCorner.small,
      side: BorderSide(color: c.line, width: theme.stroke),
    );
    return Semantics(
      container: true,
      liveRegion: live,
      child: DecoratedBox(
        decoration: ShapeDecoration(color: c.surface, shape: shape),
        child: ClipPath(
          clipper: ShapeBorderClipper(shape: shape),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(width: 4, child: ColoredBox(color: ink)),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 1),
                          child: IconTheme.merge(
                            data: IconThemeData(size: 20, color: ink),
                            child: glyph,
                          ),
                        ),
                        const SizedBox(width: LacquerSpacing.medium),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                title,
                                style: theme.textTheme.body.copyWith(
                                  color: c.ink,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              if (message != null) ...[
                                const SizedBox(height: 2),
                                Text(
                                  message!,
                                  style: theme.textTheme.secondary.copyWith(
                                    color: c.inkMuted,
                                  ),
                                ),
                              ],
                              if (actions.isNotEmpty) ...[
                                const SizedBox(height: LacquerSpacing.small),
                                Wrap(
                                  spacing: LacquerSpacing.small,
                                  runSpacing: LacquerSpacing.tight,
                                  children: actions,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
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
      ..add(StringProperty('title', title))
      ..add(EnumProperty<LacquerTone>('tone', tone));
  }
}

/// What a [LacquerStatusView] says about a place.
enum LacquerStatus {
  /// Nothing here yet.
  empty,

  /// Something went wrong.
  error,

  /// On its way.
  loading,

  /// Done.
  success,
}

/// A place's state in the middle of the page: a lozenge strung with brass
/// holding the state's glyph (the brass ticks while loading), a title, its
/// words and its actions.
///
/// ```dart
/// const LacquerStatusView(
///   status: LacquerStatus.empty,
///   title: 'No books yet',
///   message: 'Books you add appear here.',
/// )
/// ```
class LacquerStatusView extends StatelessWidget {
  /// A view of [status] titled [title].
  const LacquerStatusView({
    super.key,
    required this.status,
    required this.title,
    this.message,
    this.icon,
    this.actions = const [],
  });

  /// The state it shows.
  final LacquerStatus status;

  /// What it says first.
  final String title;

  /// More words under it.
  final String? message;

  /// Its glyph; null: the state's own.
  final Widget? icon;

  /// Buttons under it.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final ink = switch (status) {
      LacquerStatus.empty => c.accent,
      LacquerStatus.error => c.danger,
      LacquerStatus.loading => c.accent,
      LacquerStatus.success => c.success,
    };
    final glyph =
        icon ??
        Icon(switch (status) {
          LacquerStatus.empty => LucideIcons.inbox,
          LacquerStatus.error => LucideIcons.circleAlert,
          LacquerStatus.loading => LucideIcons.loader,
          LacquerStatus.success => LucideIcons.circleCheck,
        });
    return Semantics(
      container: true,
      liveRegion: status != LacquerStatus.empty,
      child: Padding(
        padding: const EdgeInsets.all(LacquerSpacing.large),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: 72,
              child: CustomPaint(
                painter: _FramePainter(c.metal, c.surface, theme.stroke),
                child: Center(
                  child: status == LacquerStatus.loading
                      ? const LacquerSpinner(size: 28)
                      : IconTheme.merge(
                          data: IconThemeData(size: 26, color: ink),
                          child: glyph,
                        ),
                ),
              ),
            ),
            const SizedBox(height: LacquerSpacing.regular),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.heading.copyWith(color: c.ink),
            ),
            if (message != null) ...[
              const SizedBox(height: LacquerSpacing.small),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: Text(
                  message!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.body.copyWith(color: c.inkMuted),
                ),
              ),
            ],
            if (actions.isNotEmpty) ...[
              const SizedBox(height: LacquerSpacing.large),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: LacquerSpacing.small,
                runSpacing: LacquerSpacing.small,
                children: actions,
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
      ..add(EnumProperty<LacquerStatus>('status', status))
      ..add(StringProperty('title', title));
  }
}

/// A lozenge strung with brass, a second lozenge inside it.
class _FramePainter extends CustomPainter {
  const _FramePainter(this.metal, this.fill, this.stroke);

  final Color metal;
  final Color fill;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final outer = lacquerLozengePath(centre, size);
    final inner = lacquerLozengePath(centre, size * 0.82);
    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = metal;
    canvas
      ..drawPath(outer, Paint()..color = fill)
      ..drawPath(outer, rim)
      ..drawPath(inner, rim..color = metal.withValues(alpha: 0.5));
  }

  @override
  bool shouldRepaint(_FramePainter old) =>
      old.metal != metal || old.fill != fill || old.stroke != stroke;
}

/// A hairline between parts; [ornament] makes it brass with a lozenge at
/// its middle, to close a section. A screen reader skips it.
///
/// ```dart
/// const LacquerDivider(ornament: true)
/// ```
class LacquerDivider extends StatelessWidget {
  /// A divider across its parent.
  const LacquerDivider({
    super.key,
    this.axis = Axis.horizontal,
    this.indent = 0,
    this.endIndent = 0,
    this.ornament = false,
  });

  /// Which way it runs.
  final Axis axis;

  /// The room before it.
  final double indent;

  /// The room after it.
  final double endIndent;

  /// Whether it is the brass rule with a lozenge.
  final bool ornament;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final across = axis == Axis.horizontal;
    return ExcludeSemantics(
      child: Padding(
        padding: across
            ? EdgeInsetsDirectional.only(start: indent, end: endIndent)
            : EdgeInsets.only(top: indent, bottom: endIndent),
        child: SizedBox(
          width: across ? double.infinity : (ornament ? 10 : theme.stroke),
          height: across ? (ornament ? 10 : theme.stroke) : double.infinity,
          child: CustomPaint(
            painter: _RulePainter(
              color: ornament ? c.metal : c.line,
              stroke: theme.stroke,
              lozenge: ornament,
              across: across,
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
      ..add(EnumProperty<Axis>('axis', axis))
      ..add(FlagProperty('ornament', value: ornament, ifTrue: 'ornament'));
  }
}

class _RulePainter extends CustomPainter {
  const _RulePainter({
    required this.color,
    required this.stroke,
    required this.lozenge,
    required this.across,
  });

  final Color color;
  final double stroke;
  final bool lozenge;
  final bool across;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final line = Paint()
      ..color = color
      ..strokeWidth = stroke;
    const gap = 10.0;
    if (across) {
      if (lozenge) {
        canvas
          ..drawLine(
            Offset(0, centre.dy),
            Offset(centre.dx - gap, centre.dy),
            line,
          )
          ..drawLine(
            Offset(centre.dx + gap, centre.dy),
            Offset(size.width, centre.dy),
            line,
          );
      } else {
        canvas.drawLine(
          Offset(0, centre.dy),
          Offset(size.width, centre.dy),
          line,
        );
      }
    } else {
      if (lozenge) {
        canvas
          ..drawLine(
            Offset(centre.dx, 0),
            Offset(centre.dx, centre.dy - gap),
            line,
          )
          ..drawLine(
            Offset(centre.dx, centre.dy + gap),
            Offset(centre.dx, size.height),
            line,
          );
      } else {
        canvas.drawLine(
          Offset(centre.dx, 0),
          Offset(centre.dx, size.height),
          line,
        );
      }
    }
    if (lozenge) {
      canvas.drawPath(
        lacquerLozengePath(centre, const Size.square(8)),
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_RulePainter old) =>
      old.color != color ||
      old.stroke != stroke ||
      old.lozenge != lozenge ||
      old.across != across;
}
