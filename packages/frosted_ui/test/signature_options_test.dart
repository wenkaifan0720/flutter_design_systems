// Each signature option of Frosted's on a handful of parts over the
// backdrop, by day and by night: the options sheet (goldens/options). An
// untouched theme is first, so each option reads against the look as it
// ships. Bevelled corners are past Frosted's laws (glass is moulded, never
// cut): they stand here and in the rebrand test, never in a preset. Motion
// moves nothing a still frame shows; the presets carry it.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:leak_tracker_flutter_testing/leak_tracker_flutter_testing.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'gallery_support.dart';

final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

RawShapeScheme _corners(
  double factor, {
  RawCornerStyle style = RawCornerStyle.round,
}) => FrostedThemeData.defaultShapeScheme.copyWith(
  corners: FrostedThemeData.defaultShapeScheme.corners
      .scaled(factor)
      .copyWith(style: style),
);

/// A picture painted here for the image backdrop: a dusk over hills.
late final MemoryImage _picture;

/// A light picture painted here: a pale morning, light enough by night that
/// the page's words take the day's ink over it.
late final MemoryImage _lightPicture;

Future<MemoryImage> _paintLightPicture() async {
  const size = Size(420, 640);
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(
    Offset.zero & size,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFF7F1E6), Color(0xFFE4EDF8), Color(0xFFF4E4EC)],
      ).createShader(Offset.zero & size),
  );
  canvas.drawCircle(
    const Offset(320, 180),
    140,
    Paint()..color = const Color(0xFFFFF7E0),
  );
  final image = await recorder.endRecording().toImage(
    size.width.toInt(),
    size.height.toInt(),
  );
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return MemoryImage(bytes!.buffer.asUint8List());
}

Future<MemoryImage> _paintPicture() async {
  const size = Size(420, 640);
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(
    Offset.zero & size,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF2B3A67), Color(0xFFE07A5F), Color(0xFFF2CC8F)],
      ).createShader(Offset.zero & size),
  );
  for (final (dx, dy, r, c) in const [
    (60.0, 560.0, 220.0, Color(0xFF3D405B)),
    (360.0, 600.0, 260.0, Color(0xFF81B29A)),
  ]) {
    canvas.drawCircle(Offset(dx, dy), r, Paint()..color = c);
  }
  final image = await recorder.endRecording().toImage(
    size.width.toInt(),
    size.height.toInt(),
  );
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return MemoryImage(bytes!.buffer.asUint8List());
}

typedef _Option = ({
  String id,
  FrostedThemeData Function(FrostedThemeData theme) apply,
});

final _options = <_Option>[
  (id: 'default', apply: (t) => t),
  (
    id: 'accent_teal',
    apply: (t) => FrostedThemeData.from(
      accent: const Color(0xFF0B7D8C),
      brightness: t.brightness,
    ),
  ),
  (
    id: 'thickness_ultra_thin',
    apply: (t) => t.copyWith(thickness: FrostedGlassThickness.ultraThin),
  ),
  (
    id: 'thickness_ultra_thick',
    apply: (t) => t.copyWith(thickness: FrostedGlassThickness.ultraThick),
  ),
  (id: 'opaque_materials', apply: (t) => t.copyWith(opaqueMaterials: true)),
  (id: 'grain_fine', apply: (t) => t.copyWith(grain: FrostedGrain.fine)),
  (id: 'grain_coarse', apply: (t) => t.copyWith(grain: FrostedGrain.coarse)),
  (id: 'rim_none', apply: (t) => t.copyWith(rim: FrostedRim.none)),
  (
    id: 'rim_bright_wide',
    apply: (t) => t.copyWith(rim: const FrostedRim(width: 1.5, strength: 1.6)),
  ),
  (
    id: 'rim_from_upper_left',
    apply: (t) => t.copyWith(rim: const FrostedRim(angle: -40)),
  ),
  (
    id: 'lights_0.4',
    apply: (t) => t.copyWith(lights: t.lights.copyWith(strength: 0.4)),
  ),
  (
    id: 'backdrop_plain',
    apply: (t) => t.copyWith(backdrop: const FrostedBackdrop.plain()),
  ),
  (
    id: 'backdrop_night',
    apply: (t) => t.copyWith(backdrop: const FrostedBackdrop.night()),
  ),
  // The thinnest glass over the night sky: its blur still softens every star
  // behind a word.
  (
    id: 'backdrop_night_ultra_thin',
    apply: (t) => t.copyWith(
      backdrop: const FrostedBackdrop.night(),
      thickness: FrostedGlassThickness.ultraThin,
    ),
  ),
  (
    id: 'backdrop_decoration',
    apply: (t) => t.copyWith(
      backdrop: FrostedBackdrop.decoration(
        BoxDecoration(
          gradient: SweepGradient(
            center: const Alignment(-0.4, -0.6),
            colors: [
              t.lights.lilac,
              t.lights.rose,
              t.lights.peach,
              t.lights.lilac,
            ],
          ),
        ),
      ),
    ),
  ),
  (
    id: 'backdrop_image',
    apply: (t) => t.copyWith(backdrop: FrostedBackdrop.image(_picture)),
  ),
  // By night the words straight on the page take the day's ink over it.
  (
    id: 'backdrop_image_light',
    apply: (t) => t.copyWith(backdrop: FrostedBackdrop.image(_lightPicture)),
  ),
  (id: 'corners_x0.5', apply: (t) => t.copyWith(shapeScheme: _corners(0.5))),
  (id: 'corners_x1.5', apply: (t) => t.copyWith(shapeScheme: _corners(1.5))),
  (
    id: 'corners_continuous_x1.25',
    apply: (t) => t.copyWith(
      shapeScheme: _corners(1.25, style: RawCornerStyle.continuous),
    ),
  ),
  (
    id: 'corners_bevel_x1.5_off_law',
    apply: (t) =>
        t.copyWith(shapeScheme: _corners(1.5, style: RawCornerStyle.bevel)),
  ),
  (
    id: 'density_compact',
    apply: (t) => t.copyWith(density: FrostedDensity.compact),
  ),
  (
    id: 'density_roomy',
    apply: (t) =>
        t.copyWith(density: const FrostedDensity(horizontal: 1, vertical: 1)),
  ),
  (
    id: 'one_face',
    apply: (t) => t.copyWith(displayTypeface: FrostedThemeData.defaultTypeface),
  ),
];

class _Specimen extends StatelessWidget {
  const _Specimen();

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    return FrostedScaffold(
      topBar: const FrostedAppBar(title: Text('Trips')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Row(
            spacing: 8,
            children: [
              FrostedButton(
                icon: const Icon(LucideIcons.plus),
                onPressed: () {},
                child: const Text('Book'),
              ),
              FrostedButton.glass(onPressed: () {}, child: const Text('Later')),
              const Spacer(),
              FrostedSwitch(
                value: true,
                semanticLabel: 'Alerts',
                onChanged: (_) {},
              ),
            ],
          ),
          FrostedTextField(
            labelText: 'Where to',
            hintText: 'A city or a place',
            onChanged: (_) {},
          ),
          FrostedTabBar(
            tabs: const [Text('Upcoming'), Text('Past'), Text('Saved')],
            selectedIndex: 1,
            onChanged: (_) {},
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (i, word) in const ['Sea', 'Hills', 'City'].indexed)
                FrostedChip(Text(word), selected: i == 1, onPressed: () {}),
            ],
          ),
          FrostedListSection(
            rows: [
              for (final (i, (word, meta)) in const [
                ('Lisbon', 'May 2 to 9'),
                ('Kyoto', 'Oct 14 to 24'),
              ].indexed)
                FrostedListTile(
                  leading: const Icon(LucideIcons.plane),
                  title: Text(word),
                  meta: Text(meta),
                  trailing: Text(
                    i == 0 ? r'$840' : r'$2,310',
                    style: t.textTheme.bodyLarge,
                  ),
                  selected: i == 1,
                  onPressed: () {},
                ),
            ],
          ),
          FrostedSegmentedButton<int>(
            label: 'Seat',
            segments: const [
              FrostedButtonSegment(0, Text('Aisle')),
              FrostedButtonSegment(1, Text('Window')),
              FrostedButtonSegment(2, Text('Any')),
            ],
            value: 1,
            onChanged: (_) {},
          ),
        ],
      ),
    );
  }
}

void main() {
  setUpAll(() async {
    await frostedLoadFonts();
    await loadBundledFonts();
    _picture = await _paintPicture();
    _lightPicture = await _paintLightPicture();
  });

  test('every option changes the theme', () {
    for (final b in Brightness.values) {
      final own = FrostedThemeData.opal(b);
      for (final o in _options.skip(1)) {
        expect(o.apply(own), isNot(own), reason: o.id);
      }
    }
  });

  final untracked = LeakTesting.settings.withIgnoredAll();

  for (final option in _options) {
    for (final brightness in Brightness.values) {
      final name = '${option.id}_${brightness.name}';
      testWidgets(
        '${option.id} by ${brightness.name} matches its golden',
        skip: !_recorded,
        tags: const ['goldens'],
        experimentalLeakTesting: untracked,
        (tester) async {
          debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
          debugDisableShadows = false;
          try {
            tester.view.physicalSize = const Size(420, 640);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.reset);
            final theme = option.apply(FrostedThemeData.opal(brightness));
            await tester.pumpWidget(
              FrostedApp(
                debugShowCheckedModeBanner: false,
                theme: theme,
                darkTheme: theme,
                brightness: brightness,
                home: const _Specimen(),
              ),
            );
            if (theme.backdrop.image case final image?) {
              await tester.runAsync(
                () => precacheImage(
                  image,
                  tester.element(find.byType(_Specimen)),
                ),
              );
              // The page measures the picture's light once it is decoded,
              // and inks the words on it by that.
              await tester.pump();
              await tester.runAsync(
                () => Future<void>.delayed(const Duration(milliseconds: 200)),
              );
            }
            await settle(tester);
            await expectLater(
              find.byType(WidgetsApp).first,
              matchesGoldenFile('goldens/options/$name.png'),
            );
          } finally {
            debugDisableShadows = true;
            debugDefaultTargetPlatformOverride = null;
          }
        },
      );
    }
  }
}
