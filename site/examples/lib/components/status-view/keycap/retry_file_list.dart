import 'package:keycap_ui/keycap_ui.dart';

class RetryFileList extends StatefulWidget {
  const RetryFileList({super.key});
  @override
  State<RetryFileList> createState() => _RetryFileListState();
}

class _RetryFileListState extends State<RetryFileList> {
  bool failed = true;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 380),
      child: failed
          ? KeycapStatusView(
              status: KeycapStatus.error,
              title: Text('Files unavailable'),
              message: Text('The connection was interrupted.'),
              action: KeycapButton(
                onPressed: () => setState(() => failed = false),
                child: const Text('Retry'),
              ),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Planning notes'),
                const SizedBox(height: 12),
                KeycapButton(
                  onPressed: () => setState(() => failed = true),
                  child: const Text('Reset example'),
                ),
              ],
            ),
    ),
  );
}
