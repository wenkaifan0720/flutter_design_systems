import 'dart:ui' show lerpDouble;

import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPopoverTapRegion;

import 'menu_item.dart';
import 'rows.dart' show RowsScope;
import 'run.dart' show Moves;
import 'too_soon.dart';

/// A submenu's glass over the menu it belongs to. It grows down out of its heading as Apple's does, critically damped at 21 a second, and
/// goes back into it once [item] is null.
class Submenu extends StatefulWidget {
  /// Shows the rows of [item].
  const Submenu({super.key, required this.item, required this.builder})
    : _beside = false;

  /// Shows the rows of [item] beside the menu, as on an iPad: the glass grows in a [SubmenuGrowth].
  const Submenu.beside({super.key, required this.item, required this.builder})
    : _beside = true;

  /// The row whose own rows show; null when none do.
  final GlassMenuItem? item;

  /// Builds the glass, with what lies on it in a [SubmenuRows].
  final Widget Function(BuildContext context, GlassMenuItem item) builder;

  final bool _beside;

  @override
  State<Submenu> createState() => _SubmenuState();
}

class _SubmenuState extends State<Submenu> with SingleTickerProviderStateMixin {
  static final _spring = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 21 * 21,
  );

  // Out beside a menu, quicker; back as over one.
  static final _outBeside = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 28 * 28,
    ratio: .8,
  );

  late final _grown = AnimationController(vsync: this);
  GlassMenuItem? _item; // still there on its way back
  bool _there = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _go();
  }

  @override
  void didUpdateWidget(Submenu old) {
    super.didUpdateWidget(old);
    _go();
  }

  void _go() {
    final item = widget.item, there = item != null;
    if (there) _item = item;
    if (there == _there) return;
    _there = there;
    final to = there ? 1.0 : 0.0;
    if (Moves.of(context) == Moves.none) {
      _grown.value = to;
      _item = item;
      return;
    }
    _grown
        .animateWith(
          SpringSimulation(
            there && widget._beside ? _outBeside : _spring,
            _grown.value,
            to,
            _grown.velocity,
            snapToEnd: true,
          ),
        )
        .then((_) {
          if (mounted && !_there) setState(() => _item = null);
        });
  }

  @override
  void dispose() {
    _grown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = _item;
    if (item == null) return const SizedBox.shrink();
    final fade = _grown.drive(
      CurveTween(
        curve: widget._beside
            ? const Interval(.5, 1, curve: Curves.easeIn)
            : const Interval(0, .2),
      ),
    );
    return ExcludeSemantics(
      excluding: !_there,
      child: ExcludeFocus(
        excluding: !_there,
        child: IgnorePointer(
          ignoring: !_there,
          // A press that it takes isn't one beside the menu.
          child: RawPopoverTapRegion(
            child: TooSoon(
              // Beside the menu it only shows once it is half as large.
              when: () => (widget._beside ? fade : _grown).value < .5,
              rows: context.getInheritedWidgetOfExactType<RowsScope>()?.opened,
              child: FadeTransition(
                opacity: fade,
                child: _Grown(
                  grown: _grown,
                  child: Builder(
                    builder: (context) => widget.builder(context, item),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Lets the glass of a [Submenu.beside] grow out of the point [from] of its box, its words with it.
class SubmenuGrowth extends StatelessWidget {
  /// Grows [child] out of [from].
  const SubmenuGrowth({
    super.key,
    required this.from,
    this.full = 1,
    required this.child,
  });

  /// The point that stays where it is: at the menu's edge, level with the row it came out of.
  final Offset from;

  /// Its size once it is there.
  final double full;

  /// The glass.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final grown = context.dependOnInheritedWidgetOfExactType<_Grown>()!.grown;
    return AnimatedBuilder(
      animation: grown,
      builder: (context, child) => Transform.scale(
        scale: grown.value * full,
        origin: from,
        alignment: Alignment.topLeft,
        child: child,
      ),
      child: child,
    );
  }
}

class _Grown extends InheritedWidget {
  const _Grown({required this.grown, required super.child});

  final Animation<double> grown;

  @override
  bool updateShouldNotify(_Grown old) => grown != old.grown;
}

/// What lies on a [Submenu]'s glass: as high as its heading when it sets off, and as high as [child] when it is there.
class SubmenuRows extends SingleChildRenderObjectWidget {
  /// Shows as much of [child] as the submenu has grown.
  const SubmenuRows({super.key, required this.heading, super.child});

  /// How high the heading is, with the room round it.
  final double heading;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderRows(
    context.dependOnInheritedWidgetOfExactType<_Grown>()!.grown,
    heading,
  );

  @override
  void updateRenderObject(BuildContext context, _RenderRows renderObject) =>
      renderObject
        ..grown = context.dependOnInheritedWidgetOfExactType<_Grown>()!.grown
        ..heading = heading;
}

class _RenderRows extends RenderProxyBox {
  _RenderRows(this._grown, this._heading);

  Animation<double> _grown;
  set grown(Animation<double> value) {
    if (value == _grown) return;
    if (attached) {
      _grown.removeListener(markNeedsLayout);
      value.addListener(markNeedsLayout);
    }
    _grown = value;
    markNeedsLayout();
  }

  double _heading;
  set heading(double value) {
    if (value == _heading) return;
    _heading = value;
    markNeedsLayout();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _grown.addListener(markNeedsLayout);
  }

  @override
  void detach() {
    _grown.removeListener(markNeedsLayout);
    super.detach();
  }

  @override
  void performLayout() {
    child!.layout(constraints, parentUsesSize: true);
    final all = child!.size;
    size = _heading < all.height
        ? constraints.constrain(
            Size(all.width, lerpDouble(_heading, all.height, _grown.value)!),
          )
        : all;
  }

  final _clip = LayerHandle<ClipRectLayer>();

  @override
  void paint(PaintingContext context, Offset offset) {
    _clip.layer = context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      super.paint,
      clipBehavior: size == child!.size ? Clip.none : Clip.hardEdge,
      oldLayer: _clip.layer,
    );
  }

  @override
  void dispose() {
    _clip.layer = null;
    super.dispose();
  }
}
