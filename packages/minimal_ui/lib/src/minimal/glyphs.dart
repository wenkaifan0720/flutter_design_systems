/// Minimal's icons by role, which an app can replace in its theme.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'theme.dart';

/// Minimal's icon sets.
///
/// ```dart
/// MinimalThemeData.standard().copyWith(glyphs: MinimalGlyphs.lucide.merge(RawGlyphs({RawGlyph.close: (context) => const Text('×')})))
/// ```
abstract final class MinimalGlyphs {
  /// Turns an image left, in a `MinimalImageCropper`.
  static const RawGlyph turnLeft = RawGlyph('minimal.turnLeft');

  /// Mirrors an image left to right, in a `MinimalImageCropper`.
  static const RawGlyph mirror = RawGlyph('minimal.mirror');

  /// Plays, in the controls of a player. So are the ones that follow.
  static const RawGlyph play = RawGlyph('minimal.play');

  /// Pauses.
  static const RawGlyph pause = RawGlyph('minimal.pause');

  /// Plays from the beginning, once it has ended.
  static const RawGlyph playAgain = RawGlyph('minimal.playAgain');

  /// Goes some seconds back. Their number stands in the middle of it.
  static const RawGlyph skipBack = RawGlyph('minimal.skipBack');

  /// Goes some seconds on. Their number stands in the middle of it.
  static const RawGlyph skipForward = RawGlyph('minimal.skipForward');

  /// The one before, such as a song.
  static const RawGlyph previous = RawGlyph('minimal.previous');

  /// The next one, such as a song.
  static const RawGlyph next = RawGlyph('minimal.next');

  /// The sound is on.
  static const RawGlyph sound = RawGlyph('minimal.sound');

  /// The sound is off.
  static const RawGlyph muted = RawGlyph('minimal.muted');

  /// How fast it plays.
  static const RawGlyph speed = RawGlyph('minimal.speed');

  /// Subtitles.
  static const RawGlyph subtitles = RawGlyph('minimal.subtitles');

  /// Chapters.
  static const RawGlyph chapters = RawGlyph('minimal.chapters');

  /// Fills the window.
  static const RawGlyph fullScreen = RawGlyph('minimal.fullScreen');

  /// Goes back from the whole window.
  static const RawGlyph exitFullScreen = RawGlyph('minimal.exitFullScreen');

  /// Lucide's icons, the default.
  static const RawGlyphs lucide = RawGlyphs({
    RawGlyph.back: _back,
    RawGlyph.forward: _forward,
    RawGlyph.close: _close,
    RawGlyph.menu: _menu,
    RawGlyph.more: _more,
    RawGlyph.expand: _expand,
    RawGlyph.collapse: _collapse,
    RawGlyph.dropdown: _dropdown,
    RawGlyph.chevronStart: _chevronStart,
    RawGlyph.chevronEnd: _chevronEnd,
    RawGlyph.check: _check,
    RawGlyph.indeterminate: _indeterminate,
    RawGlyph.search: _search,
    RawGlyph.clear: _clear,
    RawGlyph.calendar: _calendar,
    RawGlyph.clock: _clock,
    RawGlyph.reveal: _reveal,
    RawGlyph.conceal: _conceal,
    RawGlyph.sortAscending: _sortAscending,
    RawGlyph.sortDescending: _sortDescending,
    RawGlyph.sortable: _sortable,
    RawGlyph.dragHandle: _dragHandle,
    RawGlyph.add: _add,
    RawGlyph.remove: _remove,
    RawGlyph.upload: _upload,
    RawGlyph.busy: _busy,
    RawGlyph.info: _info,
    RawGlyph.success: _success,
    RawGlyph.warning: _warning,
    RawGlyph.error: _error,
    turnLeft: _turnLeft,
    mirror: _mirror,
    play: _play,
    pause: _pause,
    playAgain: _playAgain,
    skipBack: _skipBack,
    skipForward: _skipForward,
    previous: _previous,
    next: _next,
    sound: _sound,
    muted: _muted,
    speed: _speed,
    subtitles: _subtitles,
    chapters: _chapters,
    fullScreen: _fullScreen,
    exitFullScreen: _exitFullScreen,
  });
}

Widget _back(BuildContext context) => _lucide(context, LucideIcons.chevronLeft);
Widget _forward(BuildContext context) =>
    _lucide(context, LucideIcons.chevronRight);
Widget _close(BuildContext context) => _lucide(context, LucideIcons.x);
Widget _menu(BuildContext context) => _lucide(context, LucideIcons.menu);
Widget _more(BuildContext context) => _lucide(context, LucideIcons.ellipsis);
Widget _expand(BuildContext context) =>
    _lucide(context, LucideIcons.chevronDown);
Widget _collapse(BuildContext context) =>
    _lucide(context, LucideIcons.chevronUp);
Widget _dropdown(BuildContext context) =>
    _lucide(context, LucideIcons.chevronsUpDown);
Widget _chevronStart(BuildContext context) =>
    _lucide(context, LucideIcons.chevronLeft);
Widget _chevronEnd(BuildContext context) =>
    _lucide(context, LucideIcons.chevronRight);
Widget _check(BuildContext context) => _lucide(context, LucideIcons.check);
Widget _indeterminate(BuildContext context) =>
    _lucide(context, LucideIcons.minus);
Widget _search(BuildContext context) => _lucide(context, LucideIcons.search);
Widget _clear(BuildContext context) => _lucide(context, LucideIcons.circleX);
Widget _calendar(BuildContext context) =>
    _lucide(context, LucideIcons.calendar);
Widget _clock(BuildContext context) => _lucide(context, LucideIcons.clock);
Widget _reveal(BuildContext context) => _lucide(context, LucideIcons.eye);
Widget _conceal(BuildContext context) => _lucide(context, LucideIcons.eyeOff);
Widget _sortAscending(BuildContext context) =>
    _lucide(context, LucideIcons.arrowUp);
Widget _sortDescending(BuildContext context) =>
    _lucide(context, LucideIcons.arrowDown);
Widget _sortable(BuildContext context) =>
    _lucide(context, LucideIcons.arrowUpDown);
Widget _dragHandle(BuildContext context) =>
    _lucide(context, LucideIcons.gripVertical);
Widget _add(BuildContext context) => _lucide(context, LucideIcons.plus);
Widget _remove(BuildContext context) => _lucide(context, LucideIcons.minus);
Widget _upload(BuildContext context) => _lucide(context, LucideIcons.upload);
Widget _busy(BuildContext context) =>
    _lucide(context, LucideIcons.loaderCircle);
Widget _info(BuildContext context) => _lucide(context, LucideIcons.info);
Widget _success(BuildContext context) =>
    _lucide(context, LucideIcons.circleCheck);
Widget _warning(BuildContext context) =>
    _lucide(context, LucideIcons.triangleAlert);
Widget _error(BuildContext context) =>
    _lucide(context, LucideIcons.circleAlert);

Widget _turnLeft(BuildContext context) =>
    _lucide(context, LucideIcons.rotateCcwSquare);
Widget _mirror(BuildContext context) =>
    _lucide(context, LucideIcons.flipVertical2);
Widget _play(BuildContext context) => _lucide(context, LucideIcons.play);
Widget _pause(BuildContext context) => _lucide(context, LucideIcons.pause);
Widget _playAgain(BuildContext context) =>
    _lucide(context, LucideIcons.rotateCcw);
Widget _skipBack(BuildContext context) =>
    _lucide(context, LucideIcons.rotateCcw);
Widget _skipForward(BuildContext context) =>
    _lucide(context, LucideIcons.rotateCw);
Widget _previous(BuildContext context) =>
    _lucide(context, LucideIcons.skipBack);
Widget _next(BuildContext context) => _lucide(context, LucideIcons.skipForward);
Widget _sound(BuildContext context) => _lucide(context, LucideIcons.volume2);
Widget _muted(BuildContext context) => _lucide(context, LucideIcons.volumeX);
Widget _speed(BuildContext context) => _lucide(context, LucideIcons.gauge);
Widget _subtitles(BuildContext context) =>
    _lucide(context, LucideIcons.captions);
Widget _chapters(BuildContext context) => _lucide(context, LucideIcons.list);
Widget _fullScreen(BuildContext context) =>
    _lucide(context, LucideIcons.maximize);
Widget _exitFullScreen(BuildContext context) =>
    _lucide(context, LucideIcons.minimize);

// A Lucide glyph in the ambient icon size and ink, drawn as MinimalIcon
// draws it: on the cut nearest the theme's stroke.
Widget _lucide(BuildContext context, IconData icon) {
  final ambient = IconTheme.of(context);
  return MinimalIcon(
    icon,
    size: ambient.size ?? MinimalIconSize.i18,
    color: ambient.color,
  );
}

/// An icon from the theme by its [role], such as close or search. It follows
/// the icons your app sets in [MinimalThemeData.glyphs]; a role that is missing
/// there comes from [MinimalGlyphs.lucide].
///
/// ```dart
/// const MinimalGlyph(RawGlyph.close, size: 16)
/// ```
class MinimalGlyph extends StatelessWidget {
  /// The theme's icon for [role].
  const MinimalGlyph(
    this.role, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
  });

  /// What the icon stands for.
  final RawGlyph role;

  /// Its size; [MinimalIconSize.i18] when null.
  final double? size;

  /// Its colour; [MinimalThemeData.mutedForeground] when null.
  final Color? color;

  /// The name for a screen reader; null for an icon beside text that says the
  /// same.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final set = t.glyphs.has(role) ? t.glyphs : MinimalGlyphs.lucide;
    final glyph = IconTheme.merge(
      data: IconThemeData(
        size: size ?? MinimalIconSize.i18,
        color: color ?? t.mutedForeground,
      ),
      child: set.build(context, role),
    );
    return semanticLabel == null
        ? glyph
        : Semantics(label: semanticLabel, child: glyph);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawGlyph>('role', role))
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}
