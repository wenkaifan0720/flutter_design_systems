// The pages a screen reader is read with on a Mac. READER_PAGE names the page; where the file READER_ASK appears, the answer to
// its second line goes to the file named in the first: where a part is, that it was pressed, or else the app's own semantics. With READER_TRY
// no screen reader is needed. Only on its own branch.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/src/internal/mac_reader.dart';
import 'package:ui_core/ui_core.dart';

import 'docs/action_sheet_file_actions.dart' as action_sheet_file_actions;
import 'docs/app_bar_rename_note.dart' as app_bar_rename_note;
import 'docs/banner_show_connection_status.dart'
    as banner_show_connection_status;
import 'docs/bottom_sheet_read_delivery_note.dart'
    as bottom_sheet_read_delivery_note;
import 'docs/breadcrumbs_visit_parent.dart' as breadcrumbs_visit_parent;
import 'docs/button_group_adjust_zoom.dart' as button_group_adjust_zoom;
import 'docs/button_hold_to_zoom.dart' as button_hold_to_zoom;
import 'docs/button_save_draft.dart' as button_save_draft;
import 'docs/calendar_pick_day.dart' as calendar_pick_day;
import 'docs/checkbox_group_choose_alerts.dart' as checkbox_group_choose_alerts;
import 'docs/checkbox_request_receipt.dart' as checkbox_request_receipt;
import 'docs/combobox_find_city.dart' as combobox_find_city;
import 'docs/command_palette_find_command.dart' as command_palette_find_command;
import 'docs/counter_choose_tickets.dart' as counter_choose_tickets;
import 'docs/data_table_open_order.dart' as data_table_open_order;
import 'docs/data_table_sort_stock.dart' as data_table_sort_stock;
import 'docs/date_picker_set_due_date.dart' as date_picker_set_due_date;
import 'docs/dialog_ask_once_more.dart' as dialog_ask_once_more;
import 'docs/disclosure_read_pickup.dart' as disclosure_read_pickup;
import 'docs/floating_action_button_create_note.dart'
    as floating_action_button_create_note;
import 'docs/form_field_name_project.dart' as form_field_name_project;
import 'docs/gauge_check_storage.dart' as gauge_check_storage;
import 'docs/grouped_list_choose_channel.dart' as grouped_list_choose_channel;
import 'docs/grouped_list_fold_section.dart' as grouped_list_fold_section;
import 'docs/icon_button_add_a_day.dart' as icon_button_add_a_day;
import 'docs/linear_progress_track_uploads.dart'
    as linear_progress_track_uploads;
import 'docs/list_row_choose_messages.dart' as list_row_choose_messages;
import 'docs/menu_bar_edit_note.dart' as menu_bar_edit_note;
import 'docs/menu_choose_view.dart' as menu_choose_view;
import 'docs/menu_copy_path.dart' as menu_copy_path;
import 'docs/menu_sort_files.dart' as menu_sort_files;
import 'docs/meter_check_capacity.dart' as meter_check_capacity;
import 'docs/navigation_bar_switch_destination.dart'
    as navigation_bar_switch_destination;
import 'docs/number_field_count_copies.dart' as number_field_count_copies;
import 'docs/one_time_code_enter_code.dart' as one_time_code_enter_code;
import 'docs/page_dots_browse_pages.dart' as page_dots_browse_pages;
import 'docs/password_field_check_secret.dart' as password_field_check_secret;
import 'docs/popover_read_sharing_details.dart' as popover_read_sharing_details;
import 'docs/radio_group_choose_delivery.dart' as radio_group_choose_delivery;
import 'docs/range_slider_choose_price_range.dart'
    as range_slider_choose_price_range;
import 'docs/rating_rate_guide.dart' as rating_rate_guide;
import 'docs/reorderable_list_order_stops.dart' as reorderable_list_order_stops;
import 'docs/search_field_find_title.dart' as search_field_find_title;
import 'docs/segmented_control_choose_period.dart'
    as segmented_control_choose_period;
import 'docs/select_choose_paper.dart' as select_choose_paper;
import 'docs/side_sheet_inspect_file.dart' as side_sheet_inspect_file;
import 'docs/slider_set_tone.dart' as slider_set_tone;
import 'docs/slider_set_volume.dart' as slider_set_volume;
import 'docs/split_button_save_options.dart' as split_button_save_options;
import 'docs/swipe_actions_archive_note.dart' as swipe_actions_archive_note;
import 'docs/switch_set_reminders.dart' as switch_set_reminders;
import 'docs/table_compare_costs.dart' as table_compare_costs;
import 'docs/tabs_draft_sections.dart' as tabs_draft_sections;
import 'docs/text_area_write_note.dart' as text_area_write_note;
import 'docs/text_field_name_draft.dart' as text_field_name_draft;
import 'docs/toast_confirm_save.dart' as toast_confirm_save;
import 'docs/toggle_group_choose_layout.dart' as toggle_group_choose_layout;
import 'docs/tooltip_bookmark_hint.dart' as tooltip_bookmark_hint;
import 'docs/tree_view_browse_folders.dart' as tree_view_browse_folders;
import 'mac_states.dart';
import 'own_texts.dart';

final _ask = File(Platform.environment['READER_ASK'] ?? 'ask.txt');

const _pages = <String, List<(Widget, double, double)>>{
  'buttons': [
    (button_save_draft.SaveDraft(), 300, 120),
    (icon_button_add_a_day.AddADay(), 300, 120),
    (split_button_save_options.SaveOptions(), 300, 120),
    (button_group_adjust_zoom.AdjustZoom(), 300, 120),
    (toggle_group_choose_layout.ChooseLayout(), 300, 120),
    (button_hold_to_zoom.HoldToZoom(), 300, 200),
    (tooltip_bookmark_hint.BookmarkHint(), 300, 120),
    (floating_action_button_create_note.CreateNote(), 300, 160),
  ],
  'toggles': [
    (switch_set_reminders.SetReminders(), 300, 120),
    (checkbox_request_receipt.RequestReceipt(), 300, 120),
    (checkbox_group_choose_alerts.ChooseAlerts(), 300, 240),
    (radio_group_choose_delivery.ChooseDelivery(), 300, 160),
    (rating_rate_guide.RateGuide(), 380, 160),
  ],
  'segments': [
    (segmented_control_choose_period.ChoosePeriod(), 380, 130),
    (tabs_draft_sections.DraftSections(), 440, 130),
    (navigation_bar_switch_destination.SwitchDestination(), 420, 160),
    (page_dots_browse_pages.BrowsePages(), 380, 200),
  ],
  'menus': [
    (menu_sort_files.SortFiles(), 300, 130),
    (menu_choose_view.ChooseView(), 300, 160),
    (menu_copy_path.CopyPath(), 300, 160),
  ],
  'menubar': [(menu_bar_edit_note.EditNote(), 700, 240)],
  'fields': [
    (text_field_name_draft.NameDraft(), 380, 120),
    (password_field_check_secret.CheckSecret(), 380, 120),
    (search_field_find_title.FindTitle(), 380, 160),
    (number_field_count_copies.CountCopies(), 380, 140),
    (form_field_name_project.NameProject(), 420, 230),
    (combobox_find_city.FindCity(), 380, 130),
    (select_choose_paper.ChoosePaper(), 380, 130),
    (text_area_write_note.WriteNote(), 380, 220),
  ],
  'lists': [
    (grouped_list_choose_channel.ChooseChannel(), 420, 240),
    (grouped_list_fold_section.FoldSection(), 420, 340),
    (tree_view_browse_folders.BrowseFolders(), 420, 240),
    (swipe_actions_archive_note.ArchiveNote(), 420, 200),
    (reorderable_list_order_stops.OrderStops(), 380, 300),
  ],
  'messages': [(list_row_choose_messages.ChooseMessages(), 460, 400)],
  'tables': [
    (table_compare_costs.CompareCosts(), 640, 200),
    (data_table_sort_stock.SortStock(), 640, 240),
    (data_table_open_order.OpenOrder(), 640, 280),
  ],
  'sheet': [(bottom_sheet_read_delivery_note.ReadDeliveryNote(), 1200, 620)],
  'panels': [
    (side_sheet_inspect_file.InspectFile(), 1000, 300),
    (popover_read_sharing_details.ReadSharingDetails(), 400, 200),
    (action_sheet_file_actions.FileActions(), 400, 200),
    (disclosure_read_pickup.ReadPickup(), 400, 200),
  ],
  'alert': [(dialog_ask_once_more.AskOnceMore(), 1200, 620)],
  'sliders': [
    (slider_set_volume.SetVolume(), 440, 140),
    (slider_set_tone.SetTone(), 440, 160),
    (range_slider_choose_price_range.ChoosePriceRange(), 440, 160),
    (meter_check_capacity.CheckCapacity(), 400, 160),
    (gauge_check_storage.CheckStorage(), 400, 240),
  ],
  'palette': [(command_palette_find_command.FindCommand(), 1200, 620)],
  'dates': [
    (date_picker_set_due_date.SetDueDate(), 420, 420),
    (calendar_pick_day.PickDay(), 420, 420),
  ],
  'bars': [
    (app_bar_rename_note.RenameNote(), 1000, 160),
    (breadcrumbs_visit_parent.VisitParent(), 600, 120),
    (one_time_code_enter_code.EnterCode(), 420, 200),
  ],
  'toasts': [
    (toast_confirm_save.ConfirmSave(), 400, 200),
    (banner_show_connection_status.ShowConnectionStatus(), 480, 200),
    (linear_progress_track_uploads.TrackUploads(), 380, 160),
    (counter_choose_tickets.ChooseTickets(), 380, 200),
  ],
  'off': [(_Off(), 420, 420), (_Steps(), 300, 120)],
  'sidebar': [(_Places(), 900, 560)],
  'many': [(_Many(), 1200, 620)],
  'buttoned': [(_Buttoned(), 420, 420)],
  'typed': [(_Typed(), 420, 420)],
  'own': [(_Own(), 420, 420)],
  'secret': [(_Secret(), 420, 420)],
  'shown': [(_Secret(), 420, 420)],
  'ready': [(_Ready(), 420, 420)],
  'late': [(_Ready(), 420, 420)],
  'rush': [(_Beside(), 420, 420)],
  'stands': [(_Beside(), 420, 420)],
  'repeat': [(_Repeat(), 420, 420)],
  'panel': [(_Opens('panel'), 420, 420)],
  'window': [(_Opens('window'), 420, 420)],
  'second': [(_Opens('second'), 420, 420)],
  'cleared': [(_Cleared(), 420, 420)],
  'raw': [(_Raw(), 420, 420)],
  'beside': [(_Beside(), 420, 420)],
  'filled': [(_Filled(), 420, 420)],
  'systembar': [(_Beside(), 420, 420)],
  'worth': [(_Worth(), 420, 420)],
  'states': [(StatesPage(), 420, 620)],
  'values': [(ValuesPage(), 420, 420)],
  'mixed_box': [(MixedPage(isButton: false), 420, 240)],
  'mixed_button': [(MixedPage(isButton: true), 420, 240)],
  'code': [
    (GlassOtpField(length: 4, semanticLabel: 'Code from your phone'), 420, 200),
  ],
};

// What ui_core finds of the system's elements from here.
void _sayElements() {
  final mac = MacReader.system;
  String told(Object one, int depth) => [
    '${mac!.isField(one) ? 'field ' : ''}"${mac.nameOf(one)}"',
    if (depth < 8)
      for (final part in mac.childrenOf(one)) '(${told(part, depth + 1)})',
  ].join(' ');
  _say(
    'SECOND semantics ${SemanticsBinding.instance.semanticsEnabled}, system ${mac != null}, '
    'keys ${FocusManager.instance.primaryFocus}\n'
    '  pages ${[for (final page in mac?.pages ?? const []) told(page, 0)].join(' | ')}\n'
    '  in front ${[if (mac?.view case final view?)
      for (final page in mac!.pagesIn(view)) told(page, 0)].join(' | ')}',
  );
}

void _say(String what) =>
    File('${_ask.path}.log')
        .writeAsStringSync('$what\n', mode: FileMode.append, flush: true);

Future<void> main(List<String> words) async {
  WidgetsFlutterBinding.ensureInitialized();
  if (words.contains('second')) {
    FlutterError.onError = (details) =>
        _say('SECOND ERROR ${details.exceptionAsString()}');
    Timer.periodic(const Duration(seconds: 2), (_) => _sayElements());
    await loadGlass();
    return runApp(
      GlassApp(
        title: 'Second',
        brightness: Brightness.light,
        debugShowCheckedModeBanner: false,
        home: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 20,
          children: [
            const GlassTextField(semanticLabel: 'City'),
            for (final name in const ['Oslo', 'Lima'])
              GlassButton(onPressed: () {}, child: Text(name)),
          ],
        ),
      ),
    );
  }
  FlutterError.onError = (details) =>
      _say('ERROR ${details.exceptionAsString()} ${details.context}');
  await loadGlass();
  final page = Platform.environment['READER_PAGE'] ?? 'buttons';
  if (Platform.environment.containsKey('READER_TRY')) {
    SemanticsBinding.instance.ensureSemantics();
  }
  if (page == 'cost') return _cost();
  runApp(
    GlassApp(
      title: 'Reader',
      brightness: Brightness.light,
      debugShowCheckedModeBanner: false,
      home: Padding(
        padding: const EdgeInsets.all(16),
        child: Align(
          alignment: AlignmentDirectional.topStart,
          child: Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              for (final (part, width, height) in _pages[page]!)
                SizedBox(
                  width: width,
                  height: height,
                  child: Align(
                    alignment: AlignmentDirectional.topStart,
                    child: part,
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
  await WidgetsBinding.instance.waitUntilFirstFrameRasterized;
  SemanticsBinding.instance.addSemanticsActionListener((event) {
    if (event.type == SemanticsAction.showOnScreen) return;
    final node = RendererBinding.instance.renderViews
        .map(
          (view) => view.owner?.semanticsOwner?.getSemanticsNode(event.nodeId),
        )
        .nonNulls
        .firstOrNull;
    _say('ACTION ${event.type.name} "${node?.label}"');
  });
  switch (Platform.environment['READER_FOLLOW']) {
    case final how? when const {'given', 'words'}.contains(how):
      tellStates(how, _say);
    case _:
  }
  void semantics() =>
      _say('SEMANTICS ${SemanticsBinding.instance.semanticsEnabled}');
  SemanticsBinding.instance.addSemanticsEnabledListener(semantics);
  semantics();
  // Each text the system has of a field, and since when.
  if (page == 'stands') {
    var had = '';
    Timer.periodic(const Duration(milliseconds: 4), (_) {
      final now = '${systemTexts()}';
      if (now == had) return;
      had = now;
      _say('${DateTime.now().millisecondsSinceEpoch} SYSTEM $now');
    });
  }
  // How long the app stood still: a reader waits for it.
  var last = DateTime.now();
  Timer.periodic(const Duration(milliseconds: 20), (_) {
    final now = DateTime.now();
    final still = now.difference(last).inMilliseconds;
    if (still > 300)
      _say('${now.millisecondsSinceEpoch} STOOD STILL $still ms');
    last = now;
  });
  // What the app is told of VoiceOver, and when.
  bool? runs;
  Timer.periodic(const Duration(milliseconds: 20), (_) {
    final now = MacReader.system?.hasVoiceOver;
    if (now == runs) return;
    runs = now;
    _say('${DateTime.now().millisecondsSinceEpoch} VOICEOVER $now');
  });
  _say('READY');
  Timer.periodic(const Duration(milliseconds: 40), (_) {
    if (!_ask.existsSync()) return;
    final [to, ...question] = _ask.readAsStringSync().trim().split('\n');
    if (to.isEmpty) return;
    File(to).writeAsStringSync(
      question.isEmpty
          ? _tree()
          : question.first == 'texts'
          ? jsonEncode(ownTexts())
          : _answer(question.first),
    );
    _ask.deleteSync();
  });
}

// What reading the semantics costs: a table of 200 rows scrolls, and then 200 rows that are all built at once. Everything that listens to the
// semantics between our two listeners is timed, frame by frame: ui_core's own begins with the first page, after the first of them.
Future<void> _cost() async {
  // Without a window this is tried on a test device, which passes for a phone.
  if (kDebugMode) debugDefaultTargetPlatformOverride = TargetPlatform.windows;
  SemanticsBinding.instance.ensureSemantics();
  runApp(
    const Directionality(
      textDirection: TextDirection.ltr,
      child: Text('Empty'),
    ),
  );
  await Future<void>.delayed(const Duration(seconds: 2));
  final own = RendererBinding.instance.renderViews.first.owner!.semanticsOwner!;
  final clock = Stopwatch();
  final read = <int>[], frames = <int>[], drawn = <int>[];
  own.addListener(
    () => clock
      ..reset()
      ..start(),
  );
  void show(Widget child) => runApp(
    GlassApp(
      title: 'Reader',
      brightness: Brightness.light,
      debugShowCheckedModeBanner: false,
      home: Align(
        alignment: AlignmentDirectional.topStart,
        child: SizedBox(width: 900, height: 620, child: child),
      ),
    ),
  );
  show(GlassButton(onPressed: () {}, child: const Text('Save')));
  await Future<void>.delayed(const Duration(seconds: 3));
  own.addListener(() => read.add((clock..stop()).elapsedMicroseconds));
  SchedulerBinding.instance.addTimingsCallback((timings) {
    for (final one in timings) {
      frames.add(one.buildDuration.inMicroseconds);
      drawn.add(one.rasterDuration.inMicroseconds);
    }
  });
  for (final (name, page) in [
    ('a table of 200 rows', _table()),
    ('200 rows, all built', _rows()),
    ('the same and a password', _rows(isSecret: true)),
  ]) {
    show(KeyedSubtree(key: ValueKey(name), child: page));
    await Future<void>.delayed(const Duration(seconds: 3));
    ScrollPosition? position;
    void find(Element element) {
      if (element is StatefulElement && element.state is ScrollableState) {
        final one = (element.state as ScrollableState).position;
        if (one.axis == Axis.vertical &&
            one.maxScrollExtent > (position?.maxScrollExtent ?? 0)) {
          position = one;
        }
      }
      element.visitChildren(find);
    }

    WidgetsBinding.instance.rootElement!.visitChildren(find);
    var nodes = 0;
    void count(SemanticsNode node) {
      nodes++;
      node.visitChildren((child) {
        count(child);
        return true;
      });
    }

    count(own.rootSemanticsNode!);
    _say('$name: $nodes nodes, scrolls by ${position?.maxScrollExtent}');
    for (var turn = 0; turn < 2; turn++) {
      read.clear();
      frames.clear();
      drawn.clear();
      for (var i = 0; i < 300; i++) {
        position!.jumpTo(
          position!.maxScrollExtent * .5 * (1 - (i / 150 - 1).abs()),
        );
        await WidgetsBinding.instance.endOfFrame;
      }
      await Future<void>.delayed(const Duration(seconds: 2));
      _say('  reading the semantics: ${_spread(read)}');
      _say('  all of the frame on the app\'s thread: ${_spread(frames)}');
      _say('  drawing: ${_spread(drawn)}');
    }
  }
  _say('END');
}

String _spread(List<int> all) {
  if (all.isEmpty) return 'none';
  all.sort();
  String at(double share) =>
      (all[((all.length - 1) * share).round()] / 1000).toStringAsFixed(3);
  return '${all.length} times, median ${at(.5)}, 95 of 100 under ${at(.95)}, most ${at(1)} ms';
}

Widget _table() => GlassTable(
  columns: [
    for (final name in ['Order', 'Name', 'City', 'Total', 'State'])
      GlassTableColumn(label: Text(name)),
  ],
  rows: [
    for (var i = 0; i < 200; i++)
      GlassTableRow(
        key: ValueKey(i),
        cells: [
          Text('A-${100 + i}'),
          Text('Name $i'),
          Text('City ${i % 17}'),
          Text('\$${i * 3}'),
          Text(i.isEven ? 'Sent' : 'Open'),
        ],
      ),
  ],
);

Widget _rows({bool isSecret = false}) => SingleChildScrollView(
  child: GlassListSection(
    children: [
      if (isSecret)
        const GlassPasswordField(semanticLabel: 'Password', autofocus: true),
      for (var i = 0; i < 200; i++)
        GlassListRow(
          title: Text('Name $i'),
          subtitle: Text('City ${i % 17}'),
          onTap: () {},
        ),
    ],
  ),
);

void _announce(String words) => unawaited(
  SemanticsService.sendAnnouncement(
    RendererBinding.instance.renderViews.first.flutterView,
    words,
    TextDirection.ltr,
  ),
);

// Presses a part as a screen reader does, or says where it is, in logical pixels, and how high all is. The last one is the one on top, and one
// that can be pressed goes before words of the same name.
String _answer(String question) {
  final [verb, ...words] = question.split(' ');
  final name = words.join(' ');
  // One announcement, and after so many milliseconds another.
  if (verb == 'tell') {
    final [wait, first, ...second] = name.split('|');
    _announce(first);
    if (second case [final words]) {
      Timer(Duration(milliseconds: int.parse(wait)), () => _announce(words));
    }
    return 'told';
  }
  (SemanticsNode, Matrix4)? found;
  var presses = false;
  final view = RendererBinding.instance.renderViews.first;
  void look(SemanticsNode node, Matrix4 to) {
    final at = node.transform == null ? to : to.multiplied(node.transform!);
    final said = node.getSemanticsData();
    final label = said.label.trim();
    final can = said.hasAction(SemanticsAction.tap);
    if (!node.isMergedIntoParent &&
        (label == name || label.split('\n').first.trim() == name) &&
        (can || !presses)) {
      found = (node, at);
      presses = can;
    }
    node.visitChildren((child) {
      look(child, at);
      return true;
    });
  }

  final root = view.owner?.semanticsOwner?.rootSemanticsNode;
  if (root == null) return 'NO SEMANTICS';
  look(root, Matrix4.identity());
  if (found == null) return 'NOT FOUND';
  final (node, at) = found!;
  if (verb == 'press') {
    if (!presses) return 'CANNOT';
    node.owner!.performAction(node.id, SemanticsAction.tap);
    return 'pressed';
  }
  final dpr = view.flutterView.devicePixelRatio;
  final middle = MatrixUtils.transformRect(at, node.rect).center / dpr;
  return '${middle.dx} ${middle.dy} ${view.flutterView.physicalSize.height / dpr}';
}

// What Flutter hands to the system, one node a line.
String _tree() {
  final out = StringBuffer();
  void walk(SemanticsNode node, int depth) {
    final said = node.getSemanticsData();
    final what = [
      if (said.label.isNotEmpty) 'label "${said.label}"',
      if (said.value.isNotEmpty) 'value "${said.value}"',
      if (said.hint.isNotEmpty) 'hint "${said.hint}"',
      if (said.tooltip.isNotEmpty) 'tooltip "${said.tooltip}"',
      if (said.role != SemanticsRole.none) 'role ${said.role.name}',
      if (said.headingLevel > 0) 'heading ${said.headingLevel}',
      said.flagsCollection.toStrings().join(' '),
      '{${[for (final a in SemanticsAction.values)
        if (said.actions & a.index != 0) a.name].join(' ')}}',
    ];
    out.writeln('${'  ' * depth}#${node.id} ${what.join(', ')}');
    if (node.mergeAllDescendantsIntoThisNode) return;
    for (final child in node.debugListChildrenInOrder(
      DebugSemanticsDumpOrder.traversalOrder,
    )) {
      if (!child.isMergedIntoParent) walk(child, depth + 1);
    }
  }

  for (final view in RendererBinding.instance.renderViews) {
    final root = view.owner?.semanticsOwner?.rootSemanticsNode;
    if (root != null) walk(root, 0);
  }
  return '$out';
}

// Parts that have a value beside their name.
class _Worth extends StatefulWidget {
  const _Worth();

  @override
  State<_Worth> createState() => _WorthState();
}

class _WorthState extends State<_Worth> {
  final _title = TextEditingController(text: 'fig');
  double _volume = .4;
  int _tab = 0;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 20,
    children: [
      MergeSemantics(
        child: Semantics(
          button: true,
          label: 'City',
          value: 'Berlin',
          child: FocusableActionDetector(
            child: GestureDetector(
              onTap: () {},
              child: const SizedBox(width: 120, height: 32),
            ),
          ),
        ),
      ),
      SizedBox(
        width: 300,
        child: GlassSlider(
          value: _volume,
          onChanged: (next) => setState(() => _volume = next),
          semanticLabel: 'Volume',
        ),
      ),
      GlassTabBar(
        index: _tab,
        onChanged: (next) => setState(() => _tab = next),
        tabs: const [
          GlassTab(
            label: 'Today',
            icon: GlassBadge(
              count: 3,
              semanticLabel: '3 questions',
              place: GlassBadgePlace.icon,
              child: SizedBox.square(dimension: 24),
            ),
          ),
          GlassTab(label: 'Notes', icon: SizedBox.square(dimension: 24)),
        ],
      ),
      SizedBox(
        width: 300,
        child: GlassTextField(semanticLabel: 'Title', controller: _title),
      ),
    ],
  );
}

// The same parts, out of use.
// Fields of ui_core's with a button in them: one that is always there, and one that comes with the first letter.
class _Buttoned extends StatefulWidget {
  const _Buttoned();

  @override
  State<_Buttoned> createState() => _ButtonedState();
}

class _ButtonedState extends State<_Buttoned> {
  final _secret = TextEditingController(text: 'plum');
  final _title = TextEditingController();
  bool _hidden = true;

  Widget _field(
    String name,
    TextEditingController words,
    String button,
    VoidCallback pressed, {
    bool always = false,
  }) => SizedBox(
    width: 320,
    child: RawInputDecorator(
      labelText: name,
      builder: (context, parts) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [parts.label!, parts.control],
      ),
      child: RawTextField(
        controller: words,
        obscureText: always && _hidden,
        style: const TextStyle(fontSize: 17, color: Color(0xFF000000)),
        builder: (context, details) => DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFF808080)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(child: details.editableText),
                if (always || !details.isEmpty)
                  RawButton(
                    semanticLabel: button,
                    onPressed: pressed,
                    builder: (context, states, _) => const SizedBox.square(
                      dimension: 24,
                      child: ColoredBox(color: Color(0xFF808080)),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 20,
    children: [
      GlassButton(onPressed: () {}, child: const Text('Save')),
      _field(
        'Password',
        _secret,
        'Show password',
        () => setState(() => _hidden = !_hidden),
        always: true,
      ),
      _field('Search titles', _title, 'Clear', _title.clear),
      GlassButton(onPressed: () {}, child: const Text('Done')),
    ],
  );
}

// Liquid Glass's own fields with a button in them, in the order of the page before.
class _Own extends StatefulWidget {
  const _Own();

  @override
  State<_Own> createState() => _OwnState();
}

class _OwnState extends State<_Own> {
  final _secret = TextEditingController(text: 'plum');

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 20,
    children: [
      GlassButton(onPressed: () {}, child: const Text('Save')),
      GlassPasswordField(
        controller: _secret,
        semanticLabel: 'Password',
        hideOnBlur: false,
      ),
      const GlassSearchField(hintText: 'Search titles'),
      GlassButton(onPressed: () {}, child: const Text('Done')),
    ],
  );
}

// A password that is hidden, shown and hidden again, and a code that is no secret.
class _Secret extends StatelessWidget {
  const _Secret();

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 20,
    children: [
      const GlassPasswordField(semanticLabel: 'Password', hideOnBlur: false),
      const GlassOtpField(length: 4, semanticLabel: 'Code from your phone'),
      GlassButton(onPressed: () {}, child: const Text('Done')),
    ],
  );
}

// Opens another window, of the system's or of Flutter's. It closes after 14 seconds.
class _Opens extends StatelessWidget {
  const _Opens(this.what);

  final String what;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 20,
    children: [
      GlassButton(
        onPressed: () => const MethodChannel('proof').invokeMethod<void>(what),
        child: const Text('Open'),
      ),
      for (final name in const ['Save', 'Done'])
        GlassButton(onPressed: () {}, child: Text(name)),
    ],
  );
}

// ui_core's own field for a password, with a button in it.
class _Raw extends StatefulWidget {
  const _Raw();

  @override
  State<_Raw> createState() => _RawState();
}

class _RawState extends State<_Raw> {
  var _isHidden = true;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 20,
    children: [
      RawInputDecorator(
        labelText: 'Password',
        builder: (context, parts) => parts.control,
        child: RawTextField(
          obscureText: _isHidden,
          style: const TextStyle(fontSize: 17, color: Color(0xFF000000)),
          builder: (context, details) => DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFF808080)),
            ),
            child: Row(
              children: [
                Expanded(child: details.editableText),
                RawButton(
                  semanticLabel: _isHidden ? 'Show' : 'Hide',
                  onPressed: () => setState(() => _isHidden = !_isHidden),
                  builder: (context, states, _) => const SizedBox.square(
                    dimension: 24,
                    child: ColoredBox(color: Color(0xFF808080)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      GlassButton(onPressed: () {}, child: const Text('Done')),
    ],
  );
}

// Buttons that change what stands in a field.
class _Cleared extends StatefulWidget {
  const _Cleared();

  @override
  State<_Cleared> createState() => _ClearedState();
}

class _ClearedState extends State<_Cleared> {
  final _city = TextEditingController();

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 20,
    children: [
      GlassTextField(semanticLabel: 'City', controller: _city),
      GlassButton(
        onPressed: () => _city.text = 'Oslo',
        child: const Text('Fill in'),
      ),
      GlassButton(onPressed: _city.clear, child: const Text('Empty it')),
      GlassButton(onPressed: () {}, child: const Text('Done')),
    ],
  );
}

// Two passwords, one after the other.
class _Repeat extends StatelessWidget {
  const _Repeat();

  @override
  Widget build(BuildContext context) => const Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 20,
    children: [
      GlassTextField(semanticLabel: 'Name'),
      GlassPasswordField(semanticLabel: 'New password'),
      GlassPasswordField(semanticLabel: 'Repeat password'),
    ],
  );
}

// A password between two fields that anybody may read.
class _Beside extends StatelessWidget {
  const _Beside();

  @override
  Widget build(BuildContext context) => const Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 20,
    children: [
      GlassTextField(semanticLabel: 'Name'),
      GlassPasswordField(semanticLabel: 'Password'),
      GlassTextField(semanticLabel: 'City'),
    ],
  );
}

// A password is in it already, and it has the keyboard at once.
class _Ready extends StatefulWidget {
  const _Ready();

  @override
  State<_Ready> createState() => _ReadyState();
}

class _ReadyState extends State<_Ready> {
  final _secret = TextEditingController(text: 'plum');

  @override
  Widget build(BuildContext context) => GlassPasswordField(
    controller: _secret,
    semanticLabel: 'Password',
    autofocus: true,
  );
}

// A search that has words, and so its button, from the beginning.
class _Filled extends StatefulWidget {
  const _Filled();

  @override
  State<_Filled> createState() => _FilledState();
}

class _FilledState extends State<_Filled> {
  final _title = TextEditingController(text: 'fig');

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 20,
    children: [
      GlassButton(onPressed: () {}, child: const Text('Save')),
      GlassSearchField(controller: _title, hintText: 'Search titles'),
      GlassButton(onPressed: () {}, child: const Text('Done')),
    ],
  );
}

// The same words typed in a field whose text stands beside its button, and in one that is a node alone.
class _Typed extends StatefulWidget {
  const _Typed();

  @override
  State<_Typed> createState() => _TypedState();
}

class _TypedState extends State<_Typed> {
  final _first = TextEditingController(), _second = TextEditingController();

  Widget _box(TextEditingController words, {bool clears = false}) =>
      RawTextField(
        controller: words,
        style: const TextStyle(fontSize: 17, color: Color(0xFF000000)),
        builder: (context, details) => DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFF808080)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(child: details.editableText),
                if (clears && !details.isEmpty)
                  RawButton(
                    semanticLabel: 'Clear',
                    onPressed: words.clear,
                    builder: (context, states, _) => const SizedBox.square(
                      dimension: 24,
                      child: ColoredBox(color: Color(0xFF808080)),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 320,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 20,
      children: [
        RawInputDecorator(
          labelText: 'Title',
          builder: (context, parts) => parts.control,
          child: _box(_first, clears: true),
        ),
        Semantics(container: true, label: 'Note', child: _box(_second)),
      ],
    ),
  );
}

class _Off extends StatelessWidget {
  const _Off();

  @override
  Widget build(BuildContext context) => const Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 10,
    children: [
      GlassButton(onPressed: null, child: Text('Send')),
      GlassSwitch(value: true, onChanged: null, semanticLabel: 'Sounds'),
      GlassCheckbox(value: true, onChanged: null, label: Text('Keep a copy')),
      SizedBox(
        width: 300,
        child: GlassSlider(
          value: .5,
          onChanged: null,
          semanticLabel: 'Balance',
        ),
      ),
      SizedBox(
        width: 300,
        child: GlassTextField(
          enabled: false,
          semanticLabel: 'City',
          hintText: 'City',
        ),
      ),
      SizedBox(
        width: 300,
        child: GlassTextField(
          readOnly: true,
          semanticLabel: 'Number',
          hintText: 'Number',
        ),
      ),
    ],
  );
}

class _Steps extends StatefulWidget {
  const _Steps();

  @override
  State<_Steps> createState() => _StepsState();
}

class _StepsState extends State<_Steps> {
  double guests = 2;

  @override
  Widget build(BuildContext context) => GlassStepper(
    value: guests,
    min: 1,
    max: 4,
    semanticLabel: 'Guests',
    onChanged: (next) => setState(() => guests = next),
  );
}

class _Many extends StatelessWidget {
  const _Many();

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 4,
    runSpacing: 2,
    children: [
      GlassButton(autofocus: true, onPressed: () {}, child: const Text('Save')),
      for (var i = 1; i <= 500; i++)
        Semantics(
          container: true,
          button: true,
          label: 'Part $i',
          onTap: () {},
          child: const SizedBox(width: 24, height: 14),
        ),
    ],
  );
}

class _Places extends StatefulWidget {
  const _Places();

  @override
  State<_Places> createState() => _PlacesState();
}

class _PlacesState extends State<_Places> {
  Object place = 'Inbox';

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: 260,
        height: 420,
        child: GlassSidebar(
          title: const Text('Mail'),
          semanticLabel: 'Places',
          value: place,
          onChanged: (next) => setState(() => place = next),
          sections: const [
            GlassSidebarSection(
              title: Text('Work'),
              items: [
                GlassSidebarItem(
                  value: 'Inbox',
                  icon: SizedBox.square(dimension: 16),
                  label: Text('Inbox'),
                ),
                GlassSidebarItem(
                  value: 'Sent',
                  icon: SizedBox.square(dimension: 16),
                  label: Text('Sent'),
                ),
                GlassSidebarItem(
                  value: 'Drafts',
                  icon: SizedBox.square(dimension: 16),
                  label: Text('Drafts'),
                ),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(width: 40),
      Text('Open: $place'),
    ],
  );
}
