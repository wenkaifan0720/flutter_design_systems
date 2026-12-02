// Before `dart fix --apply`: 0.10.0's names (see lib/fix_data.yaml).
import 'package:neumorphism_ui/neumorphism_ui.dart';

NeumorphicThemeData branded(NeumorphicThemeData theme) => theme.copyWith(
  buttonTheme: const NeumorphicStyle(fixedSize: Size.fromHeight(48)),
  textFieldTheme: theme.textFieldTheme,
  switchTheme: theme.switchTheme,
);

NeumorphicStyle? buttonsOf(NeumorphicThemeData theme) => theme.buttonTheme;

final bands = NeumorphicThemeData.shapeLimits;

RawStyleOf? lookOf(NeumorphicStyleOf? look) => look;
