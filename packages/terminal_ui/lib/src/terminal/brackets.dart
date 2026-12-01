/// The brackets a control stands in: [TermBrackets], one pair, and [TermBracketSet], the pair for each kind of
/// control.
library;

import 'package:flutter/foundation.dart';

enum _Kind { square, round, angle, none, glyphs }

/// One pair of brackets, drawn in the first and the last cell of a control: `[ ]`, `( )`, `< >`, none, or
/// characters of the app's own. Painted on the grid, so a bracket's stem doubles as focus comes.
///
/// ```dart
/// const curly = TermBrackets.glyphs('{', '}');
/// ```
@immutable
class TermBrackets with Diagnosticable {
  const TermBrackets._(this._kind) : open = null, close = null;

  /// [open] set in the first cell and [close] in the last, in the control's words' face.
  const TermBrackets.glyphs(String this.open, String this.close)
    : _kind = _Kind.glyphs;

  /// `[ ]`: a button's and a checkbox's.
  static const square = TermBrackets._(_Kind.square);

  /// `( )`: a radio's and a chip's.
  static const round = TermBrackets._(_Kind.round);

  /// `< >`.
  static const angle = TermBrackets._(_Kind.angle);

  /// None: the cells stay, empty, so the words keep their column.
  static const none = TermBrackets._(_Kind.none);

  final _Kind _kind;

  /// The character set in the first cell, for a pair of [TermBrackets.glyphs]; null for a painted pair.
  final String? open;

  /// The character set in the last cell, for a pair of [TermBrackets.glyphs]; null for a painted pair.
  final String? close;

  /// Whether this is `[ ]`.
  bool get isSquare => _kind == _Kind.square;

  /// Whether this is `( )`.
  bool get isRound => _kind == _Kind.round;

  /// Whether this is `< >`.
  bool get isAngle => _kind == _Kind.angle;

  /// Whether no bracket is drawn.
  bool get isNone => _kind == _Kind.none;

  @override
  bool operator ==(Object other) =>
      other is TermBrackets &&
      other._kind == _kind &&
      other.open == open &&
      other.close == close;

  @override
  int get hashCode => Object.hash(_kind, open, close);

  @override
  String toStringShort() => switch (_kind) {
    _Kind.square => 'TermBrackets.square',
    _Kind.round => 'TermBrackets.round',
    _Kind.angle => 'TermBrackets.angle',
    _Kind.none => 'TermBrackets.none',
    _Kind.glyphs => 'TermBrackets.glyphs($open, $close)',
  };
}

/// The brackets of each kind of control: what [TermThemeData.brackets] carries.
///
/// ```dart
/// final theme = TermThemeData.dark(
///   brackets: const TermBracketSet(button: TermBrackets.angle, chip: TermBrackets.none),
/// );
/// ```
@immutable
class TermBracketSet with Diagnosticable {
  /// Terminal's own, with the given kinds replaced.
  const TermBracketSet({
    this.button = TermBrackets.square,
    this.checkbox = TermBrackets.square,
    this.radio = TermBrackets.round,
    this.chip = TermBrackets.round,
    this.toggle = TermBrackets.square,
    this.cell = TermBrackets.square,
  });

  /// Terminal's own: `[ ]` for buttons, checkboxes, switches and cells, `( )` for radios and chips.
  static const standard = TermBracketSet();

  /// A button's, an icon button's, a split button's and a toggle group's.
  final TermBrackets button;

  /// A checkbox's.
  final TermBrackets checkbox;

  /// A radio's.
  final TermBrackets radio;

  /// A chip's.
  final TermBrackets chip;

  /// A switch's.
  final TermBrackets toggle;

  /// The cells a control marks within it: a code field's characters, a calendar's days, a field's and a menu's ends.
  final TermBrackets cell;

  /// A copy with the given kinds replaced.
  TermBracketSet copyWith({
    TermBrackets? button,
    TermBrackets? checkbox,
    TermBrackets? radio,
    TermBrackets? chip,
    TermBrackets? toggle,
    TermBrackets? cell,
  }) => TermBracketSet(
    button: button ?? this.button,
    checkbox: checkbox ?? this.checkbox,
    radio: radio ?? this.radio,
    chip: chip ?? this.chip,
    toggle: toggle ?? this.toggle,
    cell: cell ?? this.cell,
  );

  @override
  bool operator ==(Object other) =>
      other is TermBracketSet &&
      other.button == button &&
      other.checkbox == checkbox &&
      other.radio == radio &&
      other.chip == chip &&
      other.toggle == toggle &&
      other.cell == cell;

  @override
  int get hashCode => Object.hash(button, checkbox, radio, chip, toggle, cell);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    for (final (name, value) in [
      ('button', button),
      ('checkbox', checkbox),
      ('radio', radio),
      ('chip', chip),
      ('toggle', toggle),
      ('cell', cell),
    ]) {
      properties.add(DiagnosticsProperty<TermBrackets>(name, value));
    }
  }
}
