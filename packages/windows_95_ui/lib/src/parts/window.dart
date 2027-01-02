import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'defaults.dart';
import 'title_bar.dart';

/// A window with a title bar, filling the space it gets.
///
/// Use it for an app or a part of one that stands on the desktop. For a question
/// or a form that the user has to close first, use a [Win95Dialog].
///
/// Put several in a [Stack], each at the place that your app keeps for it. The
/// user drags one by its title bar and changes its size at its edges and corners;
/// only an outline moves until they let go:
///
/// ```dart
/// Stack(
///   children: [
///     Positioned.fromRect(
///       rect: place,
///       child: Win95Window(
///         title: const Text('Notes'),
///         place: place,
///         onPlaceChanged: (now) => setState(() => place = now),
///         child: const NoteList(),
///       ),
///     ),
///   ],
/// )
/// ```
///
/// ```dart
/// Win95Window(
///   title: const Text('Notes'),
///   buttons: [Win95TitleButton.close(onPressed: close)],
///   menuBar: Win95MenuBar(menus: menus),
///   statusBar: const Win95StatusBar(panes: [Win95StatusPane(Text('3 notes'))]),
///   child: const NoteList(),
/// )
/// ```
///
/// {@category Windows}
class Win95Window extends StatelessWidget {
  /// A window with [title] round [child].
  const Win95Window({
    super.key,
    required this.title,
    this.icon,
    this.buttons = const [],
    this.isActive,
    this.place,
    this.onPlaceChanged,
    this.isResizable = true,
    this.minSize = const Size(160, 120),
    this.menuBar,
    this.toolbar,
    this.statusBar,
    this.style,
    required this.child,
  }) : assert(
         onPlaceChanged == null || place != null,
         'A window that can be moved needs its place.',
       );

  /// The title, usually a [Text].
  final Widget title;

  /// A picture before the title, 16 pixels large.
  final Widget? icon;

  /// The buttons at the end of the title bar, in the order minimize, maximize,
  /// close. A double click on the title bar presses the one that maximizes or
  /// restores.
  final List<Win95TitleButton> buttons;

  /// Whether the user works in it. Its title bar is grey otherwise. Null asks the
  /// route: it isn't active under a dialog.
  final bool? isActive;

  /// Where it is, the same as in the [Positioned] round it.
  final Rect? place;

  /// Called with the new place when the user has dragged it by its title bar, or by
  /// an edge or a corner to change its size; null when it stays where it is, as
  /// while it is maximized.
  final ValueChanged<Rect>? onPlaceChanged;

  /// Whether the user can change its size, and not only move it.
  final bool isResizable;

  /// The smallest size that the user can give it, in pixels as large as those of
  /// the letters (see [Win95Grid]).
  final Size minSize;

  /// The menus, usually a [Win95MenuBar].
  final Widget? menuBar;

  /// The commands below the menus, usually a [Win95Toolbar].
  final Widget? toolbar;

  /// The line at the bottom, usually a [Win95StatusBar].
  final Widget? statusBar;

  /// Its style, over [Win95ThemeData.windowStyle].
  ///
  /// Uses only `backgroundColor` and, for the title, `textStyle`.
  final Win95Style? style;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) => MetaData(
    // A press on it never reaches a window behind it.
    behavior: HitTestBehavior.opaque,
    child: Win95Frame(
      title: title,
      icon: icon,
      buttons: buttons,
      isActive: isActive ?? ModalRoute.isCurrentOf(context) ?? true,
      border: 4,
      layers: [style, Win95Theme.of(context).windowStyle],
      place: place,
      onPlaceChanged: onPlaceChanged,
      isResizable: isResizable,
      minSize: minSize,
      child: Win95Defaults(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (menuBar != null) win95Padding(context, menuBar!, bottom: 1),
            ?toolbar,
            Expanded(child: ClipRect(child: child)),
            if (statusBar != null) win95Padding(context, statusBar!, top: 2),
          ],
        ),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        FlagProperty(
          'isActive',
          value: isActive,
          ifTrue: 'active',
          ifFalse: 'inactive',
        ),
      )
      ..add(DiagnosticsProperty<Rect>('place', place, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<Rect>>.has(
          'onPlaceChanged',
          onPlaceChanged,
        ),
      )
      ..add(
        FlagProperty(
          'isResizable',
          value: isResizable,
          ifFalse: 'not resizable',
        ),
      )
      ..add(
        DiagnosticsProperty<Size>(
          'minSize',
          minSize,
          defaultValue: const Size(160, 120),
        ),
      )
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
