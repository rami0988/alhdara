// Add the new state to your existing OrdersState
abstract class OrdersState {}

class OrdersInitial extends OrdersState {}

class OrdersLoadingState extends OrdersState {}

class OrdersSuccess extends OrdersState {}

class OrdersError extends OrdersState {
  final String error;
  OrdersError(this.error);
}

class ReservationsLoadingState extends OrdersState {}

class ReservationsSuccess extends OrdersState {}

class ReservationsError extends OrdersState {
  final String error;
  ReservationsError(this.error);
}

class LoadingMore extends OrdersState {}

class PageChangedState extends OrdersState {}

class ViewToggledState extends OrdersState {} // Add this new state

class DeleteLoading extends OrdersState {}

class DeleteSuccess extends OrdersState {}

class DeleteError extends OrdersState {
  final String message;
  DeleteError(this.message);
}
