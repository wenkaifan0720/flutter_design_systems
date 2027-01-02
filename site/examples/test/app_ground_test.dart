// Every look's own app widget paints its ground behind whatever it shows, also
// where the device asks for less motion. Carbon's and Sketch's came with the
// moving page: without it dark mode's light words stood on the browser's white.
import 'dart:convert';
import 'dart:io';

import 'package:design_system_examples/ant/theme.dart' as ant;
import 'package:design_system_examples/appliance/theme.dart' as appliance;
import 'package:design_system_examples/brutal/theme.dart' as brutal;
import 'package:design_system_examples/carbon/theme.dart' as carbon;
import 'package:design_system_examples/civic/theme.dart' as civic;
import 'package:design_system_examples/clay/theme.dart' as clay;
import 'package:design_system_examples/comic/theme.dart' as comic;
import 'package:design_system_examples/cupertino/theme.dart' as cupertino;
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
import 'package:design_system_examples/material/theme.dart' as material;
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
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// The docs' app of a look, which is the look's own app widget: a new look
/// belongs here too.
const apps = {
  'ant': ant.wrapLook,
  'appliance': appliance.wrapLook,
  'brutal': brutal.wrapLook,
  'carbon': carbon.wrapLook,
  'civic': civic.wrapLook,
  'clay': clay.wrapLook,
  'comic': comic.wrapLook,
  'cupertino': cupertino.wrapLook,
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
  'material': material.wrapLook,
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
};

void main() {
  test('every look is here', () {
    final looks = jsonDecode(File('../looks.json').readAsStringSync()) as Map;
    expect(apps.keys, unorderedEquals(looks.keys));
  });

  for (final MapEntry(key: look, value: app) in apps.entries) {
    testWidgets('$look paints its ground', (tester) async {
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final grounds = <Brightness, int>{};
      for (final (brightness, still) in [
        for (final brightness in Brightness.values) ...[
          (brightness, false),
          (brightness, true),
        ],
      ]) {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            FakeAccessibilityFeatures(disableAnimations: still);
        final where = '${brightness.name}${still ? ', with less motion' : ''}';
        final shot = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: shot,
            child: app(
              brightness,
              null,
              null,
              GlobalKey<NavigatorState>(),
              (context, child) => child!,
              const SizedBox.expand(),
            ),
          ),
        );
        await tester.pump(const Duration(seconds: 1));
        final boundary =
            shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final (width, height, data) = (await tester.runAsync(() async {
          final image = await boundary.toImage();
          final data = await image.toByteData();
          final size = (image.width, image.height);
          image.dispose();
          return (size.$1, size.$2, data!);
        }))!;
        // As a picture keeps a colour: red, green, blue, alpha.
        int at(int x, int y) => data.getUint32((y * width + x) * 4);
        for (final colour in [
          at(1, 1),
          at(width ~/ 2, height ~/ 2),
          at(width - 2, height - 2),
        ]) {
          expect(colour & 0xFF, 0xFF, reason: '$where: opaque');
        }
        final middle = at(width ~/ 2, height ~/ 2);
        expect(
          grounds.putIfAbsent(brightness, () => middle),
          middle,
          reason: where,
        );
        await tester.pumpWidget(const SizedBox.shrink());
      }
      expect(
        grounds.values.toSet(),
        hasLength(2),
        reason: 'dark mode has its own',
      );
    });
  }
}
