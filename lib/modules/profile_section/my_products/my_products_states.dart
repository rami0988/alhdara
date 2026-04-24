abstract class MyProductsState {}

class MyProductsInitial extends MyProductsState {}

class MyProductsLoading extends MyProductsState {}

class MyProductsSuccess extends MyProductsState {}

class MyProductsError extends MyProductsState {
  final String message;
  MyProductsError(this.message);
}
