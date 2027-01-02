// The row of an open submenu looks as a row under the pointer while the pointer is in
// the submenu, in every design system whose menu bar has submenus.
import 'dart:typed_data';

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'package:ant_design_ui/ant_design_ui.dart'
    show AntMenuBar, AntDropdownItem;
import 'package:appliance_ui/appliance_ui.dart' show ApplianceMenuBar;
import 'package:comic_ui/comic_ui.dart' show ComicMenuBar;
import 'package:cyberdeck_ui/cyberdeck_ui.dart' show CyberdeckMenuBar;
import 'package:design_system_examples/ant/theme.dart' as ant;
import 'package:design_system_examples/appliance/theme.dart' as appliance;
import 'package:design_system_examples/comic/theme.dart' as comic;
import 'package:design_system_examples/cyberdeck/theme.dart' as cyberdeck;
import 'package:design_system_examples/fluent2/theme.dart' as fluent2;
import 'package:design_system_examples/frosted/theme.dart' as frosted;
import 'package:design_system_examples/hyper/theme.dart' as hyper;
import 'package:design_system_examples/keycap/theme.dart' as keycap;
import 'package:design_system_examples/material_expressive/theme.dart'
    as material_expressive;
import 'package:design_system_examples/minimal/theme.dart' as minimal;
import 'package:design_system_examples/neumorphism/theme.dart' as neumorphism;
import 'package:design_system_examples/northern_lights/theme.dart'
    as northern_lights;
import 'package:design_system_examples/nothing/theme.dart' as nothing;
import 'package:design_system_examples/one_ui/theme.dart' as one_ui;
import 'package:design_system_examples/polariscope/theme.dart' as polariscope;
import 'package:design_system_examples/retro_desktop/theme.dart'
    as retro_desktop;
import 'package:design_system_examples/spectrum/theme.dart' as spectrum;
import 'package:design_system_examples/mac_os_9/theme.dart' as mac_os_9;
import 'package:design_system_examples/streamline/theme.dart' as streamline;
import 'package:design_system_examples/terminal/theme.dart' as terminal;
import 'package:design_system_examples/weui/theme.dart' as weui;
import 'package:design_system_examples/windows_95/theme.dart' as windows_95;
import 'package:fluent2_design_ui/fluent2_design_ui.dart' show Fluent2MenuBar;
import 'package:frosted_ui/frosted_ui.dart' show FrostedMenuBar;
import 'package:hyper_design_ui/hyper_design_ui.dart' show HyperMenuBar;
import 'package:keycap_ui/keycap_ui.dart' show KeycapMenuBar;
import 'package:material_expressive_ui/material_expressive_ui.dart'
    show ExpressiveMenuBar, ExpressiveMenuBarEntry;
import 'package:minimal_ui/minimal_ui.dart'
    show MinimalMenuBar, MinimalMenuEntry;
import 'package:neumorphism_ui/neumorphism_ui.dart' show NeumorphicMenuBar;
import 'package:northern_lights_ui/northern_lights_ui.dart' show AuroraMenuBar;
import 'package:nothing_ui/nothing_ui.dart' show NothingMenuBar;
import 'package:one_design_ui/one_design_ui.dart' show OneMenuBar;
import 'package:polariscope_ui/polariscope_ui.dart'
    show PolariscopeMenuBar, PolariscopeMenuEntry;
import 'package:retro_desktop_ui/retro_desktop_ui.dart'
    show RetroDesktopMenuBar;
import 'package:spectrum_ui/spectrum_ui.dart'
    show SpectrumMenuBar, SpectrumMenuEntry;
import 'package:mac_os_9_ui/mac_os_9_ui.dart'
    show MacOs9MenuBar, MacOs9MenuEntry;
import 'package:streamline_ui/streamline_ui.dart'
    show StreamlineMenuBar, StreamlineMenuEntry;
import 'package:terminal_ui/terminal_ui.dart' show TermMenuBar;
import 'package:we_design_ui/we_design_ui.dart' show WeMenuBar;
import 'package:windows_95_ui/windows_95_ui.dart'
    show Win95MenuBar, Win95MenuEntry;

typedef _Wrap = Widget Function(
  Brightness brightness,
  String? preset,
  String? palette,
  GlobalKey<NavigatorState> navigatorKey,
  TransitionBuilder builder,
  Widget home,
);

// Some write their labels in capitals, or an arrow behind them.
Finder _label(String label) => find.byWidgetPredicate(
  (widget) =>
      widget is Text &&
      ((widget.data ?? widget.textSpan?.toPlainText())
              ?.toLowerCase()
              .startsWith(label.toLowerCase()) ??
          false),
);

const _places = ['Mail', 'Print', 'Notes'];

final _raw = [
  RawMenuEntry(
    label: 'Edit',
    children: [
      RawMenuEntry(
        label: 'Send to',
        children: [
          for (final name in _places)
            RawMenuEntry(label: name, onPressed: () {}),
        ],
      ),
      RawMenuEntry(label: 'Copy', onPressed: () {}),
    ],
  ),
];

final Map<String, (_Wrap, Widget)> _looks = {
  'ant': (
    ant.wrapLook,
    AntMenuBar(
      menus: [
        AntDropdownItem(
          label: 'Edit',
          children: [
            AntDropdownItem(
              label: 'Send to',
              children: [
                for (final name in _places)
                  AntDropdownItem(label: name, onPressed: () {}),
              ],
            ),
            AntDropdownItem(label: 'Copy', onPressed: () {}),
          ],
        ),
      ],
    ),
  ),
  'appliance': (appliance.wrapLook, ApplianceMenuBar(menus: _raw)),
  'comic': (comic.wrapLook, ComicMenuBar(menus: _raw)),
  'cyberdeck': (cyberdeck.wrapLook, CyberdeckMenuBar(menus: _raw)),
  'fluent2': (fluent2.wrapLook, Fluent2MenuBar(menus: _raw)),
  'frosted': (frosted.wrapLook, FrostedMenuBar(menus: _raw)),
  'hyper': (hyper.wrapLook, HyperMenuBar(menus: _raw)),
  'keycap': (keycap.wrapLook, KeycapMenuBar(menus: _raw)),
  'material_expressive': (
    material_expressive.wrapLook,
    ExpressiveMenuBar(
      menus: [
        ExpressiveMenuBarEntry(
          'Edit',
          children: [
            ExpressiveMenuBarEntry(
              'Send to',
              children: [
                for (final name in _places)
                  ExpressiveMenuBarEntry(name, onPressed: () {}),
              ],
            ),
            ExpressiveMenuBarEntry('Copy', onPressed: () {}),
          ],
        ),
      ],
    ),
  ),
  'minimal': (
    minimal.wrapLook,
    MinimalMenuBar(
      menus: [
        MinimalMenuEntry(
          'Edit',
          children: [
            MinimalMenuEntry(
              'Send to',
              children: [
                for (final name in _places)
                  MinimalMenuEntry(name, onPressed: () {}),
              ],
            ),
            MinimalMenuEntry('Copy', onPressed: () {}),
          ],
        ),
      ],
    ),
  ),
  'neumorphism': (neumorphism.wrapLook, NeumorphicMenuBar(menus: _raw)),
  'northern_lights': (northern_lights.wrapLook, AuroraMenuBar(menus: _raw)),
  'nothing': (nothing.wrapLook, NothingMenuBar(menus: _raw)),
  'one_ui': (one_ui.wrapLook, OneMenuBar(menus: _raw)),
  'polariscope': (
    polariscope.wrapLook,
    PolariscopeMenuBar(
      menus: [
        PolariscopeMenuEntry(
          label: 'Edit',
          children: [
            PolariscopeMenuEntry(
              label: 'Send to',
              children: [
                for (final name in _places)
                  PolariscopeMenuEntry(label: name, onPressed: () {}),
              ],
            ),
            PolariscopeMenuEntry(label: 'Copy', onPressed: () {}),
          ],
        ),
      ],
    ),
  ),
  'retro_desktop': (retro_desktop.wrapLook, RetroDesktopMenuBar(menus: _raw)),
  'spectrum': (
    spectrum.wrapLook,
    SpectrumMenuBar(
      menus: [
        SpectrumMenuEntry(
          label: 'Edit',
          children: [
            SpectrumMenuEntry(
              label: 'Send to',
              children: [
                for (final name in _places)
                  SpectrumMenuEntry(label: name, onPressed: () {}),
              ],
            ),
            SpectrumMenuEntry(label: 'Copy', onPressed: () {}),
          ],
        ),
      ],
    ),
  ),
  'mac_os_9': (
    mac_os_9.wrapLook,
    MacOs9MenuBar(
      menus: [
        MacOs9MenuEntry(
          label: 'Edit',
          children: [
            MacOs9MenuEntry(
              label: 'Send to',
              children: [
                for (final name in _places)
                  MacOs9MenuEntry(label: name, onPressed: () {}),
              ],
            ),
            MacOs9MenuEntry(label: 'Copy', onPressed: () {}),
          ],
        ),
      ],
    ),
  ),
  'streamline': (
    streamline.wrapLook,
    StreamlineMenuBar(
      menus: [
        StreamlineMenuEntry(
          label: 'Edit',
          children: [
            StreamlineMenuEntry(
              label: 'Send to',
              children: [
                for (final name in _places)
                  StreamlineMenuEntry(label: name, onPressed: () {}),
              ],
            ),
            StreamlineMenuEntry(label: 'Copy', onPressed: () {}),
          ],
        ),
      ],
    ),
  ),
  'terminal': (terminal.wrapLook, TermMenuBar(menus: _raw)),
  'weui': (weui.wrapLook, WeMenuBar(menus: _raw)),
  'windows_95': (
    windows_95.wrapLook,
    Win95MenuBar(
      menus: [
        Win95MenuEntry(
          label: 'Edit',
          children: [
            Win95MenuEntry(
              label: 'Send to',
              children: [
                for (final name in _places)
                  Win95MenuEntry(label: name, onPressed: () {}),
              ],
            ),
            Win95MenuEntry(label: 'Copy', onPressed: () {}),
          ],
        ),
      ],
    ),
  ),
};

void main() {
  for (final MapEntry(key: look, value: (wrap, bar)) in _looks.entries) {
    testWidgets(look, (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(900, 600);
      addTearDown(tester.view.reset);
      final page = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: page,
          child: wrap(
            Brightness.light,
            null,
            null,
            GlobalKey(),
            (context, child) => child!,
            Align(
              alignment: Alignment.topLeft,
              child: Padding(padding: const EdgeInsets.all(40), child: bar),
            ),
          ),
        ),
      );
      Future<void> wait() async {
        for (var i = 0; i < 12; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      // The row's words and what is round them.
      Future<Uint8List> row() async {
        final at = tester.getRect(_label('Send to')).inflate(4);
        final boundary =
            page.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        return (await tester.runAsync(() async {
          final image = await boundary.toImage();
          final all = (await image.toByteData())!.buffer.asUint8List();
          final width = image.width;
          image.dispose();
          return Uint8List.fromList([
            for (var y = at.top.round(); y < at.bottom.round(); y++)
              ...all.sublist(
                (y * width + at.left.round()) * 4,
                (y * width + at.right.round()) * 4,
              ),
          ]);
        }))!;
      }

      double unlike(Uint8List a, Uint8List b) {
        var count = 0;
        for (var i = 0; i < a.length; i += 4) {
          if ([0, 1, 2].any((c) => (a[i + c] - b[i + c]).abs() > 3)) count++;
        }
        return count * 4 / a.length;
      }

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(880, 580));
      addTearDown(mouse.removePointer);
      await wait();
      await mouse.moveTo(tester.getCenter(_label('Edit')));
      await wait();
      await mouse.down(tester.getCenter(_label('Edit')));
      await mouse.up();
      await wait();
      final rest = await row();
      await mouse.moveTo(tester.getCenter(_label('Send to')));
      await wait();
      await mouse.moveTo(
        tester.getCenter(_label('Send to')) + const Offset(2, 0),
      );
      await wait();
      expect(_label('Print'), findsOneWidget);
      final over = await row();
      final to = tester.getCenter(_label('Print'));
      await mouse.moveTo(to);
      await wait();
      await mouse.moveTo(to + const Offset(1, 0));
      await wait();
      expect(_label('Print'), findsOneWidget);
      final inside = await row();
      expect(unlike(rest, over), greaterThan(0.02));
      // Polariscope's light is where the pointer is; its open row has a quiet tint.
      if (look != 'polariscope') {
        expect(unlike(over, inside), lessThan(0.02));
      }
    });
  }
}
