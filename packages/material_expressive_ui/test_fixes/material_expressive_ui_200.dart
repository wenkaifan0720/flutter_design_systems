// Each name 2.0.0 renamed, used once; dart fix renames it
// (material_expressive_ui_200.dart.expect).
import 'package:material_expressive_ui/material_expressive_ui.dart';

Object ranges() => ExpressiveThemeData.shapeLimits;

double damping(ExpressiveSpringToken spring) => spring.dampingRatio;

ExpressiveStateLayers layers(ExpressiveThemeData theme) => theme.states;
