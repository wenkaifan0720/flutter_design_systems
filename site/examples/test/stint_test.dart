import 'package:flutter_test/flutter_test.dart';

import 'look_settings_checks.dart' as look_settings;
import 'stint_accent_checks.dart' as accent;
import 'stint_between_widths_checks.dart' as between_widths;
import 'stint_chosen_menu_checks.dart' as chosen_menu;
import 'stint_comment_keys_checks.dart' as comment_keys;
import 'stint_count_checks.dart' as count;
import 'stint_day_bars_checks.dart' as day_bars;
import 'stint_device_checks.dart' as device;
import 'stint_dialogs_middle_checks.dart' as dialogs_middle;
import 'stint_field_line_checks.dart' as field_line;
import 'stint_fit_checks.dart' as fit;
import 'stint_focus_heard_checks.dart' as focus_heard;
import 'stint_focus_mark_checks.dart' as focus_mark;
import 'stint_glass_at_ends_checks.dart' as glass_at_ends;
import 'stint_less_motion_checks.dart' as less_motion;
import 'stint_liquid_glass_checks.dart' as liquid_glass;
import 'stint_list_ends_checks.dart' as list_ends;
import 'stint_names_whole_checks.dart' as names_whole;
import 'stint_narrower_checks.dart' as narrower;
import 'stint_on_phone_checks.dart' as on_phone;
import 'stint_page_foot_checks.dart' as page_foot;
import 'stint_pane_order_checks.dart' as pane_order;
import 'stint_phone_checks.dart' as phone;
import 'stint_places_checks.dart' as places;
import 'stint_report_fits_checks.dart' as report_fits;
import 'stint_row_action_checks.dart' as row_action;
import 'stint_search_escape_checks.dart' as search_escape;
import 'stint_sheet_height_checks.dart' as sheet_height;
import 'stint_shortcut_checks.dart' as shortcut;
import 'stint_side_edges_checks.dart' as side_edges;
import 'stint_side_name_line_checks.dart' as side_name_line;
import 'stint_soft_shadows_checks.dart' as soft_shadows;
import 'stint_status_bar_checks.dart' as status_bar;
import 'stint_tab_order_checks.dart' as tab_order;
import 'stint_tab_round_checks.dart' as tab_round;
import 'stint_tabs_keep_state_checks.dart' as tabs_keep_state;
import 'stint_talk_first_frame_checks.dart' as talk_first_frame;
import 'stint_team_line_checks.dart' as team_line;
import 'stint_timer_checks.dart' as timer;
import 'stint_typing_heard_checks.dart' as typing_heard;
import 'stint_viewer_centred_checks.dart' as viewer_centred;
import 'stint_viewer_drag_checks.dart' as viewer_drag;
import 'stint_way_out_checks.dart' as way_out;
import 'stint_wide_checks.dart' as wide;

/// What is asked of Stint in every design system alike, in one file: the app and all
/// the design systems are compiled and warmed up once. One part of it runs by itself,
/// too, and `--dart-define=LOOKS=ant,civic` asks about those design systems only:
///
///     flutter test --dart-define=LOOKS=gloss test/stint_places_checks.dart
void main() {
  group('look settings:', look_settings.main);
  group('accent:', accent.main);
  group('between widths:', between_widths.main);
  group('chosen menu:', chosen_menu.main);
  group('comment keys:', comment_keys.main);
  group('count:', count.main);
  group('day bars:', day_bars.main);
  group('device:', device.main);
  group('dialogs middle:', dialogs_middle.main);
  group('field line:', field_line.main);
  group('fit:', fit.main);
  group('focus heard:', focus_heard.main);
  group('focus mark:', focus_mark.main);
  group('glass at ends:', glass_at_ends.main);
  group('less motion:', less_motion.main);
  group('liquid glass:', liquid_glass.main);
  group('list ends:', list_ends.main);
  group('names whole:', names_whole.main);
  group('narrower:', narrower.main);
  group('on phone:', on_phone.main);
  group('page foot:', page_foot.main);
  group('pane order:', pane_order.main);
  group('phone:', phone.main);
  group('places:', places.main);
  group('report fits:', report_fits.main);
  group('row action:', row_action.main);
  group('search escape:', search_escape.main);
  group('sheet height:', sheet_height.main);
  group('shortcut:', shortcut.main);
  group('side edges:', side_edges.main);
  group('side name line:', side_name_line.main);
  group('soft shadows:', soft_shadows.main);
  group('status bar:', status_bar.main);
  group('tab order:', tab_order.main);
  group('tab round:', tab_round.main);
  group('tabs keep state:', tabs_keep_state.main);
  group('talk first frame:', talk_first_frame.main);
  group('team line:', team_line.main);
  group('timer:', timer.main);
  group('typing heard:', typing_heard.main);
  group('viewer centred:', viewer_centred.main);
  group('viewer drag:', viewer_drag.main);
  group('way out:', way_out.main);
  group('wide:', wide.main);
}
