abstract class CartState {}

class CartInitial extends CartState {}

class CartLoading extends CartState {}

class CartSuccess extends CartState {}

class CartError extends CartState {
  final String error;
  CartError(this.error);
}

//confirm cart
class ConfirmCartSuccess extends CartState {}

class ConfirmCartLoading extends CartState {}

class ConfirmCartError extends CartState {
  final String error;
  ConfirmCartError(this.error);
}

class DeleteLoading extends CartState {}

class DeleteSuccess extends CartState {}

class DeleteError extends CartState {
  final String message;

  DeleteError(this.message);
}

class EditLoading extends CartState {}

class EditSuccess extends CartState {}

class EditError extends CartState {
  final String message;

  EditError(this.message);
}
