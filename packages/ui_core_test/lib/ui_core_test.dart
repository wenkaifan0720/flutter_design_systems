/// Widget-test checks for Flutter UIs, of what is wrong in any design:
/// semantics roles (a checkbox that says it is a button), how a radio group
/// answers the keyboard, a field's semantics nodes and a text field's name, tap
/// targets, cursors, labels centred in their visible boxes, contrast (measured
/// on request), text clipped or a word broken across two lines, a shadow cut
/// off by a clip and content overflowing its box. The checks read Material,
/// Cupertino and hand-built widgets alike, and read ui_core's parts more
/// precisely: the minimum sizes a `RawTapTargetScope` declares, a
/// `RawInputDecorator`'s field, a `RawCapCenter`'s label. A test takes the
/// package as a dev dependency, beside flutter_test.
library;

export 'src/checks.dart';
