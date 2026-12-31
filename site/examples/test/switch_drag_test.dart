// A finger and a mouse push the thumb of every look's switch. Material's and Cupertino's are Flutter's own, and
// Liquid Glass tests its own.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/switch_drag.dart';

import 'package:ant_design_ui/ant_design_ui.dart' show AntSwitch;
import 'package:appliance_ui/appliance_ui.dart' show ApplianceSwitch;
import 'package:brutal_ui/brutal_ui.dart' show BrutalSwitch;
import 'package:carbon_ui/carbon_ui.dart'
    show CarbonSwitch, CarbonSwitchListTile;
import 'package:civic_ui/civic_ui.dart' show CivicSwitch;
import 'package:clay_ui/clay_ui.dart' show ClaySwitch;
import 'package:comic_ui/comic_ui.dart' show ComicSwitch, ComicSwitchRow;
import 'package:cyberdeck_ui/cyberdeck_ui.dart'
    show CyberdeckSwitch, CyberdeckSwitchListTile;
import 'package:design_system_examples/ant/theme.dart' as ant;
import 'package:design_system_examples/appliance/theme.dart' as appliance;
import 'package:design_system_examples/brutal/theme.dart' as brutal;
import 'package:design_system_examples/carbon/theme.dart' as carbon;
import 'package:design_system_examples/civic/theme.dart' as civic;
import 'package:design_system_examples/clay/theme.dart' as clay;
import 'package:design_system_examples/comic/theme.dart' as comic;
import 'package:design_system_examples/cyberdeck/theme.dart' as cyberdeck;

typedef _Wrap = Widget Function(
  Brightness brightness,
  String? preset,
  String? palette,
  GlobalKey<NavigatorState> navigatorKey,
  TransitionBuilder builder,
  Widget home,
);
typedef _Switch = Widget Function(bool value, ValueChanged<bool>? onChanged);

final Map<String, (_Wrap, _Switch)> _looks = {
  'ant': (
    ant.wrapLook,
    (value, onChanged) => AntSwitch(
      value: value,
      onChanged: onChanged,
      semanticLabel: 'Reminders',
    ),
  ),
  'appliance': (
    appliance.wrapLook,
    (value, onChanged) => ApplianceSwitch(
      value: value,
      onChanged: onChanged,
      semanticLabel: 'Reminders',
    ),
  ),
  'brutal': (
    brutal.wrapLook,
    (value, onChanged) => BrutalSwitch(
      value: value,
      onChanged: onChanged,
      semanticLabel: 'Reminders',
    ),
  ),
  'carbon': (
    carbon.wrapLook,
    (value, onChanged) => CarbonSwitch(
      value: value,
      onChanged: onChanged,
      semanticLabel: 'Reminders',
    ),
  ),
  'civic': (
    civic.wrapLook,
    (value, onChanged) => CivicSwitch(value: value, onChanged: onChanged),
  ),
  'clay': (
    clay.wrapLook,
    (value, onChanged) => ClaySwitch(
      value: value,
      onChanged: onChanged,
      semanticLabel: 'Reminders',
    ),
  ),
  'comic': (
    comic.wrapLook,
    (value, onChanged) => ComicSwitch(
      value: value,
      onChanged: onChanged,
      semanticLabel: 'Reminders',
    ),
  ),
  'cyberdeck': (
    cyberdeck.wrapLook,
    (value, onChanged) => CyberdeckSwitch(
      value: value,
      onChanged: onChanged,
      semanticLabel: 'Reminders',
    ),
  ),
};

// The rows that are a switch themselves.
final Map<String, _Switch> _rows = {
  'carbon': (value, onChanged) => CarbonSwitchListTile(
    title: const Text('Reminders'),
    value: value,
    onChanged: onChanged,
  ),
  'comic': (value, onChanged) => ComicSwitchRow(
    label: const Text('Reminders'),
    value: value,
    onChanged: onChanged,
  ),
  'cyberdeck': (value, onChanged) => CyberdeckSwitchListTile(
    title: const Text('Reminders'),
    value: value,
    onChanged: onChanged,
  ),
};

void main() {
  for (final MapEntry(key: look, value: (wrap, control)) in _looks.entries) {
    group(look, () {
      Widget app(Widget home) => wrap(
        Brightness.light,
        null,
        null,
        GlobalKey<NavigatorState>(),
        (context, child) => child!,
        home,
      );
      testSwitchDrag(app: app, control: control);
      if (_rows[look] case final row?) testSwitchRowDrag(app: app, row: row);
    });
  }
}
