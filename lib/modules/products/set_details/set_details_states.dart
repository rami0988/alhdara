import '../product_details/product_details_model.dart';

abstract class SetsDetailsState {}

class SetsDetailsInitial extends SetsDetailsState {}

class SetsDetailsLoading extends SetsDetailsState {}

class SetsDetailsSuccess extends SetsDetailsState {}

class SetsDetailsError extends SetsDetailsState {
  final String error;
  SetsDetailsError(this.error);
}

class ImageSwitchState extends SetsDetailsState {}

class AddToCartLoading extends SetsDetailsState {}

class AddToCartSuccess extends SetsDetailsState {}

class AddToCartError extends SetsDetailsState {
  final String error;
  AddToCartError(this.error);
}

class SetSaveLoading extends SetsDetailsState {}

class SetSaveSuccess extends SetsDetailsState {
  final SaveModel save;

  SetSaveSuccess(this.save);
}

class SetSaveError extends SetsDetailsState {
  final String error;

  SetSaveError(this.error);
}

class SetDeleteLoading extends SetsDetailsState {}

class SetDeleteSuccess extends SetsDetailsState {}

class SetDeleteError extends SetsDetailsState {
  final String error;

  SetDeleteError(this.error);
}
