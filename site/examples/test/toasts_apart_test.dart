// Two toasts after one another stand apart in every look, and the first makes room for the second without a jump.
//
// Not here: the looks that show one toast at a time, which are Civic, Frosted, Ledger, Liquid Glass, Material Expressive,
// Minimal, Retro Desktop and WeUI; and Mac OS 9, whose toasts are windows that are there at once.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'package:design_system_examples/ant/theme.dart' as ant;
import 'package:design_system_examples/appliance/theme.dart' as appliance;
import 'package:design_system_examples/brutal/theme.dart' as brutal;
import 'package:design_system_examples/carbon/theme.dart' as carbon;
import 'package:design_system_examples/clay/theme.dart' as clay;
import 'package:design_system_examples/comic/theme.dart' as comic;
import 'package:design_system_examples/components/toast/ant/confirm_save.dart'
    as ant_toast;
import 'package:design_system_examples/components/toast/appliance/confirm_save.dart'
    as appliance_toast;
import 'package:design_system_examples/components/toast/brutal/confirm_save.dart'
    as brutal_toast;
import 'package:design_system_examples/components/toast/carbon/confirm_save.dart'
    as carbon_toast;
import 'package:design_system_examples/components/toast/clay/confirm_save.dart'
    as clay_toast;
import 'package:design_system_examples/components/toast/comic/confirm_save.dart'
    as comic_toast;
import 'package:design_system_examples/components/toast/cyberdeck/confirm_save.dart'
    as cyberdeck_toast;
import 'package:design_system_examples/components/toast/fluent2/confirm_save.dart'
    as fluent2_toast;
import 'package:design_system_examples/components/toast/gloss/confirm_save.dart'
    as gloss_toast;
import 'package:design_system_examples/components/toast/hologram/confirm_save.dart'
    as hologram_toast;
import 'package:design_system_examples/components/toast/hyper/confirm_save.dart'
    as hyper_toast;
import 'package:design_system_examples/components/toast/keycap/confirm_save.dart'
    as keycap_toast;
import 'package:design_system_examples/components/toast/lacquer/confirm_save.dart'
    as lacquer_toast;
import 'package:design_system_examples/components/toast/neumorphism/confirm_save.dart'
    as neumorphism_toast;
import 'package:design_system_examples/components/toast/northern_lights/confirm_save.dart'
    as northern_lights_toast;
import 'package:design_system_examples/components/toast/nothing/confirm_save.dart'
    as nothing_toast;
import 'package:design_system_examples/components/toast/one_ui/confirm_save.dart'
    as one_ui_toast;
import 'package:design_system_examples/components/toast/pixel_art/confirm_save.dart'
    as pixel_art_toast;
import 'package:design_system_examples/components/toast/polariscope/confirm_save.dart'
    as polariscope_toast;
import 'package:design_system_examples/components/toast/sketch/confirm_save.dart'
    as sketch_toast;
import 'package:design_system_examples/components/toast/spectrum/confirm_save.dart'
    as spectrum_toast;
import 'package:design_system_examples/components/toast/streamline/confirm_save.dart'
    as streamline_toast;
import 'package:design_system_examples/components/toast/studio/confirm_save.dart'
    as studio_toast;
import 'package:design_system_examples/components/toast/terminal/confirm_save.dart'
    as terminal_toast;
import 'package:design_system_examples/cyberdeck/theme.dart' as cyberdeck;
import 'package:design_system_examples/fluent2/theme.dart' as fluent2;
import 'package:design_system_examples/gloss/theme.dart' as gloss;
import 'package:design_system_examples/hologram/theme.dart' as hologram;
import 'package:design_system_examples/hyper/theme.dart' as hyper;
import 'package:design_system_examples/keycap/theme.dart' as keycap;
import 'package:design_system_examples/lacquer/theme.dart' as lacquer;
import 'package:design_system_examples/neumorphism/theme.dart' as neumorphism;
import 'package:design_system_examples/northern_lights/theme.dart'
    as northern_lights;
import 'package:design_system_examples/nothing/theme.dart' as nothing;
import 'package:design_system_examples/one_ui/theme.dart' as one_ui;
import 'package:design_system_examples/pixel_art/theme.dart' as pixel_art;
import 'package:design_system_examples/polariscope/theme.dart' as polariscope;
import 'package:design_system_examples/sketch/theme.dart' as sketch;
import 'package:design_system_examples/spectrum/theme.dart' as spectrum;
import 'package:design_system_examples/streamline/theme.dart' as streamline;
import 'package:design_system_examples/studio/theme.dart' as studio;
import 'package:design_system_examples/terminal/theme.dart' as terminal;

typedef _Wrap = Widget Function(
  Brightness brightness,
  String? style,
  String? palette,
  GlobalKey<NavigatorState> navigatorKey,
  TransitionBuilder builder,
  Widget home,
);

final Map<String, (_Wrap, Widget)> _looks = {
  'ant': (ant.wrapLook, const ant_toast.ConfirmSave()),
  'appliance': (appliance.wrapLook, const appliance_toast.ConfirmSave()),
  'brutal': (brutal.wrapLook, const brutal_toast.ConfirmSave()),
  'carbon': (carbon.wrapLook, const carbon_toast.ConfirmSave()),
  'clay': (clay.wrapLook, const clay_toast.ConfirmSave()),
  'comic': (comic.wrapLook, const comic_toast.ConfirmSave()),
  'cyberdeck': (cyberdeck.wrapLook, const cyberdeck_toast.ConfirmSave()),
  'fluent2': (fluent2.wrapLook, const fluent2_toast.ConfirmSave()),
  'gloss': (gloss.wrapLook, const gloss_toast.ConfirmSave()),
  'hologram': (hologram.wrapLook, const hologram_toast.ConfirmSave()),
  'hyper': (hyper.wrapLook, const hyper_toast.ConfirmSave()),
  'keycap': (keycap.wrapLook, const keycap_toast.ConfirmSave()),
  'lacquer': (lacquer.wrapLook, const lacquer_toast.ConfirmSave()),
  'neumorphism': (neumorphism.wrapLook, const neumorphism_toast.ConfirmSave()),
  'northern_lights': (
    northern_lights.wrapLook,
    const northern_lights_toast.ConfirmSave(),
  ),
  'nothing': (nothing.wrapLook, const nothing_toast.ConfirmSave()),
  'one_ui': (one_ui.wrapLook, const one_ui_toast.ConfirmSave()),
  'pixel_art': (pixel_art.wrapLook, const pixel_art_toast.ConfirmSave()),
  'polariscope': (polariscope.wrapLook, const polariscope_toast.ConfirmSave()),
  'sketch': (sketch.wrapLook, const sketch_toast.ConfirmSave()),
  'spectrum': (spectrum.wrapLook, const spectrum_toast.ConfirmSave()),
  'streamline': (streamline.wrapLook, const streamline_toast.ConfirmSave()),
  'studio': (studio.wrapLook, const studio_toast.ConfirmSave()),
  'terminal': (terminal.wrapLook, const terminal_toast.ConfirmSave()),
};

// These leave the space inside the toast, round what is drawn.
const _marginInside = {'ant', 'comic', 'fluent2', 'neumorphism', 'terminal'};

void main() {
  for (final MapEntry(key: look, value: (wrap, example)) in _looks.entries) {
    testWidgets(look, (tester) async {
      tester.view
        ..physicalSize = const Size(900, 700)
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
      Future<void> wait(int frames) async {
        for (var i = 0; i < frames; i++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
      }

      await tester.tap(words('save draft').first, warnIfMissed: false);
      await wait(60);
      final first = words('revision 1').last;
      final tops = [tester.getTopLeft(first).dy];
      await tester.tap(words('save draft').first, warnIfMissed: false);
      for (var i = 0; i < 60; i++) {
        await wait(1);
        tops.add(tester.getTopLeft(first).dy);
      }
      expect(words('revision 2'), findsWidgets);
      final way = (tops.last - tops.first).abs();
      final steps = [
        for (var i = 1; i < tops.length; i++) (tops[i] - tops[i - 1]).abs(),
      ];
      expect(
        steps.reduce((a, b) => a > b ? a : b),
        way < 1 ? lessThan(1) : lessThan(way * 0.6),
        reason: 'the first toast jumps: $tops',
      );
      if (!_marginInside.contains(look)) {
        expect(
          tester
              .widgetList<RawToaster>(find.byType(RawToaster))
              .map((toaster) => toaster.gap),
          contains(greaterThanOrEqualTo(4)),
          reason: 'the toasts touch',
        );
      }
      await tester.pumpWidget(const SizedBox());
      await wait(1);
    });
  }
}
