// The board the presets, options and rebrand goldens draw: a heading over
// a ruled list with a chosen row, a card, chips, tabs, a segmented button,
// checks, radios and a switch, a field, buttons and a navigation bar, each
// chosen state beside unchosen neighbours; and the controls alone as a
// strip, which the presets sheet sets side by side.
import 'package:minimal_ui/minimal_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void _noop(Object? _) {}

const _gap = SizedBox(height: 16);

/// The board, on the theme's ground, 390 wide.
Widget partsBoard() => Builder(
  builder: (context) {
    final t = context.minimalTheme;
    return ColoredBox(
      color: t.background,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('This week', style: t.text.h1),
            Text('Three habits kept of five', style: t.text.caption),
            _gap,
            MinimalListSection(
              inset: true,
              children: [
                for (final (i, (glyph, word)) in [
                  (LucideIcons.inbox, 'Inbox'),
                  (LucideIcons.calendar, 'Today'),
                  (LucideIcons.clock, 'Later'),
                ].indexed)
                  MinimalListTile(
                    icon: Icon(glyph),
                    title: Text(word),
                    selected: i == 1,
                    onTap: () {},
                  ),
              ],
            ),
            _gap,
            MinimalCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Morning run', style: t.text.h3),
                  Text('12-day streak, best 21', style: t.text.body),
                ],
              ),
            ),
            _gap,
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (i, word) in const ['Open', 'Mine', 'Done'].indexed)
                  MinimalChip(Text(word), selected: i == 1, onPressed: () {}),
              ],
            ),
            _gap,
            const MinimalTabBar(
              tabs: [Text('Day'), Text('Week'), Text('Month')],
              selectedIndex: 1,
              onChanged: _noop,
            ),
            _gap,
            const MinimalSegmentedButton<int>(
              segments: [
                MinimalButtonSegment(0, Text('List')),
                MinimalButtonSegment(1, Text('Board')),
                MinimalButtonSegment(2, Text('Calendar')),
              ],
              value: 1,
              onChanged: _noop,
            ),
            _gap,
            const _Choices(),
            _gap,
            const MinimalTextField(labelText: 'Name', hintText: 'Morning run'),
            _gap,
            const _Buttons(),
            _gap,
            const MinimalNavigationBar(
              items: [
                MinimalNavItem(Icon(LucideIcons.calendarCheck), 'Today'),
                MinimalNavItem(Icon(LucideIcons.listChecks), 'Habits'),
                MinimalNavItem(Icon(LucideIcons.settings), 'Settings'),
              ],
              selectedIndex: 1,
              onDestinationSelected: _noop,
            ),
          ],
        ),
      ),
    );
  },
);

/// The board's shot size, in logical pixels.
const Size partsBoardSize = Size(390, 860);

/// The controls under a heading and a short ruled list, on the theme's
/// ground, 390 wide: chips, a segmented button, checks, radios and a switch,
/// a field and buttons.
Widget partsStrip() => Builder(
  builder: (context) {
    final t = context.minimalTheme;
    return ColoredBox(
      color: t.background,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('This week', style: t.text.h1),
            Text('Three habits kept of five', style: t.text.caption),
            _gap,
            MinimalListSection(
              inset: true,
              children: [
                for (final (i, (glyph, word)) in [
                  (LucideIcons.calendar, 'Today'),
                  (LucideIcons.clock, 'Later'),
                ].indexed)
                  MinimalListTile(
                    icon: Icon(glyph),
                    title: Text(word),
                    selected: i == 0,
                    onTap: () {},
                  ),
              ],
            ),
            _gap,
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (i, word) in const ['Open', 'Mine', 'Done'].indexed)
                  MinimalChip(Text(word), selected: i == 1, onPressed: () {}),
              ],
            ),
            _gap,
            const MinimalSegmentedButton<int>(
              segments: [
                MinimalButtonSegment(0, Text('List')),
                MinimalButtonSegment(1, Text('Board')),
                MinimalButtonSegment(2, Text('Calendar')),
              ],
              value: 1,
              onChanged: _noop,
            ),
            _gap,
            const _Choices(),
            _gap,
            const MinimalTextField(labelText: 'Name', hintText: 'Morning run'),
            _gap,
            const _Buttons(),
          ],
        ),
      ),
    );
  },
);

/// The strip's shot size, in logical pixels.
const Size partsStripSize = Size(390, 600);

class _Choices extends StatelessWidget {
  const _Choices();

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const MinimalCheckbox(value: true, onChanged: _noop),
      const SizedBox(width: 12),
      const MinimalCheckbox(value: false, onChanged: _noop),
      const SizedBox(width: 12),
      MinimalRadio(selected: true, semanticLabel: 'On', onPressed: () {}),
      const SizedBox(width: 12),
      MinimalRadio(selected: false, semanticLabel: 'Off', onPressed: () {}),
      const SizedBox(width: 12),
      const MinimalSwitch(value: true, onChanged: _noop),
    ],
  );
}

class _Buttons extends StatelessWidget {
  const _Buttons();

  @override
  Widget build(BuildContext context) => Row(
    children: [
      MinimalButton(onPressed: () {}, child: const Text('Save')),
      const SizedBox(width: 12),
      MinimalButton(
        variant: MinimalButtonVariant.secondary,
        onPressed: () {},
        child: const Text('Cancel'),
      ),
      const SizedBox(width: 12),
      MinimalIconButton(
        const Icon(LucideIcons.share2),
        semanticLabel: 'Share',
        onPressed: () {},
      ),
    ],
  );
}
