abstract class ProfileStates {
  // const ProfileStates();
  // List<Object> get props => [];
}

class ChangeLanguageState extends ProfileStates {}

class ProfileAboutMeState extends ProfileStates {}

//PROFILE
class ProfileLoadingState extends ProfileStates {}

class ProfileSucsessState extends ProfileStates {}

class ProfileErrorState extends ProfileStates {
  final String error;

  ProfileErrorState(this.error);
}

class ChangeTabBarState extends ProfileStates {}

//log out
class ViewToggledState extends ProfileStates {}

class LogoutLoading extends ProfileStates {}

class LogoutSuccess extends ProfileStates {}

class LogoutError extends ProfileStates {
  final String error;
  LogoutError(this.error);
}
