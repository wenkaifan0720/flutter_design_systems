import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../grid/canvas.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A number on a small plate in the accent, such as how many messages are new.
///
/// ```dart
/// const MacOs9Badge('3', semanticLabel: '3 new messages')
/// ```
///
/// {@category Status}
class MacOs9Badge extends StatelessWidget {
  /// A plate that says [text].
  const MacOs9Badge(this.text, {super.key, this.semanticLabel});

  /// The number.
  final String text;

  /// What a screen reader says in place of [text].
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = MacOs9Theme.of(context).colors;
    final words = macOs9SmallTitle(context);
    return MacOs9Paint(
      minSize: (16, 16),
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        canvas
          ..rect(2, 0, w - 4, h, c.shades[0])
          ..rect(0, 2, w, h - 4, c.shades[0])
          ..rect(1, 1, w - 2, h - 2, c.shades[0])
          ..rect(2, 1, w - 4, h - 2, c.highlight)
          ..rect(1, 2, w - 2, h - 4, c.highlight)
          ..rect(3, 2, w - 6, 1, c.accent.dark);
      },
      child: macOs9Padding(
        context,
        macOs9Label(
          Text(text, semanticsLabel: semanticLabel),
          style: words,
          color: const Color(0xFFFFFFFF),
          alignment: Alignment.center,
        ),
        start: 4,
        end: 4,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('text', text))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}
