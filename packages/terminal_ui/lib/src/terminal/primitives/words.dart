/// A part's text given as a widget: a [Text] keeps Terminal's treatment (the font on the grid, the part's colour and
/// weight); any other widget is laid out as given, in the part's text's style and with icons a line's size, its box
/// grown to whole cells so the frame round it still meets the grid. And the reader's text where the app leaves
/// Terminal's default ([TermCloseHint]).
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../grid.dart';
import '../localizations.dart';
import '../theme.dart';

/// The reader's text for the key that closes a sheet (`esc close`, [TermLocalizations.closeKeyHint]): a sheet's
/// and a side sheet's footer by default.
class TermCloseHint extends StatelessWidget {
  /// The reader's `esc close`.
  const TermCloseHint({super.key});

  @override
  Widget build(BuildContext context) =>
      Text(TermLocalizations.of(context).closeKeyHint);
}

/// [label], with a [TermCloseHint] given as the reader's text in a [Text], so a frame measures and cuts them as
/// text.
Widget? termResolveHint(BuildContext context, Widget? label) =>
    label is TermCloseHint
    ? Text(TermLocalizations.of(context).closeKeyHint)
    : label;

/// The same as [termTextOf].
@Deprecated('Use termTextOf. This was deprecated in terminal_ui 4.1.0.')
String? termWordsOf(Widget? widget) => termTextOf(widget);

/// The plain text of [widget] when it is a [Text] (its data, or its span's plain text); null for any other widget.
/// What a part reads out, matches typing against, or measures in cells.
String? termTextOf(Widget? widget) => switch (widget) {
  Text(data: final data?) => data,
  Text(textSpan: final span?) => span.toPlainText(),
  _ => null,
};

/// [label] as a part shows it: a [Text] in [style] (its own style merged over it, its own alignment, lines and
/// overflow kept where it sets them); any other widget in [style] and an [IconTheme] of [iconSize] (a part's style's
/// `iconSize`, else a line's size), snapped to whole cells ([TermCellSnap]).
Widget termLabel(
  BuildContext context,
  Widget label, {
  required TextStyle style,
  TextAlign? textAlign,
  int? maxLines,
  bool? softWrap,
  TextOverflow? overflow,
  TextDirection? textDirection,
  double? iconSize,
}) {
  if (label is Text) {
    final own = label.style;
    final merged = own == null ? style : style.merge(own);
    if (label.textSpan != null) {
      return Text.rich(
        label.textSpan!,
        key: label.key,
        style: merged,
        strutStyle: label.strutStyle,
        locale: label.locale,
        textScaler: label.textScaler,
        textWidthBasis: label.textWidthBasis,
        textHeightBehavior: label.textHeightBehavior,
        selectionColor: label.selectionColor,
        textAlign: label.textAlign ?? textAlign,
        maxLines: label.maxLines ?? maxLines,
        softWrap: label.softWrap ?? softWrap,
        overflow: label.overflow ?? overflow,
        textDirection: label.textDirection ?? textDirection,
        semanticsLabel: label.semanticsLabel,
      );
    }
    return Text(
      label.data!,
      key: label.key,
      style: merged,
      strutStyle: label.strutStyle,
      locale: label.locale,
      textScaler: label.textScaler,
      textWidthBasis: label.textWidthBasis,
      textHeightBehavior: label.textHeightBehavior,
      selectionColor: label.selectionColor,
      textAlign: label.textAlign ?? textAlign,
      maxLines: label.maxLines ?? maxLines,
      softWrap: label.softWrap ?? softWrap,
      overflow: label.overflow ?? overflow,
      textDirection: label.textDirection ?? textDirection,
      semanticsLabel: label.semanticsLabel,
    );
  }
  final grid = context.termGrid;
  return DefaultTextStyle.merge(
    style: style,
    textAlign: textAlign,
    child: IconTheme.merge(
      data: IconThemeData(
        color: style.color,
        size: iconSize ?? grid.fontSize * 1.2,
      ),
      child: TermCellSnap(child: label),
    ),
  );
}

/// [child] laid out as given, its box grown to whole cells across and whole lines down, the child at its start
/// and in the middle of its lines: a widget that is not text still meets the grid the frames round it are drawn on.
class TermCellSnap extends SingleChildRenderObjectWidget {
  /// [child] on whole cells.
  const TermCellSnap({super.key, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderCellSnap(
    context.termGrid,
    Directionality.maybeOf(context) ?? TextDirection.ltr,
  );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderCellSnap)
      ..grid = context.termGrid
      ..textDirection = Directionality.maybeOf(context) ?? TextDirection.ltr;
  }
}

class _RenderCellSnap extends RenderShiftedBox {
  _RenderCellSnap(this._grid, this._textDirection) : super(null);

  TermGrid _grid;
  set grid(TermGrid value) {
    if (value == _grid) return;
    _grid = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  double _snap(double v, double unit) =>
      unit <= 0 ? v : (v / unit - 1e-6).ceil().clamp(0, 1 << 20) * unit;

  Size _sized(Size child, BoxConstraints constraints) => constraints.constrain(
    Size(
      _snap(child.width, _grid.cellWidth),
      _snap(child.height, _grid.lineHeight),
    ),
  );

  @override
  double computeMinIntrinsicWidth(double height) =>
      _snap(child?.getMinIntrinsicWidth(height) ?? 0, _grid.cellWidth);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _snap(child?.getMaxIntrinsicWidth(height) ?? 0, _grid.cellWidth);

  @override
  double computeMinIntrinsicHeight(double width) =>
      _snap(child?.getMinIntrinsicHeight(width) ?? 0, _grid.lineHeight);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _snap(child?.getMaxIntrinsicHeight(width) ?? 0, _grid.lineHeight);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final c = child;
    if (c == null) return constraints.smallest;
    return _sized(c.getDryLayout(constraints.loosen()), constraints);
  }

  @override
  void performLayout() {
    final c = child;
    if (c == null) {
      size = constraints.smallest;
      return;
    }
    c.layout(constraints.loosen(), parentUsesSize: true);
    size = _sized(c.size, constraints);
    final dx = _textDirection == TextDirection.rtl
        ? size.width - c.size.width
        : 0.0;
    (c.parentData! as BoxParentData).offset = Offset(
      dx,
      (size.height - c.size.height) / 2,
    );
  }
}

/// [child] as laid out, its width written to [width] at each layout: for a part whose painting depends on a widget's
/// width (a frame's gap cut round a title).
class TermReportWidth extends SingleChildRenderObjectWidget {
  /// [child], its width reported to [width].
  const TermReportWidth({super.key, required this.width, super.child});

  /// Where the width is written.
  final ValueNotifier<double> width;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderReportWidth(width);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderReportWidth).width = width;
}

class _RenderReportWidth extends RenderProxyBox {
  _RenderReportWidth(this.width);

  ValueNotifier<double> width;

  @override
  void performLayout() {
    super.performLayout();
    if (width.value != size.width) width.value = size.width;
  }
}
