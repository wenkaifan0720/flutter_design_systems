import 'package:flutter/widgets.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

class RetryFileList extends StatefulWidget {
  const RetryFileList({super.key});
  @override
  State<RetryFileList> createState() => _RetryFileListState();
}

class _RetryFileListState extends State<RetryFileList> {
  bool failed = true;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 380),
    child: failed
        ? LacquerStatusView(
            status: LacquerStatus.error,
            title: 'Files unavailable',
            message: 'The connection was interrupted.',
            actions: [
              LacquerButton(
                onPressed: () => setState(() => failed = false),
                child: const Text('Retry'),
              ),
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Planning notes'),
              const SizedBox(height: 12),
              LacquerButton(
                onPressed: () => setState(() => failed = true),
                child: const Text('Reset example'),
              ),
            ],
          ),
  );
}
