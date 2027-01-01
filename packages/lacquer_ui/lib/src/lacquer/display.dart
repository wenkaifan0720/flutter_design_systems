/// Components that show content: disclosures, accordions, tables, timelines,
/// avatars, badges, pictures, skeletons, meters, banners, status views and
/// dividers.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'charts.dart' show lacquerSeriesColor;
import 'feedback.dart' show LacquerSpinner;
import 'corners.dart';
import 'paint.dart';
import 'plate.dart';
import 'states.dart';
import 'words_fit.dart';
import 'lists.dart' show LacquerListGroup;
import 'theme.dart';
import 'wide_focus.dart';

export 'package:ui_core/ui_core.dart' show RawMeterPart;

/// A row that opens and closes what is below it. In a [LacquerAccordion], give
/// it a [value].
///
/// ```dart
/// LacquerDisclosure(
///   title: const Text('Reading notes'),
///   child: Text('Kept on this phone only.'),
/// )
/// ```
class LacquerDisclosure extends StatefulWidget {
  /// A section with [title] and [child].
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

  /// The title.
  final Widget title;

  /// What it shows when it is open.
  final Widget child;

  /// A second line below the title.
  final Widget? subtitle;

  /// Whether it is open, when the caller keeps it; null: it keeps its own.
  final bool? expanded;

  /// Whether it is open at first, when [expanded] is null.
  final bool initiallyExpanded;

  /// Called with true when it opens, and with false when it closes.
  final ValueChanged<bool>? onExpansionChanged;

  /// Its style, over [LacquerThemeData.disclosureStyle].
  ///
  /// Also uses `iconColor`.
  final LacquerStyle? style;

  /// The value that a [LacquerAccordion] knows it by; without one, it keeps for
  /// itself whether it is open.
  final Object? value;

  /// The level of the title as a heading for a screen reader, from 1 to 6; null
  /// uses that of the [LacquerAccordion].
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

/// A group of disclosures with lines between them.
///
/// Each keeps for itself whether it is open. For only one open at a time, use a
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

/// Sections that open and close below their titles, such as questions with
/// their answers.
///
/// Give each [LacquerDisclosure] in it a `value`. The accordion remembers what
/// is open, from [initiallyExpanded] on. To keep that yourself, set [expanded]
/// and change it in [onExpansionChanged].
///
/// ```dart
/// LacquerAccordion<String>(multiple: false, children: const [LacquerDisclosure(value: 'shipping', title: Text('Shipping'), child: Text('Three days.')), LacquerDisclosure(value: 'returns', title: Text('Returns'), child: Text('Thirty days.'))])
/// ```
class LacquerAccordion<T> extends StatelessWidget {
  /// An accordion with [children].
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

  /// The sections.
  final List<Widget> children;

  /// The values of the open sections; when null, the accordion keeps them
  /// itself.
  final Set<T>? expanded;

  /// The values of the sections that are open at first, when [expanded] is
  /// null.
  final Set<T> initiallyExpanded;

  /// Called with the values of the open sections when one opens or closes.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// Whether several can be open at once.
  final bool multiple;

  /// Whether the open section can be closed when [multiple] is false.
  final bool collapsible;

  /// The level of the titles as headings, from 1 to 6. A section's own
  /// `headingLevel` comes first.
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

/// A column of a [LacquerTable].
@immutable
class LacquerTableColumn {
  /// A column with the heading [label].
  const LacquerTableColumn(this.label, {this.numeric = false, this.flex = 1});

  /// The heading.
  final Widget label;

  /// Whether it holds numbers, which are aligned at the end.
  final bool numeric;

  /// Its share of the width.
  final int flex;
}

/// A table of text. Where the columns don't fit, it scrolls to the side.
///
/// ```dart
/// LacquerTable(
///   columns: const [LacquerTableColumn(Text('Title')), LacquerTableColumn(Text('Pages'), numeric: true)],
///   rows: const [[Text('Orlando'), Text('329')], [Text('Beloved'), Text('324')]],
/// )
/// ```
class LacquerTable extends StatelessWidget {
  /// A table with [columns] and [rows].
  const LacquerTable({
    super.key,
    required this.columns,
    required this.rows,
    this.minColumnWidth = 96,
    this.style,
  });

  /// The columns.
  final List<LacquerTableColumn> columns;

  /// The rows, each with a cell for every column.
  final List<List<Widget>> rows;

  /// The least width of a column, below which the table scrolls.
  final double minColumnWidth;

  /// Its style, over [LacquerThemeData.tableStyle].
  ///
  /// Doesn't use `shape`, `borderRadius`, `corners` and `iconSize`. Also uses
  /// `sideColor`.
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

/// A term of a [LacquerDescriptionList], and what it means.
@immutable
class LacquerDescription {
  /// [term] with its [description].
  const LacquerDescription(this.term, this.description);

  /// What is described.
  final Widget term;

  /// What it is.
  final Widget description;
}

/// Terms with their details. On a phone, the detail is below its term.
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

  /// The terms with their details.
  final List<LacquerDescription> entries;

  /// Its style, over [LacquerThemeData.tableStyle].
  ///
  /// Doesn't use `backgroundColor`, `shape`, `borderRadius`, `corners` and
  /// `iconSize`.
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

/// An event of a [LacquerTimeline].
@immutable
class LacquerTimelineEntry {
  /// An event with [title].
  const LacquerTimelineEntry({
    required this.title,
    this.time,
    this.body,
    this.done = true,
    this.mark,
  });

  /// What happened.
  final Widget title;

  /// The time or the date.
  final Widget? time;

  /// More about it.
  final Widget? body;

  /// Whether it has happened, which fills its mark.
  final bool done;

  /// A mark of your own, 20 wide at the normal text size, such as a
  /// `LacquerWorkMark`. It doesn't show whether the event is [done].
  final Widget? mark;
}

/// A list of events in the order of time, such as the history of an order.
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
  /// A timeline of [entries].
  const LacquerTimeline({super.key, required this.entries, this.style});

  /// The events, the earliest first.
  final List<LacquerTimelineEntry> entries;

  /// Its style, over [LacquerThemeData.timelineStyle].
  ///
  /// Uses only `foregroundColor`, `sideColor`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `textStyle`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.timelineStyle], const {});
    final mark = MediaQuery.textScalerOf(context).scale(20);
    final wide = entries.any((e) => e.mark != null)
        ? math.max(28.0, mark + 8)
        : 28.0;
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
                      width: wide,
                      child: CustomPaint(
                        painter: _TimelineMark(
                          mark: e.mark == null ? null : mark,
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
                        child: e.mark == null
                            ? null
                            : Align(
                                alignment: Alignment.topCenter,
                                child: e.mark,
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
    required this.mark,
    required this.done,
    required this.first,
    required this.last,
    required this.nextDone,
    required this.metal,
    required this.line,
    required this.open,
    required this.stroke,
  });

  /// The height of a mark of the app's own; null draws the diamond.
  final double? mark;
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
    final own = this.mark;
    final mark = own ?? 12.0;
    final centre = Offset(size.width / 2, own == null ? 11 : own / 2);
    if (!last) {
      canvas.drawLine(
        Offset(centre.dx, centre.dy + mark / 2 + 3),
        Offset(centre.dx, size.height),
        Paint()
          ..color = done && nextDone ? metal : line
          ..strokeWidth = stroke,
      );
    }
    if (own != null) return;
    final path = lacquerLozengePath(centre, Size.square(mark));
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
      old.mark != mark ||
      old.done != done ||
      old.first != first ||
      old.last != last ||
      old.nextDone != nextDone ||
      old.metal != metal ||
      old.line != line ||
      old.open != open ||
      old.stroke != stroke;
}

/// A person's picture, or their initials.
///
/// ```dart
/// const LacquerAvatar(name: 'Virginia Woolf')
/// ```
class LacquerAvatar extends StatelessWidget {
  /// An avatar for [name].
  const LacquerAvatar({
    super.key,
    required this.name,
    this.image,
    this.size = 40,
    this.style,
  });

  /// The person's name, for the initials and for a screen reader.
  final String name;

  /// Their picture.
  final ImageProvider? image;

  /// The width and height.
  final double size;

  /// Its style, over [LacquerThemeData.avatarStyle].
  ///
  /// Doesn't use `padding` and `iconSize`.
  final LacquerStyle? style;

  /// The initials of [name]: the first letters of its first and its last word,
  /// as capitals in [locale].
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

/// The avatars of several people, partly on top of each other, with a number
/// for the rest.
///
/// ```dart
/// const LacquerAvatarGroup(
///   avatars: [LacquerAvatar(name: 'Ada Lovelace'), LacquerAvatar(name: 'Alan Turing')],
/// )
/// ```
class LacquerAvatarGroup extends StatelessWidget {
  /// A group of [avatars].
  const LacquerAvatarGroup({
    super.key,
    required this.avatars,
    this.max = 4,
    this.size = 36,
    this.style,
  });

  /// The avatars.
  final List<LacquerAvatar> avatars;

  /// How many are shown before the rest are counted.
  final int max;

  /// The width and height of an avatar.
  final double size;

  /// Its style, over [LacquerThemeData.avatarStyle].
  ///
  /// Doesn't use `iconSize`.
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
    final step = avatarGroupStep(
      context,
      step: face.width * 0.7,
      size: face.width,
      ring: dir == TextDirection.ltr ? gap.left : gap.right,
      initials: [
        for (final (i, a) in shown.indexed)
          if (i < count - 1 && a.image == null)
            (
              LacquerAvatar.initialsOf(
                a.name,
                locale: Localizations.maybeLocaleOf(context),
              ),
              theme.textTheme.label
                  .copyWith(fontSize: size * 0.36, height: 1)
                  .merge(
                    RawStyleOf([
                      a.style?.merge(style) ?? style,
                      theme.avatarStyle,
                    ], const {}).textStyle,
                  ),
            ),
      ],
    );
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
                            '+${RawWidgetsLocalizations.of(context).formatDecimal(rest)}',
                            // "+2" in either direction.
                            textDirection: TextDirection.ltr,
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

/// A count at the corner of [child], or alone.
///
/// Past [maxCount] it shows that number and a plus. At 0 it isn't shown.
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

  /// The number.
  final int count;

  /// What the badge is on; null shows the badge alone.
  final Widget? child;

  /// The largest number it shows.
  final int maxCount;

  /// What a screen reader reads; the number when null.
  final String? semanticLabel;

  /// Its style, over [LacquerThemeData.badgeStyle].
  ///
  /// Doesn't use `iconSize`.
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
              borderRadius:
                  layered.borderRadius ??
                  BorderRadius.circular(
                    math.min(
                      10,
                      theme.shapeScheme.corners.fullMaxRadius ??
                          double.infinity,
                    ),
                  ),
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

/// A picture in a frame. Without one, or when it doesn't load, it shows an
/// icon.
///
/// ```dart
/// const LacquerMedia(image: null, semanticLabel: 'The cover of Orlando')
/// ```
class LacquerMedia extends StatelessWidget {
  /// A frame for [image].
  const LacquerMedia({
    super.key,
    required this.image,
    required this.semanticLabel,
    this.aspectRatio = 4 / 3,
    this.fit = BoxFit.cover,
    this.style,
  });

  /// The picture; null shows an icon.
  final ImageProvider? image;

  /// What the picture shows, for a screen reader.
  final String semanticLabel;

  /// The width divided by the height.
  final double aspectRatio;

  /// How the picture fills the frame.
  final BoxFit fit;

  /// Its style. The theme has none for it.
  ///
  /// Uses only `backgroundColor`, `iconColor`, `side`, `shape`, `borderRadius`
  /// and `corners`.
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

/// A placeholder for content that is loading. A screen reader skips it.
///
/// ```dart
/// const LacquerSkeleton(width: 160)
/// ```
class LacquerSkeleton extends StatelessWidget {
  /// A placeholder of [width] by [height].
  const LacquerSkeleton({super.key, this.width, this.height = 16, this.style});

  /// The width; null fills the space, or is 160 in a [Row].
  final double? width;

  /// The height.
  final double height;

  /// Its style. The theme has none for it.
  ///
  /// Doesn't use `foregroundColor`, `padding`, `textStyle` and `iconSize`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style], const {});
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
      child: RawLoopBuilder(
        time: const Duration(milliseconds: 1400),
        running: !rawReduceMotionOf(context),
        reverse: true,
        builder: (context, breath, _) => lacquerSized(
          layered,
          LimitedBox(
            maxWidth: width ?? 160,
            child: SizedBox(
              width: width ?? double.infinity,
              height: height,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  // The hairline between rows, at full and half strength: never
                  // louder than a row's own line, on whatever lacquer it stands.
                  color: tone.withValues(
                    alpha:
                        tone.a * (1 - 0.5 * Curves.easeInOut.transform(breath)),
                  ),
                  shape: shape,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A bar that shows how much of something is used, such as a disk.
///
/// For the progress of a task, use a `LacquerProgress`. For several values in
/// one bar, use [LacquerMeter.parts].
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
  }) : parts = null,
       total = null,
       freeLabel = null,
       formatValue = null,
       legend = false,
       onActivePartChanged = null;

  /// A meter with several values that fill a whole, such as a disk, with their
  /// names below.
  ///
  /// The mouse, a finger or the arrow keys highlight one.
  ///
  /// ```dart
  /// LacquerMeter.parts(const [RawMeterPart('Photos', 84.2), RawMeterPart('Videos', 61)], label: const Text('Storage'), total: 256, freeLabel: 'Free', formatValue: (value) => '$value GB')
  /// ```
  const LacquerMeter.parts(
    List<RawMeterPart> this.parts, {
    super.key,
    required this.label,
    this.total,
    this.freeLabel,
    this.formatValue,
    this.legend = true,
    this.onActivePartChanged,
    this.valueText,
    this.style,
  }) : value = 0,
       max = 1,
       high = null;

  /// The parts; null for a meter with one [value].
  final List<RawMeterPart>? parts;

  /// The value of the whole. When it is null or less than the sum of the
  /// [parts], the sum is the whole.
  final double? total;

  /// The label for what is left of [total], such as "Free"; null for none.
  final String? freeLabel;

  /// Writes one of the values in [parts], such as with a unit; as a plain
  /// number when null.
  final String Function(double value)? formatValue;

  /// Whether the names and values of [parts] are listed below the bar.
  final bool legend;

  /// Called with the index of the picked part, which is the length of [parts]
  /// for what is left, and with null when none is picked.
  final ValueChanged<int?>? onActivePartChanged;

  /// The value, from 0 to [max].
  final double value;

  /// What it measures.
  final Widget label;

  /// The highest value.
  final double max;

  /// Above this the meter has the colour of errors; null for no such limit.
  final double? high;

  /// The value as text. When null, it is a percentage, or nothing with [parts].
  final String? valueText;

  /// Its style, over [LacquerThemeData.progressStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `sideColor`,
  /// `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    if (parts != null) return _PartsMeter(this);
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.progressStyle], const {});
    // A scale with no top reads empty.
    final t = max <= 0 ? 0.0 : (value / max).clamp(0.0, 1.0);
    final over = high != null && value > high!;
    final said =
        valueText ?? RawWidgetsLocalizations.of(context).formatPercent(t);
    // The scale's track: 8 high and the row's width, or the style's size.
    final track = lacquerSizeOf(layered, const Size(double.infinity, 8));
    return RawValueSemantics(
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
      ..add(IterableProperty<RawMeterPart>('parts', parts, defaultValue: null))
      ..add(DoubleProperty('total', total, defaultValue: null))
      ..add(StringProperty('freeLabel', freeLabel, defaultValue: null))
      ..add(FlagProperty('legend', value: legend, ifTrue: 'legend'))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

// A meter of several parts: its label and value, the parts inlaid in their track,
// and a line for each.
class _PartsMeter extends StatelessWidget {
  const _PartsMeter(this.meter);

  final LacquerMeter meter;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([meter.style, theme.progressStyle], const {});
    final track = lacquerSizeOf(layered, const Size(double.infinity, 16));
    return RawPartsMeter(
      parts: meter.parts!,
      total: meter.total,
      freeLabel: meter.freeLabel,
      formatValue: meter.formatValue,
      onActivePartChanged: meter.onActivePartChanged,
      semanticLabel: lacquerTextOf(meter.label) ?? '',
      motion: theme.motion.colour,
      builder: (context, details) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: LacquerSpacing.small,
            children: [
              lacquerText(
                meter.label,
                style: theme.textTheme.body
                    .copyWith(color: layered.foregroundColor ?? c.text)
                    .merge(layered.textStyle),
              ),
              if (meter.valueText case final said?)
                Text(said, style: _figures(theme)),
            ],
          ),
          const SizedBox(height: LacquerSpacing.tight),
          RawPartsMeterBar(
            child: Padding(
              // A little more to point at than the track itself.
              padding: const EdgeInsets.symmetric(
                vertical: LacquerSpacing.tight,
              ),
              child: SizedBox(
                width: track.width.isFinite ? track.width : null,
                height: track.height,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.sunk,
                    border: Border.all(
                      color: layered.sideColor ?? c.lineStrong,
                      width: theme.stroke,
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(theme.stroke + 1),
                    child: LayoutBuilder(
                      builder: (context, box) =>
                          _inlaid(context, details, box.maxWidth),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (meter.legend) ...[
            const SizedBox(height: LacquerSpacing.tight),
            _legend(context, details, layered),
          ],
        ],
      ),
    );
  }

  TextStyle _figures(LacquerThemeData theme) => theme.textTheme.secondary
      .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

  Color _colorOf(LacquerColors c, RawPartsMeterDetails details, int i) =>
      details.parts[i].color ?? lacquerSeriesColor(c, i);

  Widget _inlaid(
    BuildContext context,
    RawPartsMeterDetails details,
    double width,
  ) {
    final c = LacquerTheme.of(context).colors;
    final time = rawReduceMotionOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 160);
    final children = <Widget>[];
    var from = 0.0;
    for (final (i, part) in details.parts.indexed) {
      if (part.share <= 0) continue;
      final end = math.min(
        width,
        math.max(from + 4, (part.start + part.share) * width),
      );
      children.add(
        PositionedDirectional(
          start: from,
          // A joint of the track shows between two parts.
          width: math.max(0, end - from - 1),
          top: 0,
          bottom: 0,
          child: AnimatedOpacity(
            opacity: details.active == null || details.active == i ? 1 : 0.35,
            duration: time,
            child: ColoredBox(color: _colorOf(c, details, i)),
          ),
        ),
      );
      from = end;
    }
    return Stack(children: children);
  }

  Widget _legend(
    BuildContext context,
    RawPartsMeterDetails details,
    RawStyleOf layered,
  ) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final scaler = MediaQuery.textScalerOf(context);
    final words = theme.textTheme.body
        .copyWith(color: layered.foregroundColor ?? c.text)
        .merge(layered.textStyle);
    final all = [...details.parts, ?details.free];
    Widget row(int i) {
      final free = i == details.parts.length;
      final picked = details.active == i;
      return RawPartsMeterItem(
        index: i,
        child: LacquerStateSprings(
          states: {
            if (picked) WidgetState.hovered,
            if (picked && details.states.contains(WidgetState.focused))
              WidgetState.focused,
          },
          builder: (context, v, child) => CustomPaint(
            painter: LacquerPlatePainter(
              LacquerPlate(
                shape: lacquerShape(theme, RawCorner.extraSmall),
                colors: c,
                overlay: lacquerPlateOverlay(v, c.text, metal: c.metal),
                lines: c.accent,
                linesT: v.focus,
                linesInset: 3,
              ),
              Directionality.of(context),
            ),
            child: child,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: math.max(
                36,
                RawTapTargets.of(context).sizeOn().height,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: LacquerSpacing.small,
                vertical: LacquerSpacing.tight,
              ),
              child: Row(
                children: [
                  CustomPaint(
                    size: Size(scaler.scale(11), scaler.scale(15)),
                    painter: _PartMark(
                      free ? c.lineStrong : _colorOf(c, details, i),
                      // What is free is a line left empty, as in the track.
                      stroke: free ? 1.2 : null,
                    ),
                  ),
                  const SizedBox(width: LacquerSpacing.small),
                  // The value goes under its name where both have no room.
                  Expanded(
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: LacquerSpacing.small,
                      children: [
                        Text(all[i].label, style: words),
                        Text(all[i].valueText, style: _figures(theme)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, box) {
        // The rows' plates reach past the track at both sides, so that their
        // marks and values stand in line with its ends.
        const gap = LacquerSpacing.small, past = LacquerSpacing.small;
        final wide = box.maxWidth + 2 * past;
        final two = wide >= scaler.scale(202) * 2 + gap;
        final across = two ? (wide - gap) / 2 : wide;
        return OverflowBox(
          maxWidth: wide,
          fit: OverflowBoxFit.deferToChild,
          child: Wrap(
            spacing: gap,
            children: [
              for (var i = 0; i < all.length; i++)
                SizedBox(width: across, child: row(i)),
            ],
          ),
        );
      },
    );
  }
}

// A part's lozenge beside its name.
class _PartMark extends CustomPainter {
  const _PartMark(this.color, {this.stroke});

  final Color color;
  final double? stroke;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    lacquerLozengePath(
      size.center(Offset.zero),
      Size(size.width - (stroke ?? 0), size.height - (stroke ?? 0)),
    ),
    Paint()
      ..color = color
      ..style = stroke == null ? PaintingStyle.fill : PaintingStyle.stroke
      ..strokeWidth = stroke ?? 0,
  );

  @override
  bool shouldRepaint(_PartMark old) =>
      old.color != color || old.stroke != stroke;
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

/// A message that stays on the page until it is dealt with, with an icon for
/// its [tone] and [actions] below.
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

  /// The title.
  final Widget title;

  /// A text below the title.
  final Widget? message;

  /// What the message means, which decides its colour and icon.
  final LacquerTone tone;

  /// The icon; null uses that of the [tone].
  final Widget? icon;

  /// Buttons below the text.
  final List<Widget> actions;

  /// Whether a screen reader reads it as soon as it appears.
  final bool live;

  /// Its style, over [LacquerThemeData.bannerStyle].
  ///
  /// Also uses `iconColor`.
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

/// What a [LacquerStatusView] says.
enum LacquerStatus {
  /// There is nothing here yet.
  empty,

  /// Something went wrong.
  error,

  /// Something is loading.
  loading,

  /// Something is done.
  success,
}

/// What a page or a panel shows when it has no content: why, and what the user
/// can do.
///
/// ```dart
/// const LacquerStatusView(
///   status: LacquerStatus.empty,
///   title: Text('No books yet'),
///   message: Text('Books you add appear here.'),
/// )
/// ```
class LacquerStatusView extends StatelessWidget {
  /// A view with [title].
  const LacquerStatusView({
    super.key,
    required this.status,
    required this.title,
    this.message,
    this.icon,
    this.actions = const [],
    this.style,
  });

  /// What it says, which decides its colour and icon.
  final LacquerStatus status;

  /// The title.
  final Widget title;

  /// A text below the title, such as the reason or what to do.
  final Widget? message;

  /// The icon; null uses that of the [status].
  final Widget? icon;

  /// The buttons below the text.
  final List<Widget> actions;

  /// Its style, over [LacquerThemeData.statusViewStyle].
  ///
  /// Doesn't use `side`, `shape`, `borderRadius` and `corners`. Also uses
  /// `iconColor` and `sideColor`.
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

/// Draws the diamond that the icon of a status view is in.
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

/// A thin line. With [ornament] it is a metal line with a diamond in the
/// middle, for the end of a section.
///
/// ```dart
/// const LacquerDivider(ornament: true)
/// ```
class LacquerDivider extends StatelessWidget {
  /// A line.
  const LacquerDivider({
    super.key,
    this.axis = Axis.horizontal,
    this.indent = 0,
    this.endIndent = 0,
    this.ornament = false,
    this.style,
  });

  /// Its direction.
  final Axis axis;

  /// The space before the line.
  final double indent;

  /// The space after the line.
  final double endIndent;

  /// Whether it is a metal line with a diamond in the middle.
  final bool ornament;

  /// Its style, over [LacquerThemeData.dividerStyle].
  ///
  /// Uses only `sideColor`, `side`, `padding`, `minimumSize`, `maximumSize` and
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

/// The outline of an avatar from [style]; null is a circle.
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
