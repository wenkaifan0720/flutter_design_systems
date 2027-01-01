/// Ways to show content: disclosures, tables, lists of details, the timeline,
/// avatars, badges, tags, pictures, dividers, skeletons and meters.
library;

import 'parts/part_style.dart';

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart'
    show
        BoxHitTestResult,
        ContainerBoxParentData,
        ContainerRenderObjectMixin,
        RenderBoxContainerDefaultsMixin;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'feedback.dart';
import 'fonts.dart';
import 'parts/chevron.dart';
import 'parts/gels.dart';
import 'parts/menu_parts.dart' show glossRowGlaze;
import 'parts/socket_rim.dart';
import 'surface.dart';
import 'parts/content.dart';
import 'theme.dart';
import 'parts/corners.dart';

export 'package:ui_core/ui_core.dart' show RawMeterPart;

/// A title that opens and closes the [child] under it.
///
/// In a [GlossDisclosureGroup] or a [GlossAccordion] the arrow keys move
/// between the titles. A screen reader reads the title as a button, open or
/// closed.
///
/// ```dart
/// GlossDisclosure(title: Text('Storage'), child: Text('Keeps three days in the fridge.'))
/// ```
class GlossDisclosure extends StatefulWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// A disclosure with [title] and [child].
  const GlossDisclosure({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.expanded,
    this.initiallyExpanded = false,
    this.onExpansionChanged,
    this.value,
    this.headingLevel,
    this.style,
  }) : assert(
         headingLevel == null || (headingLevel >= 1 && headingLevel <= 6),
         'a heading level is 1 to 6',
       );

  /// The title.
  final Widget title;

  /// A line under the title.
  final Widget? subtitle;

  /// The content, shown while it is open.
  final Widget child;

  /// Whether it is open; null keeps the state inside.
  final bool? expanded;

  /// Whether it is open at first, while [expanded] is null.
  final bool initiallyExpanded;

  /// Called with whether it is now open.
  final ValueChanged<bool>? onExpansionChanged;

  /// Its value in a [GlossAccordion].
  final Object? value;

  /// The title's heading level for a screen reader, 1 to 6. When null it is a
  /// heading without a level in a group, and none alone.
  final int? headingLevel;

  /// Its style, over [GlossThemeData.disclosureStyle].
  final GlossStyle? style;

  @override
  State<GlossDisclosure> createState() => _GlossDisclosureState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Object?>('title', title))
      ..add(DiagnosticsProperty<bool>('expanded', expanded, defaultValue: null))
      ..add(DiagnosticsProperty<Object>('value', value, defaultValue: null))
      ..add(IntProperty('headingLevel', headingLevel, defaultValue: null));
  }
}

class _GlossDisclosureState extends State<GlossDisclosure> {
  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([
      widget.style,
      GlossTheme.of(context).disclosureStyle,
    ], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final still = rawReduceMotionOf(context);
    return RawDisclosure(
      value: widget.value,
      expanded: widget.expanded,
      initiallyExpanded: widget.initiallyExpanded,
      onExpansionChanged: widget.onExpansionChanged,
      heading: _InGroup.of(context) || widget.headingLevel != null,
      headingLevel: widget.headingLevel,
      regionLabel: glossLabelText(widget.title),
      motion: still
          ? RawMotion.none
          : const RawMotion.timed(
              duration: Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
            ),
      layoutBuilder: (context, header, body) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [header, ?body],
      ),
      headerBuilder: (context, details) => RawButton(
        onPressed: details.toggle,
        semanticLabel: glossLabelText(widget.title),
        builder: (context, states, _) {
          final layered = RawStyleOf([
            widget.style,
            theme.disclosureStyle,
          ], states);
          final keyed = states.contains(WidgetState.focused);
          final pressed = states.contains(WidgetState.pressed);
          final corners = glossCornersOf(
            theme,
            layered,
            RawCorner.small,
            Directionality.of(context),
          );
          final radius = glossCorner(theme, RawCorner.small);
          // In a well the head's plate stands clear of the well's edge and of
          // the lines between the heads, as a list row's does; alone it is as
          // tall as its head.
          final clear = _InGroup.of(context) ? GlossSpacing.tight : 0.0;
          // Its head glazes evenly across the whole row under the pointer
          // or the keys (the keys' lights its rim in the gel's colour), and
          // sinks under a press.
          return Padding(
            padding: EdgeInsets.symmetric(vertical: clear),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: theme.controlHeight + 4 - 2 * clear,
              ),
              child: AnimatedGlossSurface(
                decoration: pressed
                    ? GlossSurfaceDecoration.well(
                        c,
                        radius: radius,
                      ).copyWith(lift: -0.6, corners: corners)
                    : glossRowGlaze(
                        c,
                        highlight: states.contains(WidgetState.hovered) ? 1 : 0,
                        keyed: keyed ? 1 : 0,
                        radius: radius,
                        corners: corners,
                      ),
                // Its words 8 in from its plate, as a row's stand in theirs;
                // the body under it on the same line.
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: GlossSpacing.small,
                    vertical: GlossSpacing.small - clear,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            glossContent(
                              widget.title,
                              style: theme.textTheme.label
                                  .copyWith(color: c.text)
                                  .merge(layered.textStyle),
                            ),
                            if (widget.subtitle != null)
                              glossContent(
                                widget.subtitle!,
                                style: theme.textTheme.secondary,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: GlossSpacing.medium),
                      SizedBox.square(
                        dimension: 28,
                        child: AnimatedGlossSurface(
                          decoration: GlossSurfaceDecoration.pearl(c).copyWith(
                            corners: glossRoundEnds(theme),
                            travel: states.contains(WidgetState.pressed)
                                ? 1
                                : 0,
                          ),
                          child: Center(
                            child: GlossChevron(
                              open: details.isExpanded,
                              color: glossBeadColor(c),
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
        },
      ),
      bodyBuilder: (context, details) => AnimatedBuilder(
        animation: details.animation,
        builder: (context, held) {
          final shown = details.animation.value.clamp(0.0, 1.0);
          return ClipRect(
            child: Align(
              alignment: AlignmentDirectional.topStart,
              heightFactor: shown,
              // The words clear a little ahead of the height, as the glaze
              // lifts off them.
              child: Opacity(
                opacity: (shown / 0.73).clamp(0.0, 1.0),
                child: held,
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            GlossSpacing.small,
            0,
            GlossSpacing.small,
            GlossSpacing.regular,
          ),
          child: DefaultTextStyle.merge(
            style: theme.textTheme.body.copyWith(color: c.textSecondary),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

// Marks the disclosures of a GlossDisclosureGroup or a GlossAccordion: their
// titles are headings.
class _InGroup extends InheritedWidget {
  const _InGroup({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InGroup>() != null;

  @override
  bool updateShouldNotify(_InGroup old) => false;
}

/// [GlossDisclosure]s below each other in one panel, each open or closed by
/// itself. To allow only one open, use a [GlossAccordion].
///
/// ```dart
/// GlossDisclosureGroup(children: [GlossDisclosure(title: Text('Storage'), child: Text('Three days.')), GlossDisclosure(title: Text('Freezing'), child: Text('A month.'))])
/// ```
class GlossDisclosureGroup extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// Its style, over [GlossThemeData.disclosureGroupStyle].
  final GlossStyle? style;

  /// A group of [children].
  const GlossDisclosureGroup({this.style, super.key, required this.children});

  /// The disclosures.
  final List<GlossDisclosure> children;

  @override
  Widget build(BuildContext context) => RawAccordion<Object?>(
    child: _DisclosureWell(style: style, children: children),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('children', children.length));
  }
}

/// [GlossDisclosure]s in one panel, one open at a time or several with
/// [multiple]. Give each a [GlossDisclosure.value].
///
/// Which are open is up to you ([expanded] with [onExpansionChanged]), or kept
/// inside from [initiallyExpanded].
///
/// ```dart
/// GlossAccordion<String>(multiple: false, initiallyExpanded: const {'storage'}, children: const [GlossDisclosure(value: 'storage', title: Text('Storage'), child: Text('Three days.')), GlossDisclosure(value: 'freezing', title: Text('Freezing'), child: Text('A month.'))])
/// ```
class GlossAccordion<T> extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// An accordion of [children].
  const GlossAccordion({
    super.key,
    required this.children,
    this.expanded,
    this.initiallyExpanded = const {},
    this.onExpansionChanged,
    this.multiple = true,
    this.collapsible = true,
    this.style,
  }) : assert(
         collapsible || !multiple,
         'every section of a multiple accordion can shut',
       );

  /// The disclosures, each with a value.
  final List<GlossDisclosure> children;

  /// The values of the open ones; null keeps them inside, from
  /// [initiallyExpanded].
  final Set<T>? expanded;

  /// The values of those open at first.
  final Set<T> initiallyExpanded;

  /// Called with the values of the open ones.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// Whether several can be open.
  final bool multiple;

  /// Whether the last open one can be closed.
  final bool collapsible;

  /// Its style, over [GlossThemeData.disclosureGroupStyle].
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) => RawAccordion<T>(
    expanded: expanded,
    initiallyExpanded: initiallyExpanded,
    onExpansionChanged: onExpansionChanged,
    multiple: multiple,
    collapsible: collapsible,
    child: _DisclosureWell(style: style, children: children),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('children', children.length))
      ..add(IterableProperty<T>('expanded', expanded, defaultValue: null))
      ..add(
        IterableProperty<T>(
          'initiallyExpanded',
          initiallyExpanded,
          defaultValue: const {},
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>?>.has(
          'onExpansionChanged',
          onExpansionChanged,
        ),
      )
      ..add(FlagProperty('multiple', value: multiple, ifFalse: 'one open'))
      ..add(
        FlagProperty(
          'collapsible',
          value: collapsible,
          ifFalse: 'collapsible: false',
        ),
      )
      ..add(
        DiagnosticsProperty<GlossStyle>('style', style, defaultValue: null),
      );
  }
}

// Disclosures in one well, engraved lines between them: a group's and an
// accordion's.
class _DisclosureWell extends StatelessWidget {
  const _DisclosureWell({required this.style, required this.children});

  final GlossStyle? style;
  final List<GlossDisclosure> children;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).disclosureGroupStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    // A group sits in a well below the page (law 3), not on a raised card.
    return GlossSurface(
      decoration: glossCutLike(
        context,
        GlossSurfaceDecoration.well(
          c,
          radius: glossCorner(theme, RawCorner.medium),
        ),
        RawStyleOf([style, theme.disclosureGroupStyle], const {}),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: GlossSpacing.medium),
        child: _InGroup(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, d) in children.indexed) ...[
                if (i > 0) const GlossDivider(),
                d,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A divider. [GlossDivider.vertical] is upright.
///
/// ```dart
/// const GlossDivider()
/// ```
class GlossDivider extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// Its style, over [GlossThemeData.dividerStyle].
  final GlossStyle? style;

  /// A horizontal divider, [indent] in from the start and [endIndent] from the
  /// end.
  const GlossDivider({
    this.style,
    super.key,
    this.indent = 0,
    this.endIndent = 0,
  }) : _axis = Axis.horizontal;

  /// An upright line.
  const GlossDivider.vertical({
    this.style,
    super.key,
    this.indent = 0,
    this.endIndent = 0,
  }) : _axis = Axis.vertical;

  /// Space before the line.
  final double indent;

  /// Space after the line.
  final double endIndent;

  final Axis _axis;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).dividerStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final c = GlossTheme.of(context).colors;
    final cut = ColoredBox(color: c.hairline);
    final lip = ColoredBox(color: c.lip.withValues(alpha: c.lip.a * 0.8));
    // The cut and the lip stretch across the line: a bare ColoredBox takes
    // the least room it is given, so a loose cross axis would leave the
    // line nothing to paint.
    if (_axis == Axis.vertical) {
      return Padding(
        padding: EdgeInsets.only(top: indent, bottom: endIndent),
        child: LimitedBox(
          maxHeight: 0,
          child: SizedBox(
            width: 2,
            height: double.infinity,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: cut),
                Expanded(child: lip),
              ],
            ),
          ),
        ),
      );
    }
    return Padding(
      padding: EdgeInsetsDirectional.only(start: indent, end: endIndent),
      child: SizedBox(
        height: 2,
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: cut),
            Expanded(child: lip),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Axis>('axis', _axis))
      ..add(DoubleProperty('indent', indent, defaultValue: 0));
  }
}

/// A column of a [GlossTable].
@immutable
class GlossTableColumn {
  /// A column headed [label].
  const GlossTableColumn(this.label, {this.numeric = false, this.flex = 1});

  /// Its heading.
  final Widget label;

  /// Whether it holds numbers, which are aligned at the end.
  final bool numeric;

  /// Its share of the width.
  final double flex;
}

/// A table of text. Where the columns don't fit it scrolls sideways.
///
/// ```dart
/// GlossTable(columns: const [GlossTableColumn(Text('Day')), GlossTableColumn(Text('Minutes'), numeric: true)], rows: const [['Monday', '35'], ['Tuesday', '20']])
/// ```
class GlossTable extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// A table of [rows] with [columns].
  const GlossTable({
    super.key,
    required this.columns,
    required this.rows,
    this.minColumnWidth = 112,
    this.cellBuilder,
    this.style,
  });

  /// The columns.
  final List<GlossTableColumn> columns;

  /// The rows, each with a string for every column.
  final List<List<String>> rows;

  /// The narrowest a column gets before the table scrolls.
  final double minColumnWidth;

  /// Replaces the displayed cell.
  final Widget Function(BuildContext, List<String>, int)? cellBuilder;

  /// Its style, over [GlossThemeData.tableStyle].
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).tableStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.tableStyle], const {});
    // The rows sit in a well below the page (law 3), not on a raised card.
    var card = GlossSurfaceDecoration.well(
      c,
      radius: glossCorner(theme, RawCorner.medium),
    );
    if (layered.backgroundColor != null) {
      card = card.glazed(layered.backgroundColor!);
    }
    card = card.copyWith(
      shape: glossMould(layered, theme),
      side: layered.side,
      depth: layered.depth,
      shadows: layered.shadows,
      corners: glossCornersOf(
        theme,
        layered,
        RawCorner.medium,
        Directionality.of(context),
      ),
    );
    Widget cell(Widget text, GlossTableColumn col, {bool head = false}) =>
        Expanded(
          flex: (col.flex * 100).round(),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: GlossSpacing.medium,
            ),
            child: RawWholeLetters(
              child: glossContent(
                text,
                textAlign: col.numeric ? TextAlign.end : TextAlign.start,
                maxLines: head ? 1 : 2,
                overflow: TextOverflow.ellipsis,
                style: head
                    ? glossLetterpress(
                        theme.textTheme.caption.copyWith(
                          color: c.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                        c,
                      )
                    : theme.textTheme.body
                          .copyWith(
                            color: c.text,
                            fontFeatures: col.numeric
                                ? const [FontFeature.tabularFigures()]
                                : null,
                          )
                          .merge(layered.textStyle),
              ),
            ),
          ),
        );
    return LayoutBuilder(
      builder: (context, box) {
        final need = columns.length * minColumnWidth;
        final width = box.maxWidth.isFinite && box.maxWidth > need
            ? box.maxWidth
            : need;
        final table = SizedBox(
          width: width,
          child: GlossSurface(
            decoration: card,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: GlossSpacing.tight),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 40,
                    child: Row(
                      children: [
                        for (final col in columns)
                          cell(col.label, col, head: true),
                      ],
                    ),
                  ),
                  for (final row in rows) ...[
                    const GlossDivider(
                      indent: GlossSpacing.medium,
                      endIndent: GlossSpacing.medium,
                    ),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Row(
                        children: [
                          for (final (i, col) in columns.indexed)
                            cell(
                              cellBuilder?.call(context, row, i) ??
                                  Text(i < row.length ? row[i] : ''),
                              col,
                            ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
        if (width <= box.maxWidth) return table;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: table,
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

/// One line of a [GlossDescriptionList].
@immutable
class GlossDescription {
  /// [term] with its detail.
  const GlossDescription(this.term, this.detail);

  /// What is described.
  final Widget term;

  /// What it is.
  final Widget detail;
}

/// Terms with their details, one line each. On a phone the detail stands under
/// its term.
///
/// ```dart
/// GlossDescriptionList(entries: const [GlossDescription(Text('Serves'), Text('4')), GlossDescription(Text('Time'), Text('35 min'))])
/// ```
class GlossDescriptionList extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// Its style, over [GlossThemeData.descriptionListStyle].
  final GlossStyle? style;

  /// A list of [entries].
  const GlossDescriptionList({this.style, super.key, required this.entries});

  /// The lines.
  final List<GlossDescription> entries;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).descriptionListStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    // The facts are a group, so they sit in a well, the lines between them
    // engraved in its floor.
    return GlossSurface(
      decoration: GlossSurfaceDecoration.well(
        c,
        radius: glossCorner(theme, RawCorner.medium),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: GlossSpacing.medium),
        child: LayoutBuilder(
          builder: (context, box) {
            final beside = box.maxWidth >= 420;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, e) in entries.indexed) ...[
                  if (i > 0) const GlossEngravedLine(),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: GlossSpacing.medium,
                    ),
                    child: MergeSemantics(
                      // Beside each other, the term and its detail share a
                      // baseline.
                      child: beside
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                SizedBox(
                                  width: box.maxWidth * 0.36,
                                  child: glossContent(
                                    e.term,
                                    style: theme.textTheme.secondary,
                                  ),
                                ),
                                Expanded(
                                  child: glossContent(
                                    e.detail,
                                    style: theme.textTheme.body.copyWith(
                                      color: c.text,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                glossContent(
                                  e.term,
                                  style: theme.textTheme.secondary,
                                ),
                                const SizedBox(height: GlossMetrics.lineGap),
                                glossContent(
                                  e.detail,
                                  style: theme.textTheme.body.copyWith(
                                    color: c.text,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('entries', entries.length));
  }
}

/// One event of a [GlossTimeline].
@immutable
class GlossTimelineEntry {
  /// An event titled [title].
  const GlossTimelineEntry({
    required this.title,
    this.time,
    this.body,
    this.done = false,
    this.mark,
  });

  /// What happened or will.
  final Widget title;

  /// When it happened, as text.
  final Widget? time;

  /// More about it.
  final Widget? body;

  /// Whether it has happened.
  final bool done;

  /// A mark of your own in place of the dot, 20 px at normal text size, such as
  /// a `GlossWorkMark`.
  final Widget? mark;
}

/// Events below each other along a line, with a dot for each, filled when it is
/// done.
///
/// ```dart
/// GlossTimeline(entries: const [GlossTimelineEntry(title: Text('Soak the beans'), time: Text('08:00'), done: true), GlossTimelineEntry(title: Text('Simmer'), time: Text('18:30'))])
/// ```
class GlossTimeline extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// Its style, over [GlossThemeData.timelineStyle].
  final GlossStyle? style;

  /// A timeline of [entries].
  const GlossTimeline({this.style, super.key, required this.entries});

  /// The events, in order.
  final List<GlossTimelineEntry> entries;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).timelineStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    const bead = 18.0;
    final marked = MediaQuery.textScalerOf(context).scale(20);
    final rail = entries.any((e) => e.mark != null)
        ? math.max(bead + 8, marked + 6)
        : bead + 8;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, e) in entries.indexed)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: rail,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // The socket's room, so a one-line event is no shorter.
                      SizedBox(height: e.mark == null ? 4 + bead : 3 + marked),
                      // One engraved groove runs from socket to socket,
                      // unbroken behind them and up to a mark on either side:
                      // a dark line with the light caught beside it.
                      if (entries.length > 1)
                        for (final (top, bottom, height)
                            in e.mark == null
                                ? [
                                    (
                                      i == 0 ? 4 + bead / 2 : 0.0,
                                      i == entries.length - 1 ? null : 0.0,
                                      i == entries.length - 1
                                          ? 4 + bead / 2
                                          : null,
                                    ),
                                  ]
                                : [
                                    if (i > 0) (0.0, null, 1.0),
                                    if (i < entries.length - 1)
                                      (5 + marked, 0.0, null),
                                  ])
                          PositionedDirectional(
                            top: top,
                            bottom: bottom,
                            height: height,
                            start: rail / 2 - 1,
                            width: 2,
                            // Stretched: a bare ColoredBox has no height of
                            // its own and would draw nothing.
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(child: ColoredBox(color: c.hairline)),
                                Expanded(child: ColoredBox(color: c.lip)),
                              ],
                            ),
                          ),
                      if (e.mark case final mark?)
                        PositionedDirectional(
                          top: 3,
                          start: 0,
                          end: 0,
                          child: Center(child: mark),
                        )
                      else
                        // Every node is a socket; a done one holds a jade
                        // bead, as a chosen radio does.
                        PositionedDirectional(
                          top: 4,
                          start: (rail - bead) / 2,
                          width: bead,
                          height: bead,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              GlossSurface(
                                decoration: GlossSurfaceDecoration.well(c)
                                    .copyWith(edge: glossSocketBorderColor(c)),
                              ),
                              if (e.done)
                                Padding(
                                  padding: const EdgeInsets.all(
                                    GlossSpacing.tight,
                                  ),
                                  child: GlossSurface(
                                    decoration: GlossSurfaceDecoration.gel(c)
                                        .copyWith(lift: 0.2),
                                  ),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: GlossSpacing.medium),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: i < entries.length - 1 ? GlossSpacing.large : 0,
                    ),
                    child: MergeSemantics(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _titleWithTime(
                            glossContent(
                              e.title,
                              style: theme.textTheme.label.copyWith(
                                color: e.done ? c.textSecondary : c.text,
                              ),
                            ),
                            e.time == null
                                ? null
                                : glossContent(
                                    e.time!,
                                    style: theme.textTheme.caption.copyWith(
                                      color: c.textSecondary,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                          ),
                          if (e.body != null)
                            Padding(
                              padding: const EdgeInsets.only(
                                top: GlossMetrics.lineGap,
                              ),
                              child: glossContent(
                                e.body!,
                                style: theme.textTheme.secondary,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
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

// [title], and [time] at the end of its line, or under it where it doesn't fit.
Widget _titleWithTime(Widget title, Widget? time) => time == null
    ? title
    : _TitleTime(
        title: title,
        time: time,
        gap: GlossSpacing.small,
        drop: GlossMetrics.lineGap,
      );

/// An event's [title] with its [time] at the end of the line, or on a line
/// below when the title needs the room.
class _TitleTime extends MultiChildRenderObjectWidget {
  _TitleTime({
    required Widget title,
    required Widget time,
    required this.gap,
    required this.drop,
  }) : super(children: [title, time]);

  /// The gap between them side by side.
  final double gap;

  /// The gap between them below each other.
  final double drop;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTitleTime(gap, drop, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderTitleTime renderObject) {
    renderObject
      ..gap = gap
      ..drop = drop
      ..direction = Directionality.of(context);
  }
}

class _TitleTimeSlot extends ContainerBoxParentData<RenderBox> {}

class _RenderTitleTime extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _TitleTimeSlot>,
        RenderBoxContainerDefaultsMixin<RenderBox, _TitleTimeSlot> {
  _RenderTitleTime(this._gap, this._drop, this._direction);

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  double _drop;
  set drop(double value) {
    if (value == _drop) return;
    _drop = value;
    markNeedsLayout();
  }

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _TitleTimeSlot) {
      child.parentData = _TitleTimeSlot();
    }
  }

  RenderBox get _first => firstChild!;
  RenderBox get _second => lastChild!;

  // Whether the second stands beside the first at [width]: while the first
  // keeps room there for its longest word.
  bool _beside(double width) =>
      _first.getMinIntrinsicWidth(double.infinity) +
          _gap +
          _second.getMaxIntrinsicWidth(double.infinity) <=
      width;

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    _first.getMinIntrinsicWidth(double.infinity),
    _second.getMinIntrinsicWidth(double.infinity),
  );

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _first.getMaxIntrinsicWidth(double.infinity) +
      _gap +
      _second.getMaxIntrinsicWidth(double.infinity);

  @override
  double computeMinIntrinsicHeight(double width) =>
      _arrange(BoxConstraints(maxWidth: width), dry: true).size.height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _arrange(constraints, dry: true).size;

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => _arrange(constraints, dry: true, baselineOf: baseline).baseline;

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToFirstActualBaseline(baseline);

  @override
  void performLayout() {
    size = _arrange(constraints, dry: false).size;
  }

  // The two at [constraints], laid out and placed, or, [dry], measured: beside,
  // the second at its own width and the first in the rest; else a line each,
  // at the start; with [baselineOf], the first's baseline from the top, dry.
  ({Size size, double? baseline}) _arrange(
    BoxConstraints constraints, {
    required bool dry,
    TextBaseline? baselineOf,
  }) {
    final baseline = baselineOf ?? TextBaseline.alphabetic;
    Size lay(RenderBox child, BoxConstraints at) => dry
        ? child.getDryLayout(at)
        : (child..layout(at, parentUsesSize: true)).size;
    double? line(RenderBox child, BoxConstraints at) => dry
        ? child.getDryBaseline(at, baseline)
        : child.getDistanceToBaseline(baseline, onlyReal: true);
    final width = constraints.maxWidth;
    final bounded = width.isFinite;
    final ltr = _direction == TextDirection.ltr;
    final BoxConstraints firstAt;
    final Offset firstTo, secondTo;
    final Size box;
    if (!bounded || _beside(width)) {
      final secondAt = BoxConstraints(maxWidth: width);
      final second = lay(_second, secondAt);
      firstAt = bounded
          ? BoxConstraints.tightFor(
              width: math.max(0, width - _gap - second.width),
            )
          : const BoxConstraints();
      final first = lay(_first, firstAt);
      final double firstY, secondY;
      final a = line(_first, firstAt) ?? first.height;
      final b = line(_second, secondAt) ?? second.height;
      final above = math.max(a, b);
      firstY = above - a;
      secondY = above - b;
      box = Size(
        bounded ? width : first.width + _gap + second.width,
        math.max(firstY + first.height, secondY + second.height),
      );
      firstTo = Offset(ltr ? 0 : box.width - first.width, firstY);
      secondTo = Offset(ltr ? box.width - second.width : 0, secondY);
    } else {
      firstAt = BoxConstraints(maxWidth: width);
      final first = lay(_first, firstAt);
      final second = lay(_second, BoxConstraints(maxWidth: width));
      box = Size(width, first.height + _drop + second.height);
      firstTo = Offset(ltr ? 0 : width - first.width, 0);
      secondTo = Offset(ltr ? 0 : width - second.width, first.height + _drop);
    }
    if (!dry) {
      (_first.parentData! as _TitleTimeSlot).offset = firstTo;
      (_second.parentData! as _TitleTimeSlot).offset = secondTo;
    }
    final firstLine = dry && baselineOf != null ? line(_first, firstAt) : null;
    return (
      size: constraints.constrain(box),
      baseline: firstLine == null ? null : firstLine + firstTo.dy,
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}

String _initials(String name, Locale? locale) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
  if (parts.isEmpty) return '';
  final first = parts.first.characters.first;
  final last = parts.length > 1 ? parts.last.characters.first : '';
  return upperCaseFor(first, locale) + upperCaseFor(last, locale);
}

// Initials on a disc [side] across.
TextStyle _avatarLetters(GlossThemeData theme, double side) =>
    theme.textTheme.label.copyWith(fontSize: side * 0.38, height: 1);

/// A person's picture, or their initials.
///
/// ```dart
/// const GlossAvatar(name: 'Noa Ferreira')
/// ```
class GlossAvatar extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// An avatar for [name].
  const GlossAvatar({
    super.key,
    required this.name,
    this.image,
    this.child,
    this.size = 40,
    this.style,
  });

  /// The person's name, for the initials and a screen reader.
  final String name;

  /// Their picture.
  final ImageProvider? image;

  /// Your own content in place of the initials.
  final Widget? child;

  /// Its width and height.
  final double size;

  /// Its style, over [GlossThemeData.avatarStyle].
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).avatarStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.avatarStyle], const {});
    // A face is read, not pressed: a level pearl disc (no lift, no shine
    // across it), apart from the beads a finger meets.
    // An app's corners for the disc (a picture clipped to them), else round.
    final direction = Directionality.of(context);
    final corners = glossCornersOf(
      theme,
      layered,
      RawCorner.full,
      direction,
      alwaysRound: true,
    );
    var face = GlossSurfaceDecoration.pearl(c)
        .copyWith(lift: 0, lens: 0, corners: corners);
    if (layered.backgroundColor != null) {
      face = face.glazed(layered.backgroundColor!);
    }
    return Semantics(
      label: name,
      image: image != null,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: child != null
            ? GlossSurface(
                decoration: face,
                child: Center(child: child),
              )
            : image == null
            ? GlossSurface(
                decoration: face.copyWith(
                  foreground: layered.foregroundColor ?? c.text,
                ),
                // The initials are the disc's picture, sized to the disc as it
                // is laid out (a row's leading slot may hold it smaller than
                // [size]): they do not grow with the reader's text size (the
                // name is what a screen reader says). They take the ink, which
                // reads on the bead in dark mode as well as in light mode.
                child: FittedBox(
                  child: SizedBox.square(
                    dimension: size,
                    child: Center(
                      child: Text(
                        _initials(name, Localizations.maybeLocaleOf(context)),
                        textScaler: TextScaler.noScaling,
                        style: _avatarLetters(
                          theme,
                          size,
                        ).copyWith(color: layered.foregroundColor ?? c.text),
                      ),
                    ),
                  ),
                ),
              )
            : Stack(
                fit: StackFit.expand,
                children: [
                  _pictureClip(
                    corners,
                    direction,
                    Image(
                      image: image!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, _, _) => GlossSurface(
                        decoration: GlossSurfaceDecoration.pearl(c)
                            .copyWith(lift: 0, lens: 0, corners: corners),
                      ),
                    ),
                  ),
                  // The lens: clear glass over the picture, rim and sheen.
                  GlossSurface(
                    decoration: GlossSurfaceDecoration(
                      top: const Color(0x00FFFFFF),
                      middle: const Color(0x00FFFFFF),
                      bottom: const Color(0x00FFFFFF),
                      edge: c.pearlEdge,
                      foreground: c.text,
                      lens: 0.55,
                      corners: corners,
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
      ..add(StringProperty('name', name))
      ..add(DoubleProperty('size', size));
  }
}

// [picture] clipped to an avatar's disc, or to the corners an app gave it.
Widget _pictureClip(
  BorderRadius? corners,
  TextDirection direction,
  Widget picture,
) => corners == null
    ? ClipOval(child: picture)
    : ClipRRect(
        clipper: GlossCornerClipper(corners, direction),
        child: picture,
      );

/// Overlapping avatars. Those past [max] are counted on a last one.
///
/// ```dart
/// const GlossAvatarGroup(avatars: [GlossAvatar(name: 'Noa Ferreira'), GlossAvatar(name: 'Ivo Matos')])
/// ```
class GlossAvatarGroup extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// Its style, over [GlossThemeData.avatarGroupStyle].
  final GlossStyle? style;

  /// A group of [avatars].
  const GlossAvatarGroup({
    this.style,
    super.key,
    required this.avatars,
    this.max = 4,
    this.size = 40,
  });

  /// The avatars.
  final List<GlossAvatar> avatars;

  /// How many are shown before the rest are counted.
  final int max;

  /// Each one's size.
  final double size;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).avatarGroupStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final shown = avatars.take(max).toList();
    final rest = avatars.length - shown.length;
    final count = shown.length + (rest > 0 ? 1 : 0);
    // Each tucks under the next by an eighth, less where the next one's ring
    // would reach its initials, so every face still reads.
    final step = avatarGroupStep(
      context,
      step: size * 0.875,
      size: size,
      ring: GlossMetrics.borderPadding,
      initials: [
        for (final (i, a) in shown.indexed)
          if (i < count - 1 && a.image == null && a.child == null)
            (
              _initials(a.name, Localizations.maybeLocaleOf(context)),
              _avatarLetters(theme, size),
            ),
      ],
    );
    Widget ringed(Widget child) => Container(
      width: size + 4,
      height: size + 4,
      padding: const EdgeInsets.all(GlossMetrics.borderPadding),
      decoration: ShapeDecoration(shape: const CircleBorder(), color: c.page),
      child: child,
    );
    return Semantics(
      label: avatars.map((a) => a.name).join(', '),
      excludeSemantics: true,
      child: SizedBox(
        height: size + 4,
        width: count == 0 ? 0 : step * (count - 1) + size + 4,
        child: Stack(
          children: [
            for (final (i, a) in shown.indexed)
              PositionedDirectional(
                start: step * i,
                top: 0,
                child: ringed(
                  GlossAvatar(name: a.name, image: a.image, size: size),
                ),
              ),
            if (rest > 0)
              PositionedDirectional(
                start: step * shown.length,
                top: 0,
                // Level, as the faces it follows.
                child: ringed(
                  GlossSurface(
                    decoration: GlossSurfaceDecoration.pearl(c)
                        .copyWith(lift: 0, lens: 0),
                    child: Center(
                      child: Text(
                        '+${RawWidgetsLocalizations.of(context).formatDecimal(rest)}',
                        // "+2" in either direction.
                        textDirection: TextDirection.ltr,
                        textScaler: TextScaler.noScaling,
                        style: theme.textTheme.caption.copyWith(
                          color: c.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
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
      ..add(IntProperty('avatars', avatars.length))
      ..add(IntProperty('max', max));
  }
}

/// A small red count at the corner of [child], or alone. Past [maxCount] it
/// shows that number and a plus.
///
/// ```dart
/// GlossBadge(count: 3, child: Icon(LucideIcons.bell))
/// ```
class GlossBadge extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// A badge counting [count].
  const GlossBadge({
    super.key,
    required this.count,
    this.child,
    this.maxCount = 99,
    this.semanticLabel,
    this.style,
  });

  /// The number; 0 hides the badge.
  final int count;

  /// What it sits on.
  final Widget? child;

  /// The most it shows.
  final int maxCount;

  /// What a screen reader reads; the count when null.
  final String? semanticLabel;

  /// Its style, over [GlossThemeData.badgeStyle].
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).badgeStyle], const {}),
    _buildPart,
    decorate: false,
    pad: false,
    size: false,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.badgeStyle], const {});
    var face = GlossSurfaceDecoration.ruby(c).copyWith(lift: 0.6);
    if (layered.backgroundColor != null) {
      face = face.glazed(layered.backgroundColor!);
    }
    face = face.copyWith(
      shape: glossMould(layered, theme),
      side: layered.side,
      depth: layered.depth,
      shadows: layered.shadows,
      corners: glossCornersOf(
        theme,
        layered,
        RawCorner.full,
        Directionality.of(context),
      ),
    );
    final digits = RawWidgetsLocalizations.of(context);
    final words = count > maxCount
        ? '${digits.formatDecimal(maxCount)}+'
        : digits.formatDecimal(count);
    final bead = Semantics(
      label: semanticLabel ?? words,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: glossConstraints(layered, minimum: const Size.square(20)),
        child: GlossSurface(
          decoration: face.copyWith(
            foreground: layered.foregroundColor ?? c.onDanger,
          ),
          child: Padding(
            padding:
                layered.padding(Directionality.of(context)) ??
                const EdgeInsets.symmetric(
                  horizontal: GlossSpacing.tight + GlossMetrics.borderPadding,
                ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(
                words,
                style: theme.textTheme.caption
                    .copyWith(
                      color: layered.foregroundColor ?? c.onDanger,
                      fontWeight: FontWeight.w700,
                      fontVariations: glossWeightAxis(FontWeight.w700),
                      height: 20 / 13,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    )
                    .merge(layered.textStyle),
              ),
            ),
          ),
        ),
      ),
    );
    if (child == null) return count > 0 ? bead : const SizedBox.shrink();
    if (count == 0) return child!;
    // The bead starts a little inside what it sits on, at its top end, and
    // runs outward: however wide the count, the icon under it still reads.
    // A point 10 px in from what it sits on's top end, 8 px above it; the
    // bead hangs from it outward (an OverflowBox on a box of no size).
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child!,
        PositionedDirectional(
          top: -8,
          end: 10,
          width: 0,
          height: 0,
          child: OverflowBox(
            alignment: AlignmentDirectional.topStart,
            minWidth: 0,
            maxWidth: double.infinity,
            minHeight: 0,
            maxHeight: double.infinity,
            child: bead,
          ),
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('count', count))
      ..add(IntProperty('maxCount', maxCount));
  }
}

/// A tag's colour.
enum GlossTagTone {
  /// Off-white: a plain fact.
  neutral,

  /// The accent colour, pale: something good or chosen.
  accent,

  /// Pale red: something to watch.
  danger,

  /// Pale green: something done or going well. It stays green with any accent
  /// colour.
  success,
}

/// The background of an accent tag: the accent colour made pale in light mode
/// and deep in dark mode, so its text can be read.
@visibleForTesting
Color glossAccentPlate(GlossColors colors) {
  var plate = _palePlate(colors.jade, colors.brightness);
  if (colors.brightness == Brightness.light) {
    for (
      var tone = 92.0;
      tone >= 89 && _apart(plate, _plainPlateDay) < 10.5;
      tone--
    ) {
      plate = _palePlate(colors.jade, colors.brightness, tone: tone);
    }
  }
  return plate;
}

/// The background of a success tag: jade, made pale in light mode and deep in
/// dark mode, or a yellower green where the accent colour is close to jade.
@visibleForTesting
Color glossSuccessPlate(GlossColors colors) => _successIsLeaf(colors)
    ? _palePlate(_leaf, colors.brightness, dayChroma: 20)
    : _palePlate(
        colors.brightness == Brightness.light
            ? const GlossColors.light().jade
            : const GlossColors.dark().jade,
        colors.brightness,
      );

// Leaf: the green a success takes where the gel is near jade, a third of the
// way toward yellow (about 33 degrees of hue from jade), with its words in
// light and dark mode.
const _leaf = Color(0xFF5B8C16);
const _leafInk = Color(0xFF486810);
const _leafInkNight = Color(0xFFAAD36A);

// A plain tag's plate in light mode: the page's own grey.
const _plainPlateDay = Color(0xFFE4E8ED);

// A danger tag's plate in light mode: a deeper ruby than a gel's pale plate, so
// it stands apart from a rose or an amber gel's.
const _dangerPlateDay = Color(0xFFFFCECD);

// Whether a success takes leaf: the gel stands within 40 degrees of jade's hue,
// and nearer jade than leaf, so jade would read as the gel.
bool _successIsLeaf(GlossColors c) {
  final gel = RawHct.fromColor(c.jade);
  if (gel.chroma < 8) return false;
  final toJade = _hueGap(
    gel.hue,
    RawHct.fromColor(const GlossColors.light().jade).hue,
  );
  return toJade < 40 && toJade < _hueGap(gel.hue, RawHct.fromColor(_leaf).hue);
}

Color _successInk(GlossColors c) => _successIsLeaf(c)
    ? (c.brightness == Brightness.light ? _leafInk : _leafInkNight)
    : glossToneColor(c, GlossBannerTone.success);

double _hueGap(double a, double b) {
  final gap = (a - b).abs() % 360;
  return gap > 180 ? 360 - gap : gap;
}

// Two colours' distance in HCT: their tones and their chromas along their
// hues, as one straight line.
double _apart(Color a, Color b) {
  final x = RawHct.fromColor(a), y = RawHct.fromColor(b);
  final xh = x.hue * math.pi / 180, yh = y.hue * math.pi / 180;
  final da = x.chroma * math.cos(xh) - y.chroma * math.cos(yh);
  final db = x.chroma * math.sin(xh) - y.chroma * math.sin(yh);
  final dt = x.tone - y.tone;
  return math.sqrt(da * da + db * db + dt * dt);
}

Color _palePlate(
  Color glaze,
  Brightness brightness, {
  double? tone,
  double dayChroma = 16,
}) {
  final hue = RawHct.fromColor(glaze);
  final day = brightness == Brightness.light;
  return hue
      .withChroma(math.min(hue.chroma, day ? dayChroma : 22))
      .withTone(tone ?? (day ? 93 : 28))
      .toColor();
}

/// A small label for a fact about something, such as "Vegetarian" or "3 left".
///
/// ```dart
/// const GlossTag(Text('Vegetarian'), tone: GlossTagTone.accent)
/// ```
class GlossTag extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// A tag reading [label].
  const GlossTag(
    this.label, {
    super.key,
    this.tone = GlossTagTone.neutral,
    this.icon,
    this.style,
  });

  /// Its text.
  final Widget label;

  /// Its colour.
  final GlossTagTone tone;

  /// An icon before the text; an [Icon] takes the tag's size and colour.
  final Widget? icon;

  /// Its style, over [GlossThemeData.tagStyle].
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).tagStyle], const {}),
    _buildPart,
    decorate: false,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.tagStyle], const {});
    final light = c.brightness == Brightness.light;
    var face = switch (tone) {
      // A plain tag is enamel in the page's own grey, as the toned ones are
      // in theirs: never a pearl, which a finger would reach for.
      GlossTagTone.neutral => GlossSurfaceDecoration.pearl(
        c,
      ).glazed(light ? _plainPlateDay : const Color(0xFF2B3036)),
      GlossTagTone.danger => GlossSurfaceDecoration.pearl(
        c,
      ).glazed(light ? _dangerPlateDay : const Color(0xFF55282A)),
      GlossTagTone.success => GlossSurfaceDecoration.pearl(
        c,
      ).glazed(glossSuccessPlate(c)),
      _ => GlossSurfaceDecoration.pearl(c).glazed(glossAccentPlate(c)),
    };
    if (layered.backgroundColor != null) {
      face = face.glazed(layered.backgroundColor!);
    }
    face = face.copyWith(
      shape: glossMould(layered, theme),
      side: layered.side,
      depth: layered.depth,
      shadows: layered.shadows,
      corners: glossCornersOf(
        theme,
        layered,
        RawCorner.full,
        Directionality.of(context),
      ),
    );
    final ink =
        layered.foregroundColor ??
        switch (tone) {
          GlossTagTone.neutral => c.textSecondary,
          GlossTagTone.danger => c.danger,
          GlossTagTone.success => _successInk(c),
          _ => c.jadeText,
        };
    // A tag is read, not pressed: a level enamel label on the surface, no
    // lift and no shine across its words (only what a finger meets stands
    // up glossy).
    // 26 high at most sizes; large words make it taller, never clipped.
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 26),
      child: GlossSurface(
        decoration: face.copyWith(foreground: ink, lift: 0, lens: 0),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 2,
            horizontal: GlossSpacing.small + GlossMetrics.borderPadding,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                // The glyph grows with the words beside it.
                IconTheme.merge(
                  data: IconThemeData(
                    size: MediaQuery.textScalerOf(context).scale(14),
                    color: ink,
                  ),
                  child: icon!,
                ),
                const SizedBox(width: GlossSpacing.tight),
              ],
              Flexible(
                child: RawCapCenter(
                  capHeightFactor: glossCapHeightFactor,
                  child: glossContent(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.caption
                        .copyWith(color: ink, fontWeight: FontWeight.w600)
                        .merge(layered.textStyle),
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
      ..add(DiagnosticsProperty<Object?>('label', label))
      ..add(EnumProperty<GlossTagTone>('tone', tone));
  }
}

/// A picture in a frame. Without one, the frame shows a placeholder.
///
/// ```dart
/// const GlossMedia(image: null, semanticLabel: 'Lemon risotto in a bowl')
/// ```
class GlossMedia extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// Its style, over [GlossThemeData.mediaStyle].
  final GlossStyle? style;

  /// A frame for [image].
  const GlossMedia({
    this.style,
    super.key,
    required this.image,
    required this.semanticLabel,
    this.aspectRatio = 16 / 9,
    this.fit = BoxFit.cover,
    this.radius,
  });

  /// The picture; null shows the placeholder.
  final ImageProvider? image;

  /// What the picture shows, for a screen reader.
  final String semanticLabel;

  /// The width divided by the height.
  final double aspectRatio;

  /// How the picture fills the frame.
  final BoxFit fit;

  /// The corner radius; the theme's [RawCorner.large] when null.
  final double? radius;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).mediaStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final corner = radius ?? glossCorner(theme, RawCorner.large);
    final empty = Center(
      child: Icon(
        LucideIcons.image,
        size: 28,
        color: c.textSecondary.withValues(alpha: 0.6),
        shadows: [
          Shadow(
            color: c.letterpress,
            offset: Offset(0, c.letterpressBelow ? 1 : -1),
          ),
        ],
      ),
    );
    return Semantics(
      label: semanticLabel,
      image: true,
      excludeSemantics: true,
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: GlossSurface(
          decoration: GlossSurfaceDecoration.well(c, radius: corner),
          child: Padding(
            padding: const EdgeInsets.all(GlossMetrics.frameBorderWidth),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(corner - 3),
              child: image == null
                  ? empty
                  : Stack(
                      fit: StackFit.expand,
                      children: [
                        Image(
                          image: image!,
                          fit: fit,
                          errorBuilder: (context, _, _) => empty,
                        ),
                        // The glaze: a faint sheen across the picture's top.
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: RawLinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.center,
                              colors: [Color(0x26FFFFFF), Color(0x00FFFFFF)],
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
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(DoubleProperty('aspectRatio', aspectRatio));
  }
}

/// A placeholder for content that is loading. With Reduce Motion on, it stands
/// still.
///
/// ```dart
/// const GlossSkeleton(width: 200)
/// ```
class GlossSkeleton extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// Its style, over [GlossThemeData.skeletonStyle].
  final GlossStyle? style;

  /// A placeholder of [width] by [height].
  const GlossSkeleton({
    this.style,
    super.key,
    this.width,
    this.height = 16,
    this.radius,
  });

  /// The width; null fills the space, or is 160 in a [Row].
  final double? width;

  /// Its height.
  final double height;

  /// The corner radius; null rounds the ends fully.
  final double? radius;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).skeletonStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context), c = theme.colors;
    final round = radius ?? theme.shapeScheme.corners.fullMaxRadius;
    final well = GlossSurfaceDecoration.well(
      c,
      radius: round,
    ).copyWith(lift: -0.5);
    final light = c.brightness == Brightness.light;
    return Semantics(
      label: RawWidgetsLocalizations.of(context).loadingLabel,
      excludeSemantics: true,
      child: LimitedBox(
        maxWidth: width ?? 160,
        child: SizedBox(
          width: width ?? double.infinity,
          height: height,
          child: GlossSurface(
            decoration: well,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(round ?? height / 2),
              child: RawLoopBuilder(
                time: const Duration(milliseconds: 1600),
                running: !rawReduceMotionOf(context),
                builder: (context, sweep, _) {
                  // At one of 240 places: a browser keeps each different gradient.
                  final at = (sweep * 240).round() / 40;
                  return DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RawLinearGradient(
                        begin: Alignment(-3 + at, 0),
                        end: Alignment(-1 + at, 0),
                        colors: [
                          const Color(0x00FFFFFF),
                          light
                              ? const Color(0x59FFFFFF)
                              : const Color(0x14FFFFFF),
                          const Color(0x00FFFFFF),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// How full something is, with its label and value above. It turns red past
/// [high]. [GlossMeter.parts] shows what the whole is made of.
///
/// ```dart
/// const GlossMeter(value: 0.6, label: Text('Pantry space'))
/// ```
class GlossMeter extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// A meter at [value] of [max].
  const GlossMeter({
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

  /// A meter of several [parts], each in its own colour, with a name and an
  /// amount below. Pointing at a part, tapping it or using the arrow keys
  /// highlights it.
  ///
  /// ```dart
  /// GlossMeter.parts(const [RawMeterPart('Photos', 84.2), RawMeterPart('Videos', 61)], label: const Text('Storage'), total: 256, freeLabel: 'Free', formatValue: (value) => '$value GB', valueText: const Text('145 GB of 256 GB'))
  /// ```
  const GlossMeter.parts(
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

  /// The parts, in order ([GlossMeter.parts]).
  final List<RawMeterPart>? parts;

  /// The whole; the sum of the [parts] when null or smaller.
  final double? total;

  /// A label for what is left of [total], such as "Free"; null leaves it empty.
  final String? freeLabel;

  /// How a value is written ("84.2 GB"); null shows the number.
  final String Function(double value)? formatValue;

  /// Whether names and values are listed below.
  final bool legend;

  /// Called with the index of the highlighted part, [parts]' length for what is
  /// free, or null.
  final ValueChanged<int?>? onActivePartChanged;

  /// How full the bar is, up to [max].
  final double value;

  /// What it measures.
  final Widget label;

  /// The value of a full bar.
  final double max;

  /// The value past which it turns red; null for never.
  final double? high;

  /// The value as text; a percentage when null.
  final Widget? valueText;

  /// Its style, over [GlossThemeData.meterStyle].
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).meterStyle], const {}),
    parts == null ? _buildPart : _buildParts,
  );

  // The label, and the figure at the end of its line, or under it where the two
  // don't fit beside each other.
  Widget _head(BuildContext context, Widget? said, {bool over = false}) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: GlossSpacing.small,
      children: [
        glossContent(
          label,
          style: theme.textTheme.label.copyWith(color: c.text),
        ),
        if (said != null)
          glossContent(
            said,
            style: theme.textTheme.secondary.copyWith(
              color: over ? c.danger : c.textSecondary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
      ],
    );
  }

  // The rim round the gels in their groove, and between two of them.
  static const double _seam = 2;

  Widget _buildParts(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.meterStyle], const {});
    final groove = glossCornersOf(
      theme,
      layered,
      RawCorner.full,
      Directionality.of(context),
      alwaysRound: true,
    );
    return RawPartsMeter(
      parts: parts!,
      total: total,
      freeLabel: freeLabel,
      formatValue: formatValue,
      onActivePartChanged: onActivePartChanged,
      semanticLabel: glossLabelText(label),
      motion: theme.motion.panel,
      builder: (context, details) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _head(context, valueText),
          const SizedBox(height: GlossSpacing.tight),
          RawPartsMeterBar(
            child: Padding(
              // A little more to point at than the groove itself.
              padding: const EdgeInsets.symmetric(vertical: GlossSpacing.tight),
              child: SizedBox(
                height: 18,
                child: GlossSurface(
                  decoration: GlossSurfaceDecoration.well(c)
                      .copyWith(corners: groove),
                  child: Padding(
                    padding: const EdgeInsets.all(GlossMetrics.borderPadding),
                    child: ClipRRect(
                      clipper: GlossCornerClipper(
                        glossCornersInset(groove, GlossMetrics.borderPadding) ??
                            const BorderRadius.all(
                              Radius.circular(glossFullCorner),
                            ),
                        Directionality.of(context),
                      ),
                      child: LayoutBuilder(
                        builder: (context, box) =>
                            _gelsOf(context, details, box.maxWidth),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (legend) ...[
            const SizedBox(height: GlossSpacing.tight),
            _PartsLegend(details: details),
          ],
        ],
      ),
    );
  }

  // The gels one after the other. Picked, a gel keeps its light and the others
  // cloud over.
  Widget _gelsOf(
    BuildContext context,
    RawPartsMeterDetails details,
    double width,
  ) {
    final c = GlossTheme.of(context).colors;
    final children = <Widget>[];
    var from = 0.0;
    for (final (i, part) in details.parts.indexed) {
      if (part.share <= 0) continue;
      final start = math.max(from, part.start * width);
      final end = math.min(
        math.max(start + 4, (part.start + part.share) * width - _seam),
        width,
      );
      from = end + _seam;
      final back = details.active != null && details.active != i;
      final gel = glossGelOf(
        glossGelAt(c, part.color, i),
        radius: 3,
      ).copyWith(lift: 0, lens: 0.65);
      children.add(
        PositionedDirectional(
          start: start,
          width: math.max(0, end - start),
          top: 0,
          bottom: 0,
          child: AnimatedGlossSurface(
            decoration: back ? _clouded(c, gel) : gel,
          ),
        ),
      );
    }
    return Stack(children: children);
  }

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.meterStyle], const {});
    final share = max <= 0 ? 0.0 : (value / max).clamp(0.0, 1.0);
    final over = high != null && value > high!;
    final said =
        valueText ??
        Text(RawWidgetsLocalizations.of(context).formatPercent(share));
    // An app's corners for the groove, the gel inside concentric with it.
    final groove = glossCornersOf(
      theme,
      layered,
      RawCorner.full,
      Directionality.of(context),
      alwaysRound: true,
    );
    final inner = glossCornersInset(groove, GlossMetrics.borderPadding);
    var gel =
        (over ? GlossSurfaceDecoration.ruby(c) : GlossSurfaceDecoration.gel(c))
            .copyWith(corners: inner);
    if (layered.backgroundColor != null) {
      gel = gel.glazed(layered.backgroundColor!);
    }
    return RawValueSemantics(
      label: glossLabelText(label),
      value: glossLabelText(said),
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _head(context, said, over: over),
          const SizedBox(height: GlossSpacing.small),
          SizedBox(
            height: 14,
            child: GlossSurface(
              decoration: GlossSurfaceDecoration.well(c)
                  .copyWith(corners: groove),
              child: Padding(
                padding: const EdgeInsets.all(GlossMetrics.borderPadding),
                child: LayoutBuilder(
                  builder: (context, box) => Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(end: share),
                      duration: const Duration(milliseconds: 420),
                      curve: Curves.easeOutCubic,
                      builder: (context, t, _) => FractionallySizedBox(
                        widthFactor: t,
                        heightFactor: 1,
                        child: t <= 0.001
                            ? null
                            : AnimatedGlossSurface(
                                // Short of the groove's end, the gel's tip
                                // keeps its own round end.
                                decoration: gel.copyWith(
                                  lift: 0,
                                  lens: 0.65,
                                  corners: glossFillCorners(
                                    inner,
                                    box.maxHeight,
                                    (1 - t) * box.maxWidth,
                                  ),
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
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
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('max', max))
      ..add(DiagnosticsProperty<Object?>('label', label))
      ..add(IterableProperty<RawMeterPart>('parts', parts, defaultValue: null))
      ..add(DoubleProperty('total', total, defaultValue: null))
      ..add(StringProperty('freeLabel', freeLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<String Function(double value)>.has(
          'formatValue',
          formatValue,
        ),
      )
      ..add(FlagProperty('legend', value: legend, ifTrue: 'legend'))
      ..add(
        ObjectFlagProperty<ValueChanged<int?>>.has(
          'onActivePartChanged',
          onActivePartChanged,
        ),
      );
  }
}

// [gel] with its light gone, most of the way to the well it lies in.
GlossSurfaceDecoration _clouded(GlossColors c, GlossSurfaceDecoration gel) {
  Color dull(Color tone) => Color.lerp(tone, c.well, 0.65)!;
  return gel.copyWith(
    top: dull(gel.top),
    middle: dull(gel.middle),
    bottom: dull(gel.bottom),
    edge: dull(gel.edge),
    glow: gel.glow.withValues(alpha: 0),
    lens: 0.2,
  );
}

// The parts of a meter in words: a drop of each gel, its name and its amount.
class _PartsLegend extends StatelessWidget {
  const _PartsLegend({required this.details});

  final RawPartsMeterDetails details;

  @override
  Widget build(BuildContext context) {
    final all = [...details.parts, ?details.free];
    return LayoutBuilder(
      builder: (context, box) {
        // Two to a line where a name and its amount have the room.
        final two = box.maxWidth >= MediaQuery.textScalerOf(context).scale(380);
        final width = two
            ? (box.maxWidth - GlossSpacing.large) / 2
            : box.maxWidth;
        return Wrap(
          spacing: GlossSpacing.large,
          children: [
            for (final (i, part) in all.indexed)
              SizedBox(width: width, child: _row(context, i, part)),
          ],
        );
      },
    );
  }

  Widget _row(BuildContext context, int i, RawMeterPartDetails part) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final free = i == details.parts.length;
    final picked = details.active == i;
    final keyed = picked && details.states.contains(WidgetState.focused);
    final words = theme.textTheme.secondary;
    final gel = free
        ? GlossSurfaceDecoration.well(c)
              .copyWith(edge: glossSocketBorderColor(c))
        : glossGelOf(glossGelAt(c, part.color, i));
    return RawPartsMeterItem(
      index: i,
      // Its mark and its amount stand on the meter's own edges; the plate that
      // lights under them reaches past.
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: -GlossSpacing.small,
            right: -GlossSpacing.small,
            top: 0,
            bottom: 0,
            child: AnimatedGlossSurface(
              decoration: glossRowGlaze(
                c,
                highlight: picked ? 1 : 0,
                keyed: keyed ? 1 : 0,
                radius: glossCorner(theme, RawCorner.small),
              ),
            ),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: math.max(
                32,
                RawTapTargets.of(context).sizeOn().height,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: GlossSpacing.tight),
              child: Row(
                spacing: GlossSpacing.small,
                children: [
                  SizedBox.square(
                    dimension: MediaQuery.textScalerOf(context).scale(12),
                    // What is free is an empty socket, as in the groove.
                    child: GlossSurface(decoration: gel),
                  ),
                  // The amount goes under its name where both have no room.
                  Expanded(
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: GlossSpacing.small,
                      children: [
                        Text(part.label, style: words.copyWith(color: c.text)),
                        Text(
                          part.valueText,
                          style: words.copyWith(
                            color: c.textSecondary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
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
