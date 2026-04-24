import 'product_details_model.dart';

abstract class ProductDetailsState {}

class ProductDetailsInitial extends ProductDetailsState {}

class ProductDetailsLoading extends ProductDetailsState {}

class ProductDetailsSuccess extends ProductDetailsState {}

class ProductDetailsError extends ProductDetailsState {
  final String error;
  ProductDetailsError(this.error);
}

class ImageSwitchState extends ProductDetailsState {}

class AddToCartLoading extends ProductDetailsState {}

class AddToCartSuccess extends ProductDetailsState {}

class AddToCartError extends ProductDetailsState {
  final String error;
  AddToCartError(this.error);
}

class ProductSaveLoading extends ProductDetailsState {}

class ProductSaveSuccess extends ProductDetailsState {
  final SaveModel save;

  ProductSaveSuccess(this.save);
}

class ProductSaveError extends ProductDetailsState {
  final String error;

  ProductSaveError(this.error);
}

class ProductDeleteLoading extends ProductDetailsState {}

class ProductDeleteSuccess extends ProductDetailsState {}

class ProductDeleteError extends ProductDetailsState {
  final String error;

  ProductDeleteError(this.error);
}
