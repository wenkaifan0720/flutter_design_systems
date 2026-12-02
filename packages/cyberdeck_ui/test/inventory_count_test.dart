// The inventory, the gallery's list of the parts the looks share, answered
// by Cyberdeck: every row present but the floating action button, absent on
// purpose. It lives in the parts library.
import 'package:cyberdeck_ui/cyberdeck_parts.dart' show cyberdeckInventory;
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('inventory covers 88 present rows and 1 deliberately absent FAB', () {
    expect(() => cyberdeckInventory.verify(), returnsNormally);
    expect(cyberdeckInventory.entries.where((e) => e.isPresent).length, 88);
    expect(cyberdeckInventory.entries.where((e) => !e.isPresent).length, 1);
  });
}
