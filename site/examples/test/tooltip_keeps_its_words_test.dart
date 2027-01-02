// A tooltip that a press takes away keeps its words until it is gone. Material
// Expressive's stays as long as the mouse does.
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:design_system_examples/ant/theme.dart' as ant;
import 'package:design_system_examples/appliance/theme.dart' as appliance;
import 'package:design_system_examples/brutal/theme.dart' as brutal;
import 'package:design_system_examples/carbon/theme.dart' as carbon;
import 'package:design_system_examples/civic/theme.dart' as civic;
import 'package:design_system_examples/clay/theme.dart' as clay;
import 'package:design_system_examples/comic/theme.dart' as comic;
import 'package:design_system_examples/components/tooltip/ant/bookmark_hint.dart'
    as ant_bookmark_hint;
import 'package:design_system_examples/components/tooltip/appliance/bookmark_hint.dart'
    as appliance_bookmark_hint;
import 'package:design_system_examples/components/tooltip/brutal/bookmark_hint.dart'
    as brutal_bookmark_hint;
import 'package:design_system_examples/components/tooltip/carbon/bookmark_hint.dart'
    as carbon_bookmark_hint;
import 'package:design_system_examples/components/tooltip/civic/bookmark_hint.dart'
    as civic_bookmark_hint;
import 'package:design_system_examples/components/tooltip/clay/bookmark_hint.dart'
    as clay_bookmark_hint;
import 'package:design_system_examples/components/tooltip/comic/bookmark_hint.dart'
    as comic_bookmark_hint;
import 'package:design_system_examples/components/tooltip/cyberdeck/bookmark_hint.dart'
    as cyberdeck_bookmark_hint;
import 'package:design_system_examples/components/tooltip/fluent2/bookmark_hint.dart'
    as fluent2_bookmark_hint;
import 'package:design_system_examples/components/tooltip/frosted/bookmark_hint.dart'
    as frosted_bookmark_hint;
import 'package:design_system_examples/components/tooltip/gloss/bookmark_hint.dart'
    as gloss_bookmark_hint;
import 'package:design_system_examples/components/tooltip/hologram/bookmark_hint.dart'
    as hologram_bookmark_hint;
import 'package:design_system_examples/components/tooltip/hyper/bookmark_hint.dart'
    as hyper_bookmark_hint;
import 'package:design_system_examples/components/tooltip/keycap/bookmark_hint.dart'
    as keycap_bookmark_hint;
import 'package:design_system_examples/components/tooltip/lacquer/bookmark_hint.dart'
    as lacquer_bookmark_hint;
import 'package:design_system_examples/components/tooltip/ledger/bookmark_hint.dart'
    as ledger_bookmark_hint;
import 'package:design_system_examples/components/tooltip/minimal/bookmark_hint.dart'
    as minimal_bookmark_hint;
import 'package:design_system_examples/components/tooltip/neumorphism/bookmark_hint.dart'
    as neumorphism_bookmark_hint;
import 'package:design_system_examples/components/tooltip/northern_lights/bookmark_hint.dart'
    as northern_lights_bookmark_hint;
import 'package:design_system_examples/components/tooltip/nothing/bookmark_hint.dart'
    as nothing_bookmark_hint;
import 'package:design_system_examples/components/tooltip/one_ui/bookmark_hint.dart'
    as one_ui_bookmark_hint;
import 'package:design_system_examples/components/tooltip/pixel_art/bookmark_hint.dart'
    as pixel_art_bookmark_hint;
import 'package:design_system_examples/components/tooltip/polariscope/bookmark_hint.dart'
    as polariscope_bookmark_hint;
import 'package:design_system_examples/components/tooltip/retro_desktop/bookmark_hint.dart'
    as retro_desktop_bookmark_hint;
import 'package:design_system_examples/components/tooltip/sketch/bookmark_hint.dart'
    as sketch_bookmark_hint;
import 'package:design_system_examples/components/tooltip/spectrum/bookmark_hint.dart'
    as spectrum_bookmark_hint;
import 'package:design_system_examples/components/tooltip/mac_os_9/bookmark_hint.dart'
    as mac_os_9_bookmark_hint;
import 'package:design_system_examples/components/tooltip/streamline/bookmark_hint.dart'
    as streamline_bookmark_hint;
import 'package:design_system_examples/components/tooltip/studio/bookmark_hint.dart'
    as studio_bookmark_hint;
import 'package:design_system_examples/components/tooltip/terminal/bookmark_hint.dart'
    as terminal_bookmark_hint;
import 'package:design_system_examples/components/tooltip/weui/bookmark_hint.dart'
    as weui_bookmark_hint;
import 'package:design_system_examples/components/tooltip/windows_95/bookmark_hint.dart'
    as windows_95_bookmark_hint;
import 'package:design_system_examples/cyberdeck/theme.dart' as cyberdeck;
import 'package:design_system_examples/fluent2/theme.dart' as fluent2;
import 'package:design_system_examples/frosted/theme.dart' as frosted;
import 'package:design_system_examples/gloss/theme.dart' as gloss;
import 'package:design_system_examples/hologram/theme.dart' as hologram;
import 'package:design_system_examples/hyper/theme.dart' as hyper;
import 'package:design_system_examples/keycap/theme.dart' as keycap;
import 'package:design_system_examples/lacquer/theme.dart' as lacquer;
import 'package:design_system_examples/ledger/theme.dart' as ledger;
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

typedef _Wrap = Widget Function(
  Brightness brightness,
  String? style,
  String? palette,
  GlobalKey<NavigatorState> navigatorKey,
  TransitionBuilder builder,
  Widget home,
);

final Map<String, (_Wrap, Widget)> _looks = {
  'ant': (ant.wrapLook, const ant_bookmark_hint.BookmarkHint()),
  'appliance': (
    appliance.wrapLook,
    const appliance_bookmark_hint.BookmarkHint(),
  ),
  'brutal': (brutal.wrapLook, const brutal_bookmark_hint.BookmarkHint()),
  'carbon': (carbon.wrapLook, const carbon_bookmark_hint.BookmarkHint()),
  'civic': (civic.wrapLook, const civic_bookmark_hint.BookmarkHint()),
  'clay': (clay.wrapLook, const clay_bookmark_hint.BookmarkHint()),
  'comic': (comic.wrapLook, const comic_bookmark_hint.BookmarkHint()),
  'cyberdeck': (
    cyberdeck.wrapLook,
    const cyberdeck_bookmark_hint.BookmarkHint(),
  ),
  'fluent2': (fluent2.wrapLook, const fluent2_bookmark_hint.BookmarkHint()),
  'frosted': (frosted.wrapLook, const frosted_bookmark_hint.BookmarkHint()),
  'gloss': (gloss.wrapLook, const gloss_bookmark_hint.BookmarkHint()),
  'hologram': (hologram.wrapLook, const hologram_bookmark_hint.BookmarkHint()),
  'hyper': (hyper.wrapLook, const hyper_bookmark_hint.BookmarkHint()),
  'keycap': (keycap.wrapLook, const keycap_bookmark_hint.BookmarkHint()),
  'lacquer': (lacquer.wrapLook, const lacquer_bookmark_hint.BookmarkHint()),
  'ledger': (ledger.wrapLook, const ledger_bookmark_hint.BookmarkHint()),
  'minimal': (minimal.wrapLook, const minimal_bookmark_hint.BookmarkHint()),
  'neumorphism': (
    neumorphism.wrapLook,
    const neumorphism_bookmark_hint.BookmarkHint(),
  ),
  'northern_lights': (
    northern_lights.wrapLook,
    const northern_lights_bookmark_hint.BookmarkHint(),
  ),
  'nothing': (nothing.wrapLook, const nothing_bookmark_hint.BookmarkHint()),
  'one_ui': (one_ui.wrapLook, const one_ui_bookmark_hint.BookmarkHint()),
  'pixel_art': (
    pixel_art.wrapLook,
    const pixel_art_bookmark_hint.BookmarkHint(),
  ),
  'polariscope': (
    polariscope.wrapLook,
    const polariscope_bookmark_hint.BookmarkHint(),
  ),
  'retro_desktop': (
    retro_desktop.wrapLook,
    const retro_desktop_bookmark_hint.BookmarkHint(),
  ),
  'sketch': (sketch.wrapLook, const sketch_bookmark_hint.BookmarkHint()),
  'spectrum': (spectrum.wrapLook, const spectrum_bookmark_hint.BookmarkHint()),
  'mac_os_9': (mac_os_9.wrapLook, const mac_os_9_bookmark_hint.BookmarkHint()),
  'streamline': (
    streamline.wrapLook,
    const streamline_bookmark_hint.BookmarkHint(),
  ),
  'studio': (studio.wrapLook, const studio_bookmark_hint.BookmarkHint()),
  'terminal': (terminal.wrapLook, const terminal_bookmark_hint.BookmarkHint()),
  'weui': (weui.wrapLook, const weui_bookmark_hint.BookmarkHint()),
  'windows_95': (
    windows_95.wrapLook,
    const windows_95_bookmark_hint.BookmarkHint(),
  ),
};

void main() {
  for (final MapEntry(key: look, value: (wrap, example)) in _looks.entries) {
    testWidgets(look, (tester) async {
      await tester.pumpWidget(
        wrap(
          Brightness.light,
          null,
          null,
          GlobalKey<NavigatorState>(),
          (context, child) => child!,
          example,
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      // Some write in capitals.
      Finder says(String words) => find.textContaining(
        RegExp('^$words\$', caseSensitive: false),
        findRichText: true,
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(says('Bookmark')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(says('Keep in Saved files'), findsWidgets);
      await mouse.down(tester.getCenter(says('Bookmark')));
      await tester.pump(const Duration(milliseconds: 20));
      await mouse.up();
      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(says('Remove from Saved files'), findsNothing, reason: '$i');
      }
      expect(says('Remove bookmark'), findsWidgets);
      expect(says('Keep in Saved files'), findsNothing);
      await mouse.removePointer();
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 6));
    });
  }
}
