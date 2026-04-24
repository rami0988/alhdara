import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../main.dart';
import '../../../utils/constants.dart';
import '../../../utils/helpers/dio_helper2.dart';
import 'login_model.dart';
import 'states.dart';
import '../../../utils/helpers/cache_helper.dart'; // Add this import

class LoginCubit extends Cubit<LoginState> {
  LoginCubit() : super(LoginInitial());

  void login({required String email, required String password}) async {
    emit(LoginLoading());

    try {
      final response = await DioHelper2.postData(
        url: "/userLogin",
        data: {
          "email": "client4@example.com",
          "password": "password123",
          "fcm_token": mytoken,
        },

        // data: {"email": "user1@example.com", "password": "1234##1234"},
      );

      dynamic responseData = response!.data;

      // If responseData is a String, decode it
      if (responseData is String) {
        responseData = jsonDecode(responseData);
      }

      if (responseData != null && responseData['data'] != null) {
        final user = UserModel.fromJson(responseData['data']);
        token = responseData['data']['token'];
        print("Token from map: $token");
        await CacheHelper.saveData(
          key: 'token',
          value: responseData['data']['token'],
        );
        await CacheHelper.saveData(key: 'onBoardingSkipped', value: true);
        emit(LoginSuccess(user));
      } else {
        final message = responseData['message'] ?? 'Unexpected error occurred';
        emit(LoginError(message));
      }
    } catch (e) {
      emit(LoginError('Login failed: ${e.toString()}'));
      print(e.toString());
    }
  }

  bool isPasswordVisible = false;

  void togglePasswordVisibility() {
    isPasswordVisible = !isPasswordVisible;
    emit(PasswordVisibilityChanged());
  }
}
