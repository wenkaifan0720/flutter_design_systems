// One everyday screen, the presets sheet's: a small budgeting app's home, as
// a phone shows it (the tab bar at the foot) and as a desk does (the sidebar,
// two columns). Its chosen range, tab, chip and account sit beside their
// neighbours. Built from the look's public API only.
import 'package:frosted_ui/frosted_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// The home screen in whatever theme the app above gives.
class FrostedShowcase extends StatelessWidget {
  /// The screen.
  const FrostedShowcase({super.key});

  static const List<FrostedNavItem> _places = [
    FrostedNavItem(Icon(LucideIcons.house), Text('Home')),
    FrostedNavItem(Icon(LucideIcons.chartPie), Text('Spending')),
    FrostedNavItem(Icon(LucideIcons.target), Text('Goals')),
    FrostedNavItem(Icon(LucideIcons.settings), Text('Settings')),
  ];

  @override
  Widget build(BuildContext context) => FrostedAppShell(
    destinations: _places,
    branches: [
      (context) => const _Home(),
      for (final _ in _places.skip(1))
        (context) => const FrostedScaffold(body: SizedBox.shrink()),
    ],
  );
}

class _Home extends StatelessWidget {
  const _Home();

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final wide = MediaQuery.sizeOf(context).width >= 900;
    void none(Object? _) {}
    final summary = FrostedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          const FrostedFigure(
            2481.30,
            caption: Text('Left to spend in November'),
          ),
          FrostedSegmentedButton<int>(
            label: 'Range',
            segments: const [
              FrostedButtonSegment(0, Text('Week')),
              FrostedButtonSegment(1, Text('Month')),
              FrostedButtonSegment(2, Text('Year')),
            ],
            value: 1,
            onChanged: none,
          ),
          Row(
            spacing: 8,
            children: [
              FrostedButton(
                icon: const Icon(LucideIcons.plus),
                onPressed: () {},
                child: const Text('Add'),
              ),
              FrostedButton.glass(
                onPressed: () {},
                child: const Text('Transfer'),
              ),
            ],
          ),
        ],
      ),
    );
    final filters = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        FrostedTabBar(
          tabs: const [Text('Spending'), Text('Income'), Text('Bills')],
          selectedIndex: 1,
          onChanged: none,
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (i, word) in const ['All', 'Food', 'Travel'].indexed)
              FrostedChip(Text(word), selected: i == 1, onPressed: () {}),
          ],
        ),
      ],
    );
    final accounts = FrostedListSection(
      title: const Text('Accounts'),
      rows: [
        for (final (i, (name, meta, icon, amount)) in const [
          ('Everyday', 'Checking', LucideIcons.wallet, r'$1,204.18'),
          ('Savings', 'Earns 3.1%', LucideIcons.piggyBank, r'$8,930.00'),
          ('Travel fund', 'Goal: Lisbon', LucideIcons.plane, r'$612.40'),
        ].indexed)
          FrostedListTile(
            leading: Icon(icon),
            title: Text(name),
            meta: Text(meta),
            trailing: Text(amount, style: t.textTheme.bodyLarge),
            selected: i == 1,
            onPressed: () {},
          ),
      ],
    );
    final budget = FrostedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          FrostedTextField(
            labelText: 'Monthly budget',
            hintText: r'$3,000',
            onChanged: none,
          ),
          Row(
            children: [
              Expanded(
                child: Text('Round up purchases', style: t.textTheme.bodyLarge),
              ),
              FrostedSwitch(
                value: true,
                onChanged: none,
                semanticLabel: 'Round up purchases',
              ),
            ],
          ),
          FrostedSlider(value: 0.6, onChanged: none, semanticLabel: 'Saved'),
        ],
      ),
    );
    return FrostedScaffold(
      topBar: const FrostedAppBar(title: Text('Today')),
      maxWidth: 1120,
      body: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 24,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 24,
                    children: [summary, filters],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 24,
                    children: [accounts, budget],
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 20,
              children: [summary, filters, accounts, budget],
            ),
    );
  }
}
