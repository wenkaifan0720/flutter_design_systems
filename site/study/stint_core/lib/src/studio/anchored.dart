import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'menu_at_pointer.dart';

/// Whether [anchor] stands in the end half of the window, where a menu ends with
/// its button. In the start half, as in a bar at the side, it begins with it. At the
/// pointer ([MenuAtPointer]) it begins wherever the window has room for it.
bool standsAtEnd(BuildContext anchor) {
  final navigator = Navigator.of(anchor, rootNavigator: true);
  final box = anchor.findRenderObject()! as RenderBox;
  final window = navigator.context.findRenderObject()! as RenderBox;
  final middle = box.localToGlobal(
    box.size.center(Offset.zero),
    ancestor: window,
  );
  final width = window.size.width;
  final before = switch (Directionality.of(anchor)) {
    TextDirection.ltr => middle.dx,
    TextDirection.rtl => width - middle.dx,
  };
  return before > (box.size.isEmpty ? width - _menuWidth : width / 2);
}

// As wide as Stint's menus get.
const _menuWidth = 320.0;

/// How a menu stands at [anchor] in a look whose menus end with their button: at the
/// pointer it stands as [standsAtEnd] says.
RawPopoverAlign menuAlign(BuildContext anchor) =>
    (anchor.findRenderObject()! as RenderBox).size.isEmpty &&
        !standsAtEnd(anchor)
    ? RawPopoverAlign.start
    : RawPopoverAlign.end;

/// Opens a menu at [anchor], in a look whose menu opens from a button of its
/// own. [menu] builds it round an anchor that lies unseen over [anchor] and
/// opens by itself. The future ends when the menu has closed, which takes it
/// [closing] to be gone.
Future<void> openAt(
  BuildContext anchor, {
  required String label,
  Duration closing = const Duration(milliseconds: 600),
  required Widget Function(
    BuildContext context,
    RawOverlayAnchorBuilder builder,
  )
  menu,
}) {
  final navigator = Navigator.of(anchor, rootNavigator: true);
  final box = anchor.findRenderObject()! as RenderBox;
  final window = navigator.context.findRenderObject();
  return navigator.push(
    _AnchoredRoute(
      box.localToGlobal(Offset.zero, ancestor: window) & box.size,
      label: label,
      menu: menu,
      closing: closing,
    ),
  );
}

class _AnchoredRoute extends PopupRoute<void> {
  _AnchoredRoute(
    this.at, {
    required this.label,
    required this.menu,
    required this.closing,
  });

  final Rect at;
  final String label;
  final Widget Function(BuildContext context, RawOverlayAnchorBuilder builder)
  menu;
  final Duration closing;

  @override
  Color? get barrierColor => null;
  @override
  bool get barrierDismissible => true;
  @override
  String get barrierLabel => label;
  @override
  Duration get transitionDuration => Duration.zero;

  // The menu goes by itself, with the movement of its look. All of it is over
  // by then, and until then a press reaches the page.
  @override
  Duration get reverseTransitionDuration => closing;

  // With less motion a menu still fades, and Flutter would shorten the time.
  @override
  AnimationController createAnimationController() => AnimationController(
    duration: transitionDuration,
    reverseDuration: reverseTransitionDuration,
    animationBehavior: AnimationBehavior.preserve,
    vsync: navigator!,
  );

  @override
  Widget buildPage(BuildContext context, _, _) => Stack(
    children: [Positioned.fromRect(rect: at, child: _OpensAtOnce(menu))],
  );
}

class _OpensAtOnce extends StatefulWidget {
  const _OpensAtOnce(this.menu);

  final Widget Function(BuildContext context, RawOverlayAnchorBuilder builder)
  menu;

  @override
  State<_OpensAtOnce> createState() => _OpensAtOnceState();
}

class _OpensAtOnceState extends State<_OpensAtOnce> {
  bool asked = false, opened = false;

  Widget _anchor(BuildContext context, RawOverlayAnchor anchor) {
    if (anchor.isOpen) {
      opened = true;
    } else if (opened) {
      _afterFrame(() {
        final route = ModalRoute.of(this.context)!;
        if (route.isCurrent) {
          Navigator.of(this.context).pop();
        } else if (route.isActive) {
          Navigator.of(this.context).removeRoute(route);
        }
      });
    } else if (!asked) {
      asked = true;
      _afterFrame(anchor.open);
    }
    return const SizedBox.expand();
  }

  void _afterFrame(VoidCallback act) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) act();
      });

  @override
  Widget build(BuildContext context) => widget.menu(context, _anchor);
}
