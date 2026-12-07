// The places an app's shell offers and the act beside them: what the shell draws, and what every page under it reads.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// A place in the app: a menu in the menu bar, a button in the phone's strip.
class RetroDesktopNavItem {
  /// Creates a [RetroDesktopNavItem].
  const RetroDesktopNavItem({
    required this.label,
    required this.short,
    required this.icon,
    this.onPressed,
    this.key,
    this.badgeLabel,
  });

  /// The name in the menu bar.
  final String label;

  /// The shorter name under the icon in the strip.
  final String short;

  /// An optional count or status announced with the action.
  final String? badgeLabel;

  /// The glyph shown with the content.
  final Widget icon;

  /// {@macro retro_desktop.onPressed}
  final VoidCallback? onPressed;

  /// A key on its hit target, for a test to find and press it.
  final Key? key;
}

/// The app's own act beside its places: a square in the middle of the phone's strip, a glyph at the menu bar's end on a
/// desk.
class RetroDesktopAppAction with Diagnosticable {
  /// An act wearing [icon], called [label].
  const RetroDesktopAppAction({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.accent = false,
    this.key,
  });

  /// Its glyph.
  final Widget icon;

  /// Its name, to a screen reader and in its tooltip.
  final String label;

  /// Called when it is pressed.
  final VoidCallback onPressed;

  /// Whether its glyph wears the highlight (the app's standing invitation).
  final bool accent;

  /// The key on its button.
  final Key? key;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('icon', icon))
      ..add(StringProperty('label', label))
      ..add(FlagProperty('accent', value: accent, ifTrue: 'accent'));
  }
}

/// A small fact at the menu bar's end: synced, an hour. On a phone an item with an icon shows only the icon.
/// [highlighted] gives the icon the highlight.
///
/// ```dart
/// RetroDesktopUtility('Synced 09:18', icon: Icon(RetroDesktopGlyphs.cloudCheck), highlighted: true)
/// ```
class RetroDesktopUtility {
  /// Creates a [RetroDesktopUtility].
  const RetroDesktopUtility(this.text, {this.icon, this.highlighted = false});

  /// The text displayed by this part.
  final String text;

  /// Its glyph, usually an `Icon`, at 15 in the menu bar's text colour (or the highlight's).
  final Widget? icon;

  /// Whether this item receives the active highlight.
  final bool highlighted;
}
