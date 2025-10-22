import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:javerage_timer/features/timer/application/timer_bloc.dart';
import 'package:javerage_timer/features/timer/presentation/widgets/actions_buttons.dart';
import 'package:javerage_timer/features/timer/presentation/widgets/background.dart';
import 'package:javerage_timer/features/timer/presentation/widgets/timer_text.dart';

/// The TimerView class in Dart defines a widget for displaying a timer with associated actions in a
/// responsive layout.
class TimerView extends StatelessWidget {
  const TimerView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Timer')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isPortrait = constraints.maxHeight > constraints.maxWidth;
          final verticalPadding = isPortrait
              ? constraints.maxHeight * 0.1
              : constraints.maxHeight * 0.05;
          return Stack(
            children: [
              const Background(),
              _TimerView(verticalPadding: verticalPadding),
            ],
          );
        },
      ),
    );
  }
}

/// The _TimerView class is a StatelessWidget in Dart that displays a TimerText widget with specified
/// vertical padding and ActionButtons below it.
class _TimerView extends StatelessWidget {
  const _TimerView({required this.verticalPadding});

  final double verticalPadding;

  @override
  Widget build(BuildContext context) {
    final roundCount = context.select((TimerBloc bloc) => bloc.state.roundCount);
    final initialDuration = context.select((TimerBloc bloc) => bloc.state.initialDuration);

    final initialMinutesStr = ((initialDuration / 60) % 60).floor().toString().padLeft(2, '0');
    final initialSecondsStr = (initialDuration % 60).floor().toString().padLeft(2, '0');

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Padding(
          padding: EdgeInsets.symmetric(vertical: verticalPadding),
          child: Center(
            child: Builder(
              builder: (context) {
                return InkWell(
                  onTap: () {
                    if (context.read<TimerBloc>().state is TimerInitial) {
                      showDialog(
                        context: context,
                        builder: (BuildContext dialogContext) {
                          final TextEditingController controller = TextEditingController();
                          return AlertDialog(
                            title: const Text('Set Timer Duration (minutes)'),
                            content: TextField(
                              controller: controller,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(hintText: "Enter minutes"),
                            ),
                            actions: <Widget>[
                              TextButton(
                                child: const Text('Cancel'),
                                onPressed: () {
                                  Navigator.of(dialogContext).pop();
                                },
                              ),
                              TextButton(
                                child: const Text('Set'),
                                onPressed: () {
                                  final int? minutes = int.tryParse(controller.text);
                                  if (minutes != null && minutes > 0) {
                                    context.read<TimerBloc>().add(TimerStarted(duration: minutes * 60));
                                  }
                                  Navigator.of(dialogContext).pop();
                                },
                              ),
                            ],
                          );
                        },
                      );
                    }
                  },
                  child: const TimerText(),
                );
              }
            ),
          ),
        ),
        Text(
          'Lap: $roundCount - $initialMinutesStr:$initialSecondsStr',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const ActionsButtons(),
      ],
    );
  }
}
