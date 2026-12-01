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
  ExpressivePreview(child: d, light: d, dark: d);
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
  ExpressivePreview a4,
  ExpressivePreview a5,
  ExpressiveFormField a6,
  ExpressiveFormField a7,
  ExpressiveFormField a8,
  ExpressiveFileUpload a9,
  ExpressiveFileUpload a10,
  ExpressiveMultiSelect<Object> a11,
  ExpressiveSelect<Object> a12,
  ExpressiveCombobox<Object> a13,
  ExpressivePasswordField a14,
  ExpressiveNumberField a15,
  ExpressiveInputOtp a16,
  ExpressivePageDots a17,
  ExpressivePageDots a18,
  ExpressivePagination a19,
  ExpressiveSwipeAction a20,
  ExpressiveMenuItem a21,
  ExpressiveMenuBarEntry a22,
  ExpressiveDialogAction a23,
) {
  a0.light;
  a1.dark;
  a2.highContrastLight;
  a3.highContrastDark;
  a4.light;
  a5.dark;
  a6.label;
  a7.help;
  a8.error;
  a9.label;
  a10.supportingText;
  a11.label;
  a12.label;
  a13.label;
  a14.label;
  a15.label;
  a16.obscure;
  a17.count;
  a18.selectedIndex;
  a19.count;
  a20.destructive;
  a21.destructive;
  a22.destructive;
  a23.destructive;
}
