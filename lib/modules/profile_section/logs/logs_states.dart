abstract class LogsState {}

class LogsInitial extends LogsState {}

class LogsLoading extends LogsState {}

class LogsSuccess extends LogsState {}

class LogsError extends LogsState {
  final String error;
  LogsError(this.error);
}

class LoadingMore extends LogsState {}

class PageChangedState extends LogsState {}
