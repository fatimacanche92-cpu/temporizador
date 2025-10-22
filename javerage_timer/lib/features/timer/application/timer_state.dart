part of 'timer_bloc.dart';

/// The `sealed class TimerState extends Equatable` in Dart is defining a base class `TimerState` that
/// is marked as `sealed`. In Dart, a sealed class restricts its subclasses to be defined in the same
/// file. This helps in ensuring that all possible subclasses of `TimerState` are known and handled
/// within the same file.
sealed class TimerState extends Equatable {
  const TimerState(this.duration, this.initialDuration, this.roundCount);
  final int duration;
  final int initialDuration;
  final int roundCount;

  @override
  List<Object> get props => [duration, initialDuration, roundCount];
}

/// The `TimerInitial` class represents the initial state of a timer with a specified duration in Dart.
class TimerInitial extends TimerState {
  const TimerInitial(int duration, {int roundCount = 0}) : super(duration, duration, roundCount);

  @override
  String toString() => 'TimerInitial { duration: $duration, roundCount: $roundCount }';
}

/// The `TimerTicking` class represents the state of a timer that is currently ticking with a specific
/// duration.
class TimerTicking extends TimerState {
  const TimerTicking(int duration, int initialDuration, int roundCount) : super(duration, initialDuration, roundCount);

  @override
  String toString() => 'TimerTicking { duration: $duration, roundCount: $roundCount }';
}

/// The `TimerFinished` class represents a state where the timer has finished.
class TimerFinished extends TimerState {
  const TimerFinished({int roundCount = 0}) : super(0, 0, roundCount);
}
