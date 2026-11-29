import 'package:material_ui/material_ui.dart';
import 'package:sketch_ui/sketch_ui.dart';

import '../kit.dart';

/// The host, the screen and the page change.
Widget kitAppDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'App frame',
  sections: const [_Frame()],
);

class _Frame extends StatelessWidget {
  const _Frame();

  @override
  Widget build(BuildContext context) {
    final t = context.sketchTheme.textTheme;
    return KitSection(
      title: 'Host and page change',
      note: 'SketchHost once over the navigator; SketchScreen per page.',
      children: [
        Text(
          'A pushed page is laid on the notebook a short way from the reading '
          'end and settles; the page beneath stays and dims a little.',
          style: t.body,
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: SketchButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (context) => SketchScreen(
                  topBar: SketchAppBar(
                    title: 'Pushed',
                    onBack: () => Navigator.of(context).pop(),
                  ),
                  body: SketchCard(
                    child: Text('A page laid on the notebook.', style: t.body),
                  ),
                ),
              ),
            ),
            child: const Text('Push a page'),
          ),
        ),
      ],
    );
  }
}
