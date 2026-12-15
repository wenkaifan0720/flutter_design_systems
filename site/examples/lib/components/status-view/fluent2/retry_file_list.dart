import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
          ? Fluent2StatusView.error(
              title: Text('Files unavailable'),
              message: Text('The connection was interrupted.'),
              onAction: () => setState(() => failed = false),
              actionLabel: Text('Retry'),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Planning notes'),
                const SizedBox(height: 12),
                Fluent2Button(
                  onPressed: () => setState(() => failed = true),
                  child: Text('Reset example'),
                ),
              ],
            ),
    ),
  );
}
