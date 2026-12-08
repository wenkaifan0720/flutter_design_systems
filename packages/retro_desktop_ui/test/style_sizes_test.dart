// The 12-01 rule: an app's size and shape reach every control's face, by the style parameter and by the part's theme
// slot; a small box keeps the touch floor's target (40); right to left draws the same face mirrored.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import 'support/plain_page.dart';

const _ground = Color(0xFFFF00FF);
const _shot = Key('shot');
const _part = Key('part');

typedef _Family = ({
  String name,
  bool choice,
  Size fixed,
  RetroDesktopThemeData Function(RetroDesktopThemeData t, RetroDesktopStyle s)
  theme,
  Widget Function(RetroDesktopStyle? style) build,
});

final List<_Family> _families = [
  (
    name: 'checkbox',
    choice: true,
    fixed: const Size.square(28),
    theme: (t, s) => t.copyWith(checkboxTheme: s),
    build: (s) => RetroDesktopCheckbox(
      value: true,
      onChanged: (_) {},
      semanticLabel: 'Done',
      style: s,
    ),
  ),
  (
    name: 'radio',
    choice: true,
    fixed: const Size.square(28),
    theme: (t, s) => t.copyWith(radioTheme: s),
    build: (s) => RetroDesktopRadioGroup<String>(
      labelText: 'Appearance',
      value: 'day',
      options: const [
        RetroDesktopRadio('day', 'Day'),
        RetroDesktopRadio('night', 'Night'),
      ],
      onChanged: (_) {},
      style: s,
    ),
  ),
  (
    name: 'switch',
    choice: true,
    fixed: const Size(60, 32),
    theme: (t, s) => t.copyWith(switchTheme: s),
    build: (s) => RetroDesktopSwitch(
      value: true,
      semanticLabel: 'Sync',
      onChanged: (_) {},
      style: s,
    ),
  ),
  (
    name: 'button',
    choice: false,
    fixed: const Size.fromHeight(32),
    theme: (t, s) => t.copyWith(buttonTheme: s),
    build: (s) =>
        RetroDesktopButton(const Text('Save'), onPressed: () {}, style: s),
  ),
  (
    name: 'icon button',
    choice: false,
    fixed: const Size.fromHeight(32),
    theme: (t, s) => t.copyWith(iconButtonTheme: s),
    build: (s) => RetroDesktopIconButton(
      const Icon(RetroDesktopGlyphs.tag),
      semanticLabel: 'Tag',
      onPressed: () {},
      style: s,
    ),
  ),
  (
    name: 'text field',
    choice: false,
    fixed: const Size.fromHeight(48),
    theme: (t, s) => t.copyWith(textFieldTheme: s),
    build: (s) => SizedBox(
      width: 240,
      child: RetroDesktopTextField(hintText: 'Search', style: s),
    ),
  ),
  (
    name: 'select',
    choice: false,
    fixed: const Size.fromHeight(48),
    theme: (t, s) => t.copyWith(optionTheme: s),
    build: (s) => SizedBox(
      width: 240,
      child: RetroDesktopSelect<String>(
        value: 'name',
        options: const [
          RetroDesktopOption('name', 'Name'),
          RetroDesktopOption('date', 'Date'),
        ],
        onChanged: (_) {},
        style: s,
      ),
    ),
  ),
  (
    name: 'chip',
    choice: false,
    fixed: const Size.fromHeight(32),
    theme: (t, s) => t.copyWith(chipTheme: s),
    build: (s) =>
        RetroDesktopChip(const Text('walnut'), onPressed: () {}, style: s),
  ),
  (
    name: 'tag',
    choice: false,
    fixed: const Size.fromHeight(32),
    theme: (t, s) => t.copyWith(tagTheme: s),
    build: (s) => RetroDesktopTag(const Text('Draft'), style: s),
  ),
  (
    name: 'tabs',
    choice: false,
    fixed: const Size.fromHeight(32),
    theme: (t, s) => t.copyWith(tabBarTheme: s),
    build: (s) => SizedBox(
      width: 320,
      child: RetroDesktopTabBar(
        semanticLabel: 'Settings',
        tabs: const [Text('Today'), Text('Later')],
        onChanged: (_) {},
        style: s,
      ),
    ),
  ),
  (
    name: 'segments',
    choice: false,
    fixed: const Size.fromHeight(32),
    theme: (t, s) => t.copyWith(segmentedButtonTheme: s),
    build: (s) => RetroDesktopSegmentedButton<String>(
      label: const Text('View'),
      value: 'list',
      segments: const [
        RetroDesktopButtonSegment('list', 'List'),
        RetroDesktopButtonSegment('grid', 'Grid'),
      ],
      onChanged: (_) {},
      style: s,
    ),
  ),
  (
    name: 'slider',
    choice: false,
    fixed: const Size.fromHeight(32),
    theme: (t, s) => t.copyWith(sliderTheme: s),
    build: (s) => SizedBox(
      width: 260,
      child: RetroDesktopSlider(
        label: const Text('Volume'),
        value: .5,
        onChanged: (_) {},
        style: s,
      ),
    ),
  ),
  (
    name: 'avatar',
    choice: false,
    fixed: const Size.square(32),
    theme: (t, s) => t.copyWith(avatarTheme: s),
    build: (s) => RetroDesktopAvatar('AL', name: 'Alex Lee', style: s),
  ),
  (
    name: 'badge',
    choice: false,
    fixed: const Size.fromHeight(32),
    theme: (t, s) => t.copyWith(badgeTheme: s),
    build: (s) => RetroDesktopBadge(3, semanticLabel: 'Unread', style: s),
  ),
  (
    name: 'steps',
    choice: false,
    fixed: const Size.fromHeight(12),
    theme: (t, s) => t.copyWith(progressTheme: s),
    build: (s) => SizedBox(
      width: 320,
      child: RetroDesktopStepProgress(
        count: 4,
        currentStep: 1,
        name: 'Install',
        style: s,
      ),
    ),
  ),
  (
    name: 'rating',
    choice: false,
    fixed: const Size.fromHeight(32),
    theme: (t, s) => t.copyWith(ratingTheme: s),
    build: (s) => RetroDesktopRating(
      semanticLabel: 'Rating',
      value: 3,
      onChanged: (_) {},
      style: s,
    ),
  ),
];

// The families that are one face alone, measured by what they draw.
const _single = {
  'checkbox',
  'switch',
  'button',
  'icon button',
  'text field',
  'select',
  'chip',
  'tag',
  'avatar',
  'badge',
};

// A size every family shows plainly: a choice's box 28 square, a control 32 high (its words' own width).
RetroDesktopStyle _sized(_Family f) =>
    RetroDesktopStyle(fixedSize: WidgetStatePropertyAll(f.fixed));

const _round = RetroDesktopStyle(
  borderRadius: WidgetStatePropertyAll(BorderRadius.all(Radius.circular(12))),
  side: WidgetStatePropertyAll(BorderSide(width: 2)),
);

Widget _host(
  Widget child, {
  RetroDesktopThemeData? theme,
  TextDirection direction = TextDirection.ltr,
  TargetPlatform platform = TargetPlatform.macOS,
}) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: retroDesktopPages,
  debugShowCheckedModeBanner: false,
  builder: (context, app) => RawPlatformScope(platform: platform, child: app!),
  home: RetroDesktopTheme(
    data: theme ?? RetroDesktopThemeData.classic(),
    child: Directionality(
      textDirection: direction,
      child: ColoredBox(
        color: _ground,
        child: Center(
          child: RepaintBoundary(
            key: _shot,
            child: ColoredBox(
              color: _ground,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: KeyedSubtree(key: _part, child: child),
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

Future<(ByteData, int, int)> _pixels(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_shot),
  );
  final shot = await tester.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = await image.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    );
    final out = (bytes!, image.width, image.height);
    image.dispose();
    return out;
  });
  return shot!;
}

// The drawing's bounds: every pixel off the ground.
Rect _drawn((ByteData, int, int) shot) {
  final (bytes, w, h) = shot;
  var l = w, t = h, r = -1, b = -1;
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final i = (y * w + x) * 4;
      final ground =
          bytes.getUint8(i) == 0xFF &&
          bytes.getUint8(i + 1) == 0x00 &&
          bytes.getUint8(i + 2) == 0xFF;
      if (ground) continue;
      if (x < l) l = x;
      if (x > r) r = x;
      if (y < t) t = y;
      if (y > b) b = y;
    }
  }
  return r < 0
      ? Rect.zero
      : Rect.fromLTRB(l.toDouble(), t.toDouble(), r + 1.0, b + 1.0);
}

bool _same((ByteData, int, int) a, (ByteData, int, int) b) {
  if (a.$2 != b.$2 || a.$3 != b.$3) return false;
  final x = a.$1.buffer.asUint8List(a.$1.offsetInBytes, a.$1.lengthInBytes);
  final y = b.$1.buffer.asUint8List(b.$1.offsetInBytes, b.$1.lengthInBytes);
  for (var i = 0; i < x.length; i++) {
    if (x[i] != y[i]) return false;
  }
  return true;
}

void main() {
  setUp(() {});

  Future<(ByteData, int, int)> shoot(
    WidgetTester tester,
    Widget part, {
    RetroDesktopThemeData? theme,
    TextDirection direction = TextDirection.ltr,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 600);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_host(part, theme: theme, direction: direction));
    await tester.pumpAndSettle();
    return _pixels(tester);
  }

  for (final f in _families) {
    group(f.name, () {
      testWidgets(
        "an app's fixed size changes the face, by parameter and by theme",
        (tester) async {
          final own = await shoot(tester, f.build(null));
          final byParameter = await shoot(tester, f.build(_sized(f)));
          final base = RetroDesktopThemeData.classic();
          final byTheme = await shoot(
            tester,
            f.build(null),
            theme: f.theme(base, _sized(f)),
          );
          final seen =
              'own ${_drawn(own)}, by parameter ${_drawn(byParameter)}, by theme ${_drawn(byTheme)}';
          expect(
            _same(own, byParameter),
            isFalse,
            reason: 'style: fixedSize drew nothing new; $seen',
          );
          expect(
            _same(own, byTheme),
            isFalse,
            reason: 'theme fixedSize drew nothing new; $seen',
          );
          expect(
            _same(byParameter, byTheme),
            isTrue,
            reason: 'the parameter and the theme draw alike; $seen',
          );
          // A part that is one face alone draws at the size fixed.
          if (_single.contains(f.name)) {
            final drawn = _drawn(byParameter);
            if (f.fixed.height.isFinite) {
              expect(drawn.height, f.fixed.height, reason: seen);
            }
            if (f.fixed.width.isFinite) {
              expect(drawn.width, f.fixed.width, reason: seen);
            }
          }
        },
      );

      testWidgets(
        "an app's shape and side change the face, by parameter and by theme",
        (tester) async {
          final own = await shoot(tester, f.build(null));
          final byParameter = await shoot(tester, f.build(_round));
          final byTheme = await shoot(
            tester,
            f.build(null),
            theme: f.theme(RetroDesktopThemeData.classic(), _round),
          );
          expect(
            _same(own, byParameter),
            isFalse,
            reason: 'style: shape drew nothing new',
          );
          expect(
            _same(own, byTheme),
            isFalse,
            reason: 'theme shape drew nothing new',
          );
        },
      );

      testWidgets('right to left draws the same size', (tester) async {
        final ltr = _drawn(await shoot(tester, f.build(_sized(f))));
        final rtl = _drawn(
          await shoot(tester, f.build(_sized(f)), direction: TextDirection.rtl),
        );
        expect(rtl.size, ltr.size);
      });
    });
  }

  for (final f in _families.where((f) => f.choice)) {
    testWidgets('a ${f.name} keeps a 40 target under a finger at a 24 box', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(800, 600);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _host(
          f.build(
            const RetroDesktopStyle(
              fixedSize: WidgetStatePropertyAll(Size.square(24)),
            ),
          ),
          platform: TargetPlatform.android,
        ),
      );
      await tester.pumpAndSettle();
      final target = tester.getSize(find.byKey(_part));
      expect(target.height, greaterThanOrEqualTo(40));
      expect(target.width, greaterThanOrEqualTo(40));
      // A style's tap target size raises the reach, never lowers it under the floor.
      await tester.pumpWidget(
        _host(
          f.build(
            const RetroDesktopStyle(
              fixedSize: WidgetStatePropertyAll(Size.square(24)),
              tapTargetSize: Size.zero,
            ),
          ),
          platform: TargetPlatform.android,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byKey(_part)).height,
        greaterThanOrEqualTo(40),
      );
    });
  }
}
