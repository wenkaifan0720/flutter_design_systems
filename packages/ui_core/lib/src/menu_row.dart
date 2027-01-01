/// One item of a menu.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';

import 'anchored_overlay.dart';
import 'internal/surface_focus.dart';
import 'pressable.dart';

/// An item for a menu of your own, in a [RawPopover] with `arrowKeyNavigation`.
///
/// The item under the pointer takes the keyboard focus, so that only one is highlighted: [WidgetState.hovered] after
/// the pointer moved, [WidgetState.focused] after a key.
///
/// ```dart
/// RawPopover(
///   arrowKeyNavigation: true,
///   anchorBuilder: (context, anchor) => RawButton(
///     onPressed: anchor.toggle,
///     builder: (context, states, _) => const Text('More'),
///   ),
///   overlayBuilder: (context, info) => RawMenuRow(
///     onPressed: () => info.closeFor(RawOpenChangeReason.itemPress),
///     semanticLabel: 'Rename',
///     builder: (context, states) => const Text('Rename'),
///   ),
/// )
/// ```
///
/// {@category Overlays & routes}
class RawMenuRow extends StatefulWidget {
  /// An item that calls [onPressed]; null disables it.
  const RawMenuRow({
    super.key,
    required this.onPressed,
    this.semanticLabel,
    required this.builder,
    this.focusNode,
    this.semanticHint,
    this.checked,
    this.isRadio = false,
    this.selected = false,
    this.expanded,
    this.highlightFollowsPointer = true,
    this.onPointerOver,
    this.mouseCursor,
    this.autofocus = false,
    this.semanticSelected,
  });

  /// Whether it takes the focus when the menu opens, as for the selected item.
  final bool autofocus;

  /// Whether a screen reader calls it selected; null says nothing.
  final bool? semanticSelected;

  /// The mouse cursor; null uses [RawButton]'s.
  final MouseCursor? mouseCursor;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  /// The name for a screen reader; null uses the text inside.
  final String? semanticLabel;

  /// What a screen reader adds, such as the shortcut.
  final String? semanticHint;

  /// Whether it is checked; null when it can't be.
  final bool? checked;

  /// Whether it is one of several of which one is [checked], and not an item that is switched on and off.
  final bool isRadio;

  /// Whether it is [WidgetState.selected], such as the current choice or an item whose submenu is open.
  final bool selected;

  /// Whether its submenu is open; null when it has none.
  final bool? expanded;

  /// Whether it takes the keyboard focus when the pointer moves over it.
  final bool highlightFollowsPointer;

  /// Called when the pointer moves over it, such as to open a submenu.
  final VoidCallback? onPointerOver;

  /// Builds the item for its states.
  final Widget Function(BuildContext context, Set<WidgetState> states) builder;

  @override
  State<RawMenuRow> createState() => _RawMenuRowState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, Set<WidgetState> states)
        >.has('builder', builder),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('semanticHint', semanticHint, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('checked', checked, defaultValue: null))
      ..add(FlagProperty('isRadio', value: isRadio, ifTrue: 'isRadio'))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(DiagnosticsProperty<bool>('expanded', expanded, defaultValue: null))
      ..add(
        FlagProperty(
          'highlightFollowsPointer',
          value: highlightFollowsPointer,
          ifFalse: 'highlightFollowsPointer: false',
        ),
      )
      ..add(
        ObjectFlagProperty<VoidCallback>.has('onPointerOver', onPointerOver),
      )
      ..add(
        DiagnosticsProperty<MouseCursor>(
          'mouseCursor',
          mouseCursor,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<bool>(
          'semanticSelected',
          semanticSelected,
          defaultValue: null,
        ),
      );
  }
}

class _RawMenuRowState extends State<RawMenuRow> {
  FocusNode? _own;

  FocusNode get _node =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'menu row'));

  // Whether the pointer came over the row by its own move.
  bool _underPointer = false;

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  // The pointer over the row: the keys come here, or, on a disabled row,
  // go to the surface (none lit).
  void _over(RawSurfaceFocus shared) {
    if (widget.onPressed == null || !_node.canRequestFocus) {
      shared.focusSurface();
    } else if (!_node.hasPrimaryFocus) {
      _node.requestFocus();
    }
  }

  // The pointer left the row: none lit, unless the keys moved last (or the
  // next row takes it, in the same dispatch).
  void _left(RawSurfaceFocus shared) {
    if (!mounted || !shared.byPointer.value || !_node.hasPrimaryFocus) return;
    shared.focusSurface();
  }

  @override
  Widget build(BuildContext context) {
    final surface = RawSurfaceFocus.maybeOf(context);
    final shared = widget.highlightFollowsPointer ? surface : null;
    final node = _node;
    Widget row = RawButton(
      focusNode: node,
      onPressed: widget.onPressed,
      mouseCursor: widget.mouseCursor,
      role: widget.isRadio ? RawButtonRole.radio : RawButtonRole.button,
      checked: widget.checked,
      selected: widget.selected,
      semanticSelected: widget.semanticSelected,
      autofocus: widget.autofocus,
      expanded: widget.expanded,
      semanticLabel: widget.semanticLabel,
      semanticHint: widget.semanticHint,
      excludeSemantics: widget.semanticLabel != null,
      // A finger's press takes the place, as a mouse's hover has.
      onStatesChanged: shared == null
          ? null
          : (states) {
              if (states.contains(WidgetState.pressed)) _over(shared);
            },
      builder: (context, states, _) {
        if (shared == null) return widget.builder(context, states);
        return ListenableBuilder(
          listenable: Listenable.merge([shared.byPointer, node]),
          builder: (context, _) => widget.builder(
            context,
            rawMenuRowStates(
              states,
              current: node.hasPrimaryFocus,
              byPointer: shared.byPointer.value,
            ),
          ),
        );
      },
    );
    final onPointerOver = widget.onPointerOver;
    if (shared != null || onPointerOver != null) {
      void enter() {
        if (shared != null) _over(shared);
        if (_underPointer) return;
        _underPointer = true;
        onPointerOver?.call();
      }

      // Not while the pointer only crosses it on the way into a submenu.
      final way = surface?.submenuWay;
      void come(Offset position) {
        final crosses = way?.crosses(node, position, () {
          if (mounted && surface!.byPointer.value) enter();
        });
        if (!(crosses ?? false)) enter();
      }

      row = MouseRegion(
        // A key may bring the row under a pointer that rests, as the menu opens
        // or scrolls: it waits for the pointer to move.
        onEnter: (event) {
          if (surface?.byPointer.value ?? true) come(event.position);
        },
        // Not a finger's hover: the web sends one as a finger lifts, and no
        // exit follows it.
        onHover: (event) {
          if (event.kind != PointerDeviceKind.touch) come(event.position);
        },
        onExit: (event) {
          _underPointer = false;
          void leave() {
            if (shared != null) _left(shared);
          }

          if (!(way?.left(node, event.position, leave) ?? false)) leave();
        },
        child: row,
      );
    }
    return row;
  }
}
