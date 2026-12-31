import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawButton, RawWidgetsLocalizations;

import 'built_in_words.dart';
import 'button.dart';
import 'faint.dart';
import 'glass.dart';
import 'hover.dart';
import 'progress.dart';
import 'ring.dart';
import 'run.dart';
import 'sizes.dart';
import 'tones.dart';

const _second = Tones(
  Color(0x993C3C43),
  Color(0x99EBEBF5),
  Color(0xCC3C3C43),
  Color(0xB3EBEBF5),
);
// The place's dashed edge: the words' colour at 28 %, 35 % in the dark; stronger with more contrast.
const _edge = Tones(
  Color(0x47000000),
  Color(0x59FFFFFF),
  Color(0x73000000),
  Color(0x80FFFFFF),
);
// A round button's grey: the words' colour at 7 %, 14 % in the dark.
const _wash = Tones(
  Color(0x12000000),
  Color(0x24FFFFFF),
  Color(0x1F000000),
  Color(0x33FFFFFF),
);
// The system's green, for a file that is there.
const _green = Tones(
  Color(0xFF34C759),
  Color(0xFF30D158),
  Color(0xFF008932),
  Color(0xFF4AD968),
);

String? _words(Widget? widget) => switch (widget) {
  Text(:final data?) => data,
  Text(:final textSpan?) => textSpan.toPlainText(),
  _ => null,
};

/// A place to drop files on, edged with a dashed line, with a glass button to choose them.
///
/// ```dart
/// GlassFileDrop(
///   onChoose: pickFiles,
///   dragging: dragging,
/// )
/// ```
///
/// Flutter hands an app no files dragged in from the system: take them with the drop package the app uses, and set [dragging] while one is
/// over the place; its line and a faint wash turn to the accent. A press anywhere on it, its button, and Enter or Space while the keyboard is
/// on it call [onChoose], where the app opens its file chooser. The keyboard's ring goes round the whole place, which is one stop for the
/// keyboard and one button for a screen reader. Without [onChoose] it can't be used, and it fades. Its tray grows with the words, no further
/// than a bar's symbols; where the words no longer fit on one line beside the button, as at large sizes of text, they stand over it.
///
/// Show each file on its way under it with a [GlassUploadRow].
class GlassFileDrop extends StatefulWidget {
  /// Creates it.
  const GlassFileDrop({
    super.key,
    required this.onChoose,
    this.dragging = false,
    this.label,
    this.buttonLabel,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.brightness,
  });

  /// Opens the app's file chooser; null when it can't be used.
  final VoidCallback? onChoose;

  /// Whether a file is being dragged over it.
  final bool dragging;

  /// What it says, in the page's ink; "Drop files here", in the app's language, when null.
  final Widget? label;

  /// What its button says; "Choose", in the app's language, when null.
  final Widget? buttonLabel;

  /// What a screen reader calls it; the [label]'s and the [buttonLabel]'s words when null.
  final String? semanticLabel;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  State<GlassFileDrop> createState() => _GlassFileDropState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<VoidCallback>(
          'onChoose',
          onChoose,
          ifNull: 'disabled',
        ),
      )
      ..add(FlagProperty('dragging', value: dragging, ifTrue: 'dragging'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

class _GlassFileDropState extends State<GlassFileDrop> {
  Set<WidgetState> _states = const {};

  void _changed(Set<WidgetState> states) {
    if (!setEquals(states, _states)) setState(() => _states = {...states});
  }

  @override
  Widget build(BuildContext context) {
    final w = widget,
        calm = Moves.of(context) == Moves.none,
        words = BuiltInWords.of(context),
        desk = GlassSizes.isDesktopOf(context),
        corner = desk ? 10.0 : 16.0;
    final label = w.label ?? Text(words.dropFiles),
        buttonLabel = w.buttonLabel ?? Text(words.choose);
    final said =
        w.semanticLabel ??
        [_words(label), _words(buttonLabel)].nonNulls.join(', ');
    return Faint(
      off: w.onChoose == null,
      child: RawButton(
        onPressed: w.onChoose,
        onStatesChanged: _changed,
        focusNode: w.focusNode,
        autofocus: w.autofocus,
        semanticLabel: said.isEmpty ? null : said,
        excludeSemantics: true,
        builder: (context, states, _) => TonesChange(
          brightness: w.brightness,
          builder: (context, dark, strong) {
            final accent = accentTone(context, dark, strong);
            return Eased(
              to: w.dragging ? 1 : 0,
              seconds: calm ? 0 : .15,
              curve: Curves.easeOut,
              builder: (context, over, _) => Eased(
                to: _states.contains(WidgetState.pressed) ? 1 : 0,
                seconds: calm ? 0 : .1,
                curve: Curves.easeOut,
                builder: (context, press, _) => Ring(
                  shown: _states.contains(WidgetState.focused),
                  shape: GlassShape.rounded(corner),
                  child: CustomPaint(
                    painter: _Dashed(
                      // The keyboard's ring takes the place of the dashes.
                      _states.contains(WidgetState.focused)
                          ? const Color(0x00000000)
                          : Color.lerp(_edge.at(dark, strong), accent, over)!,
                      accent.withValues(alpha: .07 * over + .05 * press),
                      corner,
                    ),
                    child: Padding(
                      padding: desk
                          ? const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            )
                          : const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                      child: _Beside(
                        indent: _symbol(context, 22) + 10,
                        lead: Row(
                          spacing: 10,
                          children: [
                            CustomPaint(
                              size: Size.square(_symbol(context, 22)),
                              painter: _Tray(
                                Color.lerp(
                                  _second.at(dark, strong),
                                  accent,
                                  over,
                                )!,
                              ),
                            ),
                            Flexible(
                              child: DefaultTextStyle.merge(
                                style: TextStyle(
                                  fontSize: Sizes.of(context).words,
                                  height: wordsLineHeight,
                                  leadingDistribution:
                                      TextLeadingDistribution.even,
                                  color: pageInk(context).at(dark, strong),
                                ),
                                child: label,
                              ),
                            ),
                          ],
                        ),
                        // Part of the place: one stop for the keyboard and one button for a screen reader.
                        trail: ExcludeFocus(
                          child: ExcludeSemantics(
                            child: GlassButton(
                              onPressed: w.onChoose,
                              size: GlassButtonSize.small,
                              brightness: w.brightness,
                              child: buttonLabel,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// A symbol of [size] beside words of 15: it grows with them, no further than a bar's symbols do (21 / 17, as bar.dart caps them).
double _symbol(BuildContext context, double size) =>
    size *
    Sizes.of(context).words /
    15 *
    MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 21 / 17).scale(15) /
    15;

enum _Part { lead, trail }

// The place's words and its button: side by side, in the middle of the height, where the words fit on one line beside the button; else
// the button under the words, [indent] in from the start, as a large text needs.
class _Beside extends SlottedMultiChildRenderObjectWidget<_Part, RenderBox> {
  const _Beside({
    required this.lead,
    required this.trail,
    required this.indent,
  });

  final Widget lead, trail;
  final double indent;

  @override
  Iterable<_Part> get slots => _Part.values;

  @override
  Widget childForSlot(_Part slot) => slot == _Part.lead ? lead : trail;

  @override
  _RenderBeside createRenderObject(BuildContext context) =>
      _RenderBeside(Directionality.of(context), indent);

  @override
  void updateRenderObject(BuildContext context, _RenderBeside renderObject) =>
      renderObject
        ..way = Directionality.of(context)
        ..indent = indent;
}

class _RenderBeside extends RenderBox
    with SlottedContainerRenderObjectMixin<_Part, RenderBox> {
  _RenderBeside(this._way, this._indent);

  // Ours: the room between what is laid side by side.
  static const _gap = 10.0;

  TextDirection _way;
  set way(TextDirection value) {
    if (value == _way) return;
    _way = value;
    markNeedsLayout();
  }

  double _indent;
  set indent(double value) {
    if (value == _indent) return;
    _indent = value;
    markNeedsLayout();
  }

  RenderBox get _lead => childForSlot(_Part.lead)!;
  RenderBox get _trail => childForSlot(_Part.trail)!;

  bool _sideBySide(double width) =>
      !width.isFinite ||
      _lead.getMaxIntrinsicWidth(double.infinity) +
              _gap +
              _trail.getMaxIntrinsicWidth(double.infinity) <=
          width;

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    _lead.getMinIntrinsicWidth(height),
    _indent + _trail.getMinIntrinsicWidth(height),
  );

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _lead.getMaxIntrinsicWidth(height) +
      _gap +
      _trail.getMaxIntrinsicWidth(height);

  double _height(
    double width,
    double Function(RenderBox box, double width) of,
  ) {
    if (_sideBySide(width)) {
      final trail = _trail.getMaxIntrinsicWidth(double.infinity);
      return math.max(of(_lead, width - trail - _gap), of(_trail, trail));
    }
    return of(_lead, width) + _gap + of(_trail, width - _indent);
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _height(width, (box, w) => box.getMinIntrinsicHeight(w));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _height(width, (box, w) => box.getMaxIntrinsicHeight(w));

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final width = constraints.maxWidth;
    if (_sideBySide(width)) {
      final trail = _trail.getDryLayout(const BoxConstraints());
      final lead = _lead.getDryLayout(
        BoxConstraints(
          maxWidth: width.isFinite
              ? width - trail.width - _gap
              : double.infinity,
        ),
      );
      return constraints.constrain(
        Size(
          width.isFinite ? width : lead.width + _gap + trail.width,
          math.max(lead.height, trail.height),
        ),
      );
    }
    final lead = _lead.getDryLayout(BoxConstraints(maxWidth: width)),
        trail = _trail.getDryLayout(BoxConstraints(maxWidth: width - _indent));
    return constraints.constrain(
      Size(width, lead.height + _gap + trail.height),
    );
  }

  @override
  void performLayout() {
    final width = constraints.maxWidth, rtl = _way == TextDirection.rtl;
    final lead = _lead.parentData! as BoxParentData,
        trail = _trail.parentData! as BoxParentData;
    if (_sideBySide(width)) {
      _trail.layout(const BoxConstraints(), parentUsesSize: true);
      _lead.layout(
        BoxConstraints(
          maxWidth: width.isFinite
              ? width - _trail.size.width - _gap
              : double.infinity,
        ),
        parentUsesSize: true,
      );
      final full = width.isFinite
          ? width
          : _lead.size.width + _gap + _trail.size.width;
      size = constraints.constrain(
        Size(full, math.max(_lead.size.height, _trail.size.height)),
      );
      lead.offset = Offset(
        rtl ? size.width - _lead.size.width : 0,
        (size.height - _lead.size.height) / 2,
      );
      trail.offset = Offset(
        rtl ? 0 : size.width - _trail.size.width,
        (size.height - _trail.size.height) / 2,
      );
      return;
    }
    _lead.layout(BoxConstraints(maxWidth: width), parentUsesSize: true);
    _trail.layout(
      BoxConstraints(maxWidth: math.max(0, width - _indent)),
      parentUsesSize: true,
    );
    size = constraints.constrain(
      Size(width, _lead.size.height + _gap + _trail.size.height),
    );
    lead.offset = Offset(rtl ? size.width - _lead.size.width : 0, 0);
    trail.offset = Offset(
      rtl ? size.width - _indent - _trail.size.width : _indent,
      _lead.size.height + _gap,
    );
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
    for (final child in children) {
      final at = (child.parentData! as BoxParentData).offset;
      if (result.addWithPaintOffset(
        offset: at,
        position: position,
        hitTest: (result, local) => child.hitTest(result, position: local),
      )) {
        return true;
      }
    }
    return false;
  }
}

/// A file on its way, as a row under a [GlassFileDrop]: its name, how much has gone, a thin bar and a cross to stop it; a tick once it is
/// there.
///
/// ```dart
/// GlassUploadRow(
///   name: const Text('ridge-map.pdf'),
///   detail: const Text('1.2 of 2.4 MB'),
///   progress: .5,
///   onCancel: () => upload.cancel(),
/// )
/// ```
///
/// The bar is a [GlassProgressBar]. At a [progress] of 1 the cross gives way to a green tick. The cross is a round button: on a desktop a pointer over it tints
/// it, darker in the light and lighter in the dark, a press shades it more, the keyboard's ring goes round it, and a screen reader calls it
/// [cancelLabel], or Cancel in the app's language. The name and [detail] are read as one, the bar as its share. The document grows with the
/// words, no further than a bar's symbols.
class GlassUploadRow extends StatelessWidget {
  /// Creates it.
  const GlassUploadRow({
    super.key,
    required this.name,
    required this.progress,
    this.detail,
    this.onCancel,
    this.cancelLabel,
    this.brightness,
  }) : assert(progress >= 0 && progress <= 1);

  /// The file's name, in the page's ink.
  final Widget name;

  /// How much of it has gone, from 0 to 1; at 1 it is there.
  final double progress;

  /// How much has gone in words, smaller and grey ("1.2 of 2.4 MB"), or its size once it is there.
  final Widget? detail;

  /// Stops it; no cross when null.
  final VoidCallback? onCancel;

  /// What a screen reader calls the cross, such as "Cancel upload" where a list holds several; Cancel in the app's language when null.
  final String? cancelLabel;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('progress', progress))
      ..add(ObjectFlagProperty<VoidCallback>.has('onCancel', onCancel))
      ..add(StringProperty('cancelLabel', cancelLabel, defaultValue: null));
  }

  @override
  Widget build(BuildContext context) {
    final there = progress >= 1, sizes = Sizes.of(context);
    return TonesChange(
      brightness: brightness,
      builder: (context, dark, strong) {
        final second = _second.at(dark, strong);
        return Row(
          spacing: 10,
          children: [
            CustomPaint(
              size: Size(_symbol(context, 22), _symbol(context, 26)),
              painter: _Doc(second),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  MergeSemantics(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: GlassSizes.isDesktopOf(context) ? 2 : 4,
                      children: [
                        DefaultTextStyle.merge(
                          style: TextStyle(
                            fontSize: sizes.words,
                            height: wordsLineHeight,
                            leadingDistribution: TextLeadingDistribution.even,
                            color: pageInk(context).at(dark, strong),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          child: name,
                        ),
                        if (detail case final detail?)
                          DefaultTextStyle.merge(
                            style: TextStyle(
                              fontSize: sizes.note,
                              height: 1.3,
                              leadingDistribution: TextLeadingDistribution.even,
                              color: second,
                            ),
                            child: detail,
                          ),
                      ],
                    ),
                  ),
                  GlassProgressBar(value: progress, brightness: brightness),
                ],
              ),
            ),
            if (there)
              SizedBox.square(
                dimension: 24,
                child: CustomPaint(painter: _Tick(_green.at(dark, strong))),
              )
            else if (onCancel case final cancel?)
              _Cancel(
                onPressed: cancel,
                label: cancelLabel,
                wash: _wash.at(dark, strong),
                glyph: second,
                dark: dark,
              ),
          ],
        );
      },
    );
  }
}

class _Cancel extends StatefulWidget {
  const _Cancel({
    required this.onPressed,
    required this.label,
    required this.wash,
    required this.glyph,
    required this.dark,
  });

  final VoidCallback onPressed;
  final String? label;
  final Color wash, glyph;
  final double dark;

  @override
  State<_Cancel> createState() => _CancelState();
}

class _CancelState extends State<_Cancel>
    with TickerProviderStateMixin, Hovers {
  Set<WidgetState> _states = const {};

  void _changed(Set<WidgetState> states) {
    follow(states);
    if (!setEquals(states, _states)) setState(() => _states = {...states});
  }

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: widget.onPressed,
    onStatesChanged: _changed,
    semanticLabel:
        widget.label ?? RawWidgetsLocalizations.of(context).cancelButtonLabel,
    minimumSize: Size.square(math.min(40, Sizes.of(context).checkRoom)),
    builder: (context, states, _) => Eased(
      to: _states.contains(WidgetState.pressed) ? 1 : 0,
      seconds: Moves.of(context) == Moves.none ? 0 : .1,
      curve: Curves.easeOut,
      builder: (context, press, _) => AnimatedBuilder(
        animation: hover,
        builder: (context, _) => Ring(
          shown: _states.contains(WidgetState.focused),
          child: SizedBox.square(
            dimension: 24,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Color.alphaBlend(
                  Color.alphaBlend(
                    const Color(0xFF000000).withValues(alpha: .1 * press),
                    pointed(widget.dark, hover.value),
                  ),
                  widget.wash,
                ),
              ),
              child: CustomPaint(painter: _Cross(widget.glyph)),
            ),
          ),
        ),
      ),
    ),
  );
}

// A dashed rounded edge over a wash.
class _Dashed extends CustomPainter {
  const _Dashed(this.color, this.wash, this.corner);

  final Color color, wash;
  final double corner;

  @override
  void paint(Canvas canvas, Size size) {
    final shape = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(.75),
      Radius.circular(corner),
    );
    if (wash.a > 0) canvas.drawRRect(shape, Paint()..color = wash);
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final metric in (Path()..addRRect(shape)).computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 9) {
        canvas.drawPath(
          metric.extractPath(d, d + 5 < metric.length ? d + 5 : metric.length),
          line,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_Dashed old) => old.color != color || old.wash != wash;
}

Paint _stroke(Color color, double width) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

// A tray with an arrow up out of it.
class _Tray extends CustomPainter {
  const _Tray(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height, line = _stroke(color, 1.8);
    canvas
      ..drawPath(
        Path()
          ..moveTo(w * .1, h * .6)
          ..lineTo(w * .1, h * .9)
          ..lineTo(w * .9, h * .9)
          ..lineTo(w * .9, h * .6),
        line,
      )
      ..drawLine(Offset(w / 2, h * .68), Offset(w / 2, h * .1), line)
      ..drawPath(
        Path()
          ..moveTo(w * .3, h * .3)
          ..lineTo(w / 2, h * .1)
          ..lineTo(w * .7, h * .3),
        line,
      );
  }

  @override
  bool shouldRepaint(_Tray old) => old.color != color;
}

// A page with a folded corner.
class _Doc extends CustomPainter {
  const _Doc(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height, line = _stroke(color, 1.6);
    canvas
      ..drawPath(
        Path()
          ..moveTo(w * .1, h * .05)
          ..lineTo(w * .62, h * .05)
          ..lineTo(w * .9, h * .3)
          ..lineTo(w * .9, h * .95)
          ..lineTo(w * .1, h * .95)
          ..close(),
        line,
      )
      ..drawPath(
        Path()
          ..moveTo(w * .62, h * .05)
          ..lineTo(w * .62, h * .3)
          ..lineTo(w * .9, h * .3),
        line,
      );
  }

  @override
  bool shouldRepaint(_Doc old) => old.color != color;
}

class _Cross extends CustomPainter {
  const _Cross(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final line = _stroke(color, 1.6),
        a = size.width * .35,
        b = size.width * .65;
    canvas
      ..drawLine(Offset(a, a), Offset(b, b), line)
      ..drawLine(Offset(b, a), Offset(a, b), line);
  }

  @override
  bool shouldRepaint(_Cross old) => old.color != color;
}

class _Tick extends CustomPainter {
  const _Tick(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    canvas.drawPath(
      Path()
        ..moveTo(s * .22, s * .52)
        ..lineTo(s * .42, s * .72)
        ..lineTo(s * .78, s * .3),
      _stroke(color, 2),
    );
  }

  @override
  bool shouldRepaint(_Tick old) => old.color != color;
}
