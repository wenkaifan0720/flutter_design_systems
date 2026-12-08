// Each name retro_desktop_ui 0.5.0 renamed, used once; dart fix renames it (renames.dart.expect).
// Names 2.0.0 gave back to a field's Widget slots (label, hint, helper, error) stay as written: dart fix leaves
// them, and the analyzer asks for a Text where the words were a String.
import 'package:retro_desktop_ui/retro_desktop_parts.dart';

dynamic any;

void constructors() {
  RetroDesktopCheckRow(error: any, note: any);
  RetroDesktopPressable(error: any);
  RetroDesktopSearchField(error: any, hint: any, helper: any);
  RetroDesktopInputOtp(error: any, obscure: any, label: any, helper: any);
  RetroDesktopSelect(error: any, label: any, helper: any);
  RetroDesktopRadioGroup(error: any, label: any);
  RetroDesktopPasswordField(error: any, label: any, hint: any, helper: any);
  RetroDesktopInputGroup(error: any, label: any, hint: any, helper: any);
  RetroDesktopCombobox(error: any, label: any, hint: any, helper: any);
  RetroDesktopDatePicker(first: any, last: any);
  RetroDesktopPartHead(open: any, note: any);
  RetroDesktopTreeRow(open: any);
  RetroDesktopSwitchRow(note: any);
  RetroDesktopRadio(note: any);
  RetroDesktopListTableRow(note: any);
  RetroDesktopDisclosure(note: any);
  RetroDesktopSectionHeader(note: any);
  RetroDesktopFolder(note: any);
  RetroDesktopFile(note: any);
  RetroDesktopFigureHero(note: any);
  RetroDesktopReadingHead(note: any);
  RetroDesktopChoice(note: any);
  RetroDesktopNumberField(note: any, label: any);
  RetroDesktopScaffold(topBar: any, who: any);
  RetroDesktopChip(enabled: any);
  RetroDesktopChip.outlined(enabled: any);
  RetroDesktopTooltip(wait: any);
  RetroDesktopTextField(label: any, hint: any, helper: any, error: any);
  RetroDesktopTextArea(label: any, hint: any, helper: any, error: any);
  RetroDesktopFormField(label: any, error: any, help: any);
  // 5.0 renames the class alone: on RetroDesktopTextField, label and hint are 2.0.0's Widget slots. Code from before
  // 0.5.0 runs dart fix on 4.1.1 first, which gives it labelText and hintText.
  RetroDesktopInput(label: any, hint: any);
  RetroDesktopDateRangePicker(label: any);
  showRetroDesktopDatePicker(any, first: any, last: any);
  RetroDesktopShapes.of(any);
  showRetroDesktopSnackBar(any, any, bottom: any);
}

void fields(
  RetroDesktopCheckRow p0,
  RetroDesktopPressable p1,
  RetroDesktopSearchField p2,
  RetroDesktopInputOtp p3,
  RetroDesktopSelect<Object> p4,
  RetroDesktopRadioGroup<Object> p5,
  RetroDesktopPasswordField p6,
  RetroDesktopInputGroup p7,
  RetroDesktopCombobox<Object> p8,
  RetroDesktopDatePicker p9,
  RetroDesktopPartHead p10,
  RetroDesktopTreeRow p11,
  RetroDesktopSwitchRow p12,
  RetroDesktopRadio<Object> p13,
  RetroDesktopListTableRow p14,
  RetroDesktopDisclosure p15,
  RetroDesktopSectionHeader p16,
  RetroDesktopFolder p17,
  RetroDesktopFile p18,
  RetroDesktopFigureHero p19,
  RetroDesktopReadingHead p20,
  RetroDesktopChoice p21,
  RetroDesktopNumberField p22,
  RetroDesktopScaffold p23,
  RetroDesktopDeskPainter p25,
  RetroDesktopChip p26,
  RetroDesktopTooltip p27,
  RetroDesktopTextField p28,
  RetroDesktopTextArea p29,
  RetroDesktopFormField p30,
  RetroDesktopInput p31,
  RetroDesktopDateRangePicker p32,
  RetroDesktopThemeData p33,
) {
  p0.error;
  p0.note;
  p1.error;
  p2.error;
  p2.hint;
  p2.helper;
  p3.error;
  p3.obscure;
  p3.label;
  p3.helper;
  p4.error;
  p4.label;
  p4.helper;
  p5.error;
  p5.label;
  p6.error;
  p6.label;
  p6.hint;
  p6.helper;
  p7.error;
  p7.label;
  p7.hint;
  p7.helper;
  p8.error;
  p8.label;
  p8.hint;
  p8.helper;
  p9.first;
  p9.last;
  p10.open;
  p10.note;
  p11.open;
  p12.note;
  p13.note;
  p14.note;
  p15.note;
  p16.note;
  p17.note;
  p18.note;
  p19.note;
  p20.note;
  p21.note;
  p22.note;
  p22.label;
  p23.topBar;
  p23.who;
  p25.c;
  p26.enabled;
  p27.wait;
  p28.label;
  p28.hint;
  p28.helper;
  p28.error;
  p29.label;
  p29.hint;
  p29.helper;
  p29.error;
  p30.label;
  p30.error;
  p30.help;
  p31.label;
  p31.hint;
  p32.label;
  p33.type;
}
