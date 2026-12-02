// Each name appliance_ui renamed or moved since 0.3.0, used once; dart fix makes the change
// (appliance_ui.dart.expect). 0.3.0's label, hint, helper and error on the fields are not here: from 2.0.0 those
// names are the fields' widget slots.
import 'package:appliance_ui/appliance_host.dart';
import 'package:appliance_ui/appliance_ui.dart';

dynamic any;

void constructors() {
  ApplianceListTile(title: any, destructive: any);
  ApplianceMenuRow(label: any, states: any, destructive: any, chosen: any);
  ApplianceSheetAction(any, onPressed: any, destructive: any);
  ApplianceSearchField(hint: any);
  ApplianceCommandPalette(commands: any, hint: any);
  ApplianceSlider(value: any, onChanged: any, valueText: any);
  AppliancePreview(child: any, activeIndex: any);
  // 1.0.0: ApplianceForm is RawForm, whose onSubmit is onSubmitted.
  ApplianceForm(onSubmit: any, child: any);
}

void fields(
  ApplianceListTile listTile,
  ApplianceMenuRow menuRow,
  ApplianceSheetAction sheetAction,
  ApplianceSearchField searchField,
  ApplianceCommandPalette commandPalette,
  ApplianceSlider slider,
  AppliancePreview preview,
) {
  listTile.destructive;
  menuRow.destructive;
  menuRow.chosen;
  sheetAction.destructive;
  searchField.hint;
  commandPalette.hint;
  slider.valueText;
  preview.activeIndex;
}

void moves(ApplianceColors colors) {
  const time = ApplianceTime(9, 30);
  time.copyWith(hour: 10);
  ApplianceThemeData.of(Brightness.dark, density: any);
  ApplianceTextTheme.of(colors);
  // 2.0.0: the tap floors are the theme's.
  ApplianceTheme.tapTargets;
}
