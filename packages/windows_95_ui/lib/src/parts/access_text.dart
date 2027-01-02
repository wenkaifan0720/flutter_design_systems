import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../grid/grid.dart';
import '../theme/theme.dart';
import 'defaults.dart';

/// A label with an underlined letter, its access key: the one after the `&`.
///
/// Use it where a part takes a [Text] as its label. Write `&&` for an `&`.
///
/// ```dart
/// Win95Button(onPressed: apply, child: const Win95AccessText('&Apply'))
/// ```
///
/// In an app on Windows and Linux, Alt with the letter presses the control or
/// moves the focus to the field of a [Win95Field]. In a [Win95Dialog] the letter
/// alone does, too, on every platform, unless the focus is in something that
/// takes letters itself. While a finger uses the app there is no line.
///
/// {@category Text}
class Win95AccessText extends StatefulWidget {
  /// The label [data], with an `&` before its access key.
  const Win95AccessText(this.data, {super.key});

  /// The label, with the `&`.
  final String data;

  /// The words that are shown, without the `&`.
  String get label => _parse(data).$1;

  /// The access key, such as "A"; null when no letter has an `&`.
  String? get accessKey {
    final (words, at) = _parse(data);
    return at == null ? null : words[at].toUpperCase();
  }

  static (String, int?) _parse(String data) {
    final words = StringBuffer();
    int? at;
    for (var i = 0; i < data.length; i++) {
      if (data[i] == '&' && i + 1 < data.length) {
        i++;
        if (data[i] != '&') at ??= words.length;
      }
      words.write(data[i]);
    }
    return (words.toString(), at);
  }

  @override
  State<Win95AccessText> createState() => _Win95AccessTextState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('data', data, showName: false));
  }
}

class _Win95AccessTextState extends State<Win95AccessText>
    implements Win95AccessLabel {
  Win95DefaultsState? _window;

  @override
  String? get accessKey => widget.accessKey;

  @override
  BuildContext get place => context;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final window = Win95Defaults.maybeOf(context);
    if (window == _window) return;
    _window?.labels.remove(this);
    _window = window?..labels.add(this);
  }

  @override
  void dispose() {
    _window?.labels.remove(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Win95AccessWords(widget.data);
}

/// The words of a [Win95AccessText] alone, for a menu, which looks after its
/// access keys itself.
class Win95AccessWords extends StatelessWidget {
  /// The label [data], with an `&` before its access key.
  const Win95AccessWords(this.data, {super.key});

  /// The label, with the `&`.
  final String data;

  /// [data] without the `&`; null for null.
  static String? plain(String? data) =>
      data == null ? null : Win95AccessText._parse(data).$1;

  @override
  Widget build(BuildContext context) {
    final (words, at) = Win95AccessText._parse(data);
    return _Underline(
      at: Win95Theme.isTouched(context) ? null : at,
      unit: Win95Grid.of(context).unit,
      child: Text(words),
    );
  }
}

// Draws the line itself: where a typeface's own one lies differs from platform
// to platform.
class _Underline extends SingleChildRenderObjectWidget {
  const _Underline({
    required this.at,
    required this.unit,
    required super.child,
  });

  final int? at;
  final double unit;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderUnderline(at, unit);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderUnderline)
      ..at = at
      ..unit = unit;
  }
}

class _RenderUnderline extends RenderProxyBox {
  _RenderUnderline(this._at, this._unit);

  int? _at;
  set at(int? value) {
    if (value == _at) return;
    _at = value;
    markNeedsPaint();
  }

  double _unit;
  set unit(double value) {
    if (value == _unit) return;
    _unit = value;
    markNeedsPaint();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    final at = _at;
    if (at == null) return;
    RenderParagraph? words;
    void visit(RenderObject object) {
      if (object is RenderParagraph) {
        words ??= object;
      } else {
        object.visitChildren(visit);
      }
    }

    visitChildren(visit);
    final paragraph = words;
    final color = paragraph?.text.style?.color;
    if (paragraph == null || color == null) return;
    final place = paragraph.getTransformTo(this);
    for (final box in paragraph.getBoxesForSelection(
      TextSelection(baseOffset: at, extentOffset: at + 1),
    )) {
      final letter = MatrixUtils.transformRect(
        place,
        box.toRect(),
      ).shift(offset);
      context.canvas.drawRect(
        Rect.fromLTRB(
          letter.left.roundToDouble(),
          letter.bottom - _unit,
          letter.right.roundToDouble(),
          letter.bottom,
        ),
        Paint()
          ..color = color
          ..isAntiAlias = false,
      );
    }
  }
}
