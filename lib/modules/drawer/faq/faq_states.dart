abstract class FaqStates {}

class FaqInitial extends FaqStates {}

class FaqLoading extends FaqStates {}

class FaqSuccess extends FaqStates {}

class FaqError extends FaqStates {
  final String error;
  FaqError(this.error);
}

class FaqUpdated extends FaqStates {}

class FaqLoadingMore extends FaqStates {}

class PageChangedState extends FaqStates {}
