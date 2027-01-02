// In a wide window a press beside a sheet closes it, also at the height of the sheet.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:design_system_examples/ant/theme.dart' as ant;
import 'package:design_system_examples/appliance/theme.dart' as appliance;
import 'package:design_system_examples/brutal/theme.dart' as brutal;
import 'package:design_system_examples/carbon/theme.dart' as carbon;
import 'package:design_system_examples/civic/theme.dart' as civic;
import 'package:design_system_examples/clay/theme.dart' as clay;
import 'package:design_system_examples/comic/theme.dart' as comic;
import 'package:design_system_examples/components/action-sheet/ant/file_actions.dart'
    as ant_actions;
import 'package:design_system_examples/components/action-sheet/appliance/file_actions.dart'
    as appliance_actions;
import 'package:design_system_examples/components/action-sheet/brutal/file_actions.dart'
    as brutal_actions;
import 'package:design_system_examples/components/action-sheet/carbon/file_actions.dart'
    as carbon_actions;
import 'package:design_system_examples/components/action-sheet/civic/file_actions.dart'
    as civic_actions;
import 'package:design_system_examples/components/action-sheet/clay/file_actions.dart'
    as clay_actions;
import 'package:design_system_examples/components/action-sheet/comic/file_actions.dart'
    as comic_actions;
import 'package:design_system_examples/components/action-sheet/cyberdeck/file_actions.dart'
    as cyberdeck_actions;
import 'package:design_system_examples/components/action-sheet/fluent2/file_actions.dart'
    as fluent2_actions;
import 'package:design_system_examples/components/action-sheet/frosted/file_actions.dart'
    as frosted_actions;
import 'package:design_system_examples/components/action-sheet/gloss/file_actions.dart'
    as gloss_actions;
import 'package:design_system_examples/components/action-sheet/hologram/file_actions.dart'
    as hologram_actions;
import 'package:design_system_examples/components/action-sheet/hyper/file_actions.dart'
    as hyper_actions;
import 'package:design_system_examples/components/action-sheet/keycap/file_actions.dart'
    as keycap_actions;
import 'package:design_system_examples/components/action-sheet/lacquer/file_actions.dart'
    as lacquer_actions;
import 'package:design_system_examples/components/action-sheet/ledger/file_actions.dart'
    as ledger_actions;
import 'package:design_system_examples/components/action-sheet/liquid_glass/file_actions.dart'
    as liquid_glass_actions;
import 'package:design_system_examples/components/action-sheet/minimal/file_actions.dart'
    as minimal_actions;
import 'package:design_system_examples/components/action-sheet/neumorphism/file_actions.dart'
    as neumorphism_actions;
import 'package:design_system_examples/components/action-sheet/northern_lights/file_actions.dart'
    as northern_lights_actions;
import 'package:design_system_examples/components/action-sheet/nothing/file_actions.dart'
    as nothing_actions;
import 'package:design_system_examples/components/action-sheet/one_ui/file_actions.dart'
    as one_ui_actions;
import 'package:design_system_examples/components/action-sheet/pixel_art/file_actions.dart'
    as pixel_art_actions;
import 'package:design_system_examples/components/action-sheet/polariscope/file_actions.dart'
    as polariscope_actions;
import 'package:design_system_examples/components/action-sheet/retro_desktop/file_actions.dart'
    as retro_desktop_actions;
import 'package:design_system_examples/components/action-sheet/sketch/file_actions.dart'
    as sketch_actions;
import 'package:design_system_examples/components/action-sheet/spectrum/file_actions.dart'
    as spectrum_actions;
import 'package:design_system_examples/components/action-sheet/mac_os_9/file_actions.dart'
    as mac_os_9_actions;
import 'package:design_system_examples/components/action-sheet/streamline/file_actions.dart'
    as streamline_actions;
import 'package:design_system_examples/components/action-sheet/studio/file_actions.dart'
    as studio_actions;
import 'package:design_system_examples/components/action-sheet/terminal/file_actions.dart'
    as terminal_actions;
import 'package:design_system_examples/components/action-sheet/weui/file_actions.dart'
    as weui_actions;
import 'package:design_system_examples/components/action-sheet/windows_95/file_actions.dart'
    as windows_95_actions;
import 'package:design_system_examples/components/bottom-sheet/appliance/read_delivery_note.dart'
    as appliance_sheet;
import 'package:design_system_examples/components/bottom-sheet/brutal/read_delivery_note.dart'
    as brutal_sheet;
import 'package:design_system_examples/components/bottom-sheet/carbon/read_delivery_note.dart'
    as carbon_sheet;
import 'package:design_system_examples/components/bottom-sheet/civic/read_delivery_note.dart'
    as civic_sheet;
import 'package:design_system_examples/components/bottom-sheet/clay/read_delivery_note.dart'
    as clay_sheet;
import 'package:design_system_examples/components/bottom-sheet/comic/read_delivery_note.dart'
    as comic_sheet;
import 'package:design_system_examples/components/bottom-sheet/cyberdeck/read_delivery_note.dart'
    as cyberdeck_sheet;
import 'package:design_system_examples/components/bottom-sheet/fluent2/read_delivery_note.dart'
    as fluent2_sheet;
import 'package:design_system_examples/components/bottom-sheet/frosted/read_delivery_note.dart'
    as frosted_sheet;
import 'package:design_system_examples/components/bottom-sheet/gloss/read_delivery_note.dart'
    as gloss_sheet;
import 'package:design_system_examples/components/bottom-sheet/hologram/read_delivery_note.dart'
    as hologram_sheet;
import 'package:design_system_examples/components/bottom-sheet/hyper/read_delivery_note.dart'
    as hyper_sheet;
import 'package:design_system_examples/components/bottom-sheet/keycap/read_delivery_note.dart'
    as keycap_sheet;
import 'package:design_system_examples/components/bottom-sheet/lacquer/read_delivery_note.dart'
    as lacquer_sheet;
import 'package:design_system_examples/components/bottom-sheet/ledger/read_delivery_note.dart'
    as ledger_sheet;
import 'package:design_system_examples/components/bottom-sheet/liquid_glass/read_delivery_note.dart'
    as liquid_glass_sheet;
import 'package:design_system_examples/components/bottom-sheet/material_expressive/read_delivery_note.dart'
    as material_expressive_sheet;
import 'package:design_system_examples/components/bottom-sheet/minimal/read_delivery_note.dart'
    as minimal_sheet;
import 'package:design_system_examples/components/bottom-sheet/neumorphism/read_delivery_note.dart'
    as neumorphism_sheet;
import 'package:design_system_examples/components/bottom-sheet/northern_lights/read_delivery_note.dart'
    as northern_lights_sheet;
import 'package:design_system_examples/components/bottom-sheet/nothing/read_delivery_note.dart'
    as nothing_sheet;
import 'package:design_system_examples/components/bottom-sheet/one_ui/read_delivery_note.dart'
    as one_ui_sheet;
import 'package:design_system_examples/components/bottom-sheet/pixel_art/read_delivery_note.dart'
    as pixel_art_sheet;
import 'package:design_system_examples/components/bottom-sheet/polariscope/read_delivery_note.dart'
    as polariscope_sheet;
import 'package:design_system_examples/components/bottom-sheet/retro_desktop/read_delivery_note.dart'
    as retro_desktop_sheet;
import 'package:design_system_examples/components/bottom-sheet/sketch/read_delivery_note.dart'
    as sketch_sheet;
import 'package:design_system_examples/components/bottom-sheet/spectrum/read_delivery_note.dart'
    as spectrum_sheet;
import 'package:design_system_examples/components/bottom-sheet/mac_os_9/read_delivery_note.dart'
    as mac_os_9_sheet;
import 'package:design_system_examples/components/bottom-sheet/streamline/read_delivery_note.dart'
    as streamline_sheet;
import 'package:design_system_examples/components/bottom-sheet/studio/read_delivery_note.dart'
    as studio_sheet;
import 'package:design_system_examples/components/bottom-sheet/terminal/read_delivery_note.dart'
    as terminal_sheet;
import 'package:design_system_examples/components/bottom-sheet/weui/read_delivery_note.dart'
    as weui_sheet;
import 'package:design_system_examples/components/bottom-sheet/windows_95/read_delivery_note.dart'
    as windows_95_sheet;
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

typedef _Wrap = Widget Function(
  Brightness brightness,
  String? style,
  String? palette,
  GlobalKey<NavigatorState> navigatorKey,
  TransitionBuilder builder,
  Widget home,
);

final Map<String, (_Wrap, Widget?, Widget?)> _looks = {
  // Its sheet is as wide as the window.
  'ant': (ant.wrapLook, null, const ant_actions.FileActions()),
  'appliance': (
    appliance.wrapLook,
    const appliance_sheet.ReadDeliveryNote(),
    const appliance_actions.FileActions(),
  ),
  'brutal': (
    brutal.wrapLook,
    const brutal_sheet.ReadDeliveryNote(),
    const brutal_actions.FileActions(),
  ),
  'carbon': (
    carbon.wrapLook,
    const carbon_sheet.ReadDeliveryNote(),
    const carbon_actions.FileActions(),
  ),
  'civic': (
    civic.wrapLook,
    const civic_sheet.ReadDeliveryNote(),
    const civic_actions.FileActions(),
  ),
  'clay': (
    clay.wrapLook,
    const clay_sheet.ReadDeliveryNote(),
    const clay_actions.FileActions(),
  ),
  'comic': (
    comic.wrapLook,
    const comic_sheet.ReadDeliveryNote(),
    const comic_actions.FileActions(),
  ),
  'cyberdeck': (
    cyberdeck.wrapLook,
    const cyberdeck_sheet.ReadDeliveryNote(),
    const cyberdeck_actions.FileActions(),
  ),
  'fluent2': (
    fluent2.wrapLook,
    const fluent2_sheet.ReadDeliveryNote(),
    const fluent2_actions.FileActions(),
  ),
  'frosted': (
    frosted.wrapLook,
    const frosted_sheet.ReadDeliveryNote(),
    const frosted_actions.FileActions(),
  ),
  'gloss': (
    gloss.wrapLook,
    const gloss_sheet.ReadDeliveryNote(),
    const gloss_actions.FileActions(),
  ),
  'hologram': (
    hologram.wrapLook,
    const hologram_sheet.ReadDeliveryNote(),
    const hologram_actions.FileActions(),
  ),
  'hyper': (
    hyper.wrapLook,
    const hyper_sheet.ReadDeliveryNote(),
    const hyper_actions.FileActions(),
  ),
  'keycap': (
    keycap.wrapLook,
    const keycap_sheet.ReadDeliveryNote(),
    const keycap_actions.FileActions(),
  ),
  'lacquer': (
    lacquer.wrapLook,
    const lacquer_sheet.ReadDeliveryNote(),
    const lacquer_actions.FileActions(),
  ),
  'ledger': (
    ledger.wrapLook,
    const ledger_sheet.ReadDeliveryNote(),
    const ledger_actions.FileActions(),
  ),
  'liquid_glass': (
    liquid_glass.wrapLook,
    const liquid_glass_sheet.ReadDeliveryNote(),
    const liquid_glass_actions.FileActions(),
  ),
  'material_expressive': (
    material_expressive.wrapLook,
    const material_expressive_sheet.ReadDeliveryNote(),
    null,
  ),
  'minimal': (
    minimal.wrapLook,
    const minimal_sheet.ReadDeliveryNote(),
    const minimal_actions.FileActions(),
  ),
  'neumorphism': (
    neumorphism.wrapLook,
    const neumorphism_sheet.ReadDeliveryNote(),
    const neumorphism_actions.FileActions(),
  ),
  'northern_lights': (
    northern_lights.wrapLook,
    const northern_lights_sheet.ReadDeliveryNote(),
    const northern_lights_actions.FileActions(),
  ),
  'nothing': (
    nothing.wrapLook,
    const nothing_sheet.ReadDeliveryNote(),
    const nothing_actions.FileActions(),
  ),
  'one_ui': (
    one_ui.wrapLook,
    const one_ui_sheet.ReadDeliveryNote(),
    const one_ui_actions.FileActions(),
  ),
  'pixel_art': (
    pixel_art.wrapLook,
    const pixel_art_sheet.ReadDeliveryNote(),
    const pixel_art_actions.FileActions(),
  ),
  'polariscope': (
    polariscope.wrapLook,
    const polariscope_sheet.ReadDeliveryNote(),
    const polariscope_actions.FileActions(),
  ),
  'retro_desktop': (
    retro_desktop.wrapLook,
    const retro_desktop_sheet.ReadDeliveryNote(),
    const retro_desktop_actions.FileActions(),
  ),
  'sketch': (
    sketch.wrapLook,
    const sketch_sheet.ReadDeliveryNote(),
    const sketch_actions.FileActions(),
  ),
  'spectrum': (
    spectrum.wrapLook,
    const spectrum_sheet.ReadDeliveryNote(),
    const spectrum_actions.FileActions(),
  ),
  'mac_os_9': (
    mac_os_9.wrapLook,
    const mac_os_9_sheet.ReadDeliveryNote(),
    const mac_os_9_actions.FileActions(),
  ),
  'streamline': (
    streamline.wrapLook,
    const streamline_sheet.ReadDeliveryNote(),
    const streamline_actions.FileActions(),
  ),
  'studio': (
    studio.wrapLook,
    const studio_sheet.ReadDeliveryNote(),
    const studio_actions.FileActions(),
  ),
  'terminal': (
    terminal.wrapLook,
    const terminal_sheet.ReadDeliveryNote(),
    const terminal_actions.FileActions(),
  ),
  'weui': (
    weui.wrapLook,
    const weui_sheet.ReadDeliveryNote(),
    const weui_actions.FileActions(),
  ),
  'windows_95': (
    windows_95.wrapLook,
    const windows_95_sheet.ReadDeliveryNote(),
    const windows_95_actions.FileActions(),
  ),
};

void main() {
  for (final MapEntry(key: look, value: (wrap, sheet, actions))
      in _looks.entries) {
    for (final (name, example, button, inside) in [
      ('sheet', sheet, 'delivery note', 'side door'),
      ('actions', actions, 'file actions', r'^pin$'),
    ]) {
      if (example == null) continue;
      testWidgets('$look, $name', (tester) async {
        tester.view
          ..physicalSize = const Size(1440, 900)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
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
        Finder words(String text) => find.textContaining(
          RegExp(text, caseSensitive: false),
          findRichText: true,
        );
        Future<void> wait() async {
          for (var i = 0; i < 60; i++) {
            await tester.pump(const Duration(milliseconds: 16));
          }
        }

        await wait();
        await tester.tap(words(button).first, warnIfMissed: false);
        await wait();
        final open = words(inside);
        expect(open, findsWidgets);
        await tester.tapAt(Offset(12, tester.getCenter(open.last).dy));
        await wait();
        expect(open, findsNothing);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 6));
      });
    }
  }
}
