import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:javerage_timer/features/timer/domain/repositories/timer_repository.dart';

part 'timer_event.dart';
part 'timer_state.dart';

/// The TimerBloc class in Dart is responsible for managing timer events and states, utilizing a
/// TimerRepository for functionality like starting, ticking, pausing, and resetting timers.
class TimerBloc extends Bloc<TimerEvent, TimerState> {
  TimerBloc({required TimerRepository timerRepository, int? initialDuration})
      : _timerRepository = timerRepository,
        super(TimerInitial(initialDuration ?? 60, roundCount: 0)) {
    on<TimerStarted>(_onStarted);
    on<TimerTicked>(_onTicked);
    on<TimerPaused>(_onPaused);
    on<TimerReset>(_onReset);
    on<TimerDeleted>(_onDeleted);
  }

  final TimerRepository _timerRepository;

  StreamSubscription<int>? _tickerSubscription;

  @override
  Future<void> close() {
    _tickerSubscription?.cancel();
    return super.close();
  }

  void _onStarted(TimerStarted event, Emitter<TimerState> emit) {
    _tickerSubscription?.cancel();
    print('TimerStarted: Emitting TimerInitial(${event.duration})');
    emit(TimerInitial(event.duration, roundCount: state.roundCount)); // Update the initial duration for future resets
    print('TimerStarted: Emitting TimerTicking(${event.duration}, ${event.duration}, ${state.roundCount})');
    emit(TimerTicking(event.duration, event.duration, state.roundCount));
    _tickerSubscription = _timerRepository
        .ticker()
        .listen((ticks) => add(TimerTicked(duration: event.duration - ticks)));
  }

  void _onTicked(TimerTicked event, Emitter<TimerState> emit) {
    print('TimerTicked: current duration = ${event.duration}, initial duration = ${state.initialDuration}, roundCount = ${state.roundCount}');
    emit(
      event.duration > 0
          ? TimerTicking(event.duration, state.initialDuration, state.roundCount)
          : TimerFinished(roundCount: state.roundCount),
    );
  }

  void _onPaused(TimerPaused event, Emitter<TimerState> emit) {
    if (state is TimerTicking) {
      _tickerSubscription?.pause();
      print('TimerPaused: Emitting TimerInitial(${state.duration}, roundCount: ${state.roundCount})');
      emit(TimerInitial(state.duration, roundCount: state.roundCount));
    }
  }

  void _onReset(TimerReset event, Emitter<TimerState> emit) {
    _tickerSubscription?.cancel();
    print('TimerReset: Emitting TimerInitial(${state.initialDuration}, roundCount: ${state.roundCount + 1})');
    emit(TimerInitial(state.initialDuration, roundCount: state.roundCount + 1)); // Reset to the last set initial duration and increment roundCount
  }

  void _onDeleted(TimerDeleted event, Emitter<TimerState> emit) {
    _tickerSubscription?.cancel();
    print('TimerDeleted: Emitting TimerInitial(60, roundCount: 0)');
    emit(const TimerInitial(60, roundCount: 0));
  }
}