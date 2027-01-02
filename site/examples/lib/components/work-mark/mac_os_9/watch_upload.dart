import 'dart:async';

import 'package:mac_os_9_ui/mac_os_9_ui.dart';

class WatchUpload extends StatefulWidget {
  const WatchUpload({super.key});
  @override
  State<WatchUpload> createState() => _WatchUploadState();
}

class _WatchUploadState extends State<WatchUpload> {
  Timer? upload;
  MacOs9WorkState chapter = MacOs9WorkState.failed;

  void tryAgain() {
    setState(() => chapter = MacOs9WorkState.working);
    upload = Timer(
      const Duration(seconds: 2),
      () => setState(() => chapter = MacOs9WorkState.done),
    );
  }

  @override
  void dispose() {
    upload?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          const MacOs9ListTile(
            leading: MacOs9WorkMark(state: MacOs9WorkState.done),
            title: Text('cover.jpg'),
          ),
          MacOs9ListTile(
            leading: MacOs9WorkMark(state: chapter),
            title: const Text('chapter.pdf'),
          ),
          const MacOs9ListTile(
            leading: MacOs9WorkMark(state: MacOs9WorkState.waiting),
            title: Text('index.pdf'),
          ),
          // Lines up with the rows.
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4),
            child: MacOs9Button(
              onPressed: chapter == MacOs9WorkState.failed ? tryAgain : null,
              child: const Text('Try again'),
            ),
          ),
        ],
      ),
    ),
  );
}
