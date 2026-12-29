// High contrast: for people with low vision, Fluent's own high-contrast theme (MIT). White words and white lines on black,
// one bright blue for what is under the pointer or chosen, links in yellow, what is off in green; no shadow and no
// see-through panel. It is black in light mode too: who needs it needs it in every light.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

/// High contrast, the same in both brightnesses.
Fluent2ThemeData highContrastTheme([Brightness? _]) =>
    Fluent2ThemeData.lapis(Brightness.dark).highContrast;
