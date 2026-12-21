/// Lacquer's display parts: a disclosure, a table, a description list, a
/// timeline, avatars, a badge, a framed picture, a skeleton, a meter, a
/// banner, a status view and a divider.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'feedback.dart' show LacquerSpinner;
import 'corners.dart';
import 'paint.dart';
import 'plate.dart';
import 'states.dart';
import 'words_fit.dart';
import 'lists.dart' show LacquerListGroup;
import 'theme.dart';
import 'wide_focus.dart';

/// A heading that opens and closes what it holds: its text, a brass
/// chevron that turns as it opens; a press polishes it, keyboard focus
/// raises the brass end lines. A screen reader hears the heading expanded or
/// not, and the open content as a region named by it. In a
/// [LacquerAccordion] its [value] makes it one of the accordion's sections.
///
/// Built on ui_core's RawDisclosure.
///
/// ```dart
/// LacquerDisclosure(
///   title: const Text('Reading notes'),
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
    this.style,
    this.value,
    this.headingLevel,
  });

  /// Its heading.
  final Widget title;

  /// What it holds.
  final Widget child;

  /// A line under the heading.
  final Widget? subtitle;

  /// Whether it is open, when the caller keeps it; null: it keeps its own.
  final bool? expanded;

  /// Whether it starts open when it keeps its own.
  final bool initiallyExpanded;

  /// It opened (true) or closed.
  final ValueChanged<bool>? onExpansionChanged;

  /// Overrides, over [LacquerThemeData.disclosureStyle], for its heading row at
  /// each state: `fill` its plate, `foreground` the heading, `iconColor` the
  /// chevron, `textStyle` over the heading's typeface, `padding` round the row,
  /// `shape`, `borderRadius` or `corners` its outline and `side` its border.
  ///
  /// Also `iconSize` its glyphs; and `fixedSize`, `minimumSize` or
  /// `maximumSize` its size.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and `iconSize`.
  final LacquerStyle? style;

  /// Which section of a [LacquerAccordion] it is: the accordion keeps its
  /// open state by this value. Null: it keeps its own, and still joins the
  /// accordion's arrow keys.
  final Object? value;

  /// The heading's level (1 to 6), as the page's outline places it; a
  /// [LacquerAccordion]'s sections take the accordion's. Given, or in an
  /// accordion, a screen reader hears the title as a heading too.
  final int? headingLevel;

  @override
  State<LacquerDisclosure> createState() => _LacquerDisclosureState();
}

class _LacquerDisclosureState extends State<LacquerDisclosure> {
  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final section = _LacquerAccordionScope.maybeOf(context);
    final words = lacquerTextOf(widget.title);
    return RawDisclosure(
      value: widget.value,
      expanded: widget.expanded,
      initiallyExpanded: widget.initiallyExpanded,
      onExpansionChanged: widget.onExpansionChanged,
      heading: section != null || widget.headingLevel != null,
      headingLevel: widget.headingLevel ?? section?.headingLevel,
      regionLabel: words,
      // What it holds unrolls on an ease-out over 220 ms.
      motion: const RawMotion.timed(
        duration: Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      ),
      headerBuilder: (context, details) => RawButton(
        onPressed: details.toggle,
        semanticLabel: words,
        excludeSemantics: words != null,
        builder: (context, states, _) => LacquerStateSprings(
          states: states,
          builder: (context, v, _) {
            final layered = RawStyleOf([
              widget.style,
              theme.disclosureStyle,
            ], states);
            return lacquerTarget(
              layered,
              CustomPaint(
                painter: LacquerPlatePainter(
                  LacquerPlate(
                    shape: lacquerShape(
                      theme,
                      RawCorner.extraSmall,
                      corners: layered.corners,
                      shape: layered.shape,
                      borderRadius: layered.borderRadius,
                    ),
                    colors: c,
                    fill: layered.backgroundColor,
                    side: layered.side,
                    overlay: lacquerPlateOverlay(
                      v,
                      c.text,
                      metal: c.metal,
                      sheen: theme.ornament.polish,
                    ),
                  ),
                  Directionality.of(context),
                ),
                // Keyboard focus: a wide part's end lines.
                foregroundPainter: LacquerWideLines(
                  c.accent,
                  v.focus,
                  inset: 4,
                ),
                child: ConstrainedBox(
                  constraints: lacquerConstraints(
                    layered,
                    minHeight: theme.metrics.controlHeight + 4,
                  ),
                  child: Padding(
                    padding:
                        layered.padding(Directionality.of(context)) ??
                        const EdgeInsets.symmetric(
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
                              lacquerText(
                                widget.title,
                                style: theme.textTheme.body
                                    .copyWith(
                                      color: layered.foregroundColor ?? c.text,
                                      fontWeight: FontWeight.w500,
                                    )
                                    .merge(layered.textStyle),
                              ),
                              if (widget.subtitle != null)
                                lacquerText(
                                  widget.subtitle!,
                                  style: theme.textTheme.secondary.copyWith(
                                    color: c.textMuted,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: LacquerSpacing.medium),
                        // The chevron turns with what it holds: open, it
                        // points up.
                        AnimatedBuilder(
                          animation: details.animation,
                          builder: (context, chevron) => Transform.rotate(
                            angle:
                                details.animation.value.clamp(0.0, 1.0) *
                                math.pi,
                            child: chevron,
                          ),
                          child: lacquerGlyph(
                            context,
                            RawGlyph.expand,
                            size: layered.iconSize ?? 18,
                            color: layered.iconColor ?? c.metal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
      bodyBuilder: (context, details) => AnimatedBuilder(
        animation: details.animation,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          child: DefaultTextStyle(
            style: theme.textTheme.body.copyWith(color: c.text),
            child: widget.child,
          ),
        ),
        builder: (context, child) => ClipRect(
          child: Align(
            alignment: AlignmentDirectional.topStart,
            heightFactor: details.animation.value.clamp(0.0, 1.0),
            child: child,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', widget.title))
      ..add(
        DiagnosticsProperty<Object>('value', widget.value, defaultValue: null),
      )
      ..add(
        IntProperty('headingLevel', widget.headingLevel, defaultValue: null),
      );
  }
}

/// Disclosures one under another, hairlines between them. With one focused,
/// Up and Down move to the previous and next heading, Home and End to the
/// first and last (ui_core's RawAccordion); each keeps its own open state.
/// For one-open sections, or open state the page holds, use
/// [LacquerAccordion].
///
/// ```dart
/// LacquerDisclosureGroup(
///   children: [
///     LacquerDisclosure(title: const Text('Shipping'), child: Text('Three days.')),
///     LacquerDisclosure(title: const Text('Returns'), child: Text('Thirty days.')),
///   ],
/// )
/// ```
class LacquerDisclosureGroup extends StatelessWidget {
  /// A group of [children], each a [LacquerDisclosure].
  const LacquerDisclosureGroup({super.key, required this.children});

  /// The disclosures.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) =>
      RawAccordion<Object?>(child: LacquerListGroup(children: children));
}

/// Sections one under another in a lacquered list, hairlines between them:
/// a book's notes, a settings page's groups. Several may be open at once
/// ([multiple], the default) or one ([multiple] false), the open one closing
/// on its own press unless [collapsible] is false.
///
/// Give each [LacquerDisclosure] a `value`: the accordion keeps which are
/// open, from [initiallyExpanded], or the page does with [expanded] and
/// [onExpansionChanged]. Each heading is a tab stop; with one focused, Up
/// and Down move to the previous and next heading, Home and End to the
/// first and last, wrapping at the ends. A screen reader hears each as a
/// heading (at [headingLevel]), expanded or collapsed. Built on ui_core's
/// RawAccordion.
///
/// ```dart
/// LacquerAccordion<String>(multiple: false, children: const [LacquerDisclosure(value: 'shipping', title: Text('Shipping'), child: Text('Three days.')), LacquerDisclosure(value: 'returns', title: Text('Returns'), child: Text('Thirty days.'))])
/// ```
class LacquerAccordion<T> extends StatelessWidget {
  /// An accordion of [children], usually [LacquerDisclosure]s.
  const LacquerAccordion({
    super.key,
    required this.children,
    this.expanded,
    this.initiallyExpanded = const {},
    this.onExpansionChanged,
    this.multiple = true,
    this.collapsible = true,
    this.headingLevel,
  });

  /// The sections, top to bottom.
  final List<Widget> children;

  /// The values of the open sections, when the page holds them; null keeps
  /// them here, from [initiallyExpanded].
  final Set<T>? expanded;

  /// The sections open on first build, when the page does not hold them.
  final Set<T> initiallyExpanded;

  /// Told the open sections' values as a person opens or closes one.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// Whether several sections may be open at once. Defaults to true.
  final bool multiple;

  /// Whether the open section of a one-open accordion ([multiple] false)
  /// closes on its own press. Defaults to true.
  final bool collapsible;

  /// The sections' level as headings, 1 to 6; a disclosure's own
  /// `headingLevel` wins.
  final int? headingLevel;

  @override
  Widget build(BuildContext context) => RawAccordion<T>(
    expanded: expanded,
    initiallyExpanded: initiallyExpanded,
    onExpansionChanged: onExpansionChanged,
    multiple: multiple,
    collapsible: collapsible,
    child: _LacquerAccordionScope(
      headingLevel: headingLevel,
      child: LacquerListGroup(children: children),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('expanded', expanded, defaultValue: null))
      ..add(
        IterableProperty<T>(
          'initiallyExpanded',
          initiallyExpanded,
          defaultValue: const <Never>{},
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>>.has(
          'onExpansionChanged',
          onExpansionChanged,
        ),
      )
      ..add(FlagProperty('multiple', value: multiple, ifFalse: 'one open'))
      ..add(
        FlagProperty(
          'collapsible',
          value: collapsible,
          ifFalse: 'not collapsible',
        ),
      )
      ..add(IntProperty('headingLevel', headingLevel, defaultValue: null));
  }
}

// Tells a LacquerDisclosure it is a section of a LacquerAccordion: a
// heading, at the accordion's level.
class _LacquerAccordionScope extends InheritedWidget {
  const _LacquerAccordionScope({
    required this.headingLevel,
    required super.child,
  });

  final int? headingLevel;

  static _LacquerAccordionScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_LacquerAccordionScope>();

  @override
  bool updateShouldNotify(_LacquerAccordionScope old) =>
      headingLevel != old.headingLevel;
}

/// One column of a [LacquerTable].
@immutable
class LacquerTableColumn {
  /// A column headed [label].
  const LacquerTableColumn(this.label, {this.numeric = false, this.flex = 1});

  /// Its heading.
  final Widget label;

  /// Whether it holds figures: they stand at its end, in tabular figures.
  final bool numeric;

  /// Its share of the table's width.
  final int flex;
}

/// A table of text: headings in tracked capitals over a brass hairline,
/// rows between plain hairlines. Narrower than [minColumnWidth] a column,
/// it scrolls sideways.
///
/// ```dart
/// LacquerTable(
///   columns: const [LacquerTableColumn(Text('Title')), LacquerTableColumn(Text('Pages'), numeric: true)],
///   rows: const [[Text('Orlando'), Text('329')], [Text('Beloved'), Text('324')]],
/// )
/// ```
class LacquerTable extends StatelessWidget {
  /// A table of [rows] under [columns].
  const LacquerTable({
    super.key,
    required this.columns,
    required this.rows,
    this.minColumnWidth = 96,
    this.style,
  });

  /// The columns.
  final List<LacquerTableColumn> columns;

  /// The rows, each a word per column.
  final List<List<Widget>> rows;

  /// The narrowest a column stands before the table scrolls.
  final double minColumnWidth;

  /// Overrides, over [LacquerThemeData.tableStyle]: `fill` behind it,
  /// `foreground` the rows' text, `textStyle` over their typeface, `edge` the
  /// heading's brass rule, `side` the hairlines between rows (colour and width)
  /// and `padding` round each cell.
  ///
  /// Also `fixedSize`, `minimumSize` or `maximumSize` its size.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `textStyle`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.tableStyle], const {});
    final dir = Directionality.of(context);
    final head = theme.textTheme.label.copyWith(color: c.textMuted);
    TextStyle body(LacquerTableColumn col) => theme.textTheme.body
        .copyWith(
          color: layered.foregroundColor ?? c.text,
          fontFeatures: col.numeric
              ? const [FontFeature.tabularFigures()]
              : null,
        )
        .merge(layered.textStyle);
    final cellPad =
        layered.padding(dir) ??
        const EdgeInsets.symmetric(
          horizontal: LacquerSpacing.small,
          vertical: LacquerSpacing.medium,
        );
    final rule = layered.side;
    Widget cellOf(LacquerTableColumn col, Widget child) => Expanded(
      flex: col.flex,
      child: Padding(
        padding: cellPad,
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
                  lacquerText(
                    col.label,
                    caps: true,
                    textAlign: col.numeric ? TextAlign.end : TextAlign.start,
                    style: head,
                  ),
                ),
            ],
          ),
        ),
        SizedBox(
          height: theme.stroke,
          child: ColoredBox(color: layered.sideColor ?? c.metal),
        ),
        for (final row in rows) ...[
          Semantics(
            container: true,
            child: Row(
              children: [
                for (final (i, col) in columns.indexed)
                  cellOf(
                    col,
                    lacquerText(
                      i < row.length ? row[i] : const Text(''),
                      textAlign: col.numeric ? TextAlign.end : TextAlign.start,
                      style: body(col),
                    ),
                  ),
              ],
            ),
          ),
          if (rule == null)
            SizedBox(
              height: theme.stroke,
              child: ColoredBox(color: c.line),
            )
          else if (rule.style != BorderStyle.none && rule.width > 0)
            SizedBox(
              height: rule.width,
              child: ColoredBox(color: rule.color),
            ),
        ],
      ],
    );
    final filled = layered.backgroundColor == null
        ? table
        : ColoredBox(color: layered.backgroundColor!, child: table);
    return lacquerSized(
      layered,
      LayoutBuilder(
        builder: (context, box) {
          final shares = columns.fold(0, (sum, col) => sum + col.flex);
          var least = 0.0;
          for (final (i, col) in columns.indexed) {
            final need = math.max(
              minColumnWidth,
              math.max(
                    lacquerWidestWord(
                      context,
                      [
                        if (lacquerTextOf(col.label) case final words?)
                          upperCaseFor(
                            words,
                            Localizations.maybeLocaleOf(context),
                          ),
                      ],
                      head,
                      whole: true,
                    ),
                    lacquerWidestWord(context, [
                      for (final r in rows)
                        if (i < r.length) ?lacquerTextOf(r[i]),
                    ], body(col)),
                  ) +
                  cellPad.horizontal,
            );
            least = math.max(least, need * shares / math.max(1, col.flex));
          }
          if (!box.hasBoundedWidth || box.maxWidth >= least) return filled;
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(width: least, child: filled),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('columns', columns.length))
      ..add(IntProperty('rows', rows.length))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

/// One term and what it says in a [LacquerDescriptionList].
@immutable
class LacquerDescription {
  /// [term] saying [description].
  const LacquerDescription(this.term, this.description);

  /// What is described.
  final Widget term;

  /// What it is.
  final Widget description;
}

/// Terms and what they say: each term in tracked capitals, its text
/// beside it on a wide screen (the two on one baseline) and under it on a
/// phone, hairlines between.
///
/// ```dart
/// LacquerDescriptionList(
///   entries: const [
///     LacquerDescription(Text('Author'), Text('Virginia Woolf')),
///     LacquerDescription(Text('Published'), Text('1928')),
///   ],
/// )
/// ```
class LacquerDescriptionList extends StatelessWidget {
  /// A list of [entries].
  const LacquerDescriptionList({super.key, required this.entries, this.style});

  /// The terms and what they say.
  final List<LacquerDescription> entries;

  /// Overrides, over [LacquerThemeData.tableStyle]: `foreground` the text,
  /// `textStyle` over their typeface, `side` the hairlines between entries (colour
  /// and width) and `padding` round each entry.
  ///
  /// Also `fixedSize`, `minimumSize` or `maximumSize` its size.
  ///
  /// Reads only `foreground`, `side`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.tableStyle], const {});
    final rule = layered.side;
    final term = theme.textTheme.label.copyWith(color: c.textMuted);
    final words = theme.textTheme.body
        .copyWith(color: layered.foregroundColor ?? c.text)
        .merge(layered.textStyle);
    return lacquerSized(
      layered,
      LayoutBuilder(
        builder: (context, box) {
          final beside = box.maxWidth >= 480;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (i, e) in entries.indexed) ...[
                if (i > 0 && rule == null)
                  SizedBox(
                    height: theme.stroke,
                    child: ColoredBox(color: c.line),
                  )
                else if (i > 0 &&
                    rule != null &&
                    rule.style != BorderStyle.none &&
                    rule.width > 0)
                  SizedBox(
                    height: rule.width,
                    child: ColoredBox(color: rule.color),
                  ),
                MergeSemantics(
                  child: Padding(
                    padding:
                        layered.padding(Directionality.of(context)) ??
                        const EdgeInsets.symmetric(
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
                                child: lacquerText(
                                  e.term,
                                  caps: true,
                                  style: term,
                                ),
                              ),
                              Expanded(
                                child: lacquerText(e.description, style: words),
                              ),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              lacquerText(e.term, caps: true, style: term),
                              const SizedBox(height: LacquerSpacing.tight),
                              lacquerText(e.description, style: words),
                            ],
                          ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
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
  final Widget title;

  /// When, in the reader's text ("Nov 23").
  final Widget? time;

  /// More about it.
  final Widget? body;

  /// Whether it has happened: a solid brass lozenge, or an outlined one.
  final bool done;
}

/// Moments down a brass line: each a lozenge on the line (solid once it has
/// happened), its title, its time and its text beside it.
///
/// ```dart
/// LacquerTimeline(
///   entries: const [
///     LacquerTimelineEntry(title: Text('Ordered'), time: Text('Nov 20')),
///     LacquerTimelineEntry(title: Text('Delivered'), time: Text('Nov 23'), done: false),
///   ],
/// )
/// ```
class LacquerTimeline extends StatelessWidget {
  /// A timeline of [entries], earliest first.
  const LacquerTimeline({super.key, required this.entries, this.style});

  /// The moments.
  final List<LacquerTimelineEntry> entries;

  /// Overrides, over [LacquerThemeData.timelineStyle]: `edge` the brass of the
  /// line and the lozenges, `foreground` the titles of what has happened,
  /// `textStyle` over the titles' typeface.
  ///
  /// Also `padding` the space inside it; and `fixedSize`, `minimumSize` or
  /// `maximumSize` its size.
  ///
  /// Reads only `foreground`, `edge`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.timelineStyle], const {});
    return lacquerSized(
      layered,
      Column(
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
                          nextDone:
                              i + 1 < entries.length && entries[i + 1].done,
                          metal: layered.sideColor ?? c.metal,
                          line: c.line,
                          open: c.lineStrong,
                          stroke: theme.stroke,
                        ),
                      ),
                    ),
                    const SizedBox(width: LacquerSpacing.small),
                    Expanded(
                      child: Padding(
                        padding:
                            layered.padding(Directionality.of(context)) ??
                            EdgeInsets.only(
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
                                lacquerText(
                                  e.title,
                                  style: theme.textTheme.body
                                      .copyWith(
                                        color: e.done
                                            ? layered.foregroundColor ?? c.text
                                            : c.textMuted,
                                        fontWeight: FontWeight.w500,
                                      )
                                      .merge(layered.textStyle),
                                ),
                                if (e.time != null)
                                  lacquerText(
                                    e.time!,
                                    style: theme.textTheme.secondary.copyWith(
                                      color: c.textMuted,
                                    ),
                                  ),
                              ],
                            ),
                            if (e.body != null) ...[
                              const SizedBox(height: LacquerSpacing.tight),
                              lacquerText(
                                e.body!,
                                style: theme.textTheme.secondary.copyWith(
                                  color: c.textMuted,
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
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('entries', entries.length))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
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
/// (ebony in light mode), inside a brass border. A screen reader hears the name.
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
    this.style,
  });

  /// Their name: said aloud, and its initials shown with no [image].
  final String name;

  /// Their picture.
  final ImageProvider? image;

  /// Its width and height.
  final double size;

  /// Overrides, over [LacquerThemeData.avatarStyle]: `fill` the disc behind the
  /// initials, `foreground` the initials, `textStyle` over their typeface, `side`
  /// the brass ring and `shape` its outline (a disc unless given).
  ///
  /// Also `borderRadius` or `corners` its outline, the lines inside it
  /// concentric; and `fixedSize`, `minimumSize` or `maximumSize` its size.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final LacquerStyle? style;

  /// Up to two initials of [name].
  ///
  /// Capitals are [locale]'s ([upperCaseFor]), each initial on its own.
  static String initialsOf(String name, {Locale? locale}) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '';
    final first = parts.first.characters.first;
    if (parts.length == 1) return upperCaseFor(first, locale);
    return upperCaseFor(first, locale) +
        upperCaseFor(parts.last.characters.first, locale);
  }

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.avatarStyle], const {});
    final face =
        layered.backgroundColor ??
        (c.brightness == Brightness.dark ? c.raised : c.ebony);
    final ink =
        layered.foregroundColor ??
        (c.brightness == Brightness.dark
            ? c.accent
            : Color.lerp(c.metal, const Color(0xFFFFFFFF), 0.3)!);
    final ring =
        layered.side ?? BorderSide(color: c.metal, width: theme.stroke);
    final outline = lacquerAvatarOutline(theme, layered);
    final face0 = lacquerSizeOf(layered, Size.square(size));
    final picture = image != null
        ? Image(
            image: image!,
            fit: BoxFit.cover,
            errorBuilder: (context, _, _) =>
                _initials(face, ink, layered.textStyle),
          )
        : _initials(face, ink, layered.textStyle);
    return Semantics(
      label: name,
      image: image != null,
      child: ExcludeSemantics(
        child: SizedBox.fromSize(
          size: face0,
          child: outline == null
              ? DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: ring.style == BorderStyle.none || ring.width <= 0
                        ? null
                        : Border.all(color: ring.color, width: ring.width),
                  ),
                  child: ClipOval(child: picture),
                )
              : DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: ShapeDecoration(
                    shape: outline.copyWith(side: ring),
                  ),
                  child: ClipPath(
                    clipper: ShapeBorderClipper(
                      shape: outline,
                      textDirection: Directionality.of(context),
                    ),
                    child: picture,
                  ),
                ),
        ),
      ),
    );
  }

  Widget _initials(Color face, Color ink, TextStyle? over) => Builder(
    builder: (context) => ColoredBox(
      color: face,
      child: Center(
        child: Text(
          initialsOf(name, locale: Localizations.maybeLocaleOf(context)),
          textScaler: TextScaler.noScaling,
          style: LacquerTheme.of(context).textTheme.label
              .copyWith(fontSize: size * 0.36, height: 1, color: ink)
              .merge(over),
        ),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('name', name))
      ..add(DoubleProperty('size', size))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

/// Avatars overlapping in a row, each ringed in the background; past [max] a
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
    this.style,
  });

  /// The people.
  final List<LacquerAvatar> avatars;

  /// How many show before a disc counts the rest.
  final int max;

  /// Each disc's width and height.
  final double size;

  /// Overrides, over [LacquerThemeData.avatarStyle], for every disc (each
  /// avatar's own style over it): `fill`, `foreground`, `textStyle`, `side` and
  /// `shape` as [LacquerAvatar.style] reads them, and the same on the disc that
  /// counts the rest.
  ///
  /// Also `borderRadius` or `corners` its outline, the lines inside it
  /// concentric; `padding` the space inside it; and `fixedSize`, `minimumSize`
  /// or `maximumSize` its size.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.avatarStyle], const {});
    final restRing =
        layered.side ?? BorderSide(color: c.lineStrong, width: theme.stroke);
    final shown = avatars.take(max).toList();
    final rest = avatars.length - shown.length;
    final face = lacquerSizeOf(layered, Size.square(size));
    final count = shown.length + (rest > 0 ? 1 : 0);
    final outline = lacquerAvatarOutline(theme, layered);
    final dir = Directionality.of(context);
    // The ring of ground between overlapping faces: the style's padding.
    final gap = layered.padding(dir) ?? const EdgeInsets.all(2);
    // Each face but the last is covered from its end by the next one's
    // ring. They overlap by 30%, less where a face's initials would run
    // under that ring: both letters stay whole.
    var step = face.width * 0.7;
    final lead = dir == TextDirection.ltr ? gap.left : gap.right;
    for (final (i, a) in shown.indexed) {
      if (a.image != null || i == count - 1) continue;
      final own = RawStyleOf([
        a.style?.merge(style) ?? style,
        theme.avatarStyle,
      ], const {});
      final painter = TextPainter(
        text: TextSpan(
          text: LacquerAvatar.initialsOf(
            a.name,
            locale: Localizations.maybeLocaleOf(context),
          ),
          style: theme.textTheme.label
              .copyWith(fontSize: size * 0.36, height: 1)
              .merge(own.textStyle),
        ),
        textDirection: dir,
        maxLines: 1,
      )..layout();
      step = math.max(step, lead + (face.width + painter.width) / 2 + 1);
      painter.dispose();
    }
    final round = outline == null ? null : RawCornerBorder.maybeFrom(outline);
    Widget ringed(Widget child) => DecoratedBox(
      decoration: outline == null
          ? BoxDecoration(color: c.background, shape: BoxShape.circle)
          : ShapeDecoration(
              color: c.background,
              // Concentric with the face's outline, the gap out from it.
              shape: round?.outset(gap) ?? outline,
            ),
      child: Padding(padding: gap, child: child),
    );
    return Semantics(
      label: avatars.map((a) => a.name).join(', '),
      child: ExcludeSemantics(
        child: SizedBox(
          width: count == 0
              ? 0
              : step * (count - 1) + face.width + gap.horizontal,
          height: face.height + gap.vertical,
          child: Stack(
            children: [
              for (final (i, a) in shown.indexed)
                PositionedDirectional(
                  start: step * i,
                  child: ringed(
                    LacquerAvatar(
                      name: a.name,
                      image: a.image,
                      size: size,
                      style: a.style?.merge(style) ?? style,
                    ),
                  ),
                ),
              if (rest > 0)
                PositionedDirectional(
                  start: step * shown.length,
                  child: ringed(
                    SizedBox.fromSize(
                      size: face,
                      child: DecoratedBox(
                        decoration: ShapeDecoration(
                          color: layered.backgroundColor ?? c.surface,
                          shape: (outline ?? const CircleBorder()).copyWith(
                            side: restRing,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            '+$rest',
                            textScaler: TextScaler.noScaling,
                            style: theme.textTheme.secondary
                                .copyWith(
                                  color: layered.foregroundColor ?? c.text,
                                  fontSize: size * 0.34,
                                  fontWeight: FontWeight.w500,
                                )
                                .merge(layered.textStyle),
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
      ..add(IntProperty('max', max))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

/// A count on a small lacquer pill with a brass border, at [child]'s top end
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
    this.style,
  });

  /// What it counts.
  final int count;

  /// What it stands on; null: the pill on its own.
  final Widget? child;

  /// The largest count shown in full.
  final int maxCount;

  /// What a screen reader hears; null: the count.
  final String? semanticLabel;

  /// Overrides, over [LacquerThemeData.badgeStyle]: `fill` the pill,
  /// `foreground` the count, `textStyle` over its typeface, `side` the brass border,
  /// `shape` (as given) or `borderRadius` its outline, `padding` round the
  /// count and `minimumSize` the least pill.
  ///
  /// Also `corners` its outline, the lines inside it concentric; and
  /// `fixedSize` or `maximumSize` its size.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.badgeStyle], const {});
    final dir = Directionality.of(context);
    final digits = RawWidgetsLocalizations.of(context);
    final words = count > maxCount
        ? '${digits.formatDecimal(maxCount)}+'
        : digits.formatDecimal(count);
    final rim = layered.side ?? BorderSide(color: c.metal, width: theme.stroke);
    final fill = layered.backgroundColor ?? c.lacquer;
    final pill = Semantics(
      label: semanticLabel ?? words,
      child: ExcludeSemantics(
        child: Container(
          constraints: lacquerConstraints(layered, minWidth: 20, minHeight: 20),
          padding:
              layered.padding(dir) ?? const EdgeInsets.symmetric(horizontal: 6),
          decoration: switch (layered.shape) {
            final OutlinedBorder shape => ShapeDecoration(
              color: fill,
              shape: shape.copyWith(side: rim),
            ),
            // Steps named per corner over the pill's.
            null when layered.borderRadius == null && layered.corners != null =>
              ShapeDecoration(
                color: fill,
                shape: lacquerShape(
                  theme,
                  RawCorner.full,
                  corners: layered.corners,
                  side: rim,
                ),
              ),
            null => BoxDecoration(
              color: fill,
              borderRadius: layered.borderRadius ?? BorderRadius.circular(10),
              border: rim.style == BorderStyle.none || rim.width <= 0
                  ? null
                  : Border.all(color: rim.color, width: rim.width),
            ),
          },
          child: Center(
            widthFactor: 1,
            child: Text(
              words,
              style: theme.textTheme.secondary
                  .copyWith(
                    color: layered.foregroundColor ?? c.onLacquer,
                    fontSize: 11.5,
                    height: 1.2,
                    fontWeight: FontWeight.w500,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  )
                  .merge(layered.textStyle),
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
    properties
      ..add(IntProperty('count', count))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

/// A picture in a frame strung with brass, its corners the look's cut; with
/// no picture (or one that fails) the frame holds a quiet sunk background and a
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
    this.style,
  });

  /// The picture; null shows the empty frame.
  final ImageProvider? image;

  /// What it shows, for a screen reader.
  final String semanticLabel;

  /// Its shape.
  final double aspectRatio;

  /// How the picture fills the frame.
  final BoxFit fit;

  /// Overrides for its frame: `side` the brass string, `shape` (as given),
  /// `borderRadius` or `corners` the frame's outline, `fill` the empty frame's
  /// background and `iconColor` its glyph.
  ///
  /// Reads only `fill`, `iconColor`, `side`, `shape`, `borderRadius` and
  /// `corners`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style], const {});
    final shape = lacquerShape(
      theme,
      RawCorner.medium,
      side: BorderSide(color: c.metal, width: theme.stroke),
      styleSide: layered.side,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    final empty = ColoredBox(
      color: layered.backgroundColor ?? c.sunk,
      child: Center(
        child: lacquerGlyph(
          context,
          LacquerGlyph.image,
          size: 28,
          color: layered.iconColor ?? c.textMuted,
        ),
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
      ..add(DoubleProperty('aspectRatio', aspectRatio))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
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
  const LacquerSkeleton({super.key, this.width, this.height = 16, this.style});

  /// Its width; null: as wide as it may.
  final double? width;

  /// Its height.
  final double height;

  /// Overrides: `fill` the block at full strength (it breathes to half),
  /// `shape` (as given), `borderRadius` or `corners` its outline.
  ///
  /// Also `side` its border; and `fixedSize`, `minimumSize` or `maximumSize` its
  /// size.
  ///
  /// Reads only `fill`, `side`, `shape`, `borderRadius`, `corners`,
  /// `minimumSize`, `maximumSize` and `fixedSize`.
  final LacquerStyle? style;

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
    final layered = RawStyleOf([widget.style], const {});
    final tone = layered.backgroundColor ?? c.line;
    final shape = lacquerShape(
      theme,
      RawCorner.extraSmall,
      styleSide: layered.side,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _breath,
        builder: (context, _) => lacquerSized(
          layered,
          SizedBox(
            width: widget.width ?? double.infinity,
            height: widget.height,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                // The hairline between rows, at full and half strength: never
                // louder than a row's own line, on whatever lacquer it stands.
                color: tone.withValues(
                  alpha:
                      tone.a *
                      (1 - 0.5 * Curves.easeInOut.transform(_breath.value)),
                ),
                shape: shape,
              ),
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
/// const LacquerMeter(value: 0.62, label: Text('Storage'), valueText: '6.2 of 10 GB')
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
    this.style,
  });

  /// The reading, from 0 to [max].
  final double value;

  /// What it measures.
  final Widget label;

  /// The top of the scale.
  final double max;

  /// Past this, the reading turns to the danger red; null: never.
  final double? high;

  /// The reading as text; null: a percentage.
  final String? valueText;

  /// Overrides, over [LacquerThemeData.progressStyle]: `fill` the reading (the
  /// danger red past [high] stays), `edge` the track's border, `foreground` the
  /// label and `textStyle` over its typeface.
  ///
  /// Also `fixedSize`, `minimumSize` or `maximumSize` its size.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.progressStyle], const {});
    // A scale with no top reads empty.
    final t = max <= 0 ? 0.0 : (value / max).clamp(0.0, 1.0);
    final over = high != null && value > high!;
    final said = valueText ?? '${(t * 100).round()}%';
    // The scale's track: 8 high and the row's width, or the style's size.
    final track = lacquerSizeOf(layered, const Size(double.infinity, 8));
    return Semantics(
      label: lacquerTextOf(label),
      value: said,
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            // The figure stands at the end of the label's line, or under
            // it where the two don't fit beside each other.
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: LacquerSpacing.small,
              children: [
                lacquerText(
                  label,
                  style: theme.textTheme.body
                      .copyWith(color: layered.foregroundColor ?? c.text)
                      .merge(layered.textStyle),
                ),
                Text(
                  said,
                  style: theme.textTheme.secondary.copyWith(
                    color: over ? c.danger : c.textMuted,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: LacquerSpacing.small),
            SizedBox(
              width: track.width.isFinite ? track.width : null,
              height: track.height,
              child: CustomPaint(
                painter: _MeterPainter(
                  t: t,
                  track: c.sunk,
                  rim: layered.sideColor ?? c.line,
                  fill: over ? c.danger : layered.backgroundColor ?? c.metal,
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
      ..add(DoubleProperty('max', max))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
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
/// tone at its start, a glyph in the tone, its title and text and its
/// actions. [live] has a screen reader say it as it arrives.
///
/// ```dart
/// LacquerBanner(
///   title: const Text('You are offline'),
///   message: const Text('Changes will sync when you reconnect.'),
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
    this.style,
  });

  /// What it says first.
  final Widget title;

  /// More text under it.
  final Widget? message;

  /// Its tone.
  final LacquerTone tone;

  /// Its glyph; null: the tone's own.
  final Widget? icon;

  /// Buttons at its foot (text buttons).
  final List<Widget> actions;

  /// Whether a screen reader says it as it arrives.
  final bool live;

  /// Overrides, over [LacquerThemeData.bannerStyle]: `fill` the panel, `side`
  /// its hairline, `shape` (as given), `borderRadius` or `corners` its outline,
  /// `iconColor` the tone's band and glyph, `foreground` the title, `textStyle`
  /// over its typeface and `padding` round the text.
  ///
  /// Also `iconSize` its glyphs; and `fixedSize`, `minimumSize` or
  /// `maximumSize` its size.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and `iconSize`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.bannerStyle], const {});
    final toneInk = switch (tone) {
      LacquerTone.neutral => c.textMuted,
      LacquerTone.info => c.info,
      LacquerTone.success => c.success,
      LacquerTone.warning =>
        c.brightness == Brightness.dark ? c.accent : c.warning,
      LacquerTone.danger => c.danger,
    };
    final ink = layered.iconColor ?? toneInk;
    final glyph =
        icon ??
        lacquerGlyph(context, switch (tone) {
          LacquerTone.neutral || LacquerTone.info => RawGlyph.info,
          LacquerTone.success => RawGlyph.success,
          LacquerTone.warning => RawGlyph.warning,
          LacquerTone.danger => RawGlyph.error,
        });
    final shape = lacquerShape(
      theme,
      RawCorner.small,
      side: BorderSide(color: c.line, width: theme.stroke),
      styleSide: layered.side,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    final dir = Directionality.of(context);
    return Semantics(
      container: true,
      liveRegion: live,
      child: lacquerSized(
        layered,
        DecoratedBox(
          decoration: ShapeDecoration(
            color: layered.backgroundColor ?? c.surface,
            shape: shape,
          ),
          child: ClipPath(
            clipper: ShapeBorderClipper(shape: shape, textDirection: dir),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(width: 4, child: ColoredBox(color: ink)),
                  Expanded(
                    child: Padding(
                      padding:
                          layered.padding(dir) ??
                          const EdgeInsetsDirectional.fromSTEB(12, 12, 16, 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 1),
                            child: IconTheme.merge(
                              data: IconThemeData(
                                size: layered.iconSize ?? 20,
                                color: ink,
                              ),
                              child: glyph,
                            ),
                          ),
                          const SizedBox(width: LacquerSpacing.medium),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                lacquerText(
                                  title,
                                  style: theme.textTheme.body
                                      .copyWith(
                                        color:
                                            layered.foregroundColor ?? c.text,
                                        fontWeight: FontWeight.w500,
                                      )
                                      .merge(layered.textStyle),
                                ),
                                if (message != null) ...[
                                  const SizedBox(height: 2),
                                  lacquerText(
                                    message!,
                                    style: theme.textTheme.secondary.copyWith(
                                      color: c.textMuted,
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
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(EnumProperty<LacquerTone>('tone', tone))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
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
/// text and its actions.
///
/// ```dart
/// const LacquerStatusView(
///   status: LacquerStatus.empty,
///   title: Text('No books yet'),
///   message: Text('Books you add appear here.'),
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
    this.style,
  });

  /// The state it shows.
  final LacquerStatus status;

  /// What it says first.
  final Widget title;

  /// More text under it.
  final Widget? message;

  /// Its glyph; null: the state's own.
  final Widget? icon;

  /// Buttons under it.
  final List<Widget> actions;

  /// Overrides, over [LacquerThemeData.statusViewStyle]: `edge` the lozenge's
  /// brass, `fill` its background, `iconColor` the glyph, `foreground` the title,
  /// `textStyle` over its typeface and `padding` round the whole.
  ///
  /// Also `iconSize` its glyphs; and `fixedSize`, `minimumSize` or
  /// `maximumSize` its size.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `padding`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `textStyle` and `iconSize`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.statusViewStyle], const {});
    final ink =
        layered.iconColor ??
        switch (status) {
          LacquerStatus.empty => c.accent,
          LacquerStatus.error => c.danger,
          LacquerStatus.loading => c.accent,
          LacquerStatus.success => c.success,
        };
    final glyph =
        icon ??
        lacquerGlyph(context, switch (status) {
          LacquerStatus.empty => LacquerGlyph.empty,
          LacquerStatus.error => RawGlyph.error,
          LacquerStatus.loading => RawGlyph.busy,
          LacquerStatus.success => RawGlyph.success,
        });
    return Semantics(
      container: true,
      liveRegion: status != LacquerStatus.empty,
      child: Padding(
        padding:
            layered.padding(Directionality.of(context)) ??
            const EdgeInsets.all(LacquerSpacing.large),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.fromSize(
              size: lacquerSizeOf(layered, const Size.square(72)),
              child: CustomPaint(
                painter: _FramePainter(
                  layered.sideColor ?? c.metal,
                  layered.backgroundColor ?? c.surface,
                  theme.stroke,
                ),
                child: Center(
                  child: status == LacquerStatus.loading
                      ? const LacquerSpinner(size: 28)
                      : IconTheme.merge(
                          data: IconThemeData(
                            size: layered.iconSize ?? 26,
                            color: ink,
                          ),
                          child: glyph,
                        ),
                ),
              ),
            ),
            const SizedBox(height: LacquerSpacing.regular),
            lacquerText(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.heading
                  .copyWith(color: layered.foregroundColor ?? c.text)
                  .merge(layered.textStyle),
            ),
            if (message != null) ...[
              const SizedBox(height: LacquerSpacing.small),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: lacquerText(
                  message!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.body.copyWith(color: c.textMuted),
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
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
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
    this.style,
  });

  /// Which way it runs.
  final Axis axis;

  /// The space before it.
  final double indent;

  /// The space after it.
  final double endIndent;

  /// Whether it is the brass rule with a lozenge.
  final bool ornament;

  /// Overrides, over [LacquerThemeData.dividerStyle]: `side` the rule's colour
  /// and width (no width or [BorderStyle.none]: no rule, the space kept), `edge`
  /// the colour alone.
  ///
  /// Also `padding` the space inside it; and `fixedSize`, `minimumSize` or
  /// `maximumSize` its size.
  ///
  /// Reads only `edge`, `side`, `padding`, `minimumSize`, `maximumSize` and
  /// `fixedSize`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.dividerStyle], const {});
    final side = layered.side;
    final bare =
        side != null && (side.style == BorderStyle.none || side.width <= 0);
    final stroke = side == null || bare ? theme.stroke : side.width;
    final tone = bare
        ? const Color(0x00000000)
        : side?.color ?? layered.sideColor ?? (ornament ? c.metal : c.line);
    final across = axis == Axis.horizontal;
    return ExcludeSemantics(
      child: Padding(
        padding:
            layered.padding(Directionality.of(context)) ??
            (across
                ? EdgeInsetsDirectional.only(start: indent, end: endIndent)
                : EdgeInsets.only(top: indent, bottom: endIndent)),
        child: lacquerSized(
          layered,
          SizedBox(
            width: across ? double.infinity : (ornament ? 10 : stroke),
            height: across ? (ornament ? 10 : stroke) : double.infinity,
            child: CustomPaint(
              painter: _RulePainter(
                color: tone,
                stroke: stroke,
                lozenge: ornament,
                across: across,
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
      ..add(EnumProperty<Axis>('axis', axis))
      ..add(FlagProperty('ornament', value: ornament, ifTrue: 'ornament'))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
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

/// An avatar's outline from [style]: its `shape` as given, else its
/// `borderRadius` or `corners` on a disc's corners; null, the disc.
OutlinedBorder? lacquerAvatarOutline(
  LacquerThemeData theme,
  RawStyleOf style,
) =>
    style.shape ??
    (style.borderRadius != null || style.corners != null
        ? lacquerShape(
            theme,
            RawCorner.full,
            corners: style.corners,
            borderRadius: style.borderRadius,
          )
        : null);
