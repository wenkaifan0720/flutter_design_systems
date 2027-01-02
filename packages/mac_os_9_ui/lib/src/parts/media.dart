import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'list.dart';

/// A picture, a film or a map in a sunken frame, with words below.
///
/// ```dart
/// MacOs9Media(
///   aspectRatio: 16 / 9,
///   semanticLabel: 'The harbour in the evening',
///   caption: const Text('Lisbon, in May'),
///   child: Image.asset('harbour.png', fit: BoxFit.cover),
/// )
/// ```
///
/// {@category Containers}
class MacOs9Media extends StatelessWidget {
  /// Frames [child].
  const MacOs9Media({
    super.key,
    this.aspectRatio,
    this.caption,
    this.semanticLabel,
    this.style,
    this.child,
  });

  /// How wide it is for its height. Null leaves that to [child].
  final double? aspectRatio;

  /// The text below the frame.
  final Widget? caption;

  /// What the picture shows, for a screen reader.
  final String? semanticLabel;

  /// How it looks where it differs from [MacOs9ThemeData.mediaStyle].
  final MacOs9Style? style;

  /// What is shown. Without it, a small picture says that one belongs here.
  final Widget? child;

  static final MacOs9Picture _missing = MacOs9Picture(const [
    '00000000000000000000000000',
    '0ffffffffffffffffffffffff0',
    '0f6666666666666666666666f0',
    '0f6DDDDDDDDDDDDDDDDDDDD6f0',
    '0f6DDDDDDDDDDDDDDDffDDD6f0',
    '0f6DDDDDDDDDDDDDDffffDD6f0',
    '0f6DDDDDDDDDDDDDDffffDD6f0',
    '0f6DDDDDD5DDDDDDDDffDDD6f0',
    '0f6DDDDD555DDDDDDDDDDDD6f0',
    '0f6DDDD55555DDDDD5DDDDD6f0',
    '0f6DDD5555555DDD555DDDD6f0',
    '0f6DD555555555D55555DDD6f0',
    '0f6D555555555533555553D6f0',
    '0f6555555555333333333336f0',
    '0f6666666666666666666666f0',
    '0ffffffffffffffffffffffff0',
    '00000000000000000000000000',
  ]);

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final look = MacOs9StyleOf([style, theme.mediaStyle], const {});
    Widget frame = MacOs9Paint(
      painter: (canvas) => macOs9ListFrame(
        canvas,
        c,
        ground: look.backgroundColor ?? c.shades[c.isDark ? 7 : 11],
      ),
      child: Padding(
        padding: EdgeInsets.all(MacOs9Grid.of(context).size(2)),
        child: switch (child) {
          final child? => ClipRect(child: child),
          null => MacOs9Align(
            child: MacOs9Paint(
              size: (26, 18),
              painter: (canvas) => canvas.picture(_missing, 0, 0, c),
            ),
          ),
        },
      ),
    );
    if (aspectRatio case final ratio?) {
      frame = AspectRatio(aspectRatio: ratio, child: frame);
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          image: true,
          label: semanticLabel,
          excludeSemantics: semanticLabel != null,
          child: frame,
        ),
        if (caption case final caption?)
          macOs9Padding(
            context,
            macOs9Label(
              caption,
              style: look.text(theme.textTheme.caption),
              color: look.foregroundColor ?? c.text,
              maxLines: null,
            ),
            top: 4,
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('aspectRatio', aspectRatio, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}
