/// Media placeholders, pending, loaded and failed images, shape masks and
/// avatar semantics.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:material_expressive_ui/src/material_expressive/internal/tokens/list_tokens.g.dart';

final ExpressiveThemeData _theme = ExpressiveThemeData.baseline(
  Brightness.light,
);

/// A 1×1 PNG: a picture the engine decodes.
final Uint8List _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
);

/// A picture that never arrives, as on a slow network.
class _PendingImage extends ImageProvider<_PendingImage> {
  const _PendingImage();

  @override
  Future<_PendingImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<_PendingImage>(this);

  @override
  ImageStreamCompleter loadImage(
    _PendingImage key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(Completer<ImageInfo>().future);
}

/// A picture that fails to load, as offline.
class _BrokenImage extends ImageProvider<_BrokenImage> {
  const _BrokenImage();

  @override
  Future<_BrokenImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<_BrokenImage>(this);

  @override
  ImageStreamCompleter loadImage(
    _BrokenImage key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(
    Future<ImageInfo>.error(StateError('offline')),
  );
}

/// [child] themed, in a text direction.
Widget _themed(Widget child) => Directionality(
  textDirection: TextDirection.ltr,
  child: ExpressiveTheme(data: _theme, child: child),
);

/// A 100dp [ExpressiveMedia] showing [image], with a text placeholder.
Widget _media(ImageProvider image) => _themed(
  Center(
    child: SizedBox(
      width: 100,
      height: 100,
      child: ExpressiveMedia(
        image: image,
        placeholder: const Text('placeholder'),
      ),
    ),
  ),
);

/// Pumps until [done] or 50 rounds, letting the engine decode between them.
Future<void> _decode(WidgetTester tester, bool Function() done) async {
  for (var i = 0; i < 50 && !done(); i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
  }
}

/// [testWidgets] that lets go of the images it loaded before it ends. The
/// image cache keeps a loaded image alive past the widget that showed it, as
/// an app's does, and lets go of a cleared one only at the next frame. A
/// file-level tearDown clears the cache after the test's last frame, so the
/// image stayed undisposed whenever its test ran last (alone, or last in a
/// shard), and leak tracking failed the file in tearDownAll. This clears the
/// cache inside the test and pumps the frame that lets the image go.
void _imageTest(String description, WidgetTesterCallback body) {
  testWidgets(description, (tester) async {
    try {
      await body(tester);
    } finally {
      PaintingBinding.instance.imageCache
        ..clear()
        ..clearLiveImages();
      await tester.pump();
    }
  });
}

void main() {
  _imageTest(
    'a face pile reserves space for its remaining count at narrow widths',
    (tester) async {
      await tester.pumpWidget(
        _themed(
          const Center(
            child: SizedBox(
              width: 120,
              child: ExpressiveAvatarGroup(
                members: [
                  ExpressiveAvatarGroupMember('Ada Kim'),
                  ExpressiveAvatarGroupMember('Noor Ali'),
                  ExpressiveAvatarGroupMember('Sam Reed'),
                  ExpressiveAvatarGroupMember('Jo Wu'),
                ],
                total: 9,
              ),
            ),
          ),
        ),
      );
      final count = find.byWidgetPredicate(
        (w) => w is Text && (w.data ?? '').startsWith('+'),
      );
      expect(count, findsOneWidget);
      final pile = tester.getRect(find.byType(ExpressiveAvatarGroup));
      expect(pile.width, lessThanOrEqualTo(120));
      expect(pile.contains(tester.getRect(count).center), isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  _imageTest('alignment and fit reach the picture', (tester) async {
    await tester.pumpWidget(
      _themed(
        const Center(
          child: SizedBox(
            width: 100,
            height: 100,
            child: ExpressiveMedia(
              // A picture still on its way: the test reads the widget, so no
              // decode is left running past its end.
              image: _PendingImage(),
              aspectRatio: 4 / 3,
              fit: BoxFit.contain,
              alignment: Alignment.bottomCenter,
            ),
          ),
        ),
      ),
    );
    final image = tester.widget<Image>(find.byType(Image));
    expect(image.alignment, Alignment.bottomCenter);
    expect(image.fit, BoxFit.contain);
  });

  group('ExpressiveMedia image', () {
    _imageTest('a pending image shows the placeholder', (tester) async {
      await tester.pumpWidget(_media(const _PendingImage()));
      await tester.pump();
      expect(find.text('placeholder'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    _imageTest('a loaded image replaces the placeholder', (tester) async {
      await tester.pumpWidget(_media(MemoryImage(_png)));
      await _decode(tester, () => find.text('placeholder').evaluate().isEmpty);
      expect(find.text('placeholder'), findsNothing);
      expect(tester.widget<RawImage>(find.byType(RawImage)).image, isNotNull);
      await tester.pumpWidget(const SizedBox());
      expect(tester.takeException(), isNull);
    });

    _imageTest('a failed image keeps the placeholder', (tester) async {
      await tester.pumpWidget(_media(const _BrokenImage()));
      await tester.pump();
      await tester.pump();
      expect(find.text('placeholder'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('ExpressiveMedia', () {
    _imageTest(
      'takes its ratio from the width, and is silent unless labelled',
      (tester) async {
        final semantics = tester.ensureSemantics();
        await tester.pumpWidget(
          _themed(
            const Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 320,
                child: Column(
                  children: <Widget>[
                    ExpressiveMedia(
                      key: ValueKey<String>('wide'),
                      aspectRatio: 16 / 9,
                      corner: ExpressiveCorner.extraLarge,
                      semanticLabel: 'The harbour',
                    ),
                    ExpressiveMedia(key: ValueKey<String>('free')),
                  ],
                ),
              ),
            ),
          ),
        );
        expect(
          tester.getSize(find.byKey(const ValueKey<String>('wide'))),
          const Size(320, 180),
        );
        // Unbounded height: square.
        expect(
          tester.getSize(find.byKey(const ValueKey<String>('free'))),
          const Size(320, 320),
        );
        expect(find.bySemanticsLabel('The harbour'), findsOneWidget);
        expect(find.byType(ExpressiveImagePlaceholder), findsNWidgets(2));
        semantics.dispose();
      },
    );

    _imageTest('masks by the corner scale', (tester) async {
      await tester.pumpWidget(
        _themed(
          const Center(
            child: SizedBox(
              width: 200,
              child: ExpressiveMedia(
                aspectRatio: 1,
                corner: ExpressiveCorner.extraLarge,
              ),
            ),
          ),
        ),
      );
      final clip = tester.widget<ClipPath>(find.byType(ClipPath));
      final border = (clip.clipper! as ShapeBorderClipper).shape;
      expect(border, _theme.shapes.corner(ExpressiveCorner.extraLarge));
    });

    _imageTest('a shaped image draws', (tester) async {
      await tester.pumpWidget(
        _themed(
          const Center(
            child: SizedBox(
              width: 96,
              child: ExpressiveMedia.shaped(
                shape: ExpressiveMaterialShape.cookie9Sided,
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        _themed(
          const Center(
            child: SizedBox(
              width: 96,
              child: ExpressiveMedia.shaped(
                shape: ExpressiveMaterialShape.cookie9Sided,
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      final clip = tester.widget<ClipPath>(find.byType(ClipPath));
      expect(
        (clip.clipper! as ShapeBorderClipper).shape,
        const ExpressiveMaterialShapeBorder(
          ExpressiveMaterialShape.cookie9Sided,
        ),
      );
      expect(tester.getSize(find.byType(ExpressiveMedia)), const Size(96, 96));
    });

    test('a placeholder tone is stable per seed', () {
      for (final seed in <String>['cover', 'mara', 'album-tide']) {
        expect(ExpressiveMediaTone.of(seed), ExpressiveMediaTone.of(seed));
      }
      final tones = <ExpressiveMediaTone>{
        for (var i = 0; i < 30; i++) ExpressiveMediaTone.of('picture-$i'),
      };
      expect(tones, ExpressiveMediaTone.values.toSet());
    });
  });

  group('ExpressiveAvatar', () {
    test('initials are the first letters of the first two words', () {
      expect(ExpressiveAvatar.initialsOf('Mara Quist'), 'MQ');
      expect(ExpressiveAvatar.initialsOf('  ada  lovelace byron '), 'AL');
      expect(ExpressiveAvatar.initialsOf('Cher'), 'C');
      expect(ExpressiveAvatar.initialsOf(''), '');
    });

    _imageTest('m is Material\'s list avatar: 40dp primaryContainer circle, '
        'initials in titleMedium onPrimaryContainer', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _themed(
          const Center(
            child: ExpressiveAvatar(
              name: 'Mara Quist',
              tone: ExpressiveMediaTone.primary,
            ),
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(ExpressiveAvatar)),
        const Size.square(ExpressiveListTokens.itemLeadingAvatarSize),
      );
      expect(ExpressiveListTokens.itemLeadingAvatarSize, 40);
      final box = tester.widget<ColoredBox>(
        find.descendant(
          of: find.byType(ExpressiveAvatar),
          matching: find.byType(ColoredBox),
        ),
      );
      expect(box.color, _theme.colors.primaryContainer);
      final text = tester.widget<Text>(find.text('MQ'));
      expect(text.style!.color, _theme.colors.onPrimaryContainer);
      expect(text.style!.fontSize, _theme.type.titleMedium.fontSize);
      // Material's full corner on a square, held as a circle: a person
      // stays round in every corner family.
      final clip = tester.widget<ClipPath>(find.byType(ClipPath));
      expect((clip.clipper! as ShapeBorderClipper).shape, const CircleBorder());
      expect(find.bySemanticsLabel('Mara Quist'), findsOneWidget);
      semantics.dispose();
    });

    _imageTest('sizes, icon and empty-name kinds, and the pending photo', (
      tester,
    ) async {
      await tester.pumpWidget(
        _themed(
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                for (final size in ExpressiveAvatarSize.values)
                  ExpressiveAvatar(
                    key: ValueKey<ExpressiveAvatarSize>(size),
                    name: 'Mara Quist',
                    size: size,
                  ),
                const ExpressiveAvatar(
                  name: 'Book club',
                  icon: Icon(ExpressiveSymbols.group),
                ),
                const ExpressiveAvatar(name: ''),
                const ExpressiveAvatar(
                  name: 'Theo Park',
                  image: _PendingImage(),
                ),
              ],
            ),
          ),
        ),
      );
      for (final (size, side) in <(ExpressiveAvatarSize, double)>[
        (ExpressiveAvatarSize.extraSmall, 24),
        (ExpressiveAvatarSize.small, 32),
        (ExpressiveAvatarSize.medium, 40),
        (ExpressiveAvatarSize.large, 56),
        (ExpressiveAvatarSize.extraLarge, 96),
      ]) {
        expect(
          tester.getSize(find.byKey(ValueKey<ExpressiveAvatarSize>(size))),
          Size.square(side),
        );
      }
      expect(find.byIcon(ExpressiveSymbols.group), findsOneWidget);
      expect(find.byIcon(ExpressiveSymbols.person), findsOneWidget);
      // The photo is pending: the initials stand in.
      expect(find.text('TP'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    _imageTest('a loaded photo stands in for the initials', (tester) async {
      await tester.pumpWidget(
        _themed(
          Center(
            child: ExpressiveAvatar(
              name: 'Theo Park',
              image: MemoryImage(_png),
            ),
          ),
        ),
      );
      await _decode(tester, () => find.text('TP').evaluate().isEmpty);
      expect(find.text('TP'), findsNothing);
      expect(tester.widget<RawImage>(find.byType(RawImage)).image, isNotNull);
      await tester.pumpWidget(const SizedBox());
      expect(tester.takeException(), isNull);
    });

    _imageTest('a failed photo keeps the initials', (tester) async {
      await tester.pumpWidget(
        _themed(
          const Center(
            child: ExpressiveAvatar(name: 'Theo Park', image: _BrokenImage()),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.text('TP'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    _imageTest('a row of compact avatars prints every name\'s initials at one '
        'size', (tester) async {
      // Compact density draws the 32dp avatar at 24dp, under its 14dp type:
      // the initials scale down, all by the scale the widest pair needs, so
      // a wide pair does not print smaller than its neighbours.
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: ExpressiveTheme(
            data: _theme.copyWith(density: ExpressiveDensity.compact),
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final who in const ['Maya Okafor', 'Sam Reyes', 'You'])
                    ExpressiveAvatar(
                      name: who,
                      size: ExpressiveAvatarSize.small,
                    ),
                ],
              ),
            ),
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(ExpressiveAvatar).first),
        const Size.square(24),
      );
      final heights = [
        for (final initials in ['MO', 'SR', 'Y'])
          tester.getRect(find.text(initials)).height,
      ];
      expect(heights[0], lessThan(tester.getSize(find.text('MO')).height));
      expect(heights[1], moreOrLessEquals(heights[0], epsilon: 0.01));
      expect(heights[2], moreOrLessEquals(heights[0], epsilon: 0.01));
    });

    _imageTest('a shaped avatar draws', (tester) async {
      await tester.pumpWidget(
        _themed(
          const Center(
            child: ExpressiveAvatar(
              name: 'Ines Okafor',
              shape: ExpressiveMaterialShape.cookie12Sided,
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
