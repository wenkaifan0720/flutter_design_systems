import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../grid/canvas.dart';
import '../theme/theme.dart';

/// A drawing in several colours, such as the folder of a project, in whole
/// pixels.
///
/// ```dart
/// const Win95Picture(Win95Pictures.folder)
/// ```
///
/// It is 32 pixels wide and high for the drawings of [Win95Pictures]: the picture
/// of a [Win95MessageBox] or a [Win95StatusView]. Use a [Win95Icon] beside words.
///
/// {@category Icons}
class Win95Picture extends StatelessWidget {
  /// Shows [picture].
  const Win95Picture(this.picture, {super.key, this.semanticLabel});

  /// The drawing, one of [Win95Pictures] or your own.
  final Win95PictureData picture;

  /// What a screen reader says for it; null when the text beside it says it.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final isDark = Win95Theme.of(context).colors.isDark;
    final times = Win95PictureTimes.of(context);
    final layers = picture._layers;
    final Win95Bitmap(:width, :height) = layers.values.first;
    return Semantics(
      label: semanticLabel,
      image: semanticLabel != null ? true : null,
      child: Win95Paint(
        size: (width * times, height * times),
        painter: (canvas) {
          for (final MapEntry(key: letter, value: bitmap) in layers.entries) {
            canvas.bitmap(
              bitmap,
              0,
              0,
              picture._colorOf(letter, isDark: isDark),
              times: times,
              directional: picture.matchTextDirection,
            );
          }
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Win95PictureData>('picture', picture))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// The drawing of a [Win95Picture].
///
/// {@category Icons}
@immutable
class Win95PictureData {
  /// The drawing [rows], with a letter for the colour of each pixel and a dot
  /// where there is none.
  ///
  /// `k` is black, `w` white, `s` dark grey, `g` light grey, `n` navy, `b` blue,
  /// `t` teal, `e` green, `r` red, `y` yellow and `o` brown. [colors] has those of
  /// other letters, or others for these.
  const Win95PictureData(
    this.rows, {
    this.colors = const {},
    this.matchTextDirection = false,
  });

  /// The rows, from top to bottom, all of the same length.
  final List<String> rows;

  /// The colours of letters.
  final Map<String, Color> colors;

  /// Whether it is the other way round where the text runs from right to left.
  final bool matchTextDirection;

  static final Expando<Map<String, Win95Bitmap>> _drawings = Expando();

  Map<String, Win95Bitmap> get _layers =>
      _drawings[this] ??= Win95Bitmap.layers(rows);

  // On a dark surface a dark blue and the greys are lighter.
  Color _colorOf(String letter, {required bool isDark}) =>
      colors[letter] ??
      switch (letter) {
        'w' => const Color(0xFFFFFFFF),
        's' => isDark ? const Color(0xFF9A9A9E) : const Color(0xFF808080),
        'g' => const Color(0xFFC0C0C0),
        'n' => isDark ? const Color(0xFF4D86FF) : const Color(0xFF000080),
        'b' => isDark ? const Color(0xFF4D86FF) : const Color(0xFF0000FF),
        't' => const Color(0xFF008080),
        'e' => const Color(0xFF00A000),
        'r' => const Color(0xFFE00000),
        'y' => const Color(0xFFFFE680),
        'o' => const Color(0xFF806000),
        _ => const Color(0xFF000000),
      };
}

/// Pictures that many apps need, 32 pixels wide and high. Draw the others as a
/// [Win95PictureData].
///
/// {@category Icons}
abstract final class Win95Pictures {
  /// A folder.
  static const Win95PictureData folder = Win95PictureData([
    '................................',
    '................................',
    '................................',
    '................................',
    '................................',
    '...ooooooooooo..................',
    '..owwwwwwwwwwwo.................',
    '..owwwwwwwwwwwo.................',
    '..ooooooooooooooooooooooooooo...',
    '..owwwwwwwwwwwwwwwwwwwwwwwwwok..',
    '..owyyyyyyyyyyyyyyyyyyyyyyyyok..',
    '..owyyyyyyyyyyyyyyyyyyyyyyyyok..',
    '..oooooooooooooooooooooooooook..',
    '..owwwwwwwwwwwwwwwwwwwwwwwwwok..',
    '..owyyyyyyyyyyyyyyyyyyyyyyyyok..',
    '..owyyyyyyyyyyyyyyyyyyyyyyyyok..',
    '..owyyyyyyyyyyyyyyyyyyyyyyyyok..',
    '..owyyyyyyyyyyyyyyyyyyyyyyyyok..',
    '..owyyyyyyyyyyyyyyyyyyyyyyyyok..',
    '..owyyyyyyyyyyyyyyyyyyyyyyyyok..',
    '..owyyyyyyyyyyyyyyyyyyyyyyyyok..',
    '..owyyyyyyyyyyyyyyyyyyyyyyyyok..',
    '..owyyyyyyyyyyyyyyyyyyyyyyyyok..',
    '..owyyyyyyyyyyyyyyyyyyyyyyyyok..',
    '..owyyyyyyyyyyyyyyyyyyyyyyyyok..',
    '..oooooooooooooooooooooooooook..',
    '...kkkkkkkkkkkkkkkkkkkkkkkkkkk..',
    '................................',
    '................................',
    '................................',
    '................................',
    '................................',
  ]);

  /// A page with text on it.
  static const Win95PictureData file = Win95PictureData([
    '................................',
    '................................',
    '......kkkkkkkkkkkkkkk...........',
    '......kwwwwwwwwwwwwwkwk.........',
    '......kwwwwwwwwwwwwwkgwk........',
    '......kwwwwwwwwwwwwwkggwk.......',
    '......kwwwwwwwwwwwwwkgggwk......',
    '......kwwwssssssswwwkggggwk.....',
    '......kwwwwwwwwwwwwwkggggggk....',
    '......kwwwwwwwwwwwwwkkkkkkk.....',
    '......kwwwssssssswwwwwwwwwks....',
    '......kwwwwwwwwwwwwwwwwwwwks....',
    '......kwwwwwwwwwwwwwwwwwwwks....',
    '......kwwwssssssssssssswwwks....',
    '......kwwwwwwwwwwwwwwwwwwwks....',
    '......kwwwwwwwwwwwwwwwwwwwks....',
    '......kwwwssssssssssssswwwks....',
    '......kwwwwwwwwwwwwwwwwwwwks....',
    '......kwwwwwwwwwwwwwwwwwwwks....',
    '......kwwwssssssssssssswwwks....',
    '......kwwwwwwwwwwwwwwwwwwwks....',
    '......kwwwwwwwwwwwwwwwwwwwks....',
    '......kwwwssssssssssssswwwks....',
    '......kwwwwwwwwwwwwwwwwwwwks....',
    '......kwwwwwwwwwwwwwwwwwwwks....',
    '......kwwwsssssssswwwwwwwwks....',
    '......kwwwwwwwwwwwwwwwwwwwks....',
    '......kwwwwwwwwwwwwwwwwwwwks....',
    '......kwwwwwwwwwwwwwwwwwwwks....',
    '......kkkkkkkkkkkkkkkkkkkkks....',
    '.......sssssssssssssssssssss....',
    '................................',
  ]);

  /// A tray with a page in it, for what has come in.
  static const Win95PictureData inbox = Win95PictureData([
    '................................',
    '................................',
    '........kkkkkkkkkkkkkkkk........',
    '........kwwwwwwwwwwwwwwk........',
    '........kwwwwwwwwwwwwwwk........',
    '........kwwssssssswwwwwk........',
    '........kwwwwwwwwwwwwwwk........',
    '........kwwwwwwwwwwwwwwk........',
    '........kwwsssssssssswwk........',
    '........kwwwwwwwwwwwwwwk........',
    '........kwwwwwwwwwwwwwwk........',
    '........kwwsssssssssswwk........',
    '........kwwwwwwwwwwwwwwk........',
    '........kwwwwwwwwwwwwwwk........',
    '......kskwwsssssssssswwksk......',
    '.....ksskwwwwwwwwwwwwwwkssk.....',
    '....kssskwwwwwwwwwwwwwwksssk....',
    '...ksssskwwwwwwwwwwwwwwkssssk...',
    '..kssssskwwwwwwwwwwwwwwksssssk..',
    '.kkkkkkkkkkksssssssskkkkkkkkkkk.',
    '.kwwwwwwwwwksssssssskwwwwwwwwwks',
    '.kwggggggggksssssssskggggggggsks',
    '.kwggggggggkkkkkkkkkkggggggggsks',
    '.kwggggggggggggggggggggggggggsks',
    '.kwggggggggggggggggggggggggggsks',
    '.kwggggggggggggggggggggggggggsks',
    '.kwggggggggggggggggggggggggggsks',
    '.kwsssssssssssssssssssssssssssks',
    '.kkkkkkkkkkkkkkkkkkkkkkkkkkkkkks',
    '..ssssssssssssssssssssssssssssss',
    '................................',
    '................................',
  ]);
}

/// How many pixels wide each pixel of the [Win95Picture]s in [child] is.
class Win95PictureTimes extends InheritedWidget {
  /// Draws the pictures in [child] [times] as large.
  const Win95PictureTimes({
    super.key,
    required this.times,
    required super.child,
  });

  /// The number of pixels.
  final int times;

  /// That of the nearest one, or 1.
  static int of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Win95PictureTimes>()?.times ??
      1;

  @override
  bool updateShouldNotify(Win95PictureTimes old) => times != old.times;
}
