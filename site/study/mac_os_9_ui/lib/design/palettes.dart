import 'package:mac_os_9_ui/mac_os_9_ui.dart';

/// The accents beside Mac OS 9's own violet: each is made from one colour of the 216
/// that a screen of that time could be sure of.
final List<(String, String, MacOs9Accent)> macOs9Accents = [
  ('violet', 'Violet', MacOs9Accent.violet),
  ('teal', 'Teal', MacOs9Accent.from(const Color(0xFF66CCCC))),
  ('sage', 'Sage', MacOs9Accent.from(const Color(0xFF99CC99))),
  ('apricot', 'Apricot', MacOs9Accent.from(const Color(0xFFFFCC66))),
  ('rose', 'Rose', MacOs9Accent.from(const Color(0xFFFF99CC))),
  ('slate', 'Slate', MacOs9Accent.from(const Color(0xFF99AACC))),
];
