abstract class ProductsState {}

class ProductsInitial extends ProductsState {}

class LoadingState extends ProductsState {}

class ProductsSuccess extends ProductsState {}

class ProductsError extends ProductsState {
  final String error;
  ProductsError(this.error);
}

class ViewToggledState extends ProductsState {}

//sets
class SetsLoading extends ProductsState {}

class SetsSuccess extends ProductsState {}

class SetsError extends ProductsState {
  final String error;
  SetsError(this.error);
}

class ImageSwitchState extends ProductsState {}

class LoadingMore extends ProductsState {}

class PageChangedState extends ProductsState {}

class BrandsLoading extends ProductsState {}

class BrandsSuccess extends ProductsState {}

class BrandsError extends ProductsState {
  final String error;
  BrandsError(this.error);
}
