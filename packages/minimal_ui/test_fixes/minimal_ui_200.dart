// Each name 2.0.0 renamed, used once; dart fix renames it
// (minimal_ui_200.dart.expect).
import 'package:minimal_ui/minimal_ui.dart';

Object ranges() => MinimalThemeData.shapeLimits;

const MinimalStyle box = MinimalStyle();

Widget field() => const MinimalTextField(fieldStyle: box);

Object? fieldBox(MinimalTextField field) => field.fieldStyle;

Widget area() => const MinimalTextArea(fieldStyle: box);

Object? areaBox(MinimalTextArea area) => area.fieldStyle;

Widget password() => const MinimalPasswordField(fieldStyle: box);

Object? passwordBox(MinimalPasswordField field) => field.fieldStyle;

Widget combobox() => const MinimalCombobox<String>(fieldStyle: box);

Object? comboboxBox(MinimalCombobox<String> box) => box.fieldStyle;

Widget multiSelect() =>
    const MinimalMultiSelect<String>(values: [], fieldStyle: box);

Object? multiSelectBox(MinimalMultiSelect<String> select) => select.fieldStyle;

MinimalDataColumn<String> column() => MinimalDataColumn<String>(
  'Name',
  value: (row) => row,
  cell: (context, row) => Text(row),
);

Object? cellOf(MinimalDataColumn<String> column) => column.cell;
