abstract class IndustrialProductsState {}

class ProductsInitial extends IndustrialProductsState {}

class LoadingState extends IndustrialProductsState {}

class ProductsSuccess extends IndustrialProductsState {}

class ProductsError extends IndustrialProductsState {
  final String error;
  ProductsError(this.error);
}


class ViewToggledState extends IndustrialProductsState {}

//sets
class SetsLoading extends IndustrialProductsState {}

class SetsSuccess extends IndustrialProductsState {}

class SetsError extends IndustrialProductsState {
  final String error;
  SetsError(this.error);
}


class ImageSwitchState extends IndustrialProductsState {}


class LoadingMore extends IndustrialProductsState {}

class PageChangedState extends IndustrialProductsState {}



class BrandsLoading extends IndustrialProductsState {}

class BrandsSuccess extends IndustrialProductsState {}

class BrandsError extends IndustrialProductsState {
  final String error;
  BrandsError(this.error);
}

