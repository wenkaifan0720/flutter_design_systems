import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../grid/canvas.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A number on a small white plate, such as how many messages are new.
///
/// ```dart
/// const Win95Badge('3', semanticLabel: '3 new messages')
/// ```
///
/// {@category Status}
class Win95Badge extends StatelessWidget {
  /// A plate that says [text].
  const Win95Badge(this.text, {super.key, this.semanticLabel});

  /// The number.
  final String text;

  /// What a screen reader says in place of [text].
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Win95BadgePlate(
    Text(text, semanticsLabel: semanticLabel),
    style: Win95Theme.of(context).textTheme.caption,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('text', text))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// The plate of a [Win95Badge], with [text] in [style]. Not exported.
class Win95BadgePlate extends StatelessWidget {
  /// A plate that says [text].
  const Win95BadgePlate(this.text, {super.key, required this.style});

  /// The number.
  final Text text;

  /// The style of its letters, which are always bold.
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final c = Win95Theme.of(context).colors;
    return Win95Paint(
      minSize: (15, 15),
      painter: (canvas) => canvas
        ..rect(0, 0, canvas.width, canvas.height, c.onSelection)
        ..outline(0, 0, canvas.width, canvas.height, c.darkShadow),
      child: win95Padding(
        context,
        win95Label(
          context,
          text,
          style: style.copyWith(fontWeight: FontWeight.w700),
          color: c.title,
          alignment: Alignment.center,
        ),
        start: 3,
        end: 3,
      ),
    );
  }
}
