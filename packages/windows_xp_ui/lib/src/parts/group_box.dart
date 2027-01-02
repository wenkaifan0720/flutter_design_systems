import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'looks.dart';

/// A line round controls that belong together, with a [label] in it.
///
/// ```dart
/// WinXpGroupBox(
///   label: const Text('Appearance'),
///   child: Column(children: choices),
/// )
/// ```
///
/// {@category Containers}
class WinXpGroupBox extends StatelessWidget {
  /// A line round [child].
  const WinXpGroupBox({
    super.key,
    this.label,
    this.padding,
    this.style,
    required this.child,
  });

  /// What the controls are for, such as a [Text].
  final Widget? label;

  /// The space round [child]; null leaves 12 pixels at the sides and below, and
  /// 5 below the label.
  final EdgeInsetsGeometry? padding;

  /// Its style, over [WinXpThemeData.groupBoxStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`.
  final WinXpStyle? style;

  /// The controls.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final grid = WinXpGrid.of(context);
    final look = WinXpStyleOf([style, theme.groupBoxStyle], const {});
    final words = look.text(theme.textTheme.caption);
    final label = this.label;
    // The line is in the middle of the first line of text.
    final top = label == null ? 0 : (winXpLineOf(context, words) - 1) ~/ 2;
    final inside = padding;
    const side = 12;
    final gap = _Gap();
    return WinXpPaint(
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        if (look.backgroundColor case final color?) {
          canvas.rect(0, top, w, h - top, color);
        }
        // The line stops for the words of the label.
        final width = (gap.width / grid.unit).round();
        final from = width == 0 ? 4 : 7, to = width == 0 ? 4 : 7 + width;
        canvas
          ..rect(4, top, from - 4, 1, c.group)
          ..rect(to, top, w - 4 - to, 1, c.group)
          ..rect(4, h - 1, w - 8, 1, c.group)
          ..rect(0, top + 4, 1, h - top - 8, c.group)
          ..rect(w - 1, top + 4, 1, h - top - 8, c.group);
        for (final start in const [true, false]) {
          for (final atTop in const [true, false]) {
            canvas.surface(
              winXpGroupCorner(c.group, start: start, top: atTop),
              area: (x: start ? 0 : w - 4, y: atTop ? top : h - 4, w: 4, h: 4),
            );
          }
        }
      },
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          inside == null
              ? winXpPadding(
                  context,
                  child,
                  start: side,
                  top: label == null ? side : winXpLineOf(context, words) + 5,
                  end: side,
                  bottom: side,
                )
              : Padding(padding: inside, child: child),
          if (label != null)
            PositionedDirectional(
              start: grid.size(7),
              child: _Gapped(
                gap: gap,
                child: winXpPadding(
                  context,
                  winXpLabel(
                    context,
                    label,
                    style: words,
                    color: look.foregroundColor ?? c.heading,
                  ),
                  start: 2,
                  end: 2,
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WinXpStyle>('style', style, defaultValue: null),
      );
  }
}

// How wide the label is, for the line that stops for it.
class _Gap {
  double width = 0;
}

// Tells [gap] the width of [child]. Whatever lays the child out anew also paints
// the line anew, which is on the same layer.
class _Gapped extends SingleChildRenderObjectWidget {
  const _Gapped({required this.gap, required Widget super.child});

  final _Gap gap;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderGapped(gap);

  @override
  void updateRenderObject(BuildContext context, _RenderGapped renderObject) =>
      renderObject.gap = gap;
}

class _RenderGapped extends RenderProxyBox {
  _RenderGapped(this._gap);

  _Gap _gap;
  set gap(_Gap value) {
    _gap = value;
    if (hasSize) value.width = size.width;
  }

  @override
  void performLayout() {
    super.performLayout();
    _gap.width = size.width;
  }
}
