// Two phones side by side: one screen previewed as an Android phone shows it
// by day and as an iPhone by night. Each PreviewFrame scopes its platform and
// brightness to itself (the screen reads them with PreviewFrame.maybeOf and
// MediaQuery), and lays the screen out at its platform's PreviewDevice size.
// Under each screen, a bar drawn from the shell's data (NavTab, ShellAction):
// the selected tab stands on media, so its page publishes ChromeGround.media
// and the bar turns dark with it.
import 'package:flutter/widgets.dart';
import 'package:ui_core_host/ui_core_host.dart';

void main() => runApp(const HostExampleApp());

const Color _accent = Color(0xFF0969DA);

/// The app's tabs: a surface page and a media page.
const List<NavTab> tabs = [
  NavTab(icon: IconData(0x2302), label: 'Today', location: '/today'),
  NavTab(
    icon: IconData(0x25B6),
    label: 'Reels',
    location: '/reels',
    ground: ChromeGround.media,
  ),
];

/// A bare [WidgetsApp] showing the screen in two preview frames.
class HostExampleApp extends StatelessWidget {
  /// The example app.
  const HostExampleApp({super.key});

  @override
  Widget build(BuildContext context) => WidgetsApp(
    color: _accent,
    title: 'ui_core_host example',
    pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
        PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
    home: const ColoredBox(
      color: Color(0xFFE6E8EB),
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Row(
          children: [
            Expanded(child: PreviewFrame(device: true, child: ShellScreen())),
            SizedBox(width: 24),
            Expanded(
              child: PreviewFrame(
                platform: PreviewPlatform.ios,
                brightness: Brightness.dark,
                device: true,
                child: ShellScreen(),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// A page and the bar under it, drawn from [tabs] and a [ShellAction].
class ShellScreen extends StatefulWidget {
  /// The screen.
  const ShellScreen({super.key});

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int _selected = 0;
  int _added = 0;

  late final ShellAction _add = ShellAction(
    icon: const IconData(0x002B),
    label: 'New',
    accent: true,
    onPressed: (context) => setState(() => _added++),
  );

  @override
  Widget build(BuildContext context) {
    final tab = tabs[_selected];
    final frame = PreviewFrame.maybeOf(context);
    final dark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    final media = tab.ground == ChromeGround.media;
    final paper = media
        ? const Color(0xFF000000)
        : dark
        ? const Color(0xFF16181C)
        : const Color(0xFFFFFFFF);
    final ink = media || dark
        ? const Color(0xFFF0F2F5)
        : const Color(0xFF1F2328);
    return ColoredBox(
      color: paper,
      child: DefaultTextStyle(
        style: TextStyle(fontSize: 16, color: ink),
        child: Column(
          children: [
            Expanded(
              // The page publishes the ground it stands on; the bar reads it.
              child: ChromeGroundScope(
                ground: tab.ground,
                child: Center(
                  child: Text(
                    '${tab.label} on ${frame?.platform.name ?? 'this device'}'
                    '${_added == 0 ? '' : ', $_added new'}',
                  ),
                ),
              ),
            ),
            _Bar(
              tabs: tabs,
              selected: _selected,
              action: _add,
              onSelect: (index) => setState(() => _selected = index),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.tabs,
    required this.selected,
    required this.action,
    required this.onSelect,
  });

  final List<NavTab> tabs;
  final int selected;
  final ShellAction action;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    // The selected tab's ground paints the bar: on media, an opaque dark bar.
    final media = tabs[selected].ground == ChromeGround.media;
    final dark =
        media || MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    return ColoredBox(
      color: dark ? const Color(0xFF24292F) : const Color(0xFFF6F8FA),
      child: SizedBox(
        height: 64,
        child: Row(
          children: [
            for (final (index, tab) in tabs.indexed)
              Expanded(
                child: GestureDetector(
                  key: tab.key,
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onSelect(index),
                  child: Semantics(
                    button: true,
                    selected: index == selected,
                    child: Center(
                      child: Text(
                        tab.label,
                        style: TextStyle(
                          color: index == selected
                              ? _accent
                              : dark
                              ? const Color(0xFFC9D1D9)
                              : const Color(0xFF57606A),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            GestureDetector(
              key: action.key,
              onTap: () => action.onPressed(context),
              child: Semantics(
                button: true,
                label: action.label,
                child: Container(
                  width: 48,
                  height: 48,
                  margin: const EdgeInsetsDirectional.only(end: 8),
                  decoration: const BoxDecoration(
                    color: _accent,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    '+',
                    style: TextStyle(fontSize: 24, color: Color(0xFFFFFFFF)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
