/// Read-only records drawn in the type and tokens of the rest: a timeline
/// of what happened ([ExpressiveTimeline]) and a list of terms and their
/// values ([ExpressiveDescriptionList]).
///
/// Material has neither as a component; each is drawn from the parts it
/// does have: the timeline a list whose leading widget is a marker on a
/// hairline, the description list a list section's rows in `labelLarge`
/// over `bodyLarge`. Neither takes a press, so neither has a state layer.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../shape.dart';
import '../spacing.dart';
import '../theme.dart';
import 'lists.dart';
import '../parts/child_widgets.dart';
import '../parts/corners.dart';
import '../parts/part_style.dart';
import '../parts/style_layers.dart';
import '../component_themes.dart';

/// One thing that happened, on an [ExpressiveTimeline].
class ExpressiveTimelineEntry {
  /// [title] at [time], with [description] under it.
  const ExpressiveTimelineEntry({
    required this.title,
    this.time,
    this.description,
    this.icon,
  });

  /// What happened, in `titleSmall`.
  final Widget title;

  /// When, in `labelMedium` `onSurfaceVariant` beside the title.
  final Widget? time;

  /// More about it, in `bodyMedium` `onSurfaceVariant`.
  final Widget? description;

  /// A glyph in the marker (one of `ExpressiveSymbols`); a dot when null.
  final Widget? icon;
}

/// What happened, in order: each entry a marker on a hairline that joins it
/// to the next, its title and time, and what more there is to say.
///
/// A dot (8dp, `outlineVariant`) or a glyph (24dp, on a
/// `secondaryContainer` circle) marks each entry; the [currentStep]'s marker
/// is drawn in `primary`. The hairline is `outlineVariant`. Entries are read
/// in order, each as one node.
///
/// ```dart
/// ExpressiveTimeline(currentStep: 1, entries: [ExpressiveTimelineEntry(title: Text('Order placed'), time: Text('09:12')), ExpressiveTimelineEntry(title: Text('Shipped'), time: Text('14:40'))])
/// ```
class ExpressiveTimeline extends StatelessWidget {
  /// A timeline of [entries], oldest first.
  const ExpressiveTimeline({
    required this.entries,
    this.currentStep,
    this.style,
    super.key,
  }) : assert(
         currentStep == null || currentStep >= 0,
         'currentStep counts from 0',
       );

  /// What happened, in the order it is read.
  final List<ExpressiveTimelineEntry> entries;

  /// The index of the entry where things stand now, if any.
  final int? currentStep;

  /// Stateful visual overrides before the timeline theme: titles
  /// (textStyle, foregroundColor), the line and resting marks (outline) and
  /// the current mark (backgroundColor).
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `outline`, `side`,
  /// `shape`, `corners`, `padding`, `textStyle` and `borderRadius`.
  /// `minimumSize`, `maximumSize` and `fixedSize` don't apply: the timeline
  /// takes its parent's width and its entries' height; its markers keep their
  /// 8dp dot and 24dp disc.
  final ExpressiveComponentThemeData? style;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final c = t.colors;
    final own = ExpressivePartStyle(t.timelineTheme, style);
    const line = 1.0;
    // A style's padding: the room round the whole timeline.
    final padding = own.padding;
    final Widget list = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (var i = 0; i < entries.length; i++)
          MergeSemantics(
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  SizedBox(
                    width: ExpressiveSpacing.s24,
                    child: Column(
                      children: <Widget>[
                        SizedBox(
                          height: ExpressiveSpacing.s24,
                          child: Center(
                            child: _marker(
                              context,
                              entries[i],
                              current: i == currentStep,
                              own: own,
                            ),
                          ),
                        ),
                        if (i < entries.length - 1)
                          Expanded(
                            child: Center(
                              child: SizedBox(
                                width: line,
                                child: ColoredBox(
                                  color: own.outline ?? c.outlineVariant,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: ExpressiveSpacing.s16),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        bottom: i < entries.length - 1
                            ? ExpressiveSpacing.s20
                            : 0,
                      ),
                      child: _text(context, entries[i], own),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
    return padding == null ? list : Padding(padding: padding, child: list);
  }

  Widget _marker(
    BuildContext context,
    ExpressiveTimelineEntry entry, {
    required bool current,
    required ExpressivePartStyle own,
  }) {
    final t = context.expressiveTheme;
    final c = t.colors;
    final glyph = entry.icon;
    final currentMark = own.background ?? c.primary;
    // Each marker in a style's outline (shape, radius or corners) and its
    // side.
    final layered = t.timelineTheme.layeredUnder(style);
    final marker = expressiveOutline(
      t,
      layered,
      own.states,
      t.shapes.corner(ExpressiveCorner.full),
    ).copyWith(side: own.side ?? BorderSide.none);
    if (glyph == null) {
      return SizedBox.square(
        dimension: ExpressiveSpacing.s8,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: current ? currentMark : own.outline ?? c.outlineVariant,
            shape: marker,
          ),
        ),
      );
    }
    return SizedBox.square(
      dimension: ExpressiveSpacing.s24,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: current ? currentMark : c.secondaryContainer,
          shape: marker,
        ),
        child: Center(
          child: ExcludeSemantics(
            child: expressivePlainIconChild(
              glyph,
              size: ExpressiveSpacing.s16,
              color: current ? c.onPrimary : c.onSecondaryContainer,
            ),
          ),
        ),
      ),
    );
  }

  Widget _text(
    BuildContext context,
    ExpressiveTimelineEntry entry,
    ExpressivePartStyle own,
  ) {
    final t = context.expressiveTheme;
    final c = t.colors;
    final time = entry.time;
    final description = entry.description;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: ExpressiveSpacing.s24),
          child: SizedBox(
            width: double.infinity,
            child: OverflowBar(
              alignment: MainAxisAlignment.spaceBetween,
              overflowAlignment: OverflowBarAlignment.start,
              spacing: ExpressiveSpacing.s8,
              children: [
                expressiveTextChild(
                  entry.title,
                  style: own.text(t.type.titleSmall, color: c.onSurface),
                ),
                if (time != null)
                  expressiveTextChild(
                    time,
                    style: t.type.labelMedium.copyWith(
                      color: c.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (description != null)
          expressiveTextChild(
            description,
            style: t.type.bodyMedium.copyWith(color: c.onSurfaceVariant),
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<ExpressiveTimelineEntry>('entries', entries))
      ..add(IntProperty('currentStep', currentStep, defaultValue: null))
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// One term and its value, in an [ExpressiveDescriptionList].
class ExpressiveDescriptionItem {
  /// [term] is [value].
  const ExpressiveDescriptionItem(this.term, this.value);

  /// What is described, in `labelLarge` `onSurfaceVariant`.
  final Widget term;

  /// What it is, in `bodyLarge` `onSurface`.
  final Widget value;
}

/// Terms and their values, a row each between hairline dividers: an
/// order's details, a file's properties.
///
/// From 600dp wide the term stands in a column of its own (a third of the
/// width) beside the value; narrower, the term stands over it. Each row is
/// read as one node, "term, value".
///
/// ```dart
/// ExpressiveDescriptionList(items: [ExpressiveDescriptionItem(Text('Order'), Text('#4821')), ExpressiveDescriptionItem(Text('Placed'), Text('14 March'))])
/// ```
class ExpressiveDescriptionList extends StatelessWidget {
  /// A list of [items].
  const ExpressiveDescriptionList({
    required this.items,
    this.dividers = true,
    this.style,
    super.key,
  });

  /// Stateful visual overrides before the description list theme: the
  /// values' words (textStyle, foregroundColor) and each row's padding.
  ///
  /// Reads only `foregroundColor`, `padding` and `textStyle`. `minimumSize`,
  /// `maximumSize` and `fixedSize` don't apply: the list takes its parent's
  /// width and its entries' height.
  final ExpressiveComponentThemeData? style;

  /// The terms and values, in order.
  final List<ExpressiveDescriptionItem> items;

  /// Whether hairlines stand between the rows.
  final bool dividers;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final c = t.colors;
    final own = ExpressivePartStyle(t.descriptionListTheme, style);
    final termStyle = t.type.labelLarge.copyWith(color: c.onSurfaceVariant);
    final valueStyle = own.text(t.type.bodyLarge, color: c.onSurface);
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 600;
        Widget row(ExpressiveDescriptionItem item) => MergeSemantics(
          child: Padding(
            padding:
                own.padding ??
                const EdgeInsets.symmetric(vertical: ExpressiveSpacing.s12),
            child: wide
                // The term on the value's first baseline, as a label
                // and its text share a line.
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: <Widget>[
                      Expanded(
                        child: expressiveTextChild(item.term, style: termStyle),
                      ),
                      const SizedBox(width: ExpressiveSpacing.s16),
                      Expanded(
                        flex: 2,
                        child: expressiveTextChild(
                          item.value,
                          style: valueStyle,
                        ),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      expressiveTextChild(item.term, style: termStyle),
                      const SizedBox(height: ExpressiveSpacing.s2),
                      expressiveTextChild(item.value, style: valueStyle),
                    ],
                  ),
          ),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (var i = 0; i < items.length; i++) ...<Widget>[
              if (i > 0 && dividers) const ExpressiveDivider(),
              row(items[i]),
            ],
          ],
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<ExpressiveDescriptionItem>('items', items))
      ..add(DiagnosticsProperty<bool>('dividers', dividers, defaultValue: true))
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}
