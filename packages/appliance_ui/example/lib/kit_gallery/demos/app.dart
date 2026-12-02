import 'package:appliance_ui/appliance_ui.dart';
import 'package:appliance_ui/appliance_host.dart';

import '../kit.dart';

/// The app frame: the host, the screen, the page change.
Widget kitAppDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'App frame',
  sections: const [_Frame(), _Framed(), _Pages()],
);

class _Frame extends StatelessWidget {
  const _Frame();

  @override
  Widget build(BuildContext context) {
    final t = context.applianceTheme.textTheme;
    return KitSection(
      title: 'Host and screen',
      note: 'ApplianceHost once over the navigator; ApplianceScreen per page.',
      children: [
        Text(
          'A pushed page slides home along its track from the end side and '
          'seats at its detent; the page beneath slides back and dims.',
          style: t.body,
        ),
        ApplianceButton(
          onPressed: () => Navigator.of(context).push(
            AppliancePageRoute<void>(
              builder: (context) => ApplianceScreen(
                topBar: ApplianceAppBar(
                  title: const Text('Pushed'),
                  onBack: () => Navigator.of(context).pop(),
                ),
                body: AppliancePanel(
                  child: Text('A page on the housing.', style: t.body),
                ),
              ),
            ),
          ),
          child: const Text('Push a page'),
        ),
      ],
    );
  }
}

/// A page as the app frames it, without the router.
class _Framed extends StatelessWidget {
  const _Framed();

  @override
  Widget build(BuildContext context) {
    final night = context.applianceTheme.colors.brightness == Brightness.dark;
    return KitSection(
      title: 'A page in its frame',
      note: 'AppliancePreview: the places and the act round a place\'s page.',
      children: [
        Center(
          child: SizedBox(
            width: 360,
            height: 520,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(
                ApplianceTheme.of(context).radiusPanel,
              ),
              child: AppliancePreview(
                brightness: night ? Brightness.dark : Brightness.light,
                tabs: const [
                  ApplianceTab(LucideIcons.house, Text('Home')),
                  ApplianceTab(LucideIcons.store, Text('Shop')),
                  ApplianceTab(LucideIcons.package, Text('Orders')),
                ],
                action: ApplianceShellAction(
                  icon: const Icon(LucideIcons.plus),
                  label: const Text('New list'),
                  accent: true,
                  onPressed: (_) {},
                ),
                child: ApplianceScreen(
                  topBar: const ApplianceAppBar(title: Text('Home')),
                  body: AppliancePanel(
                    child: Text(
                      'A place with the key strip under it.',
                      style: context.applianceTheme.textTheme.body,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The router's pages in a small stack: a place, the page pushed off it and a
/// sheet raised over it, each closed by its bar's way out.
class _Pages extends StatefulWidget {
  const _Pages();

  @override
  State<_Pages> createState() => _PagesState();
}

class _PagesState extends State<_Pages> {
  String? _open;

  Widget _page(String title, List<Widget> children) => Builder(
    builder: (context) => ApplianceScreen(
      topBar: ApplianceAppBar(
        title: Text(title),
        leading: ApplianceAppBar.autoLeading(context),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => KitSection(
    title: "The router's pages",
    note:
        'AppliancePage slides a page home along its track; '
        'ApplianceSheetPage raises a sheet. Each bar finds its own way out.',
    children: [
      Center(
        child: SizedBox(
          width: 360,
          height: 420,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(
              ApplianceTheme.of(context).radiusPanel,
            ),
            // A router inside the page stands in a semantics container of its
            // own: its first page's modal barrier would otherwise hide from a
            // screen reader everything the gallery painted before it.
            child: Semantics(
              container: true,
              child: Navigator(
                pages: [
                  AppliancePage<void>(
                    key: const ValueKey<String>('orders'),
                    child: _page('Orders', [
                      ApplianceListGroup(
                        children: [
                          ApplianceListTile(
                            title: const Text('Order 2041'),
                            subtitle: const Text('On its way'),
                            showChevron: true,
                            onTap: () => setState(() => _open = 'order'),
                          ),
                        ],
                      ),
                      const SizedBox(height: ApplianceSpacing.large),
                      ApplianceButton(
                        onPressed: () => setState(() => _open = 'filter'),
                        child: const Text('Filter'),
                      ),
                    ]),
                  ),
                  if (_open == 'order')
                    AppliancePage<void>(
                      key: const ValueKey<String>('order'),
                      child: _page('Order 2041', const [
                        AppliancePanel(child: Text('Arrives Tuesday')),
                      ]),
                    ),
                  if (_open == 'filter')
                    ApplianceSheetPage<void>(
                      key: const ValueKey<String>('filter'),
                      size: ApplianceSheetSize.drawer,
                      child: _page('Filter', const [
                        ApplianceListGroup(
                          children: [
                            ApplianceListTile(title: Text('Kitchen')),
                            ApplianceListTile(title: Text('Laundry')),
                          ],
                        ),
                      ]),
                    ),
                ],
                onDidRemovePage: (_) {
                  if (mounted && _open != null) setState(() => _open = null);
                },
              ),
            ),
          ),
        ),
      ),
    ],
  );
}
