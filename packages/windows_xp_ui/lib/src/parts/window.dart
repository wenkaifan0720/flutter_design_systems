import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'defaults.dart';
import 'title_bar.dart';

/// A window with a title bar, filling the space it gets.
///
/// Use it for an app or a part of one that stands on the desktop. For a question
/// or a form that the user has to close first, use a [WinXpDialog].
///
/// ```dart
/// WinXpWindow(
///   title: const Text('Notes'),
///   buttons: [WinXpTitleButton.close(onPressed: close)],
///   menuBar: WinXpMenuBar(menus: menus),
///   statusBar: const WinXpStatusBar(panes: [WinXpStatusPane(Text('3 notes'))]),
///   child: const NoteList(),
/// )
/// ```
///
/// On a desktop of your own, keep its place. The user can then move it and change
/// its size:
///
/// ```dart
/// Positioned.fromRect(
///   rect: place,
///   child: WinXpWindow(
///     title: const Text('Notes'),
///     place: place,
///     onPlaceChanged: (now) => setState(() => place = now),
///     child: const NoteList(),
///   ),
/// )
/// ```
///
/// {@category Windows}
class WinXpWindow extends StatelessWidget {
  /// A window with [title] round [child].
  const WinXpWindow({
    super.key,
    required this.title,
    this.icon,
    this.buttons = const [],
    this.isActive,
    this.place,
    this.onPlaceChanged,
    this.isResizable = true,
    this.minSize = const Size(200, 140),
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
  final List<WinXpTitleButton> buttons;

  /// Whether the user works in it. Its title bar is paler otherwise. Null asks the
  /// route: it isn't active under a dialog.
  final bool? isActive;

  /// Where it is, the same as in the [Positioned] round it.
  final Rect? place;

  /// Called with the new place while the user drags it by its title bar, or by an
  /// edge or a corner to change its size; null when it stays where it is.
  ///
  /// You can store a place that you limit, such as to keep the window on the
  /// screen. It follows the pointer again when that comes back.
  final ValueChanged<Rect>? onPlaceChanged;

  /// Whether the user can change its size, and not only move it.
  final bool isResizable;

  /// How small the user can make it. Leave room for its bars.
  final Size minSize;

  /// The menus, usually a [WinXpMenuBar].
  final Widget? menuBar;

  /// The commands below the menus, usually a [WinXpToolbar].
  final Widget? toolbar;

  /// The line at the bottom, usually a [WinXpStatusBar].
  final Widget? statusBar;

  /// Its style, over [WinXpThemeData.windowStyle].
  ///
  /// Uses only `backgroundColor` and, for the title, `textStyle`.
  final WinXpStyle? style;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) => MetaData(
    // A press on it never reaches a window behind it.
    behavior: HitTestBehavior.opaque,
    child: WinXpFrame(
      title: title,
      icon: icon,
      buttons: buttons,
      isActive: isActive ?? ModalRoute.isCurrentOf(context) ?? true,
      layers: [style, WinXpTheme.of(context).windowStyle],
      placeOf: () => place!,
      onPlaceChanged: onPlaceChanged,
      minSize: isResizable ? minSize : null,
      hasGrip: statusBar != null,
      child: WinXpDefaults(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ?menuBar,
            ?toolbar,
            Expanded(child: child),
            ?statusBar,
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
          defaultValue: const Size(200, 140),
        ),
      )
      ..add(
        DiagnosticsProperty<WinXpStyle>('style', style, defaultValue: null),
      );
  }
}
