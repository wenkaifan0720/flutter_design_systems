import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import 'common.dart';

// How what stands over a page comes and goes. Not exported.

/// The motion of a menu or a popover.
const RawMotion weOpeningMotion = RawMotion.timed(
  duration: weQuick,
  curve: weEase,
  exact: true,
);

/// The motion of a dialog.
const RawMotion weDialogMotion = RawMotion.timed(
  duration: weSlow,
  curve: weEase,
  exact: true,
);

/// The motion of a sheet.
const RawMotion weSheetMotion = RawMotion.timed(
  duration: weSlow,
  curve: weEase,
  exact: true,
);

/// The box of something over the page, which fades in.
class WeOpening extends StatelessWidget {
  /// A box that looks like [face].
  const WeOpening({
    super.key,
    required this.face,
    required this.animation,
    required this.child,
  });

  /// How the box looks.
  final WeFace face;

  /// How visible it is, from 0 to 1; null shows it at once.
  final Animation<double>? animation;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final piece = WeSurface(face: face, child: child);
    final way = animation;
    return way == null ? piece : FadeTransition(opacity: way, child: piece);
  }
}

/// Remembers where the last press was, so that a menu can open there.
class WePressPlace extends StatefulWidget {
  /// Watches the presses in [child].
  const WePressPlace({super.key, required this.child});

  /// The app's pages.
  final Widget child;

  /// Where a menu opens for what was pressed last.
  static Offset of(BuildContext context) {
    final pressed = context
        .findAncestorStateOfType<_WePressPlaceState>()
        ?._place;
    if (pressed != null) return pressed;
    final window = MediaQuery.sizeOf(context);
    final focus = FocusManager.instance.primaryFocus;
    // What has just left the app has no place.
    final there = focus?.context?.findRenderObject()?.attached ?? false;
    final focused = there ? focus!.rect : null;
    if (focused == null || focused.height > window.height / 2) {
      return window.center(Offset.zero);
    }
    final foot = Directionality.of(context) == TextDirection.ltr
        ? focused.bottomLeft
        : focused.bottomRight;
    // Clear of the line of focus.
    return foot.translate(0, 8);
  }

  @override
  State<WePressPlace> createState() => _WePressPlaceState();
}

class _WePressPlaceState extends State<WePressPlace> {
  Offset? _place;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_key);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_key);
    super.dispose();
  }

  bool _key(KeyEvent event) {
    _place = null;
    return false;
  }

  // Under the button or the row at [press], which a menu there would hide:
  // from where a button begins, and from the pointer on in a wide row.
  Offset _under(Offset press) {
    final page = context.findRenderObject()! as RenderBox;
    final hit = BoxHitTestResult();
    page.hitTest(hit, position: page.globalToLocal(press));
    for (final entry in hit.path) {
      final piece = entry.target;
      if (piece is! RenderWeSurface) continue;
      final box = MatrixUtils.transformRect(
        piece.getTransformTo(null),
        Offset.zero & piece.size,
      );
      if (box.height > _tallest) break;
      final x = box.width > _widest
          ? press.dx
          : Directionality.of(context) == TextDirection.ltr
          ? box.left
          : box.right;
      return Offset(x, box.bottom + _gap);
    }
    return press;
  }

  // What is taller is a card or a page and no button; what is wider, a row.
  static const double _tallest = 120, _widest = 274, _gap = 4;

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (event) => _place = _under(event.position),
    child: widget.child,
  );
}
