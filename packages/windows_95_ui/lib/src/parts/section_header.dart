import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The title of a part of a page, with an engraved line up to the end of it.
///
/// A screen reader reads the title as a heading. For a few controls with a frame
/// round them, use a [Win95GroupBox].
///
/// ```dart
/// Win95SectionHeader(
///   title: const Text('This week'),
///   trailing: const Text('4 tasks'),
/// )
/// ```
///
/// {@category Containers}
class Win95SectionHeader extends StatelessWidget {
  /// A header with [title].
  const Win95SectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.style,
  });

  /// The title.
  final Widget title;

  /// Something at the end, or below the title when there is no space.
  final Widget? trailing;

  /// Its style, over [Win95ThemeData.sectionHeaderStyle].
  ///
  /// Uses only `foregroundColor`, `textStyle` and `padding`.
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final look = Win95StyleOf([style, theme.sectionHeaderStyle], const {});
    final room =
        look.pixelPadding(grid, Directionality.of(context)) ??
        (left: 2, top: 4, right: 2, bottom: 4);
    final end = trailing;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        grid.size(room.left),
        grid.size(room.top),
        grid.size(room.right),
        grid.size(room.bottom),
      ),
      child: RawBesideOrUnder(
        spacing: grid.size(8),
        underSpacing: grid.size(1),
        end: end == null
            ? null
            : win95Label(
                context,
                end,
                style: theme.textTheme.caption,
                color: c.secondaryText,
              ),
        child: _Ruled(
          grid: grid,
          shadow: c.shadow,
          light: c.light,
          textDirection: Directionality.of(context),
          child: Semantics(
            container: true,
            header: true,
            child: win95Label(
              context,
              title,
              style: look.text(theme.textTheme.title),
              color: look.foregroundColor ?? c.text,
              maxLines: null,
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
    );
  }
}

// Draws the line from the end of its child to its own.
class _Ruled extends SingleChildRenderObjectWidget {
  const _Ruled({
    required this.grid,
    required this.shadow,
    required this.light,
    required this.textDirection,
    required Widget super.child,
  });

  final Win95Grid grid;
  final Color shadow, light;
  final TextDirection textDirection;

  @override
  _RenderRuled createRenderObject(BuildContext context) => _RenderRuled(this);

  @override
  void updateRenderObject(BuildContext context, _RenderRuled renderObject) =>
      renderObject.look = this;
}

class _RenderRuled extends RenderShiftedBox {
  _RenderRuled(this._look) : super(null);

  _Ruled _look;
  set look(_Ruled value) {
    _look = value;
    markNeedsLayout();
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _sized(constraints, child!.getDryLayout(constraints.loosen()));

  Size _sized(BoxConstraints constraints, Size child) => constraints.constrain(
    Size(
      constraints.hasBoundedWidth ? constraints.maxWidth : child.width,
      child.height,
    ),
  );

  @override
  void performLayout() {
    child!.layout(constraints.loosen(), parentUsesSize: true);
    size = _sized(constraints, child!.size);
    (child!.parentData! as BoxParentData).offset = Offset(
      _look.textDirection == TextDirection.rtl
          ? size.width - child!.size.width
          : 0,
      (size.height - child!.size.height) / 2,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    final grid = _look.grid, unit = grid.unit;
    final width = size.width - child!.size.width - 8 * unit;
    if (width < 16 * unit) return;
    final global = MatrixUtils.transformPoint(
      getTransformTo(null),
      Offset.zero,
    );
    final at = offset + grid.snap(global);
    final rtl = _look.textDirection == TextDirection.rtl;
    final line = Rect.fromLTWH(
      at.dx + (rtl ? 0 : grid.size(grid.round(size.width - width))),
      at.dy + ((size.height / unit / 2).floor() + 1) * unit,
      grid.size(grid.round(width)),
      unit,
    );
    final paint = Paint()..isAntiAlias = false;
    context.canvas
      ..drawRect(line, paint..color = _look.shadow)
      ..drawRect(line.translate(0, unit), paint..color = _look.light);
  }
}
