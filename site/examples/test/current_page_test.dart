// A screen reader hears which page of a pagination is the current one, and the
// page that Enter opens keeps the focus, also as the numbers beside it change.
import 'dart:ui' show Tristate;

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
import 'package:ant_design_ui/ant_design_ui.dart' show AntPagination;
import 'package:appliance_ui/appliance_ui.dart' show AppliancePagination;
import 'package:brutal_ui/brutal_ui.dart' show BrutalPagination;
import 'package:carbon_ui/carbon_ui.dart' show CarbonPagination;
import 'package:civic_ui/civic_ui.dart' show CivicPagination;
import 'package:clay_ui/clay_ui.dart' show ClayPagination;
import 'package:comic_ui/comic_ui.dart' show ComicPagination;
import 'package:cyberdeck_ui/cyberdeck_ui.dart' show CyberdeckPagination;
import 'package:fluent2_design_ui/fluent2_design_ui.dart'
    show Fluent2Pagination;
import 'package:frosted_ui/frosted_ui.dart' show FrostedPagination;
import 'package:gloss_ui/gloss_ui.dart' show GlossPagination;
import 'package:hologram_ui/hologram_ui.dart' show HologramPagination;
import 'package:hyper_design_ui/hyper_design_ui.dart' show HyperPagination;
import 'package:keycap_ui/keycap_ui.dart' show KeycapPagination;
import 'package:lacquer_ui/lacquer_ui.dart' show LacquerPagination;
import 'package:ledger_ui/ledger_ui.dart' show LedgerPagination;
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart'
    show GlassPagination;
import 'package:material_expressive_ui/material_expressive_ui.dart'
    show ExpressivePagination;
import 'package:minimal_ui/minimal_ui.dart' show MinimalPagination;
import 'package:neumorphism_ui/neumorphism_ui.dart' show NeumorphicPagination;
import 'package:northern_lights_ui/northern_lights_ui.dart'
    show AuroraPagination;
import 'package:nothing_ui/nothing_ui.dart' show NothingPagination;
import 'package:one_design_ui/one_design_ui.dart' show OnePagination;
import 'package:pixel_art_ui/pixel_art_ui.dart' show PixelPagination;
import 'package:polariscope_ui/polariscope_ui.dart' show PolariscopePagination;
import 'package:retro_desktop_ui/retro_desktop_ui.dart'
    show RetroDesktopPagination;
import 'package:sketch_ui/sketch_ui.dart' show SketchPagination;
import 'package:spectrum_ui/spectrum_ui.dart' show SpectrumPagination;
import 'package:mac_os_9_ui/mac_os_9_ui.dart' show MacOs9Pagination;
import 'package:streamline_ui/streamline_ui.dart' show StreamlinePagination;
import 'package:studio_ui/studio_ui.dart' show StudioPagination;
import 'package:terminal_ui/terminal_ui.dart' show TermPagination;
import 'package:we_design_ui/we_design_ui.dart' show WePagination;
import 'package:windows_95_ui/windows_95_ui.dart' show Win95Pagination;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

typedef _Wrap = Widget Function(
  Brightness brightness,
  String? style,
  String? palette,
  GlobalKey<NavigatorState> navigatorKey,
  TransitionBuilder builder,
  Widget home,
);

typedef _Pages = Widget Function(int page, ValueChanged<int> go);

/// Each system's pagination of twelve pages, counted from 1.
final Map<String, (_Wrap, _Pages)> _looks = {
  'ant': (
    ant.wrapLook,
    (page, go) => AntPagination(
      page: page - 1,
      pageCount: 12,
      onChanged: (i) => go(i + 1),
    ),
  ),
  'appliance': (
    appliance.wrapLook,
    (page, go) => AppliancePagination(page: page, pageCount: 12, onChanged: go),
  ),
  'brutal': (
    brutal.wrapLook,
    (page, go) =>
        BrutalPagination(page: page, pageCount: 12, onPageChanged: go),
  ),
  'carbon': (
    carbon.wrapLook,
    (page, go) =>
        CarbonPagination(page: page, pageCount: 12, onPageChanged: go),
  ),
  'civic': (
    civic.wrapLook,
    (page, go) => CivicPagination(
      selectedIndex: page - 1,
      pageCount: 12,
      onPageChanged: (i) => go(i + 1),
    ),
  ),
  'clay': (
    clay.wrapLook,
    (page, go) => ClayPagination(page: page, pageCount: 12, onPageChanged: go),
  ),
  'comic': (
    comic.wrapLook,
    (page, go) => ComicPagination(
      page: page - 1,
      pageCount: 12,
      onPageChanged: (i) => go(i + 1),
    ),
  ),
  'cyberdeck': (
    cyberdeck.wrapLook,
    (page, go) =>
        CyberdeckPagination(page: page, pageCount: 12, onPageChanged: go),
  ),
  'fluent2': (
    fluent2.wrapLook,
    (page, go) => Fluent2Pagination(page: page, pages: 12, onChanged: go),
  ),
  'frosted': (
    frosted.wrapLook,
    (page, go) => FrostedPagination(
      selectedIndex: page - 1,
      pageCount: 12,
      onChanged: (i) => go(i + 1),
    ),
  ),
  'gloss': (
    gloss.wrapLook,
    (page, go) => GlossPagination(
      page: page - 1,
      pageCount: 12,
      onPageChanged: (i) => go(i + 1),
    ),
  ),
  'hologram': (
    hologram.wrapLook,
    (page, go) => HologramPagination(
      page: page - 1,
      pageCount: 12,
      onPageChanged: (i) => go(i + 1),
    ),
  ),
  'hyper': (
    hyper.wrapLook,
    (page, go) => HyperPagination(
      page: page - 1,
      pageCount: 12,
      onChanged: (i) => go(i + 1),
    ),
  ),
  'keycap': (
    keycap.wrapLook,
    (page, go) =>
        KeycapPagination(page: page, pageCount: 12, onPageChanged: go),
  ),
  'lacquer': (
    lacquer.wrapLook,
    (page, go) =>
        LacquerPagination(page: page, pageCount: 12, onPageChanged: go),
  ),
  'ledger': (
    ledger.wrapLook,
    (page, go) => LedgerPagination(page: page, pageCount: 12, onChanged: go),
  ),
  'liquid_glass': (
    liquid_glass.wrapLook,
    (page, go) => GlassPagination(
      index: page - 1,
      count: 12,
      onChanged: (i) => go(i + 1),
    ),
  ),
  'material_expressive': (
    material_expressive.wrapLook,
    (page, go) =>
        ExpressivePagination(page: page, pageCount: 12, onChanged: go),
  ),
  'minimal': (
    minimal.wrapLook,
    (page, go) => MinimalPagination(
      page: page - 1,
      pageCount: 12,
      onPageChanged: (i) => go(i + 1),
    ),
  ),
  'neumorphism': (
    neumorphism.wrapLook,
    (page, go) => NeumorphicPagination(
      page: page - 1,
      count: 12,
      onChanged: (i) => go(i + 1),
    ),
  ),
  'northern_lights': (
    northern_lights.wrapLook,
    (page, go) => AuroraPagination(
      page: page - 1,
      pageCount: 12,
      onChanged: (i) => go(i + 1),
    ),
  ),
  'nothing': (
    nothing.wrapLook,
    (page, go) => NothingPagination(
      page: page - 1,
      pageCount: 12,
      onChanged: (i) => go(i + 1),
    ),
  ),
  'one_ui': (
    one_ui.wrapLook,
    (page, go) => OnePagination(
      page: page - 1,
      pageCount: 12,
      onChanged: (i) => go(i + 1),
    ),
  ),
  'pixel_art': (
    pixel_art.wrapLook,
    (page, go) => PixelPagination(
      page: page - 1,
      pageCount: 12,
      onPageChanged: (i) => go(i + 1),
    ),
  ),
  'polariscope': (
    polariscope.wrapLook,
    (page, go) => PolariscopePagination(
      page: page - 1,
      count: 12,
      onChanged: (i) => go(i + 1),
    ),
  ),
  'retro_desktop': (
    retro_desktop.wrapLook,
    (page, go) => RetroDesktopPagination(
      page: page - 1,
      count: 12,
      onChanged: (i) => go(i + 1),
    ),
  ),
  'sketch': (
    sketch.wrapLook,
    (page, go) =>
        SketchPagination(page: page, pageCount: 12, onPageChanged: go),
  ),
  'spectrum': (
    spectrum.wrapLook,
    (page, go) => SpectrumPagination(
      page: page - 1,
      pageCount: 12,
      onChanged: (i) => go(i + 1),
    ),
  ),
  'mac_os_9': (
    mac_os_9.wrapLook,
    (page, go) => MacOs9Pagination(
      page: page - 1,
      pageCount: 12,
      onChanged: (i) => go(i + 1),
    ),
  ),
  'streamline': (
    streamline.wrapLook,
    (page, go) => StreamlinePagination(
      page: page - 1,
      count: 12,
      onChanged: (i) => go(i + 1),
    ),
  ),
  'studio': (
    studio.wrapLook,
    (page, go) => StudioPagination(page: page, pageCount: 12, onChanged: go),
  ),
  'terminal': (
    terminal.wrapLook,
    (page, go) => TermPagination(page: page, pageCount: 12, onChanged: go),
  ),
  'weui': (
    weui.wrapLook,
    (page, go) => WePagination(
      page: page - 1,
      pageCount: 12,
      onChanged: (i) => go(i + 1),
    ),
  ),
  'windows_95': (
    windows_95.wrapLook,
    (page, go) => Win95Pagination(
      page: page - 1,
      pageCount: 12,
      onChanged: (i) => go(i + 1),
    ),
  ),
};

/// What a screen reader is told of the pages one can go to, by their numbers.
Map<int, SemanticsData> _pages(WidgetTester tester) {
  final pages = <int, SemanticsData>{};
  void visit(SemanticsNode node) {
    final data = node.getSemanticsData();
    final number = RegExp(r'^\D*(\d+)(\D+12)?\D*$')
        .firstMatch(data.label.split('\n').first);
    if (number != null &&
        (data.hasAction(SemanticsAction.tap) ||
            data.flagsCollection.isButton ||
            data.flagsCollection.isSelected != Tristate.none)) {
      pages[int.parse(number[1]!)] = data;
    }
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(tester.semantics.find(find.byType(WidgetsApp).first));
  return pages;
}

/// The current page: by its state or, as in Material, by its name.
List<int> _current(WidgetTester tester) {
  final pages = _pages(tester);
  List<int> where(bool Function(SemanticsData data) test) => [
    for (final MapEntry(key: page, value: data) in pages.entries)
      if (test(data)) page,
  ];
  final selected = where(
    (data) => data.flagsCollection.isSelected == Tristate.isTrue,
  );
  return selected.isEmpty
      ? where((data) => data.label.contains(' of '))
      : selected;
}

int? _focused(WidgetTester tester) {
  for (final MapEntry(key: page, value: data) in _pages(tester).entries) {
    if (data.flagsCollection.isFocused == Tristate.isTrue) return page;
  }
  return null;
}

void main() {
  for (final MapEntry(key: look, value: (wrap, pagination)) in _looks.entries) {
    for (final first in [1, 5]) {
      testWidgets('$look: from page $first to the next', (tester) async {
        tester.view
          ..physicalSize = const Size(1440, 900)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        var page = first;
        await tester.pumpWidget(
          wrap(
            Brightness.light,
            null,
            null,
            GlobalKey<NavigatorState>(),
            (context, child) => child!,
            Center(
              child: StatefulBuilder(
                builder: (context, setState) =>
                    pagination(page, (to) => setState(() => page = to)),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(seconds: 1));
        final next = first + 1;
        printOnFailure('$look: ${_pages(tester).keys}');
        // Some say "Page 1 of 12" between two arrows.
        if (_pages(tester).length > 1) {
          for (final data in _pages(tester).values) {
            expect(data.label, isNot(contains('\n')), reason: 'said once');
          }
          expect(_current(tester), [first]);
          for (var i = 0; i < 12 && _focused(tester) != next; i++) {
            await tester.sendKeyEvent(LogicalKeyboardKey.tab);
            await tester.pump(const Duration(milliseconds: 400));
          }
          if (_focused(tester) == next) {
            await tester.sendKeyEvent(LogicalKeyboardKey.enter);
            await tester.pump(const Duration(milliseconds: 400));
            await tester.pump(const Duration(milliseconds: 400));
            expect(_focused(tester), next, reason: 'the focus stays on it');
          } else {
            // The pages are one stop for Tab, and the arrows go between them.
            FocusManager.instance.primaryFocus?.unfocus();
            await tester.pump();
            for (var i = 0; i < 3 && page != next; i++) {
              await tester.sendKeyEvent(LogicalKeyboardKey.tab);
              await tester.pump(const Duration(milliseconds: 400));
              for (var i = 0; i < 2 && page != next; i++) {
                await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
                await tester.pump(const Duration(milliseconds: 400));
              }
            }
          }
          expect(page, next);
          expect(_current(tester), [next]);
        }
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 6));
      });
    }
  }
}
