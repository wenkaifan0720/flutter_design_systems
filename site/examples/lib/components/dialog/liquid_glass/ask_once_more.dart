import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class AskOnceMore extends StatefulWidget {
  const AskOnceMore({super.key});

  @override
  State<AskOnceMore> createState() => _AskOnceMoreState();
}

class _AskOnceMoreState extends State<AskOnceMore> {
  int photos = 12;
  bool asks = true;

  void delete() => setState(() => photos--);

  void ask() {
    var never = false;
    showGlassAlert(
      context,
      title: 'Delete this photo?',
      message: 'It stays in Recently Deleted for 30 days, where you can bring it back.',
      // Kept only once Delete is chosen: Cancel leaves everything as it was.
      onDontAskAgainChanged: (ticked) => never = ticked,
      onHelp: help,
      actions: [
        GlassAlertAction(label: 'Cancel', cancel: true, onPressed: () {}),
        GlassAlertAction(
          label: 'Delete',
          isDestructiveAction: true,
          onPressed: () {
            if (never) asks = false;
            delete();
          },
        ),
      ],
    );
  }

  void help() => showGlassAlert(
    context,
    title: 'Recently Deleted',
    message: 'This album has your deleted photos.',
    actions: [GlassAlertAction(label: 'OK', onPressed: () {})],
  );

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      GlassButton(
        onPressed: photos == 0 ? null : (asks ? ask : delete),
        child: const Text('Delete photo'),
      ),
      const SizedBox(height: 12),
      Text('Photos: $photos', textAlign: TextAlign.center),
      Text(
        asks ? 'Asks before it deletes' : 'Deletes without asking',
        textAlign: TextAlign.center,
      ),
    ],
  );
}
