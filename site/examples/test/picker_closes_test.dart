// On a phone, what a picker for a date or a time opens goes once the value is taken: after
// OK, Done or the like, or after the press on the day itself. The app gets the value
// once, and after Cancel none. In every design system whose picker opens something.
//
// Not here: Liquid Glass, whose values count at once and whose popovers stay until a
// press beside them, as Apple's do; Spectrum's date with a time, whose calendar stays
// for the time under it; and Cyberdeck's range, which gives the start first.
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:design_system_examples/ant/theme.dart' as ant;
import 'package:design_system_examples/appliance/theme.dart' as appliance;
import 'package:design_system_examples/brutal/theme.dart' as brutal;
import 'package:design_system_examples/carbon/theme.dart' as carbon;
import 'package:design_system_examples/civic/theme.dart' as civic;
import 'package:design_system_examples/clay/theme.dart' as clay;
import 'package:design_system_examples/comic/theme.dart' as comic;
import 'package:design_system_examples/components/date-picker/ant/set_due_date.dart'
    as ant_date_picker;
import 'package:design_system_examples/components/date-picker/appliance/set_due_date.dart'
    as appliance_date_picker;
import 'package:design_system_examples/components/date-picker/brutal/set_due_date.dart'
    as brutal_date_picker;
import 'package:design_system_examples/components/date-picker/carbon/set_due_date.dart'
    as carbon_date_picker;
import 'package:design_system_examples/components/date-picker/clay/set_due_date.dart'
    as clay_date_picker;
import 'package:design_system_examples/components/date-picker/cyberdeck/set_due_date.dart'
    as cyberdeck_date_picker;
import 'package:design_system_examples/components/date-picker/fluent2/set_due_date.dart'
    as fluent2_date_picker;
import 'package:design_system_examples/components/date-picker/gloss/set_due_date.dart'
    as gloss_date_picker;
import 'package:design_system_examples/components/date-picker/hologram/set_due_date.dart'
    as hologram_date_picker;
import 'package:design_system_examples/components/date-picker/hyper/set_due_date.dart'
    as hyper_date_picker;
import 'package:design_system_examples/components/date-picker/keycap/set_due_date.dart'
    as keycap_date_picker;
import 'package:design_system_examples/components/date-picker/lacquer/set_due_date.dart'
    as lacquer_date_picker;
import 'package:design_system_examples/components/date-picker/ledger/set_due_date.dart'
    as ledger_date_picker;
import 'package:design_system_examples/components/date-picker/minimal/set_due_date.dart'
    as minimal_date_picker;
import 'package:design_system_examples/components/date-picker/northern_lights/set_due_date.dart'
    as northern_lights_date_picker;
import 'package:design_system_examples/components/date-picker/nothing/set_due_date.dart'
    as nothing_date_picker;
import 'package:design_system_examples/components/date-picker/one_ui/set_due_date.dart'
    as one_ui_date_picker;
import 'package:design_system_examples/components/date-picker/pixel_art/set_due_date.dart'
    as pixel_art_date_picker;
import 'package:design_system_examples/components/date-picker/polariscope/set_due_date.dart'
    as polariscope_date_picker;
import 'package:design_system_examples/components/date-picker/sketch/set_due_date.dart'
    as sketch_date_picker;
import 'package:design_system_examples/components/date-picker/spectrum/set_due_date.dart'
    as spectrum_date_picker;
import 'package:design_system_examples/components/date-picker/mac_os_9/set_due_date.dart'
    as mac_os_9_date_picker;
import 'package:design_system_examples/components/date-picker/streamline/set_due_date.dart'
    as streamline_date_picker;
import 'package:design_system_examples/components/date-picker/studio/set_due_date.dart'
    as studio_date_picker;
import 'package:design_system_examples/components/date-picker/terminal/set_due_date.dart'
    as terminal_date_picker;
import 'package:design_system_examples/components/date-picker/weui/set_due_date.dart'
    as weui_date_picker;
import 'package:design_system_examples/components/date-picker/windows_95/set_due_date.dart'
    as windows_95_date_picker;
import 'package:design_system_examples/components/date-range-picker/ant/book_dates.dart'
    as ant_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/appliance/book_dates.dart'
    as appliance_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/brutal/book_dates.dart'
    as brutal_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/carbon/book_dates.dart'
    as carbon_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/civic/book_dates.dart'
    as civic_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/clay/book_dates.dart'
    as clay_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/frosted/book_dates.dart'
    as frosted_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/gloss/book_dates.dart'
    as gloss_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/hologram/book_dates.dart'
    as hologram_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/hyper/book_dates.dart'
    as hyper_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/keycap/book_dates.dart'
    as keycap_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/lacquer/book_dates.dart'
    as lacquer_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/ledger/book_dates.dart'
    as ledger_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/minimal/book_dates.dart'
    as minimal_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/northern_lights/book_dates.dart'
    as northern_lights_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/nothing/book_dates.dart'
    as nothing_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/one_ui/book_dates.dart'
    as one_ui_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/pixel_art/book_dates.dart'
    as pixel_art_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/polariscope/book_dates.dart'
    as polariscope_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/retro_desktop/book_dates.dart'
    as retro_desktop_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/sketch/book_dates.dart'
    as sketch_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/spectrum/book_dates.dart'
    as spectrum_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/mac_os_9/book_dates.dart'
    as mac_os_9_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/streamline/book_dates.dart'
    as streamline_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/studio/book_dates.dart'
    as studio_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/terminal/book_dates.dart'
    as terminal_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/weui/book_dates.dart'
    as weui_date_range_picker;
import 'package:design_system_examples/components/date-range-picker/windows_95/book_dates.dart'
    as windows_95_date_range_picker;
import 'package:design_system_examples/components/date-time-picker/ant/schedule_call.dart'
    as ant_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/appliance/schedule_call.dart'
    as appliance_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/brutal/schedule_call.dart'
    as brutal_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/carbon/schedule_call.dart'
    as carbon_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/civic/schedule_call.dart'
    as civic_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/clay/schedule_call.dart'
    as clay_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/comic/schedule_call.dart'
    as comic_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/cyberdeck/schedule_call.dart'
    as cyberdeck_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/fluent2/schedule_call.dart'
    as fluent2_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/frosted/schedule_call.dart'
    as frosted_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/gloss/schedule_call.dart'
    as gloss_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/hologram/schedule_call.dart'
    as hologram_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/hyper/schedule_call.dart'
    as hyper_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/keycap/schedule_call.dart'
    as keycap_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/lacquer/schedule_call.dart'
    as lacquer_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/ledger/schedule_call.dart'
    as ledger_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/material_expressive/schedule_call.dart'
    as material_expressive_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/minimal/schedule_call.dart'
    as minimal_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/neumorphism/schedule_call.dart'
    as neumorphism_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/northern_lights/schedule_call.dart'
    as northern_lights_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/nothing/schedule_call.dart'
    as nothing_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/one_ui/schedule_call.dart'
    as one_ui_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/pixel_art/schedule_call.dart'
    as pixel_art_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/polariscope/schedule_call.dart'
    as polariscope_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/retro_desktop/schedule_call.dart'
    as retro_desktop_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/sketch/schedule_call.dart'
    as sketch_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/streamline/schedule_call.dart'
    as streamline_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/studio/schedule_call.dart'
    as studio_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/terminal/schedule_call.dart'
    as terminal_date_time_picker;
import 'package:design_system_examples/components/date-time-picker/weui/schedule_call.dart'
    as weui_date_time_picker;
import 'package:design_system_examples/components/time-picker/ant/set_reminder.dart'
    as ant_time_picker;
import 'package:design_system_examples/components/time-picker/hyper/set_reminder.dart'
    as hyper_time_picker;
import 'package:design_system_examples/components/time-picker/keycap/set_reminder.dart'
    as keycap_time_picker;
import 'package:design_system_examples/components/time-picker/ledger/set_reminder.dart'
    as ledger_time_picker;
import 'package:design_system_examples/components/time-picker/minimal/set_reminder.dart'
    as minimal_time_picker;
import 'package:design_system_examples/components/time-picker/northern_lights/set_reminder.dart'
    as northern_lights_time_picker;
import 'package:design_system_examples/components/time-picker/nothing/set_reminder.dart'
    as nothing_time_picker;
import 'package:design_system_examples/components/time-picker/one_ui/set_reminder.dart'
    as one_ui_time_picker;
import 'package:design_system_examples/components/time-picker/retro_desktop/set_reminder.dart'
    as retro_desktop_time_picker;
import 'package:design_system_examples/components/time-picker/weui/set_reminder.dart'
    as weui_time_picker;
import 'package:design_system_examples/cyberdeck/theme.dart' as cyberdeck;
import 'package:design_system_examples/fluent2/theme.dart' as fluent2;
import 'package:design_system_examples/frosted/theme.dart' as frosted;
import 'package:design_system_examples/gloss/theme.dart' as gloss;
import 'package:design_system_examples/hologram/theme.dart' as hologram;
import 'package:design_system_examples/hyper/theme.dart' as hyper;
import 'package:design_system_examples/keycap/theme.dart' as keycap;
import 'package:design_system_examples/lacquer/theme.dart' as lacquer;
import 'package:design_system_examples/ledger/theme.dart' as ledger;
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
  String? preset,
  String? palette,
  GlobalKey<NavigatorState> navigatorKey,
  TransitionBuilder builder,
  Widget home,
);

final Map<String, (_Wrap, Map<String, ValueGetter<Widget>>)> _looks = {
  'ant': (
    ant.wrapLook,
    {
      'a date': ant_date_picker.SetDueDate.new,
      'a time': ant_time_picker.SetReminder.new,
      'a date and a time': ant_date_time_picker.ScheduleCall.new,
      'a range of dates': ant_date_range_picker.BookDates.new,
    },
  ),
  'appliance': (
    appliance.wrapLook,
    {
      'a date': appliance_date_picker.SetDueDate.new,
      'a date and a time': appliance_date_time_picker.ScheduleCall.new,
      'a range of dates': appliance_date_range_picker.BookDates.new,
    },
  ),
  'brutal': (
    brutal.wrapLook,
    {
      'a date': brutal_date_picker.SetDueDate.new,
      'a date and a time': brutal_date_time_picker.ScheduleCall.new,
      'a range of dates': brutal_date_range_picker.BookDates.new,
    },
  ),
  'carbon': (
    carbon.wrapLook,
    {
      'a date': carbon_date_picker.SetDueDate.new,
      'a date and a time': carbon_date_time_picker.ScheduleCall.new,
      'a range of dates': carbon_date_range_picker.BookDates.new,
    },
  ),
  'civic': (
    civic.wrapLook,
    {
      'a date and a time': civic_date_time_picker.ScheduleCall.new,
      'a range of dates': civic_date_range_picker.BookDates.new,
    },
  ),
  'clay': (
    clay.wrapLook,
    {
      'a date': clay_date_picker.SetDueDate.new,
      'a date and a time': clay_date_time_picker.ScheduleCall.new,
      'a range of dates': clay_date_range_picker.BookDates.new,
    },
  ),
  'comic': (
    comic.wrapLook,
    {'a date and a time': comic_date_time_picker.ScheduleCall.new},
  ),
  'cyberdeck': (
    cyberdeck.wrapLook,
    {
      'a date': cyberdeck_date_picker.SetDueDate.new,
      'a date and a time': cyberdeck_date_time_picker.ScheduleCall.new,
    },
  ),
  'fluent2': (
    fluent2.wrapLook,
    {
      'a date': fluent2_date_picker.SetDueDate.new,
      'a date and a time': fluent2_date_time_picker.ScheduleCall.new,
    },
  ),
  'frosted': (
    frosted.wrapLook,
    {
      'a date and a time': frosted_date_time_picker.ScheduleCall.new,
      'a range of dates': frosted_date_range_picker.BookDates.new,
    },
  ),
  'gloss': (
    gloss.wrapLook,
    {
      'a date': gloss_date_picker.SetDueDate.new,
      'a date and a time': gloss_date_time_picker.ScheduleCall.new,
      'a range of dates': gloss_date_range_picker.BookDates.new,
    },
  ),
  'hologram': (
    hologram.wrapLook,
    {
      'a date': hologram_date_picker.SetDueDate.new,
      'a date and a time': hologram_date_time_picker.ScheduleCall.new,
      'a range of dates': hologram_date_range_picker.BookDates.new,
    },
  ),
  'hyper': (
    hyper.wrapLook,
    {
      'a date': hyper_date_picker.SetDueDate.new,
      'a time': hyper_time_picker.SetReminder.new,
      'a date and a time': hyper_date_time_picker.ScheduleCall.new,
      'a range of dates': hyper_date_range_picker.BookDates.new,
    },
  ),
  'keycap': (
    keycap.wrapLook,
    {
      'a date': keycap_date_picker.SetDueDate.new,
      'a time': keycap_time_picker.SetReminder.new,
      'a date and a time': keycap_date_time_picker.ScheduleCall.new,
      'a range of dates': keycap_date_range_picker.BookDates.new,
    },
  ),
  'lacquer': (
    lacquer.wrapLook,
    {
      'a date': lacquer_date_picker.SetDueDate.new,
      'a date and a time': lacquer_date_time_picker.ScheduleCall.new,
      'a range of dates': lacquer_date_range_picker.BookDates.new,
    },
  ),
  'ledger': (
    ledger.wrapLook,
    {
      'a date': ledger_date_picker.SetDueDate.new,
      'a time': ledger_time_picker.SetReminder.new,
      'a date and a time': ledger_date_time_picker.ScheduleCall.new,
      'a range of dates': ledger_date_range_picker.BookDates.new,
    },
  ),
  'material_expressive': (
    material_expressive.wrapLook,
    {
      'a date and a time':
          material_expressive_date_time_picker.ScheduleCall.new,
    },
  ),
  'minimal': (
    minimal.wrapLook,
    {
      'a date': minimal_date_picker.SetDueDate.new,
      'a time': minimal_time_picker.SetReminder.new,
      'a date and a time': minimal_date_time_picker.ScheduleCall.new,
      'a range of dates': minimal_date_range_picker.BookDates.new,
    },
  ),
  'neumorphism': (
    neumorphism.wrapLook,
    {'a date and a time': neumorphism_date_time_picker.ScheduleCall.new},
  ),
  'northern_lights': (
    northern_lights.wrapLook,
    {
      'a date': northern_lights_date_picker.SetDueDate.new,
      'a time': northern_lights_time_picker.SetReminder.new,
      'a date and a time': northern_lights_date_time_picker.ScheduleCall.new,
      'a range of dates': northern_lights_date_range_picker.BookDates.new,
    },
  ),
  'nothing': (
    nothing.wrapLook,
    {
      'a date': nothing_date_picker.SetDueDate.new,
      'a time': nothing_time_picker.SetReminder.new,
      'a date and a time': nothing_date_time_picker.ScheduleCall.new,
      'a range of dates': nothing_date_range_picker.BookDates.new,
    },
  ),
  'one_ui': (
    one_ui.wrapLook,
    {
      'a date': one_ui_date_picker.SetDueDate.new,
      'a time': one_ui_time_picker.SetReminder.new,
      'a date and a time': one_ui_date_time_picker.ScheduleCall.new,
      'a range of dates': one_ui_date_range_picker.BookDates.new,
    },
  ),
  'pixel_art': (
    pixel_art.wrapLook,
    {
      'a date': pixel_art_date_picker.SetDueDate.new,
      'a date and a time': pixel_art_date_time_picker.ScheduleCall.new,
      'a range of dates': pixel_art_date_range_picker.BookDates.new,
    },
  ),
  'polariscope': (
    polariscope.wrapLook,
    {
      'a date': polariscope_date_picker.SetDueDate.new,
      'a date and a time': polariscope_date_time_picker.ScheduleCall.new,
      'a range of dates': polariscope_date_range_picker.BookDates.new,
    },
  ),
  'retro_desktop': (
    retro_desktop.wrapLook,
    {
      'a time': retro_desktop_time_picker.SetReminder.new,
      'a date and a time': retro_desktop_date_time_picker.ScheduleCall.new,
      'a range of dates': retro_desktop_date_range_picker.BookDates.new,
    },
  ),
  'sketch': (
    sketch.wrapLook,
    {
      'a date': sketch_date_picker.SetDueDate.new,
      'a date and a time': sketch_date_time_picker.ScheduleCall.new,
      'a range of dates': sketch_date_range_picker.BookDates.new,
    },
  ),
  'spectrum': (
    spectrum.wrapLook,
    {
      'a date': spectrum_date_picker.SetDueDate.new,
      'a range of dates': spectrum_date_range_picker.BookDates.new,
    },
  ),
  'mac_os_9': (
    mac_os_9.wrapLook,
    {
      'a date': mac_os_9_date_picker.SetDueDate.new,
      'a range of dates': mac_os_9_date_range_picker.BookDates.new,
    },
  ),
  'streamline': (
    streamline.wrapLook,
    {
      'a date': streamline_date_picker.SetDueDate.new,
      'a date and a time': streamline_date_time_picker.ScheduleCall.new,
      'a range of dates': streamline_date_range_picker.BookDates.new,
    },
  ),
  'studio': (
    studio.wrapLook,
    {
      'a date': studio_date_picker.SetDueDate.new,
      'a date and a time': studio_date_time_picker.ScheduleCall.new,
      'a range of dates': studio_date_range_picker.BookDates.new,
    },
  ),
  'terminal': (
    terminal.wrapLook,
    {
      'a date': terminal_date_picker.SetDueDate.new,
      'a date and a time': terminal_date_time_picker.ScheduleCall.new,
      'a range of dates': terminal_date_range_picker.BookDates.new,
    },
  ),
  'weui': (
    weui.wrapLook,
    {
      'a date': weui_date_picker.SetDueDate.new,
      'a time': weui_time_picker.SetReminder.new,
      'a date and a time': weui_date_time_picker.ScheduleCall.new,
      'a range of dates': weui_date_range_picker.BookDates.new,
    },
  ),
  'windows_95': (
    windows_95.wrapLook,
    {
      'a date': windows_95_date_picker.SetDueDate.new,
      'a range of dates': windows_95_date_range_picker.BookDates.new,
    },
  ),
};

final _take = RegExp(r'^(OK|Done|Confirm|Choose)$', caseSensitive: false);
final _cancel = RegExp(r'^Cancel$', caseSensitive: false);
final _anyDay = _day('[0-9]+');

RegExp _day(String day) => RegExp('\\bNov(ember)? ($day)\\b');

// Where a screen reader finds what [test] says yes to. What lies on top comes last.
List<Offset> _places(
  WidgetTester tester,
  bool Function(SemanticsData data) test,
) {
  final places = <Offset>[];
  void visit(SemanticsNode node, Matrix4 above) {
    final own = node.transform;
    final to = own == null ? above : above.multiplied(own);
    final data = node.getSemanticsData();
    if (!node.isMergedIntoParent &&
        !data.flagsCollection.isHidden &&
        test(data)) {
      places.add(MatrixUtils.transformRect(to, node.rect).center);
    }
    node.visitChildren((child) {
      visit(child, to);
      return true;
    });
  }

  for (final view in tester.binding.renderViews) {
    final root = view.owner?.semanticsOwner?.rootSemanticsNode;
    if (root != null) visit(root, Matrix4.identity());
  }
  return places;
}

// Where there are buttons with a name like [name].
List<Offset> _named(WidgetTester tester, RegExp name) => _places(
  tester,
  (data) => data.hasAction(SemanticsAction.tap) && name.hasMatch(data.label),
);

Future<void> _rest(WidgetTester tester) async {
  await tester.pump();
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 500));
  }
}

Future<void> _press(WidgetTester tester, Offset at) async {
  await tester.tapAt(at);
  await _rest(tester);
}

// Turns a wheel, and presses the 18th and the 20th for as long as there are days.
Future<void> _choose(WidgetTester tester, int daysOnPage) async {
  final wheels = find.byType(ListWheelScrollView).hitTestable();
  if (wheels.evaluate().isNotEmpty) {
    await tester.drag(wheels.last, const Offset(0, -50));
    await _rest(tester);
  }
  for (final day in ['18', '20']) {
    final days = _named(tester, _day(day));
    if (days.isEmpty || _named(tester, _anyDay).length < daysOnPage) return;
    await _press(tester, days.last);
  }
}

void main() {
  for (final MapEntry(key: look, value: (wrap, parts)) in _looks.entries) {
    for (final MapEntry(key: name, value: part) in parts.entries) {
      testWidgets('$look: what $name opens goes once it is taken', (
        tester,
      ) async {
        tester.view
          ..physicalSize = const Size(400, 844)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final semantics = tester.ensureSemantics();
        // Each example shows what it gets, so it is built again for each value.
        var given = 0;
        final type = part().runtimeType;
        debugOnRebuildDirtyWidget = (element, _) {
          if (element.widget.runtimeType == type) given++;
        };
        addTearDown(() => debugOnRebuildDirtyWidget = null);
        Future<void> show() async {
          await tester.pumpWidget(const SizedBox());
          await _rest(tester);
          await tester.pumpWidget(
            wrap(
              Brightness.light,
              null,
              null,
              GlobalKey<NavigatorState>(),
              (context, child) => child!,
              Align(alignment: Alignment.topCenter, child: part()),
            ),
          );
          await _rest(tester);
        }

        await show();
        final days = _named(tester, _anyDay).length;
        // It has a button to end with, also one that waits for a choice, or a month.
        bool isOpen() =>
            _places(
              tester,
              (data) =>
                  _take.hasMatch(data.label) || _cancel.hasMatch(data.label),
            ).isNotEmpty ||
            _named(tester, _anyDay).length > days + 7;
        final controls = _places(
          tester,
          (data) => data.hasAction(SemanticsAction.tap),
        );
        var opened = 0;
        for (final control in controls) {
          await show();
          await _press(tester, control);
          if (!isOpen()) continue;
          opened++;
          given = 0;
          await _choose(tester, days);
          final take = _named(tester, _take);
          if (take.isNotEmpty) {
            expect(given, 0, reason: 'The value came before OK.');
            await _press(tester, take.last);
          }
          expect(isOpen(), isFalse, reason: 'It is still open.');
          expect(given, 1, reason: 'How often the value came.');
          await show();
          await _press(tester, control);
          final cancel = _named(tester, _cancel);
          if (cancel.isEmpty) continue;
          given = 0;
          await _choose(tester, days);
          await _press(tester, cancel.last);
          expect(isOpen(), isFalse, reason: 'It is still open after Cancel.');
          expect(given, 0, reason: 'Cancel gave a value.');
        }
        expect(opened, isNot(0), reason: 'Nothing in it opens anything.');
        await tester.pumpWidget(const SizedBox());
        await _rest(tester);
        semantics.dispose();
      }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
    }
  }
}
