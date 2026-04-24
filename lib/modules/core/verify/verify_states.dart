import '../login/login_model.dart';

abstract class VerifyState {}

class VerifyInitial extends VerifyState {}

class VerifyLoading extends VerifyState {}

class VerifySuccess extends VerifyState {
  final UserModel user;

  VerifySuccess(this.user);
}

class VerifyError extends VerifyState {
  final String error;
  VerifyError(this.error);
}

class ResendVerifyLoading extends VerifyState {}

class ResendVerifySuccess extends VerifyState {
  final String message;

  ResendVerifySuccess(this.message);
}

class ResendVerifyError extends VerifyState {
  final String error;
  ResendVerifyError(this.error);
}
