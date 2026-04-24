import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';

import '../../../../utils/helpers/dio_helper2.dart';
import 'signup_states.dart';

class SignUpCubit extends Cubit<SignUpState> {
  SignUpCubit() : super(SignUpInitial());

  void register({
    required String name,
    required String email,
    required String number,
    required String password,
    required String confirmPassword,
    File? image,
  }) async {
    emit(SignUpLoading());

    try {
      FormData formData = FormData.fromMap({
        "name": name,
        "email": email,
        "number": number,
        "password": password,
        "password_confirmation": confirmPassword,
        if (image != null)
          "photo": await MultipartFile.fromFile(
            image.path,
            filename: image.path.split("/").last,
          ),
      });

      // Debug: Print the data being sent
      print("Sending data:");
      print("Name: $name");
      print("Email: $email");
      print("Number: $number");
      print("Password length: ${password.length}");
      print("Has image: ${image != null}");

      final response = await DioHelper2.postFormData(
        url: "/userRegister",
        data: formData,
      );

      final data = response?.data;
      final message = data['message'] ?? 'Registered successfully';

      emit(SignUpSuccess(message));
    } on DioException catch (e) {
      String errorMessage = "Sign up failed";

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

      emit(SignUpError(errorMessage));
      print("Full error: ${e.toString()}");
    } catch (e) {
      emit(SignUpError("Unexpected error: ${e.toString()}"));
      print("Unexpected error: ${e.toString()}");
    }
  }
}
