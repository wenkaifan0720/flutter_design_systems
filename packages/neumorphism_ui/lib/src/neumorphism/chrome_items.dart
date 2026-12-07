// What the chrome shows of the app: its name and its places. The host's scope carries them to every page and the
// chrome draws them; they stand in a file of their own so a copied chrome.dart and the host share one type.
import 'package:flutter/widgets.dart';

/// The name and optional mark displayed by application chrome.
class NeumorphicBrand {
  /// Creates a [NeumorphicBrand].
  const NeumorphicBrand({this.name, this.mark});

  /// An app-supplied brand mark; null uses the material's dimple motif.
  final Widget? mark;

  /// The app's name beside the mark; null shows the mark alone.
  final Widget? name;
}

/// A destination of a [NeumorphicAppShell]: its name and its icon, any widget (an `Icon`), drawn at the destination's size
/// and text colour.
///
/// ```dart
/// NeumorphicDestination(label: Text('Books'), icon: Icon(NeumorphicGlyphs.house))
/// ```
@immutable
class NeumorphicDestination {
  /// A destination named [label], showing [icon].
  const NeumorphicDestination({
    required this.label,
    required this.icon,
    this.selectedIcon,
    this.enabled = true,
  });

  /// Its name, and what a screen reader calls it.
  final Widget label;

  /// Its icon.
  final Widget icon;

  /// Its icon while it is the destination shown; null: [icon].
  final Widget? selectedIcon;

  /// Whether it can be chosen; one out of use is skipped by the arrows.
  final bool enabled;
}

/// A navigation destination shared by the bar and drawer.
class NeumorphicNavItem {
  /// Creates a [NeumorphicNavItem].
  const NeumorphicNavItem({
    required this.label,
    required this.icon,
    this.short,
    this.count,
    this.badge,
    this.badgeLabel,
    this.onPressed,
    this.key,
  });

  /// `label` on the sidebar and in the tab bar; [short] if the tab needs less.
  final Widget label;

  /// An abbreviated label for compact navigation.
  final Widget? short;

  /// The glyph displayed with the content.
  final Widget icon;

  /// A plain figure at the end of the sidebar's row.
  final Widget? count;

  /// Something waiting on you: a figure on the accent, on the sidebar's row and over the tab's glyph.
  final Widget? badge;

  /// Spoken description of a badge, such as "3 new".
  final String? badgeLabel;

  /// Called when the item is activated.
  final VoidCallback? onPressed;

  /// A key for the item's hit target, to find it in a test.
  final Key? key;
}
