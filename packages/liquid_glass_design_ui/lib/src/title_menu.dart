import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'bar.dart' show GlassNavigationBar;
import 'built_in_words.dart';
import 'find_bar.dart' show PencilPainter;
import 'menu.dart';
import 'menu_item.dart';
import 'reach.dart';
import 'ring.dart';
import 'tones.dart';

/// Lets the title of a [GlassNavigationBar] be renamed where it stands, as a document's on iOS.
///
/// The title has a menu then, whose first row is Rename. That puts a field in the title's place with [name] in it, all of it marked. Return, the
/// keyboard's own key and a press beside the field keep what was typed; Escape leaves the name as it was, and so does an empty field.
@immutable
class GlassRename with Diagnosticable {
  /// Renames what is called [name] now.
  const GlassRename({required this.name, required this.onRenamed});

  /// What the field starts with: the title in words, as the bar's own title can be any widget.
  final String name;

  /// Called once with the new name as the field goes, but not where the name is the same or empty. Give the bar its new title here.
  final ValueChanged<String> onRenamed;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('name', name));
  }
}

/// The words of a title that has a menu, with the disc after them that says so. Not exported.
class TitleWords extends StatelessWidget {
  /// Puts the disc after [title].
  const TitleWords({super.key, required this.title, this.brightness});

  /// The title.
  final Widget title;

  /// Light or dark; the platform's when null.
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    // Measured on Apple's: 8 after the words, however long they are.
    spacing: 8,
    children: [
      // One cut short is as wide as what is left of it.
      Flexible(
        child: DefaultTextStyle.merge(
          textWidthBasis: TextWidthBasis.longestLine,
          child: title,
        ),
      ),
      TonesChange(
        brightness: brightness,
        builder: (context, dark, strong) => CustomPaint(
          size: const Size.square(_DiscPainter.across),
          painter: _DiscPainter(
            _disc.at(dark, strong),
            _arrow.at(dark, strong),
          ),
        ),
      ),
    ],
  );

  // Apple's secondary fill and its secondary label: 222, 222, 227 with an arrow of 126, 126, 131 on a page of 242, 242, 247.
  static const _disc = Tones(
    Color(0x29787880),
    Color(0x52787880),
    Color(0x3D787880),
    Color(0x66787880),
  );
  static const _arrow = Tones(
    Color(0x993C3C43),
    Color(0x99EBEBF5),
    Color(0xCC3C3C43),
    Color(0xB3EBEBF5),
  );
}

// Measured on Apple's: a disc 17.33 across, on it an arrow down of two strokes 1.75 wide at 45 degrees, 7.33 across between their ends.
class _DiscPainter extends CustomPainter {
  const _DiscPainter(this.disc, this.arrow);

  static const across = 17.33;

  final Color disc, arrow;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero), foot = c + const Offset(0, 2.17);
    canvas
      ..drawCircle(c, size.shortestSide / 2, Paint()..color = disc)
      ..drawPath(
        Path()
          ..moveTo(foot.dx - 3.67, foot.dy - 3.67)
          ..lineTo(foot.dx, foot.dy)
          ..lineTo(foot.dx + 3.67, foot.dy - 3.67),
        Paint()
          ..color = arrow
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.75
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
  }

  @override
  bool shouldRepaint(_DiscPainter old) =>
      old.disc != disc || old.arrow != arrow;
}

/// The menu a bar's title opens: Rename first, then the app's own rows. Not exported.
class TitleMenu extends StatelessWidget {
  /// Opens it out of [child], the title.
  const TitleMenu({
    super.key,
    required this.items,
    this.onRename,
    this.renaming = false,
    this.brightness,
    required this.child,
  });

  /// The app's rows.
  final List<GlassMenuItem> items;

  /// Called for Rename; without it there is no such row.
  final VoidCallback? onRename;

  /// Whether the field is in the title's place.
  final bool renaming;

  /// Light or dark; the platform's when null.
  final Brightness? brightness;

  /// The title.
  final Widget child;

  @override
  Widget build(BuildContext context) => Reach(
    child: GlassMenu.internal(
      glass: false,
      melts: renaming,
      // Ours: a point between the words' line and the ring.
      ringRoom: Ring.within + 1,
      brightness: brightness,
      items: [
        if (onRename case final rename?) ...[
          GlassMenuItem(
            label: BuiltInWords.of(context).rename,
            icon: Builder(
              builder: (context) => CustomPaint(
                size: const Size.square(14),
                painter: PencilPainter(
                  Paint()..color = IconTheme.of(context).color!,
                ),
              ),
            ),
            onPressed: rename,
          ),
          if (items.isNotEmpty) const GlassMenuItem.divider(),
        ],
        ...items,
      ],
      child: child,
    ),
  );
}
