import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../utils/helpers/dio_helper2.dart';
import '../../../utils/constants.dart';
import '../../../utils/helpers/cache_helper.dart';
import '../login/login_model.dart';
import 'verify_states.dart';

class VerifyCubit extends Cubit<VerifyState> {
  VerifyCubit() : super(VerifyInitial());

  void verifyEmail({
    required String email,
    required String verification_code,
  }) async {
    emit(VerifyLoading());

    try {
      final response = await DioHelper2.postData(
        url: "/userVerify",
        data: {"email": email, "verification_code": verification_code},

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
        emit(VerifySuccess(user));
      } else {
        final message = responseData['message'] ?? 'Unexpected error occurred';
        emit(VerifyError(message));
      }
    } catch (e) {
      emit(VerifyError('verification failed: ${e.toString()}'));
      print(e.toString());
    }
  }

  void resendVerifyEmail({required String email}) async {
    emit(ResendVerifyLoading());

    try {
      final response = await DioHelper2.postData(
        url: "/resendCode",
        data: {"email": email},
      );
      dynamic responseData = response?.data;
      if (responseData is String) {
        responseData = jsonDecode(responseData);
      }
      final bool status = responseData['status'] ?? false;
      final String message = responseData['message'] ?? 'Unknown error';
      if (status) {
        emit(ResendVerifySuccess(message));
      } else {
        emit(ResendVerifyError(message));
      }
    } catch (e) {
      emit(ResendVerifyError('Verification failed: ${e.toString()}'));
      print(e.toString());
    }
  }
}
