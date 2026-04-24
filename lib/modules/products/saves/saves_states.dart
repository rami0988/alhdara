abstract class SavesState {}

class SavesInitial extends SavesState {}

class SavesLoading extends SavesState {}

class SavesSuccess extends SavesState {}

class SavesError extends SavesState {
  final String message;
  SavesError(this.message);
}

//test
class ViewToggledState extends SavesState {}

class SavedSetsLoading extends SavesState {}

class SavedSetsSuccess extends SavesState {}

class SavedSetsError extends SavesState {
  final String error;
  SavedSetsError(this.error);
}

class ImageSwitchState extends SavesState {}

class DeleteLoading extends SavesState {}

class DeleteSuccess extends SavesState {}

class DeleteError extends SavesState {
  final String message;

  DeleteError(this.message);
}
