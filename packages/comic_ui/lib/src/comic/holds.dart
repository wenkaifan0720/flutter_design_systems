/// Containers and disclosure in the vocabulary of drawn panels and ruled rows.
library;

import 'package:ui_core/ui_core.dart' show RawCorner;
import 'package:flutter/foundation.dart';

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'frames.dart';
import 'parts/row_frame.dart';
import 'parts/lettering.dart' show comicDisplayFor;
import 'layout.dart';
import 'styled.dart';
import 'component_themes.dart';
import 'press.dart';
import 'rows.dart';
import 'theme.dart';
import 'parts/style_guard.dart';
import 'knobs.dart' show ComicSpace;
import 'parts/content.dart';
import 'parts/corners.dart';
import 'parts/glyph.dart';

import 'package:ui_core/ui_core.dart' show RawGlyph;

/// A drawn card with a title and a stack of content. Given a height (cards sharing a row), a child wrapped in
/// [ComicGrow] takes the slack, so what follows it (an action) stands on the card's foot, on one line across the row.
///
/// ```dart
/// ComicCard(title: Text('This issue'), children: [ComicGrow(child: Text('Twelve pages')), ComicButton.text(child: Text('Read'))])
/// ```
class ComicCard extends StatelessWidget {
  /// Creates a titled card.
  const ComicCard({
    super.key,
    required this.title,
    required this.children,
    this.style,
  });

  /// Frame style above the card component theme.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and `tapTargetSize`.
  final ComicStyle? style;

  /// The card's heading.
  final Widget title;

  /// Content in reading order.
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => ComicPanel(
    style: style,
    child: ComicColumn(
      gap: 12,
      children: [
        Semantics(
          header: true,
          child: comicText(
            title,
            comicDisplayFor(
              (comicWordsOf(title) ?? ''),
              ComicTheme.of(context).type.panel,
            ),
          ),
        ),
        ...children,
      ],
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('title', title));
  }
}

/// A ruled group whose rows retain their own semantics and controls.
///
/// ```dart
/// ComicListSection(children: [ComicListTile(title: Text('First')), ComicListTile(title: Text('Second'))])
/// ```
class ComicListSection extends StatelessWidget {
  /// Creates a group of rows.
  const ComicListSection({
    super.key,
    this.style,
    required this.children,
    this.semanticLabel,
  });

  /// This list section's style, over [ComicComponentThemes.listSectionStyle]: fill, side, shape and padding (the group around the rows), over the card style.
  ///
  /// Reads only `edge`, `side`, `shape`, `borderRadius`, `corners` and
  /// `padding`.
  final ComicStyle? style;

  /// Rows in reading order.
  final List<Widget> children;

  /// Optional accessible group name.
  final String? semanticLabel;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final look = comicStyleOf([
      style,
      t.components.listSectionStyle,
      t.components.cardStyle,
    ], const {});
    final inset =
        (look.padding(Directionality.of(context)) ?? comicPanelInset(t))
            .resolve(Directionality.of(context));
    // The rows stand [_rowGap] inside the rim, as an open menu's do, and their fill takes the group's corner less
    // that inset: concentric, the first and last rows with the group's own corners. Each row reaches past the
    // group's padding to there while its words keep the padding; anything else in the group keeps the padding.
    final gap = math.min(_rowGap, math.min(inset.left, inset.right));
    // The first row's words stand as far below the rim as the last row's stand above it: a panel's own inset is
    // 2 px deeper at the foot on a desktop (20 over 22), which a group of rows would show as uneven ends.
    final end = math.max(0.0, math.max(inset.top, inset.bottom) - gap);
    final rows = comicInsetShape(
      comicPartShape(t, look, RawCorner.medium),
      comicBorderSide(t, look, t.colors.nightLine, 3).width + gap,
    );
    return Semantics(
      label: semanticLabel,
      child: ComicPanel(
        style: look.freeze(),
        bleed: true,
        child: Padding(
          padding: EdgeInsets.fromLTRB(inset.left, gap, inset.right, gap),
          child: ComicRowGroup(
            shape: rows,
            reach: EdgeInsets.only(
              left: inset.left - gap,
              right: inset.right - gap,
            ),
            ends: EdgeInsets.only(top: end, bottom: end),
            children: children,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// How far a group's rows stand inside its border, as an open menu's rows do.
const double _rowGap = 4;

/// A section that opens in place. Use [expanded] for external control.
///
/// ```dart
/// ComicDisclosure(title: Text('More about this issue'), child: Text('The full story'))
/// ```
class ComicDisclosure extends StatefulWidget {
  /// Creates a disclosure, initially closed unless requested otherwise.
  const ComicDisclosure({
    super.key,
    this.style,
    required this.title,
    required this.child,
    this.initiallyExpanded = false,
    this.expanded,
    this.onExpansionChanged,
    this.focusNode,
    this.autofocus = false,
  });

  /// This disclosure's style, over [ComicComponentThemes.disclosureStyle]: padding (the head), foreground and textStyle (the title).
  ///
  /// `side`, `shape`, `borderRadius` and `corners` don't apply: it stands between rules, with no outline.
  ///
  /// Reads only `foreground`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and `tapTargetSize`.
  final ComicStyle? style;

  /// The header and accessible name.
  final Widget title;

  /// Content shown while expanded.
  final Widget child;

  /// Initial state when uncontrolled.
  final bool initiallyExpanded;

  /// A controlled state, or null to maintain state internally.
  final bool? expanded;

  /// Reports a requested state change once.
  final ValueChanged<bool>? onExpansionChanged;

  /// {@macro comic.focusNode}
  final FocusNode? focusNode;

  /// {@macro comic.autofocus}
  final bool autofocus;

  @override
  State<ComicDisclosure> createState() => _ComicDisclosureState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(
        FlagProperty(
          'initiallyExpanded',
          value: initiallyExpanded,
          ifTrue: 'initiallyExpanded',
          defaultValue: false,
        ),
      )
      ..add(DiagnosticsProperty<bool>('expanded', expanded, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<bool>>.has(
          'onExpansionChanged',
          onExpansionChanged,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      );
  }
}

class _ComicDisclosureState extends State<ComicDisclosure> {
  late bool _expanded = widget.initiallyExpanded;
  bool get _open => widget.expanded ?? _expanded;
  @override
  Widget build(BuildContext context) {
    final duration = ComicMotion.of(context).state;
    final t = ComicTheme.of(context);
    final look = comicStyleOf([
      widget.style,
      t.components.disclosureStyle,
    ], const {});
    final content = _open
        ? Padding(
            padding: const EdgeInsets.only(bottom: ComicSpace.near),
            child: widget.child,
          )
        : const SizedBox.shrink();
    return comicSized(
      look,
      ComicRuled(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ComicPressable(
              look: look,
              focusNode: widget.focusNode,
              autofocus: widget.autofocus,
              semanticLabel: comicWordsOf(widget.title),
              expanded: _open,
              onPressed: () {
                final next = !_open;
                if (widget.expanded == null) setState(() => _expanded = next);
                widget.onExpansionChanged?.call(next);
              },
              child: Padding(
                padding:
                    look.padding(Directionality.of(context)) ??
                    const EdgeInsets.symmetric(vertical: ComicSpace.near),
                child: Row(
                  children: [
                    Expanded(
                      child: comicText(
                        widget.title,
                        comicWordsStyle(t.type.title, look),
                      ),
                    ),
                    const SizedBox(width: ComicSpace.close),
                    ComicGlyph(_open ? RawGlyph.collapse : RawGlyph.expand),
                  ],
                ),
              ),
            ),
            if (duration == Duration.zero)
              content
            else
              AnimatedSize(
                duration: duration,
                alignment: AlignmentDirectional.topStart,
                child: content,
              ),
          ],
        ),
      ),
    );
  }
}

/// A table that becomes labelled ledger rows below 600 logical pixels.
///
/// ```dart
/// ComicTable(columns: [Text('Issue'), Text('Pages')], rows: [[Text('Twelve'), Text('24')], [Text('Thirteen'), Text('32')]])
/// ```
class ComicTable extends StatelessWidget {
  /// Creates a table; each row must have one value per column.
  const ComicTable({
    super.key,
    this.style,
    required this.columns,
    required this.rows,
  });

  /// This table's style, over [ComicComponentThemes.tableStyle]: foreground and textStyle (the cells), edge or side (the rules), padding (each cell).
  ///
  /// Reads only `foreground`, `edge`, `side`, `padding` and `textStyle`.
  final ComicStyle? style;

  /// Column labels in reading order.
  final List<Widget> columns;

  /// Cell values in row order.
  final List<List<Widget>> rows;
  @override
  Widget build(BuildContext context) {
    assert(columns.isNotEmpty);
    assert(rows.every((row) => row.length == columns.length));
    final t = ComicTheme.of(context);
    final look = comicStyleOf([style, t.components.tableStyle], const {});
    final cellPad =
        look.padding(Directionality.of(context)) ??
        const EdgeInsets.all(ComicSpace.near);
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 600) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < rows.length; i++)
                Padding(
                  padding: EdgeInsets.only(top: i == 0 ? 0 : ComicSpace.near),
                  child: ComicPanel(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var j = 0; j < columns.length; j++)
                          ComicKvRow(columns[j], rows[i][j], isFirst: j == 0),
                      ],
                    ),
                  ),
                ),
            ],
          );
        }
        return Table(
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          border: TableBorder(
            horizontalInside:
                look.side ??
                BorderSide(
                  color: look.sideColor ?? t.colors.divider,
                  width: t.rule(2),
                ),
          ),
          children: [
            TableRow(
              children: [
                for (final column in columns)
                  Padding(
                    padding: cellPad,
                    child: Semantics(
                      header: true,
                      child: comicText(
                        column,
                        comicWordsStyle(t.type.title, look),
                      ),
                    ),
                  ),
              ],
            ),
            for (final row in rows)
              TableRow(
                children: [
                  for (final cell in row)
                    Padding(
                      padding: cellPad,
                      child: comicText(
                        cell,
                        comicWordsStyle(t.type.body, look),
                      ),
                    ),
                ],
              ),
          ],
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(IterableProperty<Widget>('columns', columns))
      ..add(IterableProperty<List<Widget>>('rows', rows));
  }
}
