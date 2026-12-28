# Pull to refresh

Pull to refresh loads a list again when people pull it down from the top.

**Use it** on a phone, for a list that changes while people are away.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button.md) on a desktop, where nobody pulls a page.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/pull-to-refresh/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/pull-to-refresh/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/pull-to-refresh/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/pull-to-refresh/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/pull-to-refresh/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/pull-to-refresh/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/pull-to-refresh/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/pull-to-refresh/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/pull-to-refresh/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/pull-to-refresh/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/pull-to-refresh/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/pull-to-refresh/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/pull-to-refresh/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/pull-to-refresh/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/pull-to-refresh/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/pull-to-refresh/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/pull-to-refresh/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/pull-to-refresh/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/pull-to-refresh/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/pull-to-refresh/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/pull-to-refresh/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/pull-to-refresh/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/pull-to-refresh/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/pull-to-refresh/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/pull-to-refresh/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/pull-to-refresh/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/pull-to-refresh/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/pull-to-refresh/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/pull-to-refresh/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/pull-to-refresh/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/pull-to-refresh/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/pull-to-refresh/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/pull-to-refresh/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/pull-to-refresh/cupertino.md).

## Update the board

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class UpdateBoard extends StatefulWidget {
  const UpdateBoard({super.key});
  @override
  State<UpdateBoard> createState() => _UpdateBoardState();
}

class _UpdateBoardState extends State<UpdateBoard> {
  int issue = 1;
  bool loading = false;

  Future<void> refresh() async {
    if (loading) return;
    setState(() => loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;
    setState(() {
      issue++;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 120,
          child: AntRefreshIndicator(
            onRefresh: refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                AntList(children: [AntListItem(title: Text('Issue $issue'))]),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        AntButton(
          onPressed: loading ? null : refresh,
          child: Text(loading ? 'Updating' : 'Refresh'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: UpdateBoard()),
  ),
);
```

## Parameters

- `onRefresh`: Reads the list again; it is busy until this completes.
- `child`: The scrolling list.
- `pullText`: What it says while it is pulled; "Refresh" in the reader's language when null.
- `releaseText`: What it says once letting go refreshes the list; `pullText` when null.
- `refreshLabel`: What a screen reader calls the action that refreshes it.

API: [AntRefreshIndicator](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntRefreshIndicator-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Refresh and activate it to request the same update as a pull. The button is unavailable while that update runs.
- **Screen readers.** Look for the refresh action on the list. After either trigger, read the new issue number in the first row.
- **Direction and type.** Try the gesture in RTL. It still starts at the top, and the issue label uses the selected text size.
