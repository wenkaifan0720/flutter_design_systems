/// Things that are dragged from one place of a page to another, and the places.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../helpers/carried.dart';
import '../helpers/face.dart';
import '../helpers/press_feedback.dart';
import '../helpers/slots.dart';
import '../helpers/styled.dart';
import '../theme.dart';

/// Lets people drag [child] to a [MinimalDragTarget] or another place in the
/// [RawDragArea] round both, such as a file into a folder.
///
/// A mouse takes it as it moves, and a finger after it has held it. With the
/// keyboard, Space takes it, the arrow keys go from place to place, Space or Enter
/// puts it down, and Escape puts it back. A small card with its name goes along,
/// and the number when several do ([RawDragArea.selected]).
///
/// ```dart
/// MinimalDraggable<String>(
///   data: 'Tickets.pdf',
///   label: 'Tickets.pdf',
///   icon: Icon(LucideIcons.file),
///   child: MinimalListTile(
///     icon: Icon(LucideIcons.file),
///     title: Text('Tickets.pdf'),
///   ),
/// )
/// ```
class MinimalDraggable<T extends Object> extends StatelessWidget {
  /// Makes [child] stand for [data].
  const MinimalDraggable({
    super.key,
    required this.data,
    required this.label,
    this.icon,
    this.onPressed,
    this.shape,
    this.focusNode,
    required this.child,
  });

  /// What the place gets. No two in the area have the same.
  final T data;

  /// Its name, on the card that goes along and for a screen reader.
  final String label;

  /// The icon on the card that goes along; null for none.
  final Widget? icon;

  /// Called when it is pressed, such as to open or to select it. Use this and not
  /// one of [child], which would be a second button in it.
  final VoidCallback? onPressed;

  /// The shape of the highlight and the focus ring, for a [child] with rounded
  /// corners. Null is square, with the ring inside, as for the row of a list.
  final OutlinedBorder? shape;

  /// {@macro minimal.focusNode}
  final FocusNode? focusNode;

  /// What it looks like in its place. It is paler while it is dragged.
  final Widget child;

  @override
  Widget build(BuildContext context) => RawDraggable<T>(
    data: data,
    label: label,
    onPressed: onPressed,
    focusNode: focusNode,
    feedbackBuilder: (context, drag) =>
        MinimalCarried(label: label, icon: icon, count: drag.items.length),
    builder: (context, states) => MinimalPressFeedback(
      states: states,
      enabled: true,
      pressed: states.contains(WidgetState.pressed),
      focused: states.contains(WidgetState.focused),
      shape: shape,
      radius: shape == null ? 0 : null,
      child: Opacity(
        opacity: states.contains(WidgetState.dragged) ? 0.4 : 1,
        child: MinimalDraggableFace(child: child),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('data', data))
      ..add(StringProperty('label', label))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<OutlinedBorder>('shape', shape, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      );
  }
}

/// A place where a [MinimalDraggable] can be put, such as a folder or a bin. It is
/// marked while something is over it.
///
/// Rows of a [MinimalReorderableListView], cards of a [MinimalBoard] and files from
/// another app can be put there too, if their data are of its type [T].
///
/// ```dart
/// MinimalDragTarget<String>(
///   label: 'Travel',
///   onAccept: (drag) => putAway(drag.items, 'Travel'),
///   child: MinimalListTile(
///     icon: Icon(LucideIcons.folder),
///     title: Text('Travel'),
///   ),
/// )
/// ```
class MinimalDragTarget<T extends Object> extends StatelessWidget {
  /// Makes [child] a place with the name [label].
  const MinimalDragTarget({
    super.key,
    required this.label,
    required this.onAccept,
    this.onWillAccept,
    this.onOpen,
    this.shape,
    required this.child,
  });

  /// Its name, which a screen reader says as something comes there.
  final String label;

  /// Called once with everything that was put there.
  final ValueChanged<RawDrag<T>> onAccept;

  /// Whether it takes a drag; null takes each one with data of the type [T].
  final bool Function(RawDrag<T> drag)? onWillAccept;

  /// Opens a closed folder: called when something has rested on it for half a
  /// second, and for the arrow key into it. Null when there is nothing to open.
  final VoidCallback? onOpen;

  /// The shape of the mark, for a [child] with rounded corners. Null is square, as
  /// for the row of a list.
  final OutlinedBorder? shape;

  /// What it looks like.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final shape = this.shape ?? const RoundedRectangleBorder();
    return RawDragTarget<T>(
      label: label,
      onAccept: onAccept,
      onWillAccept: onWillAccept,
      onOpen: onOpen,
      builder: (context, drag) => MinimalAnimatedBox(
        // Over the child, which may have a colour of its own.
        foregroundDecoration: minimalFrame(
          shape,
          fill: t.primary.withValues(alpha: drag == null ? 0 : 0.08),
          side: drag == null
              ? BorderSide.none
              : minimalLineSide(
                  t.primary,
                  1.5,
                ).copyWith(strokeAlign: BorderSide.strokeAlignInside),
        ),
        builder: (context, _) => child,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(ObjectFlagProperty.has('onAccept', onAccept))
      ..add(ObjectFlagProperty.has('onWillAccept', onWillAccept))
      ..add(ObjectFlagProperty<VoidCallback>.has('onOpen', onOpen))
      ..add(
        DiagnosticsProperty<OutlinedBorder>('shape', shape, defaultValue: null),
      );
  }
}
