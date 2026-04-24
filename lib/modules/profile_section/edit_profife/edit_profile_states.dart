abstract class EditProfileStates {}

//PROFILE
class ProfileInitialState extends EditProfileStates {}

class ProfileLoadingState extends EditProfileStates {}

class ProfileSucsessState extends EditProfileStates {}

class ProfileErrorState extends EditProfileStates {
  final String error;

  ProfileErrorState(this.error);
}

class EditProfileLoadingState extends EditProfileStates {}

class EditProfileSucsessState extends EditProfileStates {}

class EditProfileErrorState extends EditProfileStates {
  final String error;

  EditProfileErrorState(this.error);
}
