abstract class SalesState {}

class SalesInitial extends SalesState {}

class LoadingState extends SalesState {}

class SalesSuccess extends SalesState {}

class SalesError extends SalesState {
  final String error;
  SalesError(this.error);
}

class SalesSetsLoading extends SalesState {}

class SalesSetsSuccess extends SalesState {}

class SalesSetsError extends SalesState {
  final String error;
  SalesSetsError(this.error);
}

class LoadingMore extends SalesState {}
class PageChangedState extends SalesState {}
