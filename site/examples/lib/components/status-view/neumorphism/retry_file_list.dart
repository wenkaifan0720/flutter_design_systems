import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        ? NeumorphicStatusView.error(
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
              NeumorphicButton(
                child: Text('Reset example'),
                onPressed: () => setState(() => failed = true),
              ),
            ],
          ),
  );
}
