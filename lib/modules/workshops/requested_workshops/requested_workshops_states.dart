abstract class RequestedWorkshopsState {}

class InitialState extends RequestedWorkshopsState {}

class LoadingState extends RequestedWorkshopsState {}

class SuccessState extends RequestedWorkshopsState {}

class ErrorState extends RequestedWorkshopsState {
  final String error;
  ErrorState(this.error);
}

class DeleteLoading extends RequestedWorkshopsState {}

class DeleteSuccess extends RequestedWorkshopsState {}

class DeleteError extends RequestedWorkshopsState {
  final String message;

  DeleteError(this.message);
}

class WorkshopItemToggled extends RequestedWorkshopsState {}
