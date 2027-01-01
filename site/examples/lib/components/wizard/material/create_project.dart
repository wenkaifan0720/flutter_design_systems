import 'package:material_ui/material_ui.dart';

class CreateProject extends StatefulWidget {
  const CreateProject({super.key});
  @override
  State<CreateProject> createState() => _CreateProjectState();
}

class _CreateProjectState extends State<CreateProject> {
  final project = GlobalKey<FormState>();
  final rate = GlobalKey<FormState>();
  int step = 0;
  bool billed = true;

  void next(List<Step> steps) {
    final form = [project, null, rate][step];
    if (form?.currentState?.validate() == false) return;
    setState(() => step = (step + 1) % steps.length);
    if (step > 0) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('The project is created.')));
  }

  @override
  Widget build(BuildContext context) {
    final steps = [
      Step(
        title: const Text('Project'),
        content: Form(
          key: project,
          child: Column(
            children: [
              TextFormField(
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (text) =>
                    text!.trim().isEmpty ? 'Give the project a name.' : null,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Bill the hours'),
                value: billed,
                onChanged: (on) => setState(() => billed = on),
              ),
            ],
          ),
        ),
      ),
      Step(
        title: const Text('Client'),
        subtitle: const Text('Optional'),
        content: TextFormField(
          decoration: const InputDecoration(labelText: 'Name'),
        ),
      ),
      if (billed)
        Step(
          title: const Text('Rate'),
          content: Form(
            key: rate,
            child: TextFormField(
              decoration: const InputDecoration(labelText: 'Hourly rate'),
              keyboardType: TextInputType.number,
              validator: (text) => text!.isEmpty ? 'Enter a rate.' : null,
            ),
          ),
        ),
    ];
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: SingleChildScrollView(
        child: Stepper(
          // A Stepper can't change how many steps it has.
          key: ValueKey(steps.length),
          physics: const NeverScrollableScrollPhysics(),
          currentStep: step,
          onStepContinue: () => next(steps),
          onStepCancel: step == 0 ? null : () => setState(() => step--),
          steps: steps,
        ),
      ),
    );
  }
}
