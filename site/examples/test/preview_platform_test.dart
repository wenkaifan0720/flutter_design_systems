// The documentation's Phone and Desktop buttons choose the platform that an
// example is drawn for, whatever device the reader sits at.
import 'package:design_system_examples/components/slider/liquid_glass/set_volume.dart';
import 'package:design_system_examples/preview_platform.dart';

import 'dart:convert';
import 'dart:io';

import 'package:design_system_examples/components/button/ant/save_draft.dart'
    as ant_button;
import 'package:design_system_examples/components/button/appliance/save_draft.dart'
    as appliance_button;
import 'package:design_system_examples/components/button/brutal/save_draft.dart'
    as brutal_button;
import 'package:design_system_examples/components/button/carbon/save_draft.dart'
    as carbon_button;
import 'package:design_system_examples/components/button/civic/save_draft.dart'
    as civic_button;
import 'package:design_system_examples/components/button/clay/save_draft.dart'
    as clay_button;
import 'package:design_system_examples/components/button/comic/save_draft.dart'
    as comic_button;
import 'package:design_system_examples/components/button/cyberdeck/save_draft.dart'
    as cyberdeck_button;
import 'package:design_system_examples/components/button/fluent2/save_draft.dart'
    as fluent2_button;
import 'package:design_system_examples/components/button/frosted/save_draft.dart'
    as frosted_button;
import 'package:design_system_examples/components/button/gloss/save_draft.dart'
    as gloss_button;
import 'package:design_system_examples/components/button/hologram/save_draft.dart'
    as hologram_button;
import 'package:design_system_examples/components/button/hyper/save_draft.dart'
    as hyper_button;
import 'package:design_system_examples/components/button/keycap/save_draft.dart'
    as keycap_button;
import 'package:design_system_examples/components/button/lacquer/save_draft.dart'
    as lacquer_button;
import 'package:design_system_examples/components/button/ledger/save_draft.dart'
    as ledger_button;
import 'package:design_system_examples/components/button/liquid_glass/save_draft.dart'
    as liquid_glass_button;
import 'package:design_system_examples/components/button/material_expressive/save_draft.dart'
    as material_expressive_button;
import 'package:design_system_examples/components/button/minimal/save_draft.dart'
    as minimal_button;
import 'package:design_system_examples/components/button/neumorphism/save_draft.dart'
    as neumorphism_button;
import 'package:design_system_examples/components/button/northern_lights/save_draft.dart'
    as northern_lights_button;
import 'package:design_system_examples/components/button/nothing/save_draft.dart'
    as nothing_button;
import 'package:design_system_examples/components/button/one_ui/save_draft.dart'
    as one_ui_button;
import 'package:design_system_examples/components/button/pixel_art/save_draft.dart'
    as pixel_art_button;
import 'package:design_system_examples/components/button/polariscope/save_draft.dart'
    as polariscope_button;
import 'package:design_system_examples/components/button/retro_desktop/save_draft.dart'
    as retro_desktop_button;
import 'package:design_system_examples/components/button/sketch/save_draft.dart'
    as sketch_button;
import 'package:design_system_examples/components/button/spectrum/save_draft.dart'
    as spectrum_button;
import 'package:design_system_examples/components/button/mac_os_9/save_draft.dart'
    as mac_os_9_button;
import 'package:design_system_examples/components/button/streamline/save_draft.dart'
    as streamline_button;
import 'package:design_system_examples/components/button/studio/save_draft.dart'
    as studio_button;
import 'package:design_system_examples/components/button/terminal/save_draft.dart'
    as terminal_button;
import 'package:design_system_examples/components/button/weui/save_draft.dart'
    as weui_button;
import 'package:design_system_examples/components/button/windows_95/save_draft.dart'
    as windows_95_button;
import 'package:design_system_examples/components/button/material/save_draft.dart'
    as material_button;
import 'package:design_system_examples/components/button/cupertino/save_draft.dart'
    as cupertino_button;
import 'package:design_system_examples/ant/theme.dart' as ant;
import 'package:design_system_examples/appliance/theme.dart' as appliance;
import 'package:design_system_examples/brutal/theme.dart' as brutal;
import 'package:design_system_examples/carbon/theme.dart' as carbon;
import 'package:design_system_examples/civic/theme.dart' as civic;
import 'package:design_system_examples/clay/theme.dart' as clay;
import 'package:design_system_examples/comic/theme.dart' as comic;
import 'package:design_system_examples/cyberdeck/theme.dart' as cyberdeck;
import 'package:design_system_examples/fluent2/theme.dart' as fluent2;
import 'package:design_system_examples/frosted/theme.dart' as frosted;
import 'package:design_system_examples/gloss/theme.dart' as gloss;
import 'package:design_system_examples/hologram/theme.dart' as hologram;
import 'package:design_system_examples/hyper/theme.dart' as hyper;
import 'package:design_system_examples/keycap/theme.dart' as keycap;
import 'package:design_system_examples/lacquer/theme.dart' as lacquer;
import 'package:design_system_examples/ledger/theme.dart' as ledger;
import 'package:design_system_examples/liquid_glass/theme.dart' as liquid_glass;
import 'package:design_system_examples/material_expressive/theme.dart'
    as material_expressive;
import 'package:design_system_examples/minimal/theme.dart' as minimal;
import 'package:design_system_examples/neumorphism/theme.dart' as neumorphism;
import 'package:design_system_examples/northern_lights/theme.dart'
    as northern_lights;
import 'package:design_system_examples/nothing/theme.dart' as nothing;
import 'package:design_system_examples/one_ui/theme.dart' as one_ui;
import 'package:design_system_examples/pixel_art/theme.dart' as pixel_art;
import 'package:design_system_examples/polariscope/theme.dart' as polariscope;
import 'package:design_system_examples/retro_desktop/theme.dart'
    as retro_desktop;
import 'package:design_system_examples/sketch/theme.dart' as sketch;
import 'package:design_system_examples/spectrum/theme.dart' as spectrum;
import 'package:design_system_examples/mac_os_9/theme.dart' as mac_os_9;
import 'package:design_system_examples/streamline/theme.dart' as streamline;
import 'package:design_system_examples/studio/theme.dart' as studio;
import 'package:design_system_examples/terminal/theme.dart' as terminal;
import 'package:design_system_examples/weui/theme.dart' as weui;
import 'package:design_system_examples/windows_95/theme.dart' as windows_95;
import 'package:design_system_examples/material/theme.dart' as material;
import 'package:design_system_examples/cupertino/theme.dart' as cupertino;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart'
    show GlassSlider;
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

typedef WrapLook = Widget Function(
  Brightness,
  String?,
  String?,
  GlobalKey<NavigatorState>,
  TransitionBuilder,
  Widget,
);

const looks = <String, WrapLook>{
  'ant': ant.wrapLook,
  'appliance': appliance.wrapLook,
  'brutal': brutal.wrapLook,
  'carbon': carbon.wrapLook,
  'civic': civic.wrapLook,
  'clay': clay.wrapLook,
  'comic': comic.wrapLook,
  'cyberdeck': cyberdeck.wrapLook,
  'fluent2': fluent2.wrapLook,
  'frosted': frosted.wrapLook,
  'gloss': gloss.wrapLook,
  'hologram': hologram.wrapLook,
  'hyper': hyper.wrapLook,
  'keycap': keycap.wrapLook,
  'lacquer': lacquer.wrapLook,
  'ledger': ledger.wrapLook,
  'liquid_glass': liquid_glass.wrapLook,
  'material_expressive': material_expressive.wrapLook,
  'minimal': minimal.wrapLook,
  'neumorphism': neumorphism.wrapLook,
  'northern_lights': northern_lights.wrapLook,
  'nothing': nothing.wrapLook,
  'one_ui': one_ui.wrapLook,
  'pixel_art': pixel_art.wrapLook,
  'polariscope': polariscope.wrapLook,
  'retro_desktop': retro_desktop.wrapLook,
  'sketch': sketch.wrapLook,
  'spectrum': spectrum.wrapLook,
  'mac_os_9': mac_os_9.wrapLook,
  'streamline': streamline.wrapLook,
  'studio': studio.wrapLook,
  'terminal': terminal.wrapLook,
  'weui': weui.wrapLook,
  'windows_95': windows_95.wrapLook,
  'material': material.wrapLook,
  'cupertino': cupertino.wrapLook,
};

/// A button of each look: its size goes by the look's density, which many take
/// from the reader's device.
const buttons = <String, Widget>{
  'ant': ant_button.SaveDraft(),
  'appliance': appliance_button.SaveDraft(),
  'brutal': brutal_button.SaveDraft(),
  'carbon': carbon_button.SaveDraft(),
  'civic': civic_button.SaveDraft(),
  'clay': clay_button.SaveDraft(),
  'comic': comic_button.SaveDraft(),
  'cyberdeck': cyberdeck_button.SaveDraft(),
  'fluent2': fluent2_button.SaveDraft(),
  'frosted': frosted_button.SaveDraft(),
  'gloss': gloss_button.SaveDraft(),
  'hologram': hologram_button.SaveDraft(),
  'hyper': hyper_button.SaveDraft(),
  'keycap': keycap_button.SaveDraft(),
  'lacquer': lacquer_button.SaveDraft(),
  'ledger': ledger_button.SaveDraft(),
  'liquid_glass': liquid_glass_button.SaveDraft(),
  'material_expressive': material_expressive_button.SaveDraft(),
  'minimal': minimal_button.SaveDraft(),
  'neumorphism': neumorphism_button.SaveDraft(),
  'northern_lights': northern_lights_button.SaveDraft(),
  'nothing': nothing_button.SaveDraft(),
  'one_ui': one_ui_button.SaveDraft(),
  'pixel_art': pixel_art_button.SaveDraft(),
  'polariscope': polariscope_button.SaveDraft(),
  'retro_desktop': retro_desktop_button.SaveDraft(),
  'sketch': sketch_button.SaveDraft(),
  'spectrum': spectrum_button.SaveDraft(),
  'mac_os_9': mac_os_9_button.SaveDraft(),
  'streamline': streamline_button.SaveDraft(),
  'studio': studio_button.SaveDraft(),
  'terminal': terminal_button.SaveDraft(),
  'weui': weui_button.SaveDraft(),
  'windows_95': windows_95_button.SaveDraft(),
  'material': material_button.SaveDraft(),
  'cupertino': cupertino_button.SaveDraft(),
};

/// The looks whose phone is an Android one: "phone" in looks.json.
const android = {
  'hyper',
  'material_expressive',
  'nothing',
  'one_ui',
  'material',
};

/// What the site knows of each look: its styles and palettes.
final looksJson = jsonDecode(
  File('../looks.json').readAsStringSync(),
) as Map<String, Object?>;

const phone = {'width': '390'}, desktop = {'width': '1440'};

void main() {
  test('Phone and Desktop are the platform of the reader who has one', () {
    TargetPlatform at(
      TargetPlatform reader,
      Map<String, String> query, {
      bool android = false,
    }) {
      debugDefaultTargetPlatformOverride = reader;
      try {
        return previewPlatform(query, android: android);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    }

    const computers = [
      TargetPlatform.macOS,
      TargetPlatform.windows,
      TargetPlatform.linux,
    ];
    for (final reader in computers) {
      expect(at(reader, phone), TargetPlatform.iOS);
      expect(at(reader, phone, android: true), TargetPlatform.android);
      expect(at(reader, desktop), reader);
      expect(at(reader, const {}), reader);
      expect(
        at(reader, const {'width': 'fit', 'device': 'phone'}),
        TargetPlatform.iOS,
      );
    }
    for (final reader in [TargetPlatform.iOS, TargetPlatform.android]) {
      for (final android in [false, true]) {
        expect(at(reader, phone, android: android), reader);
      }
      expect(at(reader, desktop), TargetPlatform.macOS);
      expect(at(reader, const {}), reader);
    }
  });

  const readers = TargetPlatformVariant({
    TargetPlatform.macOS,
    TargetPlatform.iOS,
  });

  testWidgets(
    'a Liquid Glass slider is the iPhone\'s under Phone and the Mac\'s under '
    'Desktop, and keeps its value from one to the other',
    (tester) async {
      Future<Size> sliderUnder(Map<String, String> query) async {
        await tester.pumpWidget(
          _Preview(
            platform: previewPlatform(query),
            wrapLook: liquid_glass.wrapLook,
            child: const SetVolume(),
          ),
        );
        await tester.pumpAndSettle();
        return tester.getSize(find.byType(GlassSlider));
      }

      String volume() =>
          tester.widget<Text>(find.textContaining('Volume')).data!;

      // The heights of the iPhone's knob and of the Mac's.
      expect((await sliderUnder(phone)).height, 28);
      final track = tester.getRect(find.byType(GlassSlider));
      await tester.dragFrom(
        track.centerLeft + Offset(track.width * .4, 0),
        const Offset(120, 0),
      );
      await tester.pumpAndSettle();
      final set = volume();
      expect(set, isNot('Volume 40%'));
      expect((await sliderUnder(desktop)).height, 20);
      expect(volume(), set);
      expect((await sliderUnder(phone)).height, 28);
      expect(volume(), set);
    },
    variant: readers,
  );

  for (final MapEntry(key: id, value: wrapLook) in looks.entries) {
    testWidgets('$id: every reader sees the same under a button', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final example = GlobalKey();
      Future<Size> sizeFor(
        TargetPlatform reader,
        Map<String, String> query, {
        String? preset,
        String? palette,
      }) async {
        debugDefaultTargetPlatformOverride = reader;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        tester.view.physicalSize = Size(double.parse(query['width']!), 900);
        final platform = previewPlatform(query, android: android.contains(id));
        // A new app: a change of style would still be on its way.
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          _Preview(
            platform: platform,
            wrapLook: wrapLook,
            preset: preset,
            palette: palette,
            child: KeyedSubtree(key: example, child: buttons[id]!),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        final context = example.currentContext!;
        expect(RawPlatformScope.of(context), platform);
        expect(ScrollConfiguration.of(context).getPlatform(context), platform);
        return context.size!;
      }

      final own = android.contains(id)
          ? TargetPlatform.android
          : TargetPlatform.iOS;
      final json = looksJson[id]! as Map<String, Object?>;
      final styles = json['styles'] as Map<String, Object?>?;
      final palettes = json['paletteOptions'] as List<Object?>?;
      for (final (preset, palette) in [
        for (final style in styles?.keys ?? const ['default'])
          (style, 'preset'),
        if (palettes?.last case {'id': final String palette})
          ('default', palette),
      ]) {
        final look = '$preset, $palette';
        expect(
          await sizeFor(
            TargetPlatform.macOS,
            phone,
            preset: preset,
            palette: palette,
          ),
          await sizeFor(own, phone, preset: preset, palette: palette),
          reason: 'Phone: $look',
        );
        expect(
          await sizeFor(
            TargetPlatform.iOS,
            desktop,
            preset: preset,
            palette: palette,
          ),
          await sizeFor(
            TargetPlatform.macOS,
            desktop,
            preset: preset,
            palette: palette,
          ),
          reason: 'Desktop: $look',
        );
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      debugDefaultTargetPlatformOverride = null;
    });
  }
}

/// An example as the preview app draws it.
class _Preview extends StatefulWidget {
  const _Preview({
    required this.platform,
    required this.wrapLook,
    required this.child,
    this.preset,
    this.palette,
  });

  final TargetPlatform platform;
  final WrapLook wrapLook;
  final Widget child;
  final String? preset, palette;

  @override
  State<_Preview> createState() => _PreviewState();
}

class _PreviewState extends State<_Preview> {
  final _navigator = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) => PreviewPlatform(
    platform: widget.platform,
    child: widget.wrapLook(
      Brightness.light,
      widget.preset,
      widget.palette,
      _navigator,
      (context, child) => PreviewScrolling(child: child!),
      Center(child: widget.child),
    ),
  );
}
