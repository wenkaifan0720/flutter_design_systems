import 'package:carbon_ui/carbon_ui.dart';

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
    final t = context.carbonTheme.textTheme;
    return KitSection(
      title: 'Host and page change',
      note: 'CarbonApp round the app; CarbonScreen per page.',
      children: [
        Text(
          'A pushed page is laid on the notebook a short way from the reading '
          'end and settles; the page beneath stays and dims a little.',
          style: t.body01,
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: CarbonButton(
            onPressed: () => Navigator.of(context).push(
              CarbonPageRoute<void>(
                builder: (context) => CarbonScreen(
                  topBar: CarbonAppBar(
                    title: Text('Pushed'),
                    onBack: () => Navigator.of(context).pop(),
                  ),
                  body: CarbonCard(
                    child: Text(
                      'A page laid on the notebook.',
                      style: t.body01,
                    ),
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
