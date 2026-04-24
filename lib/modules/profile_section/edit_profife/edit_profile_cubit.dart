import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../utils/constants.dart';
import '../../../utils/helpers/dio_helper2.dart';
import '../profile/profile_model.dart';
import 'edit_profile_states.dart';

class EditProfileCubit extends Cubit<EditProfileStates> {
  EditProfileCubit() : super(ProfileInitialState());

  static EditProfileCubit get(context) => BlocProvider.of(context);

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
      // profile = ProfileModel.fromJson(response?.data['data']);
      profile = ProfileModel.fromJson(response?.data['user']);
      emit(ProfileSucsessState());
    } catch (e) {
      emit(ProfileErrorState(e.toString()));
      print(e);
    }
  }

  void editProfile({
    String? name,
    String? email,
    String? number,
    String? password,
    String? confirmPassword,
    File? image,
  }) async {
    emit(EditProfileLoadingState());

    try {
      final Map<String, dynamic> dataMap = {
        "name": name,
        "email": email,
        "number": number,
        if (password != null && password.isNotEmpty) "password": password,
        if (confirmPassword != null && confirmPassword.isNotEmpty)
          "password_confirmation": confirmPassword,
        if (image != null)
          "photo": await MultipartFile.fromFile(
            image.path,
            filename: image.path.split("/").last,
          ),
      };

      FormData formData = FormData.fromMap(dataMap);

      // Debug: Print the data being sent
      print("Sending data:");
      print("Name: $name");
      print("Email: $email");
      print("Number: $number");
      print("Password length: ${password?.length}");
      print("Has image: ${image != null}");

      final response = await DioHelper2.postFormData(
        url: "/update_profile",
        data: formData,
        token: token,
      );
      final responseData = response?.data;
      print("Response: $responseData");

      emit(EditProfileSucsessState());
    } on DioException catch (e) {
      String errorMessage = "Edit failed";

      if (e.response != null) {
        print("Error status: ${e.response?.statusCode}");
        print("Error data: ${e.response?.data}");

        // Handle 422 validation errors specifically
        if (e.response?.statusCode == 422) {
          final errorData = e.response?.data;
          if (errorData is Map<String, dynamic>) {
            if (errorData.containsKey('errors')) {
              // Laravel validation errors format
              final errors = errorData['errors'] as Map<String, dynamic>;
              List<String> errorMessages = [];
              errors.forEach((key, value) {
                if (value is List) {
                  errorMessages.addAll(value.cast<String>());
                } else {
                  errorMessages.add(value.toString());
                }
              });
              errorMessage = errorMessages.join(', ');
            } else if (errorData.containsKey('message')) {
              errorMessage = errorData['message'];
            }
          }
        } else {
          errorMessage = e.response?.data['message'] ?? "Server error occurred";
        }
      } else {
        errorMessage = "Network error: ${e.message}";
      }

      emit(EditProfileErrorState(errorMessage));
      print("Full error: ${e.toString()}");
    } catch (e) {
      emit(EditProfileErrorState("Unexpected error: ${e.toString()}"));
      print("Unexpected error: ${e.toString()}");
    }
  }
}
