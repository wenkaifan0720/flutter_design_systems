/// Gloss's ways of showing things: the disclosure and the accordion, the table, the
/// description list, the timeline, avatars, the badge and the tag, media in
/// a sunken frame, the divider engraved in the page, the skeleton and the
/// meter.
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
import 'parts/menu_parts.dart' show glossRowGlaze;
import 'parts/socket_rim.dart';
import 'surface.dart';
import 'parts/content.dart';
import 'theme.dart';
import 'parts/corners.dart';

/// A disclosure: a title that opens to [child] under it, its chevron in a
/// small pearl bead turning over as it opens.
///
/// In a [GlossDisclosureGroup] or a [GlossAccordion] the arrows move between
/// the titles; in a [GlossAccordion] its [value] names it in the accordion's
/// open set. A screen reader hears the title as a button that says whether
/// it is expanded, a heading too in a group or at a [headingLevel]; what it
/// holds, open, is a region named by its title.
///
/// ```dart
/// GlossDisclosure(title: Text('Storage'), child: Text('Keeps three days in the fridge.'))
/// ```
class GlossDisclosure extends StatefulWidget {
  /// Builds the style for this part from Flutter values.
  static final styleFrom = glossStyleFrom;

  /// A disclosure titled [title] over [child].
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

  /// What it is about.
  final Widget title;

  /// A line under the title.
  final Widget? subtitle;

  /// What it opens to.
  final Widget child;

  /// Whether it is open, when the caller holds it; null: it holds its own.
  final bool? expanded;

  /// Whether it starts open, when it holds its own.
  final bool initiallyExpanded;

  /// Called with whether it is now open.
  final ValueChanged<bool>? onExpansionChanged;

  /// Its name in a [GlossAccordion]'s open set; null keeps its own state.
  final Object? value;

  /// The title's level as a heading to a screen reader, 1 to 6, where the
  /// page's outline places it. Null: a heading with no level in a group,
  /// none alone.
  final int? headingLevel;

  /// Its own style, over [GlossThemeData.disclosureStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows` and `tapTargetSize`.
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
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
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
          // Its head glazes evenly across the whole row under the pointer
          // or the keys (the keys' lights its rim in the gel's colour), and
          // sinks under a press.
          return ConstrainedBox(
            constraints: BoxConstraints(minHeight: theme.controlHeight + 4),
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
                padding: const EdgeInsets.symmetric(
                  horizontal: GlossSpacing.small,
                  vertical: GlossSpacing.small,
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
                          travel: states.contains(WidgetState.pressed) ? 1 : 0,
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

/// Disclosures stacked in one well, engraved lines between them.
///
/// Each keeps its own state. Each title is a Tab stop; while one has the
/// focus, Down and Up move to the next and the previous title, round the
/// ends, and Home and End to the first and the last. Each is a heading to a
/// screen reader. For one open at a time, or open state held by value, use a
/// [GlossAccordion].
///
/// ```dart
/// GlossDisclosureGroup(children: [GlossDisclosure(title: Text('Storage'), child: Text('Three days.')), GlossDisclosure(title: Text('Freezing'), child: Text('A month.'))])
/// ```
class GlossDisclosureGroup extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
  static final styleFrom = glossStyleFrom;

  /// Instance style over [GlossThemeData.disclosureGroupStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows` and `tapTargetSize`.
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

/// An accordion: [children] ([GlossDisclosure]s, each with its own
/// [GlossDisclosure.value]) stacked in one well, engraved lines between
/// them, as a [GlossDisclosureGroup] sets them. One or several open at once
/// ([multiple]); the open one shuts again when [collapsible]. Which are open
/// is the caller's ([expanded], told through [onExpansionChanged]) or the
/// accordion's own from [initiallyExpanded].
///
/// Each title is a Tab stop; while one has the focus, Down and Up move to
/// the next and the previous title, round the ends, and Home and End to the
/// first and the last. Each is a heading to a screen reader.
///
/// ```dart
/// GlossAccordion<String>(multiple: false, initiallyExpanded: const {'storage'}, children: const [GlossDisclosure(value: 'storage', title: Text('Storage'), child: Text('Three days.')), GlossDisclosure(value: 'freezing', title: Text('Freezing'), child: Text('A month.'))])
/// ```
class GlossAccordion<T> extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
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

  /// The open disclosures' values, the caller's; null: its own, from
  /// [initiallyExpanded].
  final Set<T>? expanded;

  /// The disclosures open at first, by value.
  final Set<T> initiallyExpanded;

  /// Called with the open disclosures' values after a press.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// Whether more than one may stand open.
  final bool multiple;

  /// Whether the open one may be shut again (with none open after).
  final bool collapsible;

  /// Instance style over [GlossThemeData.disclosureGroupStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows` and `tapTargetSize`.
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
      decoration: GlossSurfaceDecoration.well(
        c,
        radius: glossCorner(theme, RawCorner.medium),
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

/// A line engraved in the page: a dark cut with the light catching its
/// lower lip. [GlossDivider.vertical] stands upright.
///
/// ```dart
/// const GlossDivider()
/// ```
class GlossDivider extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
  static final styleFrom = glossStyleFrom;

  /// Instance style over [GlossThemeData.dividerStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows` and `tapTargetSize`.
  final GlossStyle? style;

  /// A level line, [indent] in from its start and [endIndent] from its end.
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

  /// Whether it holds figures: set at its end, in even widths.
  final bool numeric;

  /// Its share of the width.
  final double flex;
}

/// A table of words: a well, the headings letterpressed along its
/// top, the rows parted by engraved lines. Narrower than its columns need,
/// it scrolls sideways.
///
/// ```dart
/// GlossTable(columns: const [GlossTableColumn(Text('Day')), GlossTableColumn(Text('Minutes'), numeric: true)], rows: const [['Monday', '35'], ['Tuesday', '20']])
/// ```
class GlossTable extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
  static final styleFrom = glossStyleFrom;

  /// A table of [rows] under [columns].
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

  /// The rows, a string per column.
  final List<List<String>> rows;

  /// The narrowest a column gets before the table scrolls.
  final double minColumnWidth;

  /// Replaces the displayed cell.
  final Widget Function(BuildContext, List<String>, int)? cellBuilder;

  /// Its own style, over [GlossThemeData.tableStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows` and `tapTargetSize`.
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
  /// [term] and what it is.
  const GlossDescription(this.term, this.detail);

  /// What is described.
  final Widget term;

  /// What it is.
  final Widget detail;
}

/// Facts as term and detail, a line each, in a well with engraved lines
/// between: on a phone the detail under its term, wider beside it.
///
/// ```dart
/// GlossDescriptionList(entries: const [GlossDescription(Text('Serves'), Text('4')), GlossDescription(Text('Time'), Text('35 min'))])
/// ```
class GlossDescriptionList extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
  static final styleFrom = glossStyleFrom;

  /// Instance style over [GlossThemeData.descriptionListStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows` and `tapTargetSize`.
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
  });

  /// What happened or will.
  final Widget title;

  /// When, as words.
  final Widget? time;

  /// More about it.
  final Widget? body;

  /// Whether it has happened.
  final bool done;
}

/// A timeline: events down a groove pressed into the page, a socket at
/// each; the ones done hold a jade gel bead.
///
/// ```dart
/// GlossTimeline(entries: const [GlossTimelineEntry(title: Text('Soak the beans'), time: Text('08:00'), done: true), GlossTimelineEntry(title: Text('Simmer'), time: Text('18:30'))])
/// ```
class GlossTimeline extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
  static final styleFrom = glossStyleFrom;

  /// Instance style over [GlossThemeData.timelineStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows` and `tapTargetSize`.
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
                  width: bead + 8,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // The socket's room, so a one-line event is no shorter.
                      const SizedBox(height: 4 + bead),
                      // One engraved groove runs from socket to socket,
                      // unbroken behind them: a dark line with the light
                      // caught beside it.
                      if (entries.length > 1)
                        PositionedDirectional(
                          top: i == 0 ? 4 + bead / 2 : 0,
                          bottom: i == entries.length - 1 ? null : 0,
                          height: i == entries.length - 1 ? 4 + bead / 2 : null,
                          start: (bead + 8) / 2 - 1,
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
                      // Every node is a socket; a done one holds a jade
                      // bead, as a chosen radio does.
                      PositionedDirectional(
                        top: 4,
                        start: 4,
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

/// A timeline event's [title] with its [time] at the end of its line, the two on
/// one baseline, while the title keeps room there for its longest word; when
/// it doesn't, the time on a line of its own under the title, at its start, so
/// a long time (a date in words, at twice the text) never runs past the event.
class _TitleTime extends MultiChildRenderObjectWidget {
  _TitleTime({
    required Widget title,
    required Widget time,
    required this.gap,
    required this.drop,
  }) : super(children: [title, time]);

  /// The room between the two beside each other.
  final double gap;

  /// The room between the two, one under the other.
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

/// An avatar: a round pearl bead with a person's initials, or their
/// picture under a clear lens with the top light on it.
///
/// ```dart
/// const GlossAvatar(name: 'Noa Ferreira')
/// ```
class GlossAvatar extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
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

  /// Whose it is: a screen reader says it, the initials come from it.
  final String name;

  /// Their picture.
  final ImageProvider? image;

  /// Custom avatar content over the pearl.
  final Widget? child;

  /// Its width and height.
  final double size;

  /// Its own style, over [GlossThemeData.avatarStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows` and `tapTargetSize`.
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
    final corners = glossCornersOf(theme, layered, RawCorner.full, direction);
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
                // The initials are the disc's picture, sized to the disc as
                // it is laid out (a row's leading slot may hold it smaller
                // than [size]): they do not grow with the reader's text size
                // (the name is what a screen reader says). They take the
                // ink, which reads on the bead by night as well as by day.
                child: LayoutBuilder(
                  builder: (context, box) => Center(
                    child: Text(
                      _initials(name, Localizations.maybeLocaleOf(context)),
                      textScaler: TextScaler.noScaling,
                      style: theme.textTheme.label.copyWith(
                        fontSize: math.min(box.maxWidth, box.maxHeight) * 0.38,
                        height: 1,
                        color: layered.foregroundColor ?? c.text,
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

/// Avatars overlapping in a row, each ringed in the page's colour, the
/// ones past [max] counted on a last pearl bead.
///
/// ```dart
/// const GlossAvatarGroup(avatars: [GlossAvatar(name: 'Noa Ferreira'), GlossAvatar(name: 'Ivo Matos')])
/// ```
class GlossAvatarGroup extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
  static final styleFrom = glossStyleFrom;

  /// Instance style over [GlossThemeData.avatarGroupStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows` and `tapTargetSize`.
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

  /// How many show before the rest are counted.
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
    // Each tucks under the next by an eighth: the next one's ring stops
    // short of the initials, so every face still reads.
    final step = size * 0.875;
    final count = shown.length + (rest > 0 ? 1 : 0);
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

/// A badge: a small ruby gel bead with a count, set on [child]'s top end
/// corner (or alone). Past [maxCount] it reads max+.
///
/// ```dart
/// GlossBadge(count: 3, child: Icon(LucideIcons.bell))
/// ```
class GlossBadge extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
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

  /// What it counts; 0 hides the bead.
  final int count;

  /// What it sits on.
  final Widget? child;

  /// The most it shows.
  final int maxCount;

  /// What a screen reader says; null: the count.
  final String? semanticLabel;

  /// Its own style, over [GlossThemeData.badgeStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows` and `tapTargetSize`.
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

/// A tag's glaze.
enum GlossTagTone {
  /// Pearl, second text colour: a plain fact.
  neutral,

  /// The palette's gel, pale: something good or chosen. It follows the
  /// palette, its text in the gel's text colour.
  accent,

  /// Pale ruby: something to watch.
  danger,

  /// Pale jade: something done or well. It keeps jade whatever the gel, so
  /// a sapphire or an amber palette never makes it read as the gel or as a
  /// warning; where the gel is itself near jade (jade's own palette), it
  /// takes leaf, a yellower green, so it never reads as the accent.
  success,
}

/// The pale glaze of [colors]' gel an accent tag stands on: the gel's hue at
/// a page's tone in light mode (93) and a deep one in dark mode (28), its colour held
/// low, so the gel's text colour reads on it in every palette. In light mode a cool gel that
/// holds little colour that light (sapphire) would near a plain tag's
/// porcelain, so it is laid a tone deeper, to 89 at most, until it stands
/// apart.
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

/// The pale plate a success tag stands on: jade's hue held low, at a page's
/// tone in light mode and a deep one in dark mode, as [glossAccentPlate] is the gel's;
/// leaf's where the gel is near jade, a little fuller in light mode so it stands
/// apart from the gel's.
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
// way toward yellow (about 33 degrees of hue from jade), with its words by
// day and by night.
const _leaf = Color(0xFF5B8C16);
const _leafInk = Color(0xFF486810);
const _leafInkNight = Color(0xFFAAD36A);

// A plain tag's plate by day: the page's own grey.
const _plainPlateDay = Color(0xFFE4E8ED);

// A danger tag's plate by day: a deeper ruby than a gel's pale plate, so it
// stands apart from a rose or an amber gel's.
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

/// A tag: a small level enamel capsule naming a fact about a thing (Vegetarian,
/// 3 left).
///
/// ```dart
/// const GlossTag(Text('Vegetarian'), tone: GlossTagTone.accent)
/// ```
class GlossTag extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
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

  /// Its glaze.
  final GlossTagTone tone;

  /// A glyph before the text: an [Icon] (sized and coloured by the tag), an
  /// SVG, a painted mark.
  final Widget? icon;

  /// Its own style, over [GlossThemeData.tagStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows` and `tapTargetSize`.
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

/// A picture set in a sunken frame, the top light glazing it; with no
/// picture yet, the frame's base with a picture glyph pressed into it.
///
/// ```dart
/// const GlossMedia(image: null, semanticLabel: 'Lemon risotto in a bowl')
/// ```
class GlossMedia extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
  static final styleFrom = glossStyleFrom;

  /// Instance style over [GlossThemeData.mediaStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows` and `tapTargetSize`.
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

  /// The picture; null: the empty frame.
  final ImageProvider? image;

  /// What it shows, for a screen reader.
  final String semanticLabel;

  /// Its width over its height.
  final double aspectRatio;

  /// How the picture fills the frame.
  final BoxFit fit;

  /// The frame's corner; null: the theme's [RawCorner.large] step, a
  /// card's.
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
                            gradient: LinearGradient(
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

/// A skeleton: a shallow well where words or a picture will be, a soft
/// sheen passing along it while it waits (still under Reduce Motion).
///
/// ```dart
/// const GlossSkeleton(width: 200)
/// ```
class GlossSkeleton extends StatefulWidget {
  /// Builds the style for this part from Flutter values.
  static final styleFrom = glossStyleFrom;

  /// Instance style over [GlossThemeData.skeletonStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows` and `tapTargetSize`.
  final GlossStyle? style;

  /// A skeleton [width] by [height].
  const GlossSkeleton({
    this.style,
    super.key,
    this.width,
    this.height = 16,
    this.radius,
  });

  /// Its width; null: the space it has.
  final double? width;

  /// Its height.
  final double height;

  /// Its corner; null: a capsule.
  final double? radius;

  @override
  State<GlossSkeleton> createState() => _GlossSkeletonState();
}

class _GlossSkeletonState extends State<GlossSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final ticking = TickerMode.valuesOf(context).enabled;
    if (still || !ticking) {
      _sweep.stop();
    } else if (!_sweep.isAnimating) {
      _sweep.repeat();
    }
  }

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([widget.style, GlossTheme.of(context).skeletonStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final c = GlossTheme.of(context).colors;
    final well = GlossSurfaceDecoration.well(
      c,
      radius: widget.radius,
    ).copyWith(lift: -0.5);
    final light = c.brightness == Brightness.light;
    return Semantics(
      label: RawWidgetsLocalizations.of(context).loadingLabel,
      excludeSemantics: true,
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: GlossSurface(
          decoration: well,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(
              widget.radius ?? widget.height / 2,
            ),
            child: AnimatedBuilder(
              animation: _sweep,
              builder: (context, _) => DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment(-3 + 6 * _sweep.value, 0),
                    end: Alignment(-1 + 6 * _sweep.value, 0),
                    colors: [
                      const Color(0x00FFFFFF),
                      light ? const Color(0x59FFFFFF) : const Color(0x14FFFFFF),
                      const Color(0x00FFFFFF),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A meter: how full something is, as jade gel standing in a groove, turning
/// ruby past [high]. Its label and value read above it.
///
/// ```dart
/// const GlossMeter(value: 0.6, label: Text('Pantry space'))
/// ```
class GlossMeter extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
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
  });

  /// How full.
  final double value;

  /// What it measures.
  final Widget label;

  /// Full.
  final double max;

  /// Past this the gel turns ruby; null: never.
  final double? high;

  /// The value as words; null: a percentage.
  final Widget? valueText;

  /// Its own style, over [GlossThemeData.meterStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows` and `tapTargetSize`.
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).meterStyle], const {}),
    _buildPart,
  );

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
    );
    final inner = glossCornersInset(groove, GlossMetrics.borderPadding);
    var gel =
        (over ? GlossSurfaceDecoration.ruby(c) : GlossSurfaceDecoration.gel(c))
            .copyWith(corners: inner);
    if (layered.backgroundColor != null) {
      gel = gel.glazed(layered.backgroundColor!);
    }
    return Semantics(
      label: glossLabelText(label),
      value: glossLabelText(said),
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The figure stands at the end of the label's line, or under it
          // where the two don't fit beside each other.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: GlossSpacing.small,
            children: [
              glossContent(
                label,
                style: theme.textTheme.label.copyWith(color: c.text),
              ),
              glossContent(
                said,
                style: theme.textTheme.secondary.copyWith(
                  color: over ? c.danger : c.textSecondary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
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
      ..add(DiagnosticsProperty<Object?>('label', label));
  }
}
