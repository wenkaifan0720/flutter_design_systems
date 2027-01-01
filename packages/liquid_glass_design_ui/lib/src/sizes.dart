import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';

import 'hover.dart' show presentsAsDesktop;

/// How large the parts below it are: as a phone and an iPad have them, for a finger, or as a Mac has them, for a pointer.
///
/// Every part goes by it, its words too. Without one they go by the device the app presents: a Mac's sizes on macOS, Windows and Linux and
/// in a browser there, the larger ones elsewhere. Put one over an app, or over a part of one, to choose. With a Mac's sizes a menu that a
/// pointer or a key opens is a Mac's too, its rows 24 high. What a pointer marks elsewhere stays with the device.
///
/// ```dart
/// GlassSizes.touch(child: GlassApp(home: const Inbox()))
/// ```
class GlassSizes extends InheritedWidget {
  /// A phone's and an iPad's sizes for [child].
  const GlassSizes.touch({super.key, required super.child}) : _desktop = false;

  /// A Mac's sizes for [child].
  const GlassSizes.desktop({super.key, required super.child}) : _desktop = true;

  final bool _desktop;

  /// Whether the parts at [context] have a Mac's sizes.
  static bool isDesktopOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GlassSizes>()?._desktop ??
      presentsAsDesktop(context);

  @override
  bool updateShouldNotify(GlassSizes old) => old._desktop != _desktop;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      FlagProperty(
        'sizes',
        value: _desktop,
        ifTrue: 'desktop',
        ifFalse: 'touch',
      ),
    );
  }
}

/// Whether a pointer of [kind] is a mouse or a trackpad, not a finger or a pen.
bool isMouse(PointerDeviceKind kind) =>
    kind == PointerDeviceKind.mouse || kind == PointerDeviceKind.trackpad;

/// The height of a line of a Mac's 13 points, for its size: 16 points, and .13 that no line gets, as Flutter makes a line a whole number of
/// points high. They keep the letters of Roboto, which a browser shows, where Apple's stand in theirs: with 16 they were drawn a point higher.
const macLineHeight = 16.13 / 13;

/// The height of a line of [Sizes.words], for its size: 19 points for 15 and 17 for a Mac's 13. At 1.3 the 19.5 for 15 became 20.
const wordsLineHeight = 1.29;

/// The numbers the parts take from [GlassSizes]. `doc/provenance.md` says where each comes from.
class Sizes {
  const Sizes._({
    required this.body,
    required this.words,
    required this.second,
    required this.note,
    required this.key,
    required this.check,
    required this.checkRoom,
    required this.field,
    required this.row,
    required this.rowTwo,
    required this.inset,
    required this.corner,
    required this.segments,
    required this.track,
    required this.stepper,
  });

  /// Words of 17 on a phone (a row's), of 15 in a part of its own (a message, a file, a moment), of 15 under a title, and of 13 in a note.
  final double body, words, second, note;

  /// How large a round button is.
  final double key;

  /// How large a sign drawn for a phone's button is on one of these.
  double get sign => key / 44;

  /// How wide a check circle is, and the least room a finger or a pointer has for it.
  final double check, checkRoom;

  /// How high a capsule to type in is.
  final double field;

  /// How high a row of a list is at the least, with one line and with a second one, how far its words are from the card's edge, and the
  /// radius of the card's corners.
  final double row, rowTwo, inset, corner;

  /// How high the trough of a segmented control is.
  final double segments;

  /// How large a switch and a slider are drawn, against a phone's.
  final ({double toggle, double slider}) track;

  /// How large a stepper is.
  final Size stepper;

  /// A phone's and an iPad's.
  static const touch = Sizes._(
    body: 17,
    words: 15,
    second: 15,
    note: 13,
    key: 44,
    check: 22,
    checkRoom: 44,
    field: 48,
    row: 52,
    rowTwo: 52,
    inset: 20,
    corner: 26,
    segments: 32,
    track: (toggle: 1, slider: 1),
    stepper: Size(93, 32),
  );

  /// A Mac's: its text styles Body and Subheadline, its extra large controls.
  static const desktop = Sizes._(
    body: 13,
    words: 13,
    second: 11,
    note: 11,
    key: 36,
    check: 17,
    checkRoom: 24,
    field: 28,
    row: 32,
    rowTwo: 40,
    inset: 12,
    corner: 12,
    segments: 28,
    track: (toggle: 24 / 28, slider: 20 / 28),
    stepper: Size(70, 24),
  );

  /// A Mac's on a list's card ([FormRows]): those of a grouped form, whose rows are higher and whose switch is smaller than on a page.
  static const form = Sizes._(
    body: 13,
    words: 13,
    second: 11,
    note: 11,
    key: 36,
    check: 17,
    checkRoom: 24,
    field: 28,
    row: 38,
    rowTwo: 40,
    inset: 12,
    corner: 12,
    segments: 28,
    track: (toggle: 16 / 28, slider: 20 / 28),
    stepper: Size(70, 24),
  );

  /// Those at [context].
  static Sizes of(BuildContext context) => !GlassSizes.isDesktopOf(context)
      ? touch
      : FormRows.of(context)
      ? form
      : desktop;
}

/// Round the rows of a list's card, which on a Mac are a form's; and round what lies on such a card but is no form, as a table is.
class FormRows extends InheritedWidget {
  /// Marks [child] as a form's rows, or as none.
  const FormRows({super.key, this.form = true, required super.child});

  /// Whether they are a form's.
  final bool form;

  /// Whether [context] is in a form's rows.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FormRows>()?.form ?? false;

  @override
  bool updateShouldNotify(FormRows old) => old.form != form;
}
