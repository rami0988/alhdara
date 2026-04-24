import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../resources/routes_manager.dart';
import '../../../utils/constants.dart';
import '../../../utils/helpers/cache_helper.dart';
import '../../../utils/helpers/dio_helper2.dart';
import 'profile_model.dart';
import 'profile_states.dart';

class ProfileCubit extends Cubit<ProfileStates> {
  ProfileCubit() : super(ProfileAboutMeState());

  static ProfileCubit get(context) => BlocProvider.of(context);

  bool isEnglish = false;
  String language = 'English';

  void changeLanguage(bool value) {
    isEnglish = value;
    language = value ? 'Arabic' : 'English';
    emit(ChangeLanguageState());
  }

  bool showtext1 = false;

  void toggleView(bool istext1) async {
    showtext1 = istext1;

    emit(ViewToggledState());
  }

  //
  Future<void> logout(BuildContext context) async {
    emit(LogoutLoading());
    print('[Logout] Started logout process...');

    try {
      final response = await DioHelper2.getData(url: '/logout', token: token);

      print('[Logout] Server responded with: ${response?.data}');

      if (response?.data['status'] == true) {
        print('[Logout] Logout successful on server.');

        // Clear local token
        final removed = await CacheHelper.removeData(key: 'token');
        print('[Logout] Local token cleared: $removed');

        emit(LogoutSuccess());

        // Navigate to login
        print('[Logout] Navigating to login screen...');
        Navigator.pushReplacementNamed(context, Routes.loginRoute);
      } else {
        final message = response?.data['message'] ?? 'Logout failed';
        print('[Logout] Server error message: $message');
        emit(LogoutError(message));
      }
    } catch (e) {
      print('[Logout] Exception occurred: $e');
      emit(LogoutError('Logout failed: ${e.toString()}'));
    }
  }

  //
  Future<void> deleteAccount(BuildContext context) async {
    emit(LogoutLoading());
    print('[Deleting] Started delete process...');

    try {
      final response = await DioHelper2.getData(
        url: '/delete_account',
        token: token,
      );

      print('[Delete] Server responded with: ${response?.data}');

      if (response?.data['status'] == true) {
        print('[Delete] Logout successful on server.');

        // Clear local token
        final removed = await CacheHelper.removeData(key: 'token');
        print('[Delete] Local token cleared: $removed');

        emit(LogoutSuccess());

        // Navigate to login
        print('[Delete] Navigating to login screen...');
        Navigator.pushReplacementNamed(context, Routes.loginRoute);
      } else {
        final message = response?.data['message'] ?? 'Logout failed';
        print('[Delete] Server error message: $message');
        emit(LogoutError(message));
      }
    } catch (e) {
      print('[Delete] Exception occurred: $e');
      emit(LogoutError('Logout failed: ${e.toString()}'));
    }
  }

  //
  ProfileModel? profile;
  //
  Future<void> fetchProfile() async {
    emit(ProfileLoadingState());
    try {
      final response = await DioHelper2.getData(
        url: '/showProfile',
        token: token,
      );
      print(response?.data);

      profile = ProfileModel.fromJson(response?.data['user']);
      emit(ProfileSucsessState());
    } catch (e) {
      emit(ProfileErrorState(e.toString()));
      print(e);
    }
  }
}
