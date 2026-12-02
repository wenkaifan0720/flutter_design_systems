/// Terminal's glyphs by role: the characters its parts draw for a check, a
/// cross, a chevron, a disclosure's state, a step, a sort. Strings, set in
/// the grid's cells as any words are; [TermGlyphs.raw] gives them to a
/// ui_core part as [RawGlyphs].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The characters Terminal's parts draw by role, on [TermThemeData.glyphs].
///
/// Each is a string set in the grid's cells: one cell for each of
/// Terminal's own, more for a wider one (a part's cell box grows with it).
/// Roles that point along the line are given as they read left to right;
/// a part picks the other of the pair right to left ([chevronStart] and
/// [chevronEnd], [back] and [forward], [collapsed] and [collapsedRtl]).
///
/// ```dart
/// TermThemeData.dark().copyWith(
///   glyphs: const TermGlyphs(check: 'v', cross: 'x', chevronEnd: '>'),
/// )
/// ```
@immutable
class TermGlyphs with Diagnosticable {
  /// Terminal's glyphs, each role replaceable.
  const TermGlyphs({
    this.check = '✓',
    this.checkbox = 'x',
    this.checkboxMixed = '-',
    this.cross = '✗',
    this.close = '×',
    this.more = '…',
    this.dropdown = '▾',
    this.expanded = '▾',
    this.collapsed = '▸',
    this.collapsedRtl = '◂',
    this.chevronStart = '‹',
    this.chevronEnd = '›',
    this.back = '←',
    this.forward = '→',
    this.up = '↑',
    this.down = '↓',
    this.sortAscending = '↑',
    this.sortDescending = '↓',
    this.filled = '●',
    this.hollow = '○',
    this.dot = '·',
    this.info = 'i',
    this.warning = '!',
  });

  /// Terminal's own.
  static const TermGlyphs standard = TermGlyphs();

  /// Done, chosen, healthy: a chosen chip, a done step, a success.
  final String check;

  /// A checkbox's mark, on: `[x]`, a table row's too.
  final String checkbox;

  /// A checkbox's mark neither on nor off: `[-]`, a table's header when some
  /// rows are chosen.
  final String checkboxMixed;

  /// Failed, wrong: a field's error, a failed step, a danger mark.
  final String cross;

  /// Dismiss: a chip's remove.
  final String close;

  /// Pages left out between two shown, a cut that goes on.
  final String more;

  /// A select's, a split button's and a picker's opener.
  final String dropdown;

  /// A disclosure or a tree row open: pointing down at what it shows.
  final String expanded;

  /// A disclosure or a tree row closed, left to right: pointing along the
  /// line.
  final String collapsed;

  /// [collapsed] right to left.
  final String collapsedRtl;

  /// A previous page or month: a chevron to the start, as it reads left to
  /// right.
  final String chevronStart;

  /// A next page or month, a submenu, the palette's current command: a
  /// chevron to the end, as it reads left to right.
  final String chevronEnd;

  /// A top bar's back, as it reads left to right.
  final String back;

  /// [back]'s mirror: an arrow to the end.
  final String forward;

  /// More above, a pull let go to refresh.
  final String up;

  /// More below, a pull to refresh.
  final String down;

  /// A column sorted up.
  final String sortAscending;

  /// A column sorted down.
  final String sortDescending;

  /// The current step, the current page's dot, a chart legend's mark.
  final String filled;

  /// A step not reached yet.
  final String hollow;

  /// Another page's dot, a neutral note.
  final String dot;

  /// An informing note.
  final String info;

  /// A warning.
  final String warning;

  /// These glyphs with the given roles replaced.
  TermGlyphs copyWith({
    String? check,
    String? checkbox,
    String? checkboxMixed,
    String? cross,
    String? close,
    String? more,
    String? dropdown,
    String? expanded,
    String? collapsed,
    String? collapsedRtl,
    String? chevronStart,
    String? chevronEnd,
    String? back,
    String? forward,
    String? up,
    String? down,
    String? sortAscending,
    String? sortDescending,
    String? filled,
    String? hollow,
    String? dot,
    String? info,
    String? warning,
  }) => TermGlyphs(
    check: check ?? this.check,
    checkbox: checkbox ?? this.checkbox,
    checkboxMixed: checkboxMixed ?? this.checkboxMixed,
    cross: cross ?? this.cross,
    close: close ?? this.close,
    more: more ?? this.more,
    dropdown: dropdown ?? this.dropdown,
    expanded: expanded ?? this.expanded,
    collapsed: collapsed ?? this.collapsed,
    collapsedRtl: collapsedRtl ?? this.collapsedRtl,
    chevronStart: chevronStart ?? this.chevronStart,
    chevronEnd: chevronEnd ?? this.chevronEnd,
    back: back ?? this.back,
    forward: forward ?? this.forward,
    up: up ?? this.up,
    down: down ?? this.down,
    sortAscending: sortAscending ?? this.sortAscending,
    sortDescending: sortDescending ?? this.sortDescending,
    filled: filled ?? this.filled,
    hollow: hollow ?? this.hollow,
    dot: dot ?? this.dot,
    info: info ?? this.info,
    warning: warning ?? this.warning,
  );

  /// These glyphs as ui_core's [RawGlyphs], for a ui_core part in the look:
  /// each role's characters at the icon size, in [style].
  RawGlyphs raw({TextStyle? style}) => RawGlyphs.text({
    RawGlyph.back: back,
    RawGlyph.forward: forward,
    RawGlyph.close: close,
    RawGlyph.more: more,
    RawGlyph.expand: expanded,
    RawGlyph.dropdown: dropdown,
    RawGlyph.chevronStart: chevronStart,
    RawGlyph.chevronEnd: chevronEnd,
    RawGlyph.check: check,
    RawGlyph.sortAscending: sortAscending,
    RawGlyph.sortDescending: sortDescending,
    RawGlyph.info: info,
    RawGlyph.success: check,
    RawGlyph.warning: warning,
    RawGlyph.error: cross,
  }, style: style);

  List<String> get _all => [
    check,
    checkbox,
    checkboxMixed,
    cross,
    close,
    more,
    dropdown,
    expanded,
    collapsed,
    collapsedRtl,
    chevronStart,
    chevronEnd,
    back,
    forward,
    up,
    down,
    sortAscending,
    sortDescending,
    filled,
    hollow,
    dot,
    info,
    warning,
  ];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TermGlyphs && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    const d = standard;
    properties
      ..add(StringProperty('check', check, defaultValue: d.check))
      ..add(StringProperty('checkbox', checkbox, defaultValue: d.checkbox))
      ..add(
        StringProperty(
          'checkboxMixed',
          checkboxMixed,
          defaultValue: d.checkboxMixed,
        ),
      )
      ..add(StringProperty('cross', cross, defaultValue: d.cross))
      ..add(StringProperty('close', close, defaultValue: d.close))
      ..add(StringProperty('more', more, defaultValue: d.more))
      ..add(StringProperty('dropdown', dropdown, defaultValue: d.dropdown))
      ..add(StringProperty('expanded', expanded, defaultValue: d.expanded))
      ..add(StringProperty('collapsed', collapsed, defaultValue: d.collapsed))
      ..add(
        StringProperty(
          'collapsedRtl',
          collapsedRtl,
          defaultValue: d.collapsedRtl,
        ),
      )
      ..add(
        StringProperty(
          'chevronStart',
          chevronStart,
          defaultValue: d.chevronStart,
        ),
      )
      ..add(
        StringProperty('chevronEnd', chevronEnd, defaultValue: d.chevronEnd),
      )
      ..add(StringProperty('back', back, defaultValue: d.back))
      ..add(StringProperty('forward', forward, defaultValue: d.forward))
      ..add(StringProperty('up', up, defaultValue: d.up))
      ..add(StringProperty('down', down, defaultValue: d.down))
      ..add(
        StringProperty(
          'sortAscending',
          sortAscending,
          defaultValue: d.sortAscending,
        ),
      )
      ..add(
        StringProperty(
          'sortDescending',
          sortDescending,
          defaultValue: d.sortDescending,
        ),
      )
      ..add(StringProperty('filled', filled, defaultValue: d.filled))
      ..add(StringProperty('hollow', hollow, defaultValue: d.hollow))
      ..add(StringProperty('dot', dot, defaultValue: d.dot))
      ..add(StringProperty('info', info, defaultValue: d.info))
      ..add(StringProperty('warning', warning, defaultValue: d.warning));
  }
}
