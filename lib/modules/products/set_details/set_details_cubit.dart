import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:final_project_user/utils/helpers/dio_helper2.dart';
import '../../../utils/constants.dart';
import '../product_details/product_details_model.dart';
import 'set_details_states.dart';

class SetsDetailsCubit extends Cubit<SetsDetailsState> {
  SetsDetailsCubit() : super(SetsDetailsInitial());

  static SetsDetailsCubit get(context) => BlocProvider.of(context);

  // SetDetailsModel? system;
  ProductDetailsModel? system;

  void fetchSetDetails(int id) async {
    emit(SetsDetailsLoading());

    try {
      final response = await DioHelper2.getData(
        url: '/showProduct/$id',
        token: token,
      );
      system = ProductDetailsModel.fromJson(response?.data['data']);
      emit(SetsDetailsSuccess());
    } catch (e) {
      emit(SetsDetailsError(e.toString()));
    }
  }

  void addToWishlist({int? id}) async {
    emit(SetSaveLoading());

    try {
      final response = await DioHelper2.postData(
        url: "/add_save",
        token: token,
        data: {"product_id": id},
      );

      dynamic responseData = response!.data;
      if (responseData is String) {
        responseData = jsonDecode(responseData);
      }

      if (responseData['status'] == true && responseData['data'] != null) {
        final saveModel = SaveModel.fromJson(responseData['data']);
        emit(SetSaveSuccess(saveModel));
      } else {
        emit(SetSaveError(responseData['message'] ?? 'Unexpected error'));
      }
    } catch (e) {
      emit(SetSaveError('Failed to save: ${e.toString()}'));
      print(e);
    }
  }

  void addToCart({int? id, int? quantity}) async {
    emit(AddToCartLoading());

    try {
      final response = await DioHelper2.postData(
        url: "/addCartItem/$id",
        token: token,
        data: {"quantity": quantity},
      );

      dynamic responseData = response!.data;
      if (responseData is String) {
        responseData = jsonDecode(responseData);
      }

      if (responseData['status'] == true && responseData['data'] != null) {
        emit(AddToCartSuccess());
      } else {
        emit(AddToCartError(responseData['message'] ?? 'Unexpected error'));
      }
    } catch (e) {
      emit(AddToCartError('Failed to save: ${e.toString()}'));
      print(e);
    }
  }
}
