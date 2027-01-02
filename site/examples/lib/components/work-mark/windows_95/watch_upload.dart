import 'dart:async';

import 'package:windows_95_ui/windows_95_ui.dart';

class WatchUpload extends StatefulWidget {
  const WatchUpload({super.key});
  @override
  State<WatchUpload> createState() => _WatchUploadState();
}

class _WatchUploadState extends State<WatchUpload> {
  Timer? upload;
  Win95WorkState chapter = Win95WorkState.failed;

  void tryAgain() {
    setState(() => chapter = Win95WorkState.working);
    upload = Timer(
      const Duration(seconds: 2),
      () => setState(() => chapter = Win95WorkState.done),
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
          const Win95ListTile(
            leading: Win95WorkMark(state: Win95WorkState.done),
            title: Text('cover.jpg'),
          ),
          Win95ListTile(
            leading: Win95WorkMark(state: chapter),
            title: const Text('chapter.pdf'),
          ),
          const Win95ListTile(
            leading: Win95WorkMark(state: Win95WorkState.waiting),
            title: Text('index.pdf'),
          ),
          // Lines up with the rows.
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4),
            child: Win95Button(
              onPressed: chapter == Win95WorkState.failed ? tryAgain : null,
              child: const Text('Try again'),
            ),
          ),
        ],
      ),
    ),
  );
}
