import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A picture, a film or a map in a sunken frame, with words below.
///
/// ```dart
/// Win95Media(
///   aspectRatio: 16 / 9,
///   semanticLabel: 'The harbour in the evening',
///   caption: const Text('Lisbon, in May'),
///   child: Image.asset('harbour.png', fit: BoxFit.cover),
/// )
/// ```
///
/// {@category Containers}
class Win95Media extends StatelessWidget {
  /// Frames [child].
  const Win95Media({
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

  /// How it looks where it differs from [Win95ThemeData.mediaStyle].
  final Win95Style? style;

  /// What is shown. Without it, a small picture says that one belongs here.
  final Widget? child;

  static final Map<String, Win95Bitmap> _missing = Win95Bitmap.layers(const [
    'kkkkkkkkkkkkkkkkkkkkkkkkkk',
    'kwwwwwwwwwwwwwwwwwwwwwwwwk',
    'kwggggggggggggggggggggggwk',
    'kwgssssssssssssssssssssgwk',
    'kwgssssssssssssssswwsssgwk',
    'kwgsssssssssssssswwwwssgwk',
    'kwgsssssssssssssswwwwssgwk',
    'kwgssssssmsssssssswwsssgwk',
    'kwgsssssmmmssssssssssssgwk',
    'kwgssssmmmmmsssssmsssssgwk',
    'kwgsssmmmmmmmsssmmmssssgwk',
    'kwgssmmmmmmmmmsmmmmmsssgwk',
    'kwgsmmmmmmmmmmnnmmmmmnsgwk',
    'kwgmmmmmmmmmnnnnnnnnnnngwk',
    'kwggggggggggggggggggggggwk',
    'kwwwwwwwwwwwwwwwwwwwwwwwwk',
    'kkkkkkkkkkkkkkkkkkkkkkkkkk',
  ]);

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final look = Win95StyleOf([style, theme.mediaStyle], const {});
    Widget frame = Win95Paint(
      painter: (canvas) =>
          win95ListFrame(canvas, c, ground: look.backgroundColor ?? c.face),
      child: Padding(
        padding: EdgeInsets.all(Win95Grid.of(context).size(2)),
        child: switch (child) {
          final child? => ClipRect(child: child),
          null => Win95Align(
            child: Win95Paint(
              size: (26, 18),
              painter: (canvas) {
                for (final MapEntry(key: part, value: drawing)
                    in _missing.entries) {
                  canvas.bitmap(
                    drawing,
                    0,
                    0,
                    Color(switch (part) {
                      'k' => 0xFF000000,
                      'w' => 0xFFFFFFFF,
                      'g' => 0xFF808080,
                      's' => 0xFFA6CAF0,
                      'm' => 0xFF008080,
                      _ => 0xFF004040,
                    }),
                  );
                }
              },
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
          win95Padding(
            context,
            win95Label(
              context,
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
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
