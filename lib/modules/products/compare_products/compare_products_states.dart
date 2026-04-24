abstract class CompareProductsState {}

class CompareProductsInitial extends CompareProductsState {}

class CompareProductsLoading extends CompareProductsState {}

class CompareProductsSuccess extends CompareProductsState {}

class CompareProductsError extends CompareProductsState {
  final String error;
  CompareProductsError(this.error);
}

class LoadingState extends CompareProductsState {}

class ProductsSuccess extends CompareProductsState {}

class ProductsError extends CompareProductsState {
  final String error;
  ProductsError(this.error);
}

class ViewToggledState extends CompareProductsState {}

//sets
class SetsLoading extends CompareProductsState {}

class SetsSuccess extends CompareProductsState {}

class SetsError extends CompareProductsState {
  final String error;
  SetsError(this.error);
}

class ImageSwitchState extends CompareProductsState {}

class LoadingMore extends CompareProductsState {}

class PageChangedState extends CompareProductsState {}

class BrandsLoading extends CompareProductsState {}

class BrandsSuccess extends CompareProductsState {}

class BrandsError extends CompareProductsState {
  final String error;
  BrandsError(this.error);
}
