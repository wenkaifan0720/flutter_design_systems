// Each name 1.0.0 renamed, used once; dart fix renames it (keycap_ui_100.dart.expect).
import 'package:keycap_ui/keycap_ui.dart';

Widget code() => const KeycapOtpField(isError: true);

bool wrong(KeycapOtpField field) => field.isError;

Widget range(ValueChanged<RawRangeValues> onChanged) => KeycapRangeSlider(
  values: const RawRangeValues(2, 8),
  onChanged: onChanged,
  semanticFormatterCallback: (value) => '$value',
);

String Function(double)? spoken(KeycapRangeSlider slider) =>
    slider.semanticFormatterCallback;
