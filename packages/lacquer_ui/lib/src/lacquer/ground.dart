/// [LacquerGroundScope]: what the parts under it stand on, so a part inside
/// a frame steps its own ornament down.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'merge.dart';
import 'theme.dart';

/// What a part stands on ([LacquerGroundScope]).
enum LacquerGround {
  /// The page's lacquer. The default.
  page,

  /// Inside a frame: a card, a dialog, a sheet. The frame is the ornament
  /// there, so a part inside steps its own down.
  framed,
}

/// Says what the parts under it stand on. Inside a frame a button keeps its
/// border and filet and leaves the corner hardware to the frame, and a card
/// takes one string for its frame. [LacquerCard], the dialog and the sheet set it; an
/// app that draws a frame of its own wraps its content in one. With none
/// above a part, the part is on the page. Read it with [maybeOf] or [of]; a
/// part chooses whether to step down ([LacquerMerge], [LacquerMergeScope],
/// [LacquerThemeData.merges]).
///
/// ```dart
/// LacquerGroundScope(ground: LacquerGround.framed, child: LacquerButton(onPressed: save, child: const Text('Save')))
/// ```
class LacquerGroundScope extends InheritedWidget {
  /// Puts [child] on [ground].
  const LacquerGroundScope({
    super.key,
    required this.ground,
    required super.child,
  });

  /// What the parts below stand on.
  final LacquerGround ground;

  /// The scope round [context], or null with none above: the part is on the
  /// page.
  ///
  /// ```dart
  /// final framed = LacquerGroundScope.maybeOf(context)?.ground == LacquerGround.framed;
  /// ```
  static LacquerGroundScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LacquerGroundScope>();

  /// The ground [context] stands on: [LacquerGround.page] with no scope
  /// above.
  static LacquerGround of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<LacquerGroundScope>()
          ?.ground ??
      LacquerGround.page;

  /// [trim] as a part on [context]'s ground wears it: whole on the page,
  /// its filet alone inside a frame.
  static LacquerTrim trimOf(BuildContext context, LacquerTrim trim) =>
      of(context) == LacquerGround.framed
      ? LacquerTrim(
          filet: trim.filet,
          equerres: false,
          pins: false,
          ticks: false,
          inset: trim.inset,
        )
      : trim;

  @override
  bool updateShouldNotify(LacquerGroundScope oldWidget) =>
      oldWidget.ground != ground;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<LacquerGround>('ground', ground));
  }
}
