/// The column of codes in a list of countries. Inside ui_core; not exported.
library;

import 'package:flutter/widgets.dart';

/// Measures the widest of the [codes] in [child].
class CountryCodes extends StatefulWidget {
  /// A list with rows for the [codes].
  const CountryCodes({super.key, required this.codes, required this.child});

  /// The codes, one to a line.
  final String codes;

  /// The list.
  final Widget child;

  /// How wide the widest code is in [style]; null outside a list.
  static double? widthOf(BuildContext context, TextStyle? style) {
    final widest = context.dependOnInheritedWidgetOfExactType<_Scope>()?.widest;
    if (widest == null) return null;
    var text = DefaultTextStyle.of(context).style.merge(style);
    if (MediaQuery.boldTextOf(context)) {
      text = text.copyWith(fontWeight: FontWeight.bold);
    }
    return widest.inStyle(text, MediaQuery.textScalerOf(context));
  }

  @override
  State<CountryCodes> createState() => _CountryCodesState();
}

class _CountryCodesState extends State<CountryCodes> {
  late _Widest _widest = _Widest(widget.codes);

  @override
  void initState() {
    super.initState();
    PaintingBinding.instance.systemFonts.addListener(_measureAnew);
  }

  @override
  void didUpdateWidget(CountryCodes oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.codes != widget.codes) _widest = _Widest(widget.codes);
  }

  @override
  void dispose() {
    PaintingBinding.instance.systemFonts.removeListener(_measureAnew);
    super.dispose();
  }

  void _measureAnew() => setState(() => _widest = _Widest(widget.codes));

  @override
  Widget build(BuildContext context) =>
      _Scope(widest: _widest, child: widget.child);
}

// The width of the codes, measured once for all rows.
class _Widest {
  _Widest(this._codes);

  final String _codes;
  TextStyle? _style;
  TextScaler? _scaler;
  double _width = 0;

  double inStyle(TextStyle style, TextScaler scaler) {
    if (style == _style && scaler == _scaler) return _width;
    _style = style;
    _scaler = scaler;
    final painter = TextPainter(
      text: TextSpan(text: _codes, style: style),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout();
    _width = painter.maxIntrinsicWidth.ceilToDouble();
    painter.dispose();
    return _width;
  }
}

class _Scope extends InheritedWidget {
  const _Scope({required this.widest, required super.child});

  final _Widest widest;

  @override
  bool updateShouldNotify(_Scope oldWidget) => widest != oldWidget.widest;
}
