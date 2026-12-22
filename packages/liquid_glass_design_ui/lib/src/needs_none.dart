import 'needs.dart';

/// What the system's settings ask for.
Needs readNeeds() => const Needs();

/// Calls [changed] when they change.
void watchNeeds(void Function() changed) {}
