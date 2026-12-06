// Each name material_expressive_ui 0.5.0 renamed, used once; dart fix renames it (material_expressive_ui.dart.expect).
import 'package:material_expressive_ui/material_expressive_parts.dart';

dynamic d;

void constructors() {
  ExpressiveHost(
    child: d,
    light: d,
    dark: d,
    highContrastLight: d,
    highContrastDark: d,
  );
  ExpressiveFormField(child: d, label: d, help: d, error: d);
  ExpressiveFileUpload(label: d, onBrowse: d, supportingText: d);
  ExpressiveMultiSelect<Object>(options: d, values: d, onChanged: d, label: d);
  ExpressiveSelect<Object>(options: d, value: d, onChanged: d, label: d);
  ExpressiveCombobox<Object>(options: d, label: d);
  ExpressivePasswordField(label: d);
  ExpressiveNumberField(value: d, onChanged: d, label: d);
  ExpressiveInputOtp(obscure: d);
  ExpressivePageDots(count: d, selectedIndex: d);
  ExpressivePagination(page: d, count: d, onChanged: d);
  ExpressiveSwipeAction(label: d, icon: d, onPressed: d, destructive: d);
  ExpressiveMenuItem(d, destructive: d);
  ExpressiveMenuBarEntry(d, destructive: d);
  ExpressiveDialogAction(d, destructive: d);
}

void fields(
  ExpressiveHost a0,
  ExpressiveHost a1,
  ExpressiveHost a2,
  ExpressiveHost a3,
  ExpressiveFormField a4,
  ExpressiveFormField a5,
  ExpressiveFormField a6,
  ExpressiveFileUpload a7,
  ExpressiveFileUpload a8,
  ExpressiveMultiSelect<Object> a9,
  ExpressiveSelect<Object> a10,
  ExpressiveCombobox<Object> a11,
  ExpressivePasswordField a12,
  ExpressiveNumberField a13,
  ExpressiveInputOtp a14,
  ExpressivePageDots a15,
  ExpressivePageDots a16,
  ExpressivePagination a17,
  ExpressiveSwipeAction a18,
  ExpressiveMenuItem a19,
  ExpressiveMenuBarEntry a20,
  ExpressiveDialogAction a21,
) {
  a0.light;
  a1.dark;
  a2.highContrastLight;
  a3.highContrastDark;
  a4.label;
  a5.help;
  a6.error;
  a7.label;
  a8.supportingText;
  a9.label;
  a10.label;
  a11.label;
  a12.label;
  a13.label;
  a14.obscure;
  a15.count;
  a16.selectedIndex;
  a17.count;
  a18.destructive;
  a19.destructive;
  a20.destructive;
  a21.destructive;
}
