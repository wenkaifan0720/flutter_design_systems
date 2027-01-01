import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawInputDecorator;

import 'fields.dart' show GlassTextFieldStyle;
import 'lists.dart' show RowEnd;
import 'plain_rows.dart';
import 'reader.dart';
import 'sizes.dart';
import 'tones.dart';

/// A field with what is wrong with it in words under it, where the words of the field start. A screen reader hears them as they come, and the
/// field as invalid. Without any it is the field alone. Not exported.
class FieldWithError extends StatefulWidget {
  /// Creates it.
  const FieldWithError({
    super.key,
    required this.errorText,
    this.enabled = true,
    this.focusNode,
    this.style,
    this.start = 0,
    this.brightness,
    required this.child,
  });

  /// The error text under it.
  final String? errorText;

  /// Whether it can be used.
  final bool enabled;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The style of the text field it is, which says where the words start; null: [start] does.
  final GlassTextFieldStyle? style;

  /// How far in the words start without a [style].
  final double start;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// The field.
  final Widget child;

  @override
  State<FieldWithError> createState() => _FieldWithErrorState();
}

class _FieldWithErrorState extends State<FieldWithError> {
  // The field is the same one with the frame that tells a screen reader of its error and without it, its cursor where it was.
  final _field = GlobalKey();

  // A plain field is a row of a card and has the row's room under its line already: the words come right after it and keep the same under
  // them, so that they don't touch the card's edge.
  EdgeInsetsDirectional _room(BuildContext context) {
    final desk = macSizesAt(context);
    return switch (widget.style) {
      null => EdgeInsetsDirectional.only(top: 8, start: widget.start),
      GlassTextFieldStyle.bordered => EdgeInsetsDirectional.only(
        top: 8,
        start: desk ? 8 : 7,
      ),
      GlassTextFieldStyle.plain => EdgeInsetsDirectional.only(
        start: PlainRows.insetOf(context),
        bottom: desk ? 8 : 15,
      ),
      _ => EdgeInsetsDirectional.only(top: 8, start: desk ? 12 : 16),
    };
  }

  // The first error: the frame that tells of the others comes with it. After the frame, in which a screen reader finds the field again.
  @override
  void didUpdateWidget(FieldWithError old) {
    super.didUpdateWidget(old);
    final error = widget.errorText;
    if (error == null || old.errorText != null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.errorText == error) tellReader(context, error);
    });
  }

  @override
  Widget build(BuildContext context) {
    final field = KeyedSubtree(key: _field, child: widget.child);
    if (widget.errorText == null) return field;
    return RawInputDecorator(
      errorText: widget.errorText,
      enabled: widget.enabled,
      focusNode: widget.focusNode,
      // At the end of a row that shows the words itself it is the field alone, which still says that it is invalid, and why.
      builder: (context, parts) => RowEnd.showsError(context)
          ? parts.control
          : _Under(
              error: Padding(
                padding: _room(context),
                child: ErrorLook(
                  brightness: widget.brightness,
                  child: parts.error!,
                ),
              ),
              field: parts.control,
            ),
      child: field,
    );
  }
}

/// The type and colour of what is wrong with a field. Not exported.
class ErrorLook extends StatelessWidget {
  /// Sets [child] in it.
  const ErrorLook({super.key, this.brightness, required this.child});

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// The words.
  final Widget child;

  @override
  Widget build(BuildContext context) => TonesChange(
    brightness: brightness,
    builder: (context, dark, _) => DefaultTextStyle.merge(
      style: TextStyle(
        fontSize: Sizes.of(context).words,
        color: Color.lerp(
          const Color(0xFF000000),
          const Color(0xFFFFFFFF),
          dark,
        ),
        fontWeight: FontWeight.w500,
        decoration: TextDecoration.none,
      ),
      child: child,
    ),
  );
}

/// What is wrong with the control at the end of a row, under the row's line and as wide as the row, so that neither the control nor the
/// row's words move as it comes. The row says on which side its lines begin. The control says it to a screen reader. Not exported.
class RowError extends StatelessWidget {
  /// Shows [text].
  const RowError(this.text, {super.key, required this.brightness});

  /// The words.
  final String text;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) {
    final words = Text(text, textAlign: TextAlign.end);
    return Padding(
      padding: EdgeInsets.only(bottom: macSizesAt(context) ? 8 : 15),
      child: ErrorLook(
        brightness: brightness,
        // As ui_core does with a field's error: where it is announced as it comes, it isn't heard twice.
        child: MediaQuery.supportsAnnounceOf(context)
            ? ExcludeSemantics(child: words)
            : Semantics(container: true, liveRegion: true, child: words),
      ),
    );
  }
}

enum _Place { field, error }

// The field, and the words under it from its start. The field is laid out as it would be alone, in what the words leave of the height.
class _Under extends SlottedMultiChildRenderObjectWidget<_Place, RenderBox> {
  const _Under({required this.field, required this.error});

  final Widget field, error;

  @override
  Iterable<_Place> get slots => _Place.values;

  @override
  Widget? childForSlot(_Place slot) => switch (slot) {
    _Place.field => field,
    _Place.error => error,
  };

  @override
  _RenderUnder createRenderObject(BuildContext context) =>
      _RenderUnder(Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderUnder renderObject) =>
      renderObject.way = Directionality.of(context);
}

class _RenderUnder extends RenderBox
    with SlottedContainerRenderObjectMixin<_Place, RenderBox> {
  _RenderUnder(this._way);

  TextDirection _way;
  set way(TextDirection value) {
    if (value == _way) return;
    _way = value;
    markNeedsLayout();
  }

  RenderBox get _field => childForSlot(_Place.field)!;
  RenderBox? get _error => childForSlot(_Place.error);

  @override
  Iterable<RenderBox> get children => [?childForSlot(_Place.field), ?_error];

  @override
  double computeMinIntrinsicWidth(double height) =>
      _field.getMinIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _field.getMaxIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) =>
      _field.getMinIntrinsicHeight(width) +
      (_error?.getMinIntrinsicHeight(width) ?? 0);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _field.getMaxIntrinsicHeight(width) +
      (_error?.getMaxIntrinsicHeight(width) ?? 0);

  BoxConstraints _over(double words) => constraints.copyWith(
    minHeight: math.max(0, constraints.minHeight - words),
    maxHeight: math.max(0, constraints.maxHeight - words),
  );

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final words =
            _error?.getDryLayout(
              BoxConstraints(maxWidth: constraints.maxWidth),
            ) ??
            Size.zero,
        field = _field.getDryLayout(
          constraints.copyWith(
            minHeight: math.max(0, constraints.minHeight - words.height),
            maxHeight: math.max(0, constraints.maxHeight - words.height),
          ),
        );
    return constraints.constrain(
      Size(math.max(field.width, words.width), field.height + words.height),
    );
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => _field.getDryBaseline(constraints, baseline);

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      _field.getDistanceToActualBaseline(baseline);

  @override
  void performLayout() {
    final error = _error
      ?..layout(
        BoxConstraints(maxWidth: constraints.maxWidth),
        parentUsesSize: true,
      );
    final words = error?.size ?? Size.zero,
        field = _field..layout(_over(words.height), parentUsesSize: true);
    size = constraints.constrain(
      Size(
        math.max(field.size.width, words.width),
        field.size.height + words.height,
      ),
    );
    double x(RenderBox child) =>
        _way == TextDirection.rtl ? size.width - child.size.width : 0;
    (field.parentData! as BoxParentData).offset = Offset(x(field), 0);
    if (error != null) {
      (error.parentData! as BoxParentData).offset = Offset(
        x(error),
        field.size.height,
      );
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in children) {
      context.paintChild(
        child,
        offset + (child.parentData! as BoxParentData).offset,
      );
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final field = _field;
    return result.addWithPaintOffset(
      offset: (field.parentData! as BoxParentData).offset,
      position: position,
      hitTest: (result, at) => field.hitTest(result, position: at),
    );
  }
}
