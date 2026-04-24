abstract class WarrantyState {}

class WarrantyInitial extends WarrantyState {}

class WarrantyLoadingState extends WarrantyState {}

class WarrantySuccess extends WarrantyState {}

class WarrantyError extends WarrantyState {
  final String error;
  WarrantyError(this.error);
}

class LoadingMore extends WarrantyState {}

class PageChangedState extends WarrantyState {}
