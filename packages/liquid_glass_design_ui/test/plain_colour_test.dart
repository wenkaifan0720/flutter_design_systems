import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/src/plain_colour.dart';

// The plain names a screen reader says for a colour, over the system's own, a few that everybody has a word for and those at the bounds between two.
void main() {
  test('a colour is called what one would call it', () {
    for (final (code, name) in const [
      (0xFFFFFFFF, PlainColour.white),
      (0xFFF2F2F7, PlainColour.lightGrey),
      (0xFF8E8E93, PlainColour.grey),
      (0xFF3C3C43, PlainColour.darkGrey),
      (0xFF000000, PlainColour.black),
      (0xFFFF383C, PlainColour.red),
      (0xFF800000, PlainColour.darkRed),
      (0xFFFF2D55, PlainColour.pink),
      (0xFFFFC0CB, PlainColour.pink),
      (0xFFFF8D28, PlainColour.orange),
      (0xFFAC7F5E, PlainColour.brown),
      (0xFFF5F5DC, PlainColour.beige),
      (0xFFFFCC00, PlainColour.yellow),
      (0xFF98FF98, PlainColour.lightGreen),
      (0xFF34C759, PlainColour.green),
      (0xFF556B2F, PlainColour.darkGreen),
      (0xFF808000, PlainColour.darkGreen),
      (0xFF00C8B3, PlainColour.turquoise),
      (0xFF87CEEB, PlainColour.lightBlue),
      (0xFF0088FF, PlainColour.blue),
      (0xFF007AFF, PlainColour.blue),
      (0xFF000080, PlainColour.darkBlue),
      (0xFFE6E6FA, PlainColour.lightPurple),
      (0xFFCB30E0, PlainColour.purple),
      (0xFF6155F5, PlainColour.purple),
      (0xFF4B0082, PlainColour.darkPurple),
    ]) {
      expect(PlainColour.of(Color(code)), name, reason: code.toRadixString(16));
    }
  });

  test('its opacity changes nothing', () {
    expect(PlainColour.of(const Color(0x1034C759)), PlainColour.green);
  });
}
