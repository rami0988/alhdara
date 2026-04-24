// home_states.dart
abstract class PendingWorkshopsState {}

class PendingWorkshopsInitialState extends PendingWorkshopsState {}

class PendingWorkshopsLoadingState extends PendingWorkshopsState {}

class PendingWorkshopsSuccessState extends PendingWorkshopsState {}

class PendingWorkshopsErrorState extends PendingWorkshopsState {
  final String error;
  PendingWorkshopsErrorState(this.error);
}
