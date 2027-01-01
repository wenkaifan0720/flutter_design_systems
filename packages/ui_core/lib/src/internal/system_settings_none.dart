/// Where no setting can be read. Not exported.
library;

import '../system_settings.dart';

/// Whether the system has a setting for motion that Flutter doesn't pass on.
bool get tellsMotion => false;

/// The settings now.
RawSystemSettings readSettings() => const RawSystemSettings();

/// Calls [changed] when they change.
void watchSettings(void Function() changed) {}
