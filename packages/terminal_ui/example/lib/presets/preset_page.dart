// The page a preset is seen on: a deploy tool's screen. A form to ship a branch (its field, choices, progress and
// buttons) and beside it (under it on a phone) the runs: tabs, chips, a list with its tags and a notice.
import 'package:terminal_ui/terminal_ui.dart';

/// A deploy tool's screen, in the theme above it.
class PresetPage extends StatefulWidget {
  /// The page.
  const PresetPage({super.key});

  @override
  State<PresetPage> createState() => _PresetPageState();
}

class _PresetPageState extends State<PresetPage> {
  String target = 'staging';
  bool migrate = true;
  bool watch = false;
  int tab = 0;
  bool failedOnly = true;
  int run = 1;

  @override
  Widget build(BuildContext context) {
    final grid = context.termGrid;
    final gap = SizedBox(height: grid.lineHeight);
    final deploy = TermPane(
      title: const Text('deploy'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const TermTextField(
            labelText: 'branch',
            hintText: 'main',
            helperText: 'the branch to ship',
          ),
          gap,
          for (final env in const ['staging', 'production'])
            TermRadio<String>(
              value: env,
              groupValue: target,
              onChanged: (v) => setState(() => target = v ?? target),
              label: Text(env),
            ),
          gap,
          TermCheckbox(
            value: migrate,
            onChanged: (v) => setState(() => migrate = v ?? false),
            label: const Text('run migrations'),
          ),
          TermSwitch(
            value: watch,
            onChanged: (v) => setState(() => watch = v),
            label: const Text('follow the log'),
          ),
          gap,
          const TermProgressBar(value: 0.62, semanticLabel: 'build'),
          Row(
            children: [
              const TermSpinner(semanticLabel: 'building'),
              SizedBox(width: grid.cellWidth),
              const Text('building image'),
            ],
          ),
          gap,
          Wrap(
            spacing: grid.cellWidth,
            runSpacing: grid.lineHeight / 2,
            children: [
              TermButton(label: const Text('cancel'), onPressed: () {}),
              TermButton.filled(label: const Text('deploy'), onPressed: () {}),
            ],
          ),
        ],
      ),
    );
    final runs = TermPane(
      title: const Text('runs'),
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          TermTabBar(
            tabs: const [Text('runs'), Text('logs'), Text('env')],
            selectedIndex: tab,
            onTap: (i) => setState(() => tab = i),
          ),
          Padding(
            padding: grid.cells(1, 0.5),
            child: Wrap(
              spacing: grid.cellWidth,
              runSpacing: grid.lineHeight / 2,
              children: [
                TermChip(
                  label: const Text('failed'),
                  selected: failedOnly,
                  onSelected: (v) => setState(() => failedOnly = v),
                ),
                TermChip(
                  label: const Text('flaky'),
                  selected: false,
                  onSelected: (_) {},
                ),
              ],
            ),
          ),
          for (final (i, (name, tone, words)) in const [
            ('#1482 main', TermTone.success, 'passed'),
            ('#1481 release/2.4', TermTone.error, 'failed'),
            ('#1480 fix/cache', TermTone.warning, 'flaky'),
          ].indexed)
            TermListTile(
              title: Text(name),
              trailing: TermTag(label: Text(words), tone: tone),
              selected: run == i,
              onTap: () => setState(() => run = i),
            ),
          Padding(
            padding: grid.cells(1, 0.5),
            child: const TermBanner(
              tone: TermTone.warning,
              message: Text('production is frozen until 18:00'),
            ),
          ),
        ],
      ),
    );
    return TermScreen(
      title: const Text('slipway'),
      subtitle: const Text('deploys'),
      body: LayoutBuilder(
        builder: (context, box) => box.maxWidth >= grid.cols(100)
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: grid.cols(2),
                children: [
                  Expanded(child: deploy),
                  Expanded(child: runs),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: grid.lineHeight,
                children: [deploy, runs],
              ),
      ),
    );
  }
}
