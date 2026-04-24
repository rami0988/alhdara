abstract class BillsState {}

class BillsInitial extends BillsState {}

class BillsLoadingState extends BillsState {}

class BillsSuccess extends BillsState {}

class BillsError extends BillsState {
  final String error;
  BillsError(this.error);
}

class LoadingMore extends BillsState {}

class PageChangedState extends BillsState {}
