abstract class CompareSetsState {}

class CompareSetsInitial extends CompareSetsState {}

class CompareSetsLoading extends CompareSetsState {}

class CompareSetsSuccess extends CompareSetsState {}

class CompareSetsError extends CompareSetsState {
  final String error;
  CompareSetsError(this.error);
}

//sets
class LoadingState extends CompareSetsState {}

class SetsSuccess extends CompareSetsState {}

class SetsError extends CompareSetsState {
  final String error;
  SetsError(this.error);
}

class LoadingMore extends CompareSetsState {}

class PageChangedState extends CompareSetsState {}
