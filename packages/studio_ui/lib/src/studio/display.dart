/// Studio's display parts: [StudioDisclosure] (a row that opens to show
/// more), [StudioTable] (rows of text on glass), [StudioDescriptionList]
/// (terms printed as legends, their values beside them), [StudioTimeline]
/// (lamps down an engraved line), [StudioAvatar] and [StudioAvatarGroup]
/// (portholes), [StudioBadge] (a count in a small readout), [StudioTag] (a
/// small engraved plate) and [StudioMedia] (a picture behind glass).
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'component_themes.dart';
import 'surface.dart';
import 'theme.dart';
import 'lettering.dart';
import 'glyphs.dart';
import 'pointer_light.dart';
import 'state_bleed.dart';
import 'words.dart';

/// A row that opens to show more: its title, a wedge at its end that
/// turns as it opens, and [child] sliding out under it. A press, Space or
/// Enter opens and closes it; a screen reader hears it expanded or not, and
/// the open body as a region named by the title. In a [StudioAccordion] its
/// [value] makes it one of the accordion's sections.
///
/// Built on ui_core's RawDisclosure.
///
/// ```dart
/// StudioDisclosure(title: Text('Show notes'), child: Text(notes))
/// ```
class StudioDisclosure extends StatefulWidget {
  /// A disclosure titled [title].
  const StudioDisclosure({
    super.key,
    required this.title,
    required this.child,
    this.initiallyExpanded = false,
    this.onExpansionChanged,
    this.style,
    this.value,
    this.headingLevel,
  });

  /// Which section of a [StudioAccordion] it is: the accordion keeps its
  /// open state by this value. Null: it keeps its own, and still joins the
  /// accordion's arrow keys.
  final Object? value;

  /// The title's level as a heading (1 to 6), as the page's outline places
  /// it; a [StudioAccordion]'s sections take the accordion's. Given, or in an
  /// accordion, a screen reader hears the title as a heading too.
  final int? headingLevel;

  /// Its style, over [StudioComponentThemes.disclosure].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final StudioStyle? style;

  /// What it is about.
  final Widget title;

  /// What it shows open.
  final Widget child;

  /// Whether it starts open.
  final bool initiallyExpanded;

  /// Called as it opens or closes.
  final ValueChanged<bool>? onExpansionChanged;

  @override
  State<StudioDisclosure> createState() => _StudioDisclosureState();

  Widget _styled(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.disclosure,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final section = _StudioAccordionScope.maybeOf(context);
    final words = studioPlainText(title);
    return RawDisclosure(
      value: value,
      initiallyExpanded: initiallyExpanded,
      onExpansionChanged: onExpansionChanged,
      heading: section != null || headingLevel != null,
      headingLevel: headingLevel ?? section?.headingLevel,
      regionLabel: words,
      // The answer keeps its state while shut, as it always has.
      maintainState: true,
      // The body slides out on an ease-out over 200 ms.
      motion: const RawMotion.timed(
        duration: Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
      ),
      headerBuilder: (context, details) => _header(context, details, words),
      bodyBuilder: (context, details) => _body(context, details),
    );
  }

  Widget _header(
    BuildContext context,
    RawDisclosureDetails details,
    String? words,
  ) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final open = details.isExpanded;
    // The title and the wedge stay 8 in from the column's edges, as the body
    // is; the head's recess and edge light reach 12 round them, past the
    // edges by 4, as far as the head is tall round its words.
    return StateBleed(
      by: _headBleed,
      child: RawButton(
        onPressed: details.toggle,
        semanticLabel: words,
        excludeSemantics: true,
        builder: (context, states, _) => AnimatedStudioSurface(
          motion: StudioTheme.of(context).motion.lamp,
          decoration: RawStyleOf([style, theme.components.disclosure], states)
              .reliefOn(
                c.recessDecoration.copyWith(
                  radius: theme.radiusSmall,
                  presence: states.contains(WidgetState.pressed) ? 1 : 0,
                  focus: studioEdgeLight(c, states),
                ),
              ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: theme.controlHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: StudioSpacing.small + _headBleed,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: StudioSlotText(
                      title,
                      style: theme.textTheme.body.copyWith(
                        color: c.legend,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  // The wedge turns with the body: open, it points up.
                  AnimatedBuilder(
                    animation: details.animation,
                    builder: (context, wedge) => Transform.rotate(
                      angle: details.animation.value.clamp(0.0, 1.0) * math.pi,
                      child: wedge,
                    ),
                    child: StudioGlyph(
                      RawGlyph.expand,
                      size: StudioIconSizes.medium,
                      color: open ? c.litLegend : c.legendMuted,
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

  static const double _headBleed = StudioSpacing.tight;

  Widget _body(BuildContext context, RawDisclosureDetails details) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    return AnimatedBuilder(
      animation: details.animation,
      builder: (context, body) => ClipRect(
        child: Align(
          alignment: AlignmentDirectional.topStart,
          heightFactor: details.animation.value.clamp(0.0, 1.0),
          child: body,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          StudioSpacing.small,
          StudioSpacing.small,
          StudioSpacing.small,
          StudioSpacing.medium,
        ),
        child: DefaultTextStyle.merge(
          style: theme.textTheme.body.copyWith(color: c.legend),
          child: child,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(DiagnosticsProperty<Object>('value', value, defaultValue: null))
      ..add(IntProperty('headingLevel', headingLevel, defaultValue: null));
  }
}

class _StudioDisclosureState extends State<StudioDisclosure> {
  @override
  Widget build(BuildContext context) => widget._styled(context);
}

/// Disclosures stacked under one set of headings, a small gap between their
/// recessed rows. Several may be open at once ([multiple], the default) or
/// one ([multiple] false), the open one shutting on its own press unless
/// [collapsible] is false.
///
/// Give each [StudioDisclosure] a `value`: the accordion keeps which are
/// open, from [initiallyExpanded], or the page does with [expanded] and
/// [onExpansionChanged]. Each row is a tab stop; with one focused, Up and
/// Down move to the previous and next row, Home and End to the first and
/// last, wrapping at the ends. A screen reader hears each row as a heading
/// (at [headingLevel]), expanded or collapsed. Built on ui_core's
/// RawAccordion.
///
/// ```dart
/// StudioAccordion<String>(multiple: false, children: const [StudioDisclosure(value: 'notes', title: Text('Show notes'), child: Text('Recorded live.')), StudioDisclosure(value: 'credits', title: Text('Credits'), child: Text('Mixed by Ana.'))])
/// ```
class StudioAccordion<T> extends StatelessWidget {
  /// An accordion of [children], usually [StudioDisclosure]s.
  const StudioAccordion({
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

  /// Told the open sections' values as a person opens or shuts one.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// Whether several sections may be open at once. Defaults to true.
  final bool multiple;

  /// Whether the open section of a one-open accordion ([multiple] false)
  /// shuts on its own press. Defaults to true.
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
    child: _StudioAccordionScope(
      headingLevel: headingLevel,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: StudioSpacing.tight,
        children: children,
      ),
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

// Tells a StudioDisclosure it is a section of a StudioAccordion: a heading,
// at the accordion's level.
class _StudioAccordionScope extends InheritedWidget {
  const _StudioAccordionScope({
    required this.headingLevel,
    required super.child,
  });

  final int? headingLevel;

  static _StudioAccordionScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_StudioAccordionScope>();

  @override
  bool updateShouldNotify(_StudioAccordionScope old) =>
      headingLevel != old.headingLevel;
}

/// A column of a [StudioTable].
@immutable
class StudioTableColumn {
  /// A column [label]led.
  const StudioTableColumn(this.label, {this.numeric = false, this.flex = 1});

  /// Its name, printed at its head.
  final Widget label;

  /// Whether it holds figures (set to the end, tabular).
  final bool numeric;

  /// Its share of the width.
  final int flex;
}

/// Rows of text on a glass panel: the columns' names printed small along
/// the top, the rows parted by fine lines, figures to the end. It only
/// shows; [StudioDataTable] sorts and chooses.
///
/// ```dart
/// StudioTable(columns: const [StudioTableColumn(Text('Episode')), StudioTableColumn(Text('Plays'), numeric: true)], rows: const [['Pilot', '1,204']])
/// ```
class StudioTable extends StatelessWidget {
  /// A table of [rows] under [columns].
  const StudioTable({
    super.key,
    required this.columns,
    required this.rows,
    this.style,
  });

  /// Its style, over [StudioComponentThemes.table].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows`, `backgroundBuilder` and `foregroundBuilder`.
  final StudioStyle? style;

  /// The columns.
  final List<StudioTableColumn> columns;

  /// Each row's text, one per column.
  final List<List<String>> rows;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.table,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    const pad = EdgeInsets.symmetric(
      horizontal: StudioSpacing.medium,
      vertical: StudioSpacing.medium - 2,
    );
    Widget row(List<Widget> cells) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, cell) in cells.indexed)
          Expanded(flex: columns[i].flex, child: cell),
      ],
    );
    return StudioSurface(
      decoration: RawStyleOf(
        [style, theme.components.table],
        const {},
      ).reliefOn(c.displayDecoration.copyWith(radius: theme.radiusDisplay)),
      child: Padding(
        padding: const EdgeInsets.all(StudioMetrics.recessInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              container: true,
              child: row([
                for (final col in columns)
                  Padding(
                    padding: pad,
                    child: Align(
                      alignment: col.numeric
                          ? AlignmentDirectional.centerEnd
                          : AlignmentDirectional.centerStart,
                      child: StudioLegend(
                        StudioSlotText(col.label),
                        color: c.onDisplayMuted,
                      ),
                    ),
                  ),
              ]),
            ),
            for (final words in rows) ...[
              Container(height: 1, color: c.displayLine),
              Semantics(
                container: true,
                child: row([
                  for (final (i, w) in words.indexed)
                    Padding(
                      padding: pad,
                      child: Text(
                        w,
                        textAlign: columns[i].numeric
                            ? TextAlign.end
                            : TextAlign.start,
                        style: theme.textTheme.body.copyWith(
                          color: c.onDisplay,
                          fontFeatures: columns[i].numeric
                              ? const [FontFeature.tabularFigures()]
                              : null,
                        ),
                      ),
                    ),
                ]),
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
      ..add(IntProperty('columns', columns.length))
      ..add(IntProperty('rows', rows.length));
  }
}

/// A term and its value in a [StudioDescriptionList].
@immutable
class StudioDescription {
  /// [term] described by [detail].
  const StudioDescription(this.term, this.detail);

  /// What it is.
  final Widget term;

  /// Its value.
  final Widget detail;
}

/// Terms and their values, as a spec plate: each term printed small as a
/// legend, its value in the body's text beside it (under it on a narrow
/// column), the pairs parted by fine grooves.
///
/// ```dart
/// StudioDescriptionList(entries: const [StudioDescription(Text('Length'), Text('42 min')), StudioDescription(Text('Format'), Text('Stereo, 48 kHz'))])
/// ```
class StudioDescriptionList extends StatelessWidget {
  /// A list of [entries].
  const StudioDescriptionList({super.key, required this.entries, this.style});

  /// Its style, over [StudioComponentThemes.descriptionList].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`,
  /// `shadows`, `backgroundBuilder` and `foregroundBuilder`.
  final StudioStyle? style;

  /// The pairs, in order.
  final List<StudioDescription> entries;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.descriptionList,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = constraints.maxWidth >= 420;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, e) in entries.indexed) ...[
              if (i > 0) const StudioGroove(),
              Semantics(
                container: true,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: StudioSpacing.medium - 2,
                  ),
                  child: Flex(
                    direction: side ? Axis.horizontal : Axis.vertical,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: side ? 160 : null,
                        child: Padding(
                          padding: EdgeInsets.only(
                            top: side ? 3 : 0,
                            bottom: side ? 0 : StudioSpacing.tight,
                          ),
                          child: StudioLegend(StudioSlotText(e.term)),
                        ),
                      ),
                      if (side)
                        Expanded(
                          child: _detail(
                            theme,
                            c,
                            (studioPlainText(e.detail) ?? ''),
                          ),
                        )
                      else
                        _detail(theme, c, (studioPlainText(e.detail) ?? '')),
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

  Widget _detail(StudioThemeData theme, StudioColors c, String words) =>
      Text(words, style: theme.textTheme.body.copyWith(color: c.legend));

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('entries', entries.length));
  }
}

/// One event on a [StudioTimeline].
@immutable
class StudioTimelineEntry {
  /// An event [title]d, at [time].
  const StudioTimelineEntry({
    required this.title,
    this.time,
    this.detail,
    this.done = false,
  });

  /// What happened.
  final Widget title;

  /// When, as it reads.
  final Widget? time;

  /// More on it.
  final Widget? detail;

  /// Whether it has happened: its lamp lit.
  final bool done;
}

/// Events down an engraved line, each a lamp with its title and time beside
/// it: the ones that have happened lit, the line lit down to the last of
/// them.
///
/// ```dart
/// StudioTimeline(entries: const [StudioTimelineEntry(title: Text('Recorded'), time: Text('Mon 14:00'), done: true), StudioTimelineEntry(title: Text('Published'), time: Text('Thu 09:00'))])
/// ```
class StudioTimeline extends StatelessWidget {
  /// A timeline of [entries].
  const StudioTimeline({super.key, required this.entries, this.style});

  /// Its style, over [StudioComponentThemes.timeline].
  ///
  /// `depth` doesn't apply: a timeline stands on no surface of its own, and its lit line glows rather than stands.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`,
  /// `shadows`, `backgroundBuilder` and `foregroundBuilder`.
  final StudioStyle? style;

  /// The events, first to last.
  final List<StudioTimelineEntry> entries;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.timeline,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, e) in entries.indexed)
          Semantics(
            container: true,
            label: e.done ? StudioLocalizations.of(context).doneLabel : null,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 24,
                    child: Column(
                      children: [
                        const SizedBox(height: StudioMetrics.lampDrop),
                        StudioLamp(on: e.done, size: 10),
                        if (i < entries.length - 1)
                          Expanded(
                            child: Container(
                              width: 2,
                              margin: const EdgeInsets.symmetric(
                                vertical: StudioSpacing.hair,
                              ),
                              decoration: BoxDecoration(
                                color: e.done && entries[i + 1].done
                                    ? c.indicator
                                    : c.groove,
                                boxShadow: e.done && entries[i + 1].done
                                    ? [
                                        BoxShadow(
                                          color: c.indicator.withValues(
                                            alpha: 0.4,
                                          ),
                                          blurRadius: 3,
                                        ),
                                      ]
                                    : null,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: StudioSpacing.medium),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        bottom: i < entries.length - 1
                            ? StudioSpacing.large
                            : 0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Expanded(
                                child: StudioSlotText(
                                  e.title,
                                  style: theme.textTheme.body.copyWith(
                                    color: c.legend,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              if (e.time != null)
                                StudioSlotText(
                                  e.time!,
                                  style: theme.textTheme.caption.copyWith(
                                    color: c.legendMuted,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                          if (e.detail != null)
                            Padding(
                              padding: const EdgeInsets.only(
                                top: StudioSpacing.tight,
                              ),
                              child: StudioSlotText(
                                e.detail!,
                                style: theme.textTheme.secondary.copyWith(
                                  color: c.legendMuted,
                                ),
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
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('entries', entries.length));
  }
}

String _initials(String name, Locale? locale) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
  final letters = [
    for (final p in parts) upperCaseFor(p.characters.first, locale),
  ];
  if (letters.isEmpty) return '?';
  if (letters.length == 1) return letters.first;
  return letters.first + letters.last;
}

/// A person: a round porthole of readout glass (pale and lit from behind in
/// light mode, dark in dark mode) set in a metal bezel, their picture in it or, without
/// one, their initials in it.
///
/// ```dart
/// const StudioAvatar(name: 'Noor Haddad')
/// ```
class StudioAvatar extends StatelessWidget {
  /// [name]'s avatar.
  const StudioAvatar({
    super.key,
    required this.name,
    this.image,
    this.size = 40,
    this.style,
  });

  /// Its style, over [StudioComponentThemes.avatar].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows`, `backgroundBuilder` and `foregroundBuilder`.
  final StudioStyle? style;

  /// Their name: the initials, and what a screen reader says.
  final String name;

  /// Their picture.
  final ImageProvider? image;

  /// Its diameter. One under 40 grows with the reader's text, as the text
  /// beside it do, up to 40.
  final double size;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.avatar,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final size = this.size < 40
        ? math.min(40.0, MediaQuery.textScalerOf(context).scale(this.size))
        : this.size;
    final initials = Center(
      // The initials are sized to the disc, which grows with the reader's
      // text: the name is read whole by a screen reader.
      child: Text(
        _initials(name, Localizations.maybeLocaleOf(context)),
        textScaler: TextScaler.noScaling,
        style: theme.textTheme.label.copyWith(
          fontSize: size * 0.36,
          height: 1,
          color: c.onReadout,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
    return Semantics(
      image: true,
      label: name,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: StudioSurface(
          decoration: RawStyleOf([
            style,
            theme.components.avatar,
          ], const {}).reliefOn(c.keyDecoration.copyWith(radius: size / 2)),
          child: Padding(
            padding: EdgeInsets.all(
              size < StudioMetrics.smallAvatar
                  ? StudioSpacing.hair
                  : StudioMetrics.lip,
            ),
            child: ClipOval(
              child: DecoratedBox(
                decoration: BoxDecoration(color: c.readout),
                child: image == null
                    ? initials
                    : Image(
                        image: image!,
                        fit: BoxFit.cover,
                        width: size,
                        height: size,
                        errorBuilder: (_, _, _) => initials,
                      ),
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
      ..add(StringProperty('name', name))
      ..add(DoubleProperty('size', size));
  }
}

/// People together: their portholes overlapping, the first on top, and a
/// readout porthole of how many more past [max].
///
/// ```dart
/// StudioAvatarGroup(names: const ['Noor Haddad', 'Teo Park', 'Ama Boateng'])
/// ```
class StudioAvatarGroup extends StatelessWidget {
  /// A group of [names].
  const StudioAvatarGroup({
    super.key,
    required this.names,
    this.max = 4,
    this.size = 36,
    this.style,
  });

  /// Its style, over [StudioComponentThemes.avatar].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows`, `backgroundBuilder` and `foregroundBuilder`.
  final StudioStyle? style;

  /// The people.
  final List<String> names;

  /// The most portholes shown.
  final int max;

  /// A porthole's diameter.
  final double size;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.avatar,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final shown = names.take(max).toList();
    final more = names.length - shown.length;
    final step = size * 0.68;
    final count = shown.length + (more > 0 ? 1 : 0);
    return Semantics(
      label: names.join(', '),
      excludeSemantics: true,
      child: SizedBox(
        width: step * (count - 1) + size,
        height: size,
        child: Stack(
          children: [
            if (more > 0)
              PositionedDirectional(
                start: step * shown.length,
                child: SizedBox.square(
                  dimension: size,
                  child: StudioSurface(
                    decoration: RawStyleOf(
                      [style, theme.components.avatar],
                      const {},
                    ).reliefOn(c.keyDecoration.copyWith(radius: size / 2)),
                    child: Padding(
                      padding: const EdgeInsets.all(StudioMetrics.lip),
                      child: ClipOval(
                        child: ColoredBox(
                          color: c.readout,
                          child: Center(
                            child: Text(
                              '+$more',
                              style: theme.textTheme.readout.copyWith(
                                fontSize: size * 0.32,
                                height: 1,
                                color: c.readoutLit,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            for (var i = shown.length - 1; i >= 0; i--)
              PositionedDirectional(
                start: step * i,
                child: StudioAvatar(name: shown[i], size: size),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IterableProperty<String>('names', names));
  }
}

/// A count at the top trailing corner of [child], or a lamp when [count]
/// is null. The badge reserves space for its readout. Counts above 99 show
/// `99+` visually and retain their full value for screen readers.
///
/// ```dart
/// StudioBadge(count: 3, child: const Icon(LucideIcons.bell))
/// ```
class StudioBadge extends StatelessWidget {
  /// [child] badged with [count]; with no [child], the badge alone.
  const StudioBadge({
    super.key,
    this.child,
    this.count,
    this.show = true,
    this.semanticLabel,
    this.style,
  });

  /// Its style, over [StudioComponentThemes.badge].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`,
  /// `shadows`, `backgroundBuilder` and `foregroundBuilder`.
  final StudioStyle? style;

  /// What it is on, its badge at its top end; null for the badge alone, as
  /// beside a tab's words. A child narrower than the badge is better left
  /// out, the badge beside it: the badge stands over its corner.
  final Widget? child;

  /// The count; null for a lamp alone.
  final int? count;

  /// Whether it shows.
  final bool show;

  /// What a screen reader adds ("3 new").
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.badge,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    if (!show) return child ?? const SizedBox.shrink();
    final n = count;
    // The count in the reader's digits.
    final words = RawWidgetsLocalizations.of(context);
    final label = n == null
        ? ''
        : n > 99
        ? '${words.formatDecimal(99)}+'
        : words.formatDecimal(n);
    final style = theme.textTheme.readout.copyWith(
      fontSize: 11,
      height: 1,
      color: c.readoutLit,
      shadows: theme.readoutGlow(c.readoutLit, alpha: 0.5, blur: 4),
    );
    final painter = TextPainter(
      text: TextSpan(text: label, style: style),
      textScaler: MediaQuery.textScalerOf(context),
      textDirection: Directionality.of(context),
    )..layout();
    final width = n == null
        ? 8.0
        : math.max(20.0, painter.width.ceilToDouble() + 11);
    final height = n == null
        ? 8.0
        : math.max(18.0, painter.height.ceilToDouble() + 6);
    painter.dispose();
    final mark = ExcludeSemantics(
      child: n == null
          ? const StudioLamp(on: true, size: 8)
          : Container(
              width: width,
              height: height,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: c.readout,
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: c.panel, width: 1.5),
              ),
              child: Text(label, style: style, maxLines: 1),
            ),
    );
    final on = child;
    return Semantics(
      value:
          semanticLabel ??
          (n == null
              ? StudioLocalizations.of(context).newLabel
              : words.formatDecimal(n)),
      child: on == null
          ? mark
          : Stack(
              children: [
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    end: n == null ? 2 : math.max(width / 2, width - 12),
                    top: n == null ? 2 : height / 2,
                  ),
                  child: on,
                ),
                PositionedDirectional(top: 0, end: 0, child: mark),
              ],
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('count', count, defaultValue: null));
  }
}

/// How a [StudioTag] reads.
enum StudioTagTone {
  /// Unlit: neutral text on the display's glass.
  plain,

  /// Its lamp lit: something live (new, on space).
  lit,

  /// Its lamp red: something wrong.
  danger,
}

/// A small legend window: a few words behind glass, a state or a kind. A
/// plain tag is unlit, its text neutral on the display's glass; a
/// [StudioTagTone.lit] one glows, its lamp on and its text in the palette's
/// lit legend on the readout's backlit glass; a [StudioTagTone.danger] one
/// shows a red lamp and red text. Each reads on its glass. It is
/// not a key.
///
/// Reads [style]'s `fill`, `foreground` and `textStyle`, then
/// [StudioComponentThemes.tag].
///
/// ```dart
/// const StudioTag(Text('On air'), tone: StudioTagTone.lit)
/// ```
class StudioTag extends StatelessWidget {
  /// A tag reading [label].
  const StudioTag(
    this.label, {
    super.key,
    this.tone = StudioTagTone.plain,
    this.style,
  });

  /// Its text.
  final Widget label;

  /// How it reads.
  final StudioTagTone tone;

  /// Its style, over [StudioComponentThemes.tag].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth` and `shadows`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.components.tag], const {});
    final ink =
        layered.foregroundColor ??
        switch (tone) {
          StudioTagTone.plain => c.onDisplay,
          // The palette's lit legend.
          StudioTagTone.lit => c.litLegend,
          // The failure's red: deepened on the lit glass, lifted until it
          // reads on the dark glass.
          StudioTagTone.danger =>
            c.litReadout
                ? c.dangerLegend
                : c.brightness == Brightness.dark
                ? c.danger
                : Color.lerp(c.danger, const Color(0xFFFFFFFF), 0.35)!,
        };
    final glass = tone == StudioTagTone.plain
        ? c.displayDecoration
        : c.readoutDecoration;
    final face = layered.on(glass.copyWith(radius: theme.radiusCap + 1));
    final tag = StudioSurface(
      // A fill of the app's falls to the glass's own foot, as in 2.0.
      decoration: layered.backgroundColor == null
          ? face
          : face.copyWith(fillLow: glass.fillLow),
      child: Padding(
        padding:
            layered.padding(Directionality.of(context)) ??
            const EdgeInsets.symmetric(
              horizontal: StudioSpacing.small,
              vertical: 3,
            ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (tone != StudioTagTone.plain) ...[
              StudioLamp(
                on: true,
                size: 6,
                color: tone == StudioTagTone.danger ? c.danger : null,
              ),
              const SizedBox(width: StudioSpacing.tight + 2),
            ],
            Flexible(
              child: StudioSlotText(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: layered.text(
                  theme.textTheme.caption.copyWith(
                    color: ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    return ConstrainedBox(constraints: layered.box(Size.zero), child: tag);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(EnumProperty<StudioTagTone>('tone', tone));
  }
}

/// A picture behind glass: [image] in a readout window set into the metal at
/// [aspectRatio], a faint reflection across its top. While it loads (or
/// with none) the window shows an engraved picture glyph.
///
/// ```dart
/// StudioMedia(image: const AssetImage('assets/cover.jpg'), semanticLabel: 'The cover: a microphone in a dark room')
/// ```
class StudioMedia extends StatelessWidget {
  /// [image] in a window.
  const StudioMedia({
    super.key,
    required this.image,
    required this.semanticLabel,
    this.aspectRatio = 16 / 9,
    this.fit = BoxFit.cover,
    this.style,
  });

  /// Its style, over [StudioComponentThemes.media].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows`, `backgroundBuilder` and `foregroundBuilder`.
  final StudioStyle? style;

  /// The picture; null shows the stand-in.
  final ImageProvider? image;

  /// What the picture shows, for a screen reader.
  final String semanticLabel;

  /// The window's shape.
  final double aspectRatio;

  /// How the picture fills it.
  final BoxFit fit;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.media,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final c = StudioTheme.of(context).colors;
    final standIn = Center(
      child: Icon(
        LucideIcons.image,
        size: StudioIconSizes.huge,
        color: c.onReadoutMuted,
      ),
    );
    const inset = StudioMetrics.recessInset;
    return Semantics(
      image: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: StudioSurface(
          decoration:
              RawStyleOf([
                style,
                StudioTheme.of(context).components.media,
              ], const {}).reliefOn(
                c.recessDecoration.copyWith(
                  radius: StudioTheme.of(context).radiusDisplay,
                ),
              ),
          child: Padding(
            padding: const EdgeInsets.all(inset - 1),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(
                StudioTheme.of(context).radiusDisplay - inset + 1,
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(color: c.readout),
                  if (image == null)
                    standIn
                  else
                    Image(
                      image: image!,
                      fit: fit,
                      frameBuilder: (context, child, frame, sync) =>
                          sync || frame != null ? child : standIn,
                      errorBuilder: (_, _, _) => standIn,
                    ),
                  // The glass: a faint sheen across its top.
                  const IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.center,
                          colors: [Color(0x1FFFFFFF), Color(0x00FFFFFF)],
                        ),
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
